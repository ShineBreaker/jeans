#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""piliplus-bin 资产挑选与构建号重写的回归检查（纯逻辑，不联网）。

上游把 Linux deb 命名为 `PiliPlus_linux_<version>+<build>_amd64.deb`，
构建号每次发布都变、无法从版本推导。三条必须成立的行为，错任一条都只会
写出一个 404 URL 或悄悄把版本降下来：

  1. 只认 Linux amd64 deb：同一 release 里还有 android/ios/rpm/AppImage/
     tar.gz/单测 exe 资产，挑错就下错平台。
  2. 资产名里的版本必须与 tag 的本体（去掉 -pre 预发布后缀）一致：包定义的
     URI 用 version 字段拼 tag 路径、用字面量拼文件名，对不上说明版本信号
     与产物不同步，此时必须报错而不是拼 URL。
  3. 构建号后缀用资产名里的真实值改写包定义里的 `+<build>_amd64.deb`
     字面量——guix refresh 只会换版本号，留下的旧构建号必然 404。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import handlers.piliplus_bin as pili
from common.retry import RetryableError

# 2.2.1 实际 release 的资产名（截取与 Linux 相关的几条）
ASSETS = [
    "PiliPlus_android_2.2.1-217fb54f5+5655_arm64-v8a.apk",
    "PiliPlus_android_2.2.1-217fb54f5+5655_armeabi-v7a.apk",
    "PiliPlus_ios_2.2.1+5655.ipa",
    "PiliPlus_linux_2.2.1+5655_amd64.AppImage",
    "PiliPlus_linux_2.2.1+5655_amd64.deb",
    "PiliPlus_linux_2.2.1+5655_amd64.rpm",
    "PiliPlus_linux_2.2.1+5655_amd64.tar.gz",
    "PiliPlus_macos_2.2.1+5655.dmg",
    "PiliPlus_windows_2.2.1+5655_x64_setup.exe",
]

# 1. 从多平台资产里只挑 Linux amd64 deb
name, suffix = pili._linux_deb_asset(ASSETS, "2.2.1")
assert name == "PiliPlus_linux_2.2.1+5655_amd64.deb", name
assert suffix == "+5655_amd64.deb", suffix


def _expect_error(assets, version, why):
    try:
        pili._linux_deb_asset(assets, version)
    except RetryableError:
        return
    raise AssertionError(why)


# 2. 资产版本与 tag 不一致 → 报错（否则写出 404 URL）
_expect_error(ASSETS, "2.2.2", "资产名版本与 tag 不一致时必须报错")

# 2b. pre tag：资产名用去掉 -pre 后缀的版本本体（2.2.2-pre2 → 资产 2.2.2）
name, suffix = pili._linux_deb_asset(
    ["PiliPlus_linux_2.2.2+5726_amd64.deb", "PiliPlus_linux_2.2.2+5726_amd64.AppImage"],
    "2.2.2-pre2",
)
assert name == "PiliPlus_linux_2.2.2+5726_amd64.deb", name
assert suffix == "+5726_amd64.deb", suffix
_expect_error(["PiliPlus_linux_2.2.2+5726_amd64.deb"], "2.2.3-pre1",
              "pre tag 本体对不上时也必须报错")

# 3. 同一 release 出现两个 deb → 报错，不猜
_expect_error(ASSETS + ["PiliPlus_linux_2.2.1+5656_amd64.deb"], "2.2.1",
              "多个 Linux deb 时必须报错")

# 4. 没有 deb 资产 → 报错
_expect_error([a for a in ASSETS if not a.endswith(".deb")], "2.2.1",
              "没有 Linux deb 时必须报错")

# 5. 包定义 URI 里的资产文件名字面量能被定位
m = pili.URI_ASSET_RE.search(
    '(string-append "https://github.com/o/PiliPlus/releases/download/"\n'
    ' version "/PiliPlus_linux_2.2.1+5655_amd64.deb")'
)
assert m and m.group(0) == "PiliPlus_linux_2.2.1+5655_amd64.deb", m

# 6. 端到端：版本 + URL + hash + 资产文件名一起落盘
calls = {}


def _fake_release(repo, include_pre_release=False):
    calls["repo"] = repo
    calls["include_pre"] = include_pre_release
    return "2.2.2-pre2"


def _fake_assets(tag):
    calls["tag"] = tag
    return ["PiliPlus_linux_2.2.2+5726_amd64.deb"]


def _fake_hash(url, **_kwargs):
    calls["url"] = url
    return "0" * 51 + "1"


def _fake_update(scm_file, package, version, base32):
    calls["version"] = version
    calls["base32"] = base32
    return {"package": package["name"], "new_version": version,
            "new_base32": base32}


pili.get_latest_github_release = _fake_release
pili._release_assets = _fake_assets
pili.get_base32_from_guix_download = _fake_hash
pili.update_package_in_file = _fake_update

package = {
    "name": "piliplus-bin",
    "version": "2.2.1",
    "uri_expr": ('(string-append "https://github.com/o/PiliPlus/releases/'
                 'download/" version "/PiliPlus_linux_2.2.1+5655_amd64.deb")'),
}
change = pili.update_piliplus_bin(package, {}, Path("desktop.scm"))
assert change and change["new_version"] == "2.2.2-pre2", change
assert calls["url"] == (
    "https://github.com/bggRGjQaUbCoE/PiliPlus/releases/download/"
    "2.2.2-pre2/PiliPlus_linux_2.2.2+5726_amd64.deb"
), calls["url"]
assert change["extra_replacements"] == [
    ("PiliPlus_linux_2.2.1+5655_amd64.deb", "PiliPlus_linux_2.2.2+5726_amd64.deb")
], change.get("extra_replacements")
assert calls["include_pre"] is False, "未进 check_pre_release 时不扫 pre-release"

# 6b. check_pre_release 名单里的包才会把 include_pre_release 传给 GitHub 查询
calls.clear()
package["version"] = "2.2.1"
pili.update_piliplus_bin(
    package, {"check_pre_release": ["piliplus-bin"]}, Path("desktop.scm")
)
assert calls["include_pre"] is True, calls

# 7. 版本没变 → 不更新（不发请求）
calls.clear()
package["version"] = "2.2.2-pre2"
assert pili.update_piliplus_bin(package, {}, Path("desktop.scm")) is None
assert "url" not in calls, "版本未变时不应下载资产"

print("test_piliplus_bin: ok")
