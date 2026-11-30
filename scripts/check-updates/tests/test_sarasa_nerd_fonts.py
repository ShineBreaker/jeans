#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""font-sarasa-gothic-nerd-* 专用 updater 的回归检查（纯逻辑，不联网）。

四条必须成立的行为：

  1. 构造器实参解析：版本/style/region/hash 全部按位置提取；slab 变体的
     #:slab? #t 不干扰第四个字符串（hash）的定位。
  2. 包名 ↔ 实参一致性：font-sarasa-gothic-nerd-mono-slab-sc 的实参必须是
     "mono"（基 style）+"sc"（region），资产名由包名重建。
  3. extra_replacements 写盘：版本与 hash 都是带引号的精确替换，不碰相邻
     包块（48 个包共享同一版本字符串，错位替换会整批钉错）。
  4. 解析失败要报错而不是猜：构造器形状漂移时 parse_ctor_args 返回 None，
     handler 抛 RetryableError，绝不写半个更新进去。
"""

import re
import shutil
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.changes import apply_pending_updates, update_package_in_file
from common.scm import parse_package_definitions
from handlers.sarasa_nerd_fonts import LEAF_RE, parse_ctor_args

REPO_ROOT = Path(__file__).resolve().parent.parent.parent.parent
SCM = REPO_ROOT / "modules/jeans/packages/fonts.scm"

failures = []


def check(label, cond):
    print(("  ok  " if cond else "  FAIL") + f" {label}")
    if not cond:
        failures.append(label)


# ── 1 & 2：对真实文件做全量解析一致性检查 ────────────────────────────────
if not SCM.exists():
    print(f"skip: {SCM} 不存在")
    sys.exit(1)

content = SCM.read_text(encoding="utf-8")
packages = parse_package_definitions(content, SCM)
leaves = [p for p in packages if LEAF_RE.match(p["name"])]
check("parse_package_definitions 找到 48 个叶包", len(leaves) == 48)

versions = set()
for p in leaves:
    args = parse_ctor_args(p["content"])
    check(f"{p['name']} 构造器实参可解析", args is not None)
    if args is None:
        continue
    style, region, h = args
    m = LEAF_RE.match(p["name"])
    base_style = m.group(1).replace("-slab", "")
    check(f"{p['name']} style 实参与包名一致", style == base_style)
    check(f"{p['name']} region 实参与包名一致", region == m.group(2))
    check(f"{p['name']} hash 是 52 字符 nix-base32",
          bool(re.fullmatch(r"[0-9a-z]{52}", h)))
    check(f"{p['name']} slab 标记与包名一致",
          ("#:slab? #t" in p["content"]) == m.group(1).endswith("-slab"))

# 版本是共享变量：叶包块内不应出现版本字符串字面量实参
shared_versions = re.findall(r'\(define\s+%sarasa-nerd-version\s+"([^"]+)"', content)
check("%sarasa-nerd-version 有且仅有一个 define", len(shared_versions) == 1)
check("叶包块内引用的是变量而非字面量",
      all('%sarasa-nerd-version' in p["content"] for p in leaves))

# 聚合包不在 LEAF_RE 里（否则会被误当叶包更新）
aggs = [p for p in packages if not LEAF_RE.match(p["name"])]
agg_names = sorted(p["name"] for p in aggs)
sarasa_aggs = [n for n in agg_names if n.startswith("font-sarasa-gothic-nerd")]
check("聚合包不被叶包正则捕获（7 个 sarasa 聚合）", len(sarasa_aggs) == 7)

# ── 3：extra_replacements 写盘不碰相邻包 ────────────────────────────────
with tempfile.TemporaryDirectory() as td:
    tmp = Path(td) / "font-sarasa-nerd.scm"
    shutil.copy(SCM, tmp)
    packages = parse_package_definitions(tmp.read_text(encoding="utf-8"), tmp)
    leaves = [p for p in packages if LEAF_RE.match(p["name"])]
    pending = []
    shared_versions = re.findall(
        r'\(define\s+%sarasa-nerd-version\s+"([^"]+)"',
        tmp.read_text(encoding="utf-8"))
    old_shared = shared_versions[0]
    new_v = "9.9.99-1"
    for p in leaves[:2]:
        style, region, h = parse_ctor_args(p["content"])
        new_h = ("1" if h[0] != "1" else "0") + h[1:]
        change = update_package_in_file(tmp, p, new_v, new_h)
        change["old_version"] = None
        change["old_base32"] = None
        change["extra_replacements"] = [
            (f'"{h}"', f'"{new_h}"'),
        ]
        change["module_replacements"] = [
            (f'(define %sarasa-nerd-version "{old_shared}")',
             f'(define %sarasa-nerd-version "{new_v}")'),
        ]
        pending.append(change)
    ok = apply_pending_updates(pending)
    check("apply_pending_updates 成功", ok)

    packages2 = parse_package_definitions(tmp.read_text(encoding="utf-8"), tmp)
    leaves2 = [p for p in packages2 if LEAF_RE.match(p["name"])]
    a1 = parse_ctor_args(leaves2[0]["content"])
    a2 = parse_ctor_args(leaves2[1]["content"])
    a3 = parse_ctor_args(leaves2[2]["content"])
    new_shared = re.findall(
        r'\(define\s+%sarasa-nerd-version\s+"([^"]+)"',
        tmp.read_text(encoding="utf-8"))
    check("共享版本 define 行被改写一次且仅一次",
          new_shared == ["9.9.99-1"])
    check("第一个叶包 hash 被改写", a1[2] != parse_ctor_args(leaves[0]["content"])[2])
    check("第二个叶包 hash 被改写", a2[2] != parse_ctor_args(leaves[1]["content"])[2])
    check("第三个叶包 hash 不受影响", a3[2] == parse_ctor_args(leaves[2]["content"])[2])

# ── 4：构造器形状漂移时 parse_ctor_args 返回 None ───────────────────────
broken = """(define-public font-sarasa-gothic-nerd-gothic-cl
  (make-sarasa-gothic-nerd-font
    "1.0.43-0"
    "gothic"
    "cl"
    "0abc"))
"""
check("形状漂移返回 None", parse_ctor_args(broken) is None)

print()
if failures:
    print(f"FAILED: {len(failures)} 项")
    sys.exit(1)
print("sarasa nerd fonts updater checks passed")
