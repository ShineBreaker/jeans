#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""fast_validate 回归测试：用构造的 zip/tar/deb 夹具验证格式探测、
解包与 ELF 计数判定。不发网络请求、不用 guix。"""

import gzip
import io
import os
import sys
import tarfile
import tempfile
import zlib
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from fast_validate import (  # noqa: E402
    artifact_key,
    cached_artifact_path,
    check_asar_anchors,
    check_electron_entrypoint,
    detect_format,
    expected_electron_entry,
    validate_artifact,
    validate_pending_changes,
)


FAKE_ELF = b"\x7fELF" + b"\x02\x01\x01" + b"\x00" * 100
SCRIPT = b"#!/bin/sh\necho hi\n"


def make_zip(path: str, entries: dict[str, bytes]) -> None:
    import zipfile

    with zipfile.ZipFile(path, "w") as zf:
        for name, data in entries.items():
            zf.writestr(name, data)


def make_tar_gz(path: str, entries: dict[str, bytes]) -> None:
    with tarfile.open(path, "w:gz") as tf:
        for name, data in entries.items():
            info = tarfile.TarInfo(name)
            info.size = len(data)
            tf.addfile(info, io.BytesIO(data))


def ar_member(name: str, data: bytes) -> bytes:
    """ar 归档成员：60 字节头 + 数据 + 偶对齐。"""
    header = (
        f"{name:<16}{0:<12}{0:<6}{0:<6}{0o100644:<8}{len(data):<10}`\n"
    ).encode("ascii")
    blob = header + data
    if len(data) % 2:
        blob += b"\n"
    return blob


def make_deb(path: str, entries: dict[str, bytes], compress: str = "gz") -> None:
    import io as _io

    tar_buf = _io.BytesIO()
    with tarfile.open(fileobj=tar_buf, mode="w") as tf:
        for name, data in entries.items():
            info = tarfile.TarInfo(name)
            info.size = len(data)
            tf.addfile(info, _io.BytesIO(data))
    tar_raw = tar_buf.getvalue()
    if compress == "gz":
        comp = zlib.compressobj(9, zlib.DEFLATED, zlib.MAX_WBITS | 16)
        data_tar = comp.compress(tar_raw) + comp.flush()
        member_name = "data.tar.gz"
    else:
        data_tar = tar_raw
        member_name = "data.tar"
    control = ar_member("control.tar.gz", zlib.compress(b"x"))
    debian_binary = ar_member("debian-binary", b"2.0\n")
    blob = b"!<arch>\n" + debian_binary + control + ar_member(member_name, data_tar)
    Path(path).write_bytes(blob)


def check_detect() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        zip_path = os.path.join(tmp, "a.zip")
        make_zip(zip_path, {"bin/x": FAKE_ELF})
        assert detect_format(zip_path) == "zip"

        tar_path = os.path.join(tmp, "a.tar.gz")
        make_tar_gz(tar_path, {"bin/x": FAKE_ELF})
        assert detect_format(tar_path) == "tar.gz"

        deb_path = os.path.join(tmp, "a.deb")
        make_deb(deb_path, {"usr/bin/x": FAKE_ELF})
        assert detect_format(deb_path) == "deb"

        elf_path = os.path.join(tmp, "binraw")
        Path(elf_path).write_bytes(FAKE_ELF)
        assert detect_format(elf_path) == "elf"

        unknown = os.path.join(tmp, "blob")
        Path(unknown).write_bytes(b"\x00" * 32)
        assert detect_format(unknown) == "unknown"


def make_tar_with_absolute_link(path: str, entries: dict[str, bytes]) -> None:
    """构造带绝对链接的 tar.gz（crommacode deb 的结构）。"""
    with tarfile.open(path, "w:gz") as tf:
        for name, data in entries.items():
            info = tarfile.TarInfo(name)
            info.size = len(data)
            tf.addfile(info, io.BytesIO(data))
        link = tarfile.TarInfo("usr/bin/link")
        link.type = tarfile.SYMTYPE
        link.linkname = "/opt/app/tool"
        tf.addfile(link)


def check_gzip_and_absolute_link() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        # raw gzip ELF（制品缓存路径无扩展名，不能靠后缀探测）
        raw = os.path.join(tmp, "cafebabe")
        Path(raw).write_bytes(gzip.compress(FAKE_ELF))
        assert detect_format(raw) == "gzip", detect_format(raw)
        result = validate_artifact(raw, "tool-bin", expect_binary=True)
        assert result["verdict"] == "pass", result
        assert result["elf_count"] >= 1, result

        # tar.gz 里的绝对软链应被跳过，不能把更新判死
        tar_path = os.path.join(tmp, "abs.tar.gz")
        make_tar_with_absolute_link(tar_path, {"usr/bin/tool": FAKE_ELF})
        assert detect_format(tar_path) == "tar.gz", detect_format(tar_path)
        result = validate_artifact(tar_path, "tool-bin", expect_binary=True)
        assert result["verdict"] == "pass", result


def check_zip_validation() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        zip_path = os.path.join(tmp, "good.zip")
        make_zip(zip_path, {"bin/tool": FAKE_ELF, "share/doc.txt": b"docs"})
        result = validate_artifact(zip_path, "tool-bin", expect_binary=True)
        assert result["verdict"] == "pass", result
        assert result["elf_count"] == 1, result

        empty = os.path.join(tmp, "empty.zip")
        make_zip(empty, {"share/doc.txt": b"docs"})
        result = validate_artifact(empty, "tool-bin", expect_binary=True)
        assert result["verdict"] == "fail", result
        assert "ELF" in result["reason"]
        # 非 -bin 包没 ELF 也放行（数据包、字体包）
        result = validate_artifact(empty, "font-data", expect_binary=False)
        assert result["verdict"] == "pass", result

        corrupt = os.path.join(tmp, "corrupt.zip")
        Path(corrupt).write_bytes(b"PK\x03\x04" + b"\xff" * 100)
        result = validate_artifact(corrupt, "tool-bin", expect_binary=True)
        assert result["verdict"] == "fail", result


def check_tar_validation() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        tar_path = os.path.join(tmp, "good.tar.gz")
        make_tar_gz(tar_path, {"app/bin/tool": FAKE_ELF, "app/lib/x.so": FAKE_ELF})
        result = validate_artifact(tar_path, "tool-bin", expect_binary=True)
        assert result["verdict"] == "pass", result
        assert result["elf_count"] == 2, result


def check_deb_validation() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        deb_path = os.path.join(tmp, "good.deb")
        make_deb(deb_path, {"usr/bin/tool": FAKE_ELF, "usr/share/doc": b"x"})
        result = validate_artifact(deb_path, "tool-bin", expect_binary=True)
        assert result["verdict"] == "pass", result
        assert result["elf_count"] >= 1, result

        broken = os.path.join(tmp, "broken.deb")
        Path(broken).write_bytes(b"!<arch>\n" + b"\xff" * 30)
        result = validate_artifact(broken, "tool-bin", expect_binary=True)
        assert result["verdict"] in ("fail", "skipped"), result


def _write_minimal_asar(path: Path, members: dict) -> None:
    """拼一个最小 asar（16 字节前缀 + 4 字节对齐 JSON header + 紧凑 payload）。

    夹具口径与 tests/test_asar_anchor_policy.py 一致：不依赖真实 Electron 产物。
    """
    import json
    import struct

    header = {"files": {}}
    payload = b""
    offset = 0
    for name, data in members.items():
        node = header
        parts = name.split("/")
        for part in parts[:-1]:
            node = node["files"].setdefault(part, {"files": {}})
        node["files"][parts[-1]] = {"size": len(data), "offset": str(offset)}
        payload += data
        offset += len(data)
    raw = json.dumps(header, separators=(",", ":")).encode("utf-8")
    padded = (len(raw) + 3) // 4 * 4
    blob = bytearray(16 + padded + len(payload))
    struct.pack_into("<IIII", blob, 0, 4, 4 + 4 + padded, 4 + padded, len(raw))
    blob[16:16 + len(raw)] = raw
    blob[16 + padded:] = payload
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(bytes(blob))


def check_asar_hook() -> None:
    """asar 锚点预检的接线：未登记包不适用、登记了却没 asar 算失败、有 asar 就跑真脚本。"""
    with tempfile.TemporaryDirectory() as tmp:
        tree = Path(tmp, "tree")
        (tree / "usr/bin").mkdir(parents=True)
        assert check_asar_anchors(tree, "tool-bin") is None

        result = check_asar_anchors(tree, "cindy-cn-bin")
        assert result is not None and not result["ok"], result
        assert "resources/app.asar" in result["reason"], result

        # 已打过补丁的 asar：预检走“跳过”分支，算通过
        patched = tree / "usr/lib/cindy/resources/app.asar"
        _write_minimal_asar(
            patched, {".vite/build/x.js": b'function gxResolveBin(n){return n}\n'})
        result = check_asar_anchors(tree, "cindy-cn-bin")
        assert result is not None and result["ok"], result

        # 没打补丁的 asar：锚点对不上，失败原因带上脚本输出
        raw = Path(tmp, "tree2/usr/lib/cindy/resources/app.asar")
        _write_minimal_asar(raw, {".vite/build/x.js": b'const a="/usr/bin/x";'})
        result = check_asar_anchors(Path(tmp, "tree2"), "cindy-cn-bin")
        assert result is not None and not result["ok"], result
        assert "锚点预检失败" in result["reason"], result


ANTIGRAVITY_OLD = r"""
(define-public antigravity
  (package
    (name "antigravity")
    (build-system electron-build-system)
    (arguments
     (list #:program "antigravity"
           #:phases
           #~(modify-phases %standard-phases
               (add-after 'patchelf 'install-bin
                 (lambda _
                   (symlink (string-append #$output
                                           "/lib/antigravity/antigravity")
                            (string-append bin "/antigravity")))))))))
"""

ANTIGRAVITY_NEW = ANTIGRAVITY_OLD.replace(
    '/lib/antigravity/antigravity"', '/lib/antigravity/antigravity-app"'
)

CINDY_CONTENT = r"""
(define-public cindy-cn-bin
  (package
    (name "cindy-cn-bin")
    (build-system electron-build-system)
    (arguments
     (list #:program "cindy"
           #:phases
           #~(modify-phases %standard-phases
               (add-after 'patchelf 'install-bin
                 (lambda _
                   (let* ((out #$output)
                          (bin (string-append out "/bin"))
                          (exe (string-append out "/lib/cindy/Cindy")))
                     (mkdir-p bin)
                     (symlink exe (string-append bin "/cindy"))))))))))
"""


def check_electron_entry_parse() -> None:
    assert expected_electron_entry("(package (build-system gnu-build-system))") is None
    assert expected_electron_entry(ANTIGRAVITY_OLD) == ("antigravity", "antigravity")
    assert expected_electron_entry(ANTIGRAVITY_NEW) == ("antigravity", "antigravity-app")
    assert expected_electron_entry(CINDY_CONTENT) == ("cindy", "Cindy")
    # deepseek 类：install-plan 直接装 usr/bin/<program>，没有 install-bin
    # symlink，退回 #:program。
    deepseek = """
    (define-public deepseek-harness-desktop-bin
      (package
        (name "deepseek-harness-desktop-bin")
        (build-system electron-build-system)
        (arguments (list #:program "deepseek-harness-desktop"))))
    """
    assert expected_electron_entry(deepseek) == (
        "deepseek-harness-desktop", "deepseek-harness-desktop")


def check_electron_entry_tree() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        tree = Path(tmp, "tree")
        tree.mkdir()
        assert check_electron_entrypoint(tree, "(package)") is None
        bad = check_electron_entrypoint(tree, ANTIGRAVITY_OLD)
        assert bad is not None and not bad["ok"], bad
        (tree / "Antigravity-x64").mkdir()
        Path(tree / "Antigravity-x64/antigravity-app").write_bytes(FAKE_ELF)
        bad = check_electron_entrypoint(tree, ANTIGRAVITY_OLD)
        assert bad is not None and not bad["ok"], bad
        assert "antigravity" in bad["reason"], bad
        good = check_electron_entrypoint(tree, ANTIGRAVITY_NEW)
        assert good is not None and good["ok"], good

    with tempfile.TemporaryDirectory() as tmp:
        tar_path = os.path.join(tmp, "Antigravity.tar.gz")
        make_tar_gz(tar_path, {"Antigravity-x64/antigravity-app": FAKE_ELF})
        result = validate_artifact(
            tar_path, "antigravity", expect_binary=False,
            package_content=ANTIGRAVITY_OLD)
        assert result["verdict"] == "fail", result
        assert result["entry_check"] == "fail", result
        result = validate_artifact(
            tar_path, "antigravity", expect_binary=False,
            package_content=ANTIGRAVITY_NEW)
        assert result["verdict"] == "pass", result
        assert result["entry_check"] == "pass", result


def check_electron_defs_parse() -> None:
    """仓库现有 Electron 包定义都能被入口预检解析（漏解析会静默失去保护）。"""
    import common.scm as scm

    root = Path(__file__).resolve().parents[3]
    seen = {}
    for scm_file in sorted((root / "modules/jeans/packages").glob("*.scm")):
        content = scm_file.read_text(encoding="utf-8")
        for pkg in scm.parse_package_definitions(content, scm_file):
            block = pkg["content"]
            if "electron-build-system" not in block:
                continue
            parsed = expected_electron_entry(block)
            assert parsed is not None, f"{pkg['name']}: 解析不到 Electron 入口"
            program, entry = parsed
            assert program and entry, f"{pkg['name']}: 入口为空 {parsed}"
            seen[pkg["name"]] = entry
    assert seen.get("antigravity") == "antigravity-app", seen
    assert len(seen) >= 5, seen


def check_cache_key() -> None:
    assert artifact_key("https://x/a.zip") == artifact_key("https://x/a.zip")
    assert artifact_key("https://x/a.zip") != artifact_key("https://x/b.zip")
    with tempfile.TemporaryDirectory() as tmp:
        url = "https://x/a.zip"
        assert cached_artifact_path(tmp, url) is None
        Path(tmp, artifact_key(url)).write_bytes(b"z")
        assert cached_artifact_path(tmp, url) is not None


def check_pending_changes() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        zip_path = os.path.join(tmp, "a.zip")
        make_zip(zip_path, {"bin/x": FAKE_ELF})
        url = "https://example.com/a.zip"
        import shutil

        shutil.copy(zip_path, os.path.join(tmp, artifact_key(url)))
        changes = [
            {"package": "x-bin", "artifact_url": url},
            {"package": "y-git", "new_commit": "abc123"},
            {"package": "z-noartifact"},
        ]
        outcomes = validate_pending_changes(changes, tmp)
        assert outcomes["x-bin"]["verdict"] == "pass", outcomes
        assert outcomes["y-git"]["verdict"] == "skipped", outcomes
        assert outcomes["z-noartifact"]["verdict"] == "skipped", outcomes
        # 缓存目录缺失时全部 skipped，绝不 hard fail
        outcomes = validate_pending_changes(changes, None)
        assert outcomes["x-bin"]["verdict"] == "skipped", outcomes


def main() -> int:
    checks = [
        ("detect", check_detect),
        ("gzip + absolute links", check_gzip_and_absolute_link),
        ("zip", check_zip_validation),
        ("tar", check_tar_validation),
        ("deb", check_deb_validation),
        ("asar hook", check_asar_hook),
        ("electron entry parse", check_electron_entry_parse),
        ("electron entry tree", check_electron_entry_tree),
        ("electron defs parse", check_electron_defs_parse),
        ("cache key", check_cache_key),
        ("pending changes", check_pending_changes),
    ]
    for name, fn in checks:
        fn()
        print(f"  ✓ {name}")
    print("fast_validate: all checks passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
