# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""flclash-bin 特例处理器：pre-release tag 与资产文件名的 +/. 差异。

FlClash 的预发布 tag 用 ``v<version>``，但资产文件名把版本里的 ``+``
写成 ``.``（例如 tag ``v0.9.8-pre.1+2`` 对应
``FlClash-0.9.8-pre.1.2-linux-amd64.deb``）。包定义 URI 的 tag 段用
``version`` 变量、文件名段用字面量：

    (string-append ".../download/v" version
                   "/FlClash-<asset-version>-linux-amd64.deb")

因此 guix refresh 只换版本号时，文件名仍停留在旧值，必然 404；该包进了
config.json 的 refresh_exclude，由本处理器按 release 的实际资产名更新
版本、hash 与文件名。资产名形状对不上 tag 版本时直接报错，不猜 URL。
"""
import re
from pathlib import Path
from typing import Any, Dict, List, Optional

import common.http as http
from common.changes import update_package_in_file
from common.github import GITHUB_TOKEN, get_latest_github_release
from common.hashing import get_base32_from_guix_download
from common.retry import RetryableError, with_retry
from common.versions import compare_versions, normalize_tag_to_version

REPO = "concord-net/FlClash"
ASSET_RE = re.compile(r"^FlClash-(?P<version>[0-9][0-9A-Za-z.+_-]*)-linux-amd64\.deb$")
URI_ASSET_RE = re.compile(r"FlClash-[0-9][^\"/\s]*-linux-amd64\.deb")


def _release_assets(tag: str) -> List[str]:
    """取 TAG 这个 release 的资产文件名列表。"""
    headers = {}
    if GITHUB_TOKEN:
        headers["Authorization"] = f"token {GITHUB_TOKEN}"
    response = http.github_api_get(REPO, f"releases/tags/{tag}", headers)
    if 500 <= response.status_code <= 599:
        raise RetryableError(f"GitHub API 服务器错误: {response.status_code}")
    if response.status_code != 200:
        raise RetryableError(f"取 release {tag} 失败: HTTP {response.status_code}")
    data = response.json()
    return [asset.get("name") or "" for asset in data.get("assets") or []]


def _linux_amd64_deb(names: List[str], version: str) -> str:
    """从资产名列表挑出 Linux amd64 deb，并校验文件名版本。

    文件名里的版本是 tag 版本把 ``+`` 换成 ``.``：0.9.8-pre.1+2 →
    0.9.8-pre.1.2；稳定版 0.9.7 不变。对不上说明版本信号与产物不同步。
    """
    expected = version.replace("+", ".")
    debs = []
    for name in names:
        match = ASSET_RE.fullmatch(name)
        if match:
            debs.append((match["version"], name))
    if not debs:
        raise RetryableError(f"release 里没有 Linux amd64 deb 资产: {names}")
    if len(debs) > 1:
        raise RetryableError(f"release 里有多个 Linux amd64 deb 资产: {debs}")
    asset_version, name = debs[0]
    if asset_version != expected:
        raise RetryableError(
            f"资产名 {name} 与 tag 版本 {version} 对不上（期望版本段 {expected}）"
        )
    return name


def update_flclash_bin(package: Dict[str, Any], config: Dict[str, Any],
                       scm_file: Path) -> Optional[Dict[str, Any]]:
    """flclash-bin：GitHub release + 按实际资产名重写文件名。"""
    include_pre = package["name"] in (config.get("check_pre_release") or [])
    tag = get_latest_github_release(REPO, include_pre_release=include_pre)
    if not tag:
        raise RetryableError("无法获取 GitHub release")
    version = normalize_tag_to_version(tag)
    print(f"     GitHub 最新 release: {tag}")
    if not compare_versions(package["version"], version):
        return None

    asset = _linux_amd64_deb(_release_assets(tag), version)
    url = f"https://github.com/{REPO}/releases/download/{tag}/{asset}"
    print(f"     资产: {asset}")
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
    old_asset = URI_ASSET_RE.search(package.get("uri_expr") or "")
    if not old_asset:
        raise RetryableError(
            "包定义 URI 里找不到 FlClash-<version>-linux-amd64.deb 字面量；"
            "请确认 uri 仍是 (string-append ... version \"/\" \"FlClash-<file>\")"
        )
    if old_asset.group(0) != asset:
        change["extra_replacements"] = [(old_asset.group(0), asset)]
    return change
