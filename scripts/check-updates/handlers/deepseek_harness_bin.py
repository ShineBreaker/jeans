# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""deepseek-harness-bin 特例处理器：tag 带不可推导的构建号。

发行仓是 dsh-tauri/deepseek-harness-pkg（第三方打包仓，主仓库是
deepseek-ai/deepseek-harness）。其 release tag 形如
`dsh-<version>-<run id>`，例如 dsh-0.3.0-rc.1-48976353676——run id
每次发版都变、无法从 version 推导。资产名不带版本号：
`deepseek-harness-pkg-linux.zip`。

`guix refresh` 只能把 URI 里的 version 段换掉，run id 字面量保持
旧值，重建 URL 必然 404。因此该包在 config.json 的
refresh_exclude 里，由本处理器负责：

1. 版本信号从 release 列表（时间倒序）取第一条 tag 形如
   `dsh-<version>-<run id>` 的 release；
2. URL 与 hash 按该 release 的真实 tag + 固定资产名算，不猜 run id；
3. 包定义 URI 里 version 由通用替换改写，run id 由
   extra_replacements 改写。

上游全是 alpha/rc 预发布，字符串不等式比较会把「上游回发 alpha」
误钉成降级——守卫按「数字段 + 阶段序（alpha < beta < rc < 正式）」
比较，新版本严格更大才更新。
"""
import re
from pathlib import Path
from typing import Any, Dict, Optional, Tuple

import common.http as http
from common.changes import update_package_in_file
from common.github import GITHUB_TOKEN
from common.hashing import get_base32_from_guix_download
from common.retry import RetryableError, with_retry
from common.versions import construct_download_url_from_uri

REPO = "dsh-tauri/deepseek-harness-pkg"
# 上游发布的资产名：不带版本号。
ASSET_NAME = "deepseek-harness-pkg-linux.zip"
TAG_RE = re.compile(r"^dsh-(.+)-(\d+)$")
# 从旧 URL 末尾取 run id（-<digits>/<资产名>）；包定义里的 URI 可能把
# run id 与资产名拆在相邻字符串字面量里，不能直接对 uri_expr 原文匹配连续串。
URL_RUNID_RE = re.compile(r"-(\d+)/" + re.escape(ASSET_NAME) + r"$")
STAGE_ORDER = {"alpha": 0, "beta": 1, "rc": 2}


def _version_key(version: str) -> Optional[Tuple[Tuple[int, ...], int, int]]:
    """把 0.3.0-rc.1 解析成 (数字段, 阶段序, 阶段数)；解析不了回 None。"""
    m = re.fullmatch(r"(\d+(?:\.\d+)*)(?:-(alpha|beta|rc)\.(\d+))?", version)
    if not m:
        return None
    nums = tuple(int(x) for x in m.group(1).split("."))
    stage = STAGE_ORDER[m.group(2)] if m.group(2) else 3
    stage_n = int(m.group(3)) if m.group(3) else 0
    return (nums, stage, stage_n)


def _is_newer(old: str, new: str) -> bool:
    """新版本严格大于旧版才更新；alpha/rc 尾缀按阶段序比，防回退误钉。"""
    old_key, new_key = _version_key(old), _version_key(new)
    if old_key is None or new_key is None:
        raise RetryableError(f"版本号不可解析，拒绝更新: {old!r} -> {new!r}")
    return new_key > old_key


def _latest_release() -> Tuple[str, str, str]:
    """从 release 列表取最新一条 dsh-<version>-<run id> release。

    返回 (tag, version, run id)。资产必须含固定名 ASSET_NAME——对不上
    就说明上游改了打包形状，此时更新会写出一个必然 404 的 URL。
    """
    headers = {}
    if GITHUB_TOKEN:
        headers["Authorization"] = f"token {GITHUB_TOKEN}"
    response = http.github_api_get(REPO, "releases?per_page=30", headers)
    if 500 <= response.status_code <= 599:
        raise RetryableError(f"GitHub API 服务器错误: {response.status_code}")
    if response.status_code != 200:
        raise RetryableError(f"取 release 列表失败: HTTP {response.status_code}")
    for item in response.json() or []:
        tag = item.get("tag_name") or ""
        m = TAG_RE.fullmatch(tag)
        if not m:
            continue
        names = [asset.get("name") or "" for asset in item.get("assets") or []]
        if ASSET_NAME not in names:
            raise RetryableError(
                f"release {tag} 里没有资产 {ASSET_NAME}: {names}")
        return tag, m.group(1), m.group(2)
    raise RetryableError("release 列表里找不到 dsh-<version>-<run id> 形状的 tag")


def update_deepseek_harness_bin(package: Dict[str, Any], _config: Dict[str, Any],
                                scm_file: Path) -> Optional[Dict[str, Any]]:
    """deepseek-harness-bin：GitHub release + run id 重写。"""
    # 旧 URL 中的 run id 段。URI 表达式里 run id 与资产名可以是分开的
    # 字符串字面量（当前包定义即 "-48976353676/" + "deepseek-...zip"），
    # 所以先拼出下载 URL 再取，替换时也只用 "-<runid>/" 这一小段。
    old_url = construct_download_url_from_uri(
        package.get("uri_expr") or "", package.get("version") or ""
    )
    old_runid_match = URL_RUNID_RE.search(old_url or "")
    if not old_runid_match:
        raise RetryableError(
            "包定义 URI 里找不到 -<run id>/deepseek-harness-pkg-linux.zip 段；"
            "请确认 uri 仍是 (string-append ... \"download/dsh-\" version "
            "\"-NNNN/...\")"
        )
    old_runid = old_runid_match.group(1)

    tag, version, runid = _latest_release()
    print(f"     GitHub 最新 release: {tag}")
    if not _is_newer(package["version"], version):
        return None

    url = f"https://github.com/{REPO}/releases/download/{tag}/{ASSET_NAME}"
    print(f"     资产: {ASSET_NAME}")
    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=300,
    )
    if (not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    change = update_package_in_file(scm_file, package, version, new_base32)
    if not change:
        return None
    if old_runid != runid:
        old_frag = f"-{old_runid}/"
        new_frag = f"-{runid}/"
        if old_frag not in (package.get("content") or ""):
            raise RetryableError(
                f"包定义文本里找不到 run id 片段 {old_frag}，无法改写 URI"
            )
        change["extra_replacements"] = [(old_frag, new_frag)]
    return change
