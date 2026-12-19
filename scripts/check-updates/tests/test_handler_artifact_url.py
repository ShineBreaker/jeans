#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""特殊源处理器下载 URL 回填的回归测试。

处理器自己拼下载地址、经 get_base32_from_guix_download 下载并缓存制品，
返回的 change 原先没有 artifact_url，fast_validate 找不到字节就把整包记
「未验证」跳过（2026-12-18 antigravity 2.42.0 实证）。scan_package 现在按
线程跟踪实际下载地址并回填，本测试用假 HTTP 响应验证该链路。
"""

import hashlib
import os
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(HERE))

import common.hashing as hashing
import common.http as http_mod
import update_versions as uv
from common.changes import update_package_in_file


URL = "https://example.invalid/antigravity-hub/2.42.0-1/linux-x64/Antigravity.tar.gz"
ARTIFACT = b"not-a-real-tarball-but-cacheable"


class FakeResponse:
    status_code = 200

    def __init__(self, content: bytes):
        self.content = content
        self.headers = {"Content-Length": str(len(content))}

    def raise_for_status(self) -> None:
        pass


def fake_get(_url: str, _timeout: int = 120) -> FakeResponse:
    return FakeResponse(ARTIFACT)


def main() -> None:
    original_updaters = dict(uv.SPECIAL_UPDATERS)
    original_get = http_mod.get
    original_cache_dir = os.environ.get("GUIX_ARTIFACT_CACHE_DIR")
    http_mod.get = fake_get
    try:
        with tempfile.TemporaryDirectory() as tmp:
            os.environ["GUIX_ARTIFACT_CACHE_DIR"] = tmp

            package = {
                "name": "antigravity",
                "version": "1.0.0",
                "content": "(define-public antigravity ...)",
                "start_pos": 0,
                "end_pos": 0,
            }
            ctx = uv.ScanContext(
                config={},
                only_set=None,
                skip_packages=set(),
                check_pre_release=set(),
                tag_prefix_map={},
                tag_exclude_map={},
            )
            scm_file = uv.PACKAGES_DIR / "dummy.scm"

            def traced_handler(pkg, _config, scm_file):
                base32 = hashing.get_base32_from_guix_download(URL)
                return update_package_in_file(scm_file, pkg, "2.0.0", base32)

            uv.SPECIAL_UPDATERS.clear()
            uv.SPECIAL_UPDATERS["antigravity"] = traced_handler
            report, change = uv.scan_package(ctx, scm_file, package)
            assert report["status"] == "updated", report
            assert change is not None, "没有产出更新 change"
            assert change.get("artifact_url") == URL, change
            cached = Path(tmp, hashlib.sha256(URL.encode()).hexdigest())
            assert cached.read_bytes() == ARTIFACT, "制品没有落到缓存目录"
            assert hashing.take_downloaded_urls() == [], "跟踪表没有清空"

            def explicit_handler(pkg, _config, scm_file):
                base32 = hashing.get_base32_from_guix_download(URL)
                result = update_package_in_file(scm_file, pkg, "2.1.0", base32)
                result["artifact_url"] = "https://explicit.invalid/kept"
                return result

            uv.SPECIAL_UPDATERS["antigravity"] = explicit_handler
            _report, change = uv.scan_package(ctx, scm_file, package)
            assert change is not None, "没有产出更新 change"
            assert change["artifact_url"] == "https://explicit.invalid/kept", change
    finally:
        uv.SPECIAL_UPDATERS.clear()
        uv.SPECIAL_UPDATERS.update(original_updaters)
        http_mod.get = original_get
        if original_cache_dir is None:
            os.environ.pop("GUIX_ARTIFACT_CACHE_DIR", None)
        else:
            os.environ["GUIX_ARTIFACT_CACHE_DIR"] = original_cache_dir

    print("✓ 特殊源处理器 artifact_url 回填")


if __name__ == "__main__":
    main()
