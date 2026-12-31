# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""特殊源包处理器注册表：包名 → 处理函数。"""
from pathlib import Path
from typing import Any, Callable, Dict, Optional

from handlers.amber_pm import update_amber_pm
from handlers.antigravity import update_antigravity
from handlers.antigravity_cli import update_antigravity_cli
from handlers.appimage_template import update_appimage_template
from handlers.codex_bin import update_codex_bin
from handlers.conda_bin import update_conda_bin
from handlers.crommacode import update_crommacode
from handlers.deepseek_harness import update_deepseek_harness
from handlers.flclash_bin import update_flclash_bin
from handlers.font_misans import update_font_misans
from handlers.gh import update_gh
from handlers.gitlab_tags import update_gitlab_package
from handlers.herdr_releases import update_herdr_app_bin, update_herdr_core_bin
from handlers.hermes_agent_bin import update_hermes_agent_bin
from handlers.jdtls_bin import update_jdtls_bin
from handlers.lem_next_bin import update_lem_next_bin
from handlers.temurin_bin import (
    update_temurin8_bin,
    update_temurin17_bin,
    update_temurin21_bin,
    update_temurin25_bin,
)
from handlers.mysql_workbench_bin import update_mysql_workbench_bin
from handlers.piliplus_bin import update_piliplus_bin
from handlers.platform_tools import update_android_platform_tools
from handlers.prettier_bin import update_npm_package, update_prettier_bin
from handlers.sarasa_nerd_fonts import LEAF_RE, update_sarasa_nerd_font
from handlers.qoder_cn import update_qoder_cn
from handlers.workbuddy_cn import update_workbuddy_cn
from handlers.zcode import update_zcode


SPECIAL_UPDATERS: Dict[str, Callable[[Dict[str, Any], Dict[str, Any], Path], Optional[Dict[str, Any]]]] = {
    # osu 系 AppImage 模板族：版本/hash 是模板调用实参，guix refresh 只
    # 能发现不能写盘（见 handlers/appimage_template.py 的说明）。
    "osu-lazer-bin": update_appimage_template,
    "g0v0-bin": update_appimage_template,
    "ez2lazer-bin": update_appimage_template,
    "deltalazer-bin": update_appimage_template,
    "android-platform-tools-bin": update_android_platform_tools,
    "antigravity": update_antigravity,
    "antigravity-cli": update_antigravity_cli,
    "zcode": update_zcode,
    "amber-pm": update_amber_pm,
    "gh": update_gh,
    "jdtls-bin": update_jdtls_bin,
    "font-misans": update_font_misans,
    "lem-next-bin": update_lem_next_bin,
    "temurin8-bin": update_temurin8_bin,
    "temurin17-bin": update_temurin17_bin,
    "temurin21-bin": update_temurin21_bin,
    "temurin25-bin": update_temurin25_bin,
    "mysql-workbench-community-bin": update_mysql_workbench_bin,
    "prettier-bin": update_npm_package,
    "typescript-language-server": update_npm_package,
    "codex-bin": update_codex_bin,
    "qoder-cn": update_qoder_cn,
    "workbuddy-cn": update_workbuddy_cn,
    "crommacode": update_crommacode,
    "herdr-app-bin": update_herdr_app_bin,
    "hermes-agent-bin": update_hermes_agent_bin,
    "herdr-core-bin": update_herdr_core_bin,
    "libfprint-next": update_gitlab_package,
    "fprintd-next": update_gitlab_package,
    "ghostty-bin": update_conda_bin,
    "piliplus-bin": update_piliplus_bin,
    "deepseek-harness-bin": update_deepseek_harness,
    "deepseek-harness-desktop-bin": update_deepseek_harness,
    "flclash-bin": update_flclash_bin,
}

# font-sarasa-gothic-nerd-<style>-<region> 48 个叶包：guix refresh 与通用
# Python 路径都认不了构造器形式，统一走专用 updater（见 handler 文件头注释）。
for _style in ("gothic", "ui", "mono", "term", "fixed",
               "mono-slab", "term-slab", "fixed-slab"):
    for _region in ("cl", "hc", "j", "k", "sc", "tc"):
        SPECIAL_UPDATERS[f"font-sarasa-gothic-nerd-{_style}-{_region}"] = \
            update_sarasa_nerd_font
