# AGENTS.md — jeans Guix Channel

个人 [Guix channel](https://github.com/ShineBreaker/jeans)（Just Enough AI-geNerated Slops），用 AI 辅助打包前沿软件和闭源软件。包定义在 `modules/`（由 `.guix-channel` 声明），硬依赖 [nonguix](https://gitlab.com/nonguix/nonguix)——构建时必须可用。

<critical>开始任何操作前先 `git pull`，再 `git status --short`。自动更新 CI 每天 02:00 UTC 跑预编译/数据包日更轮（fast-update.yml，周一到周六），周日 02:00 UTC 跑全量轮（auto-update.yml，含从源码编译的包），两边都会抢先提交更新，不同步就是在过期的包定义上改东西。`config.json` 的 `always_update`（作者自己的项目）两轮都跑。pull 后保留工作区已有的修改。</critical>

<critical>设遥测/应用内更新 opt-out 前先读上游文档与源码：确认变量名、真值语义、作用范围和持久化行为，再决定写通用表还是包专属 wrapper；只凭通用变量表推断不算核实。细节走 `.agents/skills/pack-guix/SKILL.md`。</critical>

## 源码包留存准则

本机没有专用构建机，CI 只验证构建不发布 substitutes，源码包的真实成本全部由用户笔记本承担。因此**从源码编译的包（非 `-bin`）只在满足下列任一条件时允许存在**，新增或评审源码包按此逐条核对；不满足的源码包应删除、改用上游预编译（`-bin`）或放弃该软件：

1. **追新需求**：上游发版很慢或只发滚动构建，但我们需要跟踪更新的提交线（典型为 `-next` 包）。保留与否仍要看安装端是否真的需要追新；上游 tag 发版节奏正常的不算。
2. **自属/自 fork**：软件是本人项目或本人 fork（`ShineBreaker/*`、`nosDshell/*` 等），没有其他可信分发渠道。
3. **小而快**：源码规模小、编译代价低（纯脚本安装、elisp byte-compile、小型 Go/C 工具），重编译一个 vendored Rust workspace、zig 依赖群、SBCL 全系统、CMake superbuild 一律不算。
4. **产物更小**：我们自己构建的安装体积明显小于上游预编译（典型反例是打包后反而要维护巨型预编译运行时的情况；Electron/bun 单文件自解包类天然不满足）。

无预编译资产但确需使用的软件（内核模块、无 release 的小工具）不受上述约束，但在包前注释里写清「为什么必须是源码」。评审或清理源码包时逐包对照四条并记录依据。

## 按分支读，不要预先全读

- **写或改任何 `.scm`**（包定义、服务定义、build-system）→ `CODING_STANDARDS.md`：文件头、`description` 边界、许可证导入、build-system 选型、模块导出门禁、只能由工具改写的文件。
- **新增、修改或评审一个包定义**，或动取源、解包、wrapper、lint、运行时验证 → `.agents/skills/pack-guix/SKILL.md` 走它的 runbook；通用坑按主题查 pack-guix 的 `references/`；本仓库特有的命令与受管文件见 `docs/channel-ops.md`。命名（`-bin` 决策）、input label 规范、properties 写法都在那里，本文不重复。
- **版本、hash、自动更新、CI**——"这个包为什么不动""它现在该是哪个版本""updater 报错"、或要改 `scripts/check-updates/` 与 `.github/workflows/auto-update.yml` → `.agents/skills/auto-update/SKILL.md`。

## Skill 维护准则

本仓库的 skill 必须**脱离本仓库独立可用**，并遵循渐进式披露：

- **普适性**：skill 内不写本仓库专有事实——任务运行器命令（`blue ...`）、仓库路径（`modules/jeans...`、`scripts/check-updates/...`）、CI 文件名、本仓脚本/配置键名、具体包名实证。本仓特有内容放 `docs/channel-ops.md`（仓库层）或 `CODING_STANDARDS.md`（写法护栏），skill 用泛指（「仓库规范」「`<channel>`」）引用。
- **渐进式披露**：`SKILL.md` 只放通用流程与按需路由，≤200 行；`references/` 一个主题一个文件，单文件 ≤300 行，超限按主题拆分并在 `SKILL.md` 的 References 段登记路由。SKILL.md 正文不堆主题细节，细节进 references。
- **历史个案**：事故复盘、一次性审查实证归档到 `docs/history/`，不进 skill；可复用的结论提炼进对应主题文件，流水账细节不保留。
- **新增条目门槛**：主题文件只增可执行结论；带包名/日期/issue 号的单条实证先判断是普适规则还是个案——个案进 `docs/history/`，普适规则去掉专名后写入对应主题文件。

## 命令

任务运行器是 [BLUE](https://codeberg.org/lapislazuli/blue)，定义在 `blueprint.scm`；`blue help` 列出命令，`blue help <命令>` 看单条细节。旧文档与旧会话里的 `maak` 命令已不存在，`blue` 是 drop-in 替代。以下均在仓库根目录执行。

| 命令                                 | 作用                                                               |
| ------------------------------------ | ------------------------------------------------------------------ |
| `blue build <包名>...`               | 构建一个或多个包，等价于 `guix build --load-path=./modules <包名>` |
| `blue upgrade`                       | 跑兜底 updater（Python 一层，不含主力 `guix refresh`）             |
| `blue import-crate <crate名>[@版本]` | 从 crates.io 导入 Rust crate 源码，写入 `rust-crates.scm`          |
| `blue gen-docs`                      | 由包定义重生成 `docs/packages.md`                                  |
| `blue check-paths`                   | 静态检查包名（`-bin` 等记号）是否渗入安装路径                      |
| `blue check-bindings <脚本>`         | 检查构建产物 Scheme 脚本有没有未绑定的全局引用                     |

包定义新增、改名、改 `synopsis` 或 `description` 时，`docs/packages.md` 必须同 commit 更新：`blue gen-docs` 重生成，`.git/hooks/pre-commit` 会拦住漂移。

## 提交

`<type>(<scope>): <简短描述>`（Conventional Commits 通用格式见 `~/.config/git/gitmessage`），本仓库细则：

- type：`feat`（新包/新功能）、`fix`、`update`（版本/依赖升级）、`refactor`、`docs`、`chore`；旧大写前缀映射 `FIX:→fix`、`ADD:`/`FEATURE:→feat`、`UPDATE:→update`、`MIGRATE:→refactor`、`DOC:→docs`。
- scope：文件类或模块（如 `docs/packages.md`、`modules/jeans/packages/emacs-xyz.scm`）；description 祈使句、小写、无句号。
- body 只写一句话「为什么改」，不铺陈过程（全局 `commit-msg` hook 限整条消息 ≤100 字符，模板见 `~/.config/git/gitmessage`）；要引用 issue 时用 `Refs #N` / `Closes #N`。
- 多行 body 用 heredoc 走 `git commit -F`（中文标点会踩 `git commit -m` 的 shell 转义）；不加 `Generated with Crush` trailer（本仓库非 Crush 管理）；作者只有 `ShineBreaker`（本地）与 `jeans workflow bot`（CI），`git config user.{name,email}` 已配好不要动。
- 自动更新 CI 自己发 `feat(packages): auto package update YYYY-MM-DD`，`git log` 里见到这条是 CI 的改动，不是你写的。

## 签名与认证

走完整 Guix channel 认证：`.guix-authorizations` 授权主 key 与 `jeans-workflow-bot`，公钥在 `keyring` 分支；`guix pull` 和 `.git/hooks/pre-push` 都跑 `guix git authenticate`。

- introduction commit 钉在 `35d1811c26daf2c132880fe304149b1363064a79`，本仓库 `.git/config` 与 `Guix-configs/source/channel.scm` 必须一起改。**不要**退回 `1e30ccb`：其后的 `9115919`、`7791bbe` 是 GitHub 生成的 merge commit（`%G?=E`，签名只带 issuer key-id），guix 缺 key 时抛 `bytevector-u16-ref: Wrong type argument ... (expecting bytevector): 13071995811931693460`。
- GitHub 仓库只开 **Rebase merging**。squash 或 merge commit 会让 GitHub 重签，重新制造 `E` 提交。
- 新 clone 首次启用（写入 `.git/config` 并安装 pre-push 钩子）：

  ```bash
  guix git authenticate 35d1811c26daf2c132880fe304149b1363064a79 62711D5E9CCDEC6907CADBF88637132222571907 --keyring=keyring
  ```

- 提交身份：`git config user.email` 必须是签名 key 的某个 uid email，否则 GitHub 判 `bad_email`（Unverified）。当前 key 同时有 `102544159+ShineBreaker@users.noreply.github.com` 和 `xchai404@gmail.com` 两个 uid。
