#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""temurin handler 回归检查：tag 解析、排序、写回路径。

锁死的翻车点（均实战踩过，见 handlers/temurin_bin.py 注释）：
- tag 形状跨 major 拒收（jdk-17 的 tag 不能被 21 的解析器接受）；
- jdk-17.0.9+9.1 的小数 build 尾缀；
- 同 version 仅 build 变化的重钉（jdk8 b01→b02）；
- 写回时 build "2" 是四包共用字面量，替换必须限在包块内，
  不能咬到 temurin17 的同名字面量；
- 四包同文件批量写回的 splice 顺序。

不联网：写回用真实生产代码（parse_package_definitions +
update_package_in_file + apply_pending_updates）跑 java.scm 的 /tmp 副本。
"""
import re
import shutil
import sys
import tempfile
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

ROOT = Path(__file__).resolve().parents[3]
JAVA_SCM = ROOT / "modules/jeans/packages/java.scm"
NEW_HASH = "0" * 51 + "1"

passed, failed = 0, 0


def check(name, cond, detail=""):
    global passed, failed
    if cond:
        passed += 1
    else:
        failed += 1
        print(f"FAIL: {name} {detail}")


def main() -> None:
    from handlers.temurin_bin import _parse_tag, _sort_key, _version_newer
    from common.scm import parse_package_definitions
    from common.changes import update_package_in_file, apply_pending_updates

    # --- 1. tag 解析 ---
    check("parse jdk8u514-b01", _parse_tag(8, "jdk8u514-b01") == ("8u514", "01"),
          repr(_parse_tag(8, "jdk8u514-b01")))
    check("parse jdk-17.0.21.1+2", _parse_tag(17, "jdk-17.0.21.1+2") == ("17.0.21.1", "2"))
    check("parse 小数 build jdk-17.0.9+9.1",
          _parse_tag(17, "jdk-17.0.9+9.1") == ("17.0.9", "9.1"))
    check("reject 镜像 tag openjdk8u452-ga", _parse_tag(8, "openjdk8u452-ga") is None)
    check("reject GA 形状 jdk-17+35", _parse_tag(17, "jdk-17+35") is None)
    check("reject 跨 major tag", _parse_tag(21, "jdk-17.0.21.1+2") is None)

    # --- 2. 排序与新旧判定 ---
    check("17.0.21.1 > 17.0.9", _sort_key(17, "17.0.21.1") > _sort_key(17, "17.0.9"))
    check("8u515 newer than 8u514", _version_newer("8u514", "8u515", 8) is True)
    check("8u514 NOT newer than 8u515（拦截降级）",
          _version_newer("8u515", "8u514", 8) is False)
    check("同版本 jdk9+ 不算更新", _version_newer("17.0.21.1", "17.0.21.1", 17) is False)
    check("21.0.12 旧于 21.0.13.1 拦截",
          _version_newer("21.0.13.1", "21.0.12", 21) is False)
    check("25.0.6 新于 25.0.5.1", _version_newer("25.0.5.1", "25.0.6", 25) is True)

    # --- 3. 调用点正则命中真实文件的四个调用 ---
    content = JAVA_SCM.read_text()
    expected = {
        8: ("8u514", "01", "15fhnmzsxj2xb7rj8bl82pyx9gn62zacsc4bj5nq080x91aaiv97"),
        17: ("17.0.21.1", "2", "1d7pwqjw3n90smrm1i0ilifiwciivg6kp4f9d3nblsnvnvmca2hb"),
        21: ("21.0.13.1", "2", "0bi2yry9rpgwga6mm627fjky2spjxzdqa7kj5cxnjykfmvwr72mv"),
        25: ("25.0.5.1", "2", "1h32bacs5rx0j43f61y8ij985giih9cm1yagnv8rpz1y5jr923vn"),
    }
    call_re = lambda major: (  # noqa: E731
        r'\(make-temurin-bin\s+' + str(major)
        + r'\s+"([^"]+)"\s+"([^"]+)"\s+"([0-9a-z]{52})"')
    for major, exp in expected.items():
        m = re.search(call_re(major), content)
        check(f"调用点正则 major={major}",
              m is not None and m.groups() == exp,
              f"got {m.groups() if m else None}")

    def run_writeback(pkg_name, major, new_version, new_build, new_hash):
        """在 java.scm 的 /tmp 副本上复刻 handler 的改写路径。"""
        tmp = Path(tempfile.mkdtemp(prefix="temurin-test-")) / f"{pkg_name}.scm"
        shutil.copy(JAVA_SCM, tmp)
        pkgs = {p["name"]: p for p in parse_package_definitions(tmp.read_text(), tmp)}
        pkg = pkgs[pkg_name]
        m = re.search(call_re(major), pkg["content"])
        cur_v, cur_b, cur_h = m.group(1), m.group(2), m.group(3)
        change = update_package_in_file(tmp, pkg, new_version, new_hash)
        change["extra_replacements"] = [
            (f'"{cur_h}"', f'"{new_hash}"'),
            (f'"{cur_b}"', f'"{new_build}"'),
            (f'"{cur_v}"', f'"{new_version}"'),
        ]
        ok = apply_pending_updates([change])
        return ok, tmp.read_text()

    # --- 4. temurin21 bump 时 temurin17 共用 build "2" 不被咬 ---
    ok, out = run_writeback("temurin21-bin", 21, "21.0.14", "3", NEW_HASH)
    check("写回成功（temurin21 bump）", ok)
    check("temurin21 调用点改写", '(make-temurin-bin 21 "21.0.14" "3"' in out)
    check("temurin17 的 build \"2\" 原样保留",
          '(make-temurin-bin 17 "17.0.21.1" "2"' in out)
    check("temurin25 不受影响", '(make-temurin-bin 25 "25.0.5.1" "2"' in out)
    check("temurin8 不受影响", '(make-temurin-bin 8 "8u514" "01"' in out)
    check("新 hash 写入", f'"{NEW_HASH}"' in out)
    check("temurin21 旧 hash 消除",
          "0bi2yry9rpgwga6mm627fjky2spjxzdqa7kj5cxnjykfmvwr72mv" not in out)

    # --- 5. jdk8 同 version 换 build 重钉（b01→b02） ---
    ok, out = run_writeback("temurin8-bin", 8, "8u514", "02", NEW_HASH)
    check("jdk8 build 重钉 01→02", '(make-temurin-bin 8 "8u514" "02"' in out)
    check("jdk8 旧 hash 消除",
          "15fhnmzsxj2xb7rj8bl82pyx9gn62zacsc4bj5nq080x91aaiv97" not in out)
    check("jdk9+ 块不被 jdk8 重钉波及",
          '(make-temurin-bin 17 "17.0.21.1" "2"' in out
          and '(make-temurin-bin 25 "25.0.5.1" "2"' in out)

    # --- 6. jdk8 version bump + build 重置 ---
    ok, out = run_writeback("temurin8-bin", 8, "8u515", "01", NEW_HASH)
    check("jdk8 version bump 8u514→8u515", '(make-temurin-bin 8 "8u515" "01"' in out)

    # --- 7. 四包同文件批量写回（splice 顺序安全性） ---
    tmp = Path(tempfile.mkdtemp(prefix="temurin-test-")) / "allfour.scm"
    shutil.copy(JAVA_SCM, tmp)
    pkgs = {p["name"]: p for p in parse_package_definitions(tmp.read_text(), tmp)}
    plan = [("temurin8-bin", 8, "8u516", "03"),
            ("temurin17-bin", 17, "17.0.22", "3"),
            ("temurin21-bin", 21, "21.0.14", "3"),
            ("temurin25-bin", 25, "25.0.6", "3")]
    changes = []
    for name, major, nv, nb in plan:
        pkg = pkgs[name]
        m = re.search(call_re(major), pkg["content"])
        h = (str(major) + "a" * 52)[:52]
        change = update_package_in_file(tmp, pkg, nv, h)
        change["extra_replacements"] = [
            (f'"{m.group(3)}"', f'"{h}"'),
            (f'"{m.group(2)}"', f'"{nb}"'),
            (f'"{m.group(1)}"', f'"{nv}"'),
        ]
        changes.append(change)
    ok = apply_pending_updates(changes)
    out = tmp.read_text()
    check("四包批量写回成功", ok)
    for name, major, nv, nb in plan:
        check(f"批量 {name} 改写", f'(make-temurin-bin {major} "{nv}" "{nb}"' in out)

    print(f"\n{passed} passed, {failed} failed")
    if failed:
        sys.exit(1)
    print("temurin handler regression checks passed")


if __name__ == "__main__":
    main()
