#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""deepseek-harness 处理器：版本守卫、feed 解析与 URL 模板校验（纯逻辑，不联网）。

两个包（deepseek-harness-bin / deepseek-harness-desktop-bin）共用官方更新
feed 与同一个处理器。四条必须成立的行为，错任一条都会写出 404 URL 或悄悄
降级：

  1. 版本信号取 feed 的 `version`，资产地址取 feed 的 `path`，且必须与
     包定义里的带版本 URL 模板一致（不一致说明上游改了 URL 形状）；
  2. 上游全是 alpha/rc，「回发 alpha」不能钉成降级——守卫按数字段 +
     阶段序（alpha < beta < rc < 正式）严格大于才更新；
  3. 版本没变就不下载 411MB 的 AppImage；
  4. 真实包定义（agent.scm）里两个包的 URI 都能由 version 重建。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import handlers.deepseek_harness as dsh
from common.retry import RetryableError

# 1. 版本守卫：同版不更新、rc 递进更新、回发 alpha 不降级、正式版大于 rc
assert not dsh._is_newer("0.4.0-rc.1", "0.4.0-rc.1"), "同版不应更新"
assert dsh._is_newer("0.4.0-rc.1", "0.4.0-rc.2"), "rc 递进应更新"
assert not dsh._is_newer("0.4.0-rc.1", "0.4.0-alpha.2"), "回发 alpha 不应降级"
assert dsh._is_newer("0.4.0-alpha.1", "0.4.0-rc.1"), "alpha 到 rc 应更新"
assert dsh._is_newer("0.4.0-rc.1", "0.4.0"), "正式版应大于 rc"
assert not dsh._is_newer("0.4.0", "0.4.0-rc.2"), "正式版不应被 rc 降级"
assert dsh._is_newer("0.4.0", "0.10.0"), "数字段按整数比较"

FEED_TEMPLATE = """\
version: {version}
files:
  - url: >-
      {path}
    size: 411676750
path: >-
  {path}
sha512: >-
  AAAA
stagingPercentage: 100
"""


class _FakeResp:
    status_code = 200

    def __init__(self, text):
        self.text = text


def _fake_feed(version, path=None):
    path = path or dsh.URL_TEMPLATE.format(version=version)
    return _FakeResp(FEED_TEMPLATE.format(version=version, path=path))


_real_get = dsh.get

# 2. feed 解析：version + path 一致 → 返回版本号
dsh.get = lambda url, **_kw: _fake_feed("0.4.0-rc.1")
try:
    assert dsh._latest_version() == "0.4.0-rc.1"
finally:
    dsh.get = _real_get

# 3. path 与包定义模板不一致 → 报错，不写 404 URL
dsh.get = lambda url, **_kw: _fake_feed(
    "0.4.0-rc.2", "https://download.deepseek.com/elsewhere/other.AppImage")
try:
    dsh._latest_version()
    raise AssertionError("path 与模板不一致时必须报错")
except RetryableError:
    pass
finally:
    dsh.get = _real_get

# feed 缺 version 字段 → 报错
dsh.get = lambda url, **_kw: _FakeResp("files:\n  - url: x\n")
try:
    dsh._latest_version()
    raise AssertionError("缺 version 字段时必须报错")
except RetryableError:
    pass
finally:
    dsh.get = _real_get

# 4. 端到端：版本 + URL + hash 一起落盘
calls = {}


def _fake_hash(url, **_kwargs):
    calls["url"] = url
    return "0" * 51 + "1"


def _fake_update(scm_file, package, version, base32):
    calls["version"] = version
    calls["base32"] = base32
    return {"package": package["name"], "new_version": version,
            "new_base32": base32}


dsh.get = lambda url, **_kw: _fake_feed("0.4.0-rc.2")
dsh.get_base32_from_guix_download = _fake_hash
dsh.update_package_in_file = _fake_update

package = {
    "name": "deepseek-harness-bin",
    "version": "0.4.0-rc.1",
    "content": ("(define-public deepseek-harness-bin "
                "(version \"0.4.0-rc.1\"))"),
    "uri_expr": ("(string-append \"https://download.deepseek.com/dsh-desk/"
                 "bin/linux-x64/stable/\" \"deepseek-harness-\" version "
                 "\"-linux-x86_64.AppImage\")"),
}
change = dsh.update_deepseek_harness(package, {}, Path("agent.scm"))
assert change and change["new_version"] == "0.4.0-rc.2", change
assert calls["url"] == (
    "https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/"
    "deepseek-harness-0.4.0-rc.2-linux-x86_64.AppImage"
), calls["url"]

# 5. 版本没变 → 不更新（不下载资产）
calls.clear()
assert dsh.update_deepseek_harness(
    dict(package, version="0.4.0-rc.2"), {}, Path("agent.scm")) is None
assert "url" not in calls, "版本未更新时不应下载资产"

dsh.get = _real_get

# 6. 真实包定义（agent.scm）：两个包的 URI 都可由 version 重建出带版本 URL
from common.scm import parse_package_definitions
from common.versions import construct_download_url_from_uri

agent_scm = Path(__file__).resolve().parents[3] / "modules/jeans/packages/agent.scm"
packages = {p["name"]: p for p in
            parse_package_definitions(agent_scm.read_text(encoding="utf-8"),
                                      agent_scm)}
for name in ("deepseek-harness-bin", "deepseek-harness-desktop-bin"):
    pkg = packages[name]
    assert pkg["version"] == "0.4.0-rc.1", (name, pkg["version"])
    url = construct_download_url_from_uri(pkg["uri_expr"], pkg["version"])
    assert url == dsh.URL_TEMPLATE.format(version="0.4.0-rc.1"), (name, url)

print("test_deepseek_harness: ok")
