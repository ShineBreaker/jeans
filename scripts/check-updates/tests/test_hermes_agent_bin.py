#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""hermes-agent-bin 更新处理器里纯逻辑部分的回归检查（不联网）。

错任一条都不会报错，只会静默钉错版本或钉到陌生地址：

  1. 清单 url 是站内路径（/releases/tag/...），解析结果必须能还原出归档 tag；
     归档 tag（rc.N-vX.Y.Z）不能由 version 重建，所以它必须能被单独取出并
     交给 extra_replacements 改写。
  2. 文件名里的版本 token 与清单 version 不一致 → 拒绝（上游改了命名就停，
     不猜）。
  3. 绝对地址只接受自家主机；别的主机或相对路径异常 → 拒绝。
  4. 包块里的归档 tag 能从 URI 字面量取回（重钉判断的基础）。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.retry import RetryableError
from handlers.hermes_agent_bin import (
    VERSION_RE,
    _archive_tag,
    _parse_manifest,
    _pinned_tag,
)

# 与 1.0.0 stable 清单同形（sha512 故意折行、含 arm64 条目：解析器应当跳过它们）
MANIFEST = """version: 1.0.0
files:
  - url: /releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage
    sha512: 
      2qeyjFwexMgQ8c7aiyLFZt5s2H92oBMawqjMfHUEOUCAr2exCdE6JHjTQjVJ4hXrSV7sHFMfzPSvTNdzjkTp7Q==
    size: 1964399735
    blockMapSize: 2032251
  - url: /releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-arm64.AppImage
    sha512: 
      AAAAjFwexMgQ8c7aiyLFZt5s2H92oBMawqjMfHUEOUCAr2exCdE6JHjTQjVJ4hXrSV7sHFMfzPSvTNdzjkTp7Q==
    size: 1747941137
path: /releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage
sha512: 
  2qeyjFwexMgQ8c7aiyLFZt5s2H92oBMawqjMfHUEOUCAr2exCdE6JHjTQjVJ4hXrSV7sHFMfzPSvTNdzjkTp7Q==
releaseDate: '2026-12-08T09:02:12.692Z'
"""

CURRENT_TAG = "rc.3-v1.0.0"


def _rejects(text: str, why: str) -> None:
    try:
        _parse_manifest(text)
    except RetryableError:
        return
    raise AssertionError(f"{why} 必须被拒绝")


# 1. x86_64 条目优先：解析器要跳过 arm64
version, path = _parse_manifest(MANIFEST)
assert version == "1.0.0", version
assert path == "/releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage", path
assert "arm64" not in path

# 2. 归档 tag 能取回，且不等于 version
assert _archive_tag(path) == CURRENT_TAG, _archive_tag(path)
assert CURRENT_TAG != version

# 3. 版本形状门禁：stable 通道只收纯数字段
assert VERSION_RE.match("1.0.0")
assert VERSION_RE.match("10.20.30")
assert not VERSION_RE.match("v1.0.0")
assert not VERSION_RE.match("1.0.0+canary.20261208T090000Z")
assert not VERSION_RE.match("1")

# 4. 包块里写死的 tag 能取回（重钉判断的基础）
package = {
    "content": (
        '(uri (string-append\n'
        '      "https://hermes-assets.nousresearch.com/releases/tag/rc.3-v1.0.0/"\n'
        '      "HermesBundled-" version "-linux-x86_64.AppImage"))\n'
    )
}
assert _pinned_tag(package) == CURRENT_TAG, _pinned_tag(package)
assert _pinned_tag({"content": '(uri "https://example.com/x")'}) is None

# 5. 文件名版本与清单版本不一致 → 拒绝
_rejects(MANIFEST.replace("HermesBundled-1.0.0-linux-x86_64", "HermesBundled-1.0.1-linux-x86_64"),
         "文件名版本与清单版本不一致")

# 6. 别的主机 → 拒绝
_rejects(MANIFEST.replace("/releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64",
                          "https://evil.example.com/releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64"),
         "陌生主机")

# 7. 自家主机的绝对地址同样接受（上游换写法时不至于失败）
absolute = MANIFEST.replace(
    "  - url: /releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage",
    "  - url: https://hermes-assets.nousresearch.com/releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage",
)
version, path = _parse_manifest(absolute)
assert _archive_tag(path) == CURRENT_TAG

# 8. 缺 x86_64 条目 → 拒绝
_rejects(
    "\n".join(line for line in MANIFEST.splitlines() if "x86_64" not in line),
    "缺 x86_64 条目",
)

# 9. 版本形状异常 → 拒绝
_rejects(MANIFEST.replace("version: 1.0.0", "version: latest"), "版本号形状异常")

# 10. 折行的 sha512 不能被当成新的 files 条目
assert len([line for line in MANIFEST.splitlines() if "sha512:" in line]) == 3
version, path = _parse_manifest(MANIFEST)
assert version == "1.0.0"

# 11. 归档 tag 换了 → change 必须挂 extra_replacements（旧写法挂废键 n 会被
#     common.changes 静默丢掉，version 升了 tag 不变 → 下载 404，2026-12-27 实证）
import handlers.hermes_agent_bin as hermes  # noqa: E402

NEW_MANIFEST = (
    MANIFEST.replace("version: 1.0.0", "version: 1.0.1")
    .replace("rc.3-v1.0.0", "rc.4-v1.0.1")
    .replace("HermesBundled-1.0.0", "HermesBundled-1.0.1")
)


class _FakeResponse:
    text = NEW_MANIFEST

    def raise_for_status(self):
        pass


hermes._fetch = lambda url: _FakeResponse()
hermes.get_base32_from_guix_download = lambda url, **_kw: "0" * 51 + "1"
hermes.update_package_in_file = lambda scm, pkg, ver, base32: {
    "package": pkg["name"], "new_version": ver, "new_base32": base32
}

package = {
    "name": "hermes-agent-bin",
    "version": "1.0.0",
    "content": (
        '(uri (string-append "https://hermes-assets.nousresearch.com/'
        'releases/tag/rc.3-v1.0.0/" "HermesBundled-" version '
        '"-linux-x86_64.AppImage"))'
    ),
}
change = hermes.update_hermes_agent_bin(package, {}, Path("agent.scm"))
assert change and change["new_version"] == "1.0.1", change
assert change["extra_replacements"] == [("rc.3-v1.0.0", "rc.4-v1.0.1")], change
assert "n" not in change, "别再写 common.changes 不认的 n 键"

print("hermes-agent-bin updater checks passed")
