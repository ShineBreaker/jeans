# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""piliplus-bin 特例处理器：release 资产名带不可推导的构建号。

上游 tag 是纯版本号（2.2.1），Linux 资产文件名却是
`PiliPlus_linux_<version>+<build>_amd64.deb`，其中构建号（2.2.1 → +5655）
每次发布都变、无法从版本推导：

    2.2.0 +5580   2.2.0.1 +5590   2.2.0.2 +5598   2.2.1 +5655

`guix refresh` 的 github updater 只做 `string-replace-substring` 换版本号
（guix/import/github.scm 的 updated-url），重建出的
`PiliPlus_linux_2.2.2+5655_amd64.deb` 必然 404，`-u` 在下载算 hash 时失败。
因此该包在 config.json 的 refresh_exclude 里，由本处理器负责：

1. 版本信号仍走 `/releases/latest`，版本号 = tag。上游把 `-pre` 预发布也当普通
   release 发，但资产名里的版本段是去掉后缀的本体（tag 2.2.2-pre2 →
   `PiliPlus_linux_2.2.2+5726_amd64.deb`），所以匹配置信看本体；
2. 从该 release 的资产列表取实际的 `PiliPlus_linux_<base>+<build>_amd64.deb`，
   URL 与 hash 都按真实文件名算，不猜构建号；
3. 包定义里 URI 用 `(string-append ".../download/" version
   "/PiliPlus_linux_<base>+<build>_amd64.deb")`：tag 走 version 变量，文件名
   字面量由 extra_replacements 整名改写。

资产名形状一旦变化（改前缀、去掉构建号、换架构名），这里直接报错而不是
静默拼出一个 404 URL——版本写进、URL 没写进的那种半截更新比失败更难查。
"""
import re
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import common.http as http
from common.changes import update_package_in_file
from common.github import GITHUB_TOKEN, get_latest_github_release
from common.hashing import get_base32_from_guix_download
from common.retry import RetryableError, with_retry
from common.versions import compare_versions, normalize_tag_to_version

REPO = "bggRGjQaUbCoE/PiliPlus"
# 上游发布的资产名：PiliPlus_linux_<version>+<build>_amd64.deb
ASSET_RE = re.compile(r"^PiliPlus_linux_([0-9][^/]*)_amd64\.deb$")
# 包定义 URI 里写死的资产文件名字面量（PiliPlus_linux_<base>+<build>_amd64.deb）。
URI_ASSET_RE = re.compile(r"PiliPlus_linux_[0-9][^\"/\s]*?_amd64\.deb")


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


def _linux_deb_asset(names: List[str], version: str) -> Tuple[str, str]:
    """从资产名列表挑出 Linux amd64 deb，返回 (文件名, 构建号后缀)。

    SUFFIX 形如 "+5655_amd64.deb"。资产文件名里的版本段必须等于 tag 的本体
    （去掉 `-pre` 等预发布后缀：2.2.2-pre2 → PiliPlus_linux_2.2.2+5726）——
    对不上就说明版本信号与产物不同步，此时更新会写出一个必然 404 的 URL。
    """
    debs = [name for name in names if ASSET_RE.fullmatch(name)]
    if not debs:
        raise RetryableError(f"release 里没有 Linux amd64 deb 资产: {names}")
    if len(debs) > 1:
        raise RetryableError(f"release 里有多个 Linux amd64 deb 资产: {debs}")
    name = debs[0]
    base = version.split("-", 1)[0]
    prefix = f"PiliPlus_linux_{base}"
    if not name.startswith(prefix + "+"):
        raise RetryableError(
            f"资产名 {name} 与 tag 版本 {version} 对不上（期望以 {prefix}+ 开头）"
        )
    return name, name[len(prefix):]


def update_piliplus_bin(package: Dict[str, Any], config: Dict[str, Any],
                        scm_file: Path) -> Optional[Dict[str, Any]]:
    """piliplus-bin：GitHub release + 资产名里的构建号重写。"""
    include_pre = package["name"] in (config.get("check_pre_release") or [])
    tag = get_latest_github_release(REPO, include_pre_release=include_pre)
    if not tag:
        raise RetryableError("无法获取 GitHub release")
    version = normalize_tag_to_version(tag)
    print(f"     GitHub 最新 release: {tag}")
    if not compare_versions(package["version"], version):
        return None

    asset, _suffix = _linux_deb_asset(_release_assets(tag), version)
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
            "包定义 URI 里找不到 PiliPlus_linux_<ver>+<build>_amd64.deb 字面量；"
            "请确认 uri 仍是 (string-append ... version \"/\" "
            "\"PiliPlus_linux_<file>\")"
        )
    if old_asset.group(0) != asset:
        change["extra_replacements"] = [(old_asset.group(0), asset)]
    return change
