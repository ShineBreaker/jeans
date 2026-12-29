---
name: auto-update
description: "Use when checking a channel package's latest upstream version, a release was missed (package never moves / CI produced no commit), deciding how a package stays current (refresh 黑名单与守卫、properties、skip/stale_watch/config.json), triaging CI failures or cron issues, or touching scripts/check-updates/ 与 .github/workflows/auto-update.yml。Not for writing package definitions — that's pack-guix."
---

# Auto-Update

应用内的自更新（electron-updater、Firefox updater、Tauri/JetBrains updater、各种 self-update）由 `../pack-guix/SKILL.md` 的「应用内自动更新默认关闭」负责关掉；本层只管频道这一侧的版本推进。

回答两个问题：**这个包现在该是哪个版本？** **改完怎么验证它下一次会被自动更新？** 结论带证据（dry-run 输出、`report.json`、真实构建退出码），不用"看起来没问题"代替验证。

完成标准：给出目标版本及其发现依据（release 资产 / tag / commit / 特殊源信号）；哈希来自 `guix download` 或 `guix hash -rx`；改过的包真实构建退出码 0；包已确认落在 refresh 覆盖范围内（默认全通道；被 `refresh_exclude` 排除时写明理由）；state 文件与提交状态说清；确实无法自动更新的包说明了原因落点。

## 两层

**refresh 主力**：GitHub release 包（靠 `upstream-name` 匹配资产文件名前缀）与 git-fetch 有 tag 包，由 `guix refresh` 改写 version + base32。properties 怎么写见 `../pack-guix/references/refresh-properties.md`——不在此复述。

**Python 兜底**：非 GitHub 源（zcode 的 z.ai CDN、amber-pm 的 gitee、font-misans 的 ETag）、refresh 报 `no updater` 的边缘 case（reasonix-studio-bin、cua-driver-bin）、以及 stale 监控。逐包处理器与通用逻辑见 `references/updater-internals.md`；`config.json` 每个键的语义写在它自己的 `notes` 字段里。

## 更新节奏（2026-12-06 起）：日更快速轮 / 周日全量轮

两条流水线按「这个包要不要编译」分工：

| 流水线 | 触发 | 范围 | 验证 |
| --- | --- | --- | --- |
| `fast-update.yml`（日更） | 周一～周六 02:00 UTC | prebuilt + `always_update`（纯 Python，**不装 Guix**） | hash 强校验 + fast_validate 解包冒烟 / asar 锚点预检 / Electron 入口预检 |
| `auto-update.yml`（周检） | 周日 02:00 UTC | `all`（全通道） | `guix refresh` + `guix build` + ld.so NEEDED 全量闸门 |
| 手动触发 | dispatch | 可指定包/scope | 同所在流水线 |

日更流水线为什么能纯 Python：预编译包的更新链（查 release、下载算 base32、改写 version/base32）全部由 `update_versions.py` + `common/hashing.py` 的纯 Python NAR 序列化实现，guix 只在构建闸门里需要。它用四道轻量验证替代构建闸门：hash 校验（与 fixed-output 同强度）+ `fast_validate.py` 解包冒烟（防上游改打包格式/砍资产）+ asar 锚点预检（防上游改主进程 JS 的路径写法，见下）+ Electron 入口预检（防上游改主程序文件名，见下）。**跑不了的验证**（patchelf 后 RUNPATH 解析、上游 NEEDED 漂移）由周日全量轮兜底：日更轮把每个更新记进 `scripts/check-updates/fast-ledger.json`（台账），周检的构建测试合并台账逐包 `guix build`，验证后清空台账随提交入库。特殊源处理器实际下载的 URL 由 `scan_package` 跟踪回填到 change 的 artifact_url，否则制品验证会以「无缓存制品」静默跳过。

asar 锚点预检（2026-12-09 加）：`modules/jeans/build/asar-guix-paths.py` 在构建期改写 app.asar 主进程 JS 的写死路径，锚点表锁的是压缩后的 JS 片段——上游改一下写法就全部落空，`guix build` 死在 patch-guix-bin-paths 阶段，而 hash 与解包对这类破坏完全隐身（cindy-cn-bin 0.1.168 实证：周检前有 4–5 天盲窗）。判定它不需要 Guix：脚本带 `--check <app-id> <app.asar>`（只数锚点、不写盘）与 `--packages`（包名 → app-id）。`fast_validate.py` 在解包后用 `--packages` 查表，命中就预检，锚点落空算硬失败、不落盘并开 issue。**新增 SPECS 条目时必须同步登记 `PACKAGES`**，漏登记的包在日更预检里静默跳过（`test_asar_anchor_policy.py` 有覆盖断言）。

Electron 入口预检（2026-12-19 加）：`fast_validate.py` 从包定义文本提取 `#:program` 与 `install-bin` symlink 源路径 basename（没有该 symlink 时退回 `#:program`），要求在解包树中存在同名主程序；入口改名算硬失败、不落盘。新增 Electron 包必须能被该解析器覆盖（`test_fast_validate.py` 有对仓库全部 Electron 定义的覆盖断言）。

scope 双口径：

- **周检**（有 Guix）：`package-scope.scm` 求值探针 → `package_scope.py` 分类，结果同时写 `/tmp/scoped-packages.txt`（本轮用）与 `scripts/check-updates/package-scopes.json`（**入库**，日更轮的数据源）。
- **日更**（无 Guix）：`fast_scope.py` 读入库的 `package-scopes.json` + `config.json` 的 `always_update`/`prebuilt_packages` + `-bin` 命名启发式。持久化分类为 source 的包**硬性排除**（cargo/zig/emacs 在日更轮没有构建闸门，绝不能让它们裸奔进通道）；不在分类文件里的新包，名字带 `-bin` 当日即可进日更，其余等周日探针分类后再跟进。`skip_packages`（冻结名单）最后剔除——`update_versions.py` 把 `--only` 当人工点名会绕过 skip。

并行化（2026-12-06）：`update_versions.py --jobs 8`（扫描网络并发，落盘仍串行单写）、`refresh_all.py --jobs 8`（plan 只读均匀分组并行，apply 按定义文件分组防并发写冲突）。单元测试合并为一步 `run_unit_tests.sh`（xargs -P8）。`guix pull` 条件化：快照 marker（`/var/guix/.jeans-last-pull`）21 天内拉过就跳过——它是 Install Guix 步骤的绝大部分开销，而验证对 guix 本体新旧不敏感。

链路（周检）：`package-scope.scm` → `package_scope.py` → refresh 侧 `--packages`、Python 侧 `--only`。`--report` 写每个包的 scope 与 build-system，排查分类问题时直接看它。

两处例外，都在 `config.json`，**不要改脚本里的构建系统表**：

- `prebuilt_packages`：用编译型 build-system 但产物是预编译件或纯数据（`github-copilot` 是 .deb 解包，`amber-pm`/`winapps` 是上游脚本，主题/udev 规则是数据）。放进常规轮。
- `always_update`：本通道作者自己的项目（源码指向 `github.com/ShineBreaker/*`）。它们**两轮都跑**，等于每次计划任务都跟最新，不受源码轮周节奏影响。新增自己的项目时在这里加一行；找候选 `grep -rn 'github.com/ShineBreaker' modules/jeans/packages/*.scm`。

失效方向与判据：

- 分类靠 `package-scope.scm` 的求值结果，**不是**包名或文本里的 `build-system` 字段——`inherit`、`hidden-package`、`package/inherit` 都会让文本不可信。
- 枚举靠 `GUIX_PACKAGE_PATH`，不是 `-L`（见上面的命令块）。判断枚举是否读到了工作区，看探针 stderr 的 `working-tree module dirs:` 那行。
- probe 覆盖率低于 90% 时 `package_scope.py` 直接退出 2（模块加载失败、`-L` 写错会让全部包被当成源码包）。CI 里还有一层：枚举结果少于 100 个包就 fail。
- 空 scope 也会退出 2。`update_versions.py --only` 收空串会退化成「不过滤」，那是全通道重跑——这正是空列表必须变成硬失败的原因。
- 枚举用 `guix repl` + `package-scope.scm`，不用 `guix package -A` + awk：`-A` 按包名去重，通道里与 Guix 同名的包（如 `python-pywayland`）不会出现在它的输出里。
- 包「完全不更新」时先查它落在哪一轮：`package_scope.py --report` 的 `packages[].scope`，再查 `skip_packages`/`refresh_exclude`（那两处优先于 scope）。
- 给 Python 兜底的是**第二份**名单（`--out-python`）：`update_versions.py` 把 `--only` 里的包名当人工显式点名，会绕过 `skip_packages` 把冻结包重新拉起来，所以那份要再剔除冻结包；refresh 侧仍用全量 scope 列表（冻结包的 refresh 覆盖由 `refresh_exclude` 负责）。

本地复现分类（不需要网络）：

```bash
GUIX_PACKAGE_PATH="$PWD/modules" \
  guix repl -L modules -L /tmp/nonguix \
  -- scripts/check-updates/package-scope.scm > /tmp/bs.tsv 2> /tmp/bs.err
head -1 /tmp/bs.err            # working-tree module dirs: …（none = 没读到工作区）
cut -f1 /tmp/bs.tsv | sort -u > /tmp/pkgs.txt
python3 scripts/check-updates/package_scope.py --packages /tmp/pkgs.txt \
  --buildsystems /tmp/bs.tsv --scope source \
  --out /tmp/src.txt --out-python /tmp/src-python.txt --report /tmp/scope.json
```

`GUIX_PACKAGE_PATH` 不能省：`guix repl -L` 只改 `%load-path`，而 `fold-packages` 扫的是 `%package-module-path`（= `GUIX_PACKAGE_PATH` + 当前 profile 的频道）。漏了它，CI 上枚举到 0 个包（2026-12-03 首跑就是这样挂的，被「少于 100 个包」的闸门拦住），本地则会静默枚举 profile 里那份旧 jeans checkout——名字齐、版本旧，看起来一切正常。探针把实际读到的模块目录打到 stderr 第一行，`none` 就说明没读到工作区。

`scripts/check-updates/tests/test_package_scope.py` 是这套规则的回归测试（CI 每轮先跑）。

## 黑名单 + 守卫（2026-11-28 起，取代原 REFRESH_PACKAGES 白名单）

CI 现在对**全通道每个包**跑 `guix refresh`——默认全收，只有 `config.json` 的 `refresh_exclude`（`包名 -> 理由`，每条必填）才跳过。换掉白名单的理由是失效方向：白名单漏登记新包时**不报错**，那个包从此静默不再更新；黑名单最坏也只是多跑几个本来就没有 updater 的包。

两段式，安全靠守卫：

1. `scripts/check-updates/refresh_all.py --plan` 先跑**不带 `-u`** 的 dry-run（`guix refresh` 默认只报告不改写），解析 `would be upgraded from OLD to NEW`，过守卫：
   - **G1** 新版本不以数字开头（兄弟组件 tag、`upstream/1.1.1` 被误读成版本）
   - **G2** 旧版是正式版、新版带 pre-release 标记（`rc`/`alpha`/`beta`/`pre`/`nightly`/`dev`/`unstable`…）
   - **G3** 数字段降级，或数字段缩成旧版前缀（`1.24.3b` → `1.24b`）
   - **G4** 版本没变
   - **G5** 旧版本号同时是包定义块里其它文本的子串——`guix refresh -u` 的
     `replace-atom` 是整段纯文本子串替换，`25` → `26` 会顺手把 `sha256`
     改成 `sha266`，写盘直接破坏整个模块；这类包不写盘，退回 Python 兜底
     updater（它只做 `(version ...)`/`(base32 ...)` 的精确字段替换）

   只有放行的包写进 `/tmp/refresh-accepted.txt`，判定明细进 `/tmp/refresh-plan.json`。
2. `--apply` 只对那份名单跑 `guix refresh -u`，随后照旧逐个 `guix build` 过构建闸门。

分块与重试在脚本里：一次调用覆盖 100+ 包时，任意一个上游 TLS 抖动都会抛 `gnutls-error` 打断整轮（2026-11-28 本机实测死在 zellij-bin），所以按 `--chunk`（默认 8）分批，块失败先重试整块、再逐包重跑，彻底失败的包记进报告交给 Python 兜底。另有 `--timeout`（单次调用，默认 300s）与 `--deadline`（整轮墙钟，默认 2400s）：某个上游卡住时（conda-forge 的 `ghostty-bin` 实测 60s 不返回）只损失一个包，不会把整个 CI 拖死。

日常结论：

- **新包什么都不用登记**，properties 写对就自动进 refresh 覆盖。`scripts/check-updates/tests/test_refresh_all.py` 是黑名单/守卫的回归测试（CI 每轮先跑）。
- **要排除**：写进 `config.json` 的 `refresh_exclude` 并给理由——只写两种包：refresh 写出的版本**必然不可用**（冻结包），或 refresh **根本不识别**（CDN 清单、gitee、无 release、monorepo 命名）。
- **不要**把“refresh 会挑错版本”的包塞进黑名单——那类由 G1–G3 兜住（`eta-host-bin` 0.4.0→0.5.0-rc.15、`zen-browser-bin` 1.24.3b→1.24b 就是被守卫拦下的实测样本）。守卫漏掉的错误升级仍由构建闸门兜底。
- **包改名**：若旧名在 `refresh_exclude` 里，同步改名；其余位置（docs、properties）照旧。
- **放行了不等于写盘了**：CI 在 `Record refresh-changed packages` 之后跑
  `check_refresh_writes.py`，把 accepted 名单与真实 `git diff` 对差。版本字段
  不是字面量的包（模板实参、`(inherit ...)` 包装）会让 `guix refresh -u`
  退出 0 却零改写——这类包要么登记专用处理器（osu 系 AppImage 模板族 →
  `handlers/appimage_template.py`），要么进 `refresh_exclude` 并写理由。
  看到该步骤开的 issue，别去翻 refresh 日志：日志里没有失败。

## 本地跑 refresh

`-L` 必须是**绝对路径**。相对 load path 下 `guix refresh` 定位不到包定义，静默零改写还退出 0——2026-09-27 前的 CI 一直处在这个状态，dry-run 从不暴露它（2026-09-27 CI 实证）：

```bash
GUIX_GITHUB_TOKEN="$(gh auth token)" guix refresh -L "$PWD/modules" -L /tmp/nonguix <package>
# "已是最新" / "would be upgraded" → properties 生效
# "no updater"                → 先查 upstream-name 是否等于资产文件名前缀，
#                                再查 refresh-properties.md 的静默盲区清单
```

`GUIX_GITHUB_TOKEN` 是 guix refresh 读 GitHub API 的专属变量名，不是 `GITHUB_TOKEN`。

## 兜底脚本

```bash
blue upgrade   # = guix shell --manifest=scripts/check-updates/manifest.scm \
              #     -- python3 scripts/check-updates/update_versions.py
```

退出码：0 = 无更新，1 = 已应用更新，2 = 出错。

`report.json` 是单次运行结果，**不入库**；`font-misans-state.json` 与 `stale-state.json` 是跨轮基线，**随包改动一起入库**——不入库则 CI 每轮都从零开始。

## 清单类上游（CDN 直发，无 release）

中国区客户端常把 Linux 构建放在自家 CDN，产物名带不可推导的后缀（`WorkBuddy-linux-x64-deb-5.6.2.40046327-c7b525f3.deb`）。`guix refresh` 对这类源恒报「未能确定可用版本」，只能由 `SPECIAL_UPDATERS` 接（`workbuddy-cn` 是参照实现）。四条判断：

- **信号源优先同域**：与产物同域的静态清单（如 `.../saas/version.json` 的平台分节）比另一域名的更新接口更可靠——CDN 通才能下载，信号与产物同生共死。接口作备份，只在主信号解析失败时兜底。
- **版本号取完整文件名主体**：清单里的版本往往就是 `<semver>.<build>-<commit>`。保留 commit 后缀，URI 才能由 `version` 完整重建（无需 `extra_replacements`）；只留数字版本的包，在上游用同一数字版本重切构建时会永远等不到重钉。
- **同版本也要重钉**：上游会原地重传同名文件，version 不变而字节变了。用清单里的 sha256 与包内 base32 对比，不同就重钉 hash（`update_package_in_file` 对同版本是幂等的）。版本变低一律不钉，防 CDN 边缘回吐旧清单降级。
- **固定源站对象，不固定 CDN 边缘**：CDN 在重传窗口内可能给不同地区不同字节，固定 sha256 的包在一半地区必然 hash mismatch。改钉存储桶的全球加速端点（同一对象、各处同字节），hash 仍从实际下载现算，并用清单 sha256 交叉校验——对不上说明正在重传，宁可这轮失败也不要钉下只在一地成立的 hash。

## 闸门

`scripts/check-updates/tests/test_updated_packages.py` 合并 `report.json`（`status == "updated"`）与 `refresh-updates.json`，对并集逐个 `guix build`。闭源与预编译包同样过这道闸门，不按包名后缀跳过。构建失败时不提交更新，CI 会开 issue 记录失败包。周检在前置步骤（单测 / Guix 准备 / refresh 等）失败时也会开 issue：否则流水线未到闸门就只标红 run，fast-ledger 会静默堆积。

`guix build` 成功后还有第二道：ELF NEEDED 解析检查。预编译包的依赖清单随上游构建漂移——magpie-bin 0.1.1167 上游新增了 `libfontconfig.so.1` 直接依赖，hash 正确、构建通过，但启动即被加载器拒绝。闸门对产物里每个带 `PT_INTERP` 的 ELF 跑 `ld.so --list`：patchelf 过的二进制用自身 interpreter + RUNPATH 解析；ld-linux wrapper 包从脚本提取 store ld.so 与 `--library-path` 目录；`LD_LIBRARY_PATH` 型 env wrapper（electron/Tauri）的导出目录并入候选。直接 NEEDED 缺失（stderr `error while loading shared libraries`）与传递缺失（stdout `=> not found`）均判构建失败；无可用 ld.so 的自定位/nix-ld 包记 `skipped` 放行并在报告中留痕。此检查只覆盖静态 NEEDED——dlopen/FFI 依赖仍需真实运行验证，见 pack-guix 的 runtime verification。

## 已知风险：guix refresh 写出的 git 包 hash 不可复现

sbcl-cl-enchant 实证（2026-12-06，issue #113）：`guix refresh -u` 对 let-git 包写出的 hash（1d0b…）与
`git-fetch` 构建时要求的 hash（0a6g…）不符，构建闸门 hash mismatch。理论上
refresh 与 build 的 hash 输入应当一致（refresh 用 `file-hash*` 算 store
checkout 的 NAR，build 用同一 NAR 校验），本地实测却发现**同目录内容**下
`file-hash*`（x5rrr…）与 `guix hash -rx`（0a6g…）本身就不一致——连无害的最小
dir 都复现此分歧。现象=「guix 用户侧的 nar 序列化与 daemon/CLI 侧的 nar hash
不是同一算法」，根因在 guix 序列化实现内部，未完全定性。

处置规则：

- let-git / `with-latest-git-commit` 包被 refresh 升级后若构建闸门报 hash
  mismatch：**先手工验** `git archive <commit> | tar -x` + `guix hash -rx`
  算出真实 hash。若与包内 hash 不同而与 refresh 写入的不同，手工重钉即可，
  不要追查上游。
- 周检构建测试对每个更新过的包做 `guix build`，就是抓这类 refresh-hash
  漂移的兜底；日更轮不走 guix refresh 的 git 路径，不受此影响。

## 冻结与解冻（skip_packages / stale_watch / refresh_exclude 三处联动）

有意冻结的包同时落在三处：`skip_packages`（兜底脚本跳过）、`stale_watch`（超 stale_days 无人工更新则 CI 开提醒 issue）、`refresh_exclude`（refresh 不碰它，理由必填）。缺任何一处都会出现“另一层把它拉起来”的反复。`stale_watch` 的 `notes` 要记：障碍是什么、解除条件、解除路径。

**`stale_probe`：已是最新就不发提醒**（2026-12-06 issues #111/#112 实证）。上游没有新版时 stale 提醒是纯噪音，没有任何动作可做。`config.json` 的 `stale_probe` 按包配置上游查询（`{"type": "pypi", "project": ...}` 或 `{"type": "github-tags", "repo": ..., "tag_prefix": ...}`）；提醒前 probe 一次，上游版本与打包版本一致则静默重置周期、不发 issue；probe 失败（网络）退回发 issue，宁可误报不漏报。有 probe 的包收到提醒 = 上游真的有新版。回归测试 `tests/test_stale_probe.py`。

解冻时四处一起动（git-credential-keepassxc 2026-11-12 实证）：

1. **先确认障碍已解除**。MSRV 型障碍查 Cargo.lock 里锁定版本的 `rust_version`：`curl https://index.crates.io/<name>/<name> | grep '"vers":"<锁定版本>"'` 比 crates.io API 的 max_stable_version 可靠（API 的 rust_version 字段常为 null）。
2. **升版本 + 重钉 hash**；cargo 包还要 `guix import crate --lockfile=<新锁文件> <pkg>` → `merge_crate_inputs.py` 重做 rust-crates.scm 输入（**绝不手改**），再真构建验证。
3. `config.json`：从 `skip_packages` 与 `stale_watch` 移除；`notes` 改写成解冻事实（日期+解除依据），别留旧障碍描述误导后人。
4. `config.json` 的 `refresh_exclude`：删掉该包条目（守卫重新接管它的错误升级判定）。删除时在 commit message 或 `stale_watch` 里留一句“已解冻”，别静默删除——下次有人搜包名能看到完整历史。
5. `stale-state.json`：删掉该包条目；仍在 `stale_watch` 的包若刚人工核对过，顺手 bump `last_checked` 避免当期重开提醒 issue。

解冻后跑一次 `guix refresh -L "$PWD/modules" <pkg>` 确认「已是最新」= refresh 覆盖与 properties 接管成功；再跑一次 `python3 scripts/check-updates/refresh_all.py --plan --packages <(printf "%s\n" <pkg>) --accepted /tmp/a.txt --load-path "$PWD/modules"` 确认守卫不会误拦它，才收工。

## Hard guards

- 动版本号前先 `git pull`：CI 与本地会同时改同一个包定义。
- 哈希用 `guix download` / `guix hash -rx` 计算，不手写、不为了通过构建替换哈希。
- `modules/jeans/packages/rust-crates.scm` 由 `blue import-crate` 管理，refresh 与兜底脚本都跳过它。
- 是否自动更新看**源与 properties**，不看包名后缀。
- `stale_watch` 里的包超期未手工更新，CI 开提醒 issue 是预期行为，不是错误。

## Channel references

- 打包侧 conventions（命名、properties、input label、git-fetch 无 tag 结构）：`../pack-guix/SKILL.md` 与 `../pack-guix/references/`（按主题分文件）
- updater 内部（SPECIAL_UPDATERS 分发、通用逻辑、版本号与哈希算法）：`references/updater-internals.md`
- CI 失败判定 / issue 协议 / masked failures：`references/ci-failure-triage.md`（早期 CI 故障记录已归档至 `docs/history/auto-update-ci-failures.md`）
- 运维陷阱（rate limit、`blue upgrade` 旁路、手动 hash、refresh dry-run、症状索引）：`references/updater-operations.md`
- cron 运维（边界、working-tree 陷阱、GPG 死结、fixer prompt 模板）：`references/cron-operations.md`、`references/cron-issue-fixer-prompt-template.md`
- git-fetch 沙箱修复全程与 ghostel↔ghostty zig 连锁已归档至 `docs/history/`（不在 skill 内）
- CI 步骤与其中的环境陷阱（`/etc/gitconfig`、userns sysctl、Guix 安装快照、GPG、Codeberg 镜像）：`.github/workflows/auto-update.yml` 各 step 的注释本身就是真相源
- 配置键语义：`scripts/check-updates/config.json` 的 `notes`