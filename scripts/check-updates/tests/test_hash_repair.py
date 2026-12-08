#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""构建闸门的源码 hash 重钉（`test_updated_packages.repair_source_hash`）。

`guix refresh -u` 会给 git-fetch 包重算 sha256，但重算值与构建器实产不一致：
commit 没变、只换了 hash，构建随即报 hash mismatch（2026-12-08 周检实证：
sbcl-cl-enchant / waydroid-helper-se 连续两轮把周检拖红，lem-next 因依赖
sbcl-cl-enchant 一并失败）。构建器的 actual hash 才是固定输出该有的值。
"""

import sys
import tempfile
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parent))

import test_updated_packages as tup  # noqa: E402


failures = 0

EXPECTED = "1d0b8743g4y75jl69rq75m8csa5af2fwlxkfvs2p06rsx9dljh79"
ACTUAL = "0a6gvj2gnb680pg0372dxj0bydnax08jf4adk9iybhidvjvihqxz"

FAILURE_OUTPUT = f"""building /gnu/store/xxx-sbcl-cl-enchant-checkout.drv...
r:sha256 hash mismatch for /gnu/store/53h5mn2b1vqjszl1kqy14xgci4ymjyk5-sbcl-cl-enchant-checkout:
  expected hash: {EXPECTED}
  actual hash:   {ACTUAL}
build of /gnu/store/xxx-checkout.drv failed
"""


def make_tree(td):
    root = Path(td)
    packages = root / "modules/jeans/packages"
    packages.mkdir(parents=True)
    scm = packages / "lisp.scm"
    scm.write_text(
        '(define-public sbcl-cl-enchant\n'
        '  (package\n'
        '    (source (origin\n'
        '              (method git-fetch)\n'
        f'              (sha256 (base32 "{EXPECTED}"))))))\n')
    return root, scm


def check_repin_rewrites_file():
    global failures
    with tempfile.TemporaryDirectory() as td:
        root, scm = make_tree(td)
        original = tup.REPO_ROOT
        tup.REPO_ROOT = root
        try:
            note = tup.repair_source_hash("sbcl-cl-enchant", FAILURE_OUTPUT)
        finally:
            tup.REPO_ROOT = original
        assert note, "没有识别出 hash mismatch"
        assert ACTUAL in note and EXPECTED in note, f"说明不对：{note}"
        text = scm.read_text()
        assert ACTUAL in text and EXPECTED not in text, "包定义没有重钉"
    print("PASS hash mismatch：包定义重钉到构建器实产值")


def check_no_mismatch_is_noop():
    global failures
    with tempfile.TemporaryDirectory() as td:
        root, scm = make_tree(td)
        before = scm.read_text()
        original = tup.REPO_ROOT
        tup.REPO_ROOT = root
        try:
            assert tup.repair_source_hash("x", "some other error") is None
            # expected == actual（只是重算结果相同）不动文件
            same = (f"  expected hash: {EXPECTED}\n"
                    f"  actual hash:   {EXPECTED}\n")
            assert tup.repair_source_hash("x", same) is None
        finally:
            tup.REPO_ROOT = original
        assert scm.read_text() == before
    print("PASS 非 hash mismatch / 两值相同：不动文件")


def check_unknown_hash_is_noop():
    global failures
    with tempfile.TemporaryDirectory() as td:
        root, scm = make_tree(td)
        before = scm.read_text()
        original = tup.REPO_ROOT
        tup.REPO_ROOT = root
        try:
            unknown = (f"  expected hash: {'z' * 52}\n"
                       f"  actual hash:   {ACTUAL}\n")
            assert tup.repair_source_hash("x", unknown) is None
        finally:
            tup.REPO_ROOT = original
        assert scm.read_text() == before
    print("PASS 仓库里找不到该 hash：不动文件")



def check_reapply_after_recover():
    """Recover 回滚+重放后，build-report 里的重钉记录要能再打回去。"""
    global failures
    import json
    with tempfile.TemporaryDirectory() as td:
        root, scm = make_tree(td)
        report = Path(td) / "build-report.json"
        report.write_text(json.dumps({
            "packages": [
                {"name": "sbcl-cl-enchant", "success": True,
                 "hash_repaired": f"modules/jeans/packages/lisp.scm: "
                                  f"{EXPECTED} -> {ACTUAL}"},
                {"name": "other", "success": True},
            ]
        }), encoding="utf-8")
        original_root, original_report = tup.REPO_ROOT, tup.BUILD_REPORT_FILE
        tup.REPO_ROOT, tup.BUILD_REPORT_FILE = root, report
        try:
            assert tup.reapply_hash_repairs() == 0
        finally:
            tup.REPO_ROOT, tup.BUILD_REPORT_FILE = original_root, original_report
        text = scm.read_text()
        assert ACTUAL in text and EXPECTED not in text, "重钉没有重新应用"
    print("PASS Recover 后重新应用重钉")


for f in (check_repin_rewrites_file, check_no_mismatch_is_noop,
          check_unknown_hash_is_noop, check_reapply_after_recover):
    try:
        f()
    except AssertionError as e:
        failures += 1
        print(f"FAIL {f.__name__}: {e}")
sys.exit(1 if failures else 0)
