#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""asar 锚点命中策略的回归测试（modules/jeans/build/asar-guix-paths.py）。

策略是「至少命中一次，命中就全部改写」，不是「精确等于记录值」：上游每发
一版都可能合并或新增调用点，精确断言会让每次发版都红（2026-12-04 周检
cindy-cn-bin 的 pw-record 命中 2 次、记录值 1 次，整轮构建闸门因此失败）。
次数漂移只打一行 stderr 留痕，0 次才失败。

夹具是手工拼的最小 asar（格式同上游：16 字节前缀 + 4 字节对齐的 JSON header
+ 紧凑 payload），不依赖真实 Electron 产物。
"""

import importlib.util
import io
import json
import re
import struct
import subprocess
import sys
import tempfile
from contextlib import redirect_stderr
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]
SCRIPT = ROOT / "modules/jeans/build/asar-guix-paths.py"


def load_module():
    spec = importlib.util.spec_from_file_location("asar_guix_paths", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


AGP = load_module()
failures = 0


def align4(n):
    return (n + 3) // 4 * 4


def write_asar(path, members, with_integrity=()):
    """按 asar 格式写一个最小包。members: [(成员路径, bytes)]。"""
    header = {"files": {}}
    payload = b""
    offset = 0
    for name, data in members:
        node = header
        parts = name.split("/")
        for part in parts[:-1]:
            node = node["files"].setdefault(part, {"files": {}})
        entry = {"size": len(data), "offset": str(offset)}
        if name in with_integrity:
            entry["integrity"] = AGP.integrity_of(data)
        node["files"][parts[-1]] = entry
        payload += data
        offset += len(data)

    raw = json.dumps(header, separators=(",", ":")).encode("utf-8")
    padded = align4(len(raw))
    header_payload = 4 + padded
    header_pickle = 4 + header_payload
    blob = bytearray(16 + padded + len(payload))
    struct.pack_into("<IIII", blob, 0, 4, header_pickle, header_payload, len(raw))
    blob[16:16 + len(raw)] = raw
    blob[16 + padded:] = payload
    path.write_bytes(bytes(blob))


def check_drift_patches_and_warns():
    """记录值 2、实际 1：照常改写，只警告，不中止构建。"""
    global failures
    with tempfile.TemporaryDirectory() as td:
        src = 'const a="/usr/bin/xdotool";'
        asar_path = Path(td) / "app.asar"
        write_asar(asar_path, [(".vite/build/bootstrap.js", src.encode())])
        asar = AGP.Asar(asar_path)
        edits = [('"/usr/bin/xdotool"', 'gxResolveBin("xdotool")', 2)]
        err = io.StringIO()
        with redirect_stderr(err):
            updates = AGP.patch_chunks(asar, "cindy", [".vite/build/"], edits)
        assert ".vite/build/bootstrap.js" in updates, "漂移后没有改写 chunk"
        out = updates[".vite/build/bootstrap.js"].decode()
        assert 'gxResolveBin("xdotool")' in out, "改写内容缺失"
        assert "/usr/bin/xdotool" not in out, "原字面量仍在"
        assert "记录值 2" in err.getvalue(), f"漂移没有留痕：{err.getvalue()!r}"
    print("PASS 命中次数漂移：照常改写 + stderr 留痕")


def check_zero_hit_fails():
    """0 次命中仍然失败——那才是路径写法变了。"""
    global failures
    with tempfile.TemporaryDirectory() as td:
        asar_path = Path(td) / "app.asar"
        write_asar(asar_path,
                   [(".vite/build/bootstrap.js", b'const a="/usr/bin/xdotool";')])
        asar = AGP.Asar(asar_path)
        edits = [('"/usr/bin/grim"', 'gxResolveBin("grim")', 1)]
        try:
            AGP.patch_chunks(asar, "cindy", [".vite/build/"], edits)
        except SystemExit as exc:
            assert "锚点未命中" in str(exc), f"错误信息不对：{exc}"
        else:
            raise AssertionError("锚点未命中却没有失败")
    print("PASS 0 次命中：失败")


def check_regex_miss_reports_all():
    """正则锚点 0 命中：报出 pattern 原文，且多处未命中一次列全。"""
    global failures
    with tempfile.TemporaryDirectory() as td:
        asar_path = Path(td) / "app.asar"
        write_asar(asar_path,
                   [(".vite/build/bootstrap.js", b'const a="/usr/bin/xdotool";')])
        asar = AGP.Asar(asar_path)
        edits = [
            (re.compile(r'spawn\("/bin/bash",\[([A-Za-z_$][\w$]*)\]'),
             r'spawn(gxResolveBin("bash"),[\1]', 1),
            ('"/usr/bin/grim"', 'gxResolveBin("grim")', 1),
        ]
        try:
            AGP.patch_chunks(asar, "cindy", [".vite/build/"], edits)
        except SystemExit as exc:
            msg = str(exc)
            assert "2 条锚点未命中" in msg, f"没有一次列全：{msg}"
            assert "spawn" in msg and "/bin/bash" in msg, \
                f"正则锚点没有原文：{msg}"
            assert '"/usr/bin/grim"' in msg, f"字面量锚点没有原文：{msg}"
        except TypeError as exc:
            raise AssertionError(f"正则锚点报错时崩了：{exc}")
        else:
            raise AssertionError("锚点未命中却没有失败")
    print("PASS 正则锚点 0 命中：报原文，多处一次列全")


def check_check_mode_never_writes():
    """--check：漂移只报不写盘；已打过补丁的包跳过而不是报错。"""
    global failures
    with tempfile.TemporaryDirectory() as td:
        raw = Path(td) / "app.asar"
        write_asar(raw, [(".vite/build/bootstrap.js",
                          b'const a="/usr/bin/xdotool";')])
        before = raw.read_bytes()
        proc = subprocess.run(
            [sys.executable, str(SCRIPT), "--check", "cindy", str(raw)],
            capture_output=True, text=True,
        )
        assert proc.returncode != 0, "漂移没有被判失败"
        assert "锚点未命中" in proc.stderr, f"没有报出未命中：{proc.stderr!r}"
        assert raw.read_bytes() == before, "预检改写了制品"

        patched = Path(td) / "patched.asar"
        write_asar(patched, [(".vite/build/bootstrap.js",
                             b'function gxResolveBin(x){return x}\n')])
        proc = subprocess.run(
            [sys.executable, str(SCRIPT), "--check", "cindy", str(patched)],
            capture_output=True, text=True,
        )
        assert proc.returncode == 0, f"已打过补丁的包被报错：{proc.stderr!r}"
        assert "已打过补丁" in proc.stdout, proc.stdout
    print("PASS --check：漂移只报不写盘，已打补丁跳过")


def check_native_host_anchor_rewrites():
    """0.1.180 起 native binding 路径在独立函数内：优先 gxNativeHostBinary。"""
    global failures
    with tempfile.TemporaryDirectory() as td:
        src = (
            'function nativeBinarySourceCandidates(l,R,Ot,Kt){'
            'const Zt=path$3.join(l,R+"-"+Ot,Kt);'
            'return R==="win32"&&Ot==="arm64"?[Zt,path$3.join(l,"win32-x64",Kt)]:[Zt]}'
        )
        asar_path = Path(td) / "app.asar"
        write_asar(asar_path, [(".vite/build/bootstrap.js", src.encode())])
        asar = AGP.Asar(asar_path)
        anchor = next(item for item in AGP.SPECS["cindy"]["edits"]
                      if isinstance(item[0], re.Pattern)
                      and "nativeBinarySourceCandidates" in item[0].pattern)
        updates = AGP.patch_chunks(asar, "cindy", [".vite/build/"], [anchor])
        out = updates[".vite/build/bootstrap.js"].decode()
        assert 'const Zt=(gxNativeHostBinary()||path$3.join(l,R+"-"+Ot,Kt))' in out, \
            f"native host 锚点没有改写：{out[:500]}"
    print("PASS native binding 锚点：优先 gxNativeHostBinary")


def check_audio_exec_anchor_rewrites():
    """音频静音 exec 模板：模板字符串与 concat 两种写法都改成 gxResolveBin。"""
    global failures
    anchor = next(item for item in AGP.SPECS["cindy"]["edits"]
                  if isinstance(item[0], re.Pattern)
                  and "/usr/bin/" in item[0].pattern
                  and "exec" in item[0].pattern)
    cases = (
        ('const a=await exec$7(`/usr/bin/${Kt}`,Zt,{timeout:2e3});',
         'exec$7(gxResolveBin(Kt),Zt,{timeout:2e3})'),
        ('const a=await exec$7("/usr/bin/".concat(Kt),Zt,{timeout:2e3});',
         'exec$7(gxResolveBin(Kt),Zt,{timeout:2e3})'),
    )
    for src, expected in cases:
        with tempfile.TemporaryDirectory() as td:
            asar_path = Path(td) / "app.asar"
            write_asar(asar_path, [(".vite/build/bootstrap.js", src.encode())])
            asar = AGP.Asar(asar_path)
            updates = AGP.patch_chunks(asar, "cindy", [".vite/build/"], [anchor])
            out = updates[".vite/build/bootstrap.js"].decode()
            assert expected in out, f"audio 锚点没有改写：{out[:500]}"
            assert "/usr/bin/" not in out, f"旧路径仍在：{out[:500]}"
    print("PASS audio exec 锚点：模板字符串与 concat 均改写")


def check_packages_cover_specs():
    """PACKAGES 必须满覆盖 SPECS：漏登记的包在日更预检里是静默跳过。"""
    global failures
    assert set(AGP.PACKAGES.values()) == set(AGP.SPECS), (
        f"PACKAGES 与 SPECS 不平：{set(AGP.SPECS) ^ set(AGP.PACKAGES.values())}")
    proc = subprocess.run([sys.executable, str(SCRIPT), "--packages"],
                          capture_output=True, text=True)
    assert proc.returncode == 0, proc.stderr
    assert json.loads(proc.stdout) == AGP.PACKAGES, proc.stdout
    print("PASS --packages 与 SPECS 一致")


def check_repack_roundtrip():
    """改写后重打包，未改动成员逐字节保留，integrity 仍然对得上。"""
    global failures
    with tempfile.TemporaryDirectory() as td:
        asar_path = Path(td) / "app.asar"
        keep = b"console.log('untouched');"
        write_asar(
            asar_path,
            [(".vite/build/bootstrap.js", b'const a="/usr/bin/xdotool";'),
             (".vite/build/other.js", keep)],
            with_integrity={".vite/build/other.js"},
        )
        asar = AGP.Asar(asar_path)
        updates = AGP.patch_chunks(
            asar, "cindy", [".vite/build/"],
            [('"/usr/bin/xdotool"', 'gxResolveBin("xdotool")', 2)])
        data = AGP.repack(asar, updates)
        asar_path.write_bytes(data)

        checked, tolerated = AGP.verify(asar_path)
        assert checked == 1, f"integrity 校验覆盖了 {checked} 个成员，期望 1"
        assert not tolerated, f"不该有容忍项：{tolerated}"

        repacked = AGP.Asar(asar_path)
        members = dict(repacked.walk())
        other = repacked.read(members[".vite/build/other.js"])
        assert other == keep, "未改动的成员字节变了"
        patched = repacked.read(members[".vite/build/bootstrap.js"]).decode()
        assert 'gxResolveBin("xdotool")' in patched, "重打包后改写丢失"
        assert "function gxResolveBin(" in patched, "helper 没有注入"
    print("PASS 重打包：未改动成员原样保留，integrity 通过")


for f in (check_drift_patches_and_warns, check_zero_hit_fails,
          check_regex_miss_reports_all, check_check_mode_never_writes,
          check_native_host_anchor_rewrites,
          check_audio_exec_anchor_rewrites,
          check_packages_cover_specs, check_repack_roundtrip):
    try:
        f()
    except AssertionError as e:
        failures += 1
        print(f"FAIL {f.__name__}: {e}")
sys.exit(1 if failures else 0)
