#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""deepseek-harness-bin 版本守卫、tag 解析与 run id 重写的回归检查（纯逻辑，不联网）。

发行仓 tag 形如 `dsh-<version>-<run id>`，run id 每次发版都变、无法
从 version 推导，guix refresh 只换版本号必然 404。三条必须成立的行为，
错任一条都会写出 404 URL 或悄悄降级：

  1. 版本信号取 release 列表首条同形状 tag 的真实资产名；
  2. 上游全是 alpha/rc，「回发 alpha」不能钉成降级——守卫按数字段
     + 阶段序（alpha < beta < rc < 正式）严格大于才更新；
  3. run id 段用真实值改写包定义 URI 里的 `-<run id>/...` 字面量。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import handlers.deepseek_harness_bin as dsh
from common.retry import RetryableError

# 1. 版本守卫：同版不更新、rc 递进更新、回发 alpha 不降级、正式版大于 rc
assert not dsh._is_newer("0.3.0-rc.1", "0.3.0-rc.1"), "同版不应更新"
assert dsh._is_newer("0.3.0-rc.1", "0.3.0-rc.2"), "rc 递进应更新"
assert not dsh._is_newer("0.3.0-rc.1", "0.3.0-alpha.2"), "回发 alpha 不应降级"
assert dsh._is_newer("0.3.0-alpha.1", "0.3.0-rc.1"), "alpha 到 rc 应更新"
assert dsh._is_newer("0.3.0-rc.1", "0.4.0"), "正式版应大于 rc"
assert not dsh._is_newer("0.3.0", "0.3.0-rc.2"), "正式版不应被 rc 降级"

# 2. tag 形状：dsh-<version>-<run id>，version 段允许带 alpha/rc 后缀
m = dsh.TAG_RE.fullmatch("dsh-0.3.0-rc.1-48976353676")
assert m and m.groups() == ("0.3.0-rc.1", "48976353676"), m
assert not dsh.TAG_RE.fullmatch("dsh-0.3.0-rc.1"), "无 run id 的 tag 不该匹配"
assert not dsh.TAG_RE.fullmatch("v0.3.0"), "异形状 tag 不该匹配"

# 3. _latest_release 跳过异形状条目，取首条同形状且资产齐全的 release
class _FakeResp:
    status_code = 200

    def __init__(self, data):
        self._data = data

    def json(self):
        return self._data


def _fake_listing(items):
    def _get(repo, path, headers=None):
        assert repo == "dsh-tauri/deepseek-harness-pkg", repo
        return _FakeResp(items)
    return _get


_real_get = dsh.http.github_api_get
dsh.http.github_api_get = _fake_listing([
    {"tag_name": "v1.0", "assets": [{"name": "deepseek-harness-pkg-linux.zip"}]},
    {"tag_name": "dsh-0.4.0-777",
     "assets": [{"name": "deepseek-harness-pkg-linux.zip"}]},
])
try:
    latest = dsh._latest_release()
finally:
    dsh.http.github_api_get = _real_get
assert latest == ("dsh-0.4.0-777", "0.4.0", "777"), latest

# 首条同形状 release 缺资产 → 报错，不静默拼 URL
dsh.http.github_api_get = _fake_listing([
    {"tag_name": "dsh-0.4.0-777", "assets": [{"name": "macos-arm64.zip"}]},
])
try:
    dsh._latest_release()
    raise AssertionError("缺资产时必须报错")
except RetryableError:
    pass
finally:
    dsh.http.github_api_get = _real_get

# 4. 端到端：版本 + URL + hash + run id 段一起落盘
calls = {}


def _fake_latest():
    return "dsh-0.4.0-777", "0.4.0", "777"


def _fake_hash(url, **_kwargs):
    calls["url"] = url
    return "0" * 51 + "1"


def _fake_update(scm_file, package, version, base32):
    calls["version"] = version
    calls["base32"] = base32
    return {"package": package["name"], "new_version": version,
            "new_base32": base32}


dsh._latest_release = _fake_latest
dsh.get_base32_from_guix_download = _fake_hash
dsh.update_package_in_file = _fake_update

package = {
    "name": "deepseek-harness-bin",
    "version": "0.3.0-rc.1",
    "content": ('(define-public deepseek-harness-bin '
                '"-48976353676/"\n "deepseek-harness-pkg-linux.zip")'),
    "uri_expr": ('(string-append "https://github.com/dsh-tauri/'
                 'deepseek-harness-pkg/releases/download/dsh-" version '
                 '"-48976353676/"\n '
                 '"deepseek-harness-pkg-linux.zip")'),
}
change = dsh.update_deepseek_harness_bin(package, {}, Path("agent.scm"))
assert change and change["new_version"] == "0.4.0", change
assert calls["url"] == (
    "https://github.com/dsh-tauri/deepseek-harness-pkg/releases/"
    "download/dsh-0.4.0-777/deepseek-harness-pkg-linux.zip"
), calls["url"]
assert change["extra_replacements"] == [
    ("-48976353676/", "-777/")
], change.get("extra_replacements")

# 5. 版本没变 → 不更新（不下载资产）
calls.clear()
assert dsh.update_deepseek_harness_bin(
    dict(package, version="0.4.0"), {}, Path("agent.scm")) is None
assert "url" not in calls, "版本未更新时不应下载资产"

# 6. 真实包定义（agent.scm）的 URI 跨行拆字面量也能取到旧 run id
from common.scm import parse_package_definitions
from common.versions import construct_download_url_from_uri

agent_scm = Path(__file__).resolve().parents[3] / "modules/jeans/packages/agent.scm"
real_pkg = next(
    p for p in parse_package_definitions(agent_scm.read_text(encoding="utf-8"), agent_scm)
    if p["name"] == "deepseek-harness-bin"
)
real_url = construct_download_url_from_uri(real_pkg["uri_expr"], real_pkg["version"])
assert real_url and dsh.URL_RUNID_RE.search(real_url), (
    real_pkg["uri_expr"], real_url)
assert real_pkg["content"].count(f'-{dsh.URL_RUNID_RE.search(real_url).group(1)}/'), 1

print("test_deepseek_harness_bin: ok")
