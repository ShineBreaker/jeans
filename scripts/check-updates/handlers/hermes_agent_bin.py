# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""hermes-agent-bin 特例处理器：Nous Research 自家 R2 桶上的 Hermes AppImage。

上游只在 hermes-assets.nousresearch.com 发产物（GitHub release 一个资产都不
带），stable 通道的 electron-builder generic 清单是唯一版本信号：

    https://hermes-assets.nousresearch.com/releases/linux/stable/stable-linux.yml

这个清单只在 stable 版发布且两个架构的安装 smoke 都通过后才移动，正是我们要
跟的信号。三点必须留在处理器里、不能交给通用流程：

1. **归档 tag 目录与 version 无关**。清单 url 形如
   /releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage
   ——目录名是提升出这个 stable 版本的 rc 候选 tag，不能由 version 重建，
   每一次发版都可能换。包定义的 URI 把当前 tag 写成字面量，这里用
   extra_replacements（``change["extra_replacements"]``）连同 version 一起改写。
2. **地址与文件名必须自证**。只认自家域，文件名里的版本 token 必须等于清单
   version；url 指向别处或名字对不上就失败，宁可不更新，也不把包钉到陌生
   地址。
3. **同版本换了归档 tag 也算重钉**。上游用同一个 version 重切构建时，清单
   version 不变而 tag 目录与字节都变；只比 version 的更新器会永久停在旧
   hash 上，构建随即 mismatch。

hash 一律按清单给出的 URL 现算（1.9 GB 的产物，超时给到 1800 s）；清单里
折行的 sha512 本处理器不消费——包里钉的是 sha256。
"""
import re
from pathlib import Path
from typing import Any, Dict, Optional, Tuple

import requests

from common.changes import update_package_in_file
from common.hashing import get_base32_from_guix_download
from common.http import ensure_public_http_url, get
from common.retry import RetryableError, with_retry
from common.versions import compare_versions

HOST = "https://hermes-assets.nousresearch.com"
MANIFEST_URL = HOST + "/releases/linux/stable/stable-linux.yml"
# 清单里的资产地址必须落在自家桶下；指向别的主机时宁可失败。
ASSET_PREFIX = "/releases/tag/"
# 形如 /releases/tag/<archive-tag>/HermesBundled-<version>-linux-x86_64.AppImage
ASSET_RE = re.compile(
    r"^/releases/tag/(?P<tag>[^/]+)/"
    r"HermesBundled-(?P<version>[0-9A-Za-z.+_-]+)-linux-x86_64\.AppImage$"
)
# stable 通道的 version 是纯点分数字（canary/commit 构建带 + 后缀，不进 stable 清单）。
VERSION_RE = re.compile(r"^[0-9]+(?:\.[0-9]+)+$")


def _fetch(url: str) -> requests.Response:
    """GET 一次（公网校验走 common.http），可重试错误抛 RetryableError。"""
    try:
        response = get(ensure_public_http_url(url), timeout=60)
    except requests.exceptions.Timeout as e:
        raise RetryableError(f"请求超时: {e}")
    except requests.exceptions.ConnectionError as e:
        raise RetryableError(f"网络连接错误: {e}")
    if 500 <= response.status_code <= 599:
        raise RetryableError(f"HTTP {response.status_code}")
    return response


def _parse_manifest(text: str) -> Tuple[str, str]:
    """stable-linux.yml → (version, 站内 AppImage 路径)。

    只扫行不引 YAML：CI 只装 requests，且这里用到的字段固定。缺 version 或
    找不到 x86_64 AppImage 条目一律视为清单结构不符，抛 RetryableError 而不是
    把空值写进包定义。清单里的 sha512 是折行写法（值在下一行），本处理器不用
    它——hash 一律按 URL 现算。
    """
    version = ""
    entries = []
    current = None
    in_files = False

    for raw in text.splitlines():
        line = raw.rstrip()
        if not line or line.lstrip().startswith("#"):
            continue
        if line.startswith("version:"):
            version = line.split(":", 1)[1].strip().strip("'\"")
        elif re.match(r"^files:\s*$", line):
            in_files = True
        elif re.match(r"^[A-Za-z]", line):
            # 顶格键：files 段结束
            in_files = False
        elif in_files:
            matched = re.match(r"^\s*-\s+url:\s*(\S+)\s*$", line)
            if matched:
                current = {"url": matched.group(1).strip("'\"")}
                entries.append(current)
                continue
            field = re.match(r"^\s+(sha512|size):", line)
            if field:
                # 值可能是下一行的折行块，本处理器不消费；只要不把它当成新条目。
                continue

    if not VERSION_RE.match(version):
        raise RetryableError(f"清单版本号形状异常: {version!r}")
    for entry in entries:
        url = entry.get("url", "")
        # 清单给的是站内路径（/releases/tag/...）；出现绝对地址只接受自家主机。
        if url.startswith(HOST):
            path = url[len(HOST):]
        elif url.startswith(ASSET_PREFIX):
            path = url
        else:
            raise RetryableError(f"AppImage 地址不在自家桶下: {url[:120]}")
        match = ASSET_RE.match(path)
        if not match:
            raise RetryableError(f"清单里的 AppImage 路径形状不符: {path[:120]}")
        if match["version"] != version:
            raise RetryableError(
                f"清单 version {version!r} 与文件名版本 {match['version']!r} 不一致"
            )
        return version, path
    raise RetryableError("清单里没有 x86_64 AppImage 条目")


def _archive_tag(path: str) -> Optional[str]:
    """站内 AppImage 路径 → 归档 tag 目录名（releases/tag/<tag>/）。"""
    match = ASSET_RE.match(path)
    return match["tag"] if match else None


def _pinned_tag(package: Dict[str, Any]) -> Optional[str]:
    """从包块原文取当前写死的归档 tag（URI 里的 releases/tag/<tag>/ 字面量）。"""
    match = re.search(r'releases/tag/([^/"\s]+)/', package.get("content", ""))
    return match.group(1) if match else None


def update_hermes_agent_bin(package: Dict[str, Any], _config: Dict[str, Any],
                            scm_file: Path) -> Optional[Dict[str, Any]]:
    """Hermes Agent：stable 清单定版本与归档 tag，hash 一律现算。"""
    response = _fetch(MANIFEST_URL)
    response.raise_for_status()
    latest, path = _parse_manifest(response.text)
    url = HOST + path
    new_tag = _archive_tag(path)
    old_tag = _pinned_tag(package)
    print(f"     更新清单: {latest}  tag={new_tag}  {url}")

    newer = compare_versions(package["version"], latest)
    if not newer and (not new_tag or new_tag == old_tag):
        return None

    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=1800,
    )
    if (not new_base32
            or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    change = update_package_in_file(scm_file, package, latest, new_base32)
    if not change:
        return None
    if new_tag and old_tag and new_tag != old_tag:
        # 归档目录随每次发版换名；extra_replacements 被 common.changes 限在
        # 包块内 count=1 应用。
        change["extra_replacements"] = [(old_tag, new_tag)]
    print(f"     {'🆕 新版本' if newer else '🔄 重钉归档 tag'}: {latest} ({new_tag})")
    return change
