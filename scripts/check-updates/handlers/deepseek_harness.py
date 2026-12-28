# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""deepseek-harness 系特例处理器：官方桌面 AppImage（及其中打包的 dsh 运行时）。

官方分发站（download.deepseek.com）只发滚动命名的 AppImage：
`https://download.deepseek.com/desktop/dsh-latest-linux-x64.AppImage`（无版本号），
带版本号的稳定地址与版本号只出现在 electron-updater 的 generic feed 里：

    https://download.deepseek.com/dsh-desk/feeds/linux-x64/stable-linux.yml

feed 的 `version` 即包版本（`0.4.0-rc.1` 这类，含 rc 预发布），`path` 是
带版本 URL `.../stable/deepseek-harness-<version>-linux-x86_64.AppImage`，
与包定义里的 URI 模板一致——版本由通用替换改写，不需要 extra_replacements。

两个包共用同一份源与同一个处理器：

  - deepseek-harness-desktop-bin：官方 Electron 桌面版整包；
  - deepseek-harness-bin：同一 AppImage 里 app.asar 的 dsh 运行时（CLI）。

上游全是 rc 预发布，字符串不等式比较会把回发旧版误钉成降级——守卫按
「数字段 + 阶段序（alpha < beta < rc < 正式）」比较，严格更大才更新。
"""
import re
from pathlib import Path
from typing import Any, Dict, Optional, Tuple

import requests

from common.changes import update_package_in_file
from common.hashing import get_base32_from_guix_download
from common.http import ensure_public_http_url, get
from common.retry import RetryableError, with_retry

FEED_URL = ("https://download.deepseek.com/dsh-desk/feeds/linux-x64/"
            "stable-linux.yml")
URL_TEMPLATE = ("https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/"
                "deepseek-harness-{version}-linux-x86_64.AppImage")
STAGE_ORDER = {"alpha": 0, "beta": 1, "rc": 2}


def _version_key(version: str) -> Optional[Tuple[Tuple[int, ...], int, int]]:
    """把 0.4.0-rc.1 解析成 (数字段, 阶段序, 阶段数)；解析不了回 None。"""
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


def _latest_version() -> str:
    """从官方更新 feed 读版本号，并确认 feed 的资产地址与包定义模板一致。"""
    try:
        response = get(ensure_public_http_url(FEED_URL), timeout=60)
    except requests.exceptions.Timeout as e:
        raise RetryableError(f"请求超时: {e}")
    except requests.exceptions.ConnectionError as e:
        raise RetryableError(f"网络连接错误: {e}")
    if 500 <= response.status_code <= 599:
        raise RetryableError(f"HTTP {response.status_code}")
    if response.status_code != 200:
        raise RetryableError(f"取更新 feed 失败: HTTP {response.status_code}")

    version_match = re.search(r"^version:\s*(\S+)\s*$", response.text, re.M)
    if not version_match:
        raise RetryableError("更新 feed 里找不到 version 字段")
    version = version_match.group(1).strip("'\"")

    # feed 的 path 与包定义 URI 模板必须一致；对不上说明上游改了 URL 形状，
    # 此时更新会写出 404 URL，宁可这轮失败也不落盘。
    path_match = re.search(r"^path:\s*>-?\s*\n\s+(\S+)\s*$", response.text, re.M)
    if not path_match:
        raise RetryableError("更新 feed 里找不到 path 资产地址")
    expected = URL_TEMPLATE.format(version=version)
    if path_match.group(1) != expected:
        raise RetryableError(
            f"更新 feed 的 path 与包定义模板不一致: {path_match.group(1)}")
    return version


def update_deepseek_harness(package: Dict[str, Any], _config: Dict[str, Any],
                            scm_file: Path) -> Optional[Dict[str, Any]]:
    """deepseek-harness-bin / deepseek-harness-desktop-bin：官方 feed 驱动。"""
    latest = _latest_version()
    print(f"     官方更新 feed 最新版本: {latest}")
    if not _is_newer(package["version"], latest):
        return None

    url = URL_TEMPLATE.format(version=latest)
    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=600,
    )
    if (not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    return update_package_in_file(scm_file, package, latest, new_base32)
