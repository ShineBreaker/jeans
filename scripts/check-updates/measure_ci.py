#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""Measure auto-update CI wall times from GitHub Actions run metadata.

两种用法：

* ``--baseline``：对最近 N 轮**改造前**的 run 求每步与总时长均值，写出
  基线 JSON。加速有没有效，对照的就是这份冻结数据，不是记忆里的印象。
* 默认：列出给定 run id（或最近 N 轮）的逐步时长，用于改造前后对比。

数据只来自 GitHub API 的 jobs 元数据（step 级 started_at/completed_at），
不需要下载日志。缓存命中与否写在每轮 ``cache`` 字段里（hit = Restore
步命中本周快照），基线对比时必须区分：miss 轮多付一次 guix pull 全价，
混在一起平均会同时低估两者。

用法：
    python3 measure_ci.py --baseline --runs 10 --out ci-baseline.json
    python3 measure_ci.py --ids 123,456
    python3 measure_ci.py            # 最近 10 轮概览
"""

import argparse
import json
import statistics
import subprocess
import sys
from datetime import datetime
from typing import Any, Dict, List, Optional

REPO = "ShineBreaker/jeans"
WORKFLOW = "auto-update.yml"


def gh_api(path: str) -> Any:
    """调用 gh api --paginate。分页输出是多个 JSON 文档拼接（数组逐元素解包
    后是多个数组头尾相连），先按文档边界拆分再合并。"""
    result = subprocess.run(
        ["gh", "api", path, "--paginate"],
        capture_output=True, text=True, timeout=60,
    )
    if result.returncode != 0:
        raise SystemExit(f"gh api {path} 失败: {result.stderr.strip()}")
    decoder = json.JSONDecoder()
    docs = []
    idx = 0
    text = result.stdout
    while idx < len(text):
        while idx < len(text) and text[idx] in " \n\t":
            idx += 1
        if idx >= len(text):
            break
        obj, end = decoder.raw_decode(text, idx)
        docs.append(obj)
        idx = end
    if not docs:
        raise SystemExit(f"gh api {path} 返回为空")
    if len(docs) == 1:
        return docs[0]
    # 分页数组：合并每个文档的同名字段数组（jobs / workflow_runs）
    merged: Dict[str, Any] = dict(docs[0])
    for key in docs[0]:
        if isinstance(docs[0][key], list):
            merged[key] = [item for doc in docs for item in doc.get(key, [])]
    return merged


def parse_ts(value: Optional[str]) -> Optional[datetime]:
    if not value:
        return None
    return datetime.fromisoformat(value.replace("Z", "+00:00"))


def measure_run(run_id: int) -> Dict[str, Any]:
    """单轮的逐步时长 + 总时长 + 缓存命中情况。"""
    data = gh_api(f"repos/{REPO}/actions/runs/{run_id}/jobs")
    steps: List[Dict[str, Any]] = []
    first_start: Optional[datetime] = None
    last_end: Optional[datetime] = None
    conclusion = "unknown"
    cache_hit = False
    cache_miss = False
    for job in data.get("jobs", []):
        conclusion = job.get("conclusion") or conclusion
        for step in job.get("steps", []):
            start, end = parse_ts(step.get("started_at")), parse_ts(step.get("completed_at"))
            duration = (end - start).total_seconds() if start and end else 0.0
            steps.append({
                "name": step["name"],
                "duration_s": round(duration, 1),
                "conclusion": step.get("conclusion"),
            })
            if first_start is None or (start and start < first_start):
                first_start = start
            if last_end is None or (end and end > last_end):
                last_end = end
            if step["name"] == "Restore Guix installation snapshot":
                cache_hit = step.get("conclusion") == "success" and duration > 0
    # 命中/未命中判别：快照缓存 key 存在与否反映在 Install Guix 的时长上
    # 不可靠，直接看 Restore 步的输出不可得（jobs 元数据不带 outputs）。
    # 近似法：Install Guix < 9 分钟视为 hit（实测 hit 4-8 分钟、miss 20+ 分钟），
    # 此处只做标记，不影响时长统计本身。
    install = next((s for s in steps if s["name"] == "Install Guix"), None)
    install_s = install["duration_s"] if install else 0
    cache = "hit" if 0 < install_s < 540 else ("miss" if install_s else "none")
    total = (last_end - first_start).total_seconds() if first_start and last_end else 0.0
    return {
        "run_id": run_id,
        "conclusion": conclusion,
        "cache": cache,
        "total_s": round(total, 1),
        "steps": steps,
    }


def step_table(measured: List[Dict[str, Any]]) -> Dict[str, Dict[str, float]]:
    """跨轮聚合：每步 mean/max 时长。"""
    table: Dict[str, List[float]] = {}
    for run in measured:
        for step in run["steps"]:
            table.setdefault(step["name"], []).append(step["duration_s"])
    return {
        name: {
            "mean_s": round(statistics.mean(durs), 1),
            "max_s": round(max(durs), 1),
            "n": len(durs),
        }
        for name, durs in table.items()
    }


def main() -> int:
    global REPO  # noqa: PLW0603 - CLI 参数注入，须先于本函数内任何 REPO 使用
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", action="store_true",
                        help="冻结最近 N 轮的均值作为基线 JSON")
    parser.add_argument("--runs", type=int, default=10)
    parser.add_argument("--ids", default="", help="逗号分隔的 run id 列表")
    parser.add_argument("--out", default="", help="基线 JSON 输出路径")
    parser.add_argument("--repo", default=REPO)
    args = parser.parse_args()

    REPO = args.repo

    if args.ids:
        run_ids = [int(x) for x in args.ids.split(",") if x.strip()]
    else:
        runs = gh_api(
            f"repos/{REPO}/actions/workflows/{WORKFLOW}/runs"
            f"?per_page={args.runs * 2}&status=completed"
        )
        run_ids = [r["id"] for r in runs.get("workflow_runs", [])][: args.runs]

    measured = [measure_run(rid) for rid in run_ids]

    if not args.baseline:
        for run in measured:
            print(f"\n=== run {run['run_id']}  total {run['total_s']/60:.1f} min"
                  f"  cache={run['cache']}  {run['conclusion']}")
            for step in sorted(run["steps"], key=lambda s: -s["duration_s"]):
                if step["duration_s"] >= 10:
                    print(f"  {step['duration_s']:7.0f}s  {step['name']}")
        totals = [r["total_s"] for r in measured if r["total_s"]]
        if totals:
            print(f"\n总时长: mean {statistics.mean(totals)/60:.1f} min,"
                  f" median {statistics.median(totals)/60:.1f} min, n={len(totals)}")
        return 0

    totals = [r["total_s"] for r in measured if r["total_s"]]
    hit_totals = [r["total_s"] for r in measured if r["cache"] == "hit"]
    miss_totals = [r["total_s"] for r in measured if r["cache"] == "miss"]
    baseline = {
        "created": datetime.now().isoformat(timespec="seconds"),
        "repo": REPO,
        "workflow": WORKFLOW,
        "runs": [r["run_id"] for r in measured],
        "totals": {
            "mean_min": round(statistics.mean(totals) / 60, 2) if totals else 0,
            "median_min": round(statistics.median(totals) / 60, 2) if totals else 0,
            "hit_mean_min": round(statistics.mean(hit_totals) / 60, 2) if hit_totals else 0,
            "miss_mean_min": round(statistics.mean(miss_totals) / 60, 2) if miss_totals else 0,
            "hit_n": len(hit_totals),
            "miss_n": len(miss_totals),
            "n": len(totals),
        },
        "step_means": step_table(measured),
        "per_run": measured,
    }
    text = json.dumps(baseline, ensure_ascii=False, indent=2)
    if args.out:
        with open(args.out, "w", encoding="utf-8") as port:
            port.write(text + "\n")
        print(f"基线已写入 {args.out}")
    else:
        print(text)
    print(f"总时长 mean {baseline['totals']['mean_min']} min"
          f"（hit {baseline['totals']['hit_mean_min']} min × {baseline['totals']['hit_n']}，"
          f"miss {baseline['totals']['miss_mean_min']} min × {baseline['totals']['miss_n']}）")
    return 0


if __name__ == "__main__":
    sys.exit(main())
