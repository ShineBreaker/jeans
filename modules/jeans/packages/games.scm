;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;; SPDX-FileCopyrightText: 2025 dan <i@dan.games>
;;; SPDX-FileCopyrightText: 2025 aurtzy <aurtzy@gmail.com>
;;; SPDX-FileCopyrightText: 2025 Demis Balbach <db@minikn.xyz>
;;; SPDX-FileCopyrightText: 2025 Zhu Zihao <all_but_last@163.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; gamescope 及其四个钉住依赖（libliftoff/reshade/vkroots/wlroots-for-gamescope）
;;; 的包定义移植自 Guix 上游 bug#70493 v2（dan、aurtzy、Demis Balbach）：
;;; https://issues.guix.gnu.org/70493 。版本与四个依赖的 commit 已更新到
;;; gamescope 3.17.0 的 gitlink，并补了 glm 的 subproject 与 --wrap-mode /
;;; enable_tests 的调整。
;;;
;;; hmcl-bin 移植自 guixcn-channel 的 hmcl（Zhu Zihao，GPL-3.0-or-later）：
;;; https://codeberg.org/guixcn/guix-channel/src/branch/master/modules/guixcn/packages/games.scm
;;; 上游 Todo 所说“使用系统 JavaFX”在此完成——原先它靠 Maven 提供的 JAR 占位，
;;; 本通道改用自建的 openjfx21-sdk。

(define-module (jeans packages games)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-26)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module ((nonguix licenses) #:prefix license:)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages bootstrap)
  #:use-module (gnu packages build-tools)  ; ninja
  #:use-module (gnu packages commencement)
  #:use-module (gnu packages cmake)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages fonts)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gcc)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages golang)       ; go-1.27
  #:use-module (gnu packages golang-build) ; go-github-com-google-uuid
  #:use-module (gnu packages golang-maths) ; bigfft, mathutil
  #:use-module (gnu packages benchmark)
  #:use-module (gnu packages ghostscript)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages java)
  #:use-module (gnu packages kerberos)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages gnuzilla)
  #:use-module (gnu packages gstreamer)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages icu4c)
  #:use-module (gnu packages image)
  #:use-module (gnu packages imagemagick)
  #:use-module (gnu packages instrumentation)
  #:use-module (gnu packages libevent)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages libusb)
  #:use-module (gnu packages linphone)
  #:use-module (gnu packages lua)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages maths)
  #:use-module (gnu packages nss)
  #:use-module (gnu packages pciutils)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages python)
  #:use-module (gnu packages pulseaudio)
  #:use-module (gnu packages sdl)
  #:use-module (gnu packages security-token)
  #:use-module (gnu packages stb)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages video)
  #:use-module (gnu packages vulkan)
  #:use-module (gnu packages web)
  #:use-module (gnu packages window-management)
  #:use-module (gnu packages webkit)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xml)
  #:use-module (gnu packages xorg)
  #:use-module (guix build utils)
  #:use-module (guix build-system cargo)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system go)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system meson)
  #:use-module (guix build-system trivial)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (jeans build-system binary)
  #:use-module (jeans packages golang)
  #:use-module (jeans packages java)          ; openjfx17-sdk
  #:use-module (jeans packages hardware)
  #:use-module (jeans packages tools))      ; bun-bin

;;; HMCL 上游只发一个 universal jar，其中不含 JavaFX。EntryPoint 先试加载
;;; javafx.application.Application：不可用时 SelfDependencyPatcher 按 JDK 主版本
;;; 从 Maven Central/腾讯镜像下载 JavaFX（JDK < 23 选 21.0.8）到
;;; HMCL_DEPENDENCIES_DIR 再挂进 classloader。本包因此用系统 openjfx21-sdk 走
;;; --module-path（21.0.8 与上游 openjfx-dependencies.json 的 classic 版一致），
;;; 首次启动不联网；JDK 用 temurin21-bin（3.17.3 的
;;; MINIMUM_REQUIRED_JAVA_VERSION 是 17，JavaFX 21 与 JDK 21 配对）。
;;;
;;; 应用内更新：Launcher 启动时无条件调 UpdateChecker.init()（只读 GET，上游没有
;;; 环境变量或系统属性开关），只有用户点“更新”才走 UpdateHandler 替换 jar；store
;;; 只读下替换必然失败，故不存在会生效的自更新，版本由本仓库 auto-update CI 推进。
;;; HMCL 没有遥测实现（countly 目录只剩本地崩溃报告窗口），通用遥测/自更新关闭
;;; 变量留在 wrapper 里对它无副作用，所以不为 #:telemetry-opt-out? 写例外。
;;;
;;; jar 未做任何修改：IntegrityChecker 校验 jar 内的 hmcl_signature 通过后才认定
;;; official，否则 Microsoft 登录页会弹“非官方构建”警告。
;;;
;;; 许可：GPL-3.0-or-later，另加 GPLv3 第 7 节的附加条款（分发修改版时必须改名
;;; 或改版本号、不得移除软件内版权声明，见仓库 LICENSE 末尾 “Additional Terms for
;;; Hello Minecraft! Launcher”）。本包分发的是未经修改的官方 jar，两条均不触发。
;;;
;;; Wayland：JavaFX 17/21（直到 26）没有原生 Wayland 后端，上游只支持 XWayland。
;;; glass 用 GTK3，但 libglass.so 里写死 GDK_BACKEND=x11，Prism 走 GLX
;;; （X11GLFactory），所以窗口是 X11 toplevel；GDK_BACKEND=wayland 和
;;; -D 参数都改不了。HMCL 与 lr2oraja-endlessdream-bin 都因此跑在 XWayland 上。
;;; 原生 Wayland 的 AWT toolkit（WLToolkit）只在 JetBrains Runtime 里，且只
;;; 作用于 Swing/AWT，不改变 JavaFX；Swing 包的用法见 tools.scm 的
;;; logisim-evolution-bin。
(define-public hmcl-bin
  (package
    (name "hmcl-bin")
    (version "3.17.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/HMCL-dev/HMCL/releases/download/v"
             version "/HMCL-" version ".jar"))
       (sha256
        (base32 "0jlawpxhds5k7vd0fas09hmyixa1ssrhxvzvrwww2lgp0ihcpfw1"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'none
      #:install-plan #~'()
      #:patchelf? #f
      #:wrap? #f
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build binary) %standard-phases)
          (delete 'unpack)
          (replace 'install
            (lambda _
              (let* ((out #$output)
                     (share (string-append out "/share/hmcl"))
                     (jar (string-append share "/HMCL-" #$version ".jar"))
                     (bin (string-append out "/bin"))
                     (wrapper (string-append bin "/hmcl")))
                (mkdir-p share)
                (copy-file #$source jar)
                (mkdir-p bin)
                ;; 数据目录与上游 .deb 的 /usr/bin/hmcl-stable 取值一致：
                ;; HMCL_USER_HOME 默认 ${XDG_DATA_HOME:-~/.local/share}/hmcl。
                ;; 上游启动器先 cd "$HOME"，这里照做，避免相对路径落到调用目录。
                (call-with-output-file wrapper
                  (lambda (port)
                    (format port "#!~a/bin/bash~%" #$bash-minimal)
                    (format port
                            (string-append
                             "if [ -n \"${HOME:-}\" ]; then cd \"$HOME\" || exit 1; fi~%"
                             "if [ -z \"${HMCL_USER_HOME:-}\" ]; then~%"
                             "  if [ -z \"${XDG_DATA_HOME:-}\" ]; then~%"
                             "    export HMCL_USER_HOME=\"$HOME/.local/share/hmcl\"~%"
                             "  else~%"
                             "    export HMCL_USER_HOME=\"$XDG_DATA_HOME/hmcl\"~%"
                             "  fi~%"
                             "fi~%"
                             "export HMCL_LOCAL_HOME=\"${HMCL_LOCAL_HOME:-"
                             "$HMCL_USER_HOME/local-stable}\"~%"
                             "export HMCL_DEPENDENCIES_DIR=\"${HMCL_DEPENDENCIES_DIR:-"
                             "$HMCL_USER_HOME/dependencies}\"~%"))
                    ;; JVM 参数取上游 HMCL-x.y.z.sh 的默认值，HMCL_JAVA_OPTS 可覆盖。
                    (format port
                            (string-append
                             "HMCL_VM_OPTIONS=\"${HMCL_JAVA_OPTS:--XX:MinHeapFreeRatio=5"
                             " -XX:MaxHeapFreeRatio=15 -XX:G1PeriodicGCInterval=900000"
                             " -XX:G1PeriodicGCSystemLoadThreshold=0.6"
                             " -XX:+UseStringDeduplication}\"~%"))
                    ;; -jar 让 manifest 里的 Add-Opens 生效（HMCL 需要打开
                    ;; javafx.* 与 jdk.attach 的内部包）；JavaFX 只需求上游
                    ;; 自己也会补的 base/graphics/controls 三个模块。
                    (format port
                            (string-append
                             "exec ~a/bin/java $HMCL_VM_OPTIONS \\~%"
                             "  --module-path ~a/lib \\~%"
                             "  --add-modules javafx.controls \\~%"
                             "  -jar ~a \"$@\"~%")
                            #$temurin21-bin #$openjfx21-sdk jar)))
                (chmod wrapper #o755)
                ;; 图标取自 jar 内的 assets/img/icon@8x.png（256x256）。
                (invoke "unzip" "-o" #$source "assets/img/icon@8x.png"
                        "-d" ".")
                (let ((icon-dir (string-append out
                                               "/share/icons/hicolor/256x256/apps"))
                      (apps (string-append out "/share/applications")))
                  (mkdir-p icon-dir)
                  (copy-file "assets/img/icon@8x.png"
                             (string-append icon-dir "/hmcl.png"))
                  (mkdir-p apps)
                  (call-with-output-file (string-append apps "/hmcl.desktop")
                    (lambda (port)
                      (format port
                              (string-append
                               "[Desktop Entry]~%"
                               "Type=Application~%"
                               "Name=HMCL~%"
                               "GenericName=Minecraft Launcher~%"
                               "Comment=Hello Minecraft! Launcher~%"
                               "Exec=~a/bin/hmcl~%"
                               "Icon=hmcl~%"
                               "Terminal=false~%"
                               "StartupNotify=false~%"
                               "Categories=Game;~%"
                               "Keywords=mc;minecraft;hmcl;~%"
                               "StartupWMClass=org.jackhuang.hmcl.Launcher~%")
                              out)))))))
          (add-after 'install 'wrap-hmcl
            (lambda* (#:key inputs #:allow-other-keys)
              ;; gcc:lib 用 assoc-ref inputs 取“lib”输出：this-package-input
              ;; 只按 label 取包，拿到的是 gcc 的 “out”（没有 /lib）。
              (let ((wrapper (string-append #$output "/bin/hmcl"))
                    (lib-dirs
                     (list (string-append #$openjfx21-sdk "/lib")
                           (string-append #$gtk+ "/lib")
                           ;; libglassgtk3 直接 NEEDED libatk-1.0.so.0（该
                           ;; Guix 里由 at-spi2-core 提供）；gtk+ 的 RUNPATH
                           ;; 不会作用于引用它的对象。
                           (string-append #$at-spi2-core "/lib")
                           (string-append #$gdk-pixbuf "/lib")
                           (string-append #$glib "/lib")
                           (string-append #$pango "/lib")
                           (string-append #$cairo "/lib")
                           (string-append #$freetype "/lib")
                           (string-append #$fontconfig "/lib")
                           (string-append #$libx11 "/lib")
                           (string-append #$libxrandr "/lib")
                           (string-append #$libxrender "/lib")
                           (string-append #$libxtst "/lib")
                           (string-append #$libxxf86vm "/lib")
                           (string-append #$mesa "/lib")
                           (string-append #$libffi "/lib")
                           (string-append #$alsa-lib "/lib")
                           (string-append (assoc-ref inputs "gcc:lib")
                                          "/lib"))))
                (wrap-program wrapper
                  `("LD_LIBRARY_PATH" ":" prefix ,lib-dirs)
                  `("XDG_DATA_DIRS" ":" prefix
                    (,(string-append #$output "/share")
                     ,(string-append #$gdk-pixbuf "/share")
                     ,(string-append #$gtk+ "/share"))))))))))
    (native-inputs (list unzip))
    (supported-systems '("x86_64-linux"))
    (inputs `(("temurin21-bin" ,temurin21-bin)
              ("openjfx21-sdk" ,openjfx21-sdk)
              ("bash-minimal" ,bash-minimal)
              ("gtk+" ,gtk+)
              ("at-spi2-core" ,at-spi2-core)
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
    (properties `((upstream-name . "HMCL")))
    (home-page "https://hmcl.huangyuhui.net/")
    (synopsis "Multi-functional cross-platform Minecraft launcher")
    (description
     "HMCL (Hello Minecraft! Launcher) is a free, cross-platform Minecraft
launcher.  It manages game instances and mods, installs mod loaders (Forge,
NeoForge, Fabric, Quilt, LiteLoader, OptiFine) and modpacks, downloads Java
runtimes and game assets, and supports Microsoft and third-party accounts.

Game data, settings and logs live under @file{~/.local/share/hmcl} (or the
HMCL_USER_HOME environment variable) so the launcher needs no write access to
the store.")
    (license license:gpl3+)))

(define-public lr2oraja-endlessdream-bin
  (package
    (name "lr2oraja-endlessdream-bin")
    (version "0.4.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/seraxis/lr2oraja-endlessdream/"
             "releases/download/v" version
             "/lr2oraja-0.8.8-endlessdream-linux-" version ".jar"))
       (sha256
        (base32 "13njyxgav869i4i0xrkk1iqgplvmp09dbx5ywz2m1hz1aniwq8sn"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'none
      #:install-plan #~'()
      #:patchelf? #f
      #:wrap? #f
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build binary) %standard-phases)
          (delete 'unpack)
          (replace 'install
            (lambda _
              (let* ((out #$output)
                     (share (string-append out "/share/lr2oraja-endlessdream"))
                     (bin (string-append out "/bin"))
                     (jfx-lib (string-append #$openjfx17-sdk "/lib")))
                ;; Install only the fork JAR.
                (mkdir-p share)
                (copy-file #$source (string-append share "/beatoraja.jar"))
                (mkdir-p bin)
                (let ((wrapper (string-append bin "/lr2oraja-endlessdream")))
                  (call-with-output-file wrapper
                    (lambda (port)
                      (format port "#!~a/bin/bash~%" #$bash-minimal)
                      (format port
                              (string-append
                               "DATA_DIR=\"${XDG_DATA_HOME:-$HOME/.local/"
                               "share}/lr2oraja-endlessdream\"~%"))
                      ;; Ensure essential writable directories exist.
                      (format port
                              (string-append
                               "mkdir -p \"$DATA_DIR/table\" "
                               "\"$DATA_DIR/skin/default\" || exit 1~%"))
                      ;; The ImGui mod menu loads VL-Gothic-Regular.ttf from
                      ;; skin/default/.  Symlink it from font/ when the user
                      ;; has extracted the base distribution but hasn't placed
                      ;; the font manually.
                      (format port
                              (string-append
                               "if [ -f \"$DATA_DIR/font/"
                               "VL-Gothic-Regular.ttf\" ] && "
                               "[ ! -e \"$DATA_DIR/skin/default/"
                               "VL-Gothic-Regular.ttf\" ]; then~%"))
                      (format port
                              (string-append
                               "  ln -sf \"$DATA_DIR/font/"
                               "VL-Gothic-Regular.ttf\" "
                               "\"$DATA_DIR/skin/default/"
                               "VL-Gothic-Regular.ttf\"~%"))
                      (format port "fi~%")
                      (format port "cd \"$DATA_DIR\" || exit 1~%")
                      (format port "exec ~a/bin/java \
-Xms1g -Xmx4g \
-Dsun.java2d.opengl=true \
-Dawt.useSystemAAFontSettings=on \
-Dswing.aatext=true \
--module-path ~a \
--add-modules javafx.controls,javafx.fxml,javafx.web \
-jar ~a/share/lr2oraja-endlessdream/beatoraja.jar \"$@\"~%"
                              #$openjdk17 jfx-lib out)))
                  (chmod wrapper #o755))
                ;; Desktop entry for application menu.
                (let ((apps (string-append out "/share/applications")))
                  (mkdir-p apps)
                  (call-with-output-file
                      (string-append apps "/lr2oraja-endlessdream.desktop")
                    (lambda (port)
                       (format port
                        "[Desktop Entry]~@
                         Name=LR2oraja Endless Dream~@
                         Comment=Community fork of beatoraja with QoL patches~@
                         Exec=~a/bin/lr2oraja-endlessdream~@
                         Terminal=false~@
                         Type=Application~@
                         Categories=Game;ArcadeGame;~%"
                        out)))))))
          (add-after 'install 'wrap-beatoraja
            (lambda _
              (let ((wrapper
                      (string-append #$output "/bin/lr2oraja-endlessdream"))
                    (jfx-lib
                      (string-append #$openjfx17-sdk "/lib"))
                    (lib-dirs
                      (list (string-append #$gtk+ "/lib")
                            (string-append #$gdk-pixbuf "/lib")
                            (string-append #$glib "/lib")
                            (string-append #$pango "/lib")
                            (string-append #$cairo "/lib")
                            (string-append #$freetype "/lib")
                            (string-append #$fontconfig "/lib")
                            (string-append #$libx11 "/lib")
                            (string-append #$libxrandr "/lib")
                            (string-append #$libxrender "/lib")
                            (string-append #$libxtst "/lib")
                            (string-append #$libxxf86vm "/lib")
                            (string-append #$mesa "/lib")
                            (string-append #$libffi "/lib")
                            (string-append #$alsa-lib "/lib")
                            (string-append #$(this-package-input "gcc:lib") "/lib"))))
                (wrap-program wrapper
                  `("LD_LIBRARY_PATH" ":" prefix
                    ,(cons jfx-lib lib-dirs))
                  `("XDG_DATA_DIRS" ":" prefix
                    (,(string-append #$output "/share")
                     ,(string-append #$gdk-pixbuf "/share")
                     ,(string-append #$gtk+ "/share"))))))))))
    (inputs `(("openjdk" ,openjdk17)
              ("openjfx17-sdk" ,openjfx17-sdk)
              ("bash-minimal" ,bash-minimal)
              ("gtk+" ,gtk+)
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
    (properties `((upstream-name . "lr2oraja")))
    (home-page "https://github.com/seraxis/lr2oraja-endlessdream")
    (synopsis "Community fork of beatoraja BMS rhythm game with QoL improvements")
    (description "LR2oraja Endless Dream is a community fork and drop-in
replacement for beatoraja, a cross-platform BMS rhythm game based on
Java and libGDX.  It integrates quality of life patches including an
in-game song downloader, osu file support, built-in mod menu, improved
graphics backends, and faster table processing.

Users must extract the official beatoraja 0.8.8 distribution into
@file{~/.local/share/lr2oraja-endlessdream/} so that the game can find
fonts, IR jars, and other assets at runtime.  The game requires OpenGL
3.1+ and Java 17.")
    (license license:gpl3+)))

;; osu!lazer 及其 fork 的 AppImage 通用打包模板。上游布局同构：usr/bin 的
;; .NET apphost + dll + 自带 native 库（含 UpdateNix 更新器、dlopen 探测
;; Ubuntu 旧 soname 的 .NET/HidSharp），usr/share 的 hicolor 图标与根部
;; desktop。fork 之间只有仓库/资产/入口名/元数据不同，共同处理：
;; - fix-so 补 liblttng-ust.so.0 / libudev.so.0（Guix 只提供 .so.1）；
;; - wrapper 设 OSU_EXTERNAL_UPDATE_PROVIDER 禁用应用内自我更新（store
;;   只读必然失败），并把应用 libdir 与 ALSA/PulseAudio 加入
;;   LD_LIBRARY_PATH；包内自带 libfreetype.so 时额外 LD_PRELOAD，供
;;   libplutosvgft 之类未声明 DT_NEEDED 的库解析符号；
;; - 上游 hicolor 图标与 Icon= 硬编码 osu，重命名为应用名（BINARY 去掉
;;   尾部 !）：多个 lazer 系包同装一个 profile 时不再互相覆盖图标；
;;   图标为 .ico 时（g0v0）先转最大帧 png——hicolor 查找不认 .ico；
;; - 安装 opentabletdriver 的 udev 规则（数位板权限）。
;;
;; 可选参数：APP-NAME 覆盖由 BINARY 推导的应用名；INSTALL-UPSTREAM-SHARE?
;; 为 #f 时跳过 AppImage 的 usr/share；EXTRA-INSTALL-PLAN / EXTRA-INPUTS /
;; EXTRA-NATIVE-INPUTS / EXTRA-WRAPPER-ARGS 供 fork 追加安装项、依赖和
;; wrapper 环境变量。
;; upstream-name 取应用名，须与 release 资产文件名的版本前缀一致，否则
;; guix refresh 报 no updater。
(define* (osu-lazer-appimage-package name version hash
                                     #:key repo tag-prefix asset
                                     binary desktop
                                     (app-name (string-trim-right binary #\!))
                                     (install-upstream-share? #t)
                                     (extra-install-plan '())
                                     (extra-inputs '())
                                     (extra-native-inputs '())
                                     (extra-wrapper-args #~'())
                                     home-page synopsis description
                                     (license license:expat))
  (let ((app app-name))
    (package
      (name name)
      (version version)
      (source
       (origin
        (method url-fetch)
        (uri (string-append repo "/releases/download/"
                            tag-prefix version "/" asset))
        (sha256 (base32 hash))))
      (build-system binary-build-system)
      (supported-systems '("x86_64-linux"))
      (arguments
       (list
        #:unpack-method 'appimage-7z
        #:install-plan
        ;; 计划值须以 #~(list ...) 在构建期求值：宿主侧裸列表经 gexp
        ;; 序列化会变成 builder 里的待求值代码（"Wrong type to apply"）。
        #~(quote #$(append
                    (if install-upstream-share?
                        '(("usr/share/" "share/"))
                        '())
                    (list (list "usr/bin/"
                                (string-append "lib/" app "/"))
                          (list desktop "share/applications/"))
                    extra-install-plan))
        ;; 资源根是 lib/<app>（derivation 名去版本得 <name>，对不上），
        ;; 必须显式指定，否则 RPATH 缺第一项。
        #:app-dir app
        ;; RPATH 自动取 lib-dir + 全部 inputs 的 /lib。
        #:patchelf-plan
        #~(list #$(string-append "lib/" app))
        ;; Exec 显式指到 bin/<binary>；Icon 改写为应用名（配合重命名）。
        ;; DESKTOP 条目是输出内路径，EXEC/ICON 分别为输出内路径与图标名。
        #:desktop-files
        #~(list (list (string-append "share/applications/" #$desktop)
                      #$(string-append "bin/" binary)
                      #$app))
        #:modules '((guix build utils))
        #:phases
        #~(modify-phases %standard-phases
            ;; g0v0 类 fork 的图标是 .ico（位图混进 scalable/），hicolor
            ;; 查找只认 png/svg 后缀；取最大帧转 png（ico 帧按尺寸升序
            ;; 排列，负索引即末帧）。与 rebrand-icon 同锚 'unpack，后写
            ;; 先执行：万一哪个 fork 的 .ico 叫 osu.ico，展开出的
            ;; osu.png 仍会被 rebrand-icon 重命名为应用名。
            (add-after 'unpack 'rebrand-icon
              (lambda _
                (when (directory-exists? "usr/share/icons")
                  (for-each
                   (lambda (png)
                     (rename-file png
                                  (string-append (dirname png) "/"
                                                 #$app ".png")))
                   (find-files "usr/share/icons" "^osu\\.png$")))))
            (add-after 'unpack 'convert-ico-icon
              (lambda _
                (when (directory-exists? "usr/share/icons")
                  (for-each
                   (lambda (ico)
                     (let ((dir "usr/share/icons/hicolor/256x256/apps"))
                       (mkdir-p dir)
                       (invoke "convert"
                               (string-append ico "[-1]")
                               (string-append dir "/"
                                              (basename ico ".ico") ".png"))
                       (delete-file ico)))
                   (find-files "usr/share/icons" "\\.ico$")))))
            ;; 7z 解包由基座承担；删掉不需安装的更新器。
            (add-after 'unpack 'remove-unused-files
              (lambda _
                (when (file-exists? "usr/bin/UpdateNix")
                  (delete-file "usr/bin/UpdateNix"))))
            (add-after 'patchelf 'wrap-program
              (lambda* (#:key inputs #:allow-other-keys)
                (let* ((bin (string-append #$output "/lib/" #$app "/"
                                           #$binary))
                       (wrapper (string-append #$output "/bin/" #$binary))
                       (libdir (string-append #$output "/lib/" #$app))
                       (freetype (string-append libdir "/libfreetype.so"))
                       (native-libdirs
                        (map (lambda (name)
                               (string-append (assoc-ref inputs name) "/lib"))
                             '("alsa-lib" "pulseaudio"))))
                  (mkdir-p (dirname wrapper))
                  (symlink bin wrapper)
                  (apply wrap-program wrapper
                         (append
                          (list
                           `("OSU_EXTERNAL_UPDATE_PROVIDER" = ("1"))
                           `("LD_LIBRARY_PATH" prefix
                             (,libdir ,@native-libdirs)))
                          (if (file-exists? freetype)
                              (list `("LD_PRELOAD" prefix (,freetype)))
                              '())
                          #$extra-wrapper-args)))))
            (add-after 'wrap-program 'fix-so
              (lambda _
                (symlink #$(file-append lttng-ust
                                        "/lib/liblttng-ust.so")
                         (string-append #$output "/lib/" #$app
                                        "/liblttng-ust.so.0"))
                (symlink #$(file-append eudev "/lib/libudev.so.1")
                         (string-append #$output "/lib/" #$app
                                        "/libudev.so.0"))))
            (add-after 'wrap-program 'make-files-executable
              (lambda _
                (let ((lib-dir (string-append #$output "/lib/" #$app)))
                  (map (lambda (file) (chmod file #o555))
                       (cons* (string-append lib-dir "/" #$binary)
                              (append (find-files lib-dir ".*\\.dll")
                                      (find-files lib-dir ".*\\.so.*")))))))
            (add-after 'install 'install-udev-rules
              (lambda _
                (let* ((relative-rules.d "/lib/udev/rules.d")
                       (rules-package
                        #$(this-package-native-input
                           "opentabletdriver-udev-rules"))
                       (otd-rules (string-append rules-package
                                                 relative-rules.d
                                                 "/70-opentabletdriver.rules"))
                       (rules.d (string-append #$output relative-rules.d)))
                  (install-file otd-rules rules.d)))))))
      (native-inputs
       (append (list p7zip imagemagick opentabletdriver-udev-rules)
               extra-native-inputs))
      (inputs
       (append
        `(("bash-minimal" ,bash-minimal)
          ("alsa-lib" ,alsa-lib)
          ("dbus" ,dbus)
          ("elfutils" ,elfutils)
          ("eudev" ,eudev)
          ("gcc:lib" ,gcc "lib")
          ("glib" ,glib)
          ("glibc" ,glibc)
          ("icu4c" ,icu4c)
          ("libdrm" ,libdrm)
          ("libxcb" ,libxcb)
          ("libxext" ,libxext)
          ("libxkbcommon" ,libxkbcommon)
          ("lttng-ust" ,lttng-ust)
          ("mesa" ,mesa)
          ("openssl" ,openssl)
          ("pulseaudio" ,pulseaudio)
          ("vulkan-loader" ,vulkan-loader)
          ("wayland" ,wayland)
          ("zlib" ,zlib))
        extra-inputs))
      (properties `((upstream-name . ,app)))
      (home-page home-page)
      (synopsis synopsis)
      (description description)
      (license license))))

;; osu!lazer 本体。release tag 无 v 前缀，资产名 osu.AppImage。
(define-public osu-lazer-bin
  (osu-lazer-appimage-package
   "osu-lazer-bin" "2026.1005.0-lazer"
   "0bns13jzhfbn80hypqbcpmvw2a0m9g0y4h6axsdk7a3kagk0hh98"
   #:repo "https://github.com/ppy/osu"
   #:tag-prefix ""
   #:asset "osu.AppImage"
   #:binary "osu!"
   #:desktop "osu!.desktop"
   #:home-page "https://osu.ppy.sh/"
   #:synopsis "Rhythm is just a *click* away!"
   #:description "A free-to-win rhythm game.  This is the future and final
iteration of the osu! game client, which marks the beginning of an open era.
It is currently known by and released under the codename lazer, as in sharper
than cutting-edge."))

;; g0v0! —— osu!lazer 社区 fork（GooGuTeam）。
(define-public g0v0-bin
  (osu-lazer-appimage-package
   "g0v0-bin" "2026.1111.1-g0v0"
   "0bm8igliifdrvb37b35v1n8qhdl9bmrqa05v86907bgw30ypwsx1"
   #:repo "https://github.com/GooGuTeam/g0v0"
   #:tag-prefix "v"
   #:asset "g0v0.AppImage"
   #:binary "g0v0!"
   #:desktop "g0v0.desktop"
   #:home-page "https://lazer.g0v0.top/"
   #:synopsis "Free and open rhythm game based on the osu!lazer codebase"
   #:description "A free and open rhythm game built as a community fork of
osu!lazer, the open-source iteration of the osu! game client.  It plays
osu! beatmaps with the lazer gameplay ruleset.

This package distributes the upstream AppImage build."))

;;; Ez2Lazer —— osu!lazer 的深度改造分支（Mania/BMS、HUD、判定与分析工具）。
;;;
;;; License evidence: upstream LICENCE is MIT, so this prebuilt AppImage is a
;;; -bin package.  The bundle also carries osu! resources under CC BY-NC 4.0
;;; and the proprietary BASS audio library.
;;;
;;; The AppImage is framework-dependent despite being a Linux "portable"
;;; release: its apphost requests Microsoft.NETCore.App 10.0.x and otherwise
;;; fails with "Failed to resolve libhostfxr.so".  Guix/nonguix only ships
;;; .NET 8, so the private runtime below provides 10.0.15 and the wrapper
;;; points DOTNET_ROOT at it.  The runtime is installed under lib/ so the
;;; patchelf phase includes its own directory ($ORIGIN) in every library's
;;; RUNPATH.
;;;
;;; UpdateNix and the Velopack update path cannot write to the store;
;;; remove the sidecar and set OSU_EXTERNAL_UPDATE_PROVIDER, which upstream's
;;; Program.cs uses to skip Velopack and select NoActionUpdateManager.
;;;
;;; libplutosvgft uses FreeType symbols without declaring a DT_NEEDED entry,
;;; and .NET's DllImport("asound") bypasses the apphost RUNPATH, so the wrapper
;;; preloads the bundled FreeType and exposes ALSA/PulseAudio to native loads.
(define dotnet-runtime-10
  (package
    (name "dotnet-runtime-10")
    (version "10.0.15")
    (source
     (origin
       (method url-fetch/tarbomb)
       (uri (string-append
             "https://builds.dotnet.microsoft.com/dotnet/Runtime/"
             version "/dotnet-runtime-" version "-linux-x64.tar.gz"))
       (sha256
        (base32 "05888araby7366j2xk9qhkilkqpgx5fjiggkf599iq08j01gkmkg"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:install-plan #~'(("./" "lib/dotnet-runtime-10/"))
      #:app-dir "dotnet-runtime-10"
      #:patchelf-plan #~'(("lib/dotnet-runtime-10"))
      ;; Keep $ORIGIN so libcoreclr can find the adjacent mscordaccore and
      ;; trace-provider libraries after patchelf replaces the upstream RPATH.
      #:preserve-rpath? #t
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'link-lttng-ust
            (lambda* (#:key inputs #:allow-other-keys)
              ;; libcoreclrtraceptprovider.so records NEEDED liblttng-ust.so.0,
              ;; while Guix's lttng-ust only installs the .so.1 soname.
              (for-each
               (lambda (provider)
                 (symlink
                  (string-append (assoc-ref inputs "lttng-ust")
                                 "/lib/liblttng-ust.so.1")
                  (string-append (dirname provider)
                                 "/liblttng-ust.so.0")))
               (find-files #$output
                           "libcoreclrtraceptprovider\\.so$")))))))
    (inputs
     `(("gcc:lib" ,gcc "lib")
       ("icu4c" ,icu4c)
       ("lttng-ust" ,lttng-ust)
       ("mit-krb5" ,mit-krb5)
       ("openssl" ,openssl)
       ("zlib" ,zlib)))
    (home-page "https://dotnet.microsoft.com/")
    (synopsis "Private .NET runtime for Ez2Lazer")
    (description "The .NET runtime, a cross-platform runtime for managed
applications.  This private package provides the shared runtime required by
Ez2Lazer's framework-dependent apphost.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

(define-public ez2lazer-bin
  (osu-lazer-appimage-package
   "ez2lazer-bin" "2026.1115.0-ez2lazer"
   "0i6iibvw1lkqbx554jd6hilyjj4c4gwaidwi33933xfpcd9sv4cc"
   #:repo "https://github.com/SK-la/Ez2Lazer"
   #:tag-prefix ""
   #:asset "ez2lazer.AppImage"
   #:binary "Ez2osu!"
   #:desktop "ez2lazer.desktop"
   #:app-name "ez2lazer"
   #:install-upstream-share? #f
   #:extra-install-plan
   '(("ez2lazer.png"
      "share/icons/hicolor/128x128/apps/"))
   #:extra-inputs
   `(("dotnet-runtime-10" ,dotnet-runtime-10)
     ("libdecor" ,libdecor)
     ("libx11" ,libx11)
     ("libxcursor" ,libxcursor)
     ("libxfixes" ,libxfixes)
     ("libxi" ,libxi)
     ("libxrandr" ,libxrandr)
     ("libxscrnsaver" ,libxscrnsaver)
     ("libxtst" ,libxtst))
   #:extra-wrapper-args
   #~(list
      (list "DOTNET_ROOT" '=
            (list #$(file-append dotnet-runtime-10
                                 "/lib/dotnet-runtime-10")))
      (list "DOTNET_MULTILEVEL_LOOKUP" '= (list "0"))
      (list "DOTNET_CLI_TELEMETRY_OPTOUT" '= (list "1")))
   #:home-page "https://github.com/SK-la/Ez2Lazer"
   #:synopsis "Heavily customized osu!lazer client for Mania and BMS"
   #:description "Ez2Lazer is a heavily customized branch of osu!lazer focused
on Mania and BMS workflows.  It adds a configurable HUD, switchable judgement
systems, and analysis tools.

This package distributes the upstream AppImage build.  The optional
EzResources pack supplies the Ez Pro skin and HUD textures."
   #:license
   (list license:expat
         (license:nonfree
          "https://github.com/ppy/osu-resources/blob/master/LICENCE.md")
         (license:nonfree "https://www.un4seen.com/"))))

;; inso ships no LICENSE file in its source repository, so by default
;; copyright it is nonfree.  Distributed only as a prebuilt Linux archive.
;; 上游只在源码仓库里放了 icons/inso.ico（release zip 里没有任何图标），
;; 而桌面项写的是 Icon=inso，不装图标菜单里就是空白。构建期用 icotool 把
;; .ico 里的各尺寸 PNG 帧拆到 hicolor。URL 里的版本号随包版本手改：改版本
;; 时这个 origin 也要一起改（忘了只会留旧图，不会构建失败）。
(define inso-icon
  (origin
    (method url-fetch)
    (uri (string-append "https://raw.githubusercontent.com/isakvik/inso/v0.3.8"
                        "/icons/inso.ico"))
    (file-name "inso.ico")
    (sha256
     (base32 "0apgs96wc93xhw0h9kc53z9ixh73ikvpmxbwq4sv5xcsax402dg2"))))

(define-public inso-bin
  (package
    (name "inso-bin")
    (version "0.3.8")
    (source
     (origin
      (method url-fetch)
      (uri (string-append
            ;; Tag prefix MUST stay lowercase "v": the github updater's URL
            ;; rewrite templates only match /(v)?<version>/ release paths,
            ;; so a capital-V tag ("V0.3.7", used once upstream in 0.3.7)
            ;; breaks guix refresh with "no updater".  0.3.8 is back to
            ;; lowercase; if upstream flips again the build gate will 404
            ;; and file an issue rather than silently stalling.
            "https://github.com/isakvik/inso/releases/download/v" version
            "/inso-" version "-linux-x64.zip"))
      (sha256
       (base32 "0111vlq268x0p6xxz3x2n387wyxbwz752fk2rh6z5kyrmai4nk8d"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:install-plan
      ;; Place the binary and bundled runtime libraries side-by-side under
      ;; lib/inso so the binary's $ORIGIN rpath can locate them.  Read-only
      ;; assets go under share/inso for the launch wrapper to expose.
      #~'(("inso" "lib/inso/")
          ("libbass.so" "lib/inso/")
          ("libbass_fx.so" "lib/inso/")
          ("libbassmix.so" "lib/inso/")
          ("libSDL3.so" "lib/inso/")
          ("libSDL3.so.0" "lib/inso/")
          ("data/" "share/inso/data/")
          ("shaders/" "share/inso/shaders/")
          ("skins/" "share/inso/skins/")
          ("songs/" "share/inso/songs/")
          ("docs/" "share/inso/docs/"))
      #:modules '((guix build utils)
                  (guix build copy-build-system)
                  (ice-9 format)
                  (ice-9 regex))
      #:phases
      #~(modify-phases %standard-phases
          (delete 'install-license-files)
          ;; The default unpack chdirs into a subdirectory named after one of
          ;; the archive's top-level entries; replace it so the flat tree
          ;; stays at the build root and the install-plan resolves.
          (replace 'unpack
            (lambda _
              (invoke "unzip" #$source)))
          (add-after 'install 'patch-elf
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((ld.so (string-append (assoc-ref inputs "glibc")
                                           #$(glibc-dynamic-linker)))
                     (lib-dir (string-append #$output "/lib/inso"))
                     ;; Only the directories that actually provide the
                     ;; NEEDED/dlopened libraries: bundled .so (lib-dir),
                     ;; glibc, gcc libstdc++/libgcc_s, mesa's GL/EGL, and
                     ;; alsa-lib — libbass.so dlopen()s libasound.so.2
                     ;; (not a NEEDED entry) and BASS_Init fails with
                     ;; BASS_ERROR_UNKNOWN (23) when it can't be found.
                     ;; Build-side `inputs' preserves the sub-output path
                     ;; for "gcc:lib", unlike the host-side gexp which
                     ;; would resolve to gcc's default output.
                     (rpath
                      (string-join
                       (cons lib-dir
                              (map (lambda (label)
                                     (string-append
                                      (assoc-ref inputs label) "/lib"))
                                   '("glibc" "gcc:lib" "mesa" "alsa-lib")))
                       ":")))
                (define (patch-elf file)
                  (format #t "Patching ~a ..." file)
                  (unless (string-contains file ".so")
                    (invoke "patchelf" "--set-interpreter" ld.so file))
                  (invoke "patchelf" "--set-rpath" rpath file)
                  (display " done\n"))
                (for-each patch-elf
                          (cons (string-append lib-dir "/inso")
                                (find-files lib-dir ".*\\.so.*"))))))
          (add-after 'patch-elf 'make-executable
            (lambda _
              (for-each (lambda (f) (chmod f #o555))
                        (find-files (string-append #$output "/lib/inso")
                                    ".*\\.so.*"))
              (chmod (string-append #$output "/lib/inso/inso") #o555)))
          (add-after 'patch-elf 'build-wrapper
            (lambda _
              ;; inso resolves its read-only assets (shaders/, data/,
              ;; skins/_default/) and its writable state (songs/, custom
              ;; skins) relative to its working directory.  Run it from a
              ;; per-user data directory and seed it from the store assets
              ;; on first launch: symlinks for the read-only trees, a copy
              ;; for songs/ (see below).
              (let* ((bin (string-append #$output "/bin"))
                     (wrapper (string-append bin "/inso"))
                     (data-root (string-append #$output "/share/inso")))
                (mkdir-p bin)
                (call-with-output-file wrapper
                  (lambda (port)
                    (format port "#!~a/bin/bash~%" #$bash-minimal)
                    (format port "set -e~%")
                    (format port "DATA_DIR=\"${INSO_DATA_DIR:-")
                    (format port "${XDG_DATA_HOME:-$HOME/.local/share}/inso}\"~%")
                    (format port "STORE=\"~a\"~%" data-root)
                    (format port "mkdir -p \"$DATA_DIR\"~%")
                    ;; Expose read-only store assets by symlinking them into
                    ;; the per-user data dir when absent (-n leaves an
                    ;; existing real directory untouched).
                    (format port "for sub in shaders data docs; do~%")
                    (format port
                            "  [ -e \"$DATA_DIR/$sub\" ] || ")
                    (format port "ln -sn \"$STORE/$sub\" \"$DATA_DIR/$sub\"~%")
                    (format port "done~%")
                    ;; Seed the default skin (read-only) and the songs dir.
                    (format port "mkdir -p \"$DATA_DIR/skins\"~%")
                    (format port "[ -e \"$DATA_DIR/skins/_default\" ] || ")
                    (format port
                            "ln -sn \"$STORE/skins/_default\" ")
                    (format port "\"$DATA_DIR/skins/_default\"~%")
                    ;; inso's discover_maps only accepts entries whose type is
                    ;; Directory, so the bundled song folders cannot be
                    ;; symlinked the way the asset trees above are: readdir
                    ;; reports the link itself, the scan skips it, and the
                    ;; client aborts at startup with "no loadable beatmap
                    ;; found".  Copy them on first launch instead; the
                    ;; directory stays writable so maps can still be added.
                    (format port "mkdir -p \"$DATA_DIR/songs\"~%")
                    (format port "if [ -z \"$(ls -A \"$DATA_DIR/songs\")\" ]; then~%")
                    (format port "  cp -a \"$STORE/songs/.\" ")
                    (format port "\"$DATA_DIR/songs/\"~%")
                    ;; -a brings the store's read-only modes along; the copied
                    ;; maps are the user's play folder, so make them writable.
                    (format port "  chmod -R u+w \"$DATA_DIR/songs\"~%")
                    (format port "fi~%")
                    (format port "cd \"$DATA_DIR\"~%")
                    (format port "exec -a inso ~a/lib/inso/inso \"$@\"~%"
                            #$output)))
                (chmod wrapper #o755))))
          (add-after 'build-wrapper 'wrap-program
            (lambda* (#:key inputs #:allow-other-keys)
              ;; RPATH already covers the bundled .so, glibc, gcc:lib,
              ;; mesa and alsa-lib, but add LD_LIBRARY_PATH for the
              ;; dlopen-loaded GL/EGL and ALSA libraries as a belt-and-
              ;; suspenders fallback.  Use build-side `inputs' so "gcc:lib"
              ;; resolves to the lib sub-output path.
              (let ((wrapper (string-append #$output "/bin/inso")))
                (wrap-program wrapper
                  `("LD_LIBRARY_PATH" ":" prefix
                    (,(string-append #$output "/lib/inso")
                     ,@(map (lambda (label)
                              (string-append
                               (assoc-ref inputs label) "/lib"))
                            '("gcc:lib" "mesa" "alsa-lib"))))))))
          (add-after 'install 'install-icons
            (lambda _
              (let ((tmp (string-append (getenv "TMPDIR") "/inso-ico")))
                (mkdir-p tmp)
                (invoke "icotool" "-x" "-o" tmp #$inso-icon)
                (for-each
                 (lambda (file)
                   (let* ((m (string-match "_([0-9]+)x([0-9]+)x[0-9]+[.]png$"
                                           (basename file)))
                          (size (and m (match:substring m 1))))
                     (when size
                       (let ((dir (string-append
                                   #$output "/share/icons/hicolor/"
                                   size "x" size "/apps")))
                         (mkdir-p dir)
                         (copy-file file (string-append dir "/inso.png"))))))
                 (find-files tmp "\\.png$")))))
          (add-after 'wrap-program 'install-desktop-entry
            (lambda _
              (let ((apps (string-append #$output "/share/applications")))
                (mkdir-p apps)
                (call-with-output-file
                    (string-append apps "/inso.desktop")
                  (lambda (port)
                    (format port "[Desktop Entry]~%")
                    (format port "Name=inso~%")
                    (format port "Comment=osu! clone with Lua and GLSL shader support~%")
                    (format port "Exec=~a/bin/inso~%" #$output)
                    (format port "Icon=inso~%")
                    (format port "Terminal=false~%")
                    (format port "Type=Application~%")
                    (format port "Categories=Game;ArcadeGame;~%")))))))))
    (native-inputs (list unzip patchelf icoutils))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("mesa" ,mesa)
       ("alsa-lib" ,alsa-lib)))
    ;; Release assets are named "inso-<version>-linux-x64.zip"; upstream-name
    ;; is the filename prefix before the version.  accept-pre-releases? so
    ;; guix refresh considers pre-release tags (v0.3.5 is marked pre-release).
    ;; Tag prefix is lowercase "v" again since 0.3.8, so the github updater's
    ;; URL rewrite handles this package; the "v" tag_prefix in
    ;; check-updates/config.json keeps the Python fallback in sync.
    (properties `((upstream-name . "inso")
                  (accept-pre-releases? . #t)))
    (home-page "https://github.com/isakvik/inso")
    (synopsis "Performant osu! clone with Lua and GLSL shader support")
    (description "inso is a performant osu! clone written in Odin, featuring
Lua scripting and GLSL shader support for beatmaps.  It integrates with
existing osu! beatmap collections and was originally built for the YEAST3
sightreading tournament.

On first launch it prepares a per-user data directory
(@file{~/.local/share/inso} or @env{INSO_DATA_DIR}) with the bundled default
skin, shaders and fonts; drop osu! beatmaps into @file{songs/} there to play
them.")
    (license (license:nonfree "https://github.com/isakvik/inso"))
    (supported-systems '("x86_64-linux"))))

;; neomod —— McOsu 的社区 fork（SDL3 + OpenGL 的 osu! 客户端，GPLv3）。上游只发
;; 预编译归档，故走 -bin。
;;
;; 归档是一棵「可执行文件同目录资源树」：materials/、fonts/ 与 lib/（BASS、
;; mimalloc、ffmpeg 9 系 .so）全由 Paths.cpp 按 /proc/self/exe 定位（启动时把 cwd
;; 切到 exe 所在目录），所以整棵树原样落进 lib/neomod/，不能拆去 share/。可写
;; 数据（cfg、maps、skins、replays、screenshots、exports、db、logs）默认同样落在
;; exe 同目录；store 只读，wrapper 用上游的 -datadir 指到
;; ${NEOMOD_DATA_DIR:-${XDG_DATA_HOME:-~/.local/share}/neomod}。该参数排在 "$@"
;; 之前：LaunchArgs 对同名开关取最后一次出现的值，用户自传的 -datadir 仍能覆盖。
;;
;; 依赖面几乎全在 dlopen：主程序 NEEDED 只有 glibc 五项（SDL3 静态链进来），
;; GL/EGL、Wayland/X11、ALSA、xkbcommon、dbus、udev 都是运行时探测；libbass.so
;; 另 dlopen libasound.so.2，libbass_fx.so 直接 NEEDED libstdc++。inputs 因此列出
;; 这批探测目标，RPATH 由 binary-build-system 写进 lib/neomod 下每个 ELF。渲染器
;; 默认由 wrapper 钉成 -opengl：不给参数时上游优先 SDL_GPU，Vulkan 设备建不起来
;; 就直接致命退出（无回退到 GL），而 -opengl 是上游 CI 唯一验证过的路径。Vulkan
;; 仍可用 -sdlgpu 打开，vulkan-loader 因此进了 inputs。归档 bundle 了专有 BASS
;; 音频库（条款见 assets/misc/licenses.txt），故许可证 GPLv3 与 nonfree 并列。
;;
;; 归档不带 Linux 图标：上游 assets/icon.ico 里那帧本身就是内嵌 PNG，原样抽出
;; 存进本 channel（modules/jeans/icons/neomod.png，按 %load-path 定位）。不引
;; ImageMagick——binary-build-system 会把每个 input（含 native-input）的 /lib 写进
;; RPATH，纯构建期工具就此变成运行时依赖（换掉它实测少 67 MiB）。图标不随上游
;; 升级自动更新，需要时手动重抽。
;;
;; 还差 CJK 字形：上游内置 zh/ja/ko 翻译，bundle 的字体却只有拉丁/emoji，系统
;; locale 是中文时整个界面渲染成 "?"。它的字体发现会无条件把 <assets>/fonts/ 下
;; 每个字体文件收作 fallback，所以链入 font-wqy-microhei 的 .ttc（5 MiB，拉丁界面
;; 字形仍由上游字体负责）。想把中文换成别的字形，改这一个 input 即可；Guix 的
;; font-sarasa-gothic 是 795 MiB，不适合当运行时依赖。
(define-public neomod-bin
  (let ((icon (local-file (canonicalize-path
                           (search-path %load-path "jeans/icons/neomod.png"))
                          "neomod.png")))
    (package
      (name "neomod-bin")
      (version "45.02")
      (source
       (origin
         (method url-fetch)
         (uri (string-append
               "https://github.com/neomodnet/neomod/releases/download/"
               "v" version "/neomod-linux-x64.tar.gz"))
         (sha256
          (base32 "1a79w4znfbq5bzgmasnh4aj10y9ncsr8ndkljac6hdprp70s0a57"))))
      (build-system binary-build-system)
      (arguments
       (list
        #:unpack-method 'gnu-unpack
        ;; 默认 install-plan 把解包目录（tar 里的 neomod/ 顶层）逐项装进
        ;; lib/neomod/，正是上游期望的同目录布局；patchelf 缺省扫整棵
        ;; lib/neomod，给其中每个 ELF 写 interpreter 与 RPATH。
        #:app-dir "neomod"
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'install 'install-icon
              (lambda _
                (let ((dir (string-append #$output
                                          "/share/icons/hicolor/256x256/apps")))
                  (mkdir-p dir)
                  (copy-file #$icon (string-append dir "/neomod.png")))))
            (add-after 'install 'install-cjk-fallback-font
              (lambda* (#:key inputs #:allow-other-keys)
                ;; 上游带 zh/ja/ko 翻译，却只 bundle 拉丁字形：系统 locale 落
                ;; 到中文时所有界面文字渲染成 "?"。它的字体发现会无条件收下
                ;; <assets>/fonts/ 下每个字体文件当 fallback（Font.cpp 扫目录、
                ;; 不限扩展名），所以这里链一个 CJK 字体进去即可。界面文字用
                ;; 的还是上游字体，只有缺字形的 CJK 走这个。
                (symlink (string-append (assoc-ref inputs "font-wqy-microhei")
                                        "/share/fonts/truetype/wqy-microhei.ttc")
                         (string-append #$output
                                        "/lib/neomod/fonts/wqy-microhei.ttc"))))
            (add-after 'patchelf 'build-wrapper
              (lambda _
                ;; 上游的可写数据目录默认挨着可执行文件，store 里写不进去，
                ;; 用 -datadir 改道；正常启动路径全靠 /proc/self/exe，所以
                ;; 这里必须 exec 真实 ELF，不能另建一层改名包装。
                ;; -opengl 显式指定渲染器：不指定时上游优先 SDL_GPU，而
                ;; Vulkan 设备一旦建不起来就直接致命退出（无回退）。用户
                ;; 传 -sdlgpu 仍可切换（上游在候选链里先看 -sdlgpu）。
                (let ((wrapper (string-append #$output "/bin/neomod")))
                  (mkdir-p (dirname wrapper))
                  (call-with-output-file wrapper
                    (lambda (port)
                      (display
                       (string-append
                        "#!" #$(file-append bash-minimal "/bin/bash") "\n"
                        "share=\"${XDG_DATA_HOME:-$HOME/.local/share}\"\n"
                        "data=\"${NEOMOD_DATA_DIR:-$share/neomod}\"\n"
                        "mkdir -p \"$data\"\n"
                        "exec " #$output "/lib/neomod/neomod"
                        " -opengl -datadir \"$data\" \"$@\"\n")
                       port)))
                  (chmod wrapper #o555))))
            (add-after 'build-wrapper 'install-desktop-entry
              (lambda _
                (let ((apps (string-append #$output "/share/applications")))
                  (mkdir-p apps)
                  (call-with-output-file (string-append apps "/neomod.desktop")
                    (lambda (port)
                      (display
                       (string-append
                        "[Desktop Entry]\n"
                        "Type=Application\n"
                        "Name=neomod\n"
                        "Comment=osu! client with extra features\n"
                        "Exec=" #$output "/bin/neomod\n"
                        "Icon=neomod\n"
                        "Terminal=false\n"
                        "Categories=Game;ArcadeGame;\n")
                       port)))))))))
      (inputs
       `(("bash-minimal" ,bash-minimal)
         ("gcc:lib" ,gcc "lib")
         ("mesa" ,mesa)
         ("alsa-lib" ,alsa-lib)
         ("dbus" ,dbus)
         ("eudev" ,eudev)
         ("font-wqy-microhei" ,font-wqy-microhei)
         ("libdecor" ,libdecor)
         ("libx11" ,libx11)
         ("libxcursor" ,libxcursor)
         ("libxext" ,libxext)
         ("libxfixes" ,libxfixes)
         ("libxi" ,libxi)
         ("libxkbcommon" ,libxkbcommon)
         ("libxrandr" ,libxrandr)
         ("libxscrnsaver" ,libxscrnsaver)
         ("libxtst" ,libxtst)
         ("vulkan-loader" ,vulkan-loader)
         ("wayland" ,wayland)))
      (properties `((upstream-name . "neomod")))
      (home-page "https://neomod.net")
      (synopsis "Fork of the McOsu osu! client with extra features")
      (description "@code{neomod} is a community fork of McOsu, the
open-source osu! client written with SDL3 and OpenGL.  It plays osu!
standard beatmaps and adds online play over the Bancho protocol
(leaderboards, score submission, chat, multiplayer rooms), osu!direct
beatmap downloads and a reworked in-game UI on top of the original engine.

Writable data (config, beatmaps, skins, replays, screenshots, logs) lives in
@file{~/.local/share/neomod} (or @file{$XDG_DATA_HOME/neomod}, or
@env{NEOMOD_DATA_DIR}); drop beatmaps or beatmap folders into @file{maps/}
there to play them.

This package distributes the upstream prebuilt Linux archive, which bundles
the proprietary BASS audio library.")
      (license (list license:gpl3
                     (license:nonfree "https://www.un4seen.com/")))
      (supported-systems '("x86_64-linux")))))

;; deltalazer —— osu!lazer 社区 fork（可变 CS/AR/OD、HP gimmick）。应用内
;; 更新换成了 Velopack，但 deltalazer.dll 保留 OSU_EXTERNAL_UPDATE_PROVIDER
;; 开关（wrapper 已设）。用户数据在 ~/.local/share/deltalazer。
(define-public deltalazer-bin
  (osu-lazer-appimage-package
   "deltalazer-bin" "3.0"
   "1ivnmv06n61lhrshm6ajx7i1nkvzy3fmqbva396y7rybicz7q9y2"
   #:repo "https://github.com/deltalazer/delta"
   #:tag-prefix "v"
   #:asset "deltalazer-linux-x64.AppImage"
   #:binary "deltalazer"
   #:desktop "deltalazer.desktop"
   #:home-page "https://github.com/deltalazer/delta"
   #:synopsis "Unofficial osu!lazer client with variable CS/AR/OD and HP gimmicks"
   #:description "deltalazer is an unofficial fork of osu!lazer, the
open-source rhythm game, adding gameplay gimmicks such as variable
circle size (CS), approach rate (AR), overall difficulty (OD) and HP
drain.  It reads the same beatmap and skin formats as osu!

Its per-user data (beatmaps, skins, realm database) lives in
@file{~/.local/share/deltalazer}."))

;; LZSync —— mygo（Go 后端 + webview 前端）应用，三段全部从源码构建。
;;
;; Packing notes (kept out of the descriptions on purpose):
;;
;; - 上游仓库自带的 lzsync.scm 是两段式：先 `just package`（mygo build，依赖
;;   宿主的 go/bun/cmake/gcc-13），再 `guix build -f lzsync.scm` 用 local-file
;;   收产物。本定义改为单次 hermetic 源码构建，上游本地只需要 guix。
;; - 三段依赖：
;;   1. librealm-ffi.so ← realm-core 20.1.1 源码。cmake 默认会去
;;      static.realm.io 下载预编译 OpenSSL（沙箱内必失败），用
;;      REALM_USE_SYSTEM_OPENSSL=ON 改走 Guix 的 openssl；GCC 必须锁 13.3
;;      （上游实测 GCC 16 与 glibc 的 isnan 宏冲突报 196 错）。
;;   2. Go 后端 ← lzsync 源码 + mygo v0.6.3 + 13 个 Go 模块。mygo 的 git
;;      checkout 一份两用：Go replace 目标，同时 packages/runtime/src 就是
;;      mygo-runtime 的源码（Go module zip 会剪枝非 Go 文件，拿不到它）。
;;   3. 前端 ← bun 打包。mygo 的 webview 只消费产出的静态文件树
;;      （mygo://localhost/ Scheme），任何等价打包器均可；bun 的 HTML 入口
;;      一次产出 JS/CSS/HTML/图标，不需要上游 buildCommand 里的 vite/tsc
;;      （两者都不在 Guix，且 rolldown / tsgo 是预编译原生二进制）。
;; - Go 依赖离线解析：go.work 的 replace 指令指向解压后的模块目录，
;;   GOPROXY=off + 只读模式，不动上游 go.mod/go.sum。
;; - 前端嵌入：mygo CLI 的做法是 `go build -overlay` 往主 package 塞一个
;;   //go:embed all:mygo_frontend 的生成文件；这里直接落盘等价文件。
;; - 运行时：mygo Linux 后端经 purego dlopen 裸 soname（libglib/libgtk-3/
;;   libwebkit2gtk-4.1/…），wrapper 必须给 LD_LIBRARY_PATH；librealm-ffi.so
;;   由 realmc 层经 LZSYNC_LIBREALM 指名加载。
;; - 命名：不带 -bin（本次从源码构建）；不带 -se（LZSync 是原创项目，不是
;;   上游软件的 fork）。

;;; mygo CLI 生成的前端嵌入文件（cmd/mygo/embed.go 的 frontendGenSource）：
;;; 主 package 里放 mygo_frontend/<dist 内容>，再靠 //go:embed all: 整目录
;;; 收进 embed.FS 并交给 mygo.SetFrontend。
(define %mygo-frontend-gen-source
  "// Code generated for the Guix package. DO NOT EDIT.

package main

import (
	\"embed\"
	\"io/fs\"

	\"github.com/egoist/mygo\"
)

//go:embed all:mygo_frontend
var mygoFrontendFiles embed.FS

func init() {
	files, _ := fs.Sub(mygoFrontendFiles, \"mygo_frontend\")
	mygo.SetFrontend(files)
}
")

;;; librealm-ffi.so：Realm 数据库的 C API 动态库，LZSync 的 realmc 层经
;;; purego dlopen 它。私有定义——它是 LZSync 的实现细节，不作为通道对外库。
(define librealm-ffi
  (package
    (name "librealm-ffi")
    (version "20.1.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/realm/realm-core")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "16kk435j0xsapa87lfcqh97sxf2sjg0520sb258whxy59y28f50h"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (delete 'check)
          (replace 'build
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((gcc (assoc-ref inputs "gcc")))
                (setenv "CC" (string-append gcc "/bin/gcc"))
                (setenv "CXX" (string-append gcc "/bin/g++")))
              (invoke "cmake" "-S" "." "-B" "build" "-G" "Ninja"
                      "-DCMAKE_BUILD_TYPE=Release"
                      "-DREALM_ENABLE_SYNC=OFF"
                      "-DREALM_NO_TESTS=ON"
                      ;; 默认走 static.realm.io 的预编译 OpenSSL，
                      ;; 沙箱内下载必失败；改认系统 OpenSSL。
                      "-DREALM_USE_SYSTEM_OPENSSL=ON"
                      "-DREALM_USE_SYSTEM_OPENSSL_PATHS=OFF"
                      (string-append "-DOPENSSL_ROOT_DIR="
                                     (assoc-ref inputs "openssl")))
              (invoke "cmake" "--build" "build" "--target" "RealmFFI"
                      "--parallel" (number->string (parallel-job-count)))))
          (replace 'install
            (lambda* (#:key outputs #:allow-other-keys)
              (let ((out (assoc-ref outputs "out")))
                (install-file
                 "build/src/realm/object-store/c_api/librealm-ffi.so"
                 (string-append out "/lib"))
                (mkdir-p (string-append out "/include/realm"))
                (install-file "src/realm.h" (string-append out "/include"))
                (install-file "src/realm/error_codes.h"
                              (string-append out "/include/realm"))))))))
    (native-inputs
     `(("gcc" ,gcc-toolchain-13) ("cmake" ,cmake) ("ninja" ,ninja)))
    (inputs (list openssl))
    (home-page "https://realm.io")
    (synopsis "Realm database C API library")
    (description
     "This package provides the C API of Realm Core, a mobile-first object
database with a lightweight, embeddable core.  LZSync loads it at run time
through its @code{realmc} binding layer.")
    (license license:asl2.0)))

;;; LZSync 上游有稳定的 v* release 线（v1.0.0/v1.1.0/v1.1.1/v1.1.2），按 tag 跟踪
;;; 交给 guix refresh 自动更新（黑名单模型，默认覆盖全通道，无需登记）；v1.1.2（2026-11-21）的 tag
;;; commit 就是之前为追 main 上 deploy 修复而钉的 d6b3b6e，内容一致。若将来又有
;;; 未打 tag 的 main-only 修复，改成 (git-version base revision commit) 结构
;;; 并配合脚本的 let-绑定 commit 追踪。
(define-public lzsync
  (package
    (name "lzsync")
    (version "1.5.3")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/ShineBreaker/LZSync")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1c2n55gygfral4gb7mxsbjqvrqhvzxp8rahfrl7g1229sjk211w7"))))
    (build-system go-build-system)
      (arguments
       (list
        ;; 上游 module 名是 lzsync，内部 import 全部写 "lzsync/internal/..."，
        ;; 与 VCS 路径 github.com/ShineBreaker/LZSync 不一致；GOPATH 模式按
        ;; import 路径解析，所以源码要落在 src/lzsync。
        #:import-path "lzsync"
        ;; Go 1.27 才有 lzsync/mygo 用到的 encoding/json v2；go-build-system
        ;; 默认给 go-1.26，必须显式指定。
        #:go go-1.27
        #:install-source? #f
        #:tests? #f                       ; Go 测试要 realmc 原生库与夹具，另行手工验证
        #:modules '((guix build go-build-system)
                    (guix build utils))
        ;; -ldflags 与 mygo CLI 的 packageFlags 等价：Linux 可执行文件自身不带
        ;; 元数据，App.Name()/Version()/Identifier() 全凭这三项（缺失时回退到
        ;; exe basename，配置目录会变成 ~/.config/.lzsync-real）。go-build-system
        ;; 先加 "-ldflags=-s -w"，这里再给一个 -ldflags 覆盖它。
        #:build-flags
        #~(list "-ldflags"
                (string-append
                 "-s -w"
                 " -X github.com/egoist/mygo.packageName=LZSync"
                 " -X github.com/egoist/mygo.packageVersion=" #$version
                 " -X github.com/egoist/mygo.packageIdentifier="
                 "io.github.shinebreaker.lzsync"))
        #:phases
        #~(modify-phases %standard-phases
            ;; Go 工具链自决 linkage，产物不带 Guix RPATH，跳过该检查。
            (delete 'validate-runpath)
            ;; 上游把 resources/icon.png 交给 Git LFS，git-fetch 只拿到 130
            ;; 字节的指针文件；go:embed 与前端 bun build 都会把它当成图片，
            ;; 结果是空白窗口图标 + 菜单里缺图。docs/design-mockup/icon-master.svg
            ;; 是同一张图的母版（非 LFS），构建期渲染成 1024px PNG 覆盖。
            (add-before 'build 'replace-lfs-icon
              (lambda _
                (let* ((src (string-append (getenv "GOPATH") "/src/lzsync"))
                       (svg (string-append src
                                           "/docs/design-mockup/icon-master.svg"))
                       (png (string-append src "/resources/icon.png")))
                  (unless (file-exists? svg)
                    (error "lzsync: icon-master.svg missing, cannot replace LFS pointer"))
                  ;; setup-go-environment 复制出来的源文件是只读的，先删再写。
                  (when (file-exists? png)
                    (delete-file png))
                  (invoke "rsvg-convert" "-w" "1024" "-h" "1024" "-o" png svg))))
            (add-before 'build 'prepare-frontend
              (lambda* (#:key inputs #:allow-other-keys)
                (let* ((gopath (getenv "GOPATH"))
                       (src (string-append gopath "/src/lzsync"))
                       (mygo (string-append
                              gopath "/src/github.com/egoist/mygo"))
                       (mygo-store
                        (assoc-ref inputs "go-github-com-egoist-mygo")))
                  ;; setup-go-environment 把 input 的源码树做成符号链接，而 Go
                  ;; 拒绝 embed 符号链接文件（mygo 的 bridge.js / *.json /
                  ;; *.glsl）；从 store 安装目录复制一份实体源码覆盖。
                  (when (file-exists? mygo)
                    (delete-file-recursively mygo))
                  (copy-recursively
                   (string-append mygo-store "/src/github.com/egoist/mygo")
                   mygo)
                  (with-directory-excursion src
                    ;; mygo 只消费前端产出的静态文件树，bun 的 HTML 入口一次
                    ;; 产出 JS/CSS/HTML/图标。mygo-runtime 直接以 TS 源码参与
                    ;; 打包——它的 build.ts 只做 Bun.build + tsc 产 .d.ts，
                    ;; 运行时不需要声明文件。
                    (mkdir-p "node_modules/mygo-runtime")
                    (copy-recursively
                     (string-append mygo "/packages/runtime/src")
                     "node_modules/mygo-runtime/src")
                    (call-with-output-file
                        "node_modules/mygo-runtime/package.json"
                      (lambda (port)
                        (display
                         (string-append
                          "{\"name\":\"mygo-runtime\","
                          "\"version\":\""
                          "0.6.3"
                          "\","
                          "\"type\":\"module\","
                          "\"exports\":{\".\":\"./src/index.ts\"}}\n")
                         port)))
                    (invoke "bun" "build" "./index.html" "--outdir=dist"
                            "--target=browser")
                    (unless (file-exists? "dist/index.html")
                      (error "frontend build produced no dist/index.html"))
                    ;; mygo CLI 的做法是 `go build -overlay` 往主 package 塞
                    ;; 一个 //go:embed all:mygo_frontend 的生成文件；这里直接
                    ;; 落盘等价文件。
                    (copy-recursively "dist" "mygo_frontend")
                    (call-with-output-file "mygo_frontend_gen.go"
                      (lambda (port)
                        (display #$%mygo-frontend-gen-source port)))))))
            (replace 'install
              (lambda* (#:key inputs outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bin (string-append out "/bin"))
                       (libdir (string-append out "/lib/lzsync"))
                       (share (string-append out "/share"))
                       (lzsync (string-append bin "/lzsync"))
                       (lib-dirs
                        (map (lambda (label) (assoc-ref inputs label))
                             '("glib" "gtk+" "cairo" "gdk-pixbuf"
                               "webkitgtk-for-gtk3" "libsoup" "libsecret")))
                       (share-dirs
                        (map (lambda (label) (assoc-ref inputs label))
                             '("glib" "gtk+" "gsettings-desktop-schemas"))))
                  ;; go install 已把二进制装进 GOBIN（= out/bin）。
                  (unless (file-exists? lzsync)
                    (error "go install produced no bin/lzsync"))
                  (mkdir-p libdir)
                  ;; realm-core 的 C API 库，realmc 层经 LZSYNC_LIBREALM 指名
                  (install-file
                   (string-append (assoc-ref inputs "librealm-ffi")
                                  "/lib/librealm-ffi.so")
                   libdir)
                  (mkdir-p (string-append share
                                          "/icons/hicolor/1024x1024/apps"))
                  ;; install-file 会把文件装进目录，目标名要精确时用 copy-file
                  (copy-file "src/lzsync/resources/icon.png"
                             (string-append
                              share "/icons/hicolor/1024x1024/apps/lzsync.png"))
                  (mkdir-p (string-append share "/applications"))
                  (call-with-output-file
                      (string-append share "/applications/lzsync.desktop")
                    (lambda (port)
                      (display
                       (string-append
                        "[Desktop Entry]\n"
                        "Type=Application\n"
                        "Name=LZSync\n"
                        "Comment=同步多个 osu!lazer fork 的数据：曲库、收藏夹、皮肤、成绩\n"
                        "Exec=" lzsync "\n"
                        "Icon=lzsync\n"
                        "Categories=Utility;Game;\n"
                        "Terminal=false\n")
                       port)))
                  ;; mygo 的 Linux 后端经 purego dlopen 裸 soname，LD_LIBRARY_PATH
                  ;; 是唯一定位途径；GIO/GTK3 模块同样只扫私有目录。
                  (wrap-program lzsync
                    `("LZSYNC_LIBREALM" ":" =
                      (,(string-append libdir "/librealm-ffi.so")))
                    `("LD_LIBRARY_PATH" ":" prefix
                      ,(cons libdir
                             (search-path-as-list '("lib") lib-dirs)))
                    `("XDG_DATA_DIRS" ":" prefix
                      ,(search-path-as-list '("share") share-dirs))
                    `("GIO_EXTRA_MODULES" ":" prefix
                      ,(search-path-as-list '("lib/gio/modules")
                                            (list (assoc-ref inputs
                                                             "glib-networking"))))
                    `("GUIX_GTK3_PATH" ":" prefix
                      ,(search-path-as-list '("lib/gtk-3.0")
                                            (list (assoc-ref inputs
                                                             "gtk+")))))))))))
      (native-inputs
       (list go-1.27 bun-bin librsvg))
      (inputs
       (list bash-minimal
             go-github-com-dustin-go-humanize-1.1
             go-github-com-ebitengine-purego-0.11
             go-github-com-egoist-mygo
             go-github-com-google-uuid
             go-github-com-remyoudompheng-bigfft
             go-golang-org-x-sys-0.49
             go-golang-org-x-text-0.43
             go-modernc-org-libc-1.79
             go-modernc-org-mathutil
             go-modernc-org-memory-1.12
             go-modernc-org-sqlite-1.61
             librealm-ffi
             glib
             gtk+
             cairo
             gdk-pixbuf
             webkitgtk-for-gtk3
             libsoup
             libsecret
             glib-networking
             gsettings-desktop-schemas))
      (home-page "https://github.com/ShineBreaker/LZSync")
      (synopsis "Sync beatmaps and settings across several osu! clients")
      (description
       "LZSync keeps the beatmap library, collections, skins, local scores, key
bindings and ruleset settings of several osu! clients on one machine in
step.  It collects them into a local SQLite hub and deploys them back to
every client, storing each file once in a content-addressed store that the
clients reference through hard or symbolic links.  Before every write it
checks that the game is closed and keeps a timestamped backup of the
client's database.")
      ;; 上游有稳定 tag 线，自动更新交给 guix refresh（默认覆盖全通道）。
      (license license:expat)
      (supported-systems '("x86_64-linux"))))

;;; gamescope 依赖若干上游「不稳定分支」的库，必须用钉住的 commit，否则
;;; 编不过或行为不对（见 gamescope 上游 commit 7741cd5 的说明）。这里沿用
;;; Guix 上游 bug#70493 v2（aurtzy/dan）的做法：不递归拉 submodule，而是把
;;; 4 个依赖作为独立 origin，在 source snippet 里复制到源码树期望的位置。
;;; commit 取自 gamescope 3.17.0 的 gitlink。
(define %gamescope-version "3.17.0")

(define libliftoff-for-gamescope
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://gitlab.freedesktop.org/emersion/libliftoff.git")
          (commit "8b08dc1c14fd019cc90ddabe34ad16596b0691f4")))
    (file-name (git-file-name "libliftoff-for-gamescope" %gamescope-version))
    (sha256 (base32 "163g8ndsbma7acy2k9mrnvlpb7yi4431hgkx1gygkafgwpq1ii1x"))))

(define reshade-for-gamescope
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/Joshua-Ashton/reshade")
          (commit "696b14cd6006ae9ca174e6164450619ace043283")))
    (file-name (git-file-name "reshade-for-gamescope" %gamescope-version))
    (sha256
     (base32 "1zvhf3pgd8bhn8bynrsh725xn1dszsf05j8c9g6zabgv7vnz04a5"))))

(define vkroots-for-gamescope
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/Joshua-Ashton/vkroots")
          (commit "20733b938267dcac60f6ac105dbb757f9cc8df9c")))
    (file-name (git-file-name "vkroots-for-gamescope" %gamescope-version))
    (sha256 (base32 "0pdji4gj96h0dxv3yqwvf656pphmg8jp8xzawfgarsdrfb4pxafr"))))

(define wlroots-for-gamescope
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://gitlab.freedesktop.org/wlroots/wlroots.git")
          (commit "d783533489e1f75d6886c2ab5c5960090ef268f8")))
    (file-name (git-file-name "wlroots-for-gamescope" %gamescope-version))
    (sha256 (base32 "15jizs8487pq8mi06rn2jvwds5734dnjnh4yvg8sz9yqzjd35mjm"))))

(define-public gamescope
  (package
    (name "gamescope")
    (version %gamescope-version)
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/ValveSoftware/gamescope")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0zw4c8jwxg7296gxs5l8gm3557c1bxkj2ccpjd1bjfi0pm7mqdb0"))
       (modules '((guix build utils)
                  (ice-9 match)))
       (snippet
        #~(begin
            ;; 把钉住的依赖放进源码树，meson 会把它们当作本地 subproject。
            (for-each (match-lambda
                        ((source dest)
                         (copy-recursively source dest)))
                      '((#$libliftoff-for-gamescope "subprojects/libliftoff")
                        (#$reshade-for-gamescope "src/reshade")
                        (#$vkroots-for-gamescope "subprojects/vkroots")
                        (#$wlroots-for-gamescope "subprojects/wlroots")))))))
    (build-system meson-build-system)
    (arguments
     (list
      ;; meson-build-system 默认 --wrap-mode=nofallback，会让 wlroots 等本地
      ;; subproject 的 fallback 被禁用；nodownload 允许用源码树内的依赖但
      ;; 禁止构建期下载。
      #:configure-flags #~(list "--wrap-mode=nodownload"
                                "-Dpipewire=enabled"
                                "-Denable_openvr_support=false"
                                "-Denable_tests=false")
      #:modules '((guix build meson-build-system)
                  (guix build utils)
                  (srfi srfi-26))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'patch-usr-dir
            (lambda _
              (substitute* "src/reshade_effect_manager.cpp"
                (("/usr") #$output))))
          (add-after 'unpack 'patch-loader-path
            ;; 不打这个补丁会报 "Failed to load vulkan module"（issue 71109）。
            (lambda* (#:key inputs #:allow-other-keys)
              (substitute* "src/rendervulkan.cpp"
                (("dlopen\\( \"libvulkan\\.so")
                 (string-append "dlopen( \""
                                (search-input-file
                                 inputs "/lib/libvulkan.so"))))))
          (add-after 'unpack 'patch-version
            (lambda _
              (substitute* "src/meson.build"
                (("^vcs_tag = .*$")
                 (string-append
                  "vcs_tag = '" #$(package-version this-package) "'\n")))))
          ;; 3.17 的 meson.build 用硬编码 subproject('glm')，不认 -Dglm_include_dir；
          ;; 把系统 glm 头连同一个最小 meson.build 放进 subprojects，避免 wrap 下载。
          (add-after 'unpack 'patch-glm
            (lambda _
              (let ((glm-dir #$(this-package-input "glm")))
                (mkdir-p "subprojects/glm")
                (copy-recursively (string-append glm-dir "/include/glm")
                                  "subprojects/glm/glm")
                (call-with-output-file "subprojects/glm/meson.build"
                  (cut format <>
                       (string-append
                        "project('glm', 'cpp')\n"
                        "glm_inc = include_directories('.')\n"
                        "glm_dep = declare_dependency("
                        "include_directories: glm_inc)\n"))))))
          (add-after 'unpack 'patch-stb
            (lambda _
              (let ((stb-files-dir #+(directory-union
                                      "stb"
                                      (map (cut this-package-native-input <>)
                                           (list "stb-image"
                                                 "stb-image-write"
                                                 "stb-image-resize")))))
                (copy-recursively (string-append stb-files-dir "/include")
                                  "subprojects/stb"))
              (copy-recursively "subprojects/packagefiles/stb"
                                "subprojects/stb")
              (call-with-output-file "subprojects/stb.wrap"
                (cut format <> "\
[wrap-file]
directory = stb
"))))
          (add-after 'unpack 'patch-spirv-headers
            (lambda _
              (substitute* "src/meson.build"
                (("../thirdparty/SPIRV-Headers")
                 #$(this-package-native-input "spirv-headers"))))))))
    (native-inputs (list gcc-14
                         glslang
                         pkg-config
                         python
                         spirv-headers
                         stb-image
                         stb-image-write
                         stb-image-resize
                         vulkan-headers))
    (inputs (list benchmark
                  glm
                  hwdata
                  lcms
                  libavif
                  libdecor
                  libdisplay-info
                  libdrm
                  libei
                  libinput
                  libseat
                  libx11
                  libxcomposite
                  libxcursor
                  libxdamage
                  libxext
                  libxkbcommon
                  libxmu
                  libxrender
                  libxres
                  libxt
                  libxtst
                  libxxf86vm
                  luajit
                  pipewire
                  pixman
                  sdl2
                  vulkan-loader
                  xcb-util-wm
                  xcb-util-errors
                  xorg-server-xwayland
                  wayland
                  wayland-protocols))
    (home-page "https://github.com/ValveSoftware/gamescope")
    (synopsis "Micro-compositor for running games")
    (description
     "Gamescope is a micro-compositor for running games.  It provides an
isolated compositor tailored towards gaming: it spoofs resolutions, upscales
with FSR/NIS, limits the frame rate and can drive HDR output.")
    (properties '((upstream-name . "gamescope")))
    (license license:bsd-2)
    (supported-systems '("x86_64-linux"))))

;;; WeGame 启动器：用 WE-Proton 在独立的 Wine 前缀里安装并运行腾讯 WeGame。
;;;
;;; 上游只发预编译安装包（deb/rpm/Arch），这里打包官方 .deb 里的
;;; pure-Python GTK4 脚本，所以按通道命名规范带 -bin。deb 由上游
;;; packaging/build.sh 从仓库原样复制，脚本与 v0.5.4 tag 的源码逐字节相同，
;;; 不需要 patchelf；wrapper 只负责 Python/GI/GTK 运行时环境。
;;;
;;; 首次使用会下载 WE-Proton 与 Steam Linux Runtime，WeGame 离线包也只从
;;; 上游清单取；数据落在 ~/.wegame-launcher（WEGAME_LAUNCHER_HOME 可覆盖）
;;; 与 ~/.cache/wegame-launcher，不写 store。可选工具 gamescope / mangohud /
;;; passt / 7z 一律走 PATH：缺少 7z 时上游会下载并校验官方静态构建，其余是
;;; 用户自选特性。上游没有自更新与遥测实现，通用关闭变量只随环境传给
;;; Proton/Wine 子进程，对它没有语义作用。
;;; 宿主 native 跑时 wrapper 额外导出 LD_LIBRARY_PATH，把 vulkan-loader、
;;; freetype 以及 Wine 的 winex11.so 所需的 X11 客户端库等交给 Proton/Wine
;;; 子进程（宿主 profile 本身没有这些 soname）。
(define-public wegame-launcher-bin
  (package
    (name "wegame-launcher-bin")
    (version "0.5.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/SHORiN-KiWATA/wegame-launcher/releases/download/"
             "v" version "/wegame-launcher_" version "-1_all.deb"))
       (sha256
        (base32 "16g3qjkhxwpii6a500y3z74gparjj3dnx1fsjlw5qqhck24vnxgc"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; data.tar.xz；'deb 只认 data.tar.gz。
      #:unpack-method 'deb-xz
      ;; 唯一 payload 是 Python 脚本，没有 ELF 可打。
      #:patchelf? #f
      #:install-plan
      #~'(("usr/bin/wegame-launcher"
           "libexec/wegame-launcher/wegame-launcher")
          ("usr/share/applications/wegame-launcher.desktop"
           "share/applications/wegame-launcher.desktop")
          ("usr/share/icons/" "share/icons/")
          ("usr/share/doc/wegame-launcher/README.md"
           "share/doc/wegame-launcher-bin/")
          ("usr/share/doc/wegame-launcher/copyright"
           "share/doc/wegame-launcher-bin/"))
      #:desktop-files
      #~'(("share/applications/wegame-launcher.desktop"))
      ;; 运行环境逐项写死。不要改用 (getenv ...) 从构建环境抄：gnu-build-system
      ;; 的 set-paths 会把 graft 之后的整个输入闭包都算进搜索路径（gcc、
      ;; binutils、python-setuptools……），抄进 wrapper 就把 ~2.7 GiB 的构建
      ;; 依赖钉成了运行时引用。
      #:wrap-plan
      #~(let ((site (string-append "/lib/python"
                                   #$(version-major+minor (package-version python))
                                   "/site-packages")))
          (list
           (list "bin/wegame-launcher"
                 (list "GUIX_PYTHONPATH" ":" 'prefix
                       (list (string-append #$python site)
                             (string-append #$python-pygobject site)
                             (string-append #$python-pycairo site)))
                 (list "GI_TYPELIB_PATH" ":" 'prefix
                       (map (lambda (pkg)
                              (string-append pkg "/lib/girepository-1.0"))
                            (list #$gobject-introspection #$glib #$gtk
                                  #$gdk-pixbuf #$pango #$graphene #$harfbuzz)))
                 ;; 宿主 native 跑（steam_runtime: false）时 Proton/Wine 子进程按裸
                 ;; soname 加载这些库：除 vulkan-loader/freetype/X11/dbus/fontconfig
                 ;; 外，实测 WE-Proton 的 x86_64-unix 与内置 FFmpeg/xkbregistry 还需要
                 ;; gnutls（Schannel/Authenticode 验签，缺了报 libgnutls/bcrypt/secur32
                 ;; 错误）、gcc:lib（ntdll/lsteamclient 等 49+ .so）、音视频与硬件库
                 ;; （alsa/pulse/pipewire/eudev/libusb/libdrm/mesa/libva/libvdpau/dav1d/
                 ;; zlib/bzip2/xz）、Wayland（wayland/libxml2）以及 kerberos/pcsc-lite。
                 ;; 注：上游默认 steam_runtime=true 需要 FHS /usr/bin/true 与 ld.so.cache，
                 ;; Guix 宿主机上需关掉 steam_runtime 走本 native 路径。
                 (list "LD_LIBRARY_PATH" ":" 'prefix
                       (map (lambda (pkg) (string-append pkg "/lib"))
                            (list #$vulkan-loader #$freetype
                                  #$libx11 #$libxcomposite #$libxcursor
                                  #$libxext #$libxfixes #$libxinerama
                                  #$libxi #$libxrandr #$libxrender
                                  #$libxxf86vm #$dbus #$fontconfig
                                  #$gnutls
                                  (ungexp gcc "lib")
                                  #$glib #$mesa #$libdrm
                                  #$wayland #$libxml2
                                  #$alsa-lib #$pulseaudio #$pipewire
                                  #$eudev #$libusb
                                  #$zlib #$bzip2 #$xz #$dav1d
                                  #$libva #$libvdpau
                                  #$mit-krb5 #$pcsc-lite)))
                 ;; GTK4 的模块目录（print backend 等）。
                 (list "GUIX_GTK4_PATH" ":" 'prefix
                       (list (string-append #$gtk "/lib/gtk-4.0")))
                 (list "GUIX_GDK_PIXBUF_MODULE_FILES" ":" 'prefix
                       (list (string-append #$gdk-pixbuf
                                            "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache")))
                 ;; GTK 的 gschema、工具图标与 gsettings 的 schema 都只在
                 ;; 依赖里，不在用户 profile，会话的 XDG_DATA_DIRS 找不到。
                 (list "XDG_DATA_DIRS" ":" 'prefix
                       (list (string-append #$output "/share")
                             (string-append #$gtk "/share")
                             (string-append #$glib "/share")
                             (string-append #$gdk-pixbuf "/share")
                             (string-append #$hicolor-icon-theme "/share")
                             (string-append #$adwaita-icon-theme "/share")
                             (string-append #$gsettings-desktop-schemas "/share"))))))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (launcher (string-append out "/bin/wegame-launcher"))
                     (script (string-append out
                                            "/libexec/wegame-launcher/wegame-launcher"))
                     ;; gsettings（深色主题探测）与 xdg-open（打开前缀/日志
                     ;; 目录）是上游 .deb 的 Recommends，缺了功能静默降级。
                     (tool-path (string-join
                                 (map (lambda (label)
                                        (string-append (assoc-ref inputs label)
                                                       "/bin"))
                                      '("glib:bin" "xdg-utils"))
                                 ":"))
                     (path-suffix "${PATH:+:$PATH}")
                     (xkb-root (string-append (assoc-ref inputs
                                                         "xkeyboard-config")
                                              "/share/X11/xkb")))
                (mkdir-p (dirname launcher))
                (call-with-output-file launcher
                  (lambda (port)
                    (format port "#!~a/bin/bash~%"
                            (assoc-ref inputs "bash-minimal"))
                    (format port "export PATH=\"~a~a\"~%"
                            tool-path path-suffix)
                    ;; WE-Proton 内置 libxkbcommon 硬编码 /usr/share/X11/xkb，
                    ;; Wayland 模式下未设 XKB_CONFIG_ROOT 会报 keymap 加载失败。
                    (format port
                            "export XKB_CONFIG_ROOT=\"${XKB_CONFIG_ROOT:-~a}\"~%"
                            xkb-root)
                    (format port "exec ~a/bin/python3 ~a \"$@\"~%"
                            (assoc-ref inputs "python") script)))
                (chmod launcher #o555)))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("python" ,python)
       ("python-pygobject" ,python-pygobject)
       ;; gi 的 importer 在 import 时就要 cairo typelib（由
       ;; gobject-introspection 自己提供），缺了连 Gtk 都到不了。
       ;; lint 报“可能应该是本地输入”是误报：typelib 在运行时读。
       ("python-pycairo" ,python-pycairo)
       ("gobject-introspection" ,gobject-introspection)
       ("gtk" ,gtk)
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("pango" ,pango)
       ("graphene" ,graphene)
       ("harfbuzz" ,harfbuzz)
       ("hicolor-icon-theme" ,hicolor-icon-theme)
       ("adwaita-icon-theme" ,adwaita-icon-theme)
       ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
       ;; 宿主 native 运行时 Proton/Wine 子进程按裸 soname 加载这些库；
       ;; 覆盖 X11/Wayland 显示、gnutls 加密验签、音频、控制器与 winedmo 音视频解码。
       ("vulkan-loader" ,vulkan-loader)
       ("freetype" ,freetype)
       ("libx11" ,libx11)
       ("libxcomposite" ,libxcomposite)
       ("libxcursor" ,libxcursor)
       ("libxext" ,libxext)
       ("libxfixes" ,libxfixes)
       ("libxinerama" ,libxinerama)
       ("libxi" ,libxi)
       ("libxrandr" ,libxrandr)
       ("libxrender" ,libxrender)
       ("libxxf86vm" ,libxxf86vm)
       ("dbus" ,dbus)
       ("fontconfig-minimal" ,fontconfig)
       ("gnutls" ,gnutls)
       ("gcc:lib" ,gcc "lib")
       ("mesa" ,mesa)
       ("libdrm" ,libdrm)
       ("wayland" ,wayland)
       ("xkeyboard-config" ,xkeyboard-config)
       ("libxml2" ,libxml2)
       ("alsa-lib" ,alsa-lib)
       ("pulseaudio" ,pulseaudio)
       ("pipewire" ,pipewire)
       ("eudev" ,eudev)
       ("libusb" ,libusb)
       ("zlib" ,zlib)
       ("bzip2" ,bzip2)
       ("xz" ,xz)
       ("dav1d" ,dav1d)
       ("libva" ,libva)
       ("libvdpau" ,libvdpau)
       ("mit-krb5" ,mit-krb5)
       ("pcsc-lite" ,pcsc-lite)
       ;; 运行时要用 gsettings（深色主题探测），同为 lint 误报。
       ("glib:bin" ,glib "bin")
       ("xdg-utils" ,xdg-utils)))
    (properties `((upstream-name . "wegame-launcher")))
    (home-page "https://github.com/SHORiN-KiWATA/wegame-launcher")
    (synopsis "Install and run Tencent WeGame with Proton")
    (description
     "WeGame Launcher is a small GTK4 launcher that installs the official
Tencent WeGame offline package into its own Wine prefix and runs it with
WE-Proton, a Proton fork that fixes WeGame's problems under Wine.  WE-Proton
and the Steam Linux Runtime it runs in are downloaded automatically when they
are not installed, and any other Proton can be picked by hand.  Everything
lives in @file{~/.wegame-launcher}; downloads and logs go to
@file{~/.cache/wegame-launcher}.  Optional gamescope, MangoHud and passt
support is used when those programs are on @env{PATH}.  This package provides
the prebuilt upstream release.")
    (license license:gpl3)))
