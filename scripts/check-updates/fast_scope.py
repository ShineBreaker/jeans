#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""fast-update 流水线（无 Guix daemon）的更新范围计算。

日更流水线不装 Guix，跑不了 package-scope.scm 的求值探针。分类数据来源
改为**周检流水线持久化的求值结果**（scripts/check-updates/package-scopes.json，
每周日由 auto-update.yml 写入并随自动更新提交入库），叠加 config.json
里的两份名单与 `-bin` 命名约定。三者的优先级与 package_scope.py 的
classify() 对齐：

1. config.json `always_update` —— 作者自己的项目，最快节奏
2. config.json `prebuilt_packages` —— 构建系统看不出的重打包/数据包
3. 持久化分类为 source 的包 —— **硬性排除**（cargo/zig/emacs 等编译型，
   它们的日更无构建闸门， breakage 会直接进通道）
4. `-bin` 后缀 —— 通道命名约定的预编译包（新包当日即可进日更，
   不必等周日探针刷新）
5. 持久化分类为 prebuilt 的包 —— font/copy/trivial 等非 -bin 数据包

不在持久化分类里、又不符合任何启发式的包（如新加入的源码包）不进
日更名单——它们等周日的全量流水线接管，这正是"宁可漏一天、不可错更"
的方向。skip_packages（冻结名单）最后再剔：update_versions.py 把 --only
当人工点名会绕过 skip，所以名单里绝不能出现冻结包。

用法：
    python3 fast_scope.py --out /tmp/fast-python.txt
退出码：0=成功，2=输入损坏（名单为空或分类文件缺失）。
"""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Set

CHECK_UPDATES_DIR = Path(__file__).resolve().parent
SCOPES_FILE = CHECK_UPDATES_DIR / "package-scopes.json"
CONFIG_FILE = CHECK_UPDATES_DIR / "config.json"

SOURCE_SCOPES = {"source"}


def load_json(path: Path) -> Dict[str, Any]:
    with open(path, encoding="utf-8") as port:
        return json.load(port)


def compute_fast_scope(
    channel_packages: List[str],
    scopes_data: Optional[Dict[str, Any]],
    config: Dict[str, Any],
) -> Dict[str, Any]:
    """计算日更名单，返回 {selected, excluded_source, unknown, skipped_frozen}。

    channel_packages：本通道全部包名（由调用方从 .scm 扫描或持久化文件给出）。
    """
    always_update = set(config.get("always_update", []))
    prebuilt_packages = set(config.get("prebuilt_packages", []))
    skip_packages = set(config.get("skip_packages", []))

    persisted: Dict[str, str] = {}
    if scopes_data:
        for row in scopes_data.get("packages", []):
            persisted[row["name"]] = row.get("scope") or ""

    selected: List[str] = []
    excluded_source: List[str] = []
    unknown: List[str] = []
    for name in sorted(set(channel_packages)):
        scope = persisted.get(name)
        if name in always_update:
            selected.append(name)
            continue
        if name in prebuilt_packages:
            selected.append(name)
            continue
        if scope in SOURCE_SCOPES:
            excluded_source.append(name)
            continue
        if name.endswith("-bin"):
            selected.append(name)
            continue
        if scope == "prebuilt":
            selected.append(name)
            continue
        # 持久化分类缺失/不在其中：源码包可能藏身于此，保守跳过
        unknown.append(name)

    frozen_in_scope = sorted(n for n in selected if n in skip_packages)
    selected = [n for n in selected if n not in skip_packages]
    return {
        "selected": selected,
        "excluded_source": sorted(excluded_source),
        "unknown": sorted(unknown),
        "skipped_frozen": frozen_in_scope,
    }


def scan_channel_package_names(packages_dir: Path) -> List[str]:
    """从 .scm 文本扫 define-public 包名（daemonless，粗糙但够用：
    只为喂名单，不求版本字段）。排除 rust-crates.scm（import 管理）。"""
    import re

    names: List[str] = []
    # 行首空白可有可无：缩进一个空格的定义（hardware.scm 的
    # opentabletdriver-bin）曾因此整个包从日更名单里消失。
    define_re = re.compile(
        r"^[ \t]*\(define-public\s+([A-Za-z0-9_.+-]+)", re.MULTILINE
    )
    for scm in sorted(packages_dir.glob("*.scm")):
        if scm.name == "rust-crates.scm":
            continue
        try:
            text = scm.read_text(encoding="utf-8")
        except OSError:
            continue
        names.extend(define_re.findall(text))
    return sorted(set(names))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True,
                        help="写出的包名清单（一行一个，喂 update_versions.py --only）")
    parser.add_argument("--report", default="",
                        help="可选：分类明细 JSON 输出路径")
    parser.add_argument("--scopes", default=str(SCOPES_FILE),
                        help="持久化分类文件（默认 scripts/check-updates/package-scopes.json）")
    parser.add_argument("--config", default=str(CONFIG_FILE))
    parser.add_argument("--packages-dir",
                        default=str(CHECK_UPDATES_DIR.parent.parent / "modules" / "jeans" / "packages"))
    args = parser.parse_args()

    scopes_path = Path(args.scopes)
    scopes_data: Optional[Dict[str, Any]] = None
    if scopes_path.is_file():
        try:
            scopes_data = load_json(scopes_path)
        except (json.JSONDecodeError, OSError) as e:
            print(f"⚠️  分类文件损坏（{e}），退化到纯启发式", file=sys.stderr)
    else:
        print(f"⚠️  分类文件不存在（{scopes_path}），退化到纯启发式", file=sys.stderr)

    config = load_json(Path(args.config)) if Path(args.config).is_file() else {}
    channel = scan_channel_package_names(Path(args.packages_dir))
    if not channel:
        print("fast_scope: 扫不到任何包定义，输入损坏", file=sys.stderr)
        return 2

    result = compute_fast_scope(channel, scopes_data, config)
    if not result["selected"]:
        print("fast_scope: 日更名单为空（全部命中排除规则？），拒绝继续", file=sys.stderr)
        return 2

    with open(args.out, "w", encoding="utf-8") as port:
        port.write("\n".join(result["selected"]) + "\n")

    if args.report:
        with open(args.report, "w", encoding="utf-8") as port:
            json.dump({
                "channel_total": len(channel),
                "selected_count": len(result["selected"]),
                "scopes_file": str(scopes_path),
                "scopes_file_present": scopes_data is not None,
                **result,
            }, port, ensure_ascii=False, indent=2)
            port.write("\n")

    print(
        f"fast scope: {len(result['selected'])}/{len(channel)} 个包进日更"
        f"（源码排除 {len(result['excluded_source'])}，"
        f"未知跳过 {len(result['unknown'])}，"
        f"冻结剔除 {len(result['skipped_frozen'])}）"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
