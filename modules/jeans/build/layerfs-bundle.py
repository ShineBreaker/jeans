#!/usr/bin/env python3
"""Assemble a LayerFS Linux bundle from Guix outputs, deterministically.

A bundle is the guest worker, the daemon, the namespaces helper, the
Sandbox image and the runtime layer the daemon runs under inside an image
(`runtime/lib` its loader and libraries, `runtime/bin` a static bash, a
static busybox and glibc's getent).  `image` writes a docker-archive whose
root is that busybox userland, `runtime` copies the loader, the libraries
`ldd` resolves and the three programs, `check` re-reads the layer with the
loader and refuses a library resolved outside it, and `manifest` writes
`bundle.json` with every file's sha256 and the seal hash the CLI and the
worker compare.  Fixed owners, times and order keep the output reproducible.
"""

from __future__ import annotations

import hashlib
import io
import json
import os
import subprocess
import sys
import tarfile
from pathlib import Path

IMAGE_ARCHIVE = "sandbox-image.tar"
BINARIES = ("layerfs", "layerfs-daemon", "layerfs-sandbox-helper")
DIRECTORIES = ("bin", "dev", "etc", "root", "tmp", "usr", "usr/bin", "usr/sbin", "var")
ETC = {
    "etc/group": "root:x:0:\n",
    "etc/hosts": "127.0.0.1\tlocalhost\n",
    "etc/passwd": "root:x:0:0:root:/root:/bin/sh\n",
    "etc/resolv.conf": "",
}


def entry(archive: tarfile.TarFile, name: str, mode: int, kind: str, body: bytes = b"", link: str = "") -> None:
    info = tarfile.TarInfo(name)
    info.mode = mode
    info.uid = info.gid = 0
    info.uname = info.gname = "root"
    info.mtime = 0
    if kind == "dir":
        info.type = tarfile.DIRTYPE
        info.size = 0
    elif kind == "link":
        info.type = tarfile.SYMTYPE
        info.linkname = link
        info.size = 0
    else:
        info.type = tarfile.REGTYPE
        info.size = len(body)
    archive.addfile(info, io.BytesIO(body) if kind == "file" else None)


def applets(busybox: Path) -> list[str]:
    """The applets this busybox build answers to, from `busybox --list`."""
    listed = subprocess.run(
        [str(busybox), "--list"], check=True, text=True, capture_output=True
    ).stdout.split()
    names = {name for name in listed if name and "/" not in name and name != "busybox"}
    names.add("sh")
    return sorted(names)


def layer(busybox: Path) -> bytes:
    payload = busybox.read_bytes()
    buffer = io.BytesIO()
    with tarfile.open(fileobj=buffer, mode="w", format=tarfile.USTAR_FORMAT) as archive:
        for name in DIRECTORIES:
            entry(archive, name, 0o755, "dir")
        entry(archive, "bin/busybox", 0o755, "file", payload)
        for applet in applets(busybox):
            entry(archive, f"bin/{applet}", 0o777, "link", link="busybox")
        for name, text in sorted(ETC.items()):
            entry(archive, name, 0o644, "file", text.encode())
    return buffer.getvalue()


def config(layer_digest: str, architecture: str) -> dict:
    return {
        "architecture": architecture,
        "os": "linux",
        "config": {
            "Env": [
                "PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
                "HOME=/root",
            ],
            "WorkingDir": "/",
        },
        "rootfs": {"type": "layers", "diff_ids": [f"sha256:{layer_digest}"]},
        "history": [{"created": "1970-01-01T00:00:00Z", "created_by": "jeans layerfs bundle"}],
    }


def image(bundle: Path, busybox: Path, architecture: str) -> None:
    """Write `sandbox-image.tar`: one uncompressed docker-archive."""
    contents = layer(busybox)
    layer_digest = hashlib.sha256(contents).hexdigest()
    blob = json.dumps(config(layer_digest, architecture), separators=(",", ":"), sort_keys=True).encode()
    config_digest = hashlib.sha256(blob).hexdigest()
    listing = json.dumps(
        [{"Config": f"{config_digest}.json", "RepoTags": None, "Layers": ["0/layer.tar"]}],
        separators=(",", ":"),
    ).encode()
    target = bundle / IMAGE_ARCHIVE
    with tarfile.open(target, mode="w", format=tarfile.PAX_FORMAT) as archive:
        entry(archive, "manifest.json", 0o644, "file", listing)
        entry(archive, f"{config_digest}.json", 0o644, "file", blob)
        entry(archive, "0/layer.tar", 0o644, "file", contents)
    target.chmod(0o644)


def resolved(ldd: Path, program: Path) -> list[tuple[str, Path]]:
    """Every library `ldd` resolves for `program`: its file name and its file."""
    result = subprocess.run([str(ldd), str(program)], text=True, capture_output=True)
    if result.returncode != 0:
        raise SystemExit(f"ldd {program}: {result.stderr.strip()}")
    found = []
    for line in result.stdout.splitlines():
        words = line.split()
        if not words or words[0] in ("linux-vdso.so.1", "linux-gate.so.1"):
            continue
        if "not found" in line:
            raise SystemExit(f"{program.name} misses a library: {line.strip()}")
        if "=>" in words:
            path = Path(words[2]) if len(words) > 2 else None
            name = words[0] if not words[0].startswith("/") else Path(words[0]).name
        else:
            path = Path(words[0])
            name = path.name
        if path is None or not path.is_file():
            raise SystemExit(f"{program.name}: ldd names no file for {words[0]}")
        found.append((name, path))
    return found


def runtime(
    bundle: Path, ldd: Path, bash: Path, busybox: Path, getent: Path, *programs: Path
) -> None:
    """Fill `runtime/lib` and `runtime/bin` for the daemon and its programs."""
    into = bundle / "runtime"
    for directory in (into / "lib", into / "bin"):
        directory.mkdir(parents=True, exist_ok=True)
        directory.chmod(0o755)
    libraries: dict[str, Path] = {}
    for program in programs:
        for name, path in resolved(ldd, program):
            libraries.setdefault(name, path)
    loader = next((path for name, path in libraries.items() if name.startswith("ld-linux")), None)
    if loader is None:
        raise SystemExit("the daemon's libraries name no loader")
    for name, path in sorted(libraries.items()):
        target = into / "lib" / name
        target.write_bytes(path.read_bytes())
        target.chmod(0o755 if name.startswith("ld-linux") else 0o644)
    for name, source in (("bash", bash), ("busybox", busybox), ("getent", getent)):
        target = into / "bin" / name
        target.write_bytes(source.read_bytes())
        target.chmod(0o755)


def loader_of(bundle: Path) -> Path:
    """The runtime layer's own loader: the `ld-linux-*` file in `runtime/lib`."""
    found = sorted(
        path for path in (bundle / "runtime" / "lib").iterdir() if path.name.startswith("ld-linux")
    )
    if len(found) != 1:
        raise SystemExit(f"the runtime layer names {len(found)} loaders, not one")
    return found[0]


def check(bundle: Path, *programs: Path) -> None:
    """Refuse a runtime layer a program cannot load from and nothing else."""
    layer_dir = bundle / "runtime" / "lib"
    loader = loader_of(bundle)
    # a build environment exports LD_LIBRARY_PATH, which outranks
    # `--library-path`: the check would then see the builder's libraries
    clean = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "LC_ALL": "C"}
    for program in programs:
        result = subprocess.run(
            [str(loader), "--inhibit-cache", "--library-path", str(layer_dir), "--list", str(program)],
            text=True,
            capture_output=True,
            env=clean,
        )
        if result.returncode != 0:
            raise SystemExit(f"{program.name}: the loader cannot list it\n{result.stderr.strip()}")
        for line in result.stdout.splitlines():
            words = line.split()
            if "not found" in line:
                raise SystemExit(f"{program.name} misses a library: {line.strip()}")
            if "=>" in words and len(words) > 2:
                target = Path(words[2])
            elif words and words[0].startswith("/"):
                target = Path(words[0])
            else:
                continue
            if not target.is_relative_to(layer_dir):
                raise SystemExit(f"{program.name} resolves {words[0]} outside the layer: {target}")


def digest(path: Path) -> str:
    check = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1 << 20), b""):
            check.update(block)
    return check.hexdigest()


def bundle_hash(files: dict[str, str]) -> str:
    return hashlib.sha256(json.dumps(files, sort_keys=True).encode()).hexdigest()


def manifest(bundle: Path, version: str, platform: str, commit: str, glibc: str) -> None:
    """Write `bundle.json` over the bundle's files, image and runtime layer."""
    with tarfile.open(bundle / IMAGE_ARCHIVE) as archive:
        listing = json.load(archive.extractfile("manifest.json"))
    if len(listing) != 1 or not listing[0]["Config"].endswith(".json"):
        raise SystemExit("the Sandbox image archive names no single config")
    image_digest = listing[0]["Config"][: -len(".json")]
    files = {name: digest(bundle / name) for name in BINARIES}
    files[IMAGE_ARCHIVE] = digest(bundle / IMAGE_ARCHIVE)
    runtime_files = {
        path.relative_to(bundle).as_posix(): digest(path)
        for path in sorted((bundle / "runtime").rglob("*"))
        if path.is_file()
    }
    files.update(runtime_files)
    value = {
        "hash": bundle_hash(files),
        "version": version,
        "platform": platform,
        "protocol": 3,
        "image": f"sha256:{image_digest}",
        "runtime": bundle_hash({name: files[name] for name in BINARIES}),
        "sandbox_runtime": {
            "hash": bundle_hash(runtime_files),
            # the shape upstream's seal writes: the name under `runtime/lib`
            "loader": "lib/" + loader_of(bundle).name,
            "glibc": glibc,
            "packages": {},
            "sources": {},
        },
        "files": files,
        "source": {"head": commit, "dirty": False},
        "at": "1970-01-01T00:00:00Z",
    }
    (bundle / "bundle.json").write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")


def main(argv: list[str]) -> int:
    if len(argv) >= 5 and argv[1] == "image":
        image(Path(argv[2]), Path(argv[3]), argv[4])
        return 0
    if len(argv) >= 4 and argv[1] == "check":
        check(Path(argv[2]), *(Path(word) for word in argv[3:]))
        return 0
    if len(argv) >= 7 and argv[1] == "manifest":
        manifest(Path(argv[2]), argv[3], argv[4], argv[5], argv[6])
        return 0
    if len(argv) >= 7 and argv[1] == "runtime":
        # runtime <bundle> <ldd> <bash> <busybox> <getent> <program>...
        runtime(Path(argv[2]), *(Path(word) for word in argv[3:]))
        return 0
    print(__doc__.strip(), file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
