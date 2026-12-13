;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans services secure-boot)
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module (gnu bootloader)
  #:use-module (gnu packages base)
  #:use-module (gnu packages efi)
  #:use-module (gnu system mapped-devices)
  #:use-module (gnu system uuid)
  #:use-module (ice-9 match)
  #:use-module (jeans packages hardware)
  #:export (signed-limine-bootloader
            clevis-luks-device-mapping))

;; 签名安装脚本在目标系统里的路径
;; 它是引导器的 configuration-file，部署时由 Guix 装到这个位置
(define %limine-signed-script "/boot/install-limine-signed.scm")

;; 签名安装脚本
;; LIMINE 的安装器每次部署都重建全部 UKI 并覆盖 BOOTX64.EFI，本脚本紧跟其后登记 limine.conf 哈希并签名，动手之前先做检查
(define* (limine-signed-configuration-file limine config entries
                                            #:key (old-entries '()))
  (let ((install ((bootloader-configuration-file-generator limine)
                  config entries #:old-entries old-entries))
        (limine-package (bootloader-package
                         (bootloader-configuration-bootloader config))))
    (program-file "install-limine-signed"
      (with-imported-modules (source-module-closure
                              '((guix build syscalls)
                                (guix build utils)))
        #~(begin
            (use-modules (guix build syscalls)
                         (guix build utils)
                         (ice-9 popen)
                         (ice-9 rdelim)
                         (srfi srfi-1))
            (define (file-size file)
              ;; 旧世代的输入已被回收时装不进去，安装器会跳过它，按 0 计
              (if (file-exists? file)
                  (stat:size (stat file))
                  0))
            (define (efi-files directory regexp)
              ;; 全新的 ESP 上还没有这两个目录，find-files 会为不存在的目录报错
              (if (directory-exists? directory)
                  (find-files directory regexp)
                  '()))
            (define (mount-point? directory)
              ;; 独立挂载的文件系统，设备号与它的上级目录不同
              (let ((path (canonicalize-path directory)))
                (not (= (stat:dev (stat path))
                        (stat:dev (stat (dirname path)))))))
            (define (uki-size entry)
              ;; ukify 把内核与 initrd 原样拼进 PE，另加 stub 与节对齐，每个世代留出余量
              (+ (file-size (first entry)) (file-size (second entry))
                 (* 4 1024 1024)))
            (define (total-size files)
              (apply + 0 (map file-size files)))
            (define (config-hash file)
              (let* ((port (open-pipe* OPEN_READ
                                       #$(file-append coreutils "/bin/b2sum")
                                       file))
                     (line (read-line port))
                     (status (close-pipe port)))
                (unless (and (zero? status) (string? line))
                  (error "读取 limine.conf 的 BLAKE2B 失败" file status))
                (substring line 0 128)))
            (let* ((arguments (command-line))
                   (esp (cadr arguments))
                   (key (caddr arguments))
                   (cert (cadddr arguments))
                   (sbsign #$(file-append sbsigntools "/bin/sbsign"))
                   (limine #$(file-append limine-package "/bin/limine"))
                   (limine-directory (string-append esp "/EFI/BOOT"))
                   (guix-directory (string-append esp "/EFI/Guix")))
              (unless (and (file-exists? key) (file-exists? cert))
                (error "Secure Boot 签名密钥或证书不存在，请先 sbctl create-keys" key cert))
              ;; 当前世代的输入缺失时，安装器会先删掉旧 UKI 再失败，必须在动 ESP 之前停下
              (for-each (lambda (file)
                          (unless (file-exists? file)
                            (error "找不到当前世代的内核或 initrd" file)))
                        '#$(let ((entry (car entries)))
                             (list (menu-entry-linux entry)
                                   (menu-entry-initrd entry))))
              (unless (directory-exists? esp)
                (error "ESP 挂载点不存在" esp))
              (unless (mount-point? esp)
                (error "ESP 没有挂载：这个路径与它的上级在同一个文件系统上" esp))
              (let* ((stale (append (efi-files limine-directory
                                                "\\.EFI\\.(enrolled|signed)$")
                                   (efi-files guix-directory
                                             "\\.EFI\\.(enrolled|signed)$")))
                     ;; 安装器只删除 OLD-* 并覆盖 CURRENT，别的名字的文件会留下
                     (replaced (efi-files guix-directory
                                          "^(OLD-[0-9]+|CURRENT)\\.EFI$"))
                     (sizes (map uki-size '#$(map (lambda (entry)
                                                    (list (menu-entry-linux entry)
                                                          (menu-entry-initrd entry)))
                                                  (append entries old-entries))))
                     ;; 安装器会重建全部世代的 UKI，签名每个 UKI 还要一份完整的临时副本
                     (need (+ (apply + sizes) (apply max sizes) (* 32 1024 1024)))
                     ;; 空闲空间加上会被删除或覆盖的旧文件，就是这次部署可用的全部空间
                     (available (+ (free-disk-space esp)
                                   (total-size (append stale replaced)))))
                ;; 安装器会把能用的空间用光，签名排在它后面：空间不够就得在动 ESP 之前停下
                (when (> need available)
                  (error (format #f "ESP 放不下全部世代的 UKI 与签名副本：需要 ~d MiB，可用 ~d MiB"
                                 (quotient need (ash 1 20))
                                 (quotient available (ash 1 20)))
                         "未改动 ESP；请删除系统世代或扩大 ESP"))
                ;; 上次中途失败留下的副本占着空间，先清掉
                (for-each delete-file stale)
                (invoke #$install esp)
                ;; 先登记配置哈希再签名：enroll-config 会改写可执行文件，顺序反了签名即失效
                (let ((hash (config-hash
                             (string-append limine-directory "/limine.conf"))))
                  (for-each
                   (lambda (efi)
                     (let ((staged (string-append efi ".enrolled"))
                           (signed (string-append efi ".signed")))
                       (copy-file efi staged)
                       ;; store 里的原件是只读的，副本要可写才能登记哈希
                       (chmod staged #o644)
                       (invoke limine "enroll-config" staged hash)
                       (invoke sbsign "--key" key "--cert" cert
                               "--output" signed staged)
                       (delete-file staged)
                       (rename-file signed efi)))
                   (efi-files limine-directory "\\.EFI$")))
                (for-each
                 (lambda (uki)
                   (let ((signed (string-append uki ".signed")))
                     (invoke sbsign "--key" key "--cert" cert
                             "--output" signed uki)
                     (rename-file signed uki)))
                 ;; 当前世代排在最前：签名中途失败时它已经签好
                 (sort (efi-files guix-directory "\\.EFI$") string<?)))))))))

;; 带签名的 Limine 引导器
;; 在 LIMINE 上换掉安装脚本：写入之后登记配置哈希并签名，安装时把 ESP、密钥与证书路径传给脚本
(define* (signed-limine-bootloader limine
                                    #:key
                                    (key "/var/lib/sbctl/keys/db/db.key")
                                    (certificate "/var/lib/sbctl/keys/db/db.pem"))
  "返回一个基于 LIMINE 的引导器，安装时给写入 ESP 的内容签名：先把
limine.conf 的 BLAKE2B 登记进 Limine 可执行文件再签它，然后给每个 UKI 签名，
当前世代排在最前。LIMINE 是一个 Limine 引导器（例如 Rosenthal 的
@code{limine-efi-removable-bootloader}），它的安装脚本把文件写到 @file{EFI/BOOT}
与 @file{EFI/Guix}，包里带有 @command{limine} 命令。

KEY 与 CERTIFICATE 是 db 签名私钥及其证书的路径，相对目标系统的根目录，默认
取 sbctl 的位置；新装系统的根目录下还没有它们，所以密钥要在系统装好之后生成。

签名排在安装器后面，中途失败会留下无法启动的 ESP，所以安装之前先检查：密钥
存在，当前世代的内核与 initrd 存在，ESP 是独立的挂载点，空间放得下全部世代
的 UKI 与签名副本。任何一项不满足都在改动 ESP 之前报错。"
  (bootloader
   (inherit limine)
   (installer #~(lambda (bootloader target mount-point)
                  (invoke (string-append mount-point #$%limine-signed-script)
                          (string-append mount-point target)
                          (string-append mount-point #$key)
                          (string-append mount-point #$certificate))))
   (configuration-file %limine-signed-script)
   (configuration-file-generator
    ;; Guix 还会传 locale、store-crypto-devices 等关键字，LIMINE 的生成器不看它们，
    ;; 这里只转交它需要的 old-entries。
    (lambda* (config entries #:key (old-entries '()) #:allow-other-keys)
      (limine-signed-configuration-file limine config entries
                                         #:old-entries old-entries)))))

;; clevis-luks-device-mapping 在 initrd 的 pre-mount 阶段先跑
;; `clevis luks unlock`：LUKS 头里带 clevis 绑定时，由 TPM2 等 pin 解封
;; 口令并在脚本内部完成 cryptsetup open，Guile 不经手口令；它失败再
;; 整体求值上游 open-luks-device 的 gexp，回退链（GRUB 主密钥 →
;; key-file → 交互口令）与上游一字不差，口令槽因此永远可用。close、
;; check 与 modules 直接继承 luks-device-mapping。
;;
;; 代价是体积：gexp 引用 clevis 的 store 路径，initrd 按引用闭包把
;; clevis 连同运行时依赖整份复制进去，此后构建的每个世代各带一份，
;; 启用前先核对 ESP 容量。TPM 驱动编成模块的内核还要把模块名加进
;; operating-system 的 initrd-modules；builtin 的不用。
(define* (open-clevis-luks-device source targets
                                  #:key key-file allow-discards?
                                  (extra-options '()))
  "返回把 SOURCE 映射为 TARGET 的 gexp：先尝试 @command{clevis-luks-unlock}，
失败再求值以相同参数调用 @code{open-luks-device} 得到的 gexp。"
  (match targets
    ((target)
     ;; open-luks-device 本身未导出，经 kind 的公开访问器取它。
     (let ((fallback ((mapped-device-kind-open luks-device-mapping)
                      source targets
                      #:key-file key-file
                      #:allow-discards? allow-discards?
                      #:extra-options extra-options))
           ;; clevis 自己调 cryptsetup open，上游传给 open 的选项要
           ;; 经它的 -o 透传过去。
           (open-flags (string-join
                        (append (if allow-discards?
                                    '("--allow-discards")
                                    '())
                                extra-options)
                        " "))
           ;; initrd 里没有 udev 填充的 /dev/disk，UUID 换成字节向量交给
           ;; find-partition-by-luks-uuid 扫盘；gexp 会无条件嵌入每个 #$，
           ;; 所以必须先在这里换成可嵌入的值。
           (source (if (uuid? source) (uuid-bytevector source) source)))
       #~(begin
           ;; Create '/run/cryptsetup/', as device locking is mandatory
           ;; for LUKS2.
           (mkdir-p "/run/cryptsetup/")
           (let ((partition (if (bytevector? #$source)
                                ;; 分区节点未必已经出现；与上游一样最多等
                                ;; 十秒，等不到再交给上游路径报错。
                                (let loop ((tries-left 10))
                                  (or (find-partition-by-luks-uuid #$source)
                                      (and (positive? tries-left)
                                           (begin (sleep 1)
                                                  (loop (- tries-left 1))))))
                                #$source)))
             (or (and partition
                      (zero? (system* #$(file-append clevis
                                                      "/bin/clevis-luks-unlock")
                                      "-d" partition "-n" #$target
                                      #$@(if (string-null? open-flags)
                                             '()
                                             (list "-o" open-flags)))))
                 ;; Clevis 失败（没有绑定、TPM 不可用、PCR 不符）时
                 ;; 交给上游路径提示口令。
                 #$fallback)))))))

(define clevis-luks-device-mapping
  ;; The type of LUKS mapped devices unlocked by Clevis.
  (mapped-device-kind
   (inherit luks-device-mapping)
   (open open-clevis-luks-device)))
