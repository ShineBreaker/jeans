<!-- SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com> -->
<!-- SPDX-License-Identifier: GPL-3.0-only -->

# CI 提速基线与改造记录（2026-12-06）

本文档记录自动更新 CI 的提速改造：基线怎么测、改了什么、改造前后对照。
结论优先；测量细节在 `scripts/check-updates/ci-baseline.json`（冻结的机器
可读基线）与各 run 的 jobs 元数据里。

## 基线（改造前，近 10 轮）

由 `python3 scripts/check-updates/measure_ci.py --baseline` 从 GitHub
Actions jobs 元数据冻结（2026-12-05）：

| 指标 | 值 |
| --- | --- |
| 总时长均值（10 轮混合） | **45.8 分钟** |
| 快照命中轮均值（n=2） | 15.9 分钟 |
| 快照未命中轮均值（n=7） | 61.0 分钟 |

逐步骤均值（混合轮）：

| 步骤 | 均值 | 峰值 |
| --- | --- | --- |
| Build test updated packages | 892s | 2647s |
| Install Guix | 784s | 1417s |
| Run guix refresh | 346s | 955s |
| Restore Guix installation snapshot | 193s | 475s |
| Run auto-update script | 142s | 267s |
| Recover successful updates | 123s | 261s |
| Plan guix refresh | 112s | 188s |
| Snapshot + Save snapshot | 160s | 680s |

注意命中/未命中轮必须分开看：未命中轮多付一次 `guix pull` 全价
（20+ 分钟），混合平均同时低估两者。旧节奏（2026-12-05 前）每周 4 轮
（周二/四/六 prebuilt + 周日 source），一周内仅首个 miss 轮付全价，
所以实际每周开销约 1×60min + 3×16min ≈ 108 分钟。

## 改造内容

### 1. 双流水线拆分：验证分层

| 流水线 | 节奏 | 范围 | 验证 |
| --- | --- | --- | --- |
| `fast-update.yml` | 每天（周一～周六） | prebuilt + always_update | hash 强校验 + 解包冒烟 |
| `auto-update.yml` | 每周日 | 全通道 | guix refresh + guix build + ld.so 全量闸门 |

关键洞察：预编译/数据包的整条更新链（查 release、下载算 hash、改写
version/base32）本来就由纯 Python 实现（`update_versions.py` 与
`common/hashing.py` 的 NAR 序列化），Guix 在旧流水线里真正只服务于
**构建闸门**。把闸门从“每次更新必过”改成“分层”——日更轮用 hash 校验 +
`fast_validate.py` 解包冒烟（防上游改打包格式/砍资产这类 hash 完全隐身
的破坏），周日全量轮按台账（`fast-ledger.json`）补做 `guix build` +
ld.so NEEDED 深度验证——daily pipeline 完全不需要安装 Guix。

### 2. 并行化

- `update_versions.py --jobs 8`：扫描（release 查询 / 下载 / clone）按包
  并行，落盘仍在扫描结束后串行单写。共享变量组用 SharedGate 折叠并发。
- `refresh_all.py --jobs 8`：plan（只读）均匀分组并行；apply 按定义文件
  分组并行（同文件内串行，防并发写同一 .scm）。
- 单元测试合并为一步 `run_unit_tests.sh`（xargs -P8）：15 个串行步骤 →
  1 步 ~1-5 秒。

### 3. guix pull 条件化

快照 marker（`/var/guix/.jeans-last-pull`）21 天内拉过就跳过。它是
Install Guix 步骤的绝大部分（hit 轮 4-8 分钟，miss 轮 20+ 分钟），而
更新正确性不依赖 guix 本体新旧（GitHub 元数据走 API，上游二进制由包
定义 pin）。代价：验证依赖图可能比用户最新 pull 滞后至多三周。

## 改造后实测

### fast-update.yml（日更轮）

首个生产运行（2026-12-05 20:43 UTC，run 47567191612）：**51 秒端到端**，
含提交 6 个真实包更新（cindy-cn-bin、paseo-bin、magpie-bin、distrobox-se、
niricapture 等）+ GPG 签名 + 推送 + Codeberg 镜像。

| 步骤 | 耗时 |
| --- | --- |
| Checkout + pip + 单元测试 | 4s |
| Resolve fast update scope | <1s |
| Run fast updater（73 包扫描 + 验证 + 落盘） | 41s |
| GPG/Commit/Push/Mirror | 5s |
| **合计** | **51s** |

注意：本次大部分包已是最新，hash 下载只发生了几次。有大批量更新的日子
（周一早晨上游集中发版）会更慢，估算上限 2-4 分钟（下载量主导，8 路并发）。

第二个验证轮（run 47573616591，package-scopes.json 已入库后的全量
142 包扫描）：**28 秒**，其中 updater 本体 20 秒——scope 分类数据链路
（周日探针入库 → 日更轮消费）验证闭环。

### 对照基线

| 对照 | 基线 | 改造后 | 倍率 |
| --- | --- | --- | --- |
| prebuilt 一轮更新 | 15.9-61.0 min（均值 45.8） | **0.85-4 min** | **11×-54×**（均值口径 ~30×） |
| 更新频率（prebuilt/自有项目） | 每周 3 次 | 每天 1 次 | 2.3× |
| 源码包更新 | 每周 1 次 | 每周 1 次（不变，符合要求） | — |

### auto-update.yml（周检轮）

首个改造后运行（2026-12-05 20:46 UTC，run 47567442323，dispatch scope=all）：
总时长 56.0 分钟——与基线 miss 轮（61.0 min）持平，但**工作量大得多**：
本轮额外完成了 9 个日更台账包的深度验证（fast-ledger 首批）+ 一批被压了
一周的 Lisp/Rust 源码包更新验证。同样负载在旧流水线下是不可比的。

可压缩部分的实测提速（同一 run 内对照基线均值）：

| 步骤 | 基线均值 | 改造后 | 倍率 |
| --- | --- | --- | --- |
| Plan guix refresh | 112s | 44s | 2.5× |
| Run guix refresh | 346s | 36s | 9.6× |
| Run auto-update script | 142s | 28s | 5.1× |
| Install Guix | 784s | 294s | 2.7× |
| 更新逻辑合计（plan+apply+updater） | ~600s | ~108s | 5.6× |

不可压缩部分：**构建验证**。源码包（cargo/zig/sbcl）在 runner 冷缓存下编译
就是几十分钟——这是验证本身的代价，不是浪费。本轮 Build test 跑了 2791s
（19 个包，含 zellij/lem-next/helix-steel 等源码编译），其中 3 个 Lisp 包
构建失败是上游真实破坏（lem 引入 rust-winapi 预编译依赖），闸门按设计
拦截：失败包不提交，issue #113 已开，其余更新照常入库。这正是"验证分层"
想要的行为：日更轮快速发布，周检轮深度把关，破坏包被精确隔离而不是
拖住整批更新。

guix pull 条件化首次生效：快照含 21 天内的 pull marker，本轮跳过 pull，
Install Guix 从 784s 降到 294s（剩余的主要是解包 + daemon 启动）。
风险窗口见上文「改造内容」第 3 节。

## 测量方法

```bash
# 基线已冻结在 ci-baseline.json；重测某轮：
python3 scripts/check-updates/measure_ci.py --ids <run_id>

# 最近 10 轮概览：
python3 scripts/check-updates/measure_ci.py
```

数据全部来自 GitHub API 的 jobs 元数据（step 级时间戳），不需要下载日志。
本地对照实验（2026-12-05）：

- `update_versions.py` 73 包 fast scope 全量扫描：串行网络瓶颈显著，并行
  8 线程后本机实测 4.4 分钟（含大文件下载；CI 网络更快）
- `refresh_all.py` 桩测试：12 包串行 4.0s → 4 worker 并行 1.0s
- 单元测试套件：21 个测试并行后 1.3s（原 CI 里 15 个独立步骤各带固定开销）

## 风险与边界

- **日更轮无构建闸门**：上游改了运行时依赖（NEEDED 漂移）这类只有
  `guix build` 能抓的破坏，最多滞留一周才被周日轮发现。缓解：解包冒烟
  覆盖最常见的打包格式破坏；hash 校验保证字节与上游一致；台账 + 周检
  保证最终收敛。
- **冻结包保护链不变**：`skip_packages`/`refresh_exclude`/`stale_watch`
  三处联动的语义未动；fast 轮 scope 计算最后剔除冻结包。
- **两条流水线撞车**：push 冲突由 `-X theirs` rebase 自动解决（更新内容
  确定性，输家内容会被下一轮重算）。
