#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""check_refresh_writes 的回归检查：放行但没写盘的包必须被点名。

2026-12 的实测样本：plan 放行 12 个包，apply 之后只有 8 个真的产生 diff，
另外 4 个（模板实参 / inherit 包装）退出 0 却零改写，日志里没有任何一行
失败。这个检查是整条 refresh 链路上唯一能看见这个差异的地方。
"""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "check_refresh_writes.py"


def run(accepted: str, changed: list[str]) -> tuple[int, str]:
    with tempfile.TemporaryDirectory() as tmp:
        acc = Path(tmp) / "accepted.txt"
        chg = Path(tmp) / "changed.json"
        acc.write_text(accepted, encoding="utf-8")
        chg.write_text(json.dumps({"packages": changed}), encoding="utf-8")
        env = dict(os.environ)
        env.pop("CI", None)          # 本地语义：不建 issue
        env.pop("GITHUB_ACTIONS", None)
        result = subprocess.run(
            [sys.executable, str(SCRIPT),
             "--accepted", str(acc), "--changed", str(chg)],
            capture_output=True, text=True, env=env,
        )
        return result.returncode, result.stdout + result.stderr


# 1. 全部写盘 → 无告警
code, out = run("a b c", ["a", "b", "c"])
assert code == 0
assert "未写盘" not in out and "没写盘" not in out, out

# 2. 有放行但没写盘的包 → 点名，且不影响退出码（成功包照常提交）
code, out = run("a g0v0-bin c", ["a", "c"])
assert code == 0, "检查不得阻塞提交流程"
assert "g0v0-bin" in out, out
assert "::warning" in out, out

# 3. changed 文件缺失（脚本没跑/被跳过）→ 全部视为未写盘，不崩
with tempfile.TemporaryDirectory() as tmp:
    acc = Path(tmp) / "accepted.txt"
    acc.write_text("x y", encoding="utf-8")
    env = dict(os.environ)
    env.pop("CI", None)
    result = subprocess.run(
        [sys.executable, str(SCRIPT),
         "--accepted", str(acc), "--changed", str(Path(tmp) / "missing.json")],
        capture_output=True, text=True, env=env,
    )
    assert result.returncode == 0
    assert "x" in result.stdout and "y" in result.stdout

print("✓ refresh 写盘核对回归通过")
