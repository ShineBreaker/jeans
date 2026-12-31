#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""flclash-bin 资产名映射与文件名重写的回归检查（纯逻辑，不联网）。"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import handlers.flclash_bin as fl
from common.retry import RetryableError


ASSETS = [
    "FlClash-0.9.8-pre.1.2-android-amd64.apk",
    "FlClash-0.9.8-pre.1.2-linux-amd64.AppImage",
    "FlClash-0.9.8-pre.1.2-linux-amd64.deb",
    "FlClash-0.9.8-pre.1.2-linux-amd64.rpm",
    "FlClash-0.9.8-pre.1.2-linux-arm64.deb",
    "FlClash-0.9.8-pre.1.2-windows-amd64-setup.exe",
    "FlClash-0.9.8-pre.1.2-SHA256SUMS",
    "manifest.json",
]

# 1. pre-release：tag 的 + 在资产文件名里是 .
assert fl._linux_amd64_deb(ASSETS, "0.9.8-pre.1+2") == (
    "FlClash-0.9.8-pre.1.2-linux-amd64.deb"
)
# 稳定版：版本段原样
assert fl._linux_amd64_deb(
    ["FlClash-0.9.7-linux-amd64.deb", "FlClash-0.9.7-linux-arm64.deb"],
    "0.9.7",
) == "FlClash-0.9.7-linux-amd64.deb"


def _expect_error(assets, version, why):
    try:
        fl._linux_amd64_deb(assets, version)
    except RetryableError:
        return
    raise AssertionError(why)


# 2. 资产版本与 tag 对不上 → 报错
_expect_error(ASSETS, "0.9.8-pre.1+3", "资产名版本与 tag 不一致时必须报错")
# 3. 多个 deb / 没有 deb → 报错
_expect_error(
    ASSETS + ["FlClash-0.9.8-pre.1.1-linux-amd64.deb"],
    "0.9.8-pre.1+2",
    "存在多个 Linux amd64 deb 时必须报错",
)
_expect_error(
    [n for n in ASSETS if not n.endswith(".deb")],
    "0.9.8-pre.1+2",
    "没有 Linux amd64 deb 时必须报错",
)

# 4. 包定义 URI 的资产文件名字面量可定位
m = fl.URI_ASSET_RE.search(
    '(string-append "https://github.com/concord-net/FlClash/releases/download/v"'
    ' version "/FlClash-0.9.7-linux-amd64.deb")'
)
assert m and m.group(0) == "FlClash-0.9.7-linux-amd64.deb", m

# 5. 端到端：版本、URL、hash 与资产文件名一起落盘
calls = {}


def _fake_release(repo, include_pre_release=False):
    calls["repo"] = repo
    calls["include_pre"] = include_pre_release
    return "v0.9.8-pre.1+2"


def _fake_assets(tag):
    calls["tag"] = tag
    return ASSETS


def _fake_hash(url, **_kwargs):
    calls["url"] = url
    return "0" * 51 + "1"


def _fake_update(scm_file, package, version, base32):
    calls["version"] = version
    calls["base32"] = base32
    return {"package": package["name"], "new_version": version,
            "new_base32": base32}


fl.get_latest_github_release = _fake_release
fl._release_assets = _fake_assets
fl.get_base32_from_guix_download = _fake_hash
fl.update_package_in_file = _fake_update

package = {
    "name": "flclash-bin",
    "version": "0.9.7",
    "uri_expr": ('(string-append "https://github.com/concord-net/FlClash/'
                 'releases/download/v" version "/FlClash-0.9.7-linux-amd64.deb")'),
}
change = fl.update_flclash_bin(
    package, {"check_pre_release": ["flclash-bin"]}, Path("desktop.scm"))
assert change and change["new_version"] == "0.9.8-pre.1+2", change
assert calls["include_pre"] is True
assert calls["url"] == (
    "https://github.com/concord-net/FlClash/releases/download/"
    "v0.9.8-pre.1+2/FlClash-0.9.8-pre.1.2-linux-amd64.deb"
), calls["url"]
assert change["extra_replacements"] == [
    ("FlClash-0.9.7-linux-amd64.deb", "FlClash-0.9.8-pre.1.2-linux-amd64.deb")
], change.get("extra_replacements")

print("test_flclash_bin: ok")
