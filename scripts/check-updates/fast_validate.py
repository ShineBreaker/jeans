#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""无 Guix daemon 的快速验证：下载制品的解包冒烟测试。

日更流水线（fast-update.yml）不装 Guix，没有 `guix build` 这道闸。
本模块补上它最脆弱的一环：上游制品格式变化（改打包格式、挪动可执行
文件、砍资产）在 hash 校验里完全隐身——hash 只证明"字节就是上游发的
那份"，不证明"那份还能装"。

硬失败（挡住这次更新的提交）：
  - 可解格式解包失败（zip/tar 损坏、deb 结构异常）
  - 名字带 `-bin` 的包解包后找不到任何 ELF（资产内容变了）

放行但留痕（skipped）：
  - git-fetch 包（克隆成功本身就是验证）
  - 无制品缓存的包（git 源、或未走 url 下载缓存路径的特殊源处理器）
  - 无法纯本地解包的格式（AppImage 挂载需要 fusermount）
  - config.json `fast_validate_skip` 里列出的包

这道验证**故意不做** ld.so 依赖解析：patchelf 过的二进制 RUNPATH 指向
store 路径，无 daemon 环境无从构造；拿系统库凑数既有假阳性也漏真问题
（magpie-bin 新增 libfontconfig 那类 NEEDED 漂移只有周检的
`guix build` + ld.so --list 能抓）。它是冒烟网，不是替代闸门——
周检流水线仍是真闸。

第三类硬失败（2026-12-09 加）：asar 锚点预检。打包自身带了构建期改写
脚本（`modules/jeans/build/asar-guix-paths.py`），它改的是 app.asar 里主进程
JS 的写死路径。上游一改那些路径的写法，锚点就落空，`guix build` 死在
patch-guix-bin-paths 阶段——这类破坏 hash 与解包完全隐身（cindy-cn-bin
0.1.168 实证：deb 字节、解包树、ELF 全部正常）。但判定它不需要 Guix：
脚本自己就能在只读模式下数锚点，所以日更轮先预检一遍，不等周检。

第四类硬失败（2026-12-19 加）：Electron 主程序入口预检。包定义的
install-bin symlink（没有该 symlink 时退回 `#:program`）指向的解包树
主程序文件名是构建期的硬契约；上游把 `antigravity` 改名成
`antigravity-app` 时，tar 仍可解包、仍有一个 ELF，hash/解包/ELF 三项
全绿，直到 guix build 的 wrap-electron 才炸。预检直接从包定义文本提取
期望 basename，在解包树里查同名文件——不需要 Guix。
"""

import hashlib
import gzip
import io
import json
import lzma
import os
import re
import shutil
import stat
import struct
import subprocess
import sys
import tarfile
import tempfile
import zipfile
import zlib
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from common.scm import _balanced_expr_range

#: 构建期 asar 补丁脚本（包名 → app-id 的登记表在它的 PACKAGES 里，
#: 用 `--packages` 取，不在这边重复一份）。
ASAR_SPECS_SCRIPT = (
    Path(__file__).resolve().parents[2] / "modules/jeans/build/asar-guix-paths.py"
)

#: 锚点预检的时间预算（cindy 的 app.asar 244MB，本地约 10s；CI 留足余量）
ASAR_CHECK_TIMEOUT_S = 600

#: 解包总量上限（防 zip bomb 把 runner 磁盘打爆）
MAX_EXTRACT_BYTES = 4 * 1024 * 1024 * 1024

#: 单个制品的解包时间预算
EXTRACT_TIMEOUT_S = 180


def artifact_key(url: str) -> str:
    """制品缓存文件名：与 common/hashing.cache_artifact 同一套 key。"""
    return hashlib.sha256(url.encode("utf-8")).hexdigest()


def cached_artifact_path(cache_dir: str, url: str) -> Optional[str]:
    """缓存命中返回路径，未命中 None。"""
    if not cache_dir or not url:
        return None
    path = os.path.join(cache_dir, artifact_key(url))
    return path if os.path.exists(path) else None


def _is_elf_bytes(header: bytes) -> bool:
    return header[:4] == b"\x7fELF"


def count_elfs(root: Path) -> int:
    """数解包树里的 ELF 文件数（magic 判定，不看扩展名与可执行位）。"""
    count = 0
    for dirpath, _dirs, files in os.walk(root):
        for name in files:
            path = Path(dirpath) / name
            try:
                with open(path, "rb") as f:
                    if _is_elf_bytes(f.read(4)):
                        count += 1
            except OSError:
                continue
    return count


_asar_packages: Optional[Dict[str, str]] = None


def asar_packages() -> Dict[str, str]:
    """包名 → asar app-id，取自构建期脚本的 PACKAGES（单一来源）。

    脚本不存在或取不到时返回空表：预检退化成不适用（skipped），不会误报。
    """
    global _asar_packages
    if _asar_packages is not None:
        return _asar_packages
    _asar_packages = {}
    if not ASAR_SPECS_SCRIPT.exists():
        return _asar_packages
    try:
        proc = subprocess.run(
            [sys.executable, str(ASAR_SPECS_SCRIPT), "--packages"],
            capture_output=True, text=True, timeout=60,
        )
    except (OSError, subprocess.SubprocessError):
        return _asar_packages
    if proc.returncode == 0:
        try:
            _asar_packages = json.loads(proc.stdout)
        except json.JSONDecodeError:
            pass
    return _asar_packages


def check_asar_anchors(tree: Path, package_name: str) -> Optional[Dict[str, Any]]:
    """对解包树里的 app.asar 跑构建期锚点预检（只读，不写盘）。

    返回 None 表示该包没有 asar 锚点表（不适用）；否则 {"ok": bool, "reason": str}。
    找不到 app.asar 也算失败：包登记了锚点表，说明上游布局里有它，布局变了
    构建同样会在 patch-guix-bin-paths 阶段死（找不到文件）。
    """
    app_id = asar_packages().get(package_name)
    if not app_id:
        return None
    candidates = sorted(tree.glob("**/resources/app.asar"))
    if not candidates:
        return {"ok": False,
                "reason": f"登记了 asar 锚点表（{app_id}），"
                          "但制品里没有 resources/app.asar"}
    try:
        proc = subprocess.run(
            [sys.executable, str(ASAR_SPECS_SCRIPT), "--check", app_id,
             str(candidates[0])],
            capture_output=True, text=True, timeout=ASAR_CHECK_TIMEOUT_S,
        )
    except subprocess.TimeoutExpired:
        return {"ok": False,
                "reason": f"锚点预检超时（>{ASAR_CHECK_TIMEOUT_S}s）"}
    except OSError as exc:
        return {"ok": False, "reason": f"锚点预检无法执行: {exc}"}
    if proc.returncode == 0:
        return {"ok": True, "reason": "锚点预检通过"}
    tail = (proc.stderr or proc.stdout or "").strip()[-1200:]
    return {"ok": False,
            "reason": f"锚点预检失败（上游可能改了路径写法）: {tail}"}


def detect_format(path: str) -> str:
    """按 magic + 扩展名粗分制品格式。"""
    try:
        with open(path, "rb") as f:
            head = f.read(300)
    except OSError:
        return "unreadable"
    lower = path.lower()
    if head[:4] == b"PK\x03\x04":
        return "zip"
    if head[:8] == b"!<arch>\n":
        return "deb"
    if head[:2] == b"\x1f\x8b":
        # 同一个 gzip magic 既可能是 tar.gz，也可能是裸 gzip 制品（例如上游把
        # 单个 ELF 压成 java-analyzer-linux-x86_64.gz；制品缓存路径没有后缀，
        # 不能靠扩展名区分）。先按 tar 探测，失败才归为裸 gzip；后者的完整性
        # 与 ELF 计数交给 extract_gzip + validate_artifact。
        try:
            with tarfile.open(path, "r:gz") as tf:
                tf.next()
            return "tar.gz"
        except (tarfile.TarError, OSError, EOFError):
            return "gzip"
    if head[:6] == b"\xfd7zXZ\x00":
        return "tar.xz"
    if head[:4] == b"\x28\xb5\x2f\xfd":
        return "tar.zst"
    if head[:3] == b"BZh":
        return "tar.bz2"
    if len(head) > 262 and head[257:262] == b"ustar":
        return "tar"
    if _is_elf_bytes(head):
        # 裸 ELF：可能是直接下载的单二进制（无包格式），也可能是 AppImage。
        # AppImage type-2 在偏移 8 处有 AI magic (0x4149), 但 type-1 没有可靠
        # magic；统一按"裸 ELF"放行——执行冒烟留给周检。
        return "elf"
    if lower.endswith(".zip"):
        return "zip"
    if lower.endswith(".deb"):
        return "deb"
    m = re.search(r"\.tar\.(gz|xz|zst|bz2)$", lower)
    if m:
        return "tar." + m.group(1)
    if lower.endswith(".tgz"):
        return "tar.gz"
    return "unknown"


class ExtractError(Exception):
    """制品解包失败。"""


def _check_extract_budget(total: int) -> None:
    if total > MAX_EXTRACT_BYTES:
        raise ExtractError(f"解包总量超过 {MAX_EXTRACT_BYTES} 上限（zip bomb 防护）")


def extract_zip(path: str, dest: Path) -> None:
    total = 0
    with zipfile.ZipFile(path) as zf:
        for info in zf.infolist():
            total += info.file_size
            _check_extract_budget(total)
        zf.extractall(dest)


def extract_tar(path: str, dest: Path, fmt: str) -> None:
    mode = {
        "tar": "r:", "tar.gz": "r:gz", "tar.xz": "r:xz",
        "tar.bz2": "r:bz2", "tar.zst": "r:*",
    }.get(fmt, "r:*")
    if fmt == "tar.zst":
        # tarfile 3.12+ 原生 zst；老版本退回 zstd CLI
        try:
            with tarfile.open(path, "r:zst") as tf:
                _extract_tar_members(tf, dest)
            return
        except tarfile.CompressionError:
            zstd = shutil.which("zstd")
            if not zstd:
                raise ExtractError("tar.zst 需要 zstd 或 Python 3.14 tarfile，均不可用")
            proc = subprocess.run(
                [zstd, "-dc", path], capture_output=True, timeout=EXTRACT_TIMEOUT_S
            )
            if proc.returncode != 0:
                raise ExtractError(f"zstd 解压失败: {proc.stderr[:200]!r}")
            with tarfile.open(fileobj=io.BytesIO(proc.stdout), mode="r:") as tf:
                _extract_tar_members(tf, dest)
            return
    with tarfile.open(path, mode) as tf:
        _extract_tar_members(tf, dest)


def _safe_data_filter(member: tarfile.TarInfo, dest: Path):
    """data_filter 的包装：绝对路径链接不落地（验证不依赖它），其余安全规则照旧。

    上游 .deb 里可能出现 `./usr/bin/foo -> /opt/...` 的绝对链接（crommacode
    实证）。tarfile 的 data 过滤器会抛 AbsoluteLinkError；验证只为数 ELF /
    检查入口，跳过该链接即可，不应把整个更新判死。真正解包到 store 时由
    包定义的 install-plan 决定哪些路径需要排除。
    """
    try:
        return tarfile.data_filter(member, dest)
    except tarfile.AbsoluteLinkError:
        return None


def _extract_tar_members(tf: tarfile.TarFile, dest: Path) -> None:
    total = 0
    for member in tf.getmembers():
        total += member.size
        _check_extract_budget(total)
    # filter="data" 防路径穿越（Python 3.12+ 默认 data）；绝对链接安全跳过
    try:
        tf.extractall(dest, filter=_safe_data_filter)
    except TypeError:
        tf.extractall(dest)


def extract_gzip(path: str, dest: Path) -> None:
    """裸 gzip（非 tar）解压为 dest 下单个文件；用于校验 ELF/入口。"""
    name = Path(path).name
    if name.endswith(".gz"):
        name = name[:-3] or "payload"
    else:
        name = "payload"
    target = dest / name
    total = 0
    with gzip.open(path, "rb") as source, open(target, "wb") as sink:
        while True:
            chunk = source.read(1 << 20)
            if not chunk:
                break
            total += len(chunk)
            _check_extract_budget(total)
            sink.write(chunk)
    if total == 0:
        raise ExtractError("gzip 解压后为空")


# ── .deb（ar 归档）纯 Python 解析 ─────────────────────────────────────────
#
# ar 格式：全局头 "!<arch>\n" 后逐成员 60 字节头：
#   name[16] mtime[12] uid[6] gid[6] mode[8] size[10] end[2]="`\n"
# data.tar 成员名可能是 data.tar.gz/xz/zst 或 GNU 长文件名表里的扩展名。


def _ar_members(blob: bytes):
    if not blob.startswith(b"!<arch>\n"):
        raise ExtractError("不是 ar 归档（deb 外层格式）")
    pos = 8
    long_names = b""
    while pos + 60 <= len(blob):
        header = blob[pos : pos + 60]
        name = header[0:16].decode("ascii", "replace").strip()
        try:
            size = int(header[48:58].decode("ascii", "replace").strip())
        except ValueError:
            raise ExtractError(f"ar 成员头损坏（{name!r}）")
        pos += 60
        data = blob[pos : pos + size]
        pos += size + (size % 2)  # 成员按 2 字节对齐
        if name == "//":
            long_names = data
            continue
        if name.startswith("/") and len(name) > 1 and name[1:].isdigit():
            # GNU 长文件名：/N 指向 // 表内偏移
            off = int(name[1:])
            end = long_names.find(b"/\n", off)
            end = end if end != -1 else long_names.find(b"\n", off)
            name = long_names[off:end].decode("ascii", "replace") if end != -1 else name
        yield name.rstrip("/"), data


def extract_deb(path: str, dest: Path) -> None:
    with open(path, "rb") as f:
        blob = f.read()
    data_member = None
    data_name = ""
    for name, data in _ar_members(blob):
        if name.startswith("data.tar"):
            data_member, data_name = data, name
            break
    if data_member is None:
        raise ExtractError("deb 里没有 data.tar 成员")
    if data_name.endswith(".gz"):
        raw = zlib.decompress(data_member, zlib.MAX_WBITS | 16)
    elif data_name.endswith(".xz"):
        raw = lzma.decompress(data_member)
    elif data_name.endswith(".zst"):
        zstd = shutil.which("zstd")
        if not zstd:
            raise ExtractError("data.tar.zst 需要 zstd CLI，不可用")
        proc = subprocess.run(
            [zstd, "-dc"], input=data_member, capture_output=True,
            timeout=EXTRACT_TIMEOUT_S,
        )
        if proc.returncode != 0:
            raise ExtractError(f"data.tar.zst 解压失败: {proc.stderr[:200]!r}")
        raw = proc.stdout
    elif data_name.endswith(".bz2"):
        import bz2

        raw = bz2.decompress(data_member)
    else:
        raw = data_member  # data.tar 无压缩
    _check_extract_budget(len(raw))
    with tarfile.open(fileobj=io.BytesIO(raw), mode="r:") as tf:
        _extract_tar_members(tf, dest)


def _find_sexp_forms(text: str, head: str) -> List[str]:
    """找出 TEXT 中所有头部符号为 HEAD 的列表表达式（跳过注释与字符串）。"""
    found: List[str] = []
    pos = 0
    n = len(text)
    while pos < n:
        ch = text[pos]
        if ch == ";":
            nl = text.find("\n", pos)
            pos = n if nl == -1 else nl + 1
            continue
        if ch == '"':
            pos += 1
            while pos < n:
                if text[pos] == "\\":
                    pos += 2
                    continue
                if text[pos] == '"':
                    pos += 1
                    break
                pos += 1
            continue
        if ch == "(":
            j = pos + 1
            while j < n and text[j].isspace():
                j += 1
            k = j
            while k < n and (text[k].isalnum() or text[k] in "-_!?*+<=>/"):
                k += 1
            if text[j:k] == head:
                rng = _balanced_expr_range(text, pos)
                if rng:
                    found.append(text[rng[0]:rng[1]])
                    pos = rng[1]
                    continue
        pos += 1
    return found


def _top_level_forms(text: str) -> List[str]:
    """按空白切出 TEXT 的顶层形式，列表保留完整括号文本。"""
    forms: List[str] = []
    pos = 0
    n = len(text)
    while pos < n:
        while pos < n and text[pos].isspace():
            pos += 1
        if pos >= n:
            break
        if text[pos] == ";":
            nl = text.find("\n", pos)
            pos = n if nl == -1 else nl + 1
            continue
        if text[pos] == "(":
            rng = _balanced_expr_range(text, pos)
            if not rng:
                break
            forms.append(text[rng[0]:rng[1]])
            pos = rng[1]
        elif text[pos] == '"':
            start = pos
            pos += 1
            while pos < n:
                if text[pos] == "\\":
                    pos += 2
                    continue
                if text[pos] == '"':
                    pos += 1
                    break
                pos += 1
            forms.append(text[start:pos])
        else:
            start = pos
            while pos < n and not text[pos].isspace() and text[pos] not in "()":
                pos += 1
            forms.append(text[start:pos])
    return forms


def _literal_path_basenames(expr: str) -> List[str]:
    """EXPR 中带路径分隔符的字符串字面量 → 各自的 basename。"""
    out: List[str] = []
    for raw in re.findall(r'"((?:[^"\\]|\\.)*)"', expr):
        value = raw.replace('\\"', '"').replace("\\\\", "\\")
        if "/" not in value:
            continue
        parts = [part for part in value.split("/") if part]
        if parts:
            out.append(parts[-1])
    return out


def expected_electron_entry(package_content: str) -> Optional[Tuple[str, str]]:
    """从包定义文本提取 (程序名, 解包树里应存在的主程序 basename)。

    非 Electron 包返回 None。主程序名优先取 install-bin symlink 源路径的
    最后一段（兼容 `exe` 局部绑定，如 `(exe ... "/lib/cindy/Cindy")`）；
    没有 symlink（如 install-plan 把 usr/bin/<program> 直接装成 bin/<program>）
    时退回 `#:program`。
    """
    if not package_content or not re.search(
            r"\(build-system\s+electron-build-system\s*\)", package_content):
        return None
    program_match = re.search(r'#:program\s+"((?:[^"\\]|\\.)*)"', package_content)
    if not program_match:
        return None
    program = program_match.group(1)
    program_token = f'"/{program}"'
    for symlink in _find_sexp_forms(package_content, "symlink"):
        forms = _top_level_forms(symlink[len("(symlink"):-1])
        if len(forms) < 2:
            continue
        src_expr, dst_expr = forms[0], forms[1]
        if program_token not in dst_expr:
            continue
        basenames = _literal_path_basenames(src_expr)
        if basenames:
            return program, basenames[-1]
        ident = src_expr.strip()
        if re.fullmatch(r"[A-Za-z_][\w-]*", ident):
            binding_re = re.compile(r"\(\s*" + re.escape(ident) + r"\s+")
            for match in binding_re.finditer(package_content):
                rng = _balanced_expr_range(package_content, match.start())
                if not rng:
                    continue
                inner = package_content[rng[0]:rng[1]][len(ident) + 1:-1].strip()
                basenames = _literal_path_basenames(inner)
                if basenames:
                    return program, basenames[-1]
    return program, program


def check_electron_entrypoint(
    tree: Path,
    package_content: Optional[str],
) -> Optional[Dict[str, Any]]:
    """Electron 包的主程序入口是否仍在解包树中；非 Electron 包返回 None。"""
    expected = expected_electron_entry(package_content or "")
    if expected is None:
        return None
    program, entry = expected
    if not entry:
        return {"ok": False, "reason": "包定义含 electron-build-system 但无法解析 #:program"}
    names = set()
    for dirpath, _dirs, files in os.walk(tree):
        for name in files:
            names.add(name)
            if name != entry:
                continue
            path = Path(dirpath) / name
            if path.is_file() or path.is_symlink():
                return {"ok": True,
                        "reason": f"入口 {entry} 存在于解包树（#:program {program}）"}
    entry_lower = entry.lower()
    similar = sorted(
        name for name in names
        if name.lower() != entry_lower
        and (name.lower().startswith(entry_lower) or entry_lower.startswith(name.lower()))
    )[:5]
    hint = f"（相近文件: {', '.join(similar)}）" if similar else ""
    return {"ok": False,
            "reason": f"包定义声明的主程序入口 {entry!r} 不在解包树中{hint}"}


def validate_artifact(
    artifact_path: str,
    package_name: str,
    expect_binary: bool,
    timeout: int = EXTRACT_TIMEOUT_S,
    package_content: Optional[str] = None,
) -> Dict[str, Any]:
    """解包冒烟验证单个制品。

    返回 {"verdict": "pass"|"fail"|"skipped", "reason": str,
          "format": str, "elf_count": int, "asar_check": str,
          "entry_check": str}。
    """
    fmt = detect_format(artifact_path)
    result: Dict[str, Any] = {
        "verdict": "skipped", "reason": "", "format": fmt, "elf_count": 0,
        "asar_check": "n/a", "entry_check": "n/a",
    }
    if fmt in ("unknown", "unreadable"):
        result["reason"] = f"无法识别/读取的制品格式（{fmt}），跳过解包验证"
        return result
    if fmt == "elf":
        result["verdict"] = "pass"
        result["reason"] = "制品本身是 ELF（裸二进制下载）"
        result["elf_count"] = 1
        return result

    tmpdir = Path(tempfile.mkdtemp(prefix="fast-validate-"))
    try:
        if fmt == "zip":
            extract_zip(artifact_path, tmpdir)
        elif fmt.startswith("tar"):
            extract_tar(artifact_path, tmpdir, fmt)
        elif fmt == "gzip":
            extract_gzip(artifact_path, tmpdir)
        elif fmt == "deb":
            extract_deb(artifact_path, tmpdir)
        else:
            result["reason"] = f"格式 {fmt} 不支持本地解包，跳过"
            return result
    except ExtractError as e:
        result["verdict"] = "fail"
        result["reason"] = f"解包失败: {e}"
        return result
    except (zipfile.BadZipFile, tarfile.TarError, OSError, EOFError) as e:
        result["verdict"] = "fail"
        result["reason"] = f"解包失败（{type(e).__name__}）: {e}"
        return result
    finally:
        pass

    try:
        elf_count = count_elfs(tmpdir)
        anchor = check_asar_anchors(tmpdir, package_name)
        entry = check_electron_entrypoint(tmpdir, package_content)
    finally:
        shutil.rmtree(tmpdir, ignore_errors=True)

    result["elf_count"] = elf_count
    if anchor is not None:
        result["asar_check"] = "pass" if anchor["ok"] else "fail"
        if not anchor["ok"]:
            result["verdict"] = "fail"
            result["reason"] = anchor["reason"]
            return result
    if entry is not None:
        result["entry_check"] = "pass" if entry["ok"] else "fail"
        if not entry["ok"]:
            result["verdict"] = "fail"
            result["reason"] = entry["reason"]
            return result
    if expect_binary and elf_count == 0:
        result["verdict"] = "fail"
        result["reason"] = (
            f"解包后没有任何 ELF 可执行文件（{package_name} 是 -bin 包）"
        )
        return result
    result["verdict"] = "pass"
    note = "，asar 锚点全部命中" if anchor is not None else ""
    if entry is not None:
        note += "，Electron 入口存在"
    result["reason"] = f"解包正常（{fmt}，{elf_count} 个 ELF{note}）"
    return result


def validate_pending_changes(
    pending: List[Dict[str, Any]],
    cache_dir: Optional[str],
    skip_packages: Optional[set] = None,
) -> Dict[str, Dict[str, Any]]:
    """对一批待落盘更新跑解包验证，返回 {包名: 结果}。

    无法验证的包（git 源、无缓存制品、config 豁免）记 skipped——
    不挡提交，靠周检兜底。
    """
    outcomes: Dict[str, Dict[str, Any]] = {}
    skip = skip_packages or set()
    for change in pending:
        name = change["package"]
        if name in skip:
            outcomes[name] = {"verdict": "skipped", "reason": "config fast_validate_skip"}
            continue
        if change.get("is_let_git_version") or change.get("new_commit") or change.get("is_shared_source"):
            outcomes[name] = {"verdict": "skipped", "reason": "git 源（克隆已验证）"}
            continue
        url = change.get("artifact_url")
        path = cached_artifact_path(cache_dir or "", url) if url else None
        if not path:
            outcomes[name] = {"verdict": "skipped", "reason": "无缓存制品（未经 url 下载）"}
            continue
        # 零 ELF 硬失败只针对真正的二进制包：字体/图标/主题包即使名字
        # 带 -bin，解包后没有 ELF 也是正常形态。
        data_like = bool(re.search(r"font|icon|theme|cursor|wallpaper", name, re.IGNORECASE))
        expect_binary = bool(re.search(r"-bin$", name)) and not data_like
        outcomes[name] = validate_artifact(
            path, name, expect_binary,
            package_content=change.get("content"),
        )
    return outcomes
