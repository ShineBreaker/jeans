#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""Regression checks for the stale-package upstream probe (`common/state.py`).

stale_probe 的存在是为了消除「包已是上游最新，却每 14 天发一条提醒 issue」
的噪音（python-pywayland / mysql-workbench-community-classic-bin，
2026-12 issues #111/#112 实证）。纯函数测试：mock HTTP，不发网络请求。
"""

import sys
import tempfile
from pathlib import Path
from unittest import mock


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.state import (  # noqa: E402
    _current_version,
    _probe_upstream,
)


class _Resp:
    def __init__(self, status, payload):
        self.status_code = status
        self._payload = payload

    def json(self):
        return self._payload


SCM = '''\
(define-public python-pywayland
  (package
    (name "python-pywayland")
    (version "0.4.19")
    (source
     (origin
      (method url-fetch)
      (uri (pypi-uri "pywayland" version))
      (sha256 (base32 "17jlk1c8bylzvq2mhs4cqar50hdkx1gsb1fg7hrl0dfzn3spi14x"))))
    (build-system pyproject-build-system)))
'''


def _scm_files():
    tmp = tempfile.TemporaryDirectory()
    p = Path(tmp.name) / "python-xyz.scm"
    p.write_text(SCM, encoding="utf-8")
    return tmp, [p]


def test_current_version_reads_literal():
    tmp, files = _scm_files()
    try:
        assert _current_version("python-pywayland", files) == "0.4.19"
        assert _current_version("not-here", files) is None
    finally:
        tmp.cleanup()


def test_probe_pypi():
    with mock.patch("common.state.requests.get") as get:
        get.return_value = _Resp(200, {"info": {"version": "0.4.20"}})
        assert _probe_upstream("x", {"type": "pypi", "project": "pywayland"}) == "0.4.20"


def test_probe_pypi_failure_returns_none():
    with mock.patch("common.state.requests.get") as get:
        get.return_value = _Resp(404, {})
        assert _probe_upstream("x", {"type": "pypi", "project": "pywayland"}) is None
        get.side_effect = OSError("network down")
        assert _probe_upstream("x", {"type": "pypi", "project": "pywayland"}) is None


def test_probe_github_tags_with_prefix():
    payload = [{"name": "v8.0.48"}, {"name": "v8.0.47"}]
    with mock.patch("common.state.requests.get") as get:
        get.return_value = _Resp(200, payload)
        spec = {"type": "github-tags", "repo": "o/r", "tag_prefix": "v"}
        assert _probe_upstream("x", spec) == "8.0.48"
        spec["tag_prefix"] = ""
        assert _probe_upstream("x", spec) == "v8.0.48"


def test_probe_github_tags_skips_non_matching_prefix():
    payload = [{"name": "other-1.0"}, {"name": "8.0.47"}]
    with mock.patch("common.state.requests.get") as get:
        get.return_value = _Resp(200, payload)
        spec = {"type": "github-tags", "repo": "o/r", "tag_prefix": "8."}
        assert _probe_upstream("x", spec) == "0.47"


if __name__ == "__main__":
    failures = 0
    for fn in list(globals().values()):
        if callable(fn) and getattr(fn, "__name__", "").startswith("test_"):
            try:
                fn()
                print(f"PASS {fn.__name__}")
            except AssertionError as e:
                failures += 1
                print(f"FAIL {fn.__name__}: {e}")
    sys.exit(1 if failures else 0)
