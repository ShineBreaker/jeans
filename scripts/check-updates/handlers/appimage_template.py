# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""osu 系 AppImage 模板族的更新处理器。

`osu-lazer-bin` / `g0v0-bin` / `ez2lazer-bin` / `deltalazer-bin` 都由
`modules/jeans/packages/games.scm` 的 `osu-lazer-appimage-package` 模板生成，
版本与 hash 是模板调用的前三个实参。guix refresh 对这类包**只能发现、不能
写盘**：`package-field-location` 指向模板体里的 `(version version)`
（games.scm:488），那里没有旧版本字面量可替换，`guix refresh -u` 打印
"updating from ... to ..." 后原样写回、退出 0——2026-12 实测。

所以这三个包靠 refresh 永远不动，必须由这里的处理器改写调用点实参。
判据与守卫：

1. **只认非 pre-release**。osu 上游的 `-tachyon` 线全部标了 prerelease，
   稳定线仍是 `-lazer`；走 `/releases/latest` 就不会被它抢走。
2. **版本只许前进**。日期式版本（2026.1205.0-g0v0）按前导数字段比较，
   防止上游把 latest 指针回退时把包静默降级。
3. **SPECS 与包定义必须对得上**。处理器手里没有解析出的 URI，靠 SPECS
   里的 repo/tag 前缀/资产名；先验证包块里确实写着这个 repo，模板被改写
   或包改名时直接报错，而不是拼出一个能 404 的 URL。
"""

import re
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, Optional

from common.changes import update_package_in_file
from common.github import get_latest_github_release
from common.hashing import get_base32_from_guix_download
from common.versions import normalize_tag_to_version

TEMPLATE_FN = "osu-lazer-appimage-package"


@dataclass(frozen=True)
class Spec:
    repo: str
    tag_prefix: str
    asset: str


SPECS: Dict[str, Spec] = {
    "osu-lazer-bin": Spec("ppy/osu", "", "osu.AppImage"),
    "g0v0-bin": Spec("GooGuTeam/g0v0", "v", "g0v0.AppImage"),
    "ez2lazer-bin": Spec("SK-la/Ez2Lazer", "", "ez2lazer.AppImage"),
    "deltalazer-bin": Spec("deltalazer/delta", "v",
                           "deltalazer-linux-x64.AppImage"),
}

# 模板调用的前三个位置实参：包名、版本、hash。
ARGS_RE = re.compile(
    r"\(\s*" + re.escape(TEMPLATE_FN) + r"\s+"
    r'"(?P<name>[^"]+)"\s+'
    r'"(?P<version>[^"]+)"\s+'
    r'"(?P<hash>[^"]+)"'
)


def parse_args(block: str) -> Optional[Dict[str, str]]:
    """从包定义块里取出模板调用的 包名/版本/hash 字面量。"""
    match = ARGS_RE.search(block)
    return match.groupdict() if match else None


def version_key(version: str) -> Optional[tuple]:
    """日期式版本的比较键：前导数字段（2026.1205.0-g0v0 → (2026,1205,0)）。"""
    match = re.match(r"\d+(?:\.\d+)*", version)
    return tuple(int(part) for part in match.group(0).split(".")) if match else None


def _is_newer(current: str, candidate: str) -> bool:
    """candidate 是否严格新于 current；解析不了的前缀一律按「不等即新」。"""
    cur, cand = version_key(current), version_key(candidate)
    if cur is not None and cand is not None:
        return cand > cur
    return current != candidate


def build_change(
    scm_file: Path,
    package: Dict[str, Any],
    old_version: str,
    old_hash: str,
    new_version: str,
    new_hash: str,
    url: str,
) -> Optional[Dict[str, Any]]:
    """构造改写模板实参的更新描述（不写文件）。"""
    change = update_package_in_file(scm_file, package, new_version, new_hash)
    if not change:
        return None
    # 版本字段是模板体里的变量，`(version "old")` 不存在；实参替换走
    # extra_replacements（apply 时作用于包块区间内）。
    change["old_version"] = old_version
    change["old_base32"] = None
    change["extra_replacements"] = [
        (f'"{old_version}"', f'"{new_version}"'),
        (f'"{old_hash}"', f'"{new_hash}"'),
    ]
    change["artifact_url"] = url
    return change


def update_appimage_template(
    package: Dict[str, Any], config: Dict[str, Any], scm_file: Path
) -> Optional[Dict[str, Any]]:
    name = package["name"]
    spec = SPECS.get(name)
    if spec is None:
        raise RuntimeError(f"未登记模板族的更新规格: {name}")

    block = package.get("content") or ""
    args = parse_args(block)
    if not args:
        raise RuntimeError(
            f"包定义里找不到 {TEMPLATE_FN} 的三个位置实参（模板或排版被改过？）"
        )
    if args["name"] != name:
        raise RuntimeError(
            f"模板实参包名 {args['name']} 与定义不匹配: {name}"
        )
    if spec.repo not in block:
        raise RuntimeError(
            f"包定义里没有 {spec.repo}（SPECS 与 games.scm 漂移？）"
        )

    old_version, old_hash = args["version"], args["hash"]
    print(f"     模板调用点: {old_version} / {old_hash[:12]}…")

    tag = get_latest_github_release(
        spec.repo, include_pre_release=False,
        tag_prefix=spec.tag_prefix or None,
    )
    if not tag:
        raise RuntimeError(f"无法获取 {spec.repo} 的稳定 release")

    new_version = normalize_tag_to_version(tag, spec.tag_prefix or None)
    print(f"     上游稳定版: {tag} → {new_version}")
    if not _is_newer(old_version, new_version):
        return None

    url = (f"https://github.com/{spec.repo}/releases/download/"
           f"{tag}/{spec.asset}")
    print(f"     下载 URL: {url}")
    new_hash = get_base32_from_guix_download(url)
    if not (new_hash and re.fullmatch(r"[0-9a-z]{52}", new_hash)
            and not re.fullmatch(r"0{52}", new_hash)):
        raise RuntimeError("无法计算 url-fetch base32")

    return build_change(
        scm_file, package, old_version, old_hash,
        new_version, new_hash, url,
    )
