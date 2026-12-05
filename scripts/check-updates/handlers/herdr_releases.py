# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""Herdr 桌面套件（app + core）特例处理器：上游只经自家发布服务发布，没有 GitHub release。

两个独立的版本线，各一份清单：

    https://releases.herdr.dev/app/latest.json   → app/<ver>/herdr-app-linux-x86_64.tar.gz
    https://releases.herdr.dev/core/latest.json  → core/<ver>/herdr-core-linux-x86_64.tar.gz

URI 都可由 version 重建，`update_package_in_file` 只改 version 与 base32；清单里的
sha256 与 tarball 一致，但 hash 仍下载现算（与 crommacode 同口径）。同版本不重钉：
清单没有字节级信号，无从判断上游是否原地重传，宁可下一版再收。

协议代际（这条比版本号更重要）：app 的 src/hc.rs `GENERATION` 与 core 清单的
`generation` 必须相等——core 更新一代，app 的 `hc::check()` 就报 Mismatch::Newer
并拒绝使用它；app 更新一代而 core 太旧则是 TooOld。所以两侧都设了闸门，跨代际时
让更新失败、由人同时升两个包并改下面的常量：

+ core：清单 generation != GENERATION → 拒绝。
+ app：core 线还在旧代际（core/latest.json 的 generation != GENERATION）→ 拒绝；
  新版要求 `core_min` 高于 core 线最新发布版本（app 要一个拿不到的 core）→ 拒绝。

失败以非 RetryableError 抛出，update_versions 会把它记成该包的失败（CI 开 issue），
而不是悄悄停在旧版本。
"""
from pathlib import Path
from typing import Any, Dict, Optional

import requests

from common.changes import update_package_in_file
from common.hashing import get_base32_from_guix_download
from common.http import ensure_public_http_url, get
from common.retry import RetryableError, with_retry
from common.versions import compare_versions

APP_MANIFEST_URL = "https://releases.herdr.dev/app/latest.json"
CORE_MANIFEST_URL = "https://releases.herdr.dev/core/latest.json"
# 只认自家发布域：清单给出别处地址时宁可失败，也不把包钉到陌生主机。
APP_PREFIX = "https://releases.herdr.dev/app/"
CORE_PREFIX = "https://releases.herdr.dev/core/"
APP_ASSET = "herdr-app-linux-x86_64.tar.gz"
CORE_ASSET = "herdr-core-linux-x86_64.tar.gz"
PLATFORM = "linux-x86_64"
# app 的 src/hc.rs GENERATION 与 core 清单的 generation（2026-12-05：app 0.1.20 /
# core 0.1.23 都是 1）。上游换代际时手工改这里，并同时升级两个包。
GENERATION = 1


def _get_json(url: str) -> Dict[str, Any]:
    try:
        response = get(ensure_public_http_url(url), timeout=30)
    except requests.exceptions.Timeout as e:
        raise RetryableError(f"请求超时: {e}")
    except requests.exceptions.ConnectionError as e:
        raise RetryableError(f"网络连接错误: {e}")
    if 500 <= response.status_code <= 599:
        raise RetryableError(f"HTTP {response.status_code}")
    response.raise_for_status()
    try:
        payload = response.json()
    except ValueError as e:
        raise RetryableError(f"清单不是 JSON: {e}")
    if not isinstance(payload, dict):
        raise RetryableError("清单不是 JSON 对象")
    return payload


def _target(payload: Dict[str, Any], prefix: str, asset: str) -> tuple[str, str]:
    """取 (version, tarball URL)，并校验 URL 在自家发布域、资产名对得上。"""
    try:
        version = payload["version"]
        tarball = payload["targets"][PLATFORM]["url"]
    except (KeyError, TypeError) as e:
        raise RetryableError(f"清单结构不符合预期: {e}")
    if not isinstance(version, str) or not version:
        raise RetryableError(f"清单版本号异常: {version!r}")
    if (not isinstance(tarball, str)
            or not tarball.startswith(prefix)
            or not tarball.endswith("/" + asset)):
        raise RetryableError(f"清单给出了发布域之外的地址: {str(tarball)[:80]}")
    return version, tarball


def _generation_error(found: Any, wider: str) -> str:
    return (f"herdr 协议代际对不上：清单 generation={found!r}，本通道按 {GENERATION} 配对。"
            f"app 的 src/hc.rs GENERATION 与 core 清单 generation 必须相等，跨代际的 core "
            f"会被 app 拒绝（Mismatch::Newer）。处理：{wider}，把 "
            f"handlers/herdr_releases.py 的 GENERATION 改成新值，再重跑。")


def _pin(package: Dict[str, Any], scm_file: Path, version: str, tarball: str,
         label: str) -> Optional[Dict[str, Any]]:
    print(f"     {label} 最新版: {version}")
    if not compare_versions(package["version"], version):
        return None
    # 与 zcode/crommacode 一致：大文件慢速 CDN 给足超时余量。
    new_base32 = with_retry(
        get_base32_from_guix_download, tarball, max_retries=2, base_delay=5,
        timeout=600,
    )
    if (not new_base32
            or not isinstance(new_base32, str)
            or len(new_base32) != 52):
        raise RetryableError("无法计算下载 hash")
    return update_package_in_file(scm_file, package, version, new_base32)


def update_herdr_core_bin(package: Dict[str, Any], config: Dict[str, Any],
                          scm_file: Path) -> Optional[Dict[str, Any]]:
    """读 core/latest.json，版本变高且仍在同一协议代际时重钉版本与 hash。"""
    payload = _get_json(CORE_MANIFEST_URL)
    version, tarball = _target(payload, CORE_PREFIX, CORE_ASSET)
    generation = payload.get("generation")
    if generation != GENERATION:
        raise RuntimeError(_generation_error(generation, "同时升级 herdr-app-bin 与 herdr-core-bin"))
    return _pin(package, scm_file, version, tarball, "Herdr core")


def update_herdr_app_bin(package: Dict[str, Any], config: Dict[str, Any],
                         scm_file: Path) -> Optional[Dict[str, Any]]:
    """读 app/latest.json；核心线能配对（同代际、core_min 可达）时才重钉版本与 hash。"""
    payload = _get_json(APP_MANIFEST_URL)
    version, tarball = _target(payload, APP_PREFIX, APP_ASSET)

    core = _get_json(CORE_MANIFEST_URL)
    core_version, _ = _target(core, CORE_PREFIX, CORE_ASSET)
    generation = core.get("generation")
    if generation != GENERATION:
        raise RuntimeError(_generation_error(generation, "同时升级 herdr-app-bin 与 herdr-core-bin"))

    core_min = payload.get("core_min")
    if core_min is not None:
        if not isinstance(core_min, str) or not core_min:
            raise RetryableError(f"清单 core_min 异常: {core_min!r}")
        if compare_versions(core_version, core_min):
            raise RuntimeError(
                f"Herdr {version} 要求 core>={core_min}，而 core 线最新只有 {core_version}："
                f"上游 app 先于 core 发布。等 core 发布后重跑；若是代际变更，按 "
                f"handlers/herdr_releases.py 顶部说明同时升级两个包。")

    return _pin(package, scm_file, version, tarball, "Herdr 桌面版")
