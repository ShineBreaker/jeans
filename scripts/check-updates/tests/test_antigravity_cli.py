#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""antigravity-cli 更新决策的回归检查（纯逻辑，不联网）。

信号是官方 installer 用的 manifests/linux_amd64.json；url 的目录名
<semver>-<构建号> 整段就是 Guix 版本。必须成立的行为：

  1. 目录名从 url 取，清单 version 只用于交叉校验 semver；
  2. version 与 url 的 semver 不一致 → 可重试错误（不写半截版本）；
  3. url 不在自家 GCS 前缀下、或不是 Linux x64 tarball → 拒绝；
  4. sha512 形状不对不致命（hash 从实际字节算），非法 JSON 致命；
  5. 同 semver 换构建号 → 更新；semver 变小 → 忽略。
"""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.retry import RetryableError
from handlers.antigravity_cli import (
    ASSET_PREFIX,
    TARBALL,
    _parse_manifest,
    _should_update,
)

TOKEN = "1.5.25-4542227695927296"
URL = f"{ASSET_PREFIX}{TOKEN}{TARBALL}"
SHA512 = "b14aeb6be86ba4111ed327e18c6b7b624bb17d34dbf9d72b9e3abb77af7caf1" \
         "108a45fe6f480764f1e95adeb684bc4112642bc0ce4d5a7637a6eef74edf85e0a"

MANIFEST = json.dumps({"version": "1.5.25", "url": URL, "sha512": SHA512})


def _expect_error(payload: str, why: str) -> None:
    try:
        _parse_manifest(payload)
    except RetryableError:
        return
    raise AssertionError(f"应当拒绝：{why}")


# 1. 正常清单
token, url, sha512 = _parse_manifest(MANIFEST)
assert token == TOKEN, token
assert url == URL, url
assert sha512 == SHA512.lower()

# 2. version 与 url 的 semver 不一致
_expect_error(MANIFEST.replace('"version": "1.5.25"', '"version": "1.5.24"'),
              "清单 version 与 url 的 semver 不一致")

# 3. 陌生主机 / 非本包产物
_expect_error(MANIFEST.replace("storage.googleapis.com", "example.com"),
              "url 不在自家 GCS 前缀下")
_expect_error(MANIFEST.replace("cli_linux_x64.tar.gz", "cli_darwin_arm64.tar.gz"),
              "不是 Linux x64 tarball")

# 4. 非法 JSON 致命；sha512 形状不对只是告警
_expect_error("{not json", "非法 JSON")
assert _parse_manifest(MANIFEST.replace(SHA512, "deadbeef"))[0] == TOKEN

# 5. 判定
assert _should_update(TOKEN, "1.5.26-111111")
assert _should_update(TOKEN, "1.5.25-9999999999999999")   # 同 semver 重切
assert not _should_update(TOKEN, TOKEN)
assert not _should_update(TOKEN, "1.5.24-9999999999999999")
assert not _should_update("1.5-123456", "1.5.0-123456")  # 短写按 0 补齐

print("✓ antigravity-cli 更新决策")
