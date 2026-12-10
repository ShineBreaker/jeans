#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""osu 系 AppImage 模板族更新处理器的回归检查（纯逻辑，不联网）。

这一族曾经连续多轮出现在 guix refresh 的「可更新」名单里却从不移动：
version/hash 是模板调用的位置实参，refresh 的字符串替换落在模板体
`(version version)` 上，退出 0 但零改写。处理器必须做到：

  1. 能从未改动的包定义里取出 包名/版本/hash 三个实参；
  2. 写盘只改这两个字面量，不碰模板体的其它内容；
  3. 上游 latest 指针回退时拒绝降级（日期式版本按前导数字段比较）；
  4. SPECS 里的 repo/tag/资产名与 games.scm 的实际定义一致——
     漂移了要测试先红，而不是上线后拼出一个 404 的 URL。
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts/check-updates"))

from common.changes import apply_pending_updates  # noqa: E402
from common.scm import parse_package_definitions  # noqa: E402
from handlers.appimage_template import (  # noqa: E402
    SPECS,
    _is_newer,
    build_change,
    parse_args,
    version_key,
)

SAMPLE = '''(define-public g0v0-bin
  (osu-lazer-appimage-package
   "g0v0-bin" "2026.1111.1-g0v0"
   "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
   #:repo "https://github.com/GooGuTeam/g0v0"
   #:tag-prefix "v"
   #:asset "g0v0.AppImage"))
'''

# 1. 实参解析
args = parse_args(SAMPLE)
assert args is not None, "模板调用的三个位置实参必须能解析出来"
assert args["name"] == "g0v0-bin"
assert args["version"] == "2026.1111.1-g0v0"
assert args["hash"] == "a" * 52

# 2. 版本只许前进
assert version_key("2026.1205.0-g0v0") == (2026, 1205, 0)
assert _is_newer("2026.1111.1-g0v0", "2026.1205.0-g0v0")
assert not _is_newer("2026.1205.0-g0v0", "2026.1117.0-lazer")
assert not _is_newer("3.0", "3.0")

# 3. 写盘：只替换版本与 hash 两个字面量
tmp = Path(__file__).resolve().parent / "_tmp_appimage_template.scm"
tmp.write_text(SAMPLE, encoding="utf-8")
try:
    package = {
        "name": "g0v0-bin",
        "version": None,        # 模板包的 version 字面量不在包块里
        "base32": None,
        "content": SAMPLE,
        "start_pos": 0,
        "end_pos": len(SAMPLE),
    }
    change = build_change(
        tmp, package,
        old_version="2026.1111.1-g0v0",
        old_hash="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
        new_version="2026.1205.0-g0v0",
        new_hash="1" * 52,
        url="https://example.invalid/g0v0.AppImage",
    )
    assert change is not None
    assert apply_pending_updates([change]), "更新必须落盘成功"
    written = tmp.read_text(encoding="utf-8")
    assert '"2026.1205.0-g0v0"' in written
    assert '"2026.1111.1-g0v0"' not in written
    assert '"' + "1" * 52 + '"' in written
    # 模板体与元数据不许被误改
    assert "(osu-lazer-appimage-package" in written
    assert '#:repo "https://github.com/GooGuTeam/g0v0"' in written
    assert '#:asset "g0v0.AppImage"' in written
finally:
    tmp.unlink(missing_ok=True)

# 4. SPECS 与 games.scm 的实际定义不漂移
games = ROOT / "modules/jeans/packages/games.scm"
blocks = {
    pkg["name"]: pkg["content"]
    for pkg in parse_package_definitions(games.read_text(encoding="utf-8"), games)
}
for name, spec in SPECS.items():
    assert name in blocks, f"{name} 不在 games.scm 里（改名或删了包？）"
    block = blocks[name]
    assert spec.repo in block, f"{name}: SPECS 的 {spec.repo} 与包定义不符"
    assert spec.asset in block, f"{name}: SPECS 的资产名 {spec.asset} 与包定义不符"
    parsed = parse_args(block)
    assert parsed and parsed["name"] == name, f"{name}: 模板实参解析失败"

print("✓ appimage 模板族处理器回归通过")
