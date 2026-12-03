#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""Regression checks for the auto-update scope split (`package_scope.py`).

纯函数测试：分类规则、选择、覆盖率守卫与命令行行为。不调用 guix。
"""

import json
import subprocess
import sys
import tempfile
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from package_scope import (  # noqa: E402
    ALWAYS,
    MIN_PROBE_COVERAGE,
    PREBUILT,
    SOURCE,
    classify,
    classify_all,
    probe_coverage,
    read_build_systems,
    read_packages,
    select,
)

SCRIPT = Path(__file__).resolve().parent.parent / "package_scope.py"

CHECKS = 0


def check(condition, message):
    global CHECKS
    CHECKS += 1
    if not condition:
        raise AssertionError(message)


def test_classify_by_build_system():
    # Composition (compiles) → weekly source run.
    for build_system in (
        "cargo",
        "gnu",
        "zig",
        "meson",
        "cmake",
        "go",
        "emacs",
        "asdf/sbcl",
        "python",
        "pyproject",
        "qt",
        "linux-module",
    ):
        check(
            classify("neomacs-next", build_system) == "source",
            f"{build_system} must classify as source",
        )
    # Repackaging (no build) → three-times-a-week run.
    for build_system in (
        "jeans-binary",
        "jeans-electron",
        "binary-build-system",
        "copy",
        "font",
        "trivial",
    ):
        check(
            classify("some-package", build_system) == "prebuilt",
            f"{build_system} must classify as prebuilt",
        )
    # A package the probe could not see still defaults to source: the
    # expensive mistake is a source package updating three times a week.
    check(classify("unknown-pkg", "") == "source", "missing build system → source")


def test_classify_by_name_suffix():
    # neomacs-bin repacks a .deb with gnu-build-system; the suffix is the only
    # mechanical signal.
    check(classify("neomacs-bin", "gnu") == "prebuilt", "-bin → prebuilt")
    check(classify("zen-browser-bin", "") == "prebuilt", "-bin without probe → prebuilt")
    check(classify("bin", "") == "source", "a bare 'bin' name is not the suffix")


def test_explicit_prebuilt_packages():
    prebuilt = {"github-copilot", "amber-pm"}
    check(
        classify("github-copilot", "gnu", prebuilt) == "prebuilt",
        "explicit prebuilt entry overrides gnu build-system",
    )
    check(
        classify("neomacs-next", "cargo", prebuilt) == "source",
        "explicit list does not affect other packages",
    )
    # The list is authoritative only toward prebuilt: a -bin package stays
    # prebuilt even when someone lists a same-named source package by mistake.
    check(
        classify("foo-bin", "cargo", {"foo-bin"}) == "prebuilt",
        "-bin stays prebuilt",
    )


def test_explicit_always_update():
    always = {"agenote", "lzsync"}
    # Own projects stay on the fast cadence even though they compile.
    check(
        classify("agenote", "pyproject", set(), always) == ALWAYS,
        "always_update wins over a compiling build system",
    )
    check(
        classify("lzsync-bin", "jeans-binary", set(), {"lzsync-bin"}) == ALWAYS,
        "always_update wins over the -bin suffix",
    )
    check(
        classify("agenote", "pyproject", {"agenote"}, always) == ALWAYS,
        "always_update wins over prebuilt_packages",
    )
    # The list is not a whitelist: everything else keeps its mechanical scope.
    check(
        classify("neomacs-next", "cargo", set(), always) == SOURCE,
        "unlisted source package stays weekly",
    )
    # An always package shows up in both scheduled runs.
    rows = [("agenote", "pyproject", ALWAYS), ("ghostty", "zig", SOURCE),
            ("font-x", "font", PREBUILT)]
    check([r[0] for r in select(rows, "source")] == ["agenote", "ghostty"],
          "always package joins the source run")
    check([r[0] for r in select(rows, "prebuilt")] == ["agenote", "font-x"],
          "always package joins the prebuilt run")


def test_select_and_counts():
    rows = classify_all(
        ["neomacs-next", "neomacs-bin", "font-x", "ghostty"],
        {
            "neomacs-next": "cargo",
            "neomacs-bin": "gnu",
            "font-x": "font",
            "ghostty": "zig",
        },
    )
    check(
        [row[0] for row in select(rows, "source")] == ["neomacs-next", "ghostty"],
        "source selection",
    )
    check(
        [row[0] for row in select(rows, "prebuilt")] == ["neomacs-bin", "font-x"],
        "prebuilt selection",
    )
    check(len(select(rows, "all")) == 4, "all keeps every package")


def test_probe_coverage():
    names = ["a", "b", "c", "d"]
    check(probe_coverage(names, {"a": "gnu", "b": "gnu"}) == 0.5, "half coverage")
    check(probe_coverage(names, {}) == 0.0, "no coverage")
    check(probe_coverage([], {}) == 0.0, "empty package list")


def test_read_build_systems():
    with tempfile.NamedTemporaryFile("w", suffix=".tsv", delete=False) as port:
        port.write("neomacs-next\tcargo\n")
        port.write("\n")
        port.write("no-tab-line\n")
        port.write("font-x\tfont\textra\n")
        path = port.name
    check(
        read_build_systems(path) == {"neomacs-next": "cargo", "font-x": "font"},
        "TSV parsing skips blank/odd lines and keeps the first two fields",
    )
    Path(path).unlink()


def test_read_packages_dedupes_and_keeps_order():
    with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as port:
        port.write("b\na\nb\n\n")
        path = port.name
    check(read_packages(path) == ["b", "a"], "dedupe keeps first occurrence")
    Path(path).unlink()


def write(path, text):
    Path(path).write_text(text, encoding="utf-8")


def test_cli_end_to_end():
    with tempfile.TemporaryDirectory() as work:
        work = Path(work)
        write(work / "packages.txt", "neomacs-next\nneomacs-bin\nghostty\nfont-x\n")
        write(
            work / "buildsystems.tsv",
            "neomacs-next\tcargo\nneomacs-bin\tgnu\nghostty\tzig\nfont-x\tfont\n",
        )
        write(
            work / "config.json",
            json.dumps(
                {
                    "prebuilt_packages": [],
                    "always_update": ["agenote"],
                    "skip_packages": ["ghostty"],
                }
            ),
        )
        write(work / "short.tsv", "neomacs-next\tcargo\n")

        def run(*args):
            return subprocess.run(
                [sys.executable, str(SCRIPT), *args],
                capture_output=True,
                text=True,
                check=False,
            )

        common = [
            "--packages", str(work / "packages.txt"),
            "--config", str(work / "config.json"),
        ]

        result = run(
            *common,
            "--buildsystems", str(work / "buildsystems.tsv"),
            "--scope", "source",
            "--out", str(work / "source.txt"),
            "--out-python", str(work / "source-python.txt"),
            "--report", str(work / "report.json"),
        )
        check(result.returncode == 0, f"source run failed: {result.stderr}")
        check(
            (work / "source.txt").read_text().split() == ["neomacs-next", "ghostty"],
            "source run wrote the compiled packages",
        )
        # update_versions.py 把 --only 里的包名当人工点名，会覆盖 skip_packages，
        # 所以冻结包只能出现在 refresh 名单里，不能出现在 Python 名单里。
        check(
            (work / "source-python.txt").read_text().split() == ["neomacs-next"],
            "python-side list drops skip_packages",
        )
        report = json.loads((work / "report.json").read_text())
        check(report["selected"] == 2, "report selected count")
        check(report["python_selected"] == 1, "report python-side count")
        check(report["prebuilt"] == 2, "report prebuilt count")
        check(report["probe_coverage"] == 1.0, "report coverage")
        check(report["always_update"] == ["agenote"], "report always list")

        result = run(
            *common,
            "--buildsystems", str(work / "buildsystems.tsv"),
            "--scope", "prebuilt",
            "--out", str(work / "prebuilt.txt"),
        )
        check(result.returncode == 0, f"prebuilt run failed: {result.stderr}")
        check(
            (work / "prebuilt.txt").read_text().split() == ["neomacs-bin", "font-x"],
            "prebuilt run wrote the repackaged packages",
        )

        # A probe that covers less than MIN_PROBE_COVERAGE must abort instead
        # of classifying everything as source.
        result = run(
            *common,
            "--buildsystems", str(work / "short.tsv"),
            "--scope", "source",
            "--out", str(work / "short.txt"),
        )
        check(result.returncode == 2, "low probe coverage must fail")
        check("probe covers only" in result.stderr, "low coverage message")
        check(MIN_PROBE_COVERAGE > 0.25, "short probe is below the threshold")

        # A missing input file is an operator error, not a reason to guess.
        result = run(
            "--packages", str(work / "absent.txt"),
            "--config", str(work / "config.json"),
            "--scope", "source",
            "--out", str(work / "absent-out.txt"),
        )
        check(result.returncode == 2, "missing package list must fail")
        check("package list not found" in result.stderr, "missing list message")

        # An empty scope must abort: update_versions.py treats an empty --only
        # as "no filter" and would replay the whole channel.
        write(work / "only-prebuilt.txt", "neomacs-bin\n")
        write(work / "config-all.json", json.dumps({"prebuilt_packages": []}))
        result = run(
            "--packages", str(work / "only-prebuilt.txt"),
            "--config", str(work / "config-all.json"),
            "--buildsystems", str(work / "buildsystems.tsv"),
            "--scope", "source",
            "--out", str(work / "empty.txt"),
        )
        check(result.returncode == 2, "empty selection must fail")
        check("selected no package" in result.stderr, "empty selection message")


def main():
    test_classify_by_build_system()
    test_classify_by_name_suffix()
    test_explicit_prebuilt_packages()
    test_explicit_always_update()
    test_select_and_counts()
    test_probe_coverage()
    test_read_build_systems()
    test_read_packages_dedupes_and_keeps_order()
    test_cli_end_to_end()
    print(f"package_scope: all {CHECKS} checks passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
