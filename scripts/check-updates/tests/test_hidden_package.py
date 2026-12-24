#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""hidden-package 版本变体不参与 Python 自动更新扫描。"""

import sys
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.scm import parse_package_definitions  # noqa: E402
from update_versions import PACKAGES_DIR, ScanContext, scan_package  # noqa: E402


def main() -> None:
    golang = PACKAGES_DIR / "golang.scm"
    packages = parse_package_definitions(golang.read_text(encoding="utf-8"), golang)
    by_name = {p["name"]: p for p in packages}

    hidden = by_name["go-github-com-urfave-cli-v3-3.14"]
    assert hidden["hidden"] is True, "urfave 版本变体应识别为 hidden-package"
    assert by_name["go-github-com-egoist-mygo"]["hidden"] is False, (
        "普通包不应被误判为 hidden-package"
    )

    ctx = ScanContext({}, None, set(), set(), {}, {})
    report, change = scan_package(ctx, golang, hidden)
    assert change is None, "hidden 变体不应产出更新"
    assert report["status"] == "skipped", report
    print("hidden-package skip checks passed")


if __name__ == "__main__":
    main()
