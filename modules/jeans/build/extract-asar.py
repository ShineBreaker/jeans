#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-only
"""从 Electron 的 app.asar 里抽出子树，并把 app.asar.unpacked 合并回来。

用法: extract-asar.py <app.asar> <subtree> <dest>

Electron 的 asar 是「头部 pickle + JSON 目录树 + 数据区」：文件内容按
offset/size 存放在数据区；被 asarUnpack 的成员在 JSON 里标
"unpacked": true，真实文件放在旁边的 <app.asar>.unpacked/ 目录里、逻辑
路径不变。本脚本把 SUBTREE（如 "dsh"）下的普通成员写到 DEST（DEST 直接
就是 SUBTREE 目录的内容，如 node_modules/、package.json），再用 unpacked
树里同名子目录覆盖一遍，得到与运行时 asar 视图等价的完整目录树。

只依赖 Python 标准库，构建期用 python3 调起（native-inputs 带 python）。
"""

import json
import os
import shutil
import struct
import sys


def fail(message):
    print(f"extract-asar: {message}", file=sys.stderr)
    sys.exit(1)


def walk(node, path=""):
    """逐个产出 NODE 下的 (相对路径, 条目)，目录本身不产出。"""
    for name, child in node.get("files", {}).items():
        full = f"{path}/{name}" if path else name
        if "files" in child:
            yield from walk(child, full)
        else:
            yield full, child


def main(argv):
    if len(argv) != 4:
        fail("用法: extract-asar.py <app.asar> <subtree> <dest>")
    asar, subtree, dest = argv[1], argv[2].strip("/"), argv[3]

    with open(asar, "rb") as port:
        head = port.read(16)
        if len(head) != 16:
            fail(f"{asar} 太短，不是 asar")
        # asar 头：[4][header_size][payload_size][json_size][json...][数据区]
        # header_size = json_size + 8，payload_size = json_size + 4，
        # 数据区起点 = 8 + header_size。
        size_field, header_size, payload_size, json_size = struct.unpack("<IIII", head)
        if size_field != 4 or payload_size != json_size + 4:
            fail("asar 头字段不符合预期")
        if header_size != json_size + 8:
            fail(f"asar 头长度不一致: header_size={header_size} json_size={json_size}")
        directory = json.loads(port.read(json_size))

        node = directory
        for part in subtree.split("/"):
            node = node.get("files", {}).get(part)
            if node is None or "files" not in node:
                fail(f"app.asar 里找不到子树 {subtree!r}")

        data_base = 8 + header_size
        count = 0
        for rel, entry in walk(node, subtree):
            if entry.get("unpacked"):
                continue  # 真实文件在 app.asar.unpacked 里，下面整体覆盖
            if "link" in entry:
                fail(f"asar 里有符号链接成员 {rel}，当前脚本不处理")
            out_path = os.path.join(dest, rel[len(subtree) + 1:])
            os.makedirs(os.path.dirname(out_path), exist_ok=True)
            port.seek(data_base + int(entry.get("offset", 0)))
            data = port.read(int(entry.get("size", 0)))
            if len(data) != int(entry.get("size", 0)):
                fail(f"读取 {rel} 越界")
            with open(out_path, "wb") as out:
                out.write(data)
            count += 1

    if count == 0:
        fail(f"子树 {subtree!r} 没有抽出任何文件")

    unpacked_sub = os.path.join(asar + ".unpacked", subtree)
    if os.path.isdir(unpacked_sub):
        for dirpath, _dirnames, filenames in os.walk(unpacked_sub):
            for name in filenames:
                src = os.path.join(dirpath, name)
                rel = os.path.relpath(src, unpacked_sub)
                dst = os.path.join(dest, rel)
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                shutil.copy2(src, dst)

    print(f"extract-asar: {subtree} -> {dest} ({count} files from asar)")


if __name__ == "__main__":
    main(sys.argv)
