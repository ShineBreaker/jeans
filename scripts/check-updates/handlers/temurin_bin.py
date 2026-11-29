# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""temurin-bin 系列特例处理器：Adoptium tag 命名 + 调用点字面量改写。

guix refresh 的 github updater 对这条发布线不可用：
  - tag 形如 jdk-21.0.13.1+2 / jdk8u514-b01，首字符非数字即被
    release->version 拒绝；
  - URL 中 tag 的 "+" 要 URL-encode 成 %2B，资产文件名又把 "+" 换成 "_"
    （jdk8 无版本下划线，用 b 分隔 update 与 build 号），updated-url
    的固定形状无从重建。

包定义是 make-temurin-bin 模板调用，文件里没有 (version ...) 与
(base32 ...) 字面量；本处理器跳过 update_package_in_file 的通用替换，
全部改写经 extra_replacements 落在调用点
（make-temurin-bin <major> "<version>" "<build>" "<hash>"）的三处字面量上。
"""
import re
from pathlib import Path
from typing import Any, Callable, Dict, Optional

import requests

import common.http as http
from common.changes import update_package_in_file
from common.github import GITHUB_TOKEN
from common.hashing import get_base32_from_guix_download
from common.retry import RetryableError, with_retry
from common.versions import compare_versions


def _parse_tag(major: int, tag: str) -> Optional[tuple[str, str]]:
    """tag → (version, build)，形状不符返回 None。"""
    if major == 8:
        tm = re.fullmatch(r"jdk8u(\d+)-b(\d+)", tag)
        return (f"8u{tm.group(1)}", tm.group(2)) if tm else None
    # build 号历史上有小数尾缀（jdk-17.0.9+9.1），原样保留——
    # 它同时进 tag 与资产名，作为不透明字符串使用。
    tm = re.fullmatch(rf"jdk-{major}\.(\d[\d.]*)[+](\d+(?:\.\d+)?)", tag)
    return (f"{major}.{tm.group(1)}", tm.group(2)) if tm else None


def _sort_key(major: int, version: str) -> tuple:
    if major == 8:
        m = re.fullmatch(r"8u(\d+)", version)
        return (int(m.group(1)),) if m else (0,)
    return tuple(int(x) for x in version.split("."))


def _highest_release_tag(major: int) -> Optional[tuple[str, str, str]]:
    """扫 releases 端点，按数值排序取版本最高的合法 tag → (tag, version, build)。

    ① /releases/latest 与 release 列表首项按创建时间排，Adoptium 给旧
    feature 版本补发热修时（jdk-21.0.9+10 创建于 jdk-21.0.13.1+2 之后）
    首项是旧版热修，取它等于降级（2026-11-29 实测）；② tags 端点不可用：
    temurin8-binaries 仓库历史 tag 排序被早期镜像 tag 污染（openjdk8uXXX-ga、
    日期 beta 混排），jdk8u 形状根本不进前 100。所以回到 releases 端点 +
    数值排序；per_page 取 30 而非 100——该端点带完整资产清单，一页上百条
    时单页 5MB+，国内网络 chunked 经常断流（本机实测）。
    """
    repo = f"adoptium/temurin{major}-binaries"
    headers = {"Authorization": f"token {GITHUB_TOKEN}"} if GITHUB_TOKEN else {}
    candidates: list[tuple[tuple, str, str, str]] = []
    try:
        for page in range(1, 5):
            response = http.get(
                f"https://api.github.com/repos/{repo}/releases?per_page=30&page={page}",
                timeout=30, headers=headers,
            )
            if 500 <= response.status_code <= 599:
                raise RetryableError(f"GitHub API 服务器错误: {response.status_code}")
            response.raise_for_status()
            data = response.json()
            if not isinstance(data, list):
                raise RetryableError(f"GitHub API 返回非列表（限流？）: {str(data)[:120]}")
            for rel in data:
                if rel.get("draft", False) or rel.get("prerelease", False):
                    continue
                tag = rel.get("tag_name") or ""
                parsed = _parse_tag(major, tag)
                if parsed:
                    version, build = parsed
                    candidates.append((_sort_key(major, version), tag, version, build))
            if len(data) < 30:
                break
    except requests.exceptions.Timeout as e:
        raise RetryableError(f"请求超时: {e}")
    except requests.exceptions.ConnectionError as e:
        raise RetryableError(f"网络连接错误: {e}")
    if not candidates:
        return None
    # 同 version 按 build 再排（原地重切时 +2 < +3）。
    best = max(candidates, key=lambda c: (c[0], tuple(int(x) for x in c[3].split("."))))
    return best[1], best[2], best[3]


def _jdk8_tuple(version: str) -> Optional[tuple[int]]:
    m = re.fullmatch(r"8u(\d+)", version)
    return (int(m.group(1)),) if m else None


def _version_newer(current: str, latest: str, major: int) -> bool:
    """latest 是否严格比 current 新（防 latest 指针滞后降级）。"""
    if major == 8:
        cur, new = _jdk8_tuple(current), _jdk8_tuple(latest)
        if cur is None or new is None:
            return latest != current
        return new > cur
    return compare_versions(current, latest)


def make_temurin_updater(major: int) -> Callable[[Dict[str, Any], Dict[str, Any], Path], Optional[Dict[str, Any]]]:
    """生成对应主版本号的更新函数（factory 让四个注册项共享同一份逻辑）。"""

    def update(package: dict[str, Any], _config: dict[str, Any], scm_file: Path) -> Optional[Dict[str, Any]]:
        content = package["content"]
        m = re.search(
            r'\(make-temurin-bin\s+' + str(major) + r'\s+"([^"]+)"\s+"([^"]+)"\s+"([0-9a-z]{52})"',
            content,
        )
        if not m:
            raise RetryableError("调用点 make-temurin-bin 字面量解析失败，包结构可能已改动")
        cur_version, cur_build, cur_hash = m.group(1), m.group(2), m.group(3)

        repo = f"adoptium/temurin{major}-binaries"
        found = _highest_release_tag(major)
        if not found:
            raise RetryableError("无法获取 GitHub release")
        tag, version, build = found
        print(f"     GitHub 最新 tag: {tag}")

        newer = _version_newer(cur_version, version, major)
        if not newer:
            if version == cur_version and build != cur_build:
                # 同 version 换 build 号：上游原地重切构建，也要重钉。
                print(f"     ℹ️  版本号未变但 build 号更新: {cur_build} → {build}")
            else:
                # 相同或更旧（latest 指针滞后/列表排序抖动），不动。
                return None

        if major == 8:
            tag_enc = f"jdk8u{version[2:]}-b{build}"
            asset_ver = f"{version}b{build}"
        else:
            tag_enc = f"jdk-{major}.{version}%2B{build}"
            asset_ver = f"{version}_{build}"
        url = (f"https://github.com/{repo}/releases/download/{tag_enc}/"
               f"OpenJDK{major}U-jdk_x64_linux_hotspot_{asset_ver}.tar.gz")
        print(f"     下载 URL: {url}")
        new_base32 = with_retry(
            get_base32_from_guix_download, url, max_retries=2, base_delay=5,
            timeout=600,
        )
        if not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32) or re.fullmatch(r"0{52}", new_base32):
            raise RetryableError("无法计算下载 hash")

        change = update_package_in_file(scm_file, package, version, new_base32)
        if change:
            # extra_replacements 被 common.changes 限在包块内按 count=1 应用，
            # 故 build "2" 这种四包共用的短字面量不会越块咬到别的 temurin
            # 调用点；顺序仍按 hash→build→version 逆特异性排列兜底。
            change["extra_replacements"] = [
                (f'"{cur_hash}"', f'"{new_base32}"'),
                (f'"{cur_build}"', f'"{build}"'),
                (f'"{cur_version}"', f'"{version}"'),
            ]
        return change

    update.__name__ = f"update_temurin{major}_bin"
    return update


update_temurin8_bin = make_temurin_updater(8)
update_temurin17_bin = make_temurin_updater(17)
update_temurin21_bin = make_temurin_updater(21)
update_temurin25_bin = make_temurin_updater(25)
