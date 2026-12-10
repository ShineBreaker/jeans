#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""找出「guix refresh 放行、但一个字节都没写进包定义」的包。

这是 refresh 链路唯一的静默丢失形态：plan 阶段（不带 -u 的 dry-run）说
"would be upgraded"，apply 阶段也跑过了，但 `guix refresh -u` 对某些包
退出 0 却零改写——版本字段不是字面量时（模板生成的包指向模板体的
`(version version)`，`(inherit ...)` 包装包根本没有 version 字段），
`update-package-source` 的字符串替换找不到旧值，原样写回。

2026-12 实证：g0v0-bin / osu-lazer-bin / ez2lazer-bin / tuned 连续多轮
出现在「可更新」名单里却从未移动，日志里没有任何一行说失败。本脚本把
accepted 名单与真正产生 diff 的包名单对差，差异既打到 step summary，也开
issue 留痕（不阻塞提交：成功包的更新照常入库）。

用法（CI 在 "Record refresh-changed packages" 之后调用）：

    python3 scripts/check-updates/check_refresh_writes.py \
        --accepted /tmp/refresh-accepted.txt \
        --changed scripts/check-updates/refresh-updates.json
"""

import argparse
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from common.config import load_config  # noqa: E402
from common.issues import create_ci_issue  # noqa: E402


def read_names(path: Path) -> list[str]:
    try:
        return [n for n in path.read_text(encoding="utf-8").split() if n]
    except OSError:
        return []


def read_changed(path: Path) -> set[str]:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return set()
    return set(data.get("packages") or [])


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--accepted", required=True,
                        help="refresh_all.py --plan 写出的放行名单（空白分隔）")
    parser.add_argument("--changed", required=True,
                        help="refresh-changed-packages.sh 写出的实际改动 JSON")
    parser.add_argument("--config", default=str(
        Path(__file__).resolve().parent / "config.json"))
    parser.add_argument("--no-issue", action="store_true",
                        help="只打印，不创建 issue（本地调试用）")
    args = parser.parse_args(argv)

    accepted = read_names(Path(args.accepted))
    changed = read_changed(Path(args.changed))
    missing = [name for name in accepted if name not in changed]

    if not missing:
        print(f"✅ refresh 放行 {len(accepted)} 个包，全部写盘")
        return 0

    print(f"⚠️  refresh 放行 {len(accepted)} 个包，其中 {len(missing)} 个没写盘：")
    for name in missing:
        print(f"   - {name}")
        print(f"::warning title=refresh 未写盘::{name} 被 refresh 放行但包定义没有改动")

    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as port:
            port.write("\n### refresh 放行但未写盘\n\n")
            for name in missing:
                port.write(f"- `{name}`\n")
            port.write(
                "\n版本字段不是字面量（模板实参 / inherit 包装）时 `guix refresh -u` "
                "会退出 0 而零改写。给这类包登记专用处理器，或写进 "
                "`config.json` 的 `refresh_exclude` 并注明理由。\n"
            )

    if args.no_issue or os.environ.get("CI") is None:
        return 0

    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    body = [
        "`guix refresh` 的 plan 阶段放行了这些包，但 apply 之后包定义没有任何"
        "改动——版本字段不是字面量时 refresh 的字符串替换会静默落空。",
        "",
        "| 包名 |",
        "| --- |",
    ]
    body += [f"| `{name}` |" for name in missing]
    body += [
        "",
        "处理办法：给这类包登记专用处理器（例如 osu 系模板族走 "
        "`handlers/appimage_template.py`），或写进 `config.json` 的 "
        "`refresh_exclude` 并写明理由，让名单不再出现它。",
    ]
    create_ci_issue(
        f"refresh 放行但未写盘：{len(missing)} 个包（{today}）",
        "\n".join(body),
        load_config(Path(args.config)),
    )
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
