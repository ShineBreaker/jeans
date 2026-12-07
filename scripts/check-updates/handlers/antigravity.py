# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""antigravity 特例处理器：GCS 桶里的桌面预编译 tarball。

上游不发 GitHub release，Linux 桌面版只挂在

    storage.googleapis.com/antigravity-public/antigravity-hub/
        <semver>-<构建号>/linux-x64/Antigravity.tar.gz

桶关闭了对象列表（匿名 caller 401），guix refresh 对这种源没有 updater。能
当版本信号的机器接口有两个：

1. electron-builder 的清单（hub-auto-updater 服务上的
   ``manifest/latest-x64-linux.yml``）——里面只列 AppImage 与 .deb，tar.gz
   要自己按目录名拼出来；
2. 官方下载页 https://antigravity.google/download/ 的 ``<a href>``——服务端
   渲染，直接给出各平台完整 GCS 地址（含构建号），linux-x64 那条就是包里
   固定的 Antigravity.tar.gz。

本处理器用第 2 个：它描述的就是我们要的那个产物，链接形状（域名 + 目录 +
文件名）直接对应包定义里的 URI；清单那条要两步推导，上游改产物名时错误信号
更间接。

版本号取目录名全段（2.38.0-4725664708952064）：构建号每次构建都变、与
semver 无关，只有把它也写进 version，URI 才能由 version 完整重建（包定义里
不需要第二处字面量）。由此推出三条判定：

- semver 变大 → 升级；
- semver 不变、构建号不同 → 上游重切构建，视作新版本重钉（沿用 workbuddy
  的「同版本重钉」结论，字节可能完全不同）；
- semver 变小 → 忽略，防下载页缓存回吐旧版本把包降级。
"""
import re
from pathlib import Path
from typing import Any, Dict, Optional, Tuple

import requests

from common.changes import update_package_in_file
from common.hashing import get_base32_from_guix_download
from common.http import ensure_public_http_url, get
from common.retry import RetryableError, with_retry

DOWNLOAD_PAGE = "https://antigravity.google/download/"
HUB_PREFIX = "https://storage.googleapis.com/antigravity-public/antigravity-hub/"
TARBALL_SUFFIX = "/linux-x64/Antigravity.tar.gz"
# 目录名形状：<数字段 semver>-<构建号>。构建号是十几位的十进制整数。
TOKEN_RE = re.compile(r"^([0-9]+(?:\.[0-9]+)+)-([0-9]{6,})$")
LINK_RE = re.compile(
    re.escape(HUB_PREFIX) + r"([0-9][^/\"'\s<>]*)" + re.escape(TARBALL_SUFFIX)
)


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


def _split_token(token: str) -> Tuple[Tuple[int, ...], int]:
    """目录名 → (semver 数字段, 构建号)；形状不符直接报错。"""
    matched = TOKEN_RE.fullmatch(token)
    if not matched:
        raise RetryableError(f"构建目录名形状异常: {token!r}")
    semver = tuple(int(part) for part in matched.group(1).split("."))
    return semver, int(matched.group(2))


def _cmp_semver(left: Tuple[int, ...], right: Tuple[int, ...]) -> int:
    """点分数字段比较，短的一方按 0 补齐（2.38 == 2.38.0）。"""
    width = max(len(left), len(right))
    left = left + (0,) * (width - len(left))
    right = right + (0,) * (width - len(right))
    return (left > right) - (left < right)


def _latest_token(html: str) -> str:
    """从下载页里取 linux-x64 tarball 的目录名；多个时取最高的一组。"""
    tokens = set(LINK_RE.findall(html))
    if not tokens:
        raise RetryableError(
            "下载页里没找到 linux-x64 的 Antigravity.tar.gz 链接，"
            "页面结构可能已改"
        )
    return max(tokens, key=_split_token)


def _should_update(current: str, latest: str) -> bool:
    """是否需要更新：semver 升高、或同 semver 换了构建号。"""
    current_semver, current_build = _split_token(current)
    latest_semver, latest_build = _split_token(latest)
    order = _cmp_semver(latest_semver, current_semver)
    if order < 0:
        return False
    if order > 0:
        return True
    return latest_build != current_build


def update_antigravity(package: Dict[str, Any], _config: Dict[str, Any],
                       scm_file: Path) -> Optional[Dict[str, Any]]:
    """antigravity：官方下载页定版本，GCS 上的 tarball 现算 hash。"""
    response = _fetch(DOWNLOAD_PAGE)
    response.raise_for_status()
    latest = _latest_token(response.text)
    print(f"     下载页最新构建: {latest}")

    if not _should_update(package["version"], latest):
        return None

    url = HUB_PREFIX + latest + TARBALL_SUFFIX
    # 215 MiB：与 qoder/workbuddy 同量级，给足超时。
    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=900,
    )
    if (not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    print(f"     🆕 新版本: {latest}")
    return update_package_in_file(scm_file, package, latest, new_base32)
