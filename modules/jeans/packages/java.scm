;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

;;; Java 生态包：Adoptium Temurin 预编译 JDK、JDK 驱动的语言服务器
;;; 与 OpenJFX SDK。（tools.scm/games.scm 迁入。）
;;;
;;; Wayland：mainline OpenJDK 的 AWT/Swing toolkit 到 26 仍然只有 X11，在
;;; Wayland 会话里靠 XWayland；纯 Wayland 的 WLToolkit 目前只在 JetBrains
;;; Runtime（Guix 的 jbr25，变量名 jbr25、包名 jbr）。JavaFX 则没有原生
;;; Wayland 后端：libglass.so 写死 GDK_BACKEND=x11，Prism 走 GLX，17/21/26
;;; 都只能 XWayland。所以本模块的 SDK 不负责 Wayland；Swing 包（logisim）
;;; 改用 jbr25 + -Dawt.toolkit.name=WLToolkit，JavaFX 包（hmcl、
;;; lr2oraja）只能等 JavaFX 上游；jdtls/kotlin-language-server 无窗口，不涉及。
;;;
;;; Temurin 包的三个通道特有事实：
;;;
;;; 1. guix refresh 的 github updater 不可用：tag 形如 jdk-21.0.13.1+2 /
;;;    jdk8u514-b01，首字符非数字即被 release->version 拒；URL 里 tag 的
;;;    “+” 要 URL-encode 成 %2B、资产文件名又把 “+” 换成 “_”（jdk8 连
;;;    build 号都在资产名外），updated-url 无从重建。四个包统一由
;;;    SPECIAL_UPDATERS 的 temurin handler（handlers/temurin_bin.py）负责，
;;;    refresh_exclude 里登记。
;;; 2. 不装 profile 顶层 bin/ 之外的包装：JDK 可执行文件靠
;;;    $ORIGIN/../lib RUNPATH 自定位，/proc/self/exe 指向符号链接解析后的
;;;    真实文件，patchelf 与 symlink 都不破坏定位（不属于自解包二进制）。
;;; 3. freetype 等字体栈由上游 bundled lib（soname 就是 libfreetype.so，
;;;    $ORIGIN 解析到自带副本）；系统侧真正的外部依赖只有 X11/ALSA/glibc
;;;    （jdk8 另需 libgcc_s）。

(define-module (jeans packages java)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix store)
  #:use-module (guix monads)
  #:use-module (guix profiles)            ; ca-certificate-bundle
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages)
  #:use-module (gnu packages backup)      ; libarchive (bsdtar 解 zip)
  #:use-module (gnu packages base)        ; glibc
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression) ; freetype (openjfx), unzip
  #:use-module (gnu packages curl)        ; curl
  #:use-module (gnu packages fontutils)   ; fontconfig
  #:use-module (gnu packages gcc)         ; gcc:lib
  #:use-module (gnu packages gl)          ; mesa (openjfx)
  #:use-module (gnu packages glib)        ; glib
  #:use-module (gnu packages gtk)         ; gtk+, cairo, gdk-pixbuf, pango (openjfx)
  #:use-module (gnu packages java)        ; openjdk (上游源码构建，jdtls 运行时)
  #:use-module (gnu packages libffi)      ; libffi (openjfx)
  #:use-module (gnu packages linux)       ; alsa-lib
  #:use-module (gnu packages nss)         ; nss-certs
  #:use-module (gnu packages python)      ; python (jdtls)
  #:use-module (gnu packages xorg)        ; libx11/libxext/libxi/libxrender/libxtst
  #:use-module (jeans build-system binary))

;;; make-temurin-bin：按主版本号生成 Eclipse Temurin 预编译 JDK 包。
;;;
;;; MAJOR 是 JDK 主版本号（8/17/21/25），VERSION 是 Guix version 字符串
;;; （jdk9+ 的 feature 版 "21.0.13.1"，jdk8 的 update 记法 "8u514"），BUILD 是
;;; Temurin 构建号字符串（jdk9+ 的 "2"，jdk8 的两位热修补号 "01"）。
;;; jdk9+ tag 为 jdk-<version>+<build>（“+” 在 URL 中编码为 %2B），资产名
;;; 把 “+” 换 “_”；jdk8 tag 为 jdk<version>-b<build>，资产名是
;;; 8u<update><build 两位>（无分隔）。
(define* (make-temurin-bin major version build hash)
  (let ((jdk8? (= major 8)))
    (package
      (name (string-append "temurin" (number->string major) "-bin"))
      (version version)
      (source
       (origin
         (method url-fetch)
         (uri (string-append
               "https://github.com/adoptium/temurin"
               (number->string major)
               "-binaries/releases/download/"
               (if jdk8?
                   (string-append "jdk" version "-b" build)
                   (string-append "jdk-" version "%2B" build))
               "/OpenJDK" (number->string major)
               "U-jdk_x64_linux_hotspot_"
               (if jdk8?
                   (string-append version "b" build)
                   (string-append version "_" build))
               ".tar.gz"))
         (sha256 (base32 hash))))
      (build-system binary-build-system)
      (supported-systems '("x86_64-linux"))
      (arguments
       (list
        #:unpack-method 'gnu-unpack
        #:app-dir "openjdk"
        #:install-plan #~'(("./" "lib/openjdk/"))
        ;; lib-dir（out/lib/openjdk）递归覆盖 bin/ 与 lib/ 下全部 ELF，
        ;; 上游 RPATH 的 $ORIGIN 段经 kept-rpath-entries 保留，无需再声明
        ;; patchelf-plan。
        #:modules '((jeans build binary)
                    (guix build utils)
                    ;; scandir 在 (ice-9 ftw)，不进列表即 Unbound variable。
                    (ice-9 ftw))
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'install 'link-java-binaries
              (lambda _
                (let ((lib-dir (string-append #$output "/lib/openjdk"))
                      (bin-out (string-append #$output "/bin")))
                  (mkdir-p bin-out)
                  ;; jdk8 的顶层 bin/java 与 jre/bin/java 逐字节相同（jre/bin
                  ;; 的其余条目是 pack200/rmid 等，顶层 bin 已全部覆盖），
                  ;; 无需补链。
                  (for-each (lambda (tool)
                              (symlink (string-append lib-dir "/bin/" tool)
                                       (string-append bin-out "/" tool)))
                            (scandir (string-append lib-dir "/bin")
                                     (lambda (entry)
                                       (not (member entry '("." ".."))))))))))))
      ;; 外部 NEEDED 实测并集（4 个版本同一份）：libc/libdl/librt/libpthread
      ;; 由标准 inputs 的 glibc 提供；X11 系供 libawt_xawt（Swing/AWT），
      ;; alsa-lib 供 libjsound。fontconfig/freetype 用 bundled 副本，不进 inputs。
      ;; jdk8 的若干 .so 直接 NEEDED libgcc_s.so.1，由 gcc:lib 提供。
      (inputs `(("alsa-lib" ,alsa-lib)
                ("gcc:lib" ,gcc "lib")
                ("glibc" ,glibc)
                ("libx11" ,libx11)
                ("libxext" ,libxext)
                ("libxi" ,libxi)
                ("libxrender" ,libxrender)
                ("libxtst" ,libxtst)))
      (home-page "https://adoptium.net/temurin/")
      (synopsis (string-append "Eclipse Temurin OpenJDK "
                               (number->string major)
                               " (prebuilt binary)"))
      (description "Eclipse Temurin is the Adoptium working group's prebuilt
OpenJDK distribution: a TCK-verified Java development kit and runtime built
from the OpenJDK sources.  This package provides the prebuilt binary.")
      ;; OpenJDK 上游是 GPLv2 + Classpath Exception；上游 Guix 的 openjdk
      ;; 同样以 gpl2+ 记账，保持一致。
      (license license:gpl2+))))

(define-public temurin8-bin
  (make-temurin-bin 8 "8u514" "01"
                    "15fhnmzsxj2xb7rj8bl82pyx9gn62zacsc4bj5nq080x91aaiv97"))

(define-public temurin17-bin
  (make-temurin-bin 17 "17.0.21.1" "2"
                    "1d7pwqjw3n90smrm1i0ilifiwciivg6kp4f9d3nblsnvnvmca2hb"))

(define-public temurin21-bin
  (make-temurin-bin 21 "21.0.13.1" "2"
                    "0bi2yry9rpgwga6mm627fjky2spjxzdqa7kj5cxnjykfmvwr72mv"))

(define-public temurin25-bin
  (make-temurin-bin 25 "25.0.5.1" "2"
                    "1h32bacs5rx0j43f61y8ij985giih9cm1yagnv8rpz1y5jr923vn"))

;;; OpenJFX 17 SDK (binary) — required by beatoraja for the JavaFX launcher.
;; JavaFX was removed from the JDK as of Java 11,
;; so it must be provided separately.
;; The pre-built native libraries (.so) depend on GTK3, GL, X11, etc.
;; We skip validate-runpath because patchelf-ing every JavaFX .so is impractical
;; and the library resolution happens at JVM level via --module-path.
(define-public openjfx17-sdk
  (package
    (name "openjfx17-sdk")
    (version "17.0.13")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://download2.gluonhq.com/openjfx/" version
             "/openjfx-" version "_linux-x64_bin-sdk.zip"))
       (sha256
        (base32 "16d1w8haw5mimrji7vpqg50g9hdn721jg68y10kil7c36ckyyc6h"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'none
      #:patchelf? #f
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build binary) %standard-phases)
          (replace 'unpack
            (lambda _
              (invoke "unzip" #$source)))
          (replace 'install
            (lambda _
              (let ((out #$output)
                    (sdk-dir (string-append "javafx-sdk-" #$version)))
                (copy-recursively (string-append sdk-dir "/lib")
                                  (string-append out "/lib"))))))))
    (native-inputs (list unzip))
    (inputs `(("gtk+" ,gtk+)
              ("gdk-pixbuf" ,gdk-pixbuf)
              ("glib" ,glib)
              ("pango" ,pango)
              ("cairo" ,cairo)
              ("freetype" ,freetype)
              ("fontconfig-minimal" ,fontconfig)
              ("libx11" ,libx11)
              ("libxrandr" ,libxrandr)
              ("libxrender" ,libxrender)
              ("libxtst" ,libxtst)
              ("libxxf86vm" ,libxxf86vm)
              ("mesa" ,mesa)
              ("libffi" ,libffi)
              ("alsa-lib" ,alsa-lib)
              ("gcc:lib" ,gcc "lib")))
    (home-page "https://openjfx.io/")
    (synopsis "OpenJFX 17 SDK (binary, Linux x86_64)")
    (description "This package provides the Gluon OpenJFX 17 SDK
for Linux x86_64, containing the JavaFX runtime libraries
(JARs and native .so files).")
    (license (license:non-copyleft "file://legal/javafx.base/LICENSE"))))

;;; OpenJFX 21 SDK (binary) — hmcl-bin 用。
;;;
;;; HMCL 3.17 的 HMCL/src/main/resources/assets/openjfx-dependencies.json 在
;;; JDK < 23 时选 org.openjfx:javafx-{base,graphics,controls}:21.0.8（classic），
;;; MAJOR 与 JDK 主版本必须配对，所以与 temurin21-bin 一起用。
;;;
;;; 与 openjfx17-sdk 同构：只装 SDK 的 lib/（模块 JAR + 原生 .so）；原生库
;;; 未 patchelf，GTK3/X11/GL/font 依赖由调用方 wrapper 的 LD_LIBRARY_PATH
;;; 解析（本包 inputs 只是记录实际链接集，并跟随手提供 GC root）。
(define-public openjfx21-sdk
  (package
    (name "openjfx21-sdk")
    (version "21.0.8")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://download2.gluonhq.com/openjfx/" version
             "/openjfx-" version "_linux-x64_bin-sdk.zip"))
       (sha256
        (base32 "0qmm0a2b44xqnmw0cg2jncai2jawkrbg4y4cbsva9d819qi30d90"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'none
      #:patchelf? #f
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build binary) %standard-phases)
          (replace 'unpack
            (lambda _
              (invoke "unzip" #$source)))
          (replace 'install
            (lambda _
              (copy-recursively (string-append "javafx-sdk-" #$version "/lib")
                                (string-append #$output "/lib")))))))
    (native-inputs (list unzip))
    (supported-systems '("x86_64-linux"))
    (inputs `(("gtk+" ,gtk+)
              ("gdk-pixbuf" ,gdk-pixbuf)
              ("glib" ,glib)
              ("pango" ,pango)
              ("cairo" ,cairo)
              ("freetype" ,freetype)
              ("fontconfig-minimal" ,fontconfig)
              ("libx11" ,libx11)
              ("libxrandr" ,libxrandr)
              ("libxrender" ,libxrender)
              ("libxtst" ,libxtst)
              ("libxxf86vm" ,libxxf86vm)
              ("mesa" ,mesa)
              ("libffi" ,libffi)
              ("alsa-lib" ,alsa-lib)
              ("gcc:lib" ,gcc "lib")))
    (home-page "https://openjfx.io/")
    (synopsis "OpenJFX 21 SDK (binary, Linux x86_64)")
    (description "This package provides the Gluon OpenJFX 21 SDK
for Linux x86_64, containing the JavaFX runtime libraries
(JARs and native .so files).")
    (license (license:non-copyleft "file://legal/javafx.base/LICENSE"))))

;;; curl-url-fetch：origin 下载 method，用 curl 替代内置下载器抓取。
;;;
;;; download.eclipse.org 现在经由代理层返回 "Cache-Control: private,
;;; max-age=8m, no-transform"（max-age 按 RFC 9111 应为非负整数秒，8m 非法），
;;; 而 guile >= 3.0.10 为 Cache-Control 声明了严格解析器，内置 url-fetch
;;; 走 Guile HTTP 客户端，直接以 "Bad non-negative-integer header component:
;;; 8m" 拒绝下载。jdtls 的发行 tarball 只在 download.eclipse.org 独家分发
;;; （不在 Eclipse 镜像网络内），只能换用对响应头宽容的 curl；完整性仍由
;;; fixed-output derivation 的 sha256 校验保证。构建沙箱不一定挂宿主的
;;; /etc/ssl/certs（daemon 未配置 chroot-directory 时就没有），CA 用
;;; ca-certificate-bundle derivation 自带，不依赖宿主环境。
(define* (curl-url-fetch url hash-algo hash
                         #:optional name
                         #:key (system (%current-system))
                         (guile (default-guile)))
  (define file-name (basename url))
  (mlet %store-monad ((guile (package->derivation guile system))
                      (ca-bundle (ca-certificate-bundle
                                  (packages->manifest (list nss-certs))
                                  system)))
    (gexp->derivation (or name file-name)
      (with-imported-modules '((guix build utils))
        #~(begin
            (use-modules (guix build utils))
            (invoke (string-append #$curl "/bin/curl")
                    "--fail" "--location" "--retry" "3" "--retry-delay" "2"
                    ;;  daemon 环境里的 127.0.0.1 proxy 在构建 chroot 内不可达，
                    ;;  曾让本 fetcher 连续 3 次 135s 超时（issue #115）。
                    "--noproxy" "*"
                    "--output" #$output
                    "--cacert"
                    (string-append #$ca-bundle
                                   "/etc/ssl/certs/ca-certificates.crt")
                    #$url)))
      #:system system
      #:guile-for-build guile
      #:hash-algo hash-algo
      #:hash hash
      #:local-build? #t
      ;; curl 已用 --noproxy 忽略代理；只泄漏 locale，避免相对 chroot
      ;; 无意义的 127.0.0.1 proxy 变量继续干扰构建。
      #:leaked-env-vars '("LC_ALL" "LC_MESSAGES" "LANG"))))

;;; jdtls: Eclipse JDT Language Server 预编译发行包（Java，无 ELF）。
;;; 已迁移到 binary-build-system：chmod/symlink 小 phase；无 ELF 故
;;; #:patchelf? #f。unpack 必须自定义：milestones tarball 无单顶层目录
;;; （bin/、plugins/ 等直接在顶层），gnu unpack「进入第一个子目录」的行为
;;; 会误入 bin/，与 install-plan 的顶层相对路径错位。
(define-public jdtls-bin
  (package
    (name "jdtls-bin")
    (version "1.64.0")
    (source
     (origin
       (method curl-url-fetch)
       (uri (string-append
             "https://download.eclipse.org/jdtls/milestones/"
             version
             "/jdt-language-server-"
             version
             "-202612071418.tar.gz"))
       (sha256
        (base32 "1zgnppggbbxqibclpq0rv84fvwvvy2yfizbbcxrnhrwwck2cn89n"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan
      #~'(("bin" "share/jdtls/bin")
          ("plugins" "share/jdtls/plugins")
          ("features" "share/jdtls/features")
          ("config_linux" "share/jdtls/config_linux")
          ("config_ss_linux" "share/jdtls/config_ss_linux"))
      #:patchelf? #f
      #:wrap-plan
      #~'(("share/jdtls/bin/jdtls"
           ("PATH" ":" prefix
            (#$(file-append openjdk "/bin")
             #$(file-append python "/bin")))
           ("JAVA_HOME" = (#$(file-append openjdk)))))
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda _
              ;; milestones tarball 无单顶层目录，解到构建目录顶层即可；
              ;; 基座 gnu unpack 会误入第一个子目录 bin/（见包前注释）。
              (invoke "tar" "xzf" #$source)))
          (add-after 'install 'chmod-and-link
            (lambda _
              (chmod (string-append #$output "/share/jdtls/bin/jdtls")
                     #o755)
              (mkdir-p (string-append #$output "/bin"))
              (symlink (string-append #$output "/share/jdtls/bin/jdtls")
                       (string-append #$output "/bin/jdtls")))))))
    (inputs `(("openjdk" ,openjdk)
              ("python" ,python)
              ("bash-minimal" ,bash-minimal)))
    (synopsis "Java language server")
    (description "The Eclipse JDT Language Server is a Java-specific
implementation of the Language Server Protocol.  It can be used with any
editor that supports the protocol to provide Java language features.")
    (home-page "https://github.com/eclipse-jdtls/eclipse.jdt.ls")
    ;; Eclipse JDT LS is EPL-2.0, not Expat.
    (license license:epl2.0)))

;;; kotlin-language-server：fwcd/kotlin-language-server 预编译 zip
;;; (server/lib) plus a Gradle-generated launcher that resolves java through
;;; JAVA_HOME or PATH.  The whole server/ tree is installed under
;;; lib/kotlin-language-server so the launcher's APP_HOME-relative jar lookup
;;; keeps working; the shell launcher is rewritten to the store bash with an
;;; absolute JAVA_HOME.
(define-public kotlin-language-server
  (package
    (name "kotlin-language-server")
    (version "1.3.13")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/fwcd/kotlin-language-server/releases/"
             "download/" version "/server.zip"))
       (sha256
        (base32 "1lmnv6r4x8mhk28bh9bwrn244slcknyp2q83d5w7qc3v10fxgrsg"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'bsdtar
      #:install-plan
      #~'(("server/" "lib/kotlin-language-server/"))
      #:patchelf? #f
      #:wrap? #f
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda _
              (let* ((real (string-append
                            #$output
                            "/lib/kotlin-language-server/bin/kotlin-language-server"))
                     (bin (string-append #$output "/bin/kotlin-language-server")))
                (substitute* real
                  (("^#!/bin/sh")
                   (string-append "#!"
                                  #$(file-append bash-minimal "/bin/bash"))))
                (chmod real #o555)
                (mkdir-p (dirname bin))
                (call-with-output-file bin
                  (lambda (port)
                    (display (string-append
                              "#!" #$(file-append bash-minimal "/bin/bash") "\n"
                              "export JAVA_HOME=" #$(file-append openjdk21 "/")
                              "\n"
                              "exec " real " \"$@\"\n")
                             port)))
                (chmod bin #o555)))))))
    (native-inputs (list libarchive))
    ;; 1.3.13 内置的 IntelliJ JavaVersion.parse 解析不了 JDK 25 的版本串
    ;; （IllegalArgumentException: 25.0.2），必须用 JDK 21。
    (inputs (list openjdk21 bash-minimal))
    (properties '((upstream-name . "kotlin-language-server")))
    (home-page "https://github.com/fwcd/kotlin-language-server")
    (synopsis "Kotlin code completion and diagnostics over the Language Server Protocol")
    (description
     "Kotlin Language Server implements the Language Server Protocol for
Kotlin, providing completion, diagnostics, hover information, formatting and
navigation for any editor or IDE that speaks LSP.  This package installs the
upstream prebuilt server distribution.")
    (license license:expat)))

;;; java-analyzer：l0ng-ai/java-analyzer，用 Rust 重写的 Java 语言服务器
;;; （MIT）。上游 release 提供 gzip 压缩的裸 ELF（java-analyzer-linux-
;;; x86_64.gz）；源码是多 crate Rust workspace，依赖树大，本通道按预编译
;;; -bin 打包。二进制动态链接 glibc/libgcc_s/libm，无同目录资源与 .so，
;;; 直接装 bin/ 并 patchelf（interpreter + RPATH）。
;;;
;;; 上游无遥测、无应用内自更新；导入工程时按需调用 Maven/Gradle 与系统
;;; JDK（JAVA_HOME 或 java-analyzer.toml 的 jdkHome），因此不把 JDK 列为
;;; 依赖，由用户在运行环境提供。
(define-public java-analyzer-bin
  (package
    (name "java-analyzer-bin")
    (version "0.3.30")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/l0ng-ai/java-analyzer/releases/download/v"
             version "/java-analyzer-linux-x86_64.gz"))
       (sha256
        (base32 "14ny20bpsfw4dg36ksb5j45yzn7z5sva0mm0z2pzh1bvwaig5dw8"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'none
      #:install-plan
      #~'(("java-analyzer" "bin/java-analyzer"))
      #:patchelf-plan
      #~'(("bin/java-analyzer"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              (copy-file source "java-analyzer.gz")
              (invoke "gzip" "-d" "java-analyzer.gz")
              (chmod "java-analyzer" #o755))))))
    (native-inputs (list gzip))
    (inputs
     `(("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")))
    (properties `((upstream-name . "java-analyzer")))
    (home-page "https://github.com/l0ng-ai/java-analyzer")
    (synopsis "Java language server written in Rust")
    (description
     "java-analyzer is a Java language server implemented in Rust.  It parses
Java 8 through 25, resolves names and types incrementally, imports Maven and
Gradle projects, and speaks LSP over stdio for completion, diagnostics,
navigation and refactoring.  The same binary also provides a Debug Adapter
Protocol server.  A JDK is required at runtime; the server finds it through
JAVA_HOME or the jdkHome setting.  This package installs the upstream
prebuilt Linux release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))
