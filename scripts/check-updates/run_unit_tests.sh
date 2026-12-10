#!/bin/sh
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
#
# 并行跑 check-updates 的全部单元测试（CI 用）。
#
# 取代 auto-update.yml 里 15 个逐个列出的 "Test ..." 步骤：它们合计不到
# 20 秒，但 GitHub Actions 每个步骤有固定开销（步骤初始化 + 日志滚动），
# 而且串行。这里用 xargs -P 并行，输出先落盘后按确定性顺序回放，
# 任一失败退出 1。
#
# test_updated_packages.py 不在此列：它是构建闸门（需要 guix），
# 由 CI 单独调用。

set -u

cd "$(dirname "$0")"

# 预检：脚本与测试里不得写死开发机的绝对路径。
# 2026-12-06 的 test_merge_crate_git.py 把脚本目录写成
# /home/<user>/Projects/dotfiles/guix/jeans/scripts/check-updates，本地
# 跑全绿，CI 上只有它挂——两条流水线因此连红两天（12-06、12-07），
# 更新一个包都没跑成。这类路径在 runner 上必然不存在，只可能是笔误，
# 所以直接拦在测试之前。
# 判据是开发机 checkout 才有的目录名；/home/x/modules/... 这类
# guix refresh 输出夹子不受影响。本文件自身含这些字面量，排除。
if command -v git >/dev/null 2>&1 && top=$(git rev-parse --show-toplevel 2>/dev/null); then
    lint_hits=$(git -C "$top" grep -n -I -E \
        '(/home/[A-Za-z0-9._-]+/(Projects|Config|\.config|\.local)|~/Projects)' \
        -- 'scripts/*.py' 'scripts/*.sh' '.github/*.yml' \
        ':!scripts/check-updates/run_unit_tests.sh' 2>/dev/null || true)
    if [ -n "$lint_hits" ]; then
        echo "❌ 脚本里出现写死的开发机绝对路径（CI 上不存在）："
        echo "$lint_hits"
        exit 1
    fi
fi

# 包定义的 (define-public 必须顶格。解析器虽然已容忍行首空白，但
# 缩进过的定义会让「改动归因到包」这类按行号贴标签的逻辑（刷新脚本、
# diff 归因）在出错时难以发现；opentabletdriver-bin 曾因一个空格的缩进
# 在日更与归因两条链路上同时隐身（2026-12）。
if [ -n "${top:-}" ]; then
    indented=$(git -C "$top" grep -n -I -E '^[[:space:]]+\(define-public ' \
        -- 'modules/jeans/packages' \
        ':!modules/jeans/packages/rust-crates.scm' 2>/dev/null || true)
    if [ -n "$indented" ]; then
        echo "❌ 包定义的 (define-public 出现缩进（必须顶格）："
        echo "$indented"
        exit 1
    fi
fi

TMPDIR_TESTS=$(mktemp -d)
trap 'rm -rf "$TMPDIR_TESTS"' EXIT

# test_updated_packages.py 是构建闸门（需要 guix），由 CI 单独调用；
# test_elf_deps 需要 store 里有 glibc 的 ld.so——只有装好 Guix 的周检
# 流水线能满足，无 daemon 的 fast 流水线跳过（周检里它有自己的独立步骤）。
EXCLUDE='test_updated_packages\.py'
if [ "${1:-}" != "--with-guix" ]; then
    EXCLUDE="$EXCLUDE\|test_elf_deps\.py"
fi

ls tests/test_*.py \
    | grep -v "$EXCLUDE" \
    | xargs -P 8 -I{} sh -c '
        name=$(basename "{}" .py)
        if python3 "{}" > "'"$TMPDIR_TESTS"'/$name.log" 2>&1; then
            echo "PASS $name" >> "'"$TMPDIR_TESTS"'/results"
        else
            echo "FAIL $name" >> "'"$TMPDIR_TESTS"'/results"
        fi
    '

status=0
for log in "$TMPDIR_TESTS"/*.log; do
    name=$(basename "$log" .log)
    if grep -q "^PASS $name\$" "$TMPDIR_TESTS/results" 2>/dev/null; then
        echo "✓ $name"
    else
        echo "❌ $name"
        echo "--- $name 输出 ---"
        cat "$log"
        echo "---"
        status=1
    fi
done

if [ "$status" -eq 0 ]; then
    echo "全部单元测试通过（$(ls "$TMPDIR_TESTS"/*.log | wc -l) 个）"
fi
exit "$status"
