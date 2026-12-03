#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""Split the channel package list into auto-update scopes.

Two cadences (2026-12-04):

* source — packages the channel actually compiles (cargo, gnu, zig, meson,
  cmake, go, emacs, asdf/sbcl, python, …).  Rebuilding one of these is the
  expensive half of a CI run, so they move on a weekly schedule.
* prebuilt — packages that only repackage an upstream artifact or install
  data (prebuilt binaries, .deb/.AppImage repacks, fonts, themes, udev rules).
  They stay on the three-times-a-week run.
* always — this channel author's own projects (config.json `always_update`).
  They appear in *both* runs, which gives them the fastest cadence the CI can
  offer: a new tag on our own repo is picked up by the next scheduled run
  instead of waiting for the weekly one.

Classification uses the evaluated build system (`package-scope.scm`) plus the
channel's `-bin' naming convention, with explicit entries for the packages the
build system cannot tell apart (a prebuilt .deb repacked with gnu-build-system
looks exactly like a C package).  Those live in config.json's
`prebuilt_packages'.

Usage:
    python3 package_scope.py --packages /tmp/channel-packages.txt \
        --buildsystems /tmp/channel-buildsystems.tsv \
        --scope source --out /tmp/scoped-packages.txt \
        --out-python /tmp/scoped-python.txt \
        --report /tmp/update-scope.json

`--out' feeds `guix refresh' (`refresh_all.py --packages'); `--out-python'
feeds `update_versions.py --only' and drops config.json's `skip_packages',
because that script treats an `--only' hit as an explicit operator override of
the skip list.  Naming a frozen package there would un-freeze it.

Exit codes: 0 = list written, 2 = bad input (empty selection, probe coverage
too low).  A failing classification must never silently leave a scope empty:
that turns into either a missed week or an accidental full run.
"""

import argparse
import json
import sys
from pathlib import Path

#: Build systems that never compile anything: they unpack a prebuilt artifact
#: (jeans-binary / jeans-electron / binary-build-system), install data files
#: (font, copy) or repackage an archive (trivial).
NON_COMPILING_BUILD_SYSTEMS = frozenset(
    {
        "jeans-binary",
        "jeans-electron",
        "binary-build-system",
        "copy",
        "font",
        "trivial",
    }
)

#: Channel naming convention: `-bin' means "this channel ships a prebuilt
#: artifact" (pack-guix/references/conventions-naming.md).
PREBUILT_NAME_SUFFIX = "-bin"

#: Below this share of packages known to the probe, the build-system data is
#: considered broken (module load failure, wrong -L) and the run aborts.
MIN_PROBE_COVERAGE = 0.9


class ScopeError(Exception):
    """Bad input: the run must abort instead of guessing a scope."""


#: Scope values.  `always' is not a selection target on its own: those
#: packages belong to both runs (see select()).
SOURCE = "source"
PREBUILT = "prebuilt"
ALWAYS = "always"


def read_packages(path):
    """Return the package names in PATH, one per line, order preserved."""
    names = []
    seen = set()
    if not Path(path).is_file():
        raise ScopeError(f"package list not found: {path}")
    with open(path, encoding="utf-8") as port:
        for line in port:
            name = line.strip()
            if name and name not in seen:
                seen.add(name)
                names.append(name)
    return names


def read_build_systems(path):
    """Return {package name: build-system name} from a package-scope.tsv dump."""
    systems = {}
    if not path:
        return systems
    if not Path(path).is_file():
        raise ScopeError(f"build-system probe output not found: {path}")
    with open(path, encoding="utf-8") as port:
        for line in port:
            line = line.rstrip("\n")
            if not line or "\t" not in line:
                continue
            fields = line.split("\t")
            if len(fields) < 2:
                continue
            systems[fields[0].strip()] = fields[1].strip()
    return systems


def read_config(path):
    """Return the parsed config.json, or an empty dict when PATH is unset."""
    if not path:
        return {}
    if not Path(path).is_file():
        raise ScopeError(f"config not found: {path}")
    with open(path, encoding="utf-8") as port:
        return json.load(port)


def read_prebuilt_packages(path):
    """Return the explicit `prebuilt_packages' set from config.json."""
    if not path:
        return set()
    config = read_config(path)
    entries = config.get("prebuilt_packages", [])
    if not isinstance(entries, list):
        raise ScopeError("config.json: 'prebuilt_packages' must be a list")
    return {str(entry) for entry in entries}


def read_skip_packages(path):
    """Return config.json's `skip_packages' set (the Python updater blacklist)."""
    if not path:
        return set()
    config = read_config(path)
    entries = config.get("skip_packages", [])
    if not isinstance(entries, list):
        raise ScopeError("config.json: 'skip_packages' must be a list")
    return {str(entry) for entry in entries}


def read_always_update(path):
    """Return the explicit `always_update' set from config.json."""
    if not path:
        return set()
    config = read_config(path)
    entries = config.get("always_update", [])
    if not isinstance(entries, list):
        raise ScopeError("config.json: 'always_update' must be a list")
    return {str(entry) for entry in entries}


def classify(name, build_system, prebuilt_packages=frozenset(),
             always_update=frozenset()):
    """Return "always", "prebuilt" or "source" for one package.

    Order matters: `always_update' wins over everything (own projects keep the
    fastest cadence even when they build from source), then the explicit
    prebuilt list, then the two mechanical rules.
    """
    if name in always_update:
        return ALWAYS
    if name in prebuilt_packages:
        return PREBUILT
    if name.endswith(PREBUILT_NAME_SUFFIX):
        return PREBUILT
    if build_system in NON_COMPILING_BUILD_SYSTEMS:
        return PREBUILT
    return SOURCE


def classify_all(names, build_systems, prebuilt_packages=frozenset(),
                 always_update=frozenset()):
    """Return an ordered list of (name, build_system, scope) triples."""
    return [
        (name, build_systems.get(name, ""),
         classify(name, build_systems.get(name, ""), prebuilt_packages,
                  always_update))
        for name in names
    ]


def select(rows, scope):
    """Filter classified ROWS down to SCOPE.

    "all" keeps everything; "always" packages belong to both scheduled runs,
    so they are selected by the source run and by the prebuilt run alike.
    """
    if scope == "all":
        return list(rows)
    if scope == "source":
        return [row for row in rows if row[2] in (SOURCE, ALWAYS)]
    if scope == "prebuilt":
        return [row for row in rows if row[2] in (PREBUILT, ALWAYS)]
    raise ScopeError(f"unknown scope {scope!r}")


def probe_coverage(names, build_systems):
    """Return the share of NAMES that the probe reported a build system for."""
    if not names:
        return 0.0
    known = sum(1 for name in names if name in build_systems)
    return known / len(names)


def main():
    parser = argparse.ArgumentParser(
        description="Split channel packages into source/prebuilt update scopes"
    )
    parser.add_argument(
        "--packages",
        required=True,
        help="channel package names, one per line (guix package -A output)",
    )
    parser.add_argument(
        "--buildsystems",
        help="package-scope.tsv from package-scope.scm (name<TAB>build-system)",
    )
    parser.add_argument(
        "--config",
        default=str(Path(__file__).resolve().parent / "config.json"),
        help="config.json holding prebuilt_packages (default: next to this script)",
    )
    parser.add_argument(
        "--scope",
        choices=("all", "source", "prebuilt"),
        default="all",
        help="which scope to write (default: all)",
    )
    parser.add_argument("--out", required=True, help="write the selected names here")
    parser.add_argument(
        "--out-python",
        help="write the selection minus config skip_packages for "
        "update_versions.py --only",
    )
    parser.add_argument("--report", help="write the full classification as JSON")
    args = parser.parse_args()

    try:
        return run(args)
    except ScopeError as error:
        print(f"package_scope: {error}", file=sys.stderr)
        return 2


def run(args):
    """Classify, write the selection and print the summary."""
    names = read_packages(args.packages)
    if not names:
        raise ScopeError(f"no package names in {args.packages}")

    build_systems = read_build_systems(args.buildsystems)
    coverage = probe_coverage(names, build_systems)
    if args.buildsystems and coverage < MIN_PROBE_COVERAGE:
        raise ScopeError(
            "build-system probe covers only "
            f"{coverage:.0%} of {len(names)} packages "
            f"(< {MIN_PROBE_COVERAGE:.0%}); refusing to classify"
        )

    prebuilt_packages = read_prebuilt_packages(args.config)
    always_update = read_always_update(args.config)
    rows = classify_all(names, build_systems, prebuilt_packages, always_update)
    selected = select(rows, args.scope)

    if not selected:
        raise ScopeError(
            f"scope '{args.scope}' selected no package out of {len(names)}"
        )

    with open(args.out, "w", encoding="utf-8") as port:
        for name, _build_system, _scope in selected:
            port.write(name + "\n")

    # update_versions.py treats an --only hit as "operator named this package",
    # which overrides skip_packages; frozen packages must not be named there.
    skipped = read_skip_packages(args.config)
    python_selected = [row for row in selected if row[0] not in skipped]
    if args.out_python:
        with open(args.out_python, "w", encoding="utf-8") as port:
            for name, _build_system, _scope in python_selected:
                port.write(name + "\n")

    if args.report:
        payload = {
            "scope": args.scope,
            "packages_total": len(names),
            "selected": len(selected),
            "source": sum(1 for row in rows if row[2] == SOURCE),
            "prebuilt": sum(1 for row in rows if row[2] == PREBUILT),
            "always": sum(1 for row in rows if row[2] == ALWAYS),
            "probe_coverage": round(coverage, 4),
            "prebuilt_packages": sorted(prebuilt_packages),
            "always_update": sorted(always_update),
            "skip_packages": sorted(skipped),
            "python_selected": len(python_selected),
            "packages": [
                {"name": name, "build_system": build_system or None, "scope": scope}
                for name, build_system, scope in rows
            ],
        }
        with open(args.report, "w", encoding="utf-8") as port:
            json.dump(payload, port, ensure_ascii=False, indent=2, sort_keys=True)
            port.write("\n")

    print(
        f"scope={args.scope}: {len(selected)} of {len(names)} package(s) "
        f"(source {sum(1 for row in rows if row[2] == SOURCE)}, "
        f"prebuilt {sum(1 for row in rows if row[2] == PREBUILT)}, "
        f"always {sum(1 for row in rows if row[2] == ALWAYS)}, "
        f"python-side {len(python_selected)}, "
        f"probe coverage {coverage:.0%})"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
