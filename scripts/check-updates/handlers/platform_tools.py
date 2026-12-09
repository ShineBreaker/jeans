#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""android-platform-tools-bin 特例处理器：Android SDK repository XML。

Google 只把 platform-tools 作为预编译 zip 发在 dl.google.com 上：没有
GitHub release，也没有可供 generic-html updater 解析的目录页。版本清单
在 SDK repository XML 里（`sdkmanager` 自己读的就是它）：

    <remotePackage path="platform-tools">
      <revision><major>37</major><minor>0</minor><micro>3</micro></revision>
      <channelRef ref="channel-0"/>
      <archives><archive>
        <host-os>linux</host-os>
        <complete>
          <url>platform-tools_r37.0.3-linux.zip</url>
        </complete>
      </archive></archives>
    </remotePackage>

同一份 XML 里同一个 revision 可能出现多次（每个 channel 一条），而
revision 是 major/minor/micro 三个字段，不是点分字符串。本包只跟
channel-0（stable）：新版本总是先落 canary channel，37.0.2 就因为 bug
「Never released past Canary」，追最新条目等于自动追预发布。stable 条目
出现新 revision 才说明它可以进发行版。

包定义的 URI 由 version 拼出（platform-tools_r<version>-linux.zip），
所以只回写 version 与 hash，不需要 extra_replacements。归档文件名里的
版本必须与 revision 相同，否则拒绝——那正是清单半新半旧的信号。
"""
import re
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import requests

from common.changes import update_package_in_file
from common.hashing import get_base32_from_guix_download
from common.http import ensure_public_http_url, get
from common.retry import RetryableError, with_retry
from common.versions import compare_versions

REPOSITORY_URL = "https://dl.google.com/android/repository/repository2-3.xml"
#: 归档统一发在这个前缀下；XML 里的 url 是相对路径，拼上前缀才是下载地址。
ARCHIVE_PREFIX = "https://dl.google.com/android/repository/"
#: platform-tools 的 Linux 资产命名形状，version 必须与 revision 一致。
LINUX_ZIP_RE = re.compile(r"^platform-tools_r(\d+(?:\.\d+)+)-linux\.zip$")
STABLE_CHANNEL = "channel-0"


def _local(tag: str) -> str:
    """去掉 XML 命名空间前缀（`{ns}tag` → `tag`）。"""
    return tag.rsplit("}", 1)[-1]


def _find_text(node: ET.Element, *path: str) -> str:
    """按无命名空间路径找第一个非空文本，找不到返回空串。"""
    current = node
    for step in path:
        nxt = None
        for child in current:
            if _local(child.tag) == step:
                nxt = child
                break
        if nxt is None:
            return ""
        current = nxt
    return (current.text or "").strip()


def _revision(node: ET.Element) -> Optional[Tuple[int, ...]]:
    """`<revision>` 的三个数字字段 → 元组；形状不对返回 None。"""
    parts = []
    for field in ("major", "minor", "micro"):
        text = _find_text(node, "revision", field)
        if not re.fullmatch(r"\d+", text):
            return None
        parts.append(int(text))
    return tuple(parts)


def parse_repository(text: str) -> List[Dict[str, Any]]:
    """repository XML → platform-tools 的 Linux 归档候选列表。

    每个候选含 version（点分数字）、channel 与 url（绝对地址）。
    形状不对的条目直接跳过（XML 里有 300+ 个别的包，不因单个坏条目失败）；
    一个合格的 Linux 归档都没有才算失败。
    """
    try:
        root = ET.fromstring(text)
    except ET.ParseError as e:
        raise RetryableError(f"repository XML 不是合法 XML: {e}")

    candidates: List[Dict[str, Any]] = []
    for pkg in root:
        if _local(pkg.tag) != "remotePackage" or pkg.get("path") != "platform-tools":
            continue
        revision = _revision(pkg)
        if revision is None:
            continue
        version = ".".join(str(part) for part in revision)
        channel = ""
        for child in pkg:
            if _local(child.tag) == "channelRef":
                channel = child.get("ref") or ""
                break
        for archive in pkg.iter():
            if _local(archive.tag) != "archive":
                continue
            if _find_text(archive, "host-os") != "linux":
                continue
            url = _find_text(archive, "complete", "url")
            if not url:
                continue
            name = url.rsplit("/", 1)[-1]
            matched = LINUX_ZIP_RE.fullmatch(name)
            if not matched or matched.group(1) != version:
                raise RetryableError(
                    "platform-tools 的 Linux 资产与 revision 不一致: "
                    f"{version} → {name}"
                )
            candidates.append({
                "version": version,
                "revision": revision,
                "channel": channel,
                "url": ARCHIVE_PREFIX + name,
            })
    if not candidates:
        raise RetryableError("repository XML 里没有 platform-tools 的 Linux 归档")
    return candidates


def newest_candidate(candidates: List[Dict[str, Any]]) -> Dict[str, Any]:
    """取 stable channel 里 revision 最大的候选。

    canary/dev 条目再新也不选：它们先于 stable 发布，可能被上游判定
    不可用（37.0.2 即如此）。没有 stable 条目同样是错误——不能用
    canary 顶上。
    """
    stable = [c for c in candidates if c["channel"] == STABLE_CHANNEL]
    if not stable:
        raise RetryableError("repository XML 里没有 stable channel 的 platform-tools")
    return max(stable, key=lambda c: c["revision"])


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


def update_android_platform_tools(package: Dict[str, Any],
                                  _config: Dict[str, Any],
                                  scm_file: Path) -> Optional[Dict[str, Any]]:
    """android-platform-tools-bin：repository XML 定版本，hash 从实际字节现算。"""
    response = _fetch(REPOSITORY_URL)
    response.raise_for_status()
    newest = newest_candidate(parse_repository(response.text))
    latest, url = newest["version"], newest["url"]
    print(f"     SDK repository 最新 platform-tools: {latest} ({url})")

    if not compare_versions(package["version"], latest):
        return None

    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=600,
    )
    if (not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    print(f"     🆕 新版本: {latest}")
    return update_package_in_file(scm_file, package, latest, new_base32)
