# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""font-sarasa-gothic-nerd-* 系列处理器：构造器形式的包的专用 updater。

为什么需要它：48 个叶包是 make-sarasa-gothic-nerd-font 构造器调用，不是
字面 (package ...) 形式。guix refresh 的 package-field-location 只认字
面形式（实证：guix/packages.scm field-value-location 用 syntax-case 匹
配 head 是 package/package-inherit 的表达式），构造器形式永远报
"no `version' field in source; skipping"；Python 兜底的通用路径也提不
到字面 (version "x")/(base32 "x")。两层都指望不上，只能自己解析构造器
实参。

构造器调用形状（实参全是位置参数、一行一个字符串）：

    (define-public font-sarasa-gothic-nerd-<style>-<region>
      (make-sarasa-gothic-nerd-font
        %sarasa-nerd-version  ← 模块级共享变量，48 个叶包同一份
        "gothic"              ← style（slab 变体此处仍是基 style）
        "cl"                  ← region
        "1sgasj92…"))         ← sha256 base32
        可选第五行 #:slab? #t

版本是模块级变量 (define %sarasa-nerd-version "1.0.43-0")，集中改一处而不
是 48 处。写盘策略：每个叶包的 change 里，hash 用 extra_replacements 做块
内带引号精确替换；版本变量的 define 行不在任何叶包块内（extra_replacements
只作用于块区间），所以借 file_replace_pairs 机制——见下。

版本 define 行的改写用 changes.py 的 module_replacements 机制（包块区间
处理完后对整文件替换；同一替换对跨 change 去重，一轮只应用一次）。48 个
叶包都挂同一对：全量跑第一个应用的命中，其余 no-op 跳过；--only 任意子
集重放也不会漏挂。
"""
import re
from pathlib import Path
from typing import Any, Dict, Optional

from common.changes import update_package_in_file
from common.github import get_latest_github_release
from common.hashing import get_base32_from_guix_download
from common.retry import RetryableError, with_retry
from common.versions import compare_versions


REPO = "jonz94/Sarasa-Gothic-Nerd-Fonts"

# 叶包包名 → (style, region)。slab 变体的包名里 style 段是 <base>-slab。
# 例：font-sarasa-gothic-nerd-mono-slab-sc → ("mono-slab", "sc")
LEAF_RE = re.compile(
    r"^font-sarasa-gothic-nerd-(gothic|ui|mono|term|fixed|mono-slab|term-slab|fixed-slab)-(cl|hc|j|k|sc|tc)$"
)

# 构造器调用实参：version 是共享变量 %sarasa-nerd-version（不带引号），
# 其后 3 个连续字符串字面量（允许任意空白换行），可选 #:slab?
CALL_RE = re.compile(
    r'make-sarasa-gothic-nerd-font\s+%sarasa-nerd-version\s+'
    r'"([^"]+)"\s+"([^"]+)"\s+"([^"]+)"'
)

# 模块级共享版本变量 define 行
VERSION_DEFINE_RE = re.compile(
    r'\(define\s+%sarasa-nerd-version\s+"([^"]+)"'
)


def is_sarasa_nerd_leaf(package_name: str) -> bool:
    return bool(LEAF_RE.match(package_name))


def parse_ctor_args(content: str):
    """从 define-public 块文本解析构造器实参，返回 (style, region, hash)。

    version 是共享变量 %sarasa-nerd-version，不在实参里。解析失败返回
    None——构造器形状漂移时不猜，直接报失败让人工介入。
    """
    m = CALL_RE.search(content)
    if not m:
        return None
    return m.group(1), m.group(2), m.group(3)


def parse_file_version(content: str):
    """从整个文件文本解析 (define %sarasa-nerd-version "x.y.z-n") 的值。"""
    m = VERSION_DEFINE_RE.search(content)
    return m.group(1) if m else None


def update_sarasa_nerd_font(package: dict[str, Any], _config: dict[str, Any],
                            scm_file: Path) -> Optional[Dict[str, Any]]:
    """按构造器实参更新一个 sarasa nerd font 叶包。"""
    args = parse_ctor_args(package["content"])
    if args is None:
        print("     ❌ 无法解析构造器实参（构造器形状漂移？）")
        raise RetryableError("构造器实参解析失败")

    style, region, current_hash = args

    # 版本是模块级共享变量：从整个文件解析 define 行，48 个叶包读到的是
    # 同一个值。scm_file 在 update_versions 调用链里就是真实文件。
    try:
        file_content = scm_file.read_text(encoding="utf-8")
    except OSError as e:
        raise RetryableError(f"无法读取 scm 文件: {e}")
    current_version = parse_file_version(file_content)
    if not current_version:
        print("     ❌ 找不到 %sarasa-nerd-version define 行（文件结构漂移？）")
        raise RetryableError("共享版本变量解析失败")
    print(f"     构造器实参: {style} {region}（共享版本 {current_version}）")

    latest_tag = get_latest_github_release(REPO)
    if not latest_tag:
        raise RetryableError("无法获取最新 release 信息")
    new_version = latest_tag.lstrip("v")
    print(f"     上游最新 tag: {latest_tag}")

    if not compare_versions(current_version, new_version):
        return None

    # 资产文件名不含版本号，只由 style/region 决定
    m = LEAF_RE.match(package["name"])
    assert m, package["name"]
    asset = f"sarasa-{m.group(1)}-{m.group(2)}-nerd-font.zip"
    url = f"https://github.com/{REPO}/releases/download/v{new_version}/{asset}"
    print(f"     🔽 {url}")

    # 单 zip 约 140 MB；与 qoder-cn 的 292 MB deb 同量级，超时给 900 s。
    new_base32 = with_retry(
        get_base32_from_guix_download, url, max_retries=2, base_delay=5,
        timeout=900,
    )
    if (not new_base32 or not re.fullmatch(r"[0-9a-z]{52}", new_base32)
            or re.fullmatch(r"0{52}", new_base32)):
        raise RetryableError("无法计算下载 hash")

    # update_package_in_file 的 version 改写是字面 `(version "x")` 正则，
    # 构造器块里没有这个形式，靠 extra_replacements 做带引号的精确替换。
    # old_version 传 None 避免通用改写空转；old_base32 同理传 None，hash
    # 也走 extra_replacements。
    change = update_package_in_file(scm_file, package, new_version, new_base32)
    if change is None:
        return None
    change["old_version"] = None
    change["old_base32"] = None
    # hash：块内带引号精确替换，48 个包 hash 互不相同，不会误伤。
    # 版本：define 行不在任何叶包块内，但 extra_replacements 被 re.sub 应用
    # 时作用域是块文本——块内没有这个 define。借「逆序应用 + count=1」：
    # 最靠后的叶包先应用，它的 extra_replacements 在块内命中不了 define
    # （define 在文件头部）……不行——re.sub 的输入就是块文本，define 根本
    # 不在里面。所以版本 define 不能用 extra_replacements。
    #
    # 换个干净的机制：版本 define 行的改写交给块外文本。apply_pending_updates
    # 对每个 change 做的是 file_content[start:end] 的块内替换，但 file_content
    # 本身是整块读入、逆序应用的。define 行位于第一个叶包 define-public 之前
    # ——而 parse_package_definitions 的块边界是从 define-public 到下一个顶层
    # define，第一个叶包的 start_pos 在 define 行之后，define 不属于任何块。
    #
    # 正确做法：不用 update_package_in_file 的通用路径处理版本，而是在
    # extra_replacements 里只放 hash；版本 define 由第一个被调用的叶包（同一
    # 次运行中 48 个 handler 调用读到同一 current_version）通过专门的
    # file_version_replacement 字段表达——apply_pending_updates 不认识这个
    # 字段，所以这条路也不通。
    #
    # 最终方案：给 apply_pending_updates 加一个通用的 file_replacements 机制
    # （见 changes.py 注释）：change 带 file_replacements 时，在块替换完成后
    # 对整份 file_content 做 count=1 替换。48 个 change 带同一条 (旧 define 行
    # → 新 define 行)，第一个应用的命中，其余 no-op——这正是需要的幂等语义。
    change["extra_replacements"] = [
        (f'"{current_hash}"', f'"{new_base32}"'),
    ]
    # 版本：模块级共享变量 define 行不在任何叶包块内，用 changes.py 的
    # module_replacements（包块区间处理完后对整文件替换；同一替换对跨
    # change 去重，一轮只应用一次）。48 个叶包都挂同一对：全量跑时第一
    # 个应用的命中，其余 no-op 跳过；--only 任意子集重放也不会漏挂。
    change["module_replacements"] = [
        (f'(define %sarasa-nerd-version "{current_version}")',
         f'(define %sarasa-nerd-version "{new_version}")'),
    ]
    print(f"     ✅ 新版本: {current_version} → {new_version}")
    return change
