#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
#
"""
Guix包版本检查和更新工具
检查GitHub仓库是否有新版本，并自动更新version和base32
支持通过配置文件自定义检查行为

并行架构（2026-12-06）：

- 扫描阶段（网络：release 查询、下载 hash、git clone）按 --jobs 并行，
  每个包一个工作项。扫描**只读**：写文件统一在扫描结束后由
  apply_pending_updates 串行落盘，worktree 无并发写。
- 线程输出经 common.parallel.ThreadLocalStdout 捕获，扫描结束后按
  文件顺序确定性回放，日志可读、可 grep。
- 共享变量组（nosdshell 类）由 SharedGate 折叠并发：第一个到达的线程
  做检查，其余线程等待它的结论，不会重复出网。
- --validate 开启解包冒烟验证（fast_validate）：扫描后、落盘前对
  url-fetch 更新的制品缓存做解包检查，失败包降级为 failed 不写入。
  需要 GUIX_ARTIFACT_CACHE_DIR 指向制品缓存目录（hashing 下载时落盘）。
"""

import argparse
import contextlib
import json
import re
import threading
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

from common import discover
from common.changes import (
    apply_pending_updates,
    build_let_git_version_change,
    build_shared_source_change,
    update_package_in_file,
)
from common.config import load_config
from common.github import get_latest_commit, get_latest_github_release
from common.hashing import (
    get_base32_for_git,
    get_base32_from_guix_download,
    reset_downloaded_urls,
    take_downloaded_urls,
)
from common.issues import _build_issue_body, create_ci_issue
from common.parallel import SharedGate, install_stdout_proxy
from common.paths import CONFIG_FILE, PACKAGES_DIR, REPORT_FILE
from common.retry import LAST_RETRIES, RetryableError, with_retry
from common.scm import (
    extract_github_repo,
    find_scm_files,
    is_version_ref,
    parse_package_definitions,
)
from common.state import check_stale_packages
from common.versions import (
    compare_versions,
    construct_download_url_from_uri,
    format_commit_version,
    normalize_tag_to_version,
    package_tag_prefix,
)
from handlers import SPECIAL_UPDATERS

import fast_validate


class ScanContext:
    """扫描工作共享的只读配置与并发设施。"""

    def __init__(self, config: Dict[str, Any], only_set: Optional[Set[str]],
                 skip_packages: Set[str], check_pre_release: Set[str],
                 tag_prefix_map: Dict[str, str], tag_exclude_map: Dict[str, str]):
        self.config = config
        self.only_set = only_set
        self.skip_packages = skip_packages
        self.check_pre_release = check_pre_release
        self.tag_prefix_map = tag_prefix_map
        self.tag_exclude_map = tag_exclude_map
        self.shared_gate = SharedGate()
        self.retries_lock = threading.Lock()

    def add_retries(self, package_report: Dict[str, Any], func_name: str) -> None:
        # LAST_RETRIES 是模块级全局字典、键是函数名，多线程下会被并发覆写；
        # 数值只用于报告统计，取加锁读取的瞬间值即可，不为它串行化。
        with self.retries_lock:
            retries = int(LAST_RETRIES.get(func_name, 0))
        package_report["retries"] = int(package_report.get("retries", 0)) + retries


def scan_package(ctx: ScanContext, scm_file: Path, package: Dict[str, Any]) -> Tuple[Dict[str, Any], Optional[Dict[str, Any]]]:
    """检查单个包是否有更新（只读；不写 .scm 文件）。

    返回 (package_report, change|None)。change 非空表示发现新版本，
    由主线程汇总后统一落盘。所有网络/clone/下载动作都在此函数内，
    是 ThreadPoolExecutor 的工作单元。
    """
    package_name = package["name"]
    package_report: Dict[str, Any] = {
        "name": package_name,
        "file": str(scm_file.relative_to(PACKAGES_DIR.parent)),
        "old_version": package["version"],
        "new_version": package["version"],
        "status": "uptodate",
        "retries": 0,
    }
    change: Optional[Dict[str, Any]] = None

    print(f"\n  📦 包名: {package_name}")
    print(f"     当前版本: {package['version']}")

    def finish(status: str, error: str = "", new_version: Optional[str] = None):
        package_report["status"] = status
        if error:
            package_report["error"] = error
        if new_version is not None:
            package_report["new_version"] = new_version

    # 跳过名单：--only 显式点名时豁免（人工/Recover 重放语义），
    # CI 全量跑不带 --only。
    if package_name in ctx.skip_packages and not ctx.only_set:
        print(f"     ⏭️  在跳过列表中，已跳过")
        finish("skipped")
        return package_report, None
    if package_name in ctx.skip_packages and ctx.only_set:
        print(f"     ⚠️  在跳过列表中，但 --only 显式点名，继续检查")

    # hidden-package 版本变体（Go 钉版变体等）：guix build 按包名解析不到，
    # 且版本跟随消费者 go.mod；全量轮扫描 .scm 时会看到它们，这里直接跳过。
    if package.get("hidden"):
        print("     ⏭️  hidden-package 版本变体，已跳过")
        finish("skipped")
        return package_report, None

    # --- 特殊源包：版本信号不在 GitHub 上，走专属处理器 ---
    if package_name in SPECIAL_UPDATERS:
        print(f"     🔧 使用特殊源处理器: {package_name}")
        handler = SPECIAL_UPDATERS[package_name]
        reset_downloaded_urls()
        try:
            LAST_RETRIES[handler.__name__] = 0
            found = with_retry(
                handler, package, ctx.config, scm_file,
                max_retries=2, base_delay=5,
            )
            ctx.add_retries(package_report, handler.__name__)
        except RetryableError as e:
            print(f"     ❌ 特殊源检查失败（可重试错误）: {e}")
            finish("failed", f"特殊源检查失败: {e}")
            return package_report, None
        except Exception as e:
            print(f"     ❌ 特殊源检查失败: {e}")
            finish("failed", f"特殊源检查失败: {e}")
            return package_report, None

        downloaded_urls = take_downloaded_urls()
        if found and not found.get("artifact_url") and downloaded_urls:
            # 处理器只回填 hash/版本；补上实际下载的制品地址，fast_validate
            # 才能按 URL 找到缓存字节做解包/入口预检（appimage 模板已自己填，
            # 不覆盖）。
            found["artifact_url"] = downloaded_urls[-1]

        if found:
            # 模板/共享变量类包的 version 字面量不在 package["version"] 里
            # （解析器取不到），旧版本以处理器解析出的值为准，否则
            # report / fast-ledger 里会留下空白的 old_version。
            if package_report.get("old_version") in (None, ""):
                package_report["old_version"] = found.get("old_version")
            print(f"     ✅ 发现新版本并记录更新: {package_name}")
            finish("updated", new_version=found["new_version"])
            return package_report, found
        print(f"     ✓ 已是最新")
        finish("uptodate")
        return package_report, None

    if not package["uri_expr"] and not package.get("is_shared_source"):
        print(f"     ⚠️  无法提取 URI，跳过")
        finish("skipped", "无法提取 URI")
        return package_report, None

    # --- git-reference 包 ---
    if package["is_git"]:
        git_url = package["git_url"]
        if not git_url:
            print(f"     ⚠️  无法从 git-reference 提取 URL，跳过")
            finish("skipped", "无法从 git-reference 提取 URL")
            return package_report, None

        print(f"     Git URL: {git_url}")
        print(f"     Commit: {package['commit_expr']}")

        github_repo = extract_github_repo(git_url)
        if not github_repo:
            print(f"     ⚠️  不是GitHub仓库，跳过检查")
            finish("skipped", "不是 GitHub 仓库")
            return package_report, None

        print(f"     GitHub仓库: {github_repo}")

        include_pre_release = package_name in ctx.check_pre_release
        if include_pre_release:
            print(f"     🔍 包含pre-release检查")
        pkg_tag_prefix = package_tag_prefix(package, ctx.tag_prefix_map)
        pkg_tag_exclude = ctx.tag_exclude_map.get(package_name)

        # --- let-绑定 git-version：上游无 tag，追踪 main 最新 commit ---
        if package.get("is_let_git_version"):
            current_commit = package["let_commit"]
            print(f"     📌 let-绑定 git-version，追踪最新 commit...")
            print(f"     当前 commit: {current_commit[:12]}")

            try:
                result = with_retry(
                    get_latest_commit,
                    github_repo,
                    branch=package.get("git_branch"),
                    max_retries=2,
                    base_delay=5,
                )
                ctx.add_retries(package_report, "get_latest_commit")
            except Exception as e:
                print(f"     ⚠️  无法获取最新 commit: {e}")
                finish("failed", f"无法获取最新 commit: {e}")
                return package_report, None

            if not result:
                print(f"     ⚠️  无法获取最新 commit")
                finish("failed", "无法获取最新 commit")
                return package_report, None

            new_sha, new_date = result
            print(f"     最新 commit: {new_sha[:12]}... ({new_date})")
            if new_sha == current_commit:
                print(f"     ✓ commit 已是最新")
                finish("uptodate")
                return package_report, None

            print(f"     ✅ 发现新提交")
            try:
                new_base32 = with_retry(
                    get_base32_for_git,
                    git_url,
                    new_sha,
                    recursive=package.get("git_recursive", False),
                    max_retries=2,
                    base_delay=5,
                )
                ctx.add_retries(package_report, "get_base32_for_git")
            except Exception as e:
                new_base32 = None
                ctx.add_retries(package_report, "get_base32_for_git")
                package_report["error"] = f"无法计算 hash: {e}"

            if not (new_base32 and re.fullmatch(r"[0-9a-z]{52}", new_base32)
                    and not re.fullmatch(r"0{52}", new_base32)):
                print(f"     ❌ 无法计算 git-fetch base32，已标记为失败并跳过更新")
                finish("failed", "无法计算 hash")
                return package_report, None

            print(f"     ✓ 计算得到 base32: {new_base32}")
            change = build_let_git_version_change(
                scm_file, package, new_sha, new_base32,
            )
            if change:
                print(f"     ✓ 已更新: {package_name}")
                # let-git-version 包的 version 字段是表达式（求值时生成），
                # 报告里用 change 计算出的可读版本串，不留 None。
                package_report["old_version"] = change["old_version"]
                finish("updated", new_version=change["new_version"])
                return package_report, change
            print(f"     ❌ 更新失败")
            finish("failed", "更新文件失败")
            return package_report, None

        # --- 共享变量结构（nosdshell 类）---
        if package.get("is_shared_source"):
            shared_key = (str(scm_file), package["shared_source_var"])
            role, event = ctx.shared_gate.enter(shared_key)
            if role == "waiter":
                print(f"     ⏳ 共享变量源 {package['shared_source_var']} 已由另一线程检查，等待结论...")
                event.wait()
                prev = ctx.shared_gate.result(shared_key)
                if prev is None:
                    finish("failed", "共享变量检查线程异常")
                    return package_report, None
                prev_status, prev_new, prev_err, prev_change = prev
                finish(prev_status, prev_err, prev_new)
                if prev_status == "updated" and prev_change is not None:
                    # 同组多包共享一次落盘：change 只在 owner 线程名下交一次，
                    # waiter 复用状态但不再重复构造 change（避免重复替换）。
                    return package_report, None
                return package_report, None

            print(f"     共享变量源: {package['shared_source_var']}（version 变量 {package['shared_version_var']}）")
            print(f"     Git URL: {package['git_url']}")

            shared_outcome: Tuple[str, str, str, Optional[Dict[str, Any]]]

            def finish_shared(status: str, new_ver: str, err: str = "",
                              ch: Optional[Dict[str, Any]] = None):
                nonlocal shared_outcome
                shared_outcome = (status, new_ver, err, ch)

            github_repo = extract_github_repo(package["git_url"])
            if not github_repo:
                print(f"     ⚠️  不是GitHub仓库，跳过检查")
                finish_shared("skipped", package["version"], "不是 GitHub 仓库")
            else:
                print(f"     GitHub仓库: {github_repo}")
                include_pre_release = package_name in ctx.check_pre_release
                if include_pre_release:
                    print(f"     🔍 包含pre-release检查")
                pkg_tag_prefix = package_tag_prefix(package, ctx.tag_prefix_map)
                pkg_tag_exclude = ctx.tag_exclude_map.get(package_name)
                need_peel = bool(package.get("shared_commit_var"))
                for _fn in (
                    "get_latest_github_release",
                    "get_latest_github_tag",
                    "get_tag_commit_sha",
                    "get_base32_for_git",
                ):
                    LAST_RETRIES[_fn] = 0
                outcome, cand, err = discover.discover_release_update(
                    github_repo,
                    package["git_url"],
                    package["version"],
                    include_pre_release=include_pre_release,
                    tag_prefix=pkg_tag_prefix,
                    tag_exclude=pkg_tag_exclude,
                    resolve_peel=need_peel,
                )
                for _fn in (
                    "get_latest_github_release",
                    "get_latest_github_tag",
                    "get_tag_commit_sha",
                    "get_base32_for_git",
                ):
                    ctx.add_retries(package_report, _fn)
                if outcome == "failed":
                    finish_shared("failed", package["version"], err)
                elif outcome == "skipped":
                    finish_shared("skipped", package["version"], err)
                elif outcome != "candidate" or cand is None:
                    finish_shared("uptodate", package["version"])
                elif need_peel and not cand.peel_sha:
                    print(f"     ❌ 无法获取 tag peel commit，已标记为失败并跳过更新")
                    finish_shared("failed", cand.version, "无法获取 tag commit")
                else:
                    ch = build_shared_source_change(
                        scm_file,
                        package,
                        cand.version,
                        cand.peel_sha if need_peel else None,
                        cand.base32,
                    )
                    if ch:
                        print(f"     ✓ 已更新: {package_name}")
                        finish_shared("updated", cand.version, ch=ch)
                    else:
                        print(f"     ❌ 更新失败")
                        finish_shared("failed", cand.version, "更新文件失败")

            ctx.shared_gate.finish(shared_key, shared_outcome)
            status, new_ver, err, ch = shared_outcome
            finish(status, err, new_ver if status != "uptodate" else None)
            if status == "updated":
                package_report["new_version"] = new_ver
            return package_report, ch if status == "updated" else None

        # --- commit 引用 version 变量：走 release/tag 流程 ---
        if is_version_ref(package["commit_expr"]):
            for _fn in (
                "get_latest_github_release",
                "get_latest_github_tag",
                "get_base32_for_git",
            ):
                LAST_RETRIES[_fn] = 0
            outcome, cand, err = discover.discover_release_update(
                github_repo,
                git_url,
                package["version"],
                include_pre_release=include_pre_release,
                tag_prefix=pkg_tag_prefix,
                tag_exclude=pkg_tag_exclude,
                resolve_peel=False,
            )
            for _fn in (
                "get_latest_github_release",
                "get_latest_github_tag",
                "get_base32_for_git",
            ):
                ctx.add_retries(package_report, _fn)
            if outcome == "failed":
                finish("failed", err)
                return package_report, None
            if outcome == "skipped":
                print(f"     ⏭️  {err}")
                finish("skipped", err)
                return package_report, None
            if outcome != "candidate" or cand is None:
                print(f"     ✓ 版本已是最新")
                finish("uptodate")
                return package_report, None

            # 剥离前缀后的版本若仍含 '/'（如 upstream/1.1.1），说明命中的
            # 是另一条发行线而非本包的版本（issue #57）。
            if "/" in cand.version:
                print(f"     ⚠️  候选 tag {cand.tag} 不是版本号，跳过")
                finish("skipped", f"候选 tag 不是版本号: {cand.tag}")
                return package_report, None

            change = update_package_in_file(
                scm_file, package, cand.version, cand.base32
            )
            if change:
                print(f"     ✓ 已更新: {package_name}")
                finish("updated", new_version=cand.version)
                return package_report, change
            print(f"     ❌ 更新失败")
            finish("failed", "更新文件失败")
            return package_report, None

        # --- commit 是固定 hash：追踪最新 commit ---
        current_commit = package["commit_expr"].strip('"')
        print(f"     📌 固定 commit，追踪最新提交...")

        try:
            result = with_retry(
                get_latest_commit,
                github_repo,
                branch=package.get("git_branch"),
                max_retries=2,
                base_delay=5,
            )
            ctx.add_retries(package_report, "get_latest_commit")
        except Exception as e:
            print(f"     ⚠️  无法获取最新 commit: {e}")
            finish("failed", f"无法获取最新 commit: {e}")
            return package_report, None

        if not result:
            print(f"     ⚠️  无法获取最新 commit")
            finish("failed", "无法获取最新 commit")
            return package_report, None

        new_sha, new_date = result
        new_version = format_commit_version(package["version"], new_date)
        print(f"     最新 commit: {new_sha[:12]}... ({new_date})")

        if new_sha == current_commit:
            print(f"     ✓ commit 已是最新")
            finish("uptodate")
            return package_report, None

        print(f"     ✅ 发现新提交")
        try:
            new_base32 = with_retry(
                get_base32_for_git,
                git_url,
                new_sha,
                recursive=package.get("git_recursive", False),
                max_retries=2,
                base_delay=5,
            )
            ctx.add_retries(package_report, "get_base32_for_git")
        except Exception as e:
            new_base32 = None
            ctx.add_retries(package_report, "get_base32_for_git")
            package_report["error"] = f"无法计算 hash: {e}"

        if not (new_base32 and re.fullmatch(r"[0-9a-z]{52}", new_base32)
                and not re.fullmatch(r"0{52}", new_base32)):
            print(f"     ❌ 无法计算 git-fetch base32，已标记为失败并跳过更新")
            finish("failed", "无法计算 hash")
            return package_report, None

        print(f"     ✓ 计算得到 base32: {new_base32}")
        change = update_package_in_file(
            scm_file, package, new_version, new_base32,
            new_commit=new_sha,
        )
        if change:
            print(f"     ✓ 已更新: {package_name}")
            finish("updated", new_version=new_version)
            return package_report, change
        print(f"     ❌ 更新失败")
        finish("failed", "更新文件失败")
        return package_report, None

    # --- url-fetch 包 ---
    print(f"     URI: {package['uri_expr'][:80]}...")

    current_url = construct_download_url_from_uri(
        package["uri_expr"], package["version"]
    )
    if not current_url:
        print(f"     ⚠️  无法构造 URL，跳过")
        finish("skipped", "无法构造 URL")
        return package_report, None

    github_repo = extract_github_repo(current_url)
    if not github_repo:
        print(f"     ⚠️  不是GitHub仓库，跳过检查")
        finish("skipped", "不是 GitHub 仓库")
        return package_report, None

    print(f"     GitHub仓库: {github_repo}")

    include_pre_release = package_name in ctx.check_pre_release
    if include_pre_release:
        print(f"     🔍 包含pre-release检查")
    pkg_tag_prefix = package_tag_prefix(package, ctx.tag_prefix_map)
    pkg_tag_exclude = ctx.tag_exclude_map.get(package_name)

    try:
        latest_release = with_retry(
            get_latest_github_release,
            github_repo,
            include_pre_release,
            pkg_tag_prefix,
            pkg_tag_exclude,
            max_retries=2,
            base_delay=5,
        )
        ctx.add_retries(package_report, "get_latest_github_release")
    except Exception as e:
        finish("failed", f"无法获取最新release信息: {e}")
        return package_report, None

    if not latest_release:
        print(f"     ⚠️  无法获取最新release信息")
        finish("failed", "无法获取最新release信息")
        return package_report, None

    print(f"     最新release: {latest_release}")
    normalized_version = normalize_tag_to_version(latest_release, pkg_tag_prefix)

    if not compare_versions(package["version"], normalized_version):
        print(f"     ✓ 版本已是最新")
        finish("uptodate")
        return package_report, None

    print(f"     ✅ 发现新版本: {latest_release}")
    download_url = construct_download_url_from_uri(
        package["uri_expr"], normalized_version
    )
    if not download_url:
        print(f"     ⚠️  无法构造下载 URL，跳过")
        finish("skipped", "无法构造下载 URL")
        return package_report, None

    print(f"     下载 URL: {download_url}")

    try:
        new_base32 = with_retry(
            get_base32_from_guix_download,
            download_url,
            max_retries=2,
            base_delay=5,
        )
        ctx.add_retries(package_report, "get_base32_from_guix_download")
    except Exception as e:
        new_base32 = None
        ctx.add_retries(package_report, "get_base32_from_guix_download")
        package_report["error"] = f"计算 base32 失败: {e}"

    if not (new_base32 and re.fullmatch(r"[0-9a-z]{52}", new_base32)
            and not re.fullmatch(r"0{52}", new_base32)):
        print(f"     ❌ 无法计算 url-fetch base32，已标记为失败并跳过更新")
        finish("failed", "无法计算 hash")
        return package_report, None

    print(f"     ✓ 计算得到 base32: {new_base32}")
    change = update_package_in_file(
        scm_file, package, normalized_version, new_base32
    )
    if change:
        # fast_validate 需要制品字节：artifact_url 指路到缓存（见
        # hashing.cache_artifact，按 URL sha256 命名）。
        change["artifact_url"] = download_url
        print(f"     ✓ 已更新: {package_name}")
        finish("updated", new_version=normalized_version)
        return package_report, change
    print(f"     ❌ 更新失败")
    finish("failed", "更新文件失败")
    return package_report, None


def scan_worker(proxy, ctx: ScanContext, scm_file: Path, package: Dict[str, Any]) -> Dict[str, Any]:
    """线程入口：捕获本包输出，返回报告/change/输出文本。"""
    proxy.begin_capture()
    try:
        try:
            report, change = scan_package(ctx, scm_file, package)
        except Exception as e:  # 兜底：单包异常不炸掉整个扫描
            report = {
                "name": package["name"],
                "file": str(scm_file.relative_to(PACKAGES_DIR.parent)),
                "old_version": package["version"],
                "new_version": package["version"],
                "status": "failed",
                "error": f"扫描异常: {type(e).__name__}: {e}",
                "retries": 0,
            }
            change = None
        output = proxy.end_capture()
        return {"report": report, "change": change, "output": output}
    finally:
        # end_capture 已取走缓冲；再调一次保证缓冲清理
        proxy.end_capture()


def main():
    """主函数"""
    parser = argparse.ArgumentParser(description="Guix 包版本检查和更新工具")
    parser.add_argument(
        "--only",
        default="",
        help="逗号分隔的包名列表：只处理这些包（默认全部）",
    )
    parser.add_argument(
        "--jobs",
        type=int,
        default=1,
        help="并行扫描的工作线程数（默认 1=串行，CI fast 流水线用 8）",
    )
    parser.add_argument(
        "--validate",
        action="store_true",
        help="扫描后对 url-fetch 更新做解包冒烟验证（fast_validate），"
        "失败包降级为 failed 不落盘。需要 GUIX_ARTIFACT_CACHE_DIR。",
    )
    parser.add_argument(
        "--issues",
        action="store_true",
        help="--only 模式下也为失败包创建 issue（fast 流水线用；"
        "默认 --only 视为手动点名，不开 issue）",
    )
    args = parser.parse_args()
    only_set: Optional[Set[str]] = (
        {p.strip() for p in args.only.split(",") if p.strip()} or None
    )

    print("=" * 60)
    print("Guix 包版本检查和更新工具")
    print("=" * 60)
    print()

    config = load_config(CONFIG_FILE)
    check_pre_release_packages = set(config.get("check_pre_release", []))
    skip_packages = set(config.get("skip_packages", []))
    skip_files = set(config.get("skip_files", []))
    tag_prefix_map = config.get("tag_prefix", {})
    tag_exclude_map = config.get("tag_exclude", {})

    print(f"📋 配置:")
    print(f"   检查pre-release的包: {', '.join(check_pre_release_packages) or '无'}")
    print(f"   跳过检查的包: {', '.join(skip_packages) or '无'}")
    print(f"   并行线程数: {args.jobs}")
    print()

    if not PACKAGES_DIR.exists():
        print(f"❌ 错误: 包目录不存在: {PACKAGES_DIR}")
        return 2

    scm_files = find_scm_files(PACKAGES_DIR)
    if not scm_files:
        print(f"⚠️  未找到.scm文件: {PACKAGES_DIR}")
        return 2

    scm_files = [scm_file for scm_file in scm_files if scm_file.name not in skip_files]

    print(f"📁 找到 {len(scm_files)} 个.scm文件")
    print()

    # ── 第一遍：解析全部包定义，建立工作清单（保持文件/包顺序） ──
    total_packages = 0
    has_errors = False
    work: List[Tuple[Path, Dict[str, Any], int]] = []  # (scm_file, package, flat_index)
    file_order: List[Tuple[Path, int]] = []  # (scm_file, 包数) 回放输出用
    for scm_file in scm_files:
        try:
            with open(scm_file, "r", encoding="utf-8") as f:
                content = f.read()
        except Exception as e:
            print(f"  ❌ 无法读取文件 {scm_file}: {e}")
            has_errors = True
            continue
        packages = parse_package_definitions(content, scm_file)
        total_packages += len(packages)
        file_order.append((scm_file, len(packages)))
        for package in packages:
            work.append((scm_file, package, len(work)))

    print(f"📦 共 {total_packages} 个包定义，开始扫描（jobs={args.jobs}）")

    ctx = ScanContext(
        config=config,
        only_set=only_set,
        skip_packages=skip_packages,
        check_pre_release=check_pre_release_packages,
        tag_prefix_map=tag_prefix_map,
        tag_exclude_map=tag_exclude_map,
    )
    proxy = install_stdout_proxy()

    # ── 第二遍：并行/串行扫描 ──
    # --only 过滤放在这里而不是扫描内部：被排除的包完全不检查，
    # 报告记 skipped（语义与旧版一致）。
    filtered_work: List[Tuple[Path, Dict[str, Any], int]] = []
    skipped_by_only: List[Tuple[Path, Dict[str, Any]]] = []
    for scm_file, package, idx in work:
        if only_set and package["name"] not in only_set:
            skipped_by_only.append((scm_file, package))
        else:
            filtered_work.append((scm_file, package, idx))

    results: Dict[int, Dict[str, Any]] = {}
    if args.jobs > 1 and len(filtered_work) > 1:
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            futures = [
                pool.submit(scan_worker, proxy, ctx, scm_file, package)
                for scm_file, package, _ in filtered_work
            ]
            for (scm_file, package, idx), future in zip(filtered_work, futures):
                results[idx] = future.result()
    else:
        for scm_file, package, idx in filtered_work:
            results[idx] = scan_worker(proxy, ctx, scm_file, package)

    # ── 回放输出（文件顺序确定性）并汇总 ──
    has_updates = False
    pending_updates: List[Dict[str, Any]] = []
    report: Dict[str, Any] = {
        "timestamp": datetime.now().isoformat(timespec="seconds"),
        "total": 0,
        "updated": 0,
        "failed": 0,
        "skipped": 0,
        "uptodate": 0,
        "packages": [],
    }
    report_by_name: Dict[str, Dict[str, Any]] = {}
    updated_names: List[str] = []

    cursor = 0
    for scm_file, count in file_order:
        print(f"📄 处理文件: {scm_file.relative_to(PACKAGES_DIR.parent)}")
        print(f"  找到 {count} 个包定义")
        for package_idx in range(cursor, cursor + count):
            scm_f, package, idx = work[package_idx]
            if only_set and package["name"] not in only_set:
                report_entry = {
                    "name": package["name"],
                    "file": str(scm_f.relative_to(PACKAGES_DIR.parent)),
                    "old_version": package["version"],
                    "new_version": package["version"],
                    "status": "skipped",
                    "retries": 0,
                }
                report["packages"].append(report_entry)
                report_by_name[package["name"]] = report_entry
                continue
            result = results[idx]
            # 输出回放（线程内捕获的完整 print 序列）
            text = result["output"]
            if text:
                print(text, end="")
            report_entry = result["report"]
            report["packages"].append(report_entry)
            report_by_name[report_entry["name"]] = report_entry
            if result["change"] is not None:
                pending_updates.append(result["change"])
                updated_names.append(report_entry["name"])
                has_updates = True
        cursor += count
        print()

    # ── 解包冒烟验证（--validate，fast 流水线的闸） ──
    validated_out: List[str] = []
    if args.validate and pending_updates:
        import os

        cache_dir = os.environ.get("GUIX_ARTIFACT_CACHE_DIR")
        if not cache_dir:
            print("⚠️  --validate 需要 GUIX_ARTIFACT_CACHE_DIR，本次跳过验证")
        else:
            skip_validate = set(config.get("fast_validate_skip", []))
            print(f"🧪 解包冒烟验证 {len(pending_updates)} 个待更新包...")
            outcomes = fast_validate.validate_pending_changes(
                pending_updates, cache_dir, skip_validate
            )
            kept: List[Dict[str, Any]] = []
            for change in pending_updates:
                name = change["package"]
                outcome = outcomes.get(name, {"verdict": "skipped", "reason": "无结果"})
                verdict = outcome["verdict"]
                if verdict == "fail":
                    print(f"   ❌ 验证失败，不落盘: {name} — {outcome['reason']}")
                    entry = report_by_name.get(name)
                    if entry is not None:
                        entry["status"] = "failed"
                        entry["error"] = f"解包验证失败: {outcome['reason']}"
                    validated_out.append(name)
                elif verdict == "skipped":
                    print(f"   ⚠️  未验证（{outcome['reason']}）: {name}")
                    kept.append(change)
                else:
                    print(f"   ✓ 验证通过: {name} — {outcome['reason']}")
                    kept.append(change)
            pending_updates = kept
            has_updates = bool(pending_updates)

    if pending_updates and not apply_pending_updates(pending_updates):
        has_errors = True

    # ── 汇总报告 ──
    for entry in report["packages"]:
        status = entry["status"]
        if status == "updated":
            report["updated"] += 1
        elif status == "failed":
            report["failed"] += 1
        elif status == "skipped":
            report["skipped"] += 1
        else:
            report["uptodate"] += 1
    report["total"] = total_packages
    report["script_errors"] = bool(has_errors)
    report["package_failures"] = report["failed"] > 0
    if validated_out:
        report["validated_out"] = validated_out

    print("=" * 60)
    print(f"📊 总计: {report['total']} 个包")
    print(f"🔄 已更新: {report['updated']} 个包")
    print(f"✓ 保持最新: {report['uptodate']} 个包")
    print(f"⏭️  已跳过: {report['skipped']} 个包")
    if validated_out:
        print(f"🧪 验证拦截: {len(validated_out)} 个包（{', '.join(validated_out)}）")
    print("=" * 60)

    try:
        REPORT_FILE.write_text(
            json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8"
        )
    except Exception as e:
        print(f"⚠️  写入 report.json 失败: {e}")
        has_errors = True

    # 无法自动更新的包（继承上游 / 有意冻结）：超过 stale_days 天无手动更新
    # 则发提醒 issue。--only 模式下跳过（diff 语义已变）。
    if not only_set:
        check_stale_packages(scm_files, config)

    if report["failed"] > 0 and (not only_set or args.issues):
        failed_list = [p for p in report["packages"] if p["status"] == "failed"]
        today = datetime.now().strftime("%Y-%m-%d")
        issue_title = f"🔄 自动更新报告 — {today} — {report['failed']} 个失败"
        issue_body = _build_issue_body(failed_list)
        print()
        create_ci_issue(issue_title, issue_body, config)

    # 退出码：0=无更新无错误，1=有更新，2=脚本级错误。
    if has_errors:
        return 2
    if has_updates:
        return 1
    return 0


if __name__ == "__main__":
    exit(main())
