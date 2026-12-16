# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""纯版本逻辑，零 I/O。"""
import re
from typing import Any, Dict, Optional


def format_commit_version(current_version: str, new_date: str) -> str:
    """保留原版本号前缀，只替换日期部分

    例: "0-unstable-2026-03-01" + "2026-03-16" -> "0-unstable-2026-03-16"
        "2025-10-18" + "2025-11-01"            -> "2025-11-01"
    """
    match = re.match(r'^(.*?)(\d{4}-\d{2}-\d{2})$', current_version)
    if match:
        prefix = match.group(1)
        return f"{prefix}{new_date}"
    return new_date


def normalize_tag_to_version(tag: str, tag_prefix: Optional[str] = None) -> str:
    """将 GitHub tag 转为 Guix version（去掉 tag 前缀）。

    有 tag_prefix 时剥离该前缀；否则依次尝试：
      1. npm scoped package tag（形如 ``@scope/name@1.2.3``）——
         取最后一个 ``@`` 之后的部分作为版本号；
      2. 仅去掉前导 'v'（保留原有行为）。
    """
    if tag_prefix:
        if tag.startswith(tag_prefix):
            return tag[len(tag_prefix):]
        return tag.lstrip("v")

    # npm scoped package tag: "@scope/name@version" -> "version"
    # 这类 tag 以 '@' 开头（scope），并在包名后用第二个 '@' 分隔版本号。
    # 取最后一个 '@' 之后的部分作为版本号。
    if tag.startswith("@") and tag.count("@") >= 2:
        return tag.rsplit("@", 1)[1]

    return tag.lstrip("v")


def package_tag_prefix(package: dict[str, Any], configured_prefixes: dict[str, str]) -> Optional[str]:
    """Return the literal release prefix used by the package's upstream tags.

    ``release-tag-prefix`` in a Guix package is a regular expression (for
    example ``^rust-v``), while the updater needs the literal text to remove
    from a release tag.  The JSON config remains an override for cases where
    the package property cannot be used (such as ``cua-driver-bin``).
    """
    configured = configured_prefixes.get(package["name"])
    if configured:
        return configured

    property_prefix = package.get("release_tag_prefix")
    if property_prefix:
        # The package properties use an anchored prefix regex.  All current
        # channel values are literal prefixes, so only remove the anchor.
        return property_prefix[1:] if property_prefix.startswith("^") else property_prefix
    return None


def compare_versions(current_version: str, new_version: str) -> bool:
    """比较两个版本，返回是否需要更新。

    两边都能解析成点分数字元组时按数值比较，新版本严格更大才更新——
    GitHub /releases/latest 指针可能滞后于已发布的新 tag（pnpm v12.20.0
    已发布、latest 仍指 v12.18.0，2026-11-12 实证），「不等即更新」会把
    guix refresh 刚写的新版本静默降回去。解析不了（日期版、带字母尾缀、
    带 -suffix）保持原有的不等即更新语义。
    """
    # 移除版本号前面的'v'前缀
    current = current_version.lstrip("v")
    new = new_version.lstrip("v")

    def numeric_tuple(v: str):
        if not re.fullmatch(r"\d+(\.\d+)*", v):
            return None
        return tuple(int(x) for x in v.split("."))

    cur_t, new_t = numeric_tuple(current), numeric_tuple(new)
    if cur_t is not None and new_t is not None:
        return new_t > cur_t
    return current != new


def strip_scheme_comments(text: str) -> str:
    """去掉 Scheme 注释（; 行注释与 #|...|# 块注释），保留字符串字面量。

    注释里的 "..." 字面量不是表达式的一部分；不先剥掉会被
    construct_download_url_from_uri 当成 string-append 的参数拼进 URL
    （inso-bin 的 URI 注释含 "v"/"V0.3.7"/"no updater"，2026-12-15 实证）。
    """
    out = []
    i, n = 0, len(text)
    block_depth = 0
    in_string = False
    while i < n:
        ch = text[i]
        if block_depth:
            if text.startswith("#|", i):
                block_depth += 1
                i += 2
            elif text.startswith("|#", i):
                block_depth -= 1
                i += 2
            else:
                if ch == "\n":
                    out.append(ch)
                i += 1
            continue
        if in_string:
            out.append(ch)
            if ch == "\\" and i + 1 < n:
                out.append(text[i + 1])
                i += 2
                continue
            if ch == '"':
                in_string = False
            i += 1
            continue
        if ch == '"':
            in_string = True
            out.append(ch)
            i += 1
            continue
        if ch == ";":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if text.startswith("#|", i):
            block_depth = 1
            out.append(" ")
            i += 2
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def construct_download_url_from_uri(uri_expr: str, version: str) -> Optional[str]:
    """从 uri 表达式构造完整的下载 URL

    解析类似 (string-append "https://..." version "/file.tar.gz") 的表达式
    将 version 变量替换为实际版本号
    """
    # 提取所有字符串字面量和 version 变量；先剥注释，避免注释里的
    # 字符串/version 词被当成表达式参数（inso-bin 实证）。
    cleaned = strip_scheme_comments(uri_expr)
    tokens = re.findall(r'"([^"]+)"|(?:^|\s)(version)(?:\s|$|\))', cleaned)

    url_parts = []
    for token in tokens:
        if token[0]:  # 字符串字面量
            url_parts.append(token[0])
        elif token[1] == "version":  # version 变量
            url_parts.append(version)

    if url_parts:
        return "".join(url_parts)
    return None
