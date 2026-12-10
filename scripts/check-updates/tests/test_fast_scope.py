#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""fast_scope 回归测试：纯函数 compute_fast_scope 的优先级与排除规则。"""

import sys
import tempfile
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from fast_scope import compute_fast_scope, scan_channel_package_names  # noqa: E402


CONFIG = {
    "always_update": ["own-project"],
    "prebuilt_packages": ["repacked-deb"],
    "skip_packages": ["frozen-bin"],
}

SCOPES = {
    "packages": [
        {"name": "rust-app", "scope": "source"},
        {"name": "font-misans", "scope": "prebuilt"},
        {"name": "theme-pack", "scope": "prebuilt"},
        {"name": "zig-dep", "scope": "source"},
        {"name": "pretend-bin", "scope": "source"},
    ]
}

CHANNEL = [
    "own-project",       # always_update：不管分类都进
    "repacked-deb",      # prebuilt_packages 例外名单
    "rust-app",          # 持久化 source：硬排除
    "font-misans",       # 持久化 prebuilt（非 -bin）：进
    "theme-pack",        # 持久化 prebuilt：进
    "zig-dep",           # 持久化 source：排除
    "pretend-bin",       # 名字带 -bin 但求值是源码构建：必须排除
    "new-tool-bin",      # 新 -bin 包（分类文件还没它）：按命名约定进
    "frozen-bin",        # -bin 但在 skip_packages：剔除
    "mystery-pkg",       # 完全未知：保守跳过
]


def check_priorities() -> None:
    result = compute_fast_scope(CHANNEL, SCOPES, CONFIG)
    selected = result["selected"]
    assert "own-project" in selected
    assert "repacked-deb" in selected
    assert "font-misans" in selected
    assert "theme-pack" in selected
    assert "new-tool-bin" in selected
    assert "rust-app" not in selected
    assert "zig-dep" not in selected
    # 关键：-bin 后缀不能盖过求值出的 source 分类
    assert "pretend-bin" not in selected, "-bin 后缀误盖 source 分类"
    assert "pretend-bin" in result["excluded_source"]
    assert "frozen-bin" not in selected
    assert "frozen-bin" in result["skipped_frozen"]
    assert "mystery-pkg" not in selected
    assert "mystery-pkg" in result["unknown"]


def check_no_scopes_file() -> None:
    """分类文件缺失：-bin/例外/always 仍进，其余保守跳过。"""
    result = compute_fast_scope(CHANNEL, None, CONFIG)
    selected = result["selected"]
    assert "new-tool-bin" in selected
    assert "own-project" in selected
    assert "repacked-deb" in selected
    # 无分类数据时 font-misans/theme-pack 落入 unknown（等周日探针）
    assert "font-misans" not in selected
    assert "font-misans" in result["unknown"]
    # pretend-bin 无分类数据时按 -bin 启发式进来——这是接受的方向：
    # 新包当日可用；若它其实是源码包，author 在 config 里登记的职责不变
    assert "pretend-bin" in selected


def check_frozen_never_selected() -> None:
    """冻结包即使同时命中多条入选规则也绝不进名单。"""
    config = dict(CONFIG)
    config["always_update"] = ["own-project", "frozen-bin"]
    result = compute_fast_scope(CHANNEL, SCOPES, config)
    assert "frozen-bin" not in result["selected"]


def check_indented_define_visible() -> None:
    """行首多一个空格的 define-public 也必须进名单。

    hardware.scm 的 opentabletdriver-bin 曾写成 " (define-public ..."，
    旧正则要求顶格，于是这个包从日更名单里静默消失，六周没动。
    """
    with tempfile.TemporaryDirectory() as tmp:
        scm = Path(tmp) / "sample.scm"
        scm.write_text(
            "(define-public top-level\n  (package))\n"
            " (define-public indented-one\n  (package))\n"
            "(define* (helper x) x)\n",
            encoding="utf-8",
        )
        names = scan_channel_package_names(Path(tmp))
    assert "top-level" in names
    assert "indented-one" in names, "缩进的 define-public 被漏掉了"
    assert "helper" not in names


def main() -> int:
    check_priorities()
    print("  ✓ priorities")
    check_no_scopes_file()
    print("  ✓ no scopes file fallback")
    check_frozen_never_selected()
    print("  ✓ frozen never selected")
    check_indented_define_visible()
    print("  ✓ indented define visible")
    print("fast_scope: all checks passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
