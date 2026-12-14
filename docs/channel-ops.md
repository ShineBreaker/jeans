# 通道运维 — 本仓库特有的做法

本文件收录**只对本仓库成立**的事实：任务命令、受管文件、CI 入口、模块导出门禁。
通用 Guix 打包知识（命名、取源、hash、wrapper、lint、运行时验证）不在此处，
见 `.agents/skills/pack-guix/SKILL.md` 及其 `references/`；版本推进细节见
`.agents/skills/auto-update/SKILL.md`。本文件与 `CODING_STANDARDS.md` 互补：
后者管仓库级 Scheme 写法硬护栏，本文件管命令与工具。

## 任务运行器

任务运行器是 [BLUE](https://codeberg.org/lapislazuli/blue)，定义在 `blueprint.scm`；
`blue help` 列出命令，`blue help <命令>` 看单条细节。旧文档与旧会话里的 `maak`
命令已不存在，`blue` 是 drop-in 替代。以下均在仓库根目录执行：

| 命令                                 | 作用                                                               |
| ------------------------------------ | ------------------------------------------------------------------ |
| `blue build <包名>...`               | 构建一个或多个包，等价于 `guix build --load-path=./modules <包名>` |
| `blue upgrade`                       | 跑兜底 updater（Python 一层，不含主力 `guix refresh`）             |
| `blue import-crate <crate名>[@版本]` | 从 crates.io 导入 Rust crate 源码，写入 `rust-crates.scm`          |
| `blue gen-docs`                      | 由包定义重生成 `docs/packages.md`                                  |
| `blue check-paths`                 | 静态检查包名（`-bin` 等记号）是否渗入安装路径                      |
| `blue check-bindings <脚本>`         | 检查构建产物 Scheme 脚本有没有未绑定的全局引用                     |

`blue` 不可用（字节码与当前 guix 不匹配）时，旁路跑等价的 `guix ... -L modules`
命令。漏掉 load-path 会从陈旧 channel 快照解析，生成基于旧包集合的文档——diff
大面积漂移即中招，丢弃重跑，不要逐行审。

## 模块导出门禁

新建 `modules/jeans/**/<name>.scm` 后，必须把它加进 `modules/jeans.scm` 的
`%public-modules`（`define` 的第一个参数是模块符号，如 `(jeans packages databases)`）。
漏了这步，包不会被 `guix package -L modules -A` 和 `blue gen-docs` 看见，
但 `guix repl -L modules` 仍可直接 `(use-modules (jeans packages <file>))` 解析到 —
`guix lint` 在文件级沙箱里报「未知软件包」往往是 re-export 链断了，不是包本身
有错。核实顺序：先确认 `define-public` 存在，再查 `%public-modules` 有没有该模块。

## 受管文件（只能由工具改写）

- `modules/jeans/packages/rust-crates.scm` —— 只由 `blue import-crate` /
  `guix import crate --lockfile` 经 `scripts/check-updates/merge_crate_inputs.py`
  合并写入。手工编辑、或从其他 channel 复制同文件，都会让 `cargo build --offline`
  因版本不匹配失败。`config.json` 的 `skip_files` 也把它列为不检查不更新。
- `docs/packages.md` —— 由 `blue gen-docs` 从包定义生成，不手改。
  包定义新增、改名、改 `synopsis` 或 `description` 时必须同 commit 更新；
  `.git/hooks/pre-commit` 会拦住漂移。

## 仓库布局

仓库根只有 `.guix-channel`（channel 清单，声明 `(name jeans)` + `nonguix`
依赖 + `directory "modules"`），**没有** `source/` 目录或 `source/channel.lock`
文件。任何文档提到 `source/channel.lock` 都是漂移，不要为对齐文档建假的
`source/`。权威布局是 `blueprint.scm` + `.guix-channel` + `-L modules`。

`nonguix` 是 `.guix-channel` 里声明的硬依赖。`(nongnu ...)` 模块找不到时修
channel（`guix pull`），不要改包定义绕过。FSL 等限制性许可证走 nonguix `nonfree`
的判定见包命名规则（pack-guix references 的命名文件）。

## sign 与提交

- `blue gen-docs` 漂移（典型 ±1 行同名包位置迁移）直接重生成 + 审视 diff 后
  同 commit 提交，前缀 `docs:`。不 push，留给用户。
- `guix lint` 不带 `--checkers` 会跑联网 checker 且可能长挂；批量审查传显式
  离线 checker 列表（见 pack-guix SKILL.md 的验证段），网络型 finding 单独重试。
- 批量 `guix refresh` 列表含 1 个 unknown package 即整批 exit 1 零更新；
  字母版本号需核对 releases API；`/releases/latest` 404 仅意味全为 prerelease。

## 引用定位

`local-file` 在本 channel 按 **CWD** 解析相对路径（编译期源目录信息丢失），
所以 channel 自带的资源文件用
`(local-file (search-path %load-path "jeans/licenses/misans.txt"))` 定位
（font-misans 模式）。`install-file` 会保留 store item 含哈希的完整 basename；
目标文件名必须精确时改用 `copy-file`。

## Electron 包的 RPATH 与跨包去重

`electron-build-system` 默认开两个基座参数（见 `(jeans build binary)` 注释）：
`#:origin-rpath? #t` 把 RPATH 的 lib 根写成裸 `$ORIGIN`（不再写
`out/lib/<app>` 的绝对 store 路径），`#:rpath-exclude-inputs` 自动收
`native-inputs` 全部 label（外加 `patchelf`），不让构建期工具的 `/lib`
进入运行期 RPATH。目的是让**同族包**的 ELF 字节可比较：

- 去重要求 Electron 版本、fuse wire、inputs 集合与顺序三项全同，缺一即
  不可能逐字节相同（fuse 只差 RunAsNode 一个位也会变主程序）。
- 上游二进制相同的两个包，对齐 inputs 后主程序与同版本核心 `.so`/`.pak`
  会得到同一 inode：daemon 入库时自动去重，不必手工 `guix gc`。
- 代价是子目录里的 ELF 失去 lib 根搜索路径。改 RPATH 后必须对每个带
  PT_INTERP 的 ELF 重跑依赖检查；CI 的构建闸门已含这一步
  （`scripts/check-updates/tests/test_updated_packages.py` 的
  `check_elf_dependencies`），手工核对时清空环境再跑一遍：

  ```sh
  env -i /gnu/store/*-glibc-*/lib/ld-linux-x86-64.so.2 --list <elf> | grep 'not found'
  ```

  带 wrapper 的 `LD_LIBRARY_PATH` 跑这个检查会漏掉 env 被过滤的子进程
  场景（Chromium utilityProcess 只认 RUNPATH）。

## 源码包留存四准则（详见 AGENTS.md）

本机无专用构建机、CI 只验证不发布 substitutes，源码编译成本由用户笔记本承担。
新增或评审源码包（非 `-bin`）逐条核对 AGENTS.md 的四条准则；无预编译资产但确需
使用的软件在包前注释里写清「为什么必须是源码」。本处不复述准则本体。

## 历史个案

事故复盘与一次性实证归档在 `docs/history/`，不进 skill：
`2026-11-12-channel-audit.md`（全通道对照审查）、
`git-fetch-sandbox-fix-journey.md`（CI 沙箱修复全程）、
`ghostel-ghostty-zig-version-chain.md`（zig 连锁依赖）、
`auto-update-ci-failures.md`（早期 CI 故障记录）。
