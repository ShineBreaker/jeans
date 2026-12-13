---
name: pack-guix
description: "Use when creating, updating, or reviewing a Guix package definition: licensing and naming decisions, acquiring sources and computing verified hashes, wrapping precompiled binaries (.deb/AppImage/ELF), disabling telemetry and in-app auto-update, lint fixes, build and runtime verification. Not for channel CI or version-bump automation — that's the auto-update skill."
---

# Pack-Guix

把上游软件变成可审查、可复现、可验证的 Guix package。这个 skill 的目标是稳定的过程，不是只生成一段能加载的 Scheme。

本 skill 只含**通用** Guix 打包知识，不含任何具体仓库的命令、路径或包名事实。若当前仓库有自己的任务运行器、模块清单或文档生成约定，先读该仓库的规范文件，再按本流程执行。

完成标准：包名和许可证有上游证据；源码 hash 已验证；模块能加载；构建和 lint 已执行；运行时验证与包类型匹配；自动更新 properties 已设置且 `guix refresh` dry-run 确认 updater 识别；没有未解释的 lint finding。网络失败要明确记录，不能用「代码看起来没问题」代替验证。

## Runbook

### 0. Preflight

1. 先读当前仓库的规范文件，理解本地约定（文件头、`description` 边界、build-system 选型、模块导出、受管文件）。没有仓库规范文件时，按本 skill 的硬护栏执行。
2. 读 `references/refresh-properties.md` —— 新包必须根据上游情况设置 `upstream-name`/`release-tag-prefix` 等 properties，否则无法被 `guix refresh` 自动更新；读不到时用后面的 dry-run 兜底判断。
3. 创建唯一临时目录，把下载、解压、clone 和 hash 中间物都放进去：

```bash
PKG_NAME="package"
WORK_DIR="$(mktemp -d "/tmp/pack-guix-$PKG_NAME-XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT
```

4. 搜索已有定义、同名包和旧包名，选择现有分类；只有没有合适归属时才新建文件。

完成标准：知道要修改的模块、包名候选、上游仓库、release 资产和验证命令；没有把临时文件写进仓库或共享固定目录。

### 1. Naming and license decision

先看上游 LICENSE、源码仓库和 release 资产，再决定命名。不要用「有 ELF」「用了 .deb」或 Guix build system 代替许可证判断。

| 软件状态 | 直接分发 | 命名 |
| --- | --- | --- |
| MIT/GPL/Apache/MPL 等开源软件 | 预编译产物，未从源码构建 | 加 `-bin` |
| 同一软件已有源码包 | 预编译变体 | 用 `-bin` 区分 |
| 闭源软件 | 只有预编译产物 | 不加 `-bin` |
| 源码可见但 FSL 或其他非自由/限制性许可证 | 预编译产物 | 加 `-bin`，许可证标记按仓库的 nonfree 判定 |
| 从源码构建 | 源码包 | 不因构建结果含二进制而添加 `-bin` |

记录证据：许可证文件 URL、源码仓库 URL、使用的 release 资产 URL。`-bin` 是软件许可状态和本次打包来源的结论，不是文件格式的别名。

**包名是记号，不渗入路径**：记号与上游可读标识的完整判定清单见 `references/naming-and-labels.md`；写完后自查 `$out` 下是否只在 `share/doc/<package-name>/` 出现包名记号。

完成标准：`define-public` 名称、`name` 字段、文档名称、自动更新 properties 和测试命令全部一致；许可证与上游证据一致；已确认 release 资产文件名前缀（决定 `upstream-name` 的值）。

### 2. Acquire and inspect the source

根据来源选择唯一分支：

- Git tag/commit：使用 git-fetch、git-reference、git-file-name；固定 commit 并用 checkout 内容算 hash。
- 稳定源码归档：使用 url-fetch；下载后立即用 `file` 检查类型，解包前先列出归档顶层布局（有的归档没有顶层目录）。
- GitHub 自动生成的源码 tarball：优先改用 git-fetch，避免同一 tag 的归档内容漂移。
- `.deb`：`ar x` 后解压 `data.tar.*`，检查 `opt/`、`usr/bin`、desktop 文件和资源路径。
- AppImage：永远用 `7z x` 静态解压（`p7zip` 进 native-inputs），不要执行 AppImage 自身的 `--appimage-extract` —— 那需要执行构建树内的二进制，CI 上一律 Permission denied。解压产物在顶层（无 `squashfs-root/` 前缀）；产物结构、符号链接陷阱见 `references/prebuilt-binaries.md`。**解压后核对 symlink 数量**：7-Zip 会静默丢弃跨子目录的相对链接（`Dangerous link path`），丢链接的包改用 `squashfs-tools` 的 `unsquashfs -o <offset>`，同节有偏移计算方法。解压后检查所有 ELF 和 `.so`；不要把 AppImage 自带更新器带进 Guix runtime。

预编译产物至少执行：

```bash
file "$BINARY"
readelf -l "$BINARY" | grep 'interpreter' || true
patchelf --print-needed "$BINARY" || true
find "$EXTRACT_DIR" -type f \( -name '*.so*' -o -name '*.node' \) -print
```

同时搜索运行时动态加载线索：dlopen、.node、native、sidecar、Electron resources、Tauri externalBin。`readelf` 没有 NEEDED 不等于运行时没有依赖。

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

先读按需参考：`references/package-template.scm`（最小结构）、`references/test-template.sh`（单次验证）、`references/watch-test-template.sh`（持续迭代）。

遵循仓库现有风格：模块导入按类别组织；私有 helper 用 `define`；按仓库规范注册新模块（若仓库维护导出清单则必须加入）。

预编译包默认使用：

```scheme
#:tests? #f
#:validate-runpath? #f
#:strip-binaries? #f
```

inputs 使用实际包名作为 label；带子输出的 input 用 `label ,pkg "output"` alist 形式。注意必须写 reader 语法（反引号 + 逗号），不要展开写 `(quasiquote ...)`/裸 `unquote` 符号 —— 裸 `unquote` 符号不被 guile reader 展开，构建时报 `match-error: no matching pattern`：

```scheme
(inputs `(("bash-minimal" ,bash-minimal)
          ("glibc" ,glibc)
          ("gcc:lib" ,gcc "lib")))
```

变量名不一定等于包名（例如 `fontconfig` 变量的实际包名是 `fontconfig-minimal`，`openjdk17` 变量的实际包名是 `openjdk`）。build phase 的 `assoc-ref`、`this-package-input` 和 gexp 引用必须使用同一个 label；不要写不存在的 gexp 变量 `gcc:lib`。

选择运行策略：

- 静态 ELF（`patchelf --print-interpreter` 探测失败、无 `.interp` 段）：直接复制安装，不做 interpreter/RPATH 处理。
- 能安全修改 ELF：`patchelf --set-interpreter` + RPATH，遍历所有实际 ELF，不只 patch 主入口。操作顺序先 `--set-rpath` 后 `--set-interpreter`，细节见 `references/prebuilt-binaries.md`。
- 不能修改或需要保持自定位：安装到 `libexec/<pkg>`，用 Guix ld-linux wrapper，并传 `--argv0` 和 `--library-path`。
- 自定位二进制（按 `/proc/self/exe` 或自身文件名找资源、自解包；bun --compile 产物已知属于此类）：patchelf 和 wrapper 都会破坏自定位 —— 原样安装 + 系统级 nix-ld，或真名住 `libexec` + 手写 thin wrapper，见 `references/prebuilt-binaries.md`。
- wrapper 中所有路径类环境变量使用 prefix/追加语义。手写 GTK wrapper 的 `XDG_DATA_DIRS` 必须保留原值；不要设置有害的单数 `GDK_PIXBUF_MODULE_FILE`。
- shell wrapper 使用 store 中的 bash-minimal，不写宿主 `/bin/sh` 或 `/usr/bin/env`。
- Electron 包删除会触发 electron-updater 的 `resources/package-type`；Wayland 支持注入 Ozone 平台 flag 或 `ELECTRON_OZONE_PLATFORM_HINT` env，见 `references/prebuilt-binaries.md`。

**遥测默认关闭**：探上游时（源码字符串、release 资产、配置项、环境变量）找到能停掉遥测的开关，就在包里默认关闭写进定义，不等用户提要求。

- 通用变量形如 `DO_NOT_TRACK` / `DISABLE_TELEMETRY` / `OTEL_SDK_DISABLED` 等，但变量名与真值语义必须先读上游文档与源码核实，不能凭通用表推断；写成「默认关」：`export VAR="${VAR:-默认值}"`。只认配置文件的软件在包内落默认值，或只能靠用户配置时在注释里写明；关不掉的列出来交用户决定，不硬改 bundle。

**应用内自动更新默认关闭**：store 只读，自更新必然失败，还会先联网检查一遍。应用自带的 updater 一律关掉，版本由仓库自己的更新机制推进。

- Electron：删掉 `resources/package-type` 与 `app-update.yml`；环境变量型用上游确认的开关默认关闭；自带 updater 二进制删掉。只认配置或命令行的在注释里写明，不代改用户配置。每个包仍要配好 refresh properties。

完成标准：构建阶段不依赖网络更新、不写入 store 外的源码目录；wrapper、desktop 文件、资源和可写数据路径都指向正确位置；所有输入 label 可由 `guix show` 证明；上游遥测开关已关闭或已列明为何关不了；应用内 updater 已关闭。

### 5. Load, build, and lint

先做低成本检查，再做实际构建。`.scm` 加载失败时按括号症状定位：`missing field initializers` = 某个 package 提前闭合；`unexpected end of input` = 整体未闭合（详见 `references/misc.md`）：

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

`-L` 路径按当前仓库约定替换；新包文件若需注册导出清单，先补注册再跑 lint。网络型 source、home-page、github-url checker 如果被远端 HTTP/镜像故障中断，记录具体错误并单独重试；不能把网络错误写成包已通过全部 lint。常见 lint 修复配方见 `references/lint-recipes.md`。

完成标准：实际构建退出码为 0；lint 没有 package finding；所有 warning 都有解释或修复；`git diff --check` 通过。

### 6. Runtime verification

根据包类型选择真实命令：

- CLI：`guix shell -L modules <package> -- <command> --version` 或 `--help`。
- TUI：headless 下报 os error 6（无 TTY）是预期，不代表包损坏；静态验证 + 标注「TUI 未真实复现」。CLI 入口仍须真实运行。
- GUI：在真实图形会话中启动；至少检查 wrapper `bash -n`、ELF interpreter/RPATH、desktop Exec 和资源路径。
- Electron：分别记录 Wayland/X11 会话、`WAYLAND_DISPLAY`、缩放变量和 wrapper 实际参数；用 `ELECTRON_OZONE_PLATFORM_HINT=x11` 做对照实验。
- GTK/Tauri：检查 `XDG_DATA_DIRS`、`GI_TYPELIB_PATH`、`GUIX_GDK_PIXBUF_MODULE_FILES` 和 tray/native addon；不要只以「进程启动未立即退出」判定成功。
- 预编译包升级：构建成功之外，必须对产物 ELF 做加载器级 NEEDED 检查 —— `ld.so --list`（wrapper 包带上脚本声明的 `--library-path` 与 `LD_LIBRARY_PATH` 目录）或等价 `find $out | xargs ldd | grep "not found"`。直接缺失报 stderr `error while loading shared libraries`，传递缺失是 stdout 的 `=> not found` 行，两边都要看。NEEDED 随上游构建漂移，每次升级都要重查。

无法访问图形会话时完成 CLI/静态验证即可，明确写「GUI 未复现」；无法运行的测试标记为环境限制，而不是成功。

### 7. Integrate and hand off

1. 按仓库规范注册新模块（若仓库维护导出清单则必须加入）；受管生成文件由工具改写，不手改（见仓库规范）。
2. 根据包类型设置自动更新 properties（见 `references/refresh-properties.md`）：
   - **GitHub release 的 `-bin` 包**：几乎必需 `(upstream-name . "<repo-name>")`，否则 guix refresh 报 "no updater"。
   - **多 tag 系列 repo**：加 `(release-tag-prefix . "^<prefix>")`。
   - **跟踪预发布**：加 `(accept-pre-releases? . #t)`。
   - **上游无 tag 的 git-fetch 包**：用 `let`+`git-version` 结构 + `(with-latest-git-commit . #t)`。
3. 用 dry-run 验证 guix refresh 能识别新包：`GUIX_GITHUB_TOKEN="$(gh auth token)" guix refresh -L "$PWD/modules" -L /tmp/nonguix <package>`，确认输出「已是最新」或「would be upgraded」而非 "no updater"。**`-L` 必须是绝对路径** —— 相对路径下 refresh 定位不到包定义，静默零改写还退出 0。仓库若有自己的 refresh 覆盖名单/守卫，以仓库规范为准。
4. 按仓库规范更新文档索引（若仓库由包定义生成文档则同 commit 更新，不手改生成文件）。
5. 检查 `git status --short`、`git diff --check` 和所有测试输出。
6. 汇报修改、验证、网络限制和未完成项；除非用户明确要求，不执行 git commit。

完成标准：代码、文档、自动更新 properties 和模块导出彼此一致；guix refresh dry-run 确认 updater 识别；工作区没有运行中的构建进程；交接报告能区分「通过」「未测试」和「网络阻塞」。

## Hard guards

- 不交付还能自更新的包：应用内 updater（electron-updater、Firefox updater、Tauri/JetBrains updater、自带 self-update）必须关掉，版本升级由仓库自己的更新机制负责。
- 不把能关的遥测原样打包：wrapper / 环境变量 / 配置项里找得到的开关必须默认关闭，除非在定义里写明为什么不能关。设开关前先读上游文档与源码核实变量名与真值语义。
- 不把开源预编译包和闭源包统一命名；先看许可证。
- 不用固定 /tmp 路径；每次运行使用唯一 WORK_DIR。
- 不用手工 SHA256 转换替代 `guix download`/`guix hash -rx`。
- 不用现代 list + output 的表达式表示带 output 的 input；用 `` `("label" ,pkg "output") `` alist（注意 reader 语法，裸 `unquote` 符号不生效）。
- 不覆盖系统 `XDG_DATA_DIRS`，不指向包内不完整的 gdk-pixbuf loader cache。
- 不对自定位二进制（按 `/proc/self/exe` 或自身文件名定位资源；bun --compile 产物）用 patchelf 或 wrap-program；改用系统级 nix-ld，或真名住 `libexec` + 手写 thin wrapper。
- 不把无仓库实证（file:line 或 commit）的单次经验写成普遍结论；写进本 skill 的条目注明实例来源，探索性结论标注「待实证」。
- 不把网络故障、GUI 不可用或只完成 dry-run 写成构建/运行时成功。
- 不把 `-bin` 后缀带进上游可读的标识（清单见 `references/naming-and-labels.md`）；例外仅 `share/doc/<package-name>/`。

## References

按主题按需读取，不要预先全读。命名与 label：`references/naming-and-labels.md`；自动更新 properties：`references/refresh-properties.md`；Rust/cargo：`references/rust-packaging.md`；Go：`references/go-packaging.md`；CMake superbuild：`references/cmake-superbuild.md`；预编译二进制：`references/prebuilt-binaries.md`；Emacs：`references/emacs-packaging.md`；杂项（git-fetch/构建阶段/字体/服务/验证）：`references/misc.md`；lint 配方：`references/lint-recipes.md`；资源合并：`references/resource-merge.md`；通用参考：`references/guix-reference.md`；模板：`references/package-template.scm`、`references/test-template.sh`、`references/watch-test-template.sh`。
