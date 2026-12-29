#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""merge_crate_inputs git-dependency parsing regression test.

bug 实证（2026-12-06，issue #113）：helix-steel 的 steel 依赖从
118fb9f 升到 b4c8eb6，merge 脚本只认 crate-source 形式，git origin
定义被整体漏掉，input list 不含任何 steel-core，构建死于
`failed to select a version for the requirement sha2 = "^0.11"`。
"""
import subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
IMPORT = '''(define rust-foo-1.0.0
  (crate-source "foo" "1.0.0"
                "0123456789abcdefghijklmnopqrstuv"))

(define rust-steel-core-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-core" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))
'''
TARGET = '''(define-module (jeans packages rust-crates))

(define ssss-separator "marker")

(define-cargo-inputs lookup-cargo-inputs
                     (demo-pkg =>
                              (list rust-foo-0.9.0)))
'''

failures = 0

def check_git_defines_inserted():
    global failures
    with tempfile.TemporaryDirectory() as td:
        t = Path(td) / 'target.scm'; t.write_text(TARGET)
        i = Path(td) / 'import.scm'; i.write_text(IMPORT)
        r = subprocess.run(
            [sys.executable, str(HERE / 'merge_crate_inputs.py'),
             'demo-pkg', str(t), str(i)],
            capture_output=True, text=True)
        assert r.returncode == 0, f"merge failed: {r.stderr[-400:]}"
        out = t.read_text()
        assert 'rust-steel-core-0.8.3.b4c8eb6' in out, \
            "git-origin define was not inserted (crate-source-only regression)"
        assert 'b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2' in out
        # input list must contain both crates
        assert 'rust-steel-core-0.8.3.b4c8eb6' in out[out.index('(demo-pkg'):], \
            "git crate missing from the input list"
        assert 'rust-foo-1.0.0' in out[out.index('(demo-pkg'):]
    print("PASS git defines merged into target + input list")

def check_balance():
    global failures
    # same run: the file must still be balanced for guile
    with tempfile.TemporaryDirectory() as td:
        t = Path(td) / 'target.scm'; t.write_text(TARGET)
        i = Path(td) / 'import.scm'; i.write_text(IMPORT)
        subprocess.run([sys.executable, str(HERE / 'merge_crate_inputs.py'),
                        'demo-pkg', str(t), str(i)], capture_output=True)
        depth = 0
        for ch in t.read_text():
            if ch == '(': depth += 1
            elif ch == ')': depth -= 1
            assert depth >= 0, "unbalanced: negative depth"
        assert depth == 0, f"unbalanced parens, final depth {depth}"
    print("PASS output parens balanced")

MULTILINE_IMPORT = '''(define rust-foo-1.0.0
  (crate-source "foo" "1.0.0"
                "0123456789abcdefghijklmnopqrstuv"))

(define rust-tikv-jemalloc-sys-0.7.1+5.3.1-0-g81034ce1f1373e37dc865038e1bc8eeecf559ce8
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "tikv-jemalloc-sys"
                "0.7.1+5.3.1-0-g81034ce1f1373e37dc865038e1bc8eeecf559ce8"
                "1w17qfz5r09q5jchapwlvrsphmx91f36fj072h1sxd46hg3jaa0s"))
'''


def check_multiline_crate_source():
    """带 TODO REVIEW 的 crate-source 名字/版本/哈希各占一行，也必须被解析。

    2026-12-29 实证：这个形态的 define 被 DEF_RE 漏掉，直接从新 input 列表里
    消失（neomacs-next 的 tikv-jemalloc-sys）。
    """
    global failures
    with tempfile.TemporaryDirectory() as td:
        t = Path(td) / 'target.scm'; t.write_text(TARGET)
        i = Path(td) / 'import.scm'; i.write_text(MULTILINE_IMPORT)
        r = subprocess.run(
            [sys.executable, str(HERE / 'merge_crate_inputs.py'),
             'demo-pkg', str(t), str(i)],
            capture_output=True, text=True)
        assert r.returncode == 0, f"merge failed: {r.stderr[-400:]}"
        out = t.read_text()
        assert 'rust-tikv-jemalloc-sys-0.7.1' in out[out.index('(demo-pkg'):], \
            "multiline crate-source missing from the input list"
        assert 'rust-foo-1.0.0' in out[out.index('(demo-pkg'):]
    print("PASS multiline crate-source parsed into input list")


for f in (check_git_defines_inserted, check_balance, check_multiline_crate_source):
    try:
        f()
    except AssertionError as e:
        failures += 1
        print(f"FAIL {f.__name__}: {e}")
sys.exit(1 if failures else 0)
