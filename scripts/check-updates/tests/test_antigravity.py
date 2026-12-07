#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""antigravity（桌面包）更新决策的回归检查（纯逻辑，不联网）。

信号是官方下载页里指向 GCS 的 linux-x64 Antigravity.tar.gz 链接；目录名是
<semver>-<构建号>，整个字符串就是 Guix 版本。必须成立的行为：

  1. 链接只认自家 GCS 前缀 + linux-x64 tar.gz，别的主机/平台不参与；
  2. 页面里有多条时取最高的一组（semver 优先、构建号兜底）；
  3. 同 semver 换构建号 → 更新（上游重切，字节会变）；
  4. semver 变小 → 忽略（防页面缓存回吐旧版本）；
  5. 目录名或链接形状异常 → 抛可重试错误，不猜 URL。
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common.retry import RetryableError
from handlers.antigravity import (
    HUB_PREFIX,
    TARBALL_SUFFIX,
    _latest_token,
    _should_update,
    _split_token,
)

TOKEN = "2.38.0-4725664708952064"


def _link(token: str) -> str:
    return f'<a href="{HUB_PREFIX}{token}{TARBALL_SUFFIX}">Download</a>'


PAGE = f"""<html><body>
{_link(TOKEN)}
<a href="{HUB_PREFIX}2.10.0-5643617398816768/linux-arm/Antigravity.tar.gz">arm</a>
<a href="{HUB_PREFIX}{TOKEN}/darwin-arm/Antigravity.dmg">dmg</a>
<a href="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/
2.10.0-5643617398816768/linux-x64/Antigravity">edge</a>
</body></html>"""

# 1. 只挑 linux-x64 tarball，取到完整目录名
assert _latest_token(PAGE) == TOKEN, _latest_token(PAGE)

# 2. 多条 linux-x64 链接时取最高 semver，同 semver 比构建号
multi = "\n".join(
    _link(token)
    for token in (
        TOKEN,
        "2.39.0-111111",
        "2.39.0-222222",
        "2.38.9-999999999999",
    )
)
assert _latest_token(multi) == "2.39.0-222222", _latest_token(multi)

# 3. 目录名形状
assert _split_token(TOKEN) == ((2, 38, 0), 4725664708952064)
assert _split_token("2.38-123456") == ((2, 38), 123456)
for bad in ("2.38.0", "v2.38.0-123456", "2.38.0-abc", "2.38.0-123"):
    try:
        _split_token(bad)
    except RetryableError:
        pass
    else:
        raise AssertionError(f"应当拒绝目录名 {bad!r}")

# 4. 判定：semver 升高 → 更新
assert _should_update(TOKEN, "2.39.0-111111")
# 5. 同 semver 新构建号 → 更新（重切）
assert _should_update(TOKEN, "2.38.0-9999999999999999")
# 6. 同 semver 同构建号 → 不动
assert not _should_update(TOKEN, TOKEN)
# 7. semver 变小 → 忽略（即使构建号更大）
assert not _should_update(TOKEN, "2.37.9-9999999999999999")
# 8. 短写 semver 按 0 补齐后等价
assert not _should_update("2.38-100000", "2.38.0-100000")

# 9. 没有 linux-x64 tar.gz 链接 → 可重试错误（版面变了，不猜）
try:
    _latest_token('<a href="https://storage.googleapis.com/antigravity-public/'
                  'antigravity-hub/2.38.0-4725664708952064/linux-x64/'
                  'Antigravity.AppImage">x</a>')
except RetryableError:
    pass
else:
    raise AssertionError("缺少 tar.gz 链接时必须报错")

print("✓ antigravity 更新决策")
