#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""herdr app/core 更新决策的回归检查（纯逻辑，不联网）。

两条闸门错任一条都不会报错，只会静默把包钉成 app 用不了的组合：

  1. 协议代际：core 清单 generation != GENERATION（app src/hc.rs 的常量）时，
     core 和 app 两侧都必须拒绝更新——新一代 core 会被旧 app 拒绝
     （hc::check → Mismatch::Newer）。
  2. app 的 core_min 高于 core 线最新版本时拒绝 app 更新：上游先发 app、
     后发 core 的时间窗里，更新会让用户拿到一个没有可用 core 的 app。

其余行为：URL 必须在自家发布域、资产名对得上；版本不变不动；版本变高才 pin。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import handlers.herdr_releases as h

APP_URL = "https://releases.herdr.dev/app/latest.json"
CORE_URL = "https://releases.herdr.dev/core/latest.json"


def manifest(version: str, url: str, **extra):
    return {"version": version, "targets": {h.PLATFORM: {"url": url}}, **extra}


APP_TARBALL = "https://releases.herdr.dev/app/0.1.20/herdr-app-linux-x86_64.tar.gz"
CORE_TARBALL = "https://releases.herdr.dev/core/0.1.23/herdr-core-linux-x86_64.tar.gz"

calls = []


def fake_get(app=None, core=None):
    def _get(url):
        assert url in (APP_URL, CORE_URL), url
        return app if url == APP_URL else core
    return _get


def fake_pin(package, scm_file, version, tarball, label):
    calls.append((version, tarball, label))
    return {"package": package["name"], "new_version": version}


def raises(fn, needle):
    try:
        fn()
    except RuntimeError as e:
        assert needle in str(e), str(e)
        return
    raise AssertionError(f"expected RuntimeError containing {needle!r}")


package = {"name": "herdr-core-bin", "version": "0.1.23"}

# 1. core：同代际、同版本 → 不动
h._get_json = fake_get(core=manifest("0.1.23", CORE_TARBALL, generation=h.GENERATION))
calls.clear()
assert h.update_herdr_core_bin(package, {}, Path("x.scm")) is None
assert calls == []

# 2. core：同代际、版本变高 → pin
h._pin = fake_pin
calls.clear()
newer = manifest("0.1.24", "https://releases.herdr.dev/core/0.1.24/herdr-core-linux-x86_64.tar.gz",
                 generation=h.GENERATION)
h._get_json = fake_get(core=newer)
assert h.update_herdr_core_bin(package, {}, Path("x.scm"))["new_version"] == "0.1.24"
assert calls and calls[0][1].endswith("/herdr-core-linux-x86_64.tar.gz")

# 3. core：代际变了 → 拒绝，且不写盘
h._get_json = fake_get(core=manifest("0.2.0", "https://releases.herdr.dev/core/0.2.0/herdr-core-linux-x86_64.tar.gz",
                                     generation=h.GENERATION + 1))
calls.clear()
raises(lambda: h.update_herdr_core_bin({"name": "herdr-core-bin", "version": "0.1.23"}, {}, Path("x.scm")),
       "协议代际")
assert calls == []

app_package = {"name": "herdr-app-bin", "version": "0.1.20"}

# 4. app：core_min 不高于 core 最新版、同代际 → pin
h._get_json = fake_get(app=manifest("0.1.21", APP_TARBALL, core_min="0.1.11"),
                       core=manifest("0.1.23", CORE_TARBALL, generation=h.GENERATION))
calls.clear()
assert h.update_herdr_app_bin(app_package, {}, Path("x.scm"))["new_version"] == "0.1.21"

# 5. app：core_min 高于 core 最新版（app 先发）→ 拒绝
h._get_json = fake_get(app=manifest("0.2.0", APP_TARBALL, core_min="0.3.0"),
                       core=manifest("0.1.23", CORE_TARBALL, generation=h.GENERATION))
calls.clear()
raises(lambda: h.update_herdr_app_bin(app_package, {}, Path("x.scm")), "要求 core>=")
assert calls == []

# 6. app：core 线还在旧代际 → 拒绝
h._get_json = fake_get(app=manifest("0.1.21", APP_TARBALL, core_min="0.1.11"),
                       core=manifest("0.2.0", "https://releases.herdr.dev/core/0.2.0/herdr-core-linux-x86_64.tar.gz",
                                     generation=h.GENERATION + 1))
raises(lambda: h.update_herdr_app_bin(app_package, {}, Path("x.scm")), "协议代际")

# 7. 发布域之外（镜像/污染清单）→ RetryableError，不 pin
from common.retry import RetryableError

for bad in ("https://evil.example/app/1/herdr-app-linux-x86_64.tar.gz",
            "https://releases.herdr.dev/app/1/herdr-app-linux-aarch64.tar.gz",
            "https://releases.herdr.dev/app/1/herdr-core-linux-x86_64.tar.gz"):
    h._get_json = fake_get(app=manifest("9.9.9", bad, core_min="0.1.0"),
                           core=manifest("0.1.23", CORE_TARBALL, generation=h.GENERATION))
    calls.clear()
    try:
        h.update_herdr_app_bin(app_package, {}, Path("x.scm"))
    except RetryableError:
        pass
    else:
        raise AssertionError(f"foreign/renamed asset accepted: {bad}")
    assert calls == []

print("test_herdr_releases: ok")
