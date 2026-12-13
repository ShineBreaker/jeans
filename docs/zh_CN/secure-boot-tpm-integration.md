<!-- SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com> -->

<!-- SPDX-License-Identifier: GPL-3.0-only -->

# Secure Boot 与 TPM 自动解锁 LUKS

本文介绍如何在 Guix System 上为 Rosenthal 的 Limine + UKI 引导方案启用 Secure Boot，并在它稳定之后把 LUKS 根分区的解锁交给 TPM2，开机不再输入口令。两件事相互独立，可以只做前者。

---

## 基本概念

- **Secure Boot**：固件只加载用受信任密钥签名的 EFI 程序。启用之后，引导链上的每个环节都必须签名。
- **UKI**（Unified Kernel Image）：把内核、initrd 与内核参数打成一个 EFI 程序。Rosenthal 的引导器为每个系统世代各生成一份，放在 ESP 上。
- **Clevis**：自动解锁加密卷的框架。它的 tpm2 pin 把 LUKS 口令封存在 TPM 里，只有平台状态与绑定时一致才解封。
- **PCR**（Platform Configuration Register）：TPM 里记录平台状态的寄存器。固件把加载过的程序、配置的哈希依次扩展进去，启动过程不同，最终的值就不同。

### 工作原理

```mermaid
flowchart TD
    A["固件 Secure Boot：用 db 里的密钥校验签名"] --> B["Limine EFI/BOOT/BOOTX64.EFI<br/>已签名，内含 limine.conf 的 BLAKE2B"]
    B --> C["UKI EFI/Guix/*.EFI<br/>固件经 LoadImage 校验签名"]
    C --> D["内核 + initrd"]
    D --> E{"clevis-luks-unlock<br/>TPM2 按 PCR 7 解封口令"}
    E -- "成功" --> F["LUKS 设备就绪"]
    E -- "失败：没有绑定 / PCR 不符 / TPM 不可用" --> G["提示输入 LUKS 口令"]
    G --> F
```

- **签名必须在部署时完成。** 每次部署都会重建 UKI，并用 store 里的原文件覆盖 `BOOTX64.EFI`。事后再手动签名的结果撑不过下一次部署，所以签名由安装脚本在写入之后紧接着做。
- **Limine 的配置受哈希保护。** 安装脚本先把 `limine.conf` 的 BLAKE2B 用 `limine enroll-config` 写进 Limine 可执行文件，再对它签名。登记之后，Limine 在 Secure Boot 激活时会校验配置、禁用配置编辑器和 UEFI Shell 键；世代菜单照常可用。
- **自动解锁不删除口令槽。** Clevis 绑定只是在 LUKS 头里新增一个由 TPM 解封的口令槽；initrd 先试 Clevis，失败就走原来的口令提示。
- **TPM 策略只绑 PCR 7。** Secure Boot 已经保证了加载的 EFI 程序都由你信任的密钥签名，TPM 只负责确认 Secure Boot 确实开着。它不区分新旧版本，边界见[安全边界](#安全边界)；不绑更多 PCR 的原因见第四步。

---

## 前提

- x86_64 UEFI 机器，有 TPM2（`ls /dev/tpmrm0` 有输出）。
- 系统用 Rosenthal 的 `limine-efi-removable-bootloader` 引导。下文以 ESP 挂载在 `/efi` 为例，换成你自己的挂载点；安装脚本要求这个路径是一个独立的挂载点。
- 频道里有 jeans 和 Rosenthal。

用到的工具中 `sbctl` 和 `clevis` 由 jeans 提供，先确认能取到：

```bash
guix build sbctl clevis
```

应当输出三行 store 路径；报 `未知软件包` 就先更新频道。`clevis` 有两个输出，另一个 `pkcs11` 输出放的是 PKCS#11（智能卡）pin 的脚本，本文用不到。`guix build` 不接受 `clevis:out` 这样的输出名写法，所以第四步取 `clevis` 的路径时把 `pkcs11` 那一行去掉。下文的命令用 `$(guix build …)` 取构建产物后直接运行，需要特权的步骤前面加了 `sudo`。

---

## 快速开始

### 1. 生成签名密钥

密钥要在一套已经装好、正在运行的系统上生成：安装脚本到目标系统的根目录下找它们，新装机器的根目录下还没有。所以新机器先用原来的引导器完成 `guix system init`，启动之后再做下面的事，最后才换上签名引导器。

```bash
sudo "$(guix build sbctl)/bin/sbctl" create-keys
sudo "$(guix build sbctl)/bin/sbctl" status
```

密钥落在 `/var/lib/sbctl/keys/`（`PK`、`KEK`、`db` 各一个目录，里面是同名的 `.key` 私钥与 `.pem` 证书），以及与 `keys` 同级的 `GUID` 文件。

`sbctl status` 的 `Installed` 一行是 `✓ sbctl is installed` 即可。它只表示密钥已经生成，与固件无关。

**把 `/var/lib/sbctl/` 整个目录备份到别处**：丢了 `PK` 私钥，以后就无法再更新固件里的密钥，只能进 Setup Mode 从头再来。

### 2. 在操作系统配置中启用自动签名

把 `operating-system` 里的 Limine 引导器包一层：

```scheme
(use-modules (gnu bootloader)
             (rosenthal bootloader limine)
             (jeans services secure-boot))

(operating-system
  ;; ...
  (bootloader
   (bootloader-configuration
    (bootloader (signed-limine-bootloader limine-efi-removable-bootloader))
    (targets '("/efi")))))
```

重新配置系统：

```bash
sudo guix system reconfigure /path/to/your-config.scm
```

`signed-limine-bootloader` 沿用原来那个引导器的全部行为，只在安装时多做几件事：

| 步骤 | 说明                                                                                                                                        |
| ---- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| 预检 | 确认密钥存在、当前世代的内核与 initrd 存在、ESP 是一个独立的挂载点、空间放得下全部世代的 UKI 与签名副本；任何一项不满足就报错，ESP 不被改动 |
| 写入 | 调用原引导器的安装器写入 UKI、`limine.conf` 和 Limine                                                                                       |
| 登记 | 把 `limine.conf` 的 BLAKE2B 登记进 Limine 可执行文件                                                                                        |
| 签名 | 先签 Limine，再签各个 UKI，当前世代排在最前面                                                                                               |

这一步先在 **Secure Boot 关闭**的状态下做，确认产物无误再进入下一步。验证：

```bash
VERIFY="$(guix build sbsigntools)/bin/sbverify"
sudo "$VERIFY" --cert /var/lib/sbctl/keys/db/db.pem /efi/EFI/BOOT/BOOTX64.EFI
for f in /efi/EFI/Guix/*.EFI; do
  sudo "$VERIFY" --cert /var/lib/sbctl/keys/db/db.pem "$f"
done
```

每个文件都应输出 `Signature verification OK`。

### 3. 登记密钥并打开 Secure Boot

登记自己的密钥之后，固件只信任用它签过的 EFI 程序。ESP 上如果还有别的操作系统或引导器，要让它们继续可引导，得用同一把 `db` 密钥给它们签名，并处理它们各自的内核校验；不做这个处理，就接受它们在 Secure Boot 下不可用。

在固件设置的安全页面里清除 Secure Boot 密钥（各厂商叫法不同，常见的是 Clear 或 Reset to Setup Mode），让固件进入 Setup Mode。没有进入 Setup Mode 时 sbctl 会报 `setup mode is disabled`。然后：

```bash
sudo "$(guix build sbctl)/bin/sbctl" enroll-keys -m
```

`-m` 把微软密钥一并登记；只在完全不需要任何微软签名程序时才省略它。sbctl 中途报错时先读它的提示，不要直接加 `--yes-this-might-brick-my-machine`。

在固件里把 Secure Boot 设为 Enabled，重启进入 Limine 菜单并启动一次。回到系统后：

```bash
sudo "$(guix build sbctl)/bin/sbctl" status
```

应看到：

```text
Installed:	✓ sbctl is installed
Owner GUID:	…
Setup Mode:	✓ Disabled
Secure Boot:	✓ Enabled
```

### 4. 绑定 TPM

在 Secure Boot 已经稳定之后做这一步：绑定用的是执行时 PCR 的值，Secure Boot 从关到开本身就会改变 PCR 7。全程不要删除原来的口令槽。

```bash
DEV=/dev/sdX2                                         # LUKS 分区，用 lsblk -o NAME,FSTYPE,UUID 核对
SLOT=1                                                # Clevis 通常取第一个空闲槽，以 list 的输出为准
CLEVIS="$(guix build clevis | grep -v -- '-pkcs11$')/bin/clevis"   # 默认输出 out 里的 clevis
sudo "$(guix build cryptsetup)/sbin/cryptsetup" isLuks --type luks2 "$DEV" && echo LUKS2
sudo "$CLEVIS" luks bind -d "$DEV" tpm2 \
  '{"hash":"sha256","key":"ecc","pcr_bank":"sha256","pcr_ids":"7"}'
```

`bind` 会提示输入现有的 LUKS 口令，校验通过后写入绑定。

`pcr_ids` **只填 7**：

- PCR 7 记录 Secure Boot 的策略状态。只要 Secure Boot 保持开启、固件里的密钥库不变，它每次启动都相同，换内核、重新部署都不影响。
- 不要把 PCR 4 加进来。固件每加载一个 EFI 程序，就把它的内容度量进 PCR 4；而每次部署都会改写 `BOOTX64.EFI`（登记新的配置哈希并重新签名），也会换上新的当前世代 UKI。绑了 PCR 4，每次部署之后自动解锁都会失效。
- PCR 0（固件代码）和 PCR 2（Option ROM 代码）在固件更新后会变。加不加取决于你愿不愿意在每次固件更新后重新绑定。

这一条依据的是 TCG 对 PCR 的定义，没有在真机上验证过。可以自己确认，部署前后各读一次：

```bash
sudo "$(guix build tpm2-tools)/bin/tpm2_pcrread" sha256:4    # 应当改变
sudo "$(guix build tpm2-tools)/bin/tpm2_pcrread" sha256:7    # 应当不变
```

验证（`-t` 只测试该槽位，不会真的打开设备）：

```bash
sudo "$CLEVIS" luks list -d "$DEV"
sudo "$CLEVIS" luks unlock -d "$DEV" -t "$SLOT"
```

`list` 应列出 `SLOT: tpm2 '{"hash":"sha256",…}'`，槽号就是 `SLOT` 的值；`unlock -t` 应无报错退出。

### 5. 让 initrd 用 Clevis 解锁

Clevis 连同运行时依赖会整份进入 initrd，UKI 因此明显变大（在一个典型配置上实测增加约 75 MiB）。启用之前先看 [ESP 容量](#esp-容量)。

在系统配置的导入里加上 `(jeans services secure-boot)`，再把根分区的映射类型换掉，其余不动：

```scheme
(use-modules (jeans services secure-boot))           ; 与已有导入并列

;; 原来 (type luks-device-mapping) 的那个映射
(mapped-device
 (source (uuid "…"))                                 ; 保持原值
 (target "root")                                     ; 保持原值
 (type clevis-luks-device-mapping))
```

如果 TPM 驱动在内核里编成了模块（`lsmod | grep -E '^tpm'` 有输出），要把列出的模块名加进 `initrd-modules`；驱动内建的内核不需要。

重新配置系统之后、重启之前，先确认新的 initrd 已经带入 Clevis，用体积判断：

```bash
ls -laL /run/current-system/initrd                     # 应比启用前大 75 MiB 左右
```

重启后应直接进入系统，不再提示口令。

---

## ESP 容量

Rosenthal 的安装器为**每个系统世代**各写一份 UKI，各用自己那个世代的 initrd。所以空间是逐次部署吃紧的：启用 Clevis 的那次部署只换掉当前世代，之后每部署一次就多一份大的 UKI。

放不下时，`signed-limine-bootloader` 的预检会报错：

```text
ESP 放不下全部世代的 UKI 与签名副本：需要 … MiB，可用 … MiB
```

此时 ESP 没有被改动。两种解法：

- 删掉一些旧世代，再重新部署：

  ```bash
  guix system list-generations                     # 查看世代号
  sudo guix system delete-generations 810 811 …    # 要删除的世代号
  sudo guix system reconfigure /path/to/your-config.scm
  ```

- 扩大 ESP。

估算方法：ESP 容量减去其它文件，除以「每个世代约 125 MiB」，就是启用后能保留的世代数。

---

## 自定义配置

`signed-limine-bootloader` 接受两个关键字参数：

| 参数          | 类型   | 默认值                          | 说明                                   |
| ------------- | ------ | ------------------------------- | -------------------------------------- |
| `key`         | 字符串 | `/var/lib/sbctl/keys/db/db.key` | db 签名私钥，相对目标系统的根目录      |
| `certificate` | 字符串 | `/var/lib/sbctl/keys/db/db.pem` | 与私钥配对的证书，相对目标系统的根目录 |

```scheme
(bootloader (signed-limine-bootloader limine-efi-removable-bootloader
                                     #:key "/etc/secure-boot/db.key"
                                     #:certificate "/etc/secure-boot/db.pem"))
```

---

## 回滚

下面的命令沿用第四步的 `DEV`、`SLOT` 和 `CLEVIS`；换了终端就照第四步重新设置。

| 要撤销的         | 做法                                                                                                                                  |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| TPM 自动解锁     | 把映射类型换回 `luks-device-mapping` 后部署；口令槽一直都在。要删除绑定本身：`sudo "$CLEVIS" luks unbind -d "$DEV" -s "$SLOT"`        |
| Secure Boot      | **先在固件里关闭 Secure Boot，再**把引导器换回 `limine-efi-removable-bootloader` 并部署。顺序反了会写入未签名文件，而固件仍在强制校验 |
| 彻底放弃自有密钥 | 固件里清除 Secure Boot 密钥回到出厂信任                                                                                               |

---

## 常见问题排查

### 部署中途失败，下次启动被固件拒绝

签名排在安装器后面，所以部署在写 ESP 的中途失败（断电，或者 `ukify`、`sbsign` 自身出错）会留下不一致的 ESP，下次启动被固件拒绝。预检只拦得住它检查过的那几种原因。安装器一开始就删掉了旧的 UKI，旧世代菜单帮不上忙；口令槽和磁盘上的数据不受影响，恢复靠重新部署：

- 从安装 U 盘之类的救援系统启动，重新部署。这是最稳妥的办法。
- 如果当前世代的 UKI 还完好、只是没签上名，也可以进固件暂时关闭 Secure Boot，从硬盘启动后重新部署，再打开 Secure Boot；重新打开之后用第四步的 `unlock -t` 确认绑定仍然有效。

开启 Secure Boot 之前，手边留一个能启动的 U 盘。

### 更新固件后不再自动解锁

固件更新会改变 PCR 0 和 PCR 2，动了密钥库（比如吊销列表）时还会改变 PCR 7；改动 Secure Boot 设置同样会改变 PCR 7；清除 TPM（Clear）会销毁 TPM 里封存口令用的对象。这些都会让绑定失效并回落到口令。输入口令进系统后重新生成绑定：

```bash
sudo "$CLEVIS" luks regen -d "$DEV" -s "$SLOT"
```

### 每次开机都提示口令

依次检查：第四步的 `list` 是否列出 `tpm2` 绑定；`/dev/tpmrm0` 是否存在；第四步的 `unlock -t` 是否报错。三项都正常而仍然提示口令，说明 initrd 没有带入 Clevis，回到第五步核对。

### `sbctl verify` 报找不到 ESP

以 root 运行再试；非 root 时实测就是报这个错。

### 安全边界

TPM 自动解锁防的是磁盘被取走后离线读取；能正常开机的人不需要口令就能使用系统。

只绑 PCR 7 时，完整性的保证全部来自 Secure Boot 的签名校验，而它保证的只是**加载的 EFI 程序由受信任的密钥签名**：有人替换了引导程序，固件会拒绝加载；有人关掉 Secure Boot，PCR 7 改变，TPM 就不解封。它不区分新旧版本：用同一把密钥签过名的旧 Limine 或旧 UKI 照样能启动，PCR 7 也不会变化。`enroll-keys -m` 还把微软的密钥登记进了 db，微软签名的 EFI 程序同样能通过校验。

要防这类回滚，得把引导程序本身的度量（PCR 4）纳入策略，代价是每次部署之后重新绑定。

---

## 验证状态

以下内容已在构建与隔离环境中验证：

- clevis：绑定、列出、取回口令、测试槽位，口令槽保留；未绑定的设备上解锁返回非零，initrd 因此能回落到口令。
- `clevis-luks-device-mapping`：按第五步的写法可以直接引用，能构建进 initrd，等待分区与回退链符合上文描述。
- `signed-limine-bootloader`：在一个真实的挂载点上跑通了正常路径，产物通过 `sbverify`，登记的哈希与 `limine.conf` 一致；密钥缺失、当前世代的输入缺失、ESP 不是挂载点、空间不足，都在改动 ESP 之前报错。

以下内容**没有**在真机上验证，第一次执行时请按各节的验证点逐步确认：固件登记与 Secure Boot 实际启动、真实 TPM 的绑定与解封、PCR 4 随部署变化、initrd 内的自动解锁，以及预检没覆盖到的那部分中途失败。
