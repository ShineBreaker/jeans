#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""android-platform-tools-bin 版本发现的回归检查（纯逻辑，不联网）。

信号是 Android SDK 的 repository2-3.xml。必须成立的行为：

  1. 只看 path="platform-tools" 的 remotePackage，别的包（build-tools 等）忽略；
  2. 只取 host-os=linux 的归档，darwin/win 忽略，url 拼成 dl.google.com 绝对地址；
  3. revision 是 major/minor/micro 三个字段 → version = "37.0.3"；
  4. 只跟 channel-0（stable）：canary 里更新的 revision 不选（37.0.2 从未出
     canary 之外，追最新条目等于自动追预发布）；
  5. 没有 stable 条目 → 可重试错误，不能拿 canary 顶上；
  6. 资产文件名里的版本与 revision 不一致 → 可重试错误（不写指向错版本的 URL）；
  7. 没有 Linux 归档、或 XML 非法 → 可重试错误。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.retry import RetryableError
from handlers.platform_tools import (
    ARCHIVE_PREFIX,
    newest_candidate,
    parse_repository,
)

XML_HEAD = """<?xml version='1.0' encoding='utf-8'?>
<sdk:sdk-repository xmlns:sdk="http://schemas.android.com/sdk/android/repo/repository2/03">
"""


def package(path, major, minor, micro, channel, *archives):
    """拼一个 remotePackage；archives 是 (host-os, url) 二元组。"""
    body = "".join(
        "<archive><host-os>{}</host-os><complete>"
        "<checksum type=\"sha1\">deadbeef</checksum><url>{}</url>"
        "</complete></archive>".format(host, url)
        for host, url in archives
    )
    return (
        '<remotePackage path="{}">'
        "<revision><major>{}</major><minor>{}</minor><micro>{}</micro></revision>"
        '<channelRef ref="{}"/><archives>{}</archives></remotePackage>'
    ).format(path, major, minor, micro, channel, body)


REPOSITORY = XML_HEAD + "".join([
    # 别的包里的 Linux 归档不能被误当成 platform-tools
    package("build-tools;37.0.0", 37, 0, 0, "channel-0",
            ("linux", "build-tools_r37-linux.zip")),
    # canary 更新，但不在 stable channel，不能选
    package("platform-tools", 37, 0, 4, "channel-3",
            ("linux", "platform-tools_r37.0.4-linux.zip")),
    # stable 实际发布线
    package("platform-tools", 37, 0, 3, "channel-0",
            ("linux", "platform-tools_r37.0.3-linux.zip"),
            ("macosx", "platform-tools_r37.0.3-darwin.zip")),
]) + "</sdk:sdk-repository>"


def expect_error(text, why):
    try:
        newest_candidate(parse_repository(text))
    except RetryableError:
        return
    raise AssertionError(f"应当拒绝：{why}")


# 1–3. 只保留 platform-tools 的 Linux 归档，url 变成绝对地址
candidates = parse_repository(REPOSITORY)
assert len(candidates) == 2, candidates
assert {c["version"] for c in candidates} == {"37.0.3", "37.0.4"}
assert all(c["url"].startswith(ARCHIVE_PREFIX) for c in candidates)

# 4. canary 条目更新，但 stable 才是要选的版本
newest = newest_candidate(candidates)
assert newest["version"] == "37.0.3", newest
assert newest["channel"] == "channel-0", newest
assert newest["url"] == ARCHIVE_PREFIX + "platform-tools_r37.0.3-linux.zip"

# 5. 没有 stable 条目 → 错误，不能退而求其次选 canary
expect_error(XML_HEAD + package(
    "platform-tools", 37, 0, 4, "channel-3",
    ("linux", "platform-tools_r37.0.4-linux.zip"),
) + "</sdk:sdk-repository>", "没有 stable channel 条目")

# 6. 资产名版本与 revision 不一致
mismatch = REPOSITORY.replace(
    "platform-tools_r37.0.3-linux.zip", "platform-tools_r37.0.5-linux.zip")
expect_error(mismatch, "资产文件名与 revision 不一致")

# 7. 没有 Linux 归档 / 非法 XML / 没有 platform-tools
expect_error(XML_HEAD + package(
    "platform-tools", 37, 0, 3, "channel-0",
    ("macosx", "platform-tools_r37.0.3-darwin.zip"),
) + "</sdk:sdk-repository>", "没有 Linux 归档")
expect_error("<not-xml", "非法 XML")
expect_error(XML_HEAD + package(
    "build-tools;37.0.0", 37, 0, 0, "channel-0",
    ("linux", "build-tools_r37-linux.zip"),
) + "</sdk:sdk-repository>", "没有 platform-tools")

print("✓ android-platform-tools-bin 版本发现")
