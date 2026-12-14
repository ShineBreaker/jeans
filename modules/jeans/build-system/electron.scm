;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

;;; electron-build-system：Electron 预编译包的薄层 host 侧。
;;;
;;; 本层不自建 bag，只做三件事，然后经基座 lower 成 bag 后做 bag 手术追加 Electron 参数
;;; （bag inherit，不经过基座具名校验；基座对五键 dormant 透传）：
;;;   1. 固化 Electron 默认值：#:unpack-method 默认 'deb（可覆写），
;;;      #:disable-updater? 默认 #t，#:wayland? 默认 'inject-flags。
;;;   2. 校验必填参数，失败报有意义错误（不把缺参漏到 builder 才炸）：
;;;      #:program（bin/ 下程序名）、#:app-dir（如 "lib/opencode-desktop"），
;;;      以及 #:disable-updater? 为真时的 #:application-directory。
;;;   3. 自动把 (jeans build electron) + (jeans build binary) 前置进 #:modules
;;;     与 #:imported-modules（builder 侧 %load-path 只含 #:imported-modules
;;;     所列模块，不前置则 builder 内 use-modules 找不到本层；形态抄 copy.scm
;;;     的 modules 透传）。
;;;
;;; phases 默认值即 '(@ (jeans build electron) %standard-phases)（copy.scm 同
;;; 款写法，由基座 builder 按标准语义 sexp->gexp）。调用包自带 #:phases 时按逃
;;; 生舱语义原样透传，本层的 updater/wayland/wrap-electron 不会自动追加——
;;; 此时请从 (jeans build electron) 引用上述 phase 手动组装，并自行保证 inputs
;;; 含 mesa / nss / fontconfig-minimal（wrap 三件套所需）。
;;;
;;; 默认 phases 实测顺序：install → disable-electron-updater → patchelf → wrap
;;; → wrap-electron → prefer-wayland → prefer-wayland-hint → ensure-secret-service
;;; → telemetry-opt-out → auto-update-opt-out → desktop-files。最后两项注入
;;; 来自基座（(jeans build telemetry)），排在所有 wrapper 改写之后。
;;;
;;; 与基座的分工：Electron 专属五个关键字（#:disable-updater?
;;; #:application-directory #:wayland? #:program #:app-dir）的值随 builder
;;; 参数透传，由 builder 侧 phases 经 #:key 消费；基座侧按约定对其 dormant
;;; （不校验不剥离，无 wrap-plan 时 wrap no-op，无 updater/wayland 符号值
;;; 消费者）。基座 builder 须经 #:allow-other-keys（或显式声明）容忍这些
;;; 关键字。
;;;
;;; 本层另外默认两件 RPATH 策略（可经同名关键字覆盖）：
;;;   #:origin-rpath? 默认 #t —— 基座 RPATH 的 lib 根从 out/lib/<app> 的
;;;   绝对 store 路径改成裸 $ORIGIN。Electron 主程序与随包 .so 本来就在
;;;   资源根同目录，$ORIGIN 等价；好处是 RPATH 不再随 out 的 store 哈希
;;;   与目录层级变化，同版本同 fuse 的 Electron 核心文件经 patchelf 后
;;;   字节相同，guix gc --optimise 得以硬链接去重。
;;;   #:rpath-exclude-inputs 自动收 native-inputs 的全部 label —— 构建期
;;;   工具（binutils/python/xz/tar…）不该进运行期 RPATH，且它们的出现会
;;;   让同族包的 RPATH 字符串不一致、破坏上述去重。
;;;
;;; safeStorage 兜底（ensure-secret-service）不走关键字：phase 自己在 inputs
;;; 里定位 gdbus / gnome-keyring-daemon / gcr-prompter，三者齐备才注入。值随
;;; builder 参数透传的键在基座 builder 里必须逐个显式转发（见 binary.scm 的
;;; #:wayland?），多一个键就多一处 plumbing；依赖本身即现成的声明渠道。

(define-module (jeans build-system electron)
  #:use-module (guix build-system)
  #:use-module (guix packages)
  #:use-module ((jeans build-system binary) #:prefix binary:)
  #:use-module (srfi srfi-1)
  #:export (electron-build-system
            lower
            %electron-build-modules))

(define %electron-build-modules
  '((jeans build electron)
    (jeans build binary)))

(define (plist-ref key lst)
  "取关键字列表 LST 中 KEY 的值，缺席返回 #f。"
  (let ((tail (memq key lst)))
    (and tail (pair? (cdr tail)) (cadr tail))))

(define (plist-drop keys lst)
  "删关键字列表 LST 中 KEYS 诸键及其值。"
  (cond ((null? lst) '())
        ((and (pair? lst) (memq (car lst) keys))
         (plist-drop keys (if (pair? (cdr lst)) (cddr lst) '())))
        ((pair? lst)
         (cons (car lst)
               (plist-drop keys
                           (if (pair? (cdr lst)) (cdr lst) '()))))
        (else lst)))

(define (check-non-empty-string value name example)
  (unless (and (string? value) (not (string-null? value)))
    (error (string-append "electron-build-system: " name " must be a ~
non-empty string, e.g. " example)
           value)))

(define (validate-electron-arguments program app-dir application-directory
                                     disable-updater? wayland? inputs
                                     custom-phases?)
  (check-non-empty-string program "#:program" "\"opencode-desktop\"")
  (check-non-empty-string app-dir "#:app-dir" "\"lib/opencode-desktop\"")
  (unless (boolean? disable-updater?)
    (error "electron-build-system: #:disable-updater? must be a boolean"
           disable-updater?))
  (if disable-updater?
      (check-non-empty-string application-directory "#:application-directory"
                              "\"opencode-desktop\"")
      (unless (or (not application-directory)
                  (string? application-directory))
        (error "electron-build-system: #:application-directory must be ~
a string or #f"
               application-directory)))
  (unless (or (not wayland?) (memq wayland? '(inject-flags hint-env)))
    (error "electron-build-system: #:wayland? must be 'inject-flags, ~
'hint-env or #f"
           wayland?))
  ;; wrap 三件套 + 证书注入读这四个 label；默认 phases 才跑，自定义 phases 不查。
  (unless custom-phases?
    (for-each (lambda (label)
                (unless (assoc-ref inputs label)
                  (error (string-append "electron-build-system: missing ~
input \"" label "\" (required by the default electron wrap); add ~
(\"mesa\" ,mesa) (\"nss\" ,nss) (\"fontconfig-minimal\" ,fontconfig) ~
(\"nss-certs\" ,nss-certs) to inputs")
                         inputs)))
              '("mesa" "nss" "fontconfig-minimal" "nss-certs"))))

(define* (lower name
                #:key source inputs native-inputs outputs system target
                (unpack-method 'deb)
                (disable-updater? #t)
                (application-directory #f)
                (wayland? 'inject-flags)
                (program #f)
                (app-dir #f)
                (origin-rpath? #t)
                (rpath-exclude-inputs '())
                #:allow-other-keys
                #:rest arguments)
  "校验 Electron 参数、填默认值，经基座 lower 成 bag 后 bag inherit 追加 Electron 参数
（不经过基座具名校验；#:modules/#:imported-modules 同步前置）。"
  (let* ((user-phases (plist-ref #:phases arguments))
         (user-modules (plist-ref #:modules arguments))
         (user-imported (plist-ref #:imported-modules arguments))
         ;; 构建期工具不进运行期 RPATH：native-inputs 的 label 全量排除，
         ;; 再加上用户显式排除项（去重保序）。label 形态视声明方式而定：
         ;; 裸包列表用 package-name，显式 (label package) 用 car。
         (native-labels
          (filter-map (lambda (entry)
                        (cond ((pair? entry) (car entry))
                              ((package? entry) (package-name entry))
                              (else #f)))
                      (or native-inputs '())))
         (rpath-exclude-inputs
          (delete-duplicates
           (append rpath-exclude-inputs native-labels '("patchelf"))
           string=?))
         ;; Guile 的 #:rest 保留全部实参（含已被 #:key 具名的），此处把本层
         ;; 已显式转发的键剥离，只剩基座私有的透传键（如 #:tests?），原样交基座 lower。
         (rest (plist-drop '(#:source #:inputs #:native-inputs #:outputs
                              #:system #:target #:unpack-method
                              #:disable-updater? #:application-directory
                              #:wayland?
                              #:program #:app-dir
                              #:origin-rpath? #:rpath-exclude-inputs
                              #:phases #:modules #:imported-modules)
                             arguments)))
    (validate-electron-arguments program app-dir application-directory
                                 disable-updater? wayland? inputs
                                 user-phases)
    (let ((base (apply binary:lower name
                       #:source source
                       #:inputs inputs
                       #:native-inputs native-inputs
                       #:outputs outputs
                       #:system system
                       #:target target
                       #:unpack-method unpack-method
                       rest)))
      ;; bag 手术：Electron 五键 + phases/modules/imported-modules 追加进 bag arguments，
      ;; 由基座 builder 经 gexp 透传给 build-side phases（基座 dormant，不校验）。
      (bag (inherit base)
           (arguments (append (bag-arguments base)
                              (list #:program program
                                    #:app-dir app-dir
                                    #:wayland? wayland?
                                    #:disable-updater? disable-updater?
                                    #:application-directory application-directory
                                    #:origin-rpath? origin-rpath?
                                    ;; bag arguments 会作为代码嵌入 builder，
                                    ;; 裸列表会被当成函数调用（实证："binutils"
                                    ;; 不可 apply），必须显式 quote。
                                    #:rpath-exclude-inputs
                                    (list 'quote rpath-exclude-inputs)
                                    #:phases (or user-phases
                                                 '(@ (jeans build electron)
                                                     %standard-phases))
                                    #:modules (delete-duplicates
                                                 (append %electron-build-modules
                                                         (or user-modules '()))
                                                 equal?)
                                    #:imported-modules
                                    (delete-duplicates
                                     (append %electron-build-modules
                                             (or user-imported '())
                                             binary:%binary-build-system-modules)
                                     equal?))))))))

(define electron-build-system
  (build-system
    (name 'jeans-electron)
    (description "Electron prebuilt binary build system, thin layer over jeans-binary")
    (lower lower)))

;;; electron.scm ends here
