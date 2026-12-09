---
name: pack-guix
description: "Use when creating, updating, or reviewing a Guix package in this channel: naming (-bin/-se/-next), license evidence, hashes, wrappers, precompiled binaries (.deb/AppImage/ELF/FHS), telemetry opt-out, in-app auto-update off, cargo inputs via import-crate, lint, build verification, refresh properties. Not for version-bump mechanics or CI failures — that's auto-update."
---

# Pack-Guix

把上游软件变成可审查、可复现、可验证的 Guix package。这个 skill 的目标是稳定的过程，不是只生成一段能加载的 Scheme。

完成标准：包名和许可证有上游证据；源码 hash 已验证；模块能加载；构建和 lint 已执行；运行时验证与包类型匹配；自动更新 properties（upstream-name 等）已设置且 guix refresh dry-run 确认 updater 识别；channel 文档和模块导出已同步；没有未解释的 lint finding。网络失败要明确记录，不能用“代码看起来没问题”代替验证。

## Runbook

### 0. Preflight

1. 读取仓库根目录的 CODING_STANDARDS.md 和目标分类文件，先理解本地约定（文件头、`description` 边界、build-system 选型、模块导出门禁、受管文件都在那里）。
2. 读 `references/conventions-refresh.md`——新包必须根据上游情况设置 `upstream-name`/`release-tag-prefix` 等 properties，否则无法被 guix refresh 自动更新。
3. 创建唯一临时目录，并把下载、解压、clone 和 hash 中间物都放进去：

```bash
PKG_NAME="package"
WORK_DIR="$(mktemp -d "/tmp/pack-guix-$PKG_NAME-XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT
```

4. 搜索已有定义、同名包、旧包名和 `modules/jeans.scm` 的 `%public-modules` 导出列表，选择现有分类；只有没有合适归属时才新建文件。

完成标准：知道要修改的模块、包名候选、上游仓库、release 资产和验证命令；没有把临时文件写进仓库或共享固定目录。

### 1. Naming and license decision

先看上游 LICENSE、源码仓库和 release 资产，再决定命名。不要用“有 ELF”“用了 .deb”或 Guix build system 代替许可证判断。

| 软件状态                                 | 本通道直接分发           | 命名                             |
| ---------------------------------------- | ------------------------ | -------------------------------- |
| MIT/GPL/Apache/MPL 等开源软件            | 预编译产物，未从源码构建 | 加 -bin                          |
| 同一软件已有源码包                       | 预编译变体               | 用 -bin 区分                     |
| 闭源软件                                 | 只有预编译产物           | 不加 -bin                        |
| 源码可见但 FSL 或其他非自由/限制性许可证 | 预编译产物               | 加 -bin，使用 nonguix 的 nonfree |
| 从源码构建                               | 源码包                   | 不因构建结果含二进制而添加 -bin  |

记录证据：许可证文件 URL、源码仓库 URL、使用的 release 资产 URL。-bin 是软件许可状态和本次打包来源的结论，不是文件格式的别名。

**包名是记号，不渗入路径**：记号（`-bin`、`-next`）与上游可读标识的完整判定清单见 `references/conventions-naming.md`；写完 `blue check-paths` 自查。

完成标准：define-public 名称、name 字段、docs 名称、自动更新 properties 和测试命令全部一致；许可证与上游证据一致；已确认 release 资产文件名前缀（决定 upstream-name 的值）。

### 2. Acquire and inspect the source

根据来源选择唯一分支：

- Git tag/commit：使用 git-fetch、git-reference、git-file-name；固定 commit 并用 checkout 内容算 hash。
- 稳定源码归档：使用 url-fetch；下载后立即用 file 检查类型，解包前先列出归档顶层布局（有的归档没有顶层目录）。
- GitHub 自动生成的源码 tarball：优先改用 git-fetch，避免同一 tag 的归档内容漂移。
- .deb：ar x 后解压 data.tar.*，检查 opt/、usr/bin、desktop 文件和资源路径。
- AppImage：永远用 `7z x` 静态解压（`p7zip` 进 native-inputs），不要执行
  AppImage 自身的 `--appimage-extract`——那需要执行构建树内的二进制，CI 上
  一律 Permission denied。解压产物在顶层（无 `squashfs-root/` 前缀）；产物
  结构、install-plan 符号链接陷阱与参照包见 conventions-prebuilt.md「AppImage
  包」。**解压后核对 symlink 数量**：7-Zip 会静默丢弃跨子目录的相对链接
  （`Dangerous link path`），丢链接的包改用 `squashfs-tools` 的 `unsquashfs
  -o <offset>`，同节有偏移计算与参照实现。解压后检查所有 ELF 和 .so；不要把
  AppImage 自带更新器带进 Guix runtime。

预编译产物至少执行：

```bash
file "$BINARY"
readelf -l "$BINARY" | rg 'interpreter' || true
patchelf --print-needed "$BINARY" || true
find "$EXTRACT_DIR" -type f \( -name '*.so*' -o -name '*.node' \) -print
```

同时搜索运行时动态加载线索：dlopen、.node、native、sidecar、Electron resources、Tauri externalBin。readelf 没有 NEEDED 不等于运行时没有依赖。

完成标准：已列出入口文件、资源/sidecar 位置、ELF interpreter、NEEDED 库、动态 addon 和用户可写数据目录。

### 3. Compute and verify hashes

不要手写或猜 hash。使用 Guix 工具：

```bash
# url-fetch：直接对最终下载文件/URL 计算 Guix base32 hash
guix download "$URL"

# git-fetch：对固定 checkout 的递归内容计算 hash
guix hash -rx "$WORK_DIR/src"
```

如果上游同版本资产发生 hash mismatch，先确认 URL、版本和实际内容，再重新计算；不要为了通过构建盲目替换 hash。保留 placeholder hash 的 git 包必须在提交前完成一次真实构建。

完成标准：origin 的 hash 来自当前 URL 或固定 checkout；无 placeholder、旧版本 hash 或未经解释的 mismatch。

### 4. Write the package definition

先读按需参考：

- references/package-template.scm：最小的源码、归档 binary、raw ELF/wrapper 结构。
- references/test-template.sh：单次验证脚本。
- references/watch-test-template.sh：需要持续迭代时才使用。

遵循仓库现有风格：模块导入按类别组织；私有 helper 用 define；新模块必须加入 modules/jeans.scm 的 %public-modules。

预编译包默认使用：

```scheme
#:tests? #f
#:validate-runpath? #f
#:strip-binaries? #f
```

inputs 使用实际包名作为 label；带子输出的 input 用 `label ,pkg "output"` alist 形式。注意必须写 reader 语法（反引号 + 逗号），不要展开写 `(quasiquote ...)`/裸 `unquote` 符号——裸 `unquote` 符号不被 guile reader 展开，构建时报 `match-error: no matching pattern`（cua-driver-bin 实证）：

```scheme
(inputs `(("bash-minimal" ,bash-minimal)
          ("glibc" ,glibc)
          ("gcc:lib" ,gcc "lib")))
```

fontconfig 变量的实际包名是 fontconfig-minimal，openjdk17 变量的实际包名是 openjdk。build phase 的 assoc-ref、this-package-input 和 gexp 引用必须使用同一个 label；不要写不存在的 gexp 变量 gcc:lib。

选择运行策略：

- 静态 ELF（`patchelf --print-interpreter` 探测失败、无 .interp 段）：直接复制安装，不做 interpreter/RPATH 处理。
- 能安全修改 ELF：patchelf --set-interpreter + RPATH，遍历所有实际 ELF，不只 patch 主入口。
- 不能修改或需要保持自定位：安装到 libexec/<pkg>，用 Guix ld-linux wrapper，并传 --argv0 和 --library-path。
- 自定位二进制（按 /proc/self/exe 或自身文件名找资源、自解包；bun --compile 产物已知属于此类）：patchelf 和 wrapper 都会破坏自定位——原样安装 + 系统级 nix-ld，或真名住 libexec + 手写 thin wrapper，见 conventions-prebuilt.md「自定位二进制」。
- wrapper 中所有路径类环境变量使用 prefix/追加语义。手写 GTK wrapper 的 XDG_DATA_DIRS 必须保留原值；不要设置有害的单数 GDK_PIXBUF_MODULE_FILE。
- shell wrapper 使用 store 中的 bash-minimal，不写宿主 /bin/sh 或 /usr/bin/env。
- Electron 包删除会触发 electron-updater 的 resources/package-type；Wayland 支持复用 agent.scm 的 prefer-electron-wayland-phase（注入 flag）或 prefer-electron-wayland-hint-phase（argv 解析严格的上游只认 ELECTRON_OZONE_PLATFORM_HINT env），见 conventions-prebuilt.md「Electron 包的 Wayland/Ozone 参数」。

**遥测默认关闭**：探上游时（源码字符串、release 资产、配置项、环境变量）找到能停掉遥测的开关，就在包里默认关闭写进定义，不等用户提要求。

- 变量表只有一个：`(jeans telemetry)` 的 `%telemetry-off-variables`（`DO_NOT_TRACK` / `DISABLE_TELEMETRY` / `OTEL_SDK_DISABLED` 等）。`jeans-binary` 与 `jeans-electron` 的 `telemetry-opt-out` phase 已自动注入到 `bin/` 下每个 shell wrapper，预编译包无需声明；`#:telemetry-opt-out? #f` 是例外，必须写明理由。
- 不用这两个 build-system 的包（gnu-build-system 手写 wrapper、wrap-program 产物）用同一个 `telemetry-off-shell-snippet` 拼进 wrapper，不另写一张表。
- 写成「默认关」而不是硬禁：`export VAR="${VAR:-默认值}"`，用户显式设置能覆盖。
- 只认配置文件的软件在包内落默认值（Firefox 系写 `distribution/policies.json` 的企业策略），或只能靠用户配置（如 zed 系 settings.json、fresh-editor 的 `--no-upgrade-check`）时在包定义注释与交接汇报里写明。
- 关不掉的（DSN/端点写死在二进制或 app.asar、只有服务端开关、改 bundle 会触发 asar 完整性校验）不硬改，列出来交用户决定。

**应用内自动更新默认关闭**：打包的软件统一由本仓库的 auto-update CI 推进版本（`scripts/check-updates/` 与 `.github/workflows/auto-update.yml`，见 `../auto-update/SKILL.md`），应用自带的 updater 一律关掉——store 只读，自更新必然失败，还会先联网检查一遍。

- Electron：`electron-build-system` 的 `#:disable-updater?`（默认 #t）删掉 `resources/package-type` 与 `app-update.yml`，electron-updater 随即退回 AppImageUpdater，无 `$APPIMAGE` 时惰性。自定义 `#:phases` 的包从 `(@ (jeans build electron) %standard-phases)` 出发，别自己重写阶段表，否则这两个 phase 一起丢。
- 环境变量型（Claude Code 系 `DISABLE_AUTOUPDATER`、`DISABLE_UPDATES`，npm 生态 `NO_UPDATE_NOTIFIER`）：`jeans-binary`/`jeans-electron` 的 `auto-update-opt-out` phase 已默认注入，预编译包无需声明；`#:auto-update-opt-out? #f` 是例外。
- 自带 updater 二进制的（Firefox 系 `updater` + `updater.ini`、Tauri updater、JetBrains updater）在包内删掉，能用官方策略键关掉检查的一并加上（zen 的 `DisableAppUpdate`）。
- 只认配置或命令行的（fresh-editor 的 `--no-upgrade-check`、zed/wu 的 `auto_update` 设置）在包定义注释与交接汇报里写明，不代改用户配置。
- 关的是应用内更新，不是本仓库的自动更新：每个包仍要配好 refresh properties，`guix refresh` dry-run 必须认得出它。

完成标准：构建阶段不依赖网络更新、不写入 store 外的源码目录；wrapper、desktop 文件、资源和可写数据路径都指向正确位置；所有输入 label 可由 guix show 证明；上游遥测开关已关闭或已列明为何关不了；应用内 updater 已关闭、版本交给本仓库 auto-update CI。

### 5. Load, build, and lint

先做低成本检查，再做实际构建。`.scm` 加载失败时按括号症状定位：`missing field initializers` = 某个 package 提前闭合；`unexpected end of input` = 整体未闭合（详见 conventions-misc.md「括号失衡的两类症状」）：

```bash
guix package -L modules -A >/dev/null
guix build -L modules <package-name> --dry-run
guix build -L modules <package-name>

guix lint -L modules \
  --checkers=name,tests-true,description,inputs-should-be-native,\
inputs-should-not-be-input,inputs-should-be-minimal,input-labels,\
wrapper-inputs,license,optional-tests,misplaced-flags,\
profile-collisions,patch-file-names,patch-headers,formatting,\
synopsis,gnu-description <package-name>
```

网络型 source、home-page、github-url checker 如果被远端 HTTP/镜像故障中断，记录具体错误并单独重试；不能把网络错误写成包已通过全部 lint。

路径命名顺手验证：`blue check-paths` 静态扫描包名是否渗入安装路径；构建后 `find $out -name '*-bin*'` 只应命中 `share/doc/`。

完成标准：实际构建退出码为 0；lint 没有 package finding；所有 warning 都有解释或修复；git diff --check 通过。

### 6. Runtime verification

根据包类型选择真实命令：

- CLI：guix shell -L modules <package> -- <command> --version 或 --help。
- TUI：headless 下报 os error 6（无 TTY，ai-usagebar-tui 实测复现）是预期，不代表包损坏；静态验证 + 标注"TUI 未真实复现"。CLI 入口仍须真实运行。
- GUI：在真实图形会话中启动；至少检查 wrapper bash -n、ELF interpreter/RPATH、desktop Exec 和资源路径。
- Electron：分别记录 Wayland/X11 会话、WAYLAND_DISPLAY、缩放变量和 wrapper 实际参数；用 ELECTRON_OZONE_PLATFORM_HINT=x11 做对照实验。
- GTK/Tauri：检查 XDG_DATA_DIRS、GI_TYPELIB_PATH、GUIX_GDK_PIXBUF_MODULE_FILES 和 tray/native addon；不要只以“进程启动未立即退出”判定成功。
- 预编译包升级：构建成功之外，必须对产物 ELF 做加载器级 NEEDED 检查——`ld.so --list`（wrapper 包带上脚本声明的 `--library-path` 与 `LD_LIBRARY_PATH` 目录）或等价 `find $out | xargs ldd | grep "not found"`。直接缺失报 stderr `error while loading shared libraries`，传递缺失是 stdout 的 `=> not found` 行，两边都要看。NEEDED 随上游构建漂移（magpie-bin 0.1.1167 新增 `libfontconfig.so.1`），每次升级都要重查；自动更新构建闸门已对更新包强制执行此项。

如果无法访问图形会话，完成 CLI/静态验证即可，但要明确写出“GUI 未复现”，不要宣称已经证明用户报告的根因。

完成标准：每个已宣称支持的入口都有对应证据；无法运行的测试标记为环境限制，而不是成功。

### 7. Integrate and hand off

1. 新包文件加入 modules/jeans.scm；不要手动编辑 rust-crates.scm。
2. 根据包类型设置自动更新 properties（见 conventions-refresh.md「自动更新 properties」）：
   - **GitHub release 的 `-bin` 包**：几乎必需 `(upstream-name . "<repo-name>")`，否则 guix refresh 报 "no updater"。
   - **多 tag 系列 repo**：加 `(release-tag-prefix . "^<prefix>")`。
   - **跟踪预发布**：加 `(accept-pre-releases? . #t)`。
   - **上游无 tag 的 git-fetch 包**：用 `let`+`git-version` 结构 + `(with-latest-git-commit . #t)`。
   - 仅 guix refresh 力不能及的包（非 GitHub 源、npm scoped tag 等）才在 config.json 配 tag_prefix。
3. 用 dry-run 验证 guix refresh 能识别新包：`GUIX_GITHUB_TOKEN="$(gh auth token)" guix refresh -L "$PWD/modules" -L /tmp/nonguix <package>`，确认输出"已是最新"或"would be upgraded"而非"no updater"。**`-L` 必须是绝对路径**——相对路径下 refresh 定位不到包定义，静默零改写还退出 0。
   properties 写对了就够了：CI 的 refresh 步骤从 2026-11-28 起是**全通道黑名单**（`config.json` 的 `refresh_exclude` 才跳过），新包无需登记；写错方向时先跑 `scripts/check-updates/refresh_all.py --plan` 看守卫是否拦下（见 `../auto-update/SKILL.md`「黑名单 + 守卫」）。
4. 运行 blue gen-docs 更新 docs/packages.md，确认旧名、别名和 docs 没有漂移。
5. 检查 git status --short、git diff --check 和所有测试输出。
6. 汇报修改、验证、网络限制和未完成项；除非用户明确要求，不执行 git commit。

完成标准：代码、文档、自动更新 properties 和模块导出彼此一致；guix refresh dry-run 确认 updater 识别；工作区没有运行中的构建进程；交接报告能区分“通过”“未测试”和“网络阻塞”。

## Hard guards

- 不交付还能自更新的包：应用内 updater（electron-updater、Firefox updater、Tauri/JetBrains updater、自带 self-update）必须关掉，版本升级由本仓库 auto-update CI 负责。
- 不把能关的遥测原样打包：wrapper / 环境变量 / 配置项里找得到的开关必须默认关闭，除非在定义里写明为什么不能关。
- 不把开源预编译包和闭源包统一命名；先看许可证。
- 不用固定 /tmp 路径；每次运行使用唯一 WORK_DIR。
- 不用手工 SHA256 转换替代 guix download/guix hash -rx。
- 不用现代 list + output 的表达式表示带 output 的 input；用 `` `("label" ,pkg "output") `` alist（注意 reader 语法，裸 `unquote` 符号不生效）。
- 不覆盖系统 XDG_DATA_DIRS，不指向包内不完整的 gdk-pixbuf loader cache。
- 不对自定位二进制（按 /proc/self/exe 或自身文件名定位资源；bun --compile 产物）用 patchelf 或 wrap-program；改用系统级 nix-ld，或真名住 libexec + 手写 thin wrapper。
- 不把无仓库实证（file:line 或 commit）的单次经验写成普遍结论；写进本 skill 的条目注明实例来源，探索性结论标注"待实证"。
- 不把网络故障、GUI 不可用或只完成 dry-run 写成构建/运行时成功。
- 不把 `-bin` 后缀带进上游可读的标识（清单见 `references/conventions-naming.md`）；例外仅 `share/doc/<package-name>/`。
- 不提交缺少 `upstream-name` 的 GitHub release `-bin` 包；否则 guix refresh 会报 "no updater" 且包永远收不到自动更新。交付前必须用 `guix refresh` dry-run 确认 updater 识别。

## Channel references

- 仓库级 Scheme 规则（文件头、`description` 边界、build-system 选型、模块导出门禁、受管文件）：../../../CODING_STANDARDS.md
- 仓库约定与命令入口：../../../AGENTS.md
- 通道约定按主题分文件（原 jeans-conventions.md 已拆分）：
  - 命名与 input label（`-bin`/`-se`/`-next` 决策、label 陷阱）：references/conventions-naming.md
  - 自动更新 properties（upstream-name、预发布、兜底盲区）：references/conventions-refresh.md
  - Rust/cargo 双文件与 merge 脚本：references/conventions-rust.md、references/rust-packaging-patterns.md
  - Go 包（禁 vendor 捷径）：references/conventions-go.md
  - CMake superbuild / vendored 依赖栈：references/conventions-cmake-superbuild.md
  - 预编译二进制（AppImage/.deb/Electron/Tauri/patchelf/dlopen/systemd 单元）：references/conventions-prebuilt.md
  - Emacs 包：references/conventions-emacs.md
  - trivial / git-fetch 定 commit / 构建阶段 / 字体 / 服务 / 运行时验证：references/conventions-misc.md
  - 2026-11-12 全通道审查实证：references/conventions-audit-20261112.md
- lint 修复配方与 auto-fix 模板：references/lint-recipes.md
- langpack / theme 资源合并模式：references/langpack-resource-merge-pattern.md
- 通用 Guix 打包参考（包结构、构建系统、输入类型、阶段修改、最佳实践）：references/guix-reference.md
- 自动更新层（refresh 黑名单与守卫、Python 兜底、CI、state 文件）：../auto-update/SKILL.md
- Guix package templates：references/package-template.scm
- Single-run test：references/test-template.sh
- Watch test：references/watch-test-template.sh
