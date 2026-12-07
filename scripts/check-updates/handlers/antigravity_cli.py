# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""antigravity-cli 特例处理器：官方 installer 用的平台清单。

上游不发 GitHub release，Antigravity CLI 的二进制由官方安装脚本从

    antigravity-cli-auto-updater-974169037036.us-central1.run.app/
        manifests/linux_amd64.json

取 ``{version, url, sha512}``；url 指向 GCS 上的
``antigravity-cli/<semver>-<构建号>/linux-x64/cli_linux_x64.tar.gz``。
guix refresh 对这种源没有 updater，here 是唯一能拿到版本的机器接口。

与 antigravity（桌面包）同样的版本约定：把目录名整段当 Guix 版本，
URI 才能由 version 完整重建；清单里的 ``version`` 只用来校验 url 里的
semver 段是不是同一个版本（对不上说明清单半新半旧，宁可失败）。

清单还带 ``sha512``：它校验的是上游发布的那个 tar.gz，而 Guix 要的是该
文件的 NAR base32。两者不能互换，所以 hash 仍从实际下载的字节算；sha512
只在形状不对时报警——真正的护栏是之后 CI 的 guix build。
"""
import json
import re
from pathlib import Path
from typing import Any, Dict, Optional, Tuple

import requests

from common.changes import update_package_in_file
from common.hashing import get_base32_from_guix_download
from common.http import ensure_public_http_url, get
from common.retry import RetryableError, with_retry

MANIFEST_URL = (
    "https://antigravity-cli-auto-updater-974169037036.us-central1.run.app"
    "/manifests/linux_amd64.json"
)
ASSET_PREFIX = (
    "https://storage.googleapis.com/antigravity-public/antigravity-cli/"
)
TARBALL = "/linux-x64/cli_linux_x64.tar.gz"
# 与 handlers/antigravity.py 相同的目录名形状：<semver>-<构建号>。
TOKEN_RE = re.compile(r"^([0-9]+(?:\.[0-9]+)+)-([0-9]{6,})$")
SHA512_RE = re.compile(r"^[0-9a-f]{128}$")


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


def _parse_manifest(text: str) -> Tuple[str, str, str]:
    """清单 JSON → (目录名, tarball url, sha512)。

    目录名从 url 里取（清单的 version 是裸 semver，不含构建号）。url 不在
    自家 GCS 前缀下、或 semver 段与 version 不一致时直接失败：写进包定义
    会是必然 404 或指到陌生地址。
    """
    try:
        data = json.loads(text)
    except ValueError as e:
        raise RetryableError(f"清单不是合法 JSON: {e}")
    if not isinstance(data, dict):
        raise RetryableError("清单顶层不是对象")

    version = str(data.get("version") or "")
    url = str(data.get("url") or "")
    sha512 = str(data.get("sha512") or "").lower()

    if not url.startswith(ASSET_PREFIX):
        raise RetryableError(f"清单 url 不在自家 GCS 前缀下: {url[:120]}")
    if not url.endswith(TARBALL):
        raise RetryableError(f"清单 url 不是 Linux x64 tarball: {url[:120]}")

    token = url[len(ASSET_PREFIX):].split("/", 1)[0]
    matched = TOKEN_RE.fullmatch(token)
    if not matched:
        raise RetryableError(f"构建目录名形状异常: {token!r}")
    if not version or not re.fullmatch(r"[0-9]+(?:\.[0-9]+)+", version):
        raise RetryableError(f"清单 version 形状异常: {version!r}")
    if matched.group(1) != version:
        raise RetryableError(
            f"清单 version {version} 与 url 里的 semver {matched.group(1)} 不一致"
        )
    if not SHA512_RE.fullmatch(sha512):
        print(f"     ⚠️  清单 sha512 形状异常，忽略: {sha512[:16]}")

    return token, url, sha512


def _split_token(token: str) -> Tuple[Tuple[int, ...], int]:
    """目录名 → (semver 数字段, 构建号)；形状不符直接报错。"""
    matched = TOKEN_RE.fullmatch(token)
    if not matched:
        raise RetryableError(f"构建目录名形状异常: {token!r}")
    semver = tuple(int(part) for part in matched.group(1).split("."))
    return semver, int(matched.group(2))


def _cmp_semver(left: Tuple[int, ...], right: Tuple[int, ...]) -> int:
    """点分数字段比较，短的一方按 0 补齐。"""
    width = max(len(left), len(right))
    left = left + (0,) * (width - len(left))
    right = right + (0,) * (width - len(right))
    return (left > right) - (left < right)


def _should_update(current: str, latest: str) -> bool:
    """semver 升高、或同 semver 换了构建号（上游重切）都算更新。"""
    current_semver, current_build = _split_token(current)
    latest_semver, latest_build = _split_token(latest)
    order = _cmp_semver(latest_semver, current_semver)
    if order < 0:
        return False
    if order > 0:
        return True
    return latest_build != current_build


def update_antigravity_cli(package: Dict[str, Any], _config: Dict[str, Any],
                           scm_file: Path) -> Optional[Dict[str, Any]]:
    """antigravity-cli：平台清单定版本与地址，hash 从实际字节现算。"""
    response = _fetch(MANIFEST_URL)
    response.raise_for_status()
    latest, url, _sha512 = _parse_manifest(response.text)
    print(f"     平台清单最新构建: {latest}")

    if not _should_update(package["version"], latest):
        return None

    # 318 MiB 的单文件：给足超时。
    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=900,
    )
    if (not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    print(f"     🆕 新版本: {latest}")
    return update_package_in_file(scm_file, package, latest, new_base32)
