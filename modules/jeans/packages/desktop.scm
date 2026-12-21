;;; SPDX-FileCopyrightText: 2024, 2025 Murilo <murilo@disroot.org>
;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; nosDshell 包定义移植自 nosd-pkgs channel 的 guix/nosd/packages.scm
;;; （44fbf88）。

(define-module (jeans packages desktop)
  #:use-module (gnu packages)
  #:use-module (gnu packages admin)       ; fastfetch-minimal
  #:use-module (gnu packages algebra)     ; fftw
  #:use-module (gnu packages assembly)    ; nasm
  #:use-module (gnu packages audio)       ; cava
  #:use-module (gnu packages backup)      ; libarchive
  #:use-module (gnu packages base)        ; glibc
  #:use-module (gnu packages bash)        ; bash-minimal
  #:use-module (gnu packages bootstrap)   ; glibc-dynamic-linker
  #:use-module (gnu packages calendar)    ; khal
  #:use-module (gnu packages compression) ; zlib, lz4
  #:use-module (gnu packages cpp)         ; nlohmann-json
  #:use-module (gnu packages cups)        ; cups
  #:use-module (gnu packages sqlite)      ; sqlite-next
  #:use-module (gnu packages elf)         ; patchelf
  #:use-module (gnu packages fcitx5)      ; fcitx5
  #:use-module (gnu packages fontutils)   ; fontconfig, freetype
  #:use-module (gnu packages freedesktop) ; wayland, xdg-utils, xdg-user-dirs
  #:use-module (gnu packages gcc)         ; gcc:lib
  #:use-module (gnu packages gettext)     ; gettext-minimal
  #:use-module (gnu packages gl)          ; mesa (libgbm), libglvnd
  #:use-module (gnu packages glib)        ; dbus, gobject-introspection
  #:use-module (gnu packages golang)      ; go-1.27
  #:use-module (gnu packages gnome)       ; network-manager, glib-networking, libsoup
  #:use-module (gnu packages gstreamer)   ; gstreamer, gst-plugins-base, gst-plugins-good
  #:use-module (gnu packages gtk)         ; gtk+, harfbuzz, cairo, pango, at-spi2-core
  #:use-module (gnu packages guile)       ; guile-3.0
  #:use-module (gnu packages hardware)    ; ddcutil
  #:use-module (gnu packages ibus)        ; ibus
  #:use-module (gnu packages icu4c)       ; icu4c
  #:use-module (gnu packages image)       ; libheif, grim, slurp
  #:use-module (gnu packages image-processing) ; opencv
  #:use-module (gnu packages imagemagick) ; imagemagick
  #:use-module (gnu packages kde-plasma)  ; layer-shell-qt
  #:use-module (gnu packages linux)       ; alsa-lib, eudev, pipewire
  #:use-module (gnu packages maths)       ; glm
  #:use-module (gnu packages multiprecision) ; gmp
  #:use-module (gnu packages networking)  ; socat
  #:use-module (gnu packages nss)         ; nss, nspr
  #:use-module (gnu packages pdf)         ; poppler
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages pulseaudio)  ; pulseaudio
  #:use-module (gnu packages python)      ; python-minimal
  #:use-module (gnu packages python-build) ; python-setuptools-scm
  #:use-module (gnu packages python-xyz)  ; python-screeninfo, python-platformdirs, python-pillow, ...
  #:use-module (gnu packages qt)          ; qtbase, qtsvg
  #:use-module (gnu packages rust)        ; rust
  #:use-module (gnu packages sdl)         ; sdl2
  #:use-module (gnu packages tcl)         ; expect
  #:use-module (gnu packages tls)         ; openssl
  #:use-module (gnu packages video)       ; ffmpeg, mpv
  #:use-module (gnu packages virtualization) ; bubblewrap
  #:use-module (gnu packages version-control) ; git-minimal
  #:use-module (gnu packages vulkan)      ; vulkan-loader
  #:use-module (gnu packages webkit)      ; webkitgtk-for-gtk3
  #:use-module (gnu packages window-management) ; quickshell
  #:use-module (gnu packages xml)         ; expat
  #:use-module (gnu packages xdisorg)     ; libdrm, libxkbcommon
  #:use-module (gnu packages xorg)        ; libice, libsm, libx11, libxcb, libxcomposite, ...
  #:use-module (guix build-system cargo)
  #:use-module (guix build-system cmake)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system go)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system python)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (jeans build-system binary)
  #:use-module (jeans packages golang)
  #:use-module (jeans packages rust-crates)
  #:use-module (guix utils)               ; substitute-keyword-arguments
  #:use-module ((guix licenses)
                #:prefix license:)
  #:use-module ((nonguix licenses)
                #:prefix license:))

(define-public waypaper
  (package
    (name "waypaper")
    (version "2.9")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/anufrievroman/waypaper")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0m0j6r9knz2by7ajnp6lvkm56lgwkyrx4lg5myk1h93yal1mpfss"))))
    (build-system python-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (delete 'sanity-check)
          (add-after 'install 'wrap-gi-typelib
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let ((out (assoc-ref outputs "out"))
                    (gi-path (getenv "GI_TYPELIB_PATH")))
                (wrap-program (string-append out "/bin/waypaper")
                  `("GI_TYPELIB_PATH" ":" prefix
                    (,gi-path)))))))))
    (native-inputs (list python-setuptools-scm pkg-config
                         gobject-introspection))
    (inputs `(("bash-minimal" ,bash-minimal)))
    (propagated-inputs (list gtk+
                             python-pygobject
                             python-platformdirs
                             python-pillow
                             python-imageio
                             python-imageio-ffmpeg
                             python-screeninfo
                             socat))
    (home-page "https://github.com/anufrievroman/waypaper")
    (synopsis "GUI wallpaper manager for Wayland and Xorg Linux systems")
    (description
     "Waypaper is a simple GUI wallpaper manager for Linux, supporting both Wayland
and Xorg.")
    (license license:gpl3)))

;; ai-usagebar is a Rust waybar widget that reports Claude/GPT/GLM/OpenRouter
;; plan usage.  The release tarball ships two dynamically-linked glibc ELFs
;; (ai-usagebar CLI + ai-usagebar-tui) with no bundled libraries; the only
;; external program it may spawn (grok) is located via an absolute path in
;; config.toml, so no PATH wrapper is needed.  Patch the interpreter and
;; append a RUNPATH covering glibc and libgcc_s, then install both binaries.
;; 已迁移到 binary-build-system（纯参数迁移，等价 RPATH）。
(define-public ai-usagebar-bin
  (package
    (name "ai-usagebar-bin")
    (version "1.61.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/akitaonrails/ai-usagebar/releases/download/"
             "v" version "/ai-usagebar-linux-x86_64.tar.gz"))
       (sha256
        (base32 "05lmhva46f91sqfczpqdwm2rbyi05sy75pkqrs9ym0lnaqifykb3"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:install-plan
      #~'(("ai-usagebar" "bin/ai-usagebar")
          ("ai-usagebar-tui" "bin/ai-usagebar-tui"))
      #:patchelf-plan
      #~'(("bin/ai-usagebar")
          ("bin/ai-usagebar-tui"))))
    (inputs
     `(("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")))
    ;; Release assets are ai-usagebar-linux-x86_64.tar.gz; upstream-name is
    ;; the filename prefix before the version, tags use v*.
    (properties `((upstream-name . "ai-usagebar")))
    (home-page "https://github.com/akitaonrails/ai-usagebar")
    (synopsis "Waybar widget for AI coding assistant usage")
    (description "AI UsageBar is a Rust waybar widget that monitors plans and
credits of AI coding assistants: Claude, Codex, GLM, Kimi, Grok, Cursor,
OpenRouter and more.  It reads each vendor's local credential or state files,
queries usage endpoints where needed, and renders a compact bar text with
percentage, reset timer and tooltip for the waybar panel.  It ships both the
@command{ai-usagebar} CLI (JSON output for custom widgets) and an interactive
@command{ai-usagebar-tui}.  This package provides the prebuilt binary
release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;; Satty 上游（Satty-org/Satty，MPL-2.0）在 GitHub Releases 发布 x86_64 与
;; aarch64 预编译 tarball。本通道分发 x86_64 预编译产物、不从源码构建，故加
;; -bin。主二进制为动态 PIE ELF，走标准
;; GTK4 + libadwaita 栈：NEEDED 覆盖 gtk/libadwaita/pango/gdk-pixbuf/
;; glib(gio、gobject)/fontconfig/gcc:lib/glibc，patchelf 设 interpreter 与
;; RUNPATH。GTK GUI 运行时需要 gsettings schema 与 hicolor 图标，wrapper 以
;; prefix 语义补 GSETTINGS_SCHEMA_DIR 与 XDG_DATA_DIRS（保留系统原值）。
;; tarball 自带的 bin / desktop / 图标 / man / shell completions 一律按上游
;; 原名安装，-bin 记号只留在 Guix 包名与 share/doc 命名空间。
;; 版本锁定 0.20.1：上游自 0.21 起改用带 glibc 2.43 的构建环境，其预编译
;; 二进制的 GLIBC_2.43 verneed 超过 Guix 的 glibc 2.41，运行即报
;; "version GLIBC_2.43 not found"，patchelf/wrapper 均无法修复；0.20.1 最高
;; 只需 GLIBC_2.39，可正常运行。故 pin 0.20.1 并排除自动更新（否则 CI 升到
;; 0.21+ 会再撞墙）；0.20.1 的 tarball 不含 man page。
;; 资产文件名 satty-x86_64-unknown-linux-gnu.tar.gz 不含版本号，tag 为
;; v0.20.1，upstream-name 取资产前缀 "satty"。
(define-public satty-bin
  (package
    (name "satty-bin")
    (version "0.20.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/Satty-org/Satty/releases/download/"
             "v" version "/satty-x86_64-unknown-linux-gnu.tar.gz"))
       (sha256
        (base32 "14k06i8pkpkmybb4p9j3f234vzmvij70jadjxjq6p436q0xmlnpa"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:install-plan
      #~'(("satty" "bin/satty")
          ("satty.desktop" "share/applications/satty.desktop")
          ("assets/satty.svg"
           "share/icons/hicolor/scalable/apps/satty.svg")
          ("completions/satty.bash"
           "share/bash-completion/completions/satty")
          ("completions/_satty" "share/zsh/site-functions/_satty")
          ("completions/satty.fish"
           "share/fish/vendor_completions.d/satty.fish")
          ("completions/satty.elv" "share/elvish/lib/satty.elv")
          ("completions/satty.nu"
           "share/nushell/vendor/autoload/satty.nu"))
      #:patchelf-plan
      #~'(("bin/satty"))
      #:desktop-files
      #~'(("share/applications/satty.desktop" "bin/satty" "satty"))
      ;; 上游 tarball 是散装根且带 assets/、completions/、man/ 等子目录，
      ;; gnu-unpack 的 first-subdirectory 会误 chdir 进首个小子目录，令
      ;; install-plan 的相对 SRC 落空；改为原地 tar 解压、不切换目录。
      #:phases
      #~(modify-phases %standard-phases
           (replace 'unpack
             (lambda* (#:key source #:allow-other-keys)
               (invoke "tar" "xvf" source))))
      #:wrap-plan
      #~(list
         (list "bin/satty"
               (list "GSETTINGS_SCHEMA_DIR" ":" 'prefix
                     (list (string-append #$gtk
                                          "/share/glib-2.0/schemas")
                           (string-append #$libadwaita
                                          "/share/glib-2.0/schemas")))
               (list "XDG_DATA_DIRS" ":" 'prefix
                     (list (string-append #$output "/share")))))))
    (inputs
     `(("gtk" ,gtk)
       ("libadwaita" ,libadwaita)
       ("pango" ,pango)
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("glibc" ,glibc)))
    (properties `((upstream-name . "satty")))
    (home-page "https://github.com/Satty-org/Satty")
    (synopsis "Modern screenshot annotation tool")
    (description
     "Satty is a modern screenshot annotation tool for Wayland and X11.  It
reads an image from a file or standard input, lets you annotate it with
arrows, text, shapes, numbered markers, highlights and blur, then copies the
result to the clipboard or saves it to a file.  This package provides the
prebuilt upstream binary release.")
    (license license:mpl2.0)
    (supported-systems '("x86_64-linux"))))

;;; satty (source build): same upstream as satty-bin, built from the git tree
;;; at 0.22.0.  Building from source lifts the binary package's 0.20.1 pin —
;; Waywallen bundles its entire Qt6/ffmpeg/Vulkan-stack in the AppImage
;; (usr/lib).  Only a handful of libraries are not bundled and must come from
;; Guix: the C runtime (glibc, libgcc_s), the Vulkan ICD loader, libgbm (mesa)
;; and libwayland-client.  The AppRun layout ($ORIGIN/../lib + qt.conf) is
;; preserved verbatim under lib/waywallen so Qt finds its plugins and QML
;; modules; patchelf only repoints the interpreter and appends the Guix store
;; dirs to RUNPATH.
;;
;; The wrapper additionally covers two bundle gaps: it appends Guix's qtsvg
;; plugin dir to QT_PLUGIN_PATH (the bundle ships no SVG icon engine, so
;; themed SVG icons would render blank) and bridges plugin discovery —
;; upstream scans only <exec>/../share/waywallen and $XDG_DATA_HOME/waywallen,
;; never XDG_DATA_DIRS, so every XDG_DATA_DIRS entry containing a
;; waywallen/plugins/ tree is passed as a --plugin root.
;; 已迁移到 binary-build-system：解包/install/patchelf 走参数（目录条目），
;; 手写 Qt wrapper 与 desktop 入口保留自定义 phase。
(define-public waywallen-bin
  (package
    (name "waywallen-bin")
    (version "0.7.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/waywallen/waywallen/releases/download/v"
             version
             "/waywallen-" version "-x86_64.AppImage"))
       (sha256
        (base32 "0f3kqgw79x15rp3qq1flbs1y5c56nix5fvqc268bkjfyh7q88sap"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'appimage-7z
      #:install-plan
      #~'(("usr/" "lib/waywallen/")
          ;; The AppImage root carries org.waywallen.waywallen.svg as a
          ;; relative symlink into usr/, which would dangle once installed;
          ;; copy the real file instead.
          ("usr/share/icons/hicolor/scalable/apps/org.waywallen.waywallen.svg"
           "share/icons/hicolor/scalable/apps/"))
      ;; lib-dir 必须指向旧 RPATH 首项 lib/waywallen/lib，故 app-dir 取嵌套路径。
      #:app-dir "waywallen/lib"
      ;; 无 SPEC 条目：RPATH 取 lib-dir + 全部 inputs 的 /lib（与旧逻辑一致，
      ;; 旧逻辑里不存在 /lib 的 input 本就是死条目）。
      #:patchelf-plan
      #~'(("lib/waywallen"))
      #:modules '((jeans build binary)
                  (guix build utils)
                  (ice-9 format)
                  (srfi srfi-26))
      #:phases
      #~(modify-phases %standard-phases
          ;; 解包/install/patchelf 已由上参数承担；此处只保留手写 Qt
          ;; wrapper 与 desktop 入口。
          (add-after 'patchelf 'build-wrapper
            (lambda _
              ;; Reproduce the AppRun contract: expose the bundled Qt
              ;; plugins / QML modules and the bundled libs, then exec the
              ;; daemon which spawns the UI, renderers and layer shell.
              ;; The bundled Qt ships no iconengines/ (no libqsvgicon.so),
              ;; so themed SVG icons would all render blank; qtsvg's plugin
              ;; dir is appended to QT_PLUGIN_PATH to provide the engine
              ;; (the wrapper's LD_LIBRARY_PATH keeps the bundled Qt 6.x
              ;; libraries first, so the plugin resolves against them).
              ;; The UI embeds its Material Symbols icon font as .woff2 in
              ;; its resources; decoding WOFF2 requires a brotli-enabled
              ;; freetype, so the freetype input is freetype-with-brotli
              ;; and its lib dir goes into LD_LIBRARY_PATH right after
              ;; $ROOT/lib — otherwise the plain freetype pulled in
              ;; transitively (e.g. via fontconfig's RUNPATH) wins the
              ;; soname race and every icon falls back to rendering its
              ;; ligature name as text ("check", "delete", ...).
              (let* ((bin (string-append #$output "/bin"))
                     (root (string-append #$output "/lib/waywallen"))
                     (qtsvg-plugins
                      (string-append #$(this-package-input "qtsvg")
                                     "/lib/qt6/plugins"))
                     (freetype-lib
                      (string-append #$(this-package-input
                                        "freetype-with-brotli")
                                     "/lib"))
                     (wrapper (string-append bin "/waywallen")))
                (mkdir-p bin)
                (call-with-output-file wrapper
                  (lambda (port)
                    (format port "#!~a/bin/bash~%" #$bash-minimal)
                    (format port "set -e~%")
                    (format port "ROOT=\"~a\"~%" root)
                    (format port
                            "export LD_LIBRARY_PATH=\"")
                    (format port "$ROOT/lib:~a" freetype-lib)
                    (format port "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"~%")
                    (format port "export QT_PLUGIN_PATH=\"")
                    (format port "$ROOT/plugins:~a" qtsvg-plugins)
                    (format port "${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}\"~%")
                    (format port "export QML2_IMPORT_PATH=\"")
                    (format port "$ROOT/qml${QML2_IMPORT_PATH:+:$QML2_IMPORT_PATH}\"~%")
                    (format port "export QML_IMPORT_PATH=\"$QML2_IMPORT_PATH\"~%")
                    ;; Waywallen only scans <exec>/../share/waywallen and
                    ;; $XDG_DATA_HOME/waywallen for plugins — it never reads
                    ;; XDG_DATA_DIRS, which is how Guix profiles expose their
                    ;; share/ tree.  Bridge the two: every XDG_DATA_DIRS entry
                    ;; containing waywallen/plugins/ is passed as a --plugin
                    ;; root (upstream expects the prefix dir and the flag is
                    ;; repeatable), so profile-installed plugins are found.
                    (format port "seen=\"\"~%")
                    (format port "xdg_ifs=$IFS~%")
                    (format port "IFS=:~%")
                    (format port "for d in $XDG_DATA_DIRS; do~%")
                    (format port "  IFS=$xdg_ifs~%")
                    (format port "  [ -d \"$d/waywallen/plugins\" ] || continue~%")
                    (format port "  case \" $seen \" in *\" $d \"*) continue;; esac~%")
                    (format port "  seen=\"$seen $d\"~%")
                    (format port "  set -- \"$@\" --plugin \"$d/waywallen\"~%")
                    (format port "  IFS=:~%")
                    (format port "done~%")
                    (format port "IFS=$xdg_ifs~%")
                    (format port "exec \"$ROOT/bin/waywallen\" \"$@\"~%")))
                (chmod wrapper #o755))))
          (add-after 'build-wrapper 'install-desktop-entry
            (lambda _
              (let ((apps (string-append #$output "/share/applications")))
                (mkdir-p apps)
                (call-with-output-file
                    (string-append apps "/org.waywallen.waywallen.desktop")
                  (lambda (port)
                    (format port "[Desktop Entry]~%")
                    (format port "Type=Application~%")
                    (format port "Name=Waywallen~%")
                    (format port "GenericName=Wallpaper Manager for Linux~%")
                    (format port "Comment=Dynamic wallpaper manager for Linux~%")
                    (format port "Exec=~a/bin/waywallen~%" #$output)
                    (format port "Icon=org.waywallen.waywallen~%")
                    (format port "Terminal=false~%")
                    (format port "Categories=Graphics;Qt;~%")
                    (format port "Keywords=wallpaper;pipewire;vulkan;~%")
                    (format port "StartupNotify=true~%")))))))))
    (native-inputs (list p7zip))
    ;; The AppImage bundles Qt6, ffmpeg and the codec stack; these inputs only
    ;; cover the libraries the bundle expects from the host (the C runtime,
    ;; GL/Vulkan dispatch, Wayland, X11/xcb/xkbcommon, and the font stack).
    ;; freetype is the brotli-enabled variant: the UI's Material Symbols icon
    ;; font is an embedded .woff2 that a plain freetype cannot decode.
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("qtsvg" ,qtsvg)
       ("mesa" ,mesa)
       ("libglvnd" ,libglvnd)
       ("vulkan-loader" ,vulkan-loader)
       ("wayland" ,wayland)
       ("libdrm" ,libdrm)
       ("dbus" ,dbus)
       ("fontconfig-minimal" ,fontconfig)
       ("freetype-with-brotli" ,freetype-with-brotli)
       ("harfbuzz" ,harfbuzz)
       ("libice" ,libice)
       ("libsm" ,libsm)
       ("libx11" ,libx11)
       ("libxcb" ,libxcb)
       ("libxkbcommon" ,libxkbcommon)
       ("zlib" ,zlib)))
    ;; Release assets are waywallen-<version>-x86_64.AppImage; upstream-name is
    ;; the filename prefix before the version.
    (properties `((upstream-name . "waywallen")))
    (home-page "https://github.com/waywallen/waywallen")
    (synopsis "Dynamic wallpaper manager for Linux desktops")
    (description "Waywallen is a dynamic wallpaper manager for Linux that began
as a Wallpaper Engine plugin for KDE.  It renders image, video and web
wallpapers using Vulkan and VA-API hardware decoding, and integrates with the
desktop through a Wayland layer shell and a QtQuick interface.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Minimal shared-library ffmpeg 7.x.  Guix only ships ffmpeg 8.x/6.x/5.x/4.x
;;; (no 7.x), but the open-wallpaper-engine @code{wescene-renderer} is linked
;;; against the ffmpeg 7 sonames (libavformat.so.61, libavcodec.so.61,
;;; libavutil.so.59, libswscale.so.8, libswresample.so.5).  This private helper
;;; pins 7.1.5 and builds only the shared libraries with ffmpeg's native
;;; codecs (which is sufficient for *decoding* video wallpapers); external
;;; codec libraries are deliberately omitted to keep the build fast.
(define ffmpeg-7
  (package
    (inherit ffmpeg)
    (name "ffmpeg-7")
    (version "7.1.5")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://ffmpeg.org/releases/ffmpeg-"
                           version ".tar.xz"))
       (sha256
        (base32
         "13smbpyfdy9w5clq1l3fv733i5djzm0k8iv2s4y5xqzrr84qarny"))))
    (outputs '("out"))
    (inputs (list zlib))
    (native-inputs (list pkg-config nasm))
    ;; ffmpeg ships a hand-written configure (not autoconf) that rejects the
    ;; CONFIG_SHELL=/--build= arguments gnu-build-system's default phase adds;
    ;; the inherited package keeps ffmpeg's custom @code{configure} phase and
    ;; only the configure-flags/tests are overridden here.
    (arguments
     (substitute-keyword-arguments (package-arguments ffmpeg)
       ((#:tests? old #f) #f)
       ((#:configure-flags old '())
        #~(list "--enable-shared"
                "--disable-static"
                "--enable-gpl"
                "--disable-doc"
                "--disable-programs"
                "--enable-runtime-cpudetect"
                "--enable-zlib"))))))

;; Open Wallpaper Engine is a Waywallen plugin: a Vulkan scene renderer
;; (waywallen-wescene-renderer) plus a CEF-backed web renderer
;; (waywallen-weweb-renderer + libcef.so and the CEF runtime) and a Steam
;; Workshop source.  Upstream ships a single prebuilt zstd-zipped plugin tree
;; per architecture; this package installs it verbatim under the directory
;; Waywallen's plugin scanner searches for system plugins.
;; 已迁移到 binary-build-system：install-plan 逐项落盘 + 目录 patchelf-plan
;;（#:preserve-rpath? #t 保 $ORIGIN 首项）+ renderer chmod 小 phase。
(define-public open-wallpaper-engine-bin
  (package
    (name "open-wallpaper-engine-bin")
    (version "0.4.3")
    (source
     (origin
       (method url-fetch)
       ;; 0.4.0 起上游把资产名从 org.waywallen.open-wallpaper-engine-<ver>
       ;; 改成 open-wallpaper-engine-<ver>，upstream-name 同步改；否则
       ;; updater 拼出的旧 URL 404（issue #105 的「无法计算 hash」）。
       (uri (string-append
             "https://github.com/waywallen/open-wallpaper-engine/releases/download/v"
             version
             "/open-wallpaper-engine-" version
             "-linux-x86_64.zip"))
       (sha256
        (base32 "1jaf3b6qj710ns7m3y488kmgf9ayjk6yrgz1nj01gkcslp68avpz"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; zstd 压缩的 zip（PK 6.3），系统 unzip 读不了，走 bsdtar。
      #:unpack-method 'bsdtar
      ;; 0.4.0 起压缩包布局改了：顶层 lib/ 取消，两个渲染器与 CEF 全在
      ;; bin/ 下（bin/owe-scene、bin/weweb/owe-web），其余文件位置不变。
      #:install-plan
      #~'(("bin" "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/bin")
          ("wallpaper_engine"
           "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/wallpaper_engine")
          ("i18n" "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/i18n")
          ("main.lua"
           "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/main.lua")
          ("plugin.toml"
           "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/plugin.toml")
          ("files.txt"
           "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/files.txt")
          ;; [plugin.probe] entry = "probe.lua" for scene types. files.txt
          ;; lists it; omitting it makes the plugin fail the file check.
          ("probe.lua"
           "share/waywallen/plugins/org.waywallen.open-wallpaper-engine/probe.lua"))
      ;; 目录条目递归整棵插件树；#:preserve-rpath? #t 保留 $ORIGIN 首项，
      ;; 使 bundled CEF 库互相找到（旧逻辑 $ORIGIN 写死首项）。
      #:preserve-rpath? #t
      #:patchelf-plan
      ;; SPEC 显式指向 waywallen-bin 的嵌套 lib 目录：0.3.1 起 renderer
      ;; NEEDED 宿主 daemon 提供的 libwaywallen-bridge.so，该库在
      ;; waywallen-bin 的 lib/waywallen/lib/ 下（非顶层 /lib，
      ;; auto-lib-dirs 收集不到）。
      #~'(("share/waywallen/plugins/org.waywallen.open-wallpaper-engine"
           ("waywallen-bin" "/lib/waywallen/lib")
           ;; Guix 的 nss 把库装在 lib/nss/ 子目录而非顶层 /lib，
           ;; 0.3.2 起 bundled libcef.so 新增传递依赖 libnss3.so，
           ;; auto-lib-dirs 收不到，必须显式补。
           ("nss" "/lib/nss")))
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'make-executable
            (lambda _
              (for-each
               (lambda (f) (chmod (string-append #$output "/" f) #o755))
               (list (string-append "share/waywallen/plugins/"
                                    "org.waywallen.open-wallpaper-engine/bin/"
                                    "owe-scene")
                     (string-append "share/waywallen/plugins/"
                                    "org.waywallen.open-wallpaper-engine/bin/weweb/"
                                    "owe-web"))))))))
    (native-inputs (list libarchive))
    ;; The plugin bundles CEF (Chromium) and the scene/web renderer binaries;
    ;; these inputs cover only the libraries those binaries expect from the
    ;; host.  ffmpeg-7 supplies the libav*/libsw* sonames the wescene-renderer
    ;; is linked against (Guix has no ffmpeg 7.x).  libva covers the VA-API
    ;; sonames and pulseaudio libpulse.so.0 (scene audio); without the latter
    ;; the renderer dies with exit 127 before IPC connect.  waywallen-bin
    ;; supplies libwaywallen-bridge.so (0.3.1+: the renderers link the host
    ;; daemon's bridge ABI; the plugin zip no longer bundles it).
    (inputs
     `(("glibc" ,glibc)
       ("waywallen-bin" ,waywallen-bin)
       ("gcc:lib" ,gcc "lib")
       ("mesa" ,mesa)
       ("vulkan-loader" ,vulkan-loader)
       ("freetype" ,freetype)
       ("fontconfig-minimal" ,fontconfig)
       ("lz4" ,lz4)
       ("ffmpeg-7" ,ffmpeg-7)
       ("libva" ,libva)
       ("pulseaudio" ,pulseaudio)
       ("at-spi2-core" ,at-spi2-core)
       ("glib" ,glib)
       ("nss" ,nss)
       ("nspr" ,nspr)
       ("dbus" ,dbus)
       ("cups" ,cups)
       ("libx11" ,libx11)
       ("libxcomposite" ,libxcomposite)
       ("libxdamage" ,libxdamage)
       ("libxext" ,libxext)
       ("libxfixes" ,libxfixes)
       ("libxrandr" ,libxrandr)
       ("libxcb" ,libxcb)
       ("libxkbcommon" ,libxkbcommon)
       ("expat" ,expat)
       ("cairo" ,cairo)
       ("pango" ,pango)
       ("eudev" ,eudev)
       ("alsa-lib" ,alsa-lib)))
    ;; Release assets are open-wallpaper-engine-<ver>-linux-*.zip;
    ;; upstream-name is the filename prefix before the version, tags use v*.
    (properties
     `((upstream-name . "open-wallpaper-engine")
       (release-tag-prefix . "^v")))
    (home-page "https://github.com/waywallen/open-wallpaper-engine")
    (synopsis "Wallpaper Engine plugin for the Waywallen wallpaper daemon")
    (description
     "Open Wallpaper Engine is an open-source scene and web renderer plus a Steam
Workshop source plugin for the Waywallen wallpaper daemon.  It renders
Wallpaper Engine scene (@code{.pkg}), video and web wallpapers using Vulkan,
and ships two Waywallen renderer subprocesses: the @code{wescene} Vulkan
scene/video renderer and the @code{weweb} CEF-backed web renderer.  The host
daemon is provided by the @code{waywallen-bin} package; installing both in the
same Guix profile is enough for Waywallen to discover the plugin.")
    (license license:gpl2)
    (supported-systems '("x86_64-linux"))))

;; MSIME（水杉输入法）的 Linux 桌面发布物：IBus 宿主与 Fcitx5 插件是两条并列的
;; 系统入口，链接同一份 libmsime_host_api。
;;
;; 安装布局刻意保持上游的 /usr 前缀形状：Linux 宿主按自身可执行文件路径推导
;; install_prefix，再取 <prefix>/share/msime-client；装进 $out/bin 后该推导自然
;; 落在 $out/share/msime-client。上游给 bin/ 下的 ELF 写的是
;; $ORIGIN/../lib/x86_64-linux-gnu/msime-client，fcitx5 插件写的是
;; $ORIGIN/../msime-client，与 $out 布局重合，故 preserve-rpath? 保留相对段，
;; 只附加 Guix 库路径。
;;
;; 发行版前缀写死在 IBus 组件 XML、Fcitx5 addon 的 Library=、desktop 条目里，
;; 装完统一改写为 $out 绝对路径。
;;
;; 上游用 systemd 用户单元托管三个常驻 provider（online.socket/.service、
;; voice.socket/.service、clipboard.service），其中 online 与 voice 由 socket
;; 激活。Guix 没有 systemd，这些单元文件装进去永远不会被消费，所以不安装；
;; 同等能力由 jeans home services 的 home-msime-service-type 起成用户 Shepherd
;; 服务（见 modules/jeans/home/services/desktop.scm）。没有该服务时，上游
;; msime-linux-setup 会提示用 msime-linux-provider-session online|voice 手动启动。
;;
;; 主词库（msime-pinyin.db、msime-wubi.db 等，合计约 320 MiB）不在发布物内，
;; 由 msime-linux-setup 在用户首次配置时下载。
(define-public msime-bin
  (package
    (name "msime-bin")
    (version "0.19.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/metasequoiaime/msime/releases/download/"
             "linux-v" version "/msime-linux-" version
             "-linux-x86_64.tar.gz"))
       (sha256
        (base32 "1fqx25fwy96hl0x6wbazz6pdccrilgl5kbnziksqp2fajxg9ygjw"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:install-plan
      #~'(("usr/bin/" "bin/")
          ("usr/lib/x86_64-linux-gnu/" "lib/x86_64-linux-gnu/")
          ;; 逐目录安装而不是整棵 usr/share，是为了排除上游的 systemd 用户单元
          ;; （usr/share/systemd）与 systemctl 驱动的 autostart 条目
          ;; （etc/xdg/autostart）；两者在 Guix 下都没有消费者。
          ("usr/share/applications/" "share/applications/")
          ("usr/share/doc/" "share/doc/")
          ("usr/share/fcitx5/" "share/fcitx5/")
          ("usr/share/ibus/" "share/ibus/")
          ("usr/share/icons/" "share/icons/")
          ("usr/share/msime-client/" "share/msime-client/"))
      #:patchelf-plan
      #~'(("bin")
          ("lib/x86_64-linux-gnu"))
      #:preserve-rpath? #t
      ;; 上游的官方开关（apps/desktop/src-tauri/src/update_check.rs 注释 +
      ;; crates/client-services/src/update_check/background.rs 的
      ;; background_check_disabled：非空且非 "0" 即生效）：Linux 包里只做
      ;; 后台检查与桌面通知，不能在应用内安装，升级归包管理器。设了就不再
      ;; 后台联网，「关于」页的手动检查照常可用。
      #:wrap-plan
      #~'(("bin/msime-linux-desktop"
           ("MSIME_DISABLE_UPDATE_CHECK" = ("1"))))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'rewrite-absolute-paths
            (lambda* (#:key outputs #:allow-other-keys)
              (let ((out (assoc-ref outputs "out")))
                ;; IBus 组件的 exec 必须指向 store 内的启动器。
                (substitute* (string-append
                              out "/share/ibus/component/msime-linux.xml")
                  (("/usr/bin/") (string-append out "/bin/"))
                  (("/etc/msime-client/")
                   (string-append out "/etc/msime-client/")))
                ;; Fcitx5 按 addon.conf 的 Library= 绝对路径加载插件。
                (substitute* (string-append out "/share/fcitx5/addon/msime.conf")
                  (("Library=/usr/lib/x86_64-linux-gnu/fcitx5/")
                   (string-append "Library=" out
                                  "/lib/x86_64-linux-gnu/fcitx5/")))
                (substitute* (string-append
                              out "/share/applications/msime-linux.desktop")
                  (("/usr/bin/") (string-append out "/bin/")))
                ;; 两个启动脚本里的系统级配置回退路径。
                (for-each (lambda (script)
                            (substitute* script
                              (("/etc/msime-client/")
                               (string-append out "/etc/msime-client/"))))
                          (list (string-append out "/bin/msime-linux-settings")
                                (string-append
                                 out "/bin/msime-linux-ibus-launcher")))))))))
    (inputs
     `(("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("alsa-lib" ,alsa-lib)
       ("gtk+" ,gtk+)
       ("gtk" ,gtk)
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("cairo" ,cairo)
       ("pango" ,pango)
       ("glib" ,glib)
       ("dbus" ,dbus)
       ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)
       ("libsoup" ,libsoup)
       ("ibus" ,ibus)
       ("fcitx5" ,fcitx5)
       ("libxkbcommon" ,libxkbcommon)
       ("wayland" ,wayland)
       ("libx11" ,libx11)
       ("libxext" ,libxext)
       ("libxfixes" ,libxfixes)
       ("libxrandr" ,libxrandr)
       ("python" ,python)))
    (properties `((upstream-name . "msime")
                  (release-tag-prefix . "^linux-v")))
    (home-page "https://github.com/metasequoiaime/msime")
    (synopsis "Chinese input method with IBus and Fcitx5 engines")
    (description
     "MSIME (Metasequoia IME) is a Chinese input method for Android, iOS,
macOS, Linux, Windows and HarmonyOS built on one shared input engine.  This
package provides the prebuilt Linux desktop release: the IBus engine host,
the Fcitx5 addon and the Tauri settings application, plus the bundled offline
dictionaries, sound packs and the online/voice provider services.

The main typing dictionaries (@file{msime-pinyin.db}, @file{msime-wubi.db}
and the bigram model, about 320 MiB in total) are not part of the release;
the first-run page downloads them into the user data directory.  The optional
online, voice and clipboard providers are not started by the package: enable
them with the @code{home-msime-service-type} Guix Home service, or run
@command{msime-linux-provider-session online} (or @code{voice}) by hand.  This
package provides the prebuilt upstream Linux release.")
    (license license:gpl3)
    (supported-systems '("x86_64-linux"))))

;;; flea (prebuilt release): the 0.4.2 window is a GPUI application, so the
;;; binary pair is Rust throughout and links no Qt; the QML tree is still
;;; shipped as data, but FLEA_FRONTEND=qml is refused at startup.  The
;;; binaries look their data up as FLEA_UI, FLEA_SHELF, FLEA_I18N,
;;; FLEA_UDISKS first (paths.rs, shelfplugin.rs, i18n/mod.rs,
;;; backend/flashhelper.rs) and fall back to /usr/share/flea or
;;; /usr/lib/flea, hence the wrapper.  libexec/flea holds five helper
;;; programs started by D-Bus or by flea itself; the two D-Bus service files
;;; carry absolute Exec paths and are patched below, together with the
;;; /usr/bin/flea fallback in the two Python portal helpers.  Omarchy is
;;; optional: the shelf plugin, its bar widget and the omarchy-* commands are
;;; only touched when the shelf is enabled in Settings.
;;;
;;; 沙箱是另一条不能靠 wrapper 补的路径（2026-12-20 修，此前解压报
;;; "bwrap: execvp bsdtar: No such file or directory"）：预览、解压、缩略图
;;; 全部在 bwrap 里跑，参数写死（backend/sandbox.rs 的 BWRAP_FLAGS、
;;; crates/flea-gui 的 media_preview jail）——开头就 --clearenv 清空环境，
;;; 挂载只认 FHS /usr、/etc 与 NixOS 的 /nix/store、/run/current-system。
;;; Guix 上 /usr/bin 只有一个 env、store 在 /gnu/store，于是沙箱里既看不到
;;; 工具也无 PATH 可查，execvp("bsdtar") 必然 ENOENT。两处都补：
;;;   - 二进制里那唯一的 "/nix/store" 字面量等长替换成 "/gnu/store"（rustc
;;;     把该串合并共享，沙箱的 --ro-bind-try 与 PROGRAM_ROOTS 一起改），沙箱
;;;     因此挂上整个 store；
;;;   - libexec/flea/bwrap 前置脚本在 --clearenv 之后注入 PATH——源串的
;;;     BWRAP_FLAGS 只在 pluginpreview 与 TUI 预览里补 PATH，解压/缩略图这两
;;;     条路径不补，value 取本进程 PATH 中真实落在已挂载目录下的那些（把
;;;     ~/.guix-home/profile/bin 这类符号链接解析到 /gnu/store 里的真实目录）；
;;;     bubblewrap、prlimit 与 bsdtar 由 inputs 提供，经 wrapper 的 PATH 到达。
;;; 前置脚本必须是 PATH 里第一个 bwrap：jail::spawn_jailed 用
;;; launcher_path() 把 argv 里的 "bwrap" 解析成绝对路径再 exec，命中的就是它。

(define-public flea-bin
  (package
    (name "flea-bin")
    (version "0.5.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/thisisgm/flea/releases/download/v" version
             "/flea-v" version "-linux-x86_64.tar.gz"))
       (sha256
        (base32 "1cx8yvzxx8rif8h5pkgz984mv85hcgc1vfx5kadl6xirzn85rrzs"))))
    (build-system binary-build-system)
    (arguments
     (let ((python-version
            (version-major+minor (package-version python))))
       (list
        #:unpack-method 'tar
        #:install-plan
        ;; 'tar 解包后 gnu-unpack-source 已 chdir 进唯一顶层目录。
        #~'(("flea" "bin/flea")
            ("flea-gui" "bin/flea-gui")
            ("tools/" "libexec/flea/")
            ("ui/" "share/flea/ui/")
            ("shelf/" "share/flea/shelf/")
            ("i18n/" "share/flea/i18n/")
            ("packaging/com.thisisgm.flea.desktop"
             "share/applications/com.thisisgm.flea.desktop")
            ("packaging/com.thisisgm.flea.svg"
             "share/icons/hicolor/scalable/apps/com.thisisgm.flea.svg")
            ("packaging/flea.portal"
             "share/xdg-desktop-portal/portals/flea.portal")
            ("packaging/org.freedesktop.impl.portal.desktop.flea.service"
             "share/dbus-1/services/org.freedesktop.impl.portal.desktop.flea.service")
            ("packaging/com.thisisgm.flea.FileManager1.service"
             "share/dbus-1/services/com.thisisgm.flea.FileManager1.service")
            ("LICENSE" "share/doc/flea-bin/LICENSE")
            ("THIRD-PARTY-LICENSES.txt"
             "share/doc/flea-bin/THIRD-PARTY-LICENSES.txt"))
        #:patchelf-plan
        #~'(("bin/flea") ("bin/flea-gui"))
        #:wrap-plan
        #~(let* ((python-path (list (string-append #$python "/lib/python"
                                                   #$python-version
                                                   "/site-packages")
                                   (string-append #$python-pygobject
                                                  "/lib/python" #$python-version
                                                  "/site-packages")))
                (typelib (list (string-append #$glib
                                              "/lib/girepository-1.0")))
                ;; The jail shim is first so a bare "bwrap" from the jail
                ;; resolver lands on it; prlimit and bsdtar follow, the two
                ;; programs the jail leads with and the one the tarball reader
                ;; names (backend/sandbox.rs, archive.rs).
                (jail-path
                 (list (string-append #$output "/libexec/flea")
                       #$(file-append bubblewrap "/bin")
                       #$(file-append libarchive "/bin")
                       #$(file-append util-linux "/bin")))
                (path-entry (list "PATH" ":" 'prefix jail-path)))
            (list
             (list "bin/flea"
                   path-entry
                   (list "FLEA_UI" "=" '=
                         (list (string-append #$output "/share/flea/ui")))
                   (list "FLEA_SHELF" "=" '=
                         (list (string-append #$output "/share/flea/shelf")))
                   (list "FLEA_UDISKS" "=" '=
                         (list (string-append #$output "/libexec/flea/flea-udisks"))))
             (list "bin/flea-gui"
                   path-entry
                   (list "FLEA_UI" "=" '=
                         (list (string-append #$output "/share/flea/ui"))))
             (list "libexec/flea/flea-portal"
                   (list "PYTHONPATH" ":" 'prefix python-path)
                   (list "GI_TYPELIB_PATH" ":" 'prefix typelib))
             (list "libexec/flea/flea-filemanager1"
                   (list "PYTHONPATH" ":" 'prefix python-path)
                   (list "GI_TYPELIB_PATH" ":" 'prefix typelib))
             (list "libexec/flea/flea-mpris"
                   (list "PYTHONPATH" ":" 'prefix python-path)
                   (list "GI_TYPELIB_PATH" ":" 'prefix typelib))
             (list "libexec/flea/flea-udisks"
                   (list "PYTHONPATH" ":" 'prefix python-path)
                   (list "GI_TYPELIB_PATH" ":" 'prefix typelib))))
        #:desktop-files
        #~(list (list "share/applications/com.thisisgm.flea.desktop"
                      (string-append #$output "/bin/flea")
                      "com.thisisgm.flea"))
        #:modules '((guix build utils)
                    (ice-9 popen)
                    (ice-9 rdelim)
                    (ice-9 binary-ports)
                    (rnrs bytevectors))
        #:phases
        #~(let ((shim-source #$(local-file
                                (canonicalize-path
                                 (search-path %load-path
                                              "jeans/packages/flea/bwrap-shim"))))
               (bash #$(file-append bash-minimal "/bin/bash"))
               (bwrap #$(file-append bubblewrap "/bin/bwrap")))
            ;; 整个二进制里 "/nix/store" 只出现一次：rustc 把该字面量合并成一份
            ;; 共享串，沙箱的 --ro-bind-try 与程序查找的根目录表（PROGRAM_ROOTS、
            ;; JAIL_ROOTS）都指向它，所以一处改写让两者一起变成 /gnu/store ——
            ;; 沙箱挂上 store，visible() 也认 /gnu/store 下的工具。替换串等长
            ;; （同 10 字节）不改文件大小，ELF 布局不受影响。用 grep 的字节偏移
            ;; 定位后原位写回；命中数不是 1 就构建失败，上游改掉这条字面量时明确
            ;; 报错，而不是带着坏沙箱出厂。
            (define (replace-once file old new)
              (unless (= (string-length old) (string-length new))
                (error "replace-once: 新旧长度不同" file old new))
              (let* ((port (open-pipe* OPEN_READ "grep" "-F" "-a" "-b" "-o"
                                       "--" old file))
                     (first (read-line port))
                     (extra (read-line port))
                     (status (close-pipe port)))
                (unless (and (string? first) (eof-object? extra))
                  (error "replace-once: 期望恰好命中一次" file old first))
                (unless (eqv? 0 (status:exit-val status))
                  (error "replace-once: grep 失败" file old status))
                (let ((colon (string-index first #\:)))
                  (unless colon
                    (error "replace-once: 无法解析 grep 输出" file first))
                  (make-file-writable file)
                  (let ((out (open-file file "r+b")))
                    (seek out (string->number (substring first 0 colon)) SEEK_SET)
                    (put-bytevector out (string->utf8 new))
                    (close-port out)))))
            (modify-phases %standard-phases
              (add-after 'unpack 'guix-jail
                (lambda* (#:key outputs #:allow-other-keys)
                  ;; 沙箱里 /nix/store 换成 /gnu/store 才挂得上（见包前注释）。
                  (for-each (lambda (binary)
                              (replace-once binary "/nix/store" "/gnu/store"))
                            (list "flea" "flea-gui"))
                  ;; --clearenv 之后补 PATH 的前置脚本。装进 libexec/flea 与
                  ;; helper 同居；wrapper 的 PATH 以它为第一项，所以 jail 的
                  ;; launcher_path() 解析裸名 "bwrap" 时命中的就是它。
                  (let ((shim (string-append (assoc-ref outputs "out")
                                             "/libexec/flea/bwrap")))
                    (mkdir-p (dirname shim))
                    (copy-file shim-source shim)
                    (make-file-writable shim)
                    (substitute* shim
                      (("@BASH@") bash)
                      (("@BWRAP@") bwrap))
                    (chmod shim #o755))))
              (add-after 'unpack 'patch-absolute-paths
                (lambda* (#:key outputs #:allow-other-keys)
                  (let* ((out (assoc-ref outputs "out"))
                         (flea (string-append out "/bin/flea")))
                    (substitute*
                        '("packaging/org.freedesktop.impl.portal.desktop.flea.service")
                      (("/usr/lib/flea/flea-portal")
                       (string-append out "/libexec/flea/flea-portal")))
                    (substitute*
                        '("packaging/com.thisisgm.flea.FileManager1.service")
                      (("/usr/lib/flea/flea-filemanager1")
                       (string-append out "/libexec/flea/flea-filemanager1")))
                    ;; Both D-Bus helpers open windows by exec'ing the CLI name.
                    (substitute* '("tools/flea-portal" "tools/flea-filemanager1")
                      (("/usr/bin/flea") flea))))))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ;; The preview and archive jails run bwrap and prlimit, and their helper
       ;; names (bsdtar, 7z, magick, diff, rg) must resolve on the injected
       ;; PATH; libarchive is here for bsdtar alone.
       ("bubblewrap" ,bubblewrap)
       ("libarchive" ,libarchive)
       ("util-linux" ,util-linux)
       ("expect" ,expect)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("glibc" ,glibc)
       ("libglvnd" ,libglvnd)
       ("libheif" ,libheif)
       ("libxcb" ,libxcb)
       ("libxkbcommon" ,libxkbcommon)
       ("mpv" ,mpv)
       ("poppler" ,poppler)
       ("python" ,python)
       ("python-pygobject" ,python-pygobject)
       ("vulkan-loader" ,vulkan-loader)
       ("wayland" ,wayland)))
    ;; Release assets are flea-v<ver>-linux-x86_64.tar.gz; upstream-name is
    ;; the filename prefix before the version, tags use v*.
    (properties `((upstream-name . "flea")))
    (home-page "https://github.com/thisisgm/flea")
    (synopsis "Fast, keyboard-first file manager")
    (description
     "Flea is a keyboard-first graphical file manager: columns, tabs, a
searchable path bar, previews for images, media, PDF, Markdown and archives,
a trash browser and a drop shelf.  This package provides the prebuilt
upstream Linux release, which has two entry points: @command{flea} for the
CLI and the window, and @command{flea-gui} for the window alone.

The file-manager window is a GPU-rendered native application and does not
require a desktop shell.  Optional integrations look for their host programs
on @env{PATH}: media and PDF previews use @command{mpv} and Poppler's GObject
library, HTML previews call @command{qml6}, content search uses
@command{ripgrep}, archive work uses @command{7z}, and the Omarchy shelf
plugin runs the @command{omarchy-*} commands only when it is enabled in
Settings.  The two D-Bus services (@code{org.freedesktop.impl.portal.desktop.flea}
and @code{org.freedesktop.FileManager1}) are installed under
@file{share/dbus-1/services}; they need @code{python-pygobject} and the Python
GI typelibs supplied by this package.  This package provides the prebuilt
upstream Linux release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; oo7 --- freedesktop Secret Service 的服务端实现（org.freedesktop.secrets）。
;;;
;;; 上游是 cargo workspace：server（oo7-daemon + 登录 helper）、cli、portal、
;;; git-credential、cargo-credential、kwallet 读取工具，另有 pyo3 绑定
;;; （python/）不从本包构建。上游的 meson 只负责安装 data 与编译 po，这里
;;; 改用 cargo-build-system 的 workspace 支持：build 阶段只构建要安装的
;;; 成员，install 阶段手工摆放 libexec/、lib/security/ 与 share/ 下的描述
;;; 文件。
;;;
;;; 两处偏离上游原样的适配：
;;;  - pam_oo7.so 用 option_env!("OO7_DAEMON_LOGIN_PATH") 在编译期嵌入
;;;    login helper 的绝对路径（上游默认 /usr/libexec/oo7-daemon-login），
;;;    所以 build-pam 阶段先把它指向本包的 libexec，否则 PAM 会话解锁会去
;;;    调一个不存在的路径。
;;;  - 上游 portal 的 D-Bus 激活文件写作 Exec=/bin/false + SystemdService，
;;;    只在 systemd 管 D-Bus 激活时成立；Guix 不用 systemd，改写成直接执行
;;;    libexec 里的 portal。daemon 的 systemd unit 同理不安装。
(define-public oo7
  (package
    (name "oo7")
    (version "0.7.3")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/linux-credentials/oo7")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0r74b91jg75byvfm5a20zqspv86c48kyn8gvpjangzpy3x3w7rpl"))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      ;; 上游测试要连会话 D-Bus 总线、起临时 keyring，Guix 构建环境里没有。
      #:tests? #f
      #:cargo-install-paths
      ''("cli" "server" "portal" "git-credential" "cargo-credential"
         "kwallet/cli")
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'build 'build-pam
            (lambda* (#:key outputs #:allow-other-keys)
              (setenv "OO7_DAEMON_LOGIN_PATH"
                      (string-append (assoc-ref outputs "out")
                                     "/libexec/oo7-daemon-login"))
              (invoke "cargo" "build" "--offline" "--release" "-p" "oo7-pam")))
          (replace 'install
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bin (string-append out "/bin"))
                     (libexec (string-append out "/libexec"))
                     (security (string-append out "/lib/security"))
                     (share (string-append out "/share"))
                     (target "target/release")
                     (install-from
                      (lambda (file dir)
                        (install-file (string-append target "/" file) dir))))
                (for-each (lambda (file) (install-from file bin))
                          '("oo7-cli" "git-credential-oo7"
                            "cargo-credential-oo7" "kwallet-cli"))
                (for-each (lambda (file) (install-from file libexec))
                          '("oo7-daemon" "oo7-daemon-login"
                            "oo7-portal"))
                ;; PAM 按 pam_<service>.so 的名字查找模块。
                (mkdir-p security)
                (copy-file (string-append target "/libpam_oo7.so")
                           (string-append security "/pam_oo7.so"))
                ;; portal 的 .portal 描述与 .desktop 启动器带 meson 变量。
                (let ((portals (string-append share "/xdg-desktop-portal/portals"))
                      (apps (string-append share "/applications")))
                  (mkdir-p portals)
                  (mkdir-p apps)
                  (copy-file "portal/data/oo7-portal.portal.in"
                             (string-append portals "/oo7-portal.portal"))
                  (substitute* (string-append portals "/oo7-portal.portal")
                    (("@dbus_name@") "org.freedesktop.impl.portal.desktop.oo7"))
                  (copy-file "portal/data/oo7-portal.desktop.in"
                             (string-append apps "/oo7-portal.desktop"))
                  (substitute*
                      (string-append apps "/oo7-portal.desktop")
                    (("@libexecdir@/@bin_name@")
                     (string-append libexec "/oo7-portal"))))
                ;; D-Bus 激活描述文件：portal 与 daemon 各一个。
                (let ((services (string-append share "/dbus-1/services")))
                  (mkdir-p services)
                  (call-with-output-file
                      (string-append services
                                     "/org.freedesktop.impl.portal.desktop.oo7.service")
                    (lambda (port)
                      (format port "[D-BUS Service]~%Name=~a~%Exec=~a~%"
                              "org.freedesktop.impl.portal.desktop.oo7"
                              (string-append libexec "/oo7-portal"))))
                  (call-with-output-file
                      (string-append services "/org.freedesktop.secrets.service")
                    (lambda (port)
                      (format port "[D-BUS Service]~%Name=~a~%Exec=~a~%"
                              "org.freedesktop.secrets"
                              (string-append libexec "/oo7-daemon")))))
                ;; daemon 的 gettext domain 是 oo7-daemon（上游 meson 的
                ;; i18n.gettext 用项目名）。
                (for-each
                 (lambda (po)
                   (let* ((lang (basename po ".po"))
                          (dir (string-append share "/locale/" lang
                                              "/LC_MESSAGES")))
                     (mkdir-p dir)
                     (invoke "msgfmt" "-o"
                             (string-append dir "/oo7-daemon.mo") po)))
                 (find-files "server/po" "\\.po$"))))))))
    (native-inputs (list gettext-minimal))
    ;; pam 的 build.rs 无条件声明 rustc-link-lib=pam，需要 Linux-PAM 的头
    ;; 与 libpam.so。
    (inputs
     (cons linux-pam
           (cargo-inputs 'oo7 #:module '(jeans packages rust-crates))))
    (properties `((upstream-name . "oo7")))
    (home-page "https://github.com/linux-credentials/oo7")
    (synopsis "Freedesktop Secret Service implementation")
    (description
     "oo7 implements the @code{org.freedesktop.secrets} D-Bus API and the
@code{org.freedesktop.impl.portal.Secret} portal backend, and replaces the
@command{secret-tool} command line with @command{oo7-cli}.

The package installs the daemon (@command{oo7-daemon}) and its login helper
under @file{libexec}, the PAM module as @file{lib/security/pam_oo7.so}, the
portal backend, and D-Bus activation files for both services.  The PAM module
receives the login password and hands it to the daemon so the login keyring
can be unlocked without prompting; systems without systemd should start the
daemon from their service manager and add @code{pam_oo7.so} to the PAM stack.

The @command{git-credential-oo7} and
@command{cargo-credential-oo7} helpers are installed for Git and Cargo
registry authentication.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; NiriCapture 是我们在 ShineBreaker/NiriCapture 维护的 HyprCapture fork：
;;; 上游 gfhdhytghd/HyprCapture（GPL-3.0-only）只支持 Hyprland，fork 保留
;;; 插件与共用的 Qt 编辑器，新增 niri 专用捕获后端（niri/、src/niri/、
;;; cmake/Niri.cmake）。源码指向我们自己的 fork，按 conventions-naming.md
;;; 加 -se 记号；$out 下的程序名（niricapture、niricapture-ui、
;;; niricapture-shot、hyprcapture-ocr、hyprcapture-aec）与资源目录
;;; share/niricapture 保持上游原名。
;;;
;;; 打包要点（不进 description）：
;;; - 上游不打 tag，用 let + git-version 追 fork 默认分支；commit 追踪由
;;;   Python updater 的 let-git-version 适配逻辑负责。
;;; - 只构建 NIRI_ONLY 配置：不编译 Hyprland 插件，不需要 hyprland 头文件
;;;   与 Lua。
;;; - GAINMAP_HEIC 关闭：cmake/UltraHDR.cmake 会在构建期联网取
;;;   libultrahdr/libheif 源码，niri 后端当前只输出 SDR。
;;; - OCR 只装引擎框架（不预置识别后端与模型）；AEC 的 TensorFlow Lite
;;;   运行时与 DTLN 模型也不预置，缺省时录屏使用原始麦克风。对应上游
;;;   nix/package.nix 的 withAec=false。
;;; - 运行时外部工具与 Python/GStreamer 环境由 wrapper 注入：gi/Pillow 走
;;;   PYTHONPATH，GStreamer typelib 与 gstreamer/gst-plugins-base/
;;;   gst-plugins-good/pipewire 插件走 GI_TYPELIB_PATH 与
;;;   GST_PLUGIN_SYSTEM_PATH，grim/slurp/wl-clipboard/ffmpeg 进 PATH。
(define-public niricapture
  (let* ((commit "23f2905ab569441a8563083ba02fa2f7d9d2c128")
         (revision "2")
         (py-site (string-append "/lib/python"
                                 (version-major+minor (package-version python))
                                 "/site-packages")))
    (package
      (name "niricapture")
      (version (git-version "0.7.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/ShineBreaker/NiriCapture")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "1ww6pnndbbbz04k5k86gnr7cwrm3hyzfafrxrwibflw04x07m88f"))))
      (build-system cmake-build-system)
      (arguments
       (list
        ;; ctest 用例需要真实 niri/Wayland 会话、bwrap + /usr 布局和 GBM
        ;; 设备，构建容器里跑不了；包装后的入口在 install 阶段做 --help 自检。
        #:tests? #f
        #:build-type "Release"
        #:configure-flags
        #~(list "-DHYPRCAPTURE_NIRI_ONLY=ON"
                "-DHYPRCAPTURE_GAINMAP_HEIC=OFF"
                "-DHYPRCAPTURE_USE_SYSTEM_OPENCV=ON"
                "-DBUILD_TESTING=OFF")
        #:modules '((guix build cmake-build-system)
                    (guix build qt-utils)
                    (guix build utils))
        #:imported-modules `(,@%cmake-build-system-modules
                             (guix build qt-utils))
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'install 'wrap-runtime
              (lambda* (#:key inputs outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bin (lambda (label)
                              (string-append (assoc-ref inputs label) "/bin")))
                       (python-site (lambda (label)
                                      (string-append (assoc-ref inputs label)
                                                     #$py-site)))
                       (typelib (lambda (label)
                                  (string-append (assoc-ref inputs label)
                                                 "/lib/girepository-1.0")))
                       (gst-plugin (lambda (label)
                                     (string-append (assoc-ref inputs label)
                                                    "/lib/gstreamer-1.0")))
                       (niricapture-real (string-append out
                                                        "/bin/.niricapture-real"))
                       (bash (string-append (assoc-ref inputs "bash-minimal")
                                            "/bin/bash"))
                       (tools (list (bin "ffmpeg")
                                    (bin "wl-clipboard")
                                    (bin "grim")
                                    (bin "slurp"))))
                  ;; Qt 程序的插件路径来自 qtbase/qtsvg/qtwayland；
                  ;; qt-utils 的默认是 Qt 5 的 /lib/qt5/...，必须显式传 6。
                  (for-each (lambda (program)
                              (wrap-qt-program program
                                               #:sh bash
                                               #:output out
                                               #:inputs inputs
                                               #:qt-major-version "6"))
                            '("niricapture-ui" "hyprcapture-aec"))
                  ;; UI 从 PATH 找 ffmpeg/wl-copy，shot 从 PATH 找 niricapture。
                  (for-each (lambda (program)
                              (wrap-program (string-append out "/bin/" program)
                                #:sh bash
                                `("PATH" ":" prefix
                                  (,(string-append out "/bin")
                                   ,@tools))))
                            '("niricapture-ui" "niricapture-shot"
                              "hyprcapture-aec"))
                  ;; Python 启动器：gi/Pillow、GStreamer introspection、采集
                  ;; 工具与 niri 自身。niri 放 suffix，会话里运行的版本优先。
                  (wrap-program (string-append out "/bin/niricapture")
                    #:sh bash
                    `("PATH" ":" prefix
                      (,(string-append out "/bin") ,@tools))
                    `("PATH" ":" suffix (,(bin "niri")))
                    `("PYTHONPATH" ":" prefix
                      (,(python-site "python-pygobject")
                       ,(python-site "python-pillow")))
                    `("GI_TYPELIB_PATH" ":" prefix
                      (,(typelib "glib")
                       ,(typelib "gstreamer")
                       ,(typelib "gst-plugins-base")))
                    `("GST_PLUGIN_SYSTEM_PATH" ":" prefix
                      (,(gst-plugin "gstreamer")
                       ,(gst-plugin "gst-plugins-base")
                       ,(gst-plugin "gst-plugins-good")
                       ,(gst-plugin "pipewire"))))
                  ;; wrapper 把脚本改名为 .niricapture-real，Python 的
                  ;; sys.argv[0] 会带上这个内部名字，argparse 的 usage 因此
                  ;; 显示 .niricapture-real；在解析前把 prog 改回上游程序名。
                  (substitute* niricapture-real
                    (("    options, extra = parser\\.parse_known_args\\(\\)" line)
                     (string-append
                      "    parser.prog = \"niricapture\"\n" line)))
                  ;; 只验证 Python 入口能导入 gi/PIL 并解析参数，不启动会话；
                  ;; 禁止把 __pycache__ 落进 store 输出。
                  (setenv "PYTHONDONTWRITEBYTECODE" "1")
                  (invoke (string-append out "/bin/niricapture") "--help")))))))
      (native-inputs
       (list pkg-config wayland-protocols))
      (inputs
       `(("bash-minimal" ,bash-minimal)
         ("ffmpeg" ,ffmpeg)
         ("fftw" ,fftw)
         ("glib" ,glib)
         ("grim" ,grim)
         ("gstreamer" ,gstreamer)
         ("gst-plugins-base" ,gst-plugins-base)
         ("gst-plugins-good" ,gst-plugins-good)
         ("icu4c" ,icu4c)
         ("layer-shell-qt" ,layer-shell-qt)
         ("libdrm" ,libdrm)
         ("mesa" ,mesa)
         ("niri" ,niri)
         ("nlohmann-json" ,nlohmann-json)
         ("opencv" ,opencv)
         ("openssl" ,openssl)
         ("pipewire" ,pipewire)
         ("pulseaudio" ,pulseaudio)
         ("python" ,python)
         ("python-pillow" ,python-pillow)
         ("python-pygobject" ,python-pygobject)
         ("qtbase" ,qtbase)
         ("qtsvg" ,qtsvg)
         ("qtwayland" ,qtwayland)
         ("slurp" ,slurp)
         ("wayland" ,wayland)
         ("wl-clipboard" ,wl-clipboard)))
      (home-page "https://github.com/ShineBreaker/NiriCapture")
      (synopsis "Screenshot and screen recording tool for the niri compositor")
      (description
       "NiriCapture is the niri backend of HyprCapture.  It captures the
screen, a single window, or a scrolling region and hands the result to a Qt
overlay for annotation, saving, pinning, and recording.  Region and fullscreen
captures use @command{grim}; window capture and recording use niri's ScreenCast
service through PipeWire.

The package installs the @command{niricapture} launcher, the
@command{niricapture-ui} editor, and @command{niricapture-shot} for scripts.
Echo cancellation needs a separately installed TensorFlow Lite runtime and DTLN
models, and OCR needs an external engine such as Tesseract or PaddleOCR; both
are optional.")
      (properties `((with-latest-git-commit . #t)))
      (license license:gpl3))))

;;; PiliPlus —— 用 Flutter 写的第三方哔哩哔哩客户端（上游 GPL-3.0）。
;;;
;;; 上游 GitHub Releases 按平台发多套资产，Linux 侧同时提供 .deb/.rpm/
;;; AppImage/tar.gz；本包取 .deb（payload 是 Flutter Linux bundle：
;;; opt/PiliPlus/{piliplus,lib/,data/}，control 与 data 两层都是 zstd，
;;; 用 libarchive 的 bsdtar 解，gnu tar 解 zst 要靠构建环境里没有的外部
;;; zstd）。主二进制按自身路径定位 data/flutter_assets 与 lib/，因此整棵
;;; bundle 原样装进 lib/piliplus/，bin/piliplus 是手写 thin wrapper：
;;; 不 wrap-program、不改名，/proc/self/exe 仍指向 bundle 内的真身。
;;;
;;; 运行期依赖：GTK3 栈（gtk+/pango/cairo/harfbuzz/at-spi2-core/gdk-pixbuf/
;;; glib）、libepoxy + mesa（Flutter 引擎经 GdkGLContext 走 OpenGL；
;;; libepoxy 自己的 RUNPATH 里没有 GL 实现，libGL.so.1/libEGL.so.1 由调用方
;;; dlopen，只有 LD_LIBRARY_PATH 能覆盖，故 wrapper 里放 mesa/lib）、
;;; fontconfig、alsa-lib（音量插件）、mpv 的 libmpv.so.2（media_kit 播放
;;; 内核）、webkitgtk-for-gtk3（libwebview_all_linux_plugin 承载应用内
;;; 网页）与 glib-networking（libsoup 的 TLS 走 GIO 模块，不靠 NEEDED）。
;;;
;;; libdartjni.so 是 jni 包的附带产物：NEEDED 要求 libjvm.so，RUNPATH 写死
;;; 上游构建机的 Temurin 路径。本应用没有任何代码引用它（libapp.so 里没有
;;; libdartjni 字符串，也没有 dlopen 它的路径），因此不为它拖 openjdk 闭包。
;;;
;;; 应用内「检查更新」是用户设置项（autoUpdate / checkUpdate），没有环境变量
;;; 开关，且只做版本比对与跳转 release 页，不能在 store 内自我升级；版本推进
;;; 归本通道 auto-update。资产文件名带不可推导的构建号（2.2.1+5655），
;;; guix refresh 只能替换版本号、重建出的 URL 必然 404，故由 config.json 的
;;; refresh_exclude + handlers/piliplus_bin.py 负责（按 release 资产实际文件名
;;; 重算 URL 与 hash）。
(define-public piliplus-bin
  (package
    (name "piliplus-bin")
    (version "2.2.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/bggRGjQaUbCoE/PiliPlus/releases/download/"
             version "/PiliPlus_linux_" version "+5655_amd64.deb"))
       (sha256
        (base32 "1v97y3881rpcwgyva8w6xfvi9s6fcfhr8145zyw0f3pg7vqv8pcg"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'bsdtar
      ;; 资源根是上游名（lib/piliplus），-bin 只留在 Guix 包名。
      #:app-dir "piliplus"
      #:install-plan
      #~'(("opt/PiliPlus/" "lib/piliplus/")
          ("usr/share/applications/" "share/applications/")
          ("usr/share/icons/" "share/icons/"))
      ;; bundle/lib 下的插件 NEEDED libflutter_linux_gtk.so（同目录）。运行时
      ;; 由主程序先加载，所以看不出问题；给每个 ELF 补 $ORIGIN 后自足，
      ;; ld.so --list 单文件也能解析。
      #:preserve-rpath? #t
      #:desktop-files
      #~'(("share/applications/com.example.piliplus.desktop"
           "bin/piliplus"
           "piliplus"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bundle (string-append out "/lib/piliplus"))
                     (wrapper (string-append out "/bin/piliplus"))
                     (sh (string-append #$(this-package-input "bash-minimal")
                                        "/bin/sh"))
                     (gtk #$(this-package-input "gtk+"))
                     (webkit #$(this-package-input "webkitgtk-for-gtk3"))
                     (glib #$(this-package-input "glib"))
                     (gio-modules #$(this-package-input "glib-networking"))
                     (gdk-pixbuf #$(this-package-input "gdk-pixbuf"))
                     (fontconfig #$(this-package-input "fontconfig-minimal"))
                     (mesa #$(this-package-input "mesa"))
                     ;; path_provider_linux 用 xdg-user-dir 找 Documents，
                     ;; 缺这个二进制时启动即抛 MissingPlatformDirectoryException，
                     ;; 日志与 JSON 持久化全部失效（实测）。
                     (xdg-user-dirs #$(this-package-input "xdg-user-dirs")))
                (mkdir-p (dirname wrapper))
                (with-output-to-file wrapper
                  (lambda ()
                    ;; `${VAR:-默认}' / `${VAR:+:$VAR}' 都是「默认关/前缀追加」
                    ;; 语义：用户或桌面会话已设的值优先，且不会被覆盖掉。
                    ;; XDG_DATA_DIRS 必须保留原值，精确替换会让 gdk-pixbuf
                    ;; 找不到 loader 与 mime 数据，GTK 在开窗前就 abort。
                    (display (string-append "#!" sh "\n"))
                    (display
                     (string-append
                      "export PATH=\"" xdg-user-dirs "/bin"
                      "${PATH:+:$PATH}\"\n"))
                    (display
                     (string-append
                      "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                      fontconfig "/etc/fonts/fonts.conf}\"\n"))
                    (display
                     (string-append
                      "export XDG_DATA_DIRS=\"" out "/share:"
                      gtk "/share:" webkit "/share"
                      "${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"\n"))
                    (display
                     (string-append
                      "export GI_TYPELIB_PATH=\""
                      glib "/lib/girepository-1.0:"
                      gtk "/lib/girepository-1.0:"
                      webkit "/lib/girepository-1.0:"
                      gdk-pixbuf "/lib/girepository-1.0"
                      "${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}\"\n"))
                    (display
                     (string-append
                      "export GIO_EXTRA_MODULES=\""
                      gio-modules "/lib/gio/modules"
                      "${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}\"\n"))
                    ;; 应用自带的 .so 与 mesa 的 GL 库都走 LD_LIBRARY_PATH：
                    ;; 前者给 dlopen 找插件，后者给 libepoxy 找 libGL/libEGL
                    ;; （DT_RUNPATH 只对被加载对象自己的 NEEDED 生效）。
                    (display
                     (string-append
                      "export LD_LIBRARY_PATH=\""
                      bundle ":" bundle "/lib:" mesa "/lib"
                      "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"))
                    (display
                     (string-append "exec " bundle
                                    "/piliplus \"$@\"\n"))))
                (chmod wrapper #o755)))))))
    (native-inputs
     (list libarchive))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("gtk+" ,gtk+)
       ("pango" ,pango)
       ("cairo" ,cairo)
       ("harfbuzz" ,harfbuzz)
       ("at-spi2-core" ,at-spi2-core)
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("glib-networking" ,glib-networking)
       ("libepoxy" ,libepoxy)
       ("fontconfig-minimal" ,fontconfig)
       ("alsa-lib" ,alsa-lib)
       ("libx11" ,libx11)
       ("libxi" ,libxi)
       ("mpv" ,mpv)
       ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)
       ("libsoup" ,libsoup)
       ("mesa" ,mesa)
       ("xdg-user-dirs" ,xdg-user-dirs)))
    (properties `((upstream-name . "PiliPlus_linux")))
    (home-page "https://github.com/bggRGjQaUbCoE/PiliPlus")
    (synopsis "Third-party Bilibili client for the desktop")
    (description
     "PiliPlus is a third-party Bilibili client written in Flutter.  It
offers video, live and audio playback through an embedded mpv based player,
danmaku, dynamic feeds, search, favourites, history, Bangumi and PGC pages,
message and reply browsing, plus an account login flow that also works
through the embedded browser.  This package provides the prebuilt upstream
Linux release.")
    (license license:gpl3)
    (supported-systems '("x86_64-linux"))))

;; Guix Center —— mygo 1.0 native UI（Go 后端 + GTK 4 原生界面）的 Guix System
;; 控制中心。源码在 ShineBreaker/monorepo 的 apps/linux/guix-center，这里取
;; Release 附带的源码包 guix-center-<版本>-src.tar.gz（发版 workflow 用
;; git archive 切出，保留 monorepo 内的目录布局，构建期进到项目目录），不克隆
;; 整个仓库；go.mod 的编译闭包只有 mygo、purego、typesetting、x/image、
;; x/text 五个模块，其余 indirect 只参与模块图解析。
;;
;; - 两个 main：主程序与特权助手 guix-center-helper。助手不包 wrapper——
;;   polkit 动作的 exec.path 必须指向真实程序。
;; - polkit：share/polkit-1/actions 只从系统 profile 收集；desktop 文件与图标
;;   随包安装，wrapper 补 LD_LIBRARY_PATH（mygo 经 purego dlopen 裸 soname）与
;;   XDG_DATA_DIRS（GSettings schema 与 GTK 数据）。
;; - 测试在 sandbox 里建临时仓库并写 HOME：先把 HOME 指到构建目录，再改
;;   夹具脚本的 shebang（沙箱没有 /bin/sh）。1.1.0 起 internal/testenv 的假
;;   guix/sudo/helper 与 cli 的 e2e 夹具脚本会真执行（经 PATH 调用），一并改；
;;   其余测试写的脚本只作数据、不执行，全量替换会连产物里的 shebang 预期值
;;   一起改掉，所以不能无差别扫全树。
;; - 1.1.0 起带参数走 cli 子命令（main 在图形初始化前分流）：同一二进制兼作
;;   命令行入口，无参数仍进 GUI，打包无需为它另拆程序。
;; - mygo 源码要从 store 复制成实体文件：go:embed 拒绝 union 符号链接。
;; - 命名：从源码构建，不加 -bin。
(define-public guix-center
  (package
    (name "guix-center")
    (version "1.6.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "guix-center-v" version "/guix-center-" version "-src.tar.gz"))
       (sha256
        (base32 "0k8513hkan00ahz51j793yfkzgifhw0d36l41flc35q0c6h3vlp6"))))
    (build-system go-build-system)
    (arguments
     (list
      #:import-path "github.com/shinebreaker/guix-center"
      ;; go.mod 要求 go 1.27.3；go-build-system 默认给 go-1.26。
      #:go go-1.27
      #:install-source? #f
      #:phases
      #~(modify-phases %standard-phases
          ;; 源码包保留 monorepo 的相对布局：解包后项目在
          ;; src/<import-path>/apps/linux/guix-center，提到模块根。
          (add-after 'unpack 'enter-project-dir
            (lambda* (#:key import-path #:allow-other-keys)
              (let ((root (string-append (getenv "GOPATH") "/src/" import-path)))
                (copy-recursively (string-append root "/apps/linux/guix-center")
                                  root)
                (delete-file-recursively (string-append root "/apps")))))
          ;; 标准 check 阶段在只读的 /homeless-shelter 下跑，而 deploy 的作业
          ;; 日志与 priv 的会话测试都要在 HOME 下建目录。
          (add-before 'check 'writable-home
            (lambda _
              (setenv "HOME" (getcwd))))
          ;; setup-go-environment 把 input 的源码树做成符号链接，而 Go 拒绝
          ;; embed 符号链接文件（mygo 的 locales/*.json 与 internal/gpu 的
          ;; shader）；从 store 安装目录复制实体源码。
          (add-before 'build 'materialize-mygo
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((gopath (getenv "GOPATH"))
                     (mygo (string-append
                            gopath "/src/github.com/egoist/mygo"))
                     (mygo-store
                      (assoc-ref inputs "go-github-com-egoist-mygo")))
                (when (file-exists? mygo)
                  (delete-file-recursively mygo))
                (copy-recursively
                 (string-append mygo-store "/src/github.com/egoist/mygo")
                 mygo))))
          ;; 沙箱里没有 /bin/sh：几类测试在运行时写夹具脚本并 fork/exec，
          ;; shebang 改成包输入的 sh，否则报 ENOENT。testenv.go 的假
          ;; guix/sudo/helper（经 PATH 被测试进程调用）与 cli/e2e_test.go
          ;; 的夹具脚本同样真执行，一并改；1.2.0 新增的并行频道、构建树与
          ;; 插件尾行测试、1.3.0 新增的插件环境变量测试同样写假
          ;; guix/插件脚本并真执行。其余写脚本的测试只把脚本当数据或
          ;; 字符串断言，不碰。
          (add-before 'check 'shebang-for-sandbox
            (lambda* (#:key inputs import-path #:allow-other-keys)
              (let ((sh (search-input-file inputs "/bin/sh"))
                    (src (string-append "src/" import-path "/")))
                (for-each (lambda (file)
                            (substitute* file
                              (("#!/bin/sh") (string-append "#!" sh))))
                          (list (string-append src
                                               "internal/deploy/runner_test.go")
                                (string-append src
                                               "internal/priv/session_test.go")
                                (string-append src
                                               "internal/testenv/testenv.go")
                                (string-append src
                                               "internal/app/channel_parallel_test.go")
                                (string-append src
                                               "internal/deploy/tree_test.go")
                                (string-append src
                                               "internal/plugin/plugin_test.go")
                                (string-append src
                                               "internal/plugin/env_test.go")
                                (string-append src "cli/e2e_test.go"))))))
          (replace 'build
            (lambda* (#:key import-path build-flags parallel-build?
                      #:allow-other-keys)
              ;; GOPATH 模式（GO111MODULE=off）与 GOBIN 已由
              ;; setup-go-environment 设好；无 cgo 是 mygo 的硬约束。
              (setenv "CGO_ENABLED" "0")
              (setenv "GOFLAGS" "-v")
              (setenv "GOMAXPROCS"
                      (number->string (if parallel-build?
                                          (parallel-job-count) 1)))
              ;; -ldflags 注入 mygo 的三个链接元数据；名字带空格，go 按
              ;; shell 规则切分，所以值加单引号。
              (apply invoke
                     "go"
                     "install"
                     "-trimpath"
                     (string-append
                      "-ldflags="
                      "-s -w"
                      " -X 'github.com/egoist/mygo.packageName=Guix Center'"
                      " -X github.com/egoist/mygo.packageVersion=" #$version
                      " -X github.com/egoist/mygo.packageIdentifier="
                      "io.github.shinebreaker.guixcenter")
                     (append build-flags
                             (list import-path
                                   (string-append import-path
                                                  "/cmd/guix-center-helper"))))))
          ;; Go 工具链自决 linkage，产物没有 RUNPATH。
          (delete 'validate-runpath)
          (replace 'install
            (lambda* (#:key outputs inputs import-path #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bin (string-append out "/bin"))
                     (libexec (string-append out "/libexec"))
                     (share (string-append out "/share"))
                     (app (string-append bin "/guix-center"))
                     (helper (string-append bin "/guix-center-helper"))
                     (resources (string-append (getenv "GOPATH") "/src/"
                                               import-path "/resources"))
                     ;; desktop 与 polkit 模板只属于打包，不随应用发布，
                     ;; 所以不在 resources/。
                     (packaging (string-append (getenv "GOPATH") "/src/"
                                               import-path "/packaging"))
                     (policy
                      "/io.github.shinebreaker.guixcenter.privileged.policy")
                     (desktop "/guix-center.desktop")
                     (lib-dirs
                      (search-path-as-list
                       '("lib")
                       (map (lambda (label) (assoc-ref inputs label))
                            '("glib" "gtk" "pango" "cairo" "harfbuzz"
                              "gdk-pixbuf"))))
                     (share-dirs
                      (search-path-as-list
                       '("share")
                       (map (lambda (label) (assoc-ref inputs label))
                            '("glib" "gtk" "gsettings-desktop-schemas")))))
                (unless (and (file-exists? app)
                             (file-exists? helper))
                  (error
                   "go install produced no bin/guix-center and bin/guix-center-helper"))
                ;; polkit 动作：pkexec 只放行 exec.path 指向的程序，所以写
                ;; 助手的真实路径。
                (let ((actions (string-append share "/polkit-1/actions")))
                  (mkdir-p actions)
                  (copy-file (string-append packaging policy)
                             (string-append actions policy))
                  (substitute* (string-append actions policy)
                    (("@HELPER@" _)
                     helper))
                  ;; desktop 文件：Exec 改写成 wrapper 的绝对路径。
                  (let ((entry (string-append share
                                              "/applications/guix-center.desktop")))
                    (mkdir-p (dirname entry))
                    (copy-file (string-append packaging desktop) entry)
                    (substitute* entry
                      (("^Exec=guix-center$" _)
                       (string-append "Exec=" app))))
                  ;; hicolor 主题登记的 256 与 512 两档。
                  (for-each
                   (lambda (size)
                     (let ((dir (string-append share "/icons/hicolor/"
                                               size "x" size "/apps")))
                       (mkdir-p dir)
                       (copy-file (string-append resources "/icon-" size ".png")
                                  (string-append dir "/guix-center.png"))))
                   '("256" "512"))
                  ;; GTK 从实际可执行文件取 app id。保留 guix-center 这个
                  ;; basename：真名住 libexec，bin 下是 wrapper 的链接。
                  (mkdir-p libexec)
                  (rename-file app (string-append libexec "/guix-center"))
                  (symlink helper (string-append libexec "/guix-center-helper"))
                  (symlink (string-append libexec "/guix-center") app)
                  (wrap-program app
                    #:sh #$(file-append bash-minimal "/bin/sh")
                    `("LD_LIBRARY_PATH" ":" prefix ,lib-dirs)
                    `("XDG_DATA_DIRS" ":" prefix ,share-dirs)))))))))
    (native-inputs
     (list git-minimal))
    (inputs
     (list bash-minimal
           glib
           gtk
           pango
           cairo
           harfbuzz
           gdk-pixbuf
           gsettings-desktop-schemas
           go-github-com-ebitengine-purego-0.11
           go-github-com-egoist-mygo
           go-github-com-go-text-typesetting
           go-golang-org-x-image-0.46
           go-golang-org-x-text-0.43))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/guix-center")
    (synopsis
     "Control center for Guix System with a native graphical interface")
    (description
     "Guix Center is a control center for Guix System.  It shows and edits the
operating-system and home configuration as Scheme, adds packages, services
and channels from an online catalog, applies the configuration to the Home
and the system, compares any two generations and rolls back.  Privileged
operations run through a helper that only accepts whitelisted commands and is
authorized by polkit, or by a password dialog when polkit is unavailable.
Install it in the system profile so that polkit picks up the privileged
action.")
    (properties '((release-tag-prefix . "^guix-center-v")))
    (license license:expat)))

;; GoCut：egoist 的本地优先视频编辑器，Go 主程序（mygo 框架）+ 四个同目录
;; 原生 sidecar（libEngine/libFacedetect/libTranscribe/libVoice，内嵌
;; onnxruntime，模型按需下载）。GUI 与 CLI/MCP 同一个二进制：`gocut
;; inspect|analyze|peek|apply|export|mcp`，开着 GUI 时经本地 IPC 路由到
;; 活窗口。许可证证据：源码在私有仓 egoist/gocut（gocut-support 的 release
;; workflow 用密钥 checkout、构建机上不落明文源码），公开仓只有 README 与
;; workflow、无 LICENSE，属闭源软件，故包名不加 -bin、许可证标 nonfree。
;;
;; 布局：上游 deb 把整棵应用放在 opt/gocut/（主程序、四个 .so、同目录的
;; audio/ 资源、skills/、icon.png、.mygo-files 清单），usr/bin/gocut 只是
;; 指向它的相对软链。主程序按自身 exe 目录找 sidecar 与资源（mygo 的
;; APPIMAGE 同款约定），故原样装进 lib/gocut/，bin/gocut 是下面的手写
;; 启动脚本——不能让 wrap-program 把它改名成 .gocut-real（见包前对
;; updater 的说明，那条改名路径也会动 exe 目录本身的判断）。
;;
;; 动态加载：主程序 NEEDED 只有 libc/libdl/libpthread,GTK4、WebKitGTK 6.0、
;; GStreamer、Vulkan、libsecret 等全是 purego 按 soname dlopen（install.sh
;; 的 check_gtk 亦要求 GTK ≥ 4.14，二进制内 WebKitGTK ≥ 2.42 的版本门
;; 同在；Guix 现行 gtk 4.22 / webkitgtk 2.50 满足）。故全部以 inputs
;; 形式进来：ELF 的 RUNPATH 由基座 patchelf-plan 自动覆盖 lib/gocut/ 下
;; 全部 ELF 的 inputs /lib，裸 soname dlopen 靠 wrapper 的
;; LD_LIBRARY_PATH 前置整棵 lib/gocut/。版本门槛复查：deb 内各 ELF 的
;; verneed 最高 GLIBC_2.39，未超 Guix glibc。
;;
;; GStreamer：deb 的 Depends 含 gst-plugins-base/good/bad 与 gst-libav、
;; Recommends ugly 与 libsecret——二进制内的错误信息亦逐项点名
;; （aac 解码需 gst-plugins-bad 或 libav、openh264enc 在 bad）。wrapper
;; 以 prefix 语义把各插件目录拼进 GST_PLUGIN_SYSTEM_PATH。另外渲染管线
;; 的 ffmpeg sink 按 PATH 找 ffmpeg（mygo plugins/render ffmpeg.go 的
;; exec.LookPath)，故 ffmpeg 进 wrapper 的 PATH。libsecret 是上游
;; Recommends（secret service 存凭据），与 gtk/webkit 同走 dlopen。
;;
;; 应用内自更新（mygo updater）：插件启动 10 秒后查一次、之后每天一次，
;; 清单在 gocut-support 的 latest release。但 Enabled() 靠「在 exe 目录
;; 能否建临时目录」判断可否自更新（mygo updater.go），store 只读目录
;; 天然判否——与 deb 装进 /opt 时「由包管理器更新」是同一条路径，无需
;; 伪造关闭开关；基座的通用 auto-update 变量对 mygo 无消费者，不虚构。
;; 遥测：二进制字符串里无 telemetry/sentry/posthog 类开关与端点，mygo
;; 亦无通用遥测变量；基座默认注入通用表（DO_NOT_TRACK 等）依旧生效。
;;
;; 许可证：闭源预编译，仅 x86_64-linux 资产（deb 为 amd64）。上游
;; updater 清单 URL 形如 releases/latest/download/update-linux-amd64.json，
;; 资产名形如 gocut_<version>_amd64.deb，upstream-name 取 "gocut"。
(define-public gocut
  (package
    (name "gocut")
    (version "0.2.6")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/egoist/gocut-support/releases/download/"
             "v" version "/gocut_" version "_amd64.deb"))
       (sha256
        (base32 "09ypiq5gck9z2qn80mk2hic5mlz1avh5vr8bzwi58n1nk4whs2j0"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; data.tar 是 zstd 的（deb 内为 data.tar.zst），用 bsdtar 解两层。
      #:unpack-method 'bsdtar
      ;; 资源根是上游名 lib/gocut（exe 同目录找 sidecar 与 audio/ 资源）。
      #:app-dir "gocut"
      #:install-plan
      #~'(("opt/gocut/" "lib/gocut/")
          ("usr/share/applications/" "share/applications/")
          ("usr/share/icons/" "share/icons/"))
      ;; bundle/lib 下的 .so 互相 dlopen（libFacedetect 等找 libglib/
      ;; libgstreamer 裸 soname），$ORIGIN 让 ld.so --list 自足。
      #:preserve-rpath? #t
      #:desktop-files
      #~'(("share/applications/gocut.desktop" "bin/gocut" "gocut"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bundle (string-append out "/lib/gocut"))
                     (wrapper (string-append out "/bin/gocut"))
                     (input (lambda (label)
                              (string-append (assoc-ref inputs label)
                                             "/")))
                     (sh (string-append (assoc-ref inputs "bash-minimal")
                                        "/bin/sh"))
                     (gtk (assoc-ref inputs "gtk"))
                     (webkitgtk (assoc-ref inputs "webkitgtk"))
                     (gsettings (assoc-ref inputs
                                           "gsettings-desktop-schemas")))
                (mkdir-p (dirname wrapper))
                (with-output-to-file wrapper
                  (lambda ()
                    ;; ${VAR:-默认} / ${VAR:+:$VAR}：用户与桌面会话已设
                    ;; 的值优先，不覆盖。XDG_DATA_DIRS 必须保留原值
                    ;; （精确替换会杀死 gdk-pixbuf 的 loader/mime）。
                    (display (string-append "#!" sh "\n"))
                    (display
                     (string-append
                      "export PATH=\"" (input "ffmpeg") "bin"
                      "${PATH:+:$PATH}\"\n"))
                    (display
                     (string-append
                      "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                      (input "fontconfig-minimal")
                      "etc/fonts/fonts.conf}\"\n"))
                    (display
                     (string-append
                      "export XDG_DATA_DIRS=\"" out "/share:"
                      gtk "/share:" webkitgtk "/share:"
                      gsettings "/share"
                      "${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"\n"))
                    (display
                     (string-append
                      "export GSETTINGS_SCHEMA_DIR=\""
                      gsettings "/share/glib-2.0/schemas"
                      "${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}\"\n"))
                    (display
                     (string-append
                      "export GI_TYPELIB_PATH=\""
                      (input "glib") "lib/girepository-1.0:"
                      (input "gtk") "lib/girepository-1.0:"
                      (input "webkitgtk") "lib/girepository-1.0:"
                      (input "gdk-pixbuf") "lib/girepository-1.0"
                      "${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}\"\n"))
                    (display
                     (string-append
                      "export GIO_EXTRA_MODULES=\""
                      (input "glib-networking") "lib/gio/modules"
                      "${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}\"\n"))
                    (display
                     (string-append
                      "export GUIX_GDK_PIXBUF_MODULE_FILES=\""
                      (input "gdk-pixbuf")
                      "lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
                      "${GUIX_GDK_PIXBUF_MODULE_FILES:+:"
                      "$GUIX_GDK_PIXBUF_MODULE_FILES}\"\n"))
                    (display
                     (string-append
                      "export WEBKIT_EXEC_PATH=\""
                      webkitgtk "/libexec/webkitgtk-6.0"
                      "${WEBKIT_EXEC_PATH:+:$WEBKIT_EXEC_PATH}\"\n"))
                    ;; GStreamer 插件走 GST_PLUGIN_SYSTEM_PATH 前缀：
                    ;; deb 的 Depends/Recommends 全套（base/good/bad/
                    ;; ugly/libav），插件目录在各包的 /lib/gstreamer-1.0。
                    (display
                     (string-append
                      "export GST_PLUGIN_SYSTEM_PATH=\""
                      (input "gstreamer") "lib/gstreamer-1.0:"
                      (input "gst-plugins-base") "lib/gstreamer-1.0:"
                      (input "gst-plugins-good") "lib/gstreamer-1.0:"
                      (input "gst-plugins-bad") "lib/gstreamer-1.0:"
                      (input "gst-plugins-ugly") "lib/gstreamer-1.0:"
                      (input "gst-libav") "lib/gstreamer-1.0"
                      "${GST_PLUGIN_SYSTEM_PATH:+:$GST_PLUGIN_SYSTEM_PATH}\"\n"))
                    ;; dlopen 的裸 soname（gtk/webkit/gst/vulkan/
                    ;; secret…）只认 LD_LIBRARY_PATH 与调用方 RUNPATH，
                    ;; 前者进；bundle 目录在最前，同目录 sidecar 互找。
                    (display
                     (string-append
                      "export LD_LIBRARY_PATH=\"" bundle ":"
                      (string-join
                       (map (lambda (label)
                              (string-append (input label) "lib"))
                            '("glib" "gtk" "webkitgtk" "cairo" "pango"
                              "harfbuzz" "gdk-pixbuf" "glib-networking"
                              "libsoup" "gstreamer" "gst-plugins-base"
                              "gst-plugins-good" "gst-plugins-bad"
                              "gst-plugins-ugly" "gst-libav" "alsa-lib"
                              "pulseaudio" "libx11" "vulkan-loader"
                              "libsecret" "gtk4-layer-shell" "gcc:lib"))
                       ":")
                      "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"))
                    ;; WebKit 会话 cookie 等 HTTPS 走 libsoup TLS，
                    ;; 目录型变量即可（nss-certs 无合并 bundle）。
                    (display
                     (string-append
                      "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-"
                      (input "nss-certs") "etc/ssl/certs}\"\n"))
                    (display
                     (string-append "exec " bundle "/gocut \"$@\"\n"))))
                (chmod wrapper #o755)))))))
    (native-inputs (list libarchive))
    (inputs
     `(;; 启动脚本走 store 里 bash-minimal 的 sh，不写 /bin/sh。
       ("bash-minimal" ,bash-minimal)
       ;; 渲染管线按 PATH 找 ffmpeg（mygo render 的 ffmpegSink）。
       ("ffmpeg" ,ffmpeg)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("glib" ,glib)
       ("glibc" ,glibc)
       ;; WebKitGTK 的 libsoup TLS 走 GIO 模块（glib-networking）。
       ("glib-networking" ,glib-networking)
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
       ("gtk" ,gtk)
       ;; gtk4-layer-shell：二进制 dlopen 的 libgtk4-layer-shell.so.0。
       ("gtk4-layer-shell" ,gtk4-layer-shell)
       ("cairo" ,cairo)
       ("pango" ,pango)
       ("harfbuzz" ,harfbuzz)
       ("at-spi2-core" ,at-spi2-core)
       ("webkitgtk" ,webkitgtk)
       ("libsoup" ,libsoup)
       ;; secret service 存凭据（deb Recommends）。
       ("libsecret" ,libsecret)
       ;; GStreamer 全套插件（deb Depends + Recommends）。
       ("gstreamer" ,gstreamer)
       ("gst-plugins-base" ,gst-plugins-base)
       ("gst-plugins-good" ,gst-plugins-good)
       ("gst-plugins-bad" ,gst-plugins-bad)
       ("gst-plugins-ugly" ,gst-plugins-ugly)
       ("gst-libav" ,gst-libav)
       ;; 音频后端与 X11/Vulkan 的 dlopen 面。
       ("alsa-lib" ,alsa-lib)
       ("pulseaudio" ,pulseaudio)
       ("libx11" ,libx11)
       ("vulkan-loader" ,vulkan-loader)
       ("nss-certs" ,nss-certs)))
    ;; 资产名 gocut_<version>_amd64.deb，tag 为 v<version>。
    (properties `((upstream-name . "gocut")))
    (home-page "https://github.com/egoist/gocut-support")
    (synopsis "Fast, local-first video editor for creators")
    (description
     "GoCut is a fast, local-first native video editor for creators: it
cuts, captions, grades and exports local videos, with cached on-device
analysis (silences, beats, loudness, shots, speech transcription and
face detection) and hardware-encoded MP4 export.  The same binary is
the editing interface: a command line and an MCP server
(@command{gocut inspect}, @command{gocut apply}, @command{gocut
peek}, @command{gocut export}, @command{gocut mcp}) drive the open
editor over local IPC, or work headlessly on a @file{.gocut} project
file.  This package provides the prebuilt upstream Linux release; the
application is proprietary, its source is not published, and speech
and face models are downloaded on first use.  Media decoding and
encoding go through GStreamer and @command{ffmpeg}, both bundled
here as runtime inputs.")
    (license (license:nonfree "https://github.com/egoist/gocut-support"))
    (supported-systems '("x86_64-linux"))))

;;; FlClash —— 基于 Concord 核心的 Flutter 代理客户端（预编译 .deb）。
;;;
;;; 布局：deb 的 /opt/FlClash 原样装到 lib/FlClash（上游名，不能带包名记号），
;;; bin/FlClash 是手写包装脚本：设置 GTK/Flutter/GIO/证书环境后 exec 真正的
;;; lib/FlClash/FlClash。真实可执行文件住在 lib/FlClash 才能让 Flutter 找到
;;; 同目录的 data/、lib/libapp.so，也才能让程序按自身路径找 FlClashCore、
;;; FlClashHelperService 与 manifest.json。
;;;
;;; 服务与提权（本包的主要难点）：
;;; - 上游的权利助手 FlClashHelperService 以 root 启动 FlClashCore（TUN 需
;;;   CAP_NET_ADMIN），其安装命令 FlClashHelperService install 通过 pkexec/sudo
;;;   写 /etc/systemd/system/flclash-helper.service 并调用 systemctl。Guix
;;;   System 没有 systemd，/etc 由系统激活管理，store 只读，所以 install 路径
;;;   不可用；改由 (jeans services networking) 的 flclash-helper-service-type
;;;   以 root Shepherd 服务运行同一二进制（见该服务注释）。
;;; - 应用只在 /run/systemd/system 存在时启用 Helper 路径（lib/common/system.dart
;;;   的 hasHelperService），并把 /etc/systemd/system/flclash-helper.service
;;;   这个 unit 文件当作「Helper 已安装」的标记。这里把 libapp.so 中这两个
;;;   常量等长替换为 /run/flclash/system 与
;;;   /run/flclash/system/flclash-helper.service，由服务激活阶段创建标记目录与
;;;   标记文件，使应用把 Guix Shepherd 服务视为已安装且可用的 Helper。不配置
;;;   该服务时应用退回旧的 setuid Core 路径，但 store 不可 chown/chmod，TUN
;;;   授权会失败（普通代理仍可用）。
;;; - 完整性 pin：Helper 在编译期嵌入了 FlClashCore 的 SHA-256，/start 会校验
;;;   实际 Core 字节；Core 又在编译期嵌入了 libconcord_tsnet.so 的 SHA-256，
;;;   加载 Tailscale 库前校验字节。patchelf 给这三个 ELF 写入 Guix 解释器/RPATH
;;;   会改变字节，所以必须按依赖顺序重算并改写这些 64 位十六进制常量：
;;;   patchelf 后先重算 libconcord_tsnet.so 的 SHA-256 并替换 Core 内嵌值，
;;;   再重算 Core 的 SHA-256，替换 Helper 内嵌值与 manifest.json 的 coreSha256。
;;;   两处替换都用 replace-bytes 断言「恰好出现一次」，上游改格式时构建会明确
;;;   失败而不是带着失效 pin 出厂。
;;; - lib/libdartjni.so 是 Android 侧 FFI 插件产物（NEEDED libjvm.so，RUNPATH
;;;   指 Ubuntu JDK），Linux 的 Dart 代码没有任何引用，装进 package 只会留下
;;;   一个解析不到 libjvm 的坏 ELF；安装阶段删掉。
;;; - 其余提权/系统集成缺口：MITM HTTPS 解密的 CA 系统信任安装脚本只认 Debian/
;;;   Fedora 的 /etc/pki、/usr/local/share/ca-certificates 与 update-ca-* 工具，
;;;   Guix System 都没有，且它先装系统库再写浏览器 NSS 库，所以该功能在 Guix
;;;   System 不可用（会报错而不是静默成功）。应用内更新：Linux 的
;;;   selfUpdateAssetFor 返回 null（用户点更新只打开 GitHub release 页面，无自更新
;;;   器），但 autoCheckUpdate 默认开启，启动会联网查一次 GitHub；该开关只存在
;;;   shared_preferences 配置里，无环境变量或命令行开关，用户可在设置里关闭。
;;;   上游声明无遥测/分析/崩溃上报。
;;; - 服务须与包同版本：Helper /ping 返回自身真实路径，应用要求它等于自己所在
;;;   store 目录下的 FlClashHelperService。服务类型把同一个 flclash-bin 放进系统
;;;   profile，升级时跟系统配置一起更新；不要在 home profile 里再装不同版本。
(define-public flclash-bin
  (package
    (name "flclash-bin")
    (version "0.9.7-pre.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/concord-net/FlClash/releases/download/v"
             version "/FlClash-" version "-linux-amd64.deb"))
       (sha256
        (base32 "0bmzdi2zjr1f74y7yyvy1vsmhsc2cq0xnsvdjqj8gzvp9n6pdmkc"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'deb-xz
      #:app-dir "FlClash"
      #:install-plan
      #~'(("opt/FlClash/" "lib/FlClash/")
          ("usr/share/applications/com.follow.clash.desktop"
           "share/applications/com.follow.clash.desktop")
          ("usr/share/icons/" "share/icons/"))
      ;; 每个 ELF 的 NEEDED 在同目录或 inputs 里；$ORIGIN 给 lib/ 与 bundle
      ;; 根目录的插件/库互找，$ORIGIN/lib 留主程序找 Flutter 插件与 libapp。
      #:preserve-rpath? #t
      #:desktop-files
      #~'(("share/applications/com.follow.clash.desktop"))
      #:modules '((guix build utils)
                  (ice-9 binary-ports)
                  (ice-9 popen)
                  (ice-9 rdelim)
                  (rnrs bytevectors)
                  (srfi srfi-13))
      #:phases
      #~(let ()
          ;; 用 grep 的字节偏移定位（Guile 逐字节扫 37 MiB Core 要 60 多秒），
          ;; 再在 r+b 端口原位等长改写。要求 OLD 恰好出现一次，否则构建失败。
          (define (replace-bytes file old new)
            "把 FILE 中恰好出现一次的 OLD 等长替换为 NEW。二进制安全。"
            (let ((new-bv (string->utf8 new)))
              (unless (= (string-length old) (string-length new))
                (error "replace-bytes: 新旧长度不同" file old new))
              (let ((port (open-pipe* OPEN_READ "grep"
                                      "-F" "-a" "-b" "-o" "--"
                                      old file)))
                (let loop ((line (read-line port)) (count 0) (offset #f))
                  (cond
                    ((eof-object? line)
                     (let ((status (close-pipe port)))
                       (unless (and (= count 1)
                                    (eqv? 0 (status:exit-val status)))
                         (error "replace-bytes: 期望恰好命中一次"
                                file old count))
                       (make-file-writable file)
                       (let ((out (open-file file "r+b")))
                         ;; 复用端口定位：seek 在二进制端口上按字节走。
                         (seek out offset SEEK_SET)
                         (put-bytevector out new-bv)
                         (close-port out))))
                    (else
                     (let ((colon (string-index line #\:)))
                       (unless colon
                         (error "replace-bytes: 无法解析 grep 输出"
                                file old line))
                       (loop (read-line port) (1+ count)
                             (string->number (substring line 0 colon))))))))))

          (define (sha256-hex file)
            (let* ((port (open-pipe* OPEN_READ "sha256sum" file))
                   (line (read-line port))
                   (status (close-pipe port)))
              (unless (and (string? line)
                           (>= (string-length line) 64)
                           (eqv? 0 (status:exit-val status)))
                (error "sha256sum 失败" file))
              (substring line 0 64)))

          (define (manifest-core-sha file)
            (let* ((text (call-with-input-file file
                           (lambda (port) (read-line port))))
                   (key "\"coreSha256\":\"")
                   (key-len (string-length key)))
              (let loop ((i 0))
                (cond
                  ((> (+ i key-len 64) (string-length text))
                   (error "manifest.json 找不到 coreSha256" file))
                  ((string=? (substring text i (+ i key-len)) key)
                   (substring text (+ i key-len) (+ i key-len 64)))
                  (else (loop (1+ i)))))))

          (modify-phases %standard-phases
            ;; 安装后、patchelf 前：删未用 JNI 产物；把 hasHelperService 的
            ;; systemd 目录探测与 helperServiceInstalled 的 unit 文件探测都改到
            ;; 服务激活阶段创建的标记路径；记录原 tsnet 哈希（patchelf 会改
            ;; 字节，Core 内嵌的 pin 要按旧值找出来替换）。
            (add-after 'install 'prepare-bundle
              (lambda* (#:key outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bundle (string-append out "/lib/FlClash"))
                       (jni (string-append bundle "/lib/libdartjni.so"))
                       (libapp (string-append bundle "/lib/libapp.so"))
                       (tsnet (string-append bundle "/libconcord_tsnet.so")))
                  (when (file-exists? jni)
                    (delete-file jni))
                  (replace-bytes libapp "/run/systemd/system"
                                 "/run/flclash/system")
                  (replace-bytes libapp
                                 "/etc/systemd/system/flclash-helper.service"
                                 "/run/flclash/system/flclash-helper.service")
                  (call-with-output-file "original-tsnet.sha256"
                    (lambda (port) (display (sha256-hex tsnet) port))))))
            ;; 手写 wrapper：Flutter/GTK 运行环境与系统集成工具（gsettings 给
            ;; GNOME/MATE 系统代理、xdg-user-dir 给文件选择器）。
            (add-after 'install 'install-launcher
              (lambda* (#:key inputs outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bundle (string-append out "/lib/FlClash"))
                       (wrapper (string-append out "/bin/FlClash"))
                       (sh (string-append (assoc-ref inputs "bash-minimal")
                                          "/bin/sh"))
                       (gtk (assoc-ref inputs "gtk+"))
                       (glib (assoc-ref inputs "glib"))
                       (glib-bin (assoc-ref inputs "glib:bin"))
                       (gsettings (assoc-ref inputs
                                             "gsettings-desktop-schemas"))
                       (mime (assoc-ref inputs "shared-mime-info"))
                       (hicolor (assoc-ref inputs "hicolor-icon-theme"))
                       (gio-modules (assoc-ref inputs "glib-networking"))
                       (gdk-pixbuf (assoc-ref inputs "gdk-pixbuf"))
                       (at-spi (assoc-ref inputs "at-spi2-core"))
                       (pango (assoc-ref inputs "pango"))
                       (fontconfig (assoc-ref inputs "fontconfig-minimal"))
                       (mesa (assoc-ref inputs "mesa"))
                       (xdg-user-dirs (assoc-ref inputs "xdg-user-dirs"))
                       (certs (assoc-ref inputs "nss-certs")))
                  (mkdir-p (dirname wrapper))
                  (with-output-to-file wrapper
                    (lambda ()
                      (display (string-append "#!" sh "\n"))
                      (display
                       (string-append
                        "export PATH=\"" glib-bin "/bin:"
                        xdg-user-dirs "/bin"
                        "${PATH:+:$PATH}\"\n"))
                      (display
                       (string-append
                        "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                        fontconfig "/etc/fonts/fonts.conf}\"\n"))
                      ;; 前缀追加，保留桌面会话原有数据目录；GTK/GNOME 代理
                      ;; schema 走这里，shared-mime-info 还决定 gdk-pixbuf
                      ;; 对 PNG/JPEG 的格式识别（缺了托盘 PNG 打不开），
                      ;; hicolor 给 Icon=FlClash 的桌面图标主题兜底。
                      (display
                       (string-append
                        "export XDG_DATA_DIRS=\"" out "/share:"
                        gtk "/share:" gsettings "/share:"
                        mime "/share:" hicolor "/share"
                        "${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"\n"))
                      (display
                       (string-append
                        "export GI_TYPELIB_PATH=\""
                        glib "/lib/girepository-1.0:"
                        gtk "/lib/girepository-1.0:"
                        pango "/lib/girepository-1.0:"
                        gdk-pixbuf "/lib/girepository-1.0:"
                        at-spi "/lib/girepository-1.0"
                        "${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}\"\n"))
                      (display
                       (string-append
                        "export GIO_EXTRA_MODULES=\""
                        gio-modules "/lib/gio/modules"
                        "${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}\"\n"))
                      ;; gdk-pixbuf 2.44 的 PNG 等 loader 走 Guix 补丁加上的复数
                      ;; 变量（单数 GDK_PIXBUF_MODULE_FILE 会指向不完整 cache）；
                      ;; rust_api 用 gdk-pixbuf 读托盘 PNG，缺了就只剩空托盘。
                      (display
                       (string-append
                        "export GUIX_GDK_PIXBUF_MODULE_FILES=\""
                        gdk-pixbuf
                        "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
                        "${GUIX_GDK_PIXBUF_MODULE_FILES:+:"
                        "$GUIX_GDK_PIXBUF_MODULE_FILES}\"\n"))
                      ;; gsettings 给 GNOME/MATE 系统代理写配置，schema 目录与
                      ;; 桌面会话已有的值做前缀合并，保留用户/系统额外 schema。
                      (display
                       (string-append
                        "export GSETTINGS_SCHEMA_DIR=\""
                        gsettings "/share/glib-2.0/schemas"
                        "${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}\"\n"))
                      ;; 应用自带 .so 与 mesa 的 GL 库都走 LD_LIBRARY_PATH：
                      ;; 前者给 dlopen 找插件，后者给 libepoxy 找 libGL/libEGL。
                      (display
                       (string-append
                        "export LD_LIBRARY_PATH=\"" bundle ":" bundle "/lib:"
                        mesa "/lib"
                        "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"))
                      ;; Core 与 Dart 的 TLS 走系统根证书；nss-certs 只产
                      ;; 目录型证书库，不设文件型变量。
                      ;; 协议注册调用的 xdg-mime 由用户 profile 的 xdg-utils
                      ;; 提供：其闭包含 151 MiB 的 perl，不为一个 log 警告拖进来，
                      ;; 缺失时只记日志并照常写 ~/.local/share/applications 条目。
                      (display
                       (string-append
                        "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-" certs
                        "/etc/ssl/certs}\"\n"))
                      (display
                       (string-append "exec " bundle
                                      "/FlClash \"$@\"\n"))))
                  (chmod wrapper #o755))))
            ;; patchelf 改了三份互相 pin 的 ELF：按依赖顺序更新 pin，最后
            ;; 校验 manifest 与 Helper 的 pin 都指向新的 Core 字节。
            (add-after 'patchelf 'rehash-pins
              (lambda* (#:key outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bundle (string-append out "/lib/FlClash"))
                       (core (string-append bundle "/FlClashCore"))
                       (helper (string-append bundle "/FlClashHelperService"))
                       (tsnet (string-append bundle "/libconcord_tsnet.so"))
                       (manifest (string-append bundle "/manifest.json"))
                       (old-tsnet (call-with-input-file
                                      "original-tsnet.sha256"
                                    (lambda (port) (read-line port))))
                       (new-tsnet (sha256-hex tsnet))
                       (old-core (manifest-core-sha manifest)))
                  (replace-bytes core old-tsnet new-tsnet)
                  (let ((new-core (sha256-hex core)))
                    (replace-bytes helper old-core new-core)
                    (replace-bytes manifest old-core new-core)
                    (format #t "rehashed Core ~a, tsnet ~a~%"
                            new-core new-tsnet))
                  #t)))))))
    (native-inputs
     (list binutils coreutils-minimal grep))
    ;; glib:bin 的 gsettings（GNOME/MATE 系统代理）与 nss-certs 的证书目录都是
    ;; 运行时消费；lint 的「glib:bin 可能应该是本地输入」「nss-certs 可能不
    ;; 应该是输入」是预编译包既有误报（同 cindy-cn-bin 等）。
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("gtk+" ,gtk+)
       ("pango" ,pango)
       ("cairo" ,cairo)
       ("harfbuzz" ,harfbuzz)
       ("at-spi2-core" ,at-spi2-core)
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("glib:bin" ,glib "bin")
       ("glib-networking" ,glib-networking)
       ("libepoxy" ,libepoxy)
       ("fontconfig-minimal" ,fontconfig)
       ("libx11" ,libx11)
       ("wayland" ,wayland)
       ("mesa" ,mesa)
       ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
       ("shared-mime-info" ,shared-mime-info)
       ("hicolor-icon-theme" ,hicolor-icon-theme)
       ("xdg-user-dirs" ,xdg-user-dirs)
       ("nss-certs" ,nss-certs)))
    (properties `((upstream-name . "FlClash")))
    (home-page "https://github.com/concord-net/FlClash")
    (synopsis "Proxy client based on the Concord core")
    (description
     "FlClash is a desktop proxy client built with Flutter on top of the
Concord core.  It offers subscription profiles, rule-based routing, proxy
groups, latency tests, system proxy configuration and TUN mode.  This package
provides the prebuilt upstream Linux release.  TUN mode needs the privileged
Helper service: add @code{flclash-helper-service-type} from @code{(jeans
services networking)} to the operating-system configuration, which installs
this package into the system profile and runs the Helper as root; without it
TUN authorization cannot modify the read-only store.  Installing the MITM
decryption CA into the system trust store is not available on Guix System
because the upstream script only handles Debian and Fedora trust layouts.")
    (license license:gpl3)
    (supported-systems '("x86_64-linux"))))

;;;
;;; nosDshell: a quickshell-based Wayland desktop shell and its Rust helpers.
;;;
;; Originally the Noctalia v4 recipe from the Rosenthal channel
;; (https://codeberg.org/hako/Rosenthal); moved to the nosd-pkgs channel and
;; brought back here from its guix/nosd/packages.scm (44fbf88).
;;
;; The shell and its three helper crates are fetched from the nosdshell-v*
;; release archive on ShineBreaker/monorepo: that archive is the
;; packages/nosdshell subtree of the tagged commit (archive root = component
;; root), so the tools/ sub-trees travel with the shell.  All four packages
;; use the same URL; each carries its own version/hash literals so the Python
;; updater can rewrite them (it follows the nosdshell-v* series through
;; release-tag-prefix).  A shared (define %nosdshell-source ...) origin is
;; not an option: the updater's shared-source path only understands
;; git-fetch.  Keep all four in config.json's always_update, so that a new
;; nosdshell-v* release is picked up by all four in the same daily run;
;; outside the list the three cargo packages are excluded from it and would
;; lag behind the shell.  The version string follows the baseVersion in
;; Commons/Version.qml.  The one VCS-tracking package is quickshell-nosd-git.

;; Our quickshell fork (nosDshell/quickshell-nosd): upstream master
;; kept linear on top of the version 0.3.2 commit by a daily CI sync
;; (baseline cherry-pick; the baseline sits in .github/upstream-sync-base).
;; Beyond upstream it carries:
;;
;;   - the two pipewire use-after-free fixes the archived noctalia-qs
;;     fork carried and upstream never merged — dangling raw PwNode
;;     pointers in the default-device tracker (903a70a, plus b0a8a7f
;;     making it compile on Qt 6.6) and in the PwNodeIface-bound
;;     volume/peak readers (08e6406).  Both crash the shell when a
;;     pipewire node (USB audio, headphones) disappears.
;;   - PR_SET_PDEATHSIG for managed child processes (5ff26dc): the
;;     long-lived helpers (wl-paste watchers, niri event-stream, nmcli
;;     monitor, udevadm monitor) must not outlive the shell.
;;   - allocator bounds for a long-lived shell (92a7978): mallopt caps
;;     glibc arenas and pins mmap/trim thresholds at startup, and a
;;     QTimer calls malloc_trim every five minutes.  Explicit MALLOC_*
;;     environment (nosdshell's wrapper sets the same values) wins.
;;
;; The fork carries no tags: this is the channel's one VCS-tracking package,
;; hence the -git suffix and a plain commit pin.  Bump it by hand together
;; with the commit hash in the wrapper's --version line below.
(define-public quickshell-nosd-git
  (package
    (inherit quickshell)
    (name "quickshell-nosd-git")
    (version "0.3.2")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/nosDshell/quickshell-nosd")
             (commit "2cc9538ddf7167340ad3d8763bb365720a224f8c")))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "0mcvffsnhd1jrz79z5vmlv41nhc77lfi5b0g0y053p4yscjkplc6"))))
    ;; The keyring prompter builds the org.gnome.keyring.SystemPrompter side
    ;; of oo7's unlock flow on libgcr's GcrSystemPrompter (gcr 4).
    (inputs
     (modify-inputs (package-inputs quickshell)
       (prepend gcr)))))

(define-public nosd-blur
  (package
    (name "nosd-blur")
    (version "1.8.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "nosdshell-v" version "/nosdshell-" version ".tar.gz"))
       (sha256 (base32 "1jayq7pnr78r5xqzxc6dkvkcm21sglzaisc8zn44p08i2b6qzmhi"))))
    (build-system cargo-build-system)
    (arguments
     (list #:install-source? #f
           ;; The crate lives in tools/nosd-blur inside the component archive.
           #:phases #~(modify-phases %standard-phases
                        (add-after 'unpack 'chdir
                          (lambda _
                            (chdir "tools/nosd-blur"))))))
    (inputs
     (cargo-inputs 'nosd-blur #:module '(jeans packages rust-crates)))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "Pre-blur wallpapers for nosDshell")
    (description
     "nosd-blur produces a cover-resized, blurred variant of a wallpaper at
exact screen size, so nosDshell surfaces (lock screen, launcher, session
menu) can skip a live blur pass and just draw the cached image.")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^nosdshell-v")))
    (license license:expat)))

(define-public nosd-helpers
  (package
    (name "nosd-helpers")
    (version "1.8.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "nosdshell-v" version "/nosdshell-" version ".tar.gz"))
       (sha256 (base32 "1jayq7pnr78r5xqzxc6dkvkcm21sglzaisc8zn44p08i2b6qzmhi"))))
    (build-system cargo-build-system)
    (arguments
     (list #:install-source? #f
           #:phases
           #~(modify-phases %standard-phases
               (add-after 'unpack 'chdir
                 (lambda _ (chdir "tools/nosd-helpers")))
               ;; `portal run` is a darkman-compatible portal Settings
               ;; backend; shipping the activatable name plus the portal
               ;; descriptor makes `Settings=nosdshell` work out of the box
               ;; for any consumer that installs this package.
               (add-after 'install 'install-portal-files
                 (lambda _
                   (let ((services (in-vicinity
                                    #$output "share/dbus-1/services"))
                         (portals (in-vicinity
                                   #$output
                                   "share/xdg-desktop-portal/portals"))
                         (dbus-name
                          "org.freedesktop.impl.portal.desktop.nosdshell"))
                     (mkdir-p services)
                     (call-with-output-file
                         (in-vicinity services
                                      (string-append dbus-name ".service"))
                       (lambda (p)
                         (format p "[D-BUS Service]~%\
Name=org.freedesktop.impl.portal.desktop.nosdshell~%\
Exec=~a/bin/nosd-helpers portal run~%"
                                 #$output)))
                     (mkdir-p portals)
                     (call-with-output-file
                         (in-vicinity portals "nosdshell.portal")
                       (lambda (p)
                         (format p "[portal]~%\
DBusName=org.freedesktop.impl.portal.desktop.nosdshell~%\
Interfaces=org.freedesktop.impl.portal.Settings~%\
UseIn=niri;sway;Hyprland;labwc;scroll;mangowc;~%")))))))))
    (inputs
     (cargo-inputs 'nosd-helpers #:module '(jeans packages rust-crates)))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "Small helper tools for nosDshell")
    (description
     "nosd-helpers is the single Rust binary behind nosDshell's helper
subcommands (vscode-themes, kde-apply-scheme, gtk-refresh, khal-events,
bluetooth-pair, eds-check, eds-calendars, eds-events, apply, wl-probe,
vinput, portal).  QML callers require it; the Scripts/python and
Scripts/bash helpers were removed after the ports reached parity.  The
portal subcommand additionally ships a darkman-compatible
xdg-desktop-portal Settings backend.")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^nosdshell-v")))
    (license license:gpl3+)))

(define-public nosd-theme
  (package
    (name "nosd-theme")
    (version "1.8.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "nosdshell-v" version "/nosdshell-" version ".tar.gz"))
       (sha256 (base32 "1jayq7pnr78r5xqzxc6dkvkcm21sglzaisc8zn44p08i2b6qzmhi"))))
    (build-system cargo-build-system)
    (arguments
     (list #:install-source? #f
           #:phases #~(modify-phases %standard-phases
                        (add-after 'unpack 'chdir
                          (lambda _
                            (chdir "tools/nosd-theme"))))))
    (inputs
     (cargo-inputs 'nosd-theme #:module '(jeans packages rust-crates)))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "Material theme processor for nosDshell")
    (description
     "nosd-theme is the Rust port of the former nosDshell theming tree:
wallpaper color extraction, Material tonal schemes and Matugen-compatible
template rendering.")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^nosdshell-v")))
    (license license:gpl3+)))

(define-public nosdshell
  (package
    (name "nosdshell")
    (version "1.8.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "nosdshell-v" version "/nosdshell-" version ".tar.gz"))
       (sha256 (base32 "1jayq7pnr78r5xqzxc6dkvkcm21sglzaisc8zn44p08i2b6qzmhi"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("." "etc/xdg/quickshell/nosdshell"))
      #:imported-modules
      `((guix build qt-utils)
        ,@%copy-build-system-modules)
      #:modules
      '((srfi srfi-26)
        (guix build copy-build-system)
        (guix build qt-utils)
        (guix build utils))
      ;; 归档根就是 shell 组件（unpack 已进入其中）；文档截图在发版打包时
      ;; 就被排除（nosd 的 tools/release/build.py），整棵树原样安装。
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'embed-rfkill-path
            (lambda* (#:key inputs #:allow-other-keys)
              ;; rfkill lives in util-linux/sbin, which the wrapper PATH
              ;; does not cover; point the unblock call at the store path.
              (substitute* (string-append
                            #$output
                            "/etc/xdg/quickshell/nosdshell"
                            "/Services/Networking/BluetoothService.qml")
                (("\\[\"rfkill\", \"unblock\", \"bluetooth\"\\]")
                 (string-append "[\"" (search-input-file inputs "sbin/rfkill")
                                "\", \"unblock\", \"bluetooth\"]")))))
          (add-after 'install 'install-completions
            (lambda _
              ;; completions/ holds one file per shell; install each under its
              ;; standard name so profiles pick it up automatically.
              (let ((share (string-append #$output "/share"))
                    (srcdir "completions"))
                (mkdir-p (string-append share "/bash-completion/completions"))
                (mkdir-p (string-append share "/zsh/site-functions"))
                (mkdir-p (string-append share "/fish/vendor_completions.d"))
                (copy-file (string-append srcdir "/nosdshell.bash")
                           (string-append share "/bash-completion/completions/nosdshell"))
                (copy-file (string-append srcdir "/_nosdshell")
                           (string-append share "/zsh/site-functions/_nosdshell"))
                (copy-file
                 (string-append srcdir "/nosdshell.fish")
                 (string-append share "/fish/vendor_completions.d"
                                "/nosdshell.fish")))))
          (add-after 'install 'make-wrapper
            (lambda* (#:key inputs #:allow-other-keys)
              ;; Write the wrapper straight into the output: the checkout
              ;; root holds a nosdshell/ directory (channel module path),
              ;; so a same-named scratch file here no longer works.
              (let ((script (in-vicinity #$output "bin/nosdshell")))
                (mkdir-p (dirname script))
                ;; --version/-V prints the shell and quickshell versions without
                ;; starting the shell (lowercase -v is quickshell's verbose flag
                ;; and must fall through).  Keep the quickshell part in sync
                ;; with quickshell-nosd-git above.  The MALLOC block mirrors
                ;; the wrapper the flake's package.nix generates — the fork
                ;; binary mallopts the same defaults in-process, so the env
                ;; vars are the user-facing override path (glibc reads them at
                ;; startup, hence before exec).
                (with-output-to-file script
                  (lambda ()
                    (format #t "~
#!~a
if [ \"$1\" = \"--version\" ] || [ \"$1\" = \"-V\" ]; then
  echo \"nosdshell v~a (with quickshell v0.3.2 2cc9538)\"
  exit 0
fi
: \"${MALLOC_ARENA_MAX:=4}\"
: \"${MALLOC_MMAP_THRESHOLD_:=131072}\"
: \"${MALLOC_TRIM_THRESHOLD_:=131072}\"
export MALLOC_ARENA_MAX MALLOC_MMAP_THRESHOLD_ MALLOC_TRIM_THRESHOLD_
exec ~a --config ~a/etc/xdg/quickshell/nosdshell \"$@\"~%"
                            (search-input-file inputs "bin/sh")
                            #$version
                            (search-input-file inputs "bin/quickshell")
                            #$output)))
                (wrap-script script
                  `("PATH"
                    suffix
                    ,(map (compose dirname
                                   (cut search-input-file inputs <>))
                          '("bin/bluetoothctl"
                            "bin/brightnessctl"
                            "bin/cava"
                            "bin/cliphist"
                            "bin/convert"
                            "bin/ddcutil"
                            "bin/dbus-send"
                            "bin/elogind-inhibit"
                            "bin/fastfetch"
                            "bin/fc-list"
                            "bin/find"
                            "bin/getent"
                            "bin/git"
                            "bin/grep"
                            "bin/khal"
                            "bin/ls"
                            "bin/nmcli"
                            "bin/nosd-blur"
                            "bin/nosd-helpers"
                            "bin/nosd-theme"
                            "bin/pgrep"
                            "bin/pkill"
                            "bin/python3"
                            "bin/sh"
                            "bin/which"
                            "bin/wl-paste"
                            "bin/wlsunset"
                            "bin/wtype"))))
                (chmod script #o555))))
          (add-after 'make-wrapper 'qt-wrap
            (lambda args
              (apply wrap-all-qt-programs
                     #:qtbase #$(this-package-input "qtbase")
                     args))))))
    (inputs
     (list bash-minimal
           bluez
           brightnessctl
           cava
           cliphist
           coreutils-minimal
           ddcutil
           dbus
           elogind
           fastfetch-minimal
           findutils
           fontconfig
           git-minimal
           glibc
           grep
           guile-3.0
           imagemagick
           khal
           network-manager
           nosd-blur
           nosd-helpers
           nosd-theme
           procps
           python-minimal
           qtbase
           qtdeclarative
           qtmultimedia
           qtwayland
           quickshell-nosd-git
           util-linux
           which
           wl-clipboard
           wlsunset
           wtype))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^nosdshell-v")))
    (synopsis "Wayland desktop shell in the DDE 15 visual language")
    (description
     "nosDshell is a desktop shell for Wayland built on the @code{quickshell}
framework, derived from Noctalia v4.  It renders every part of the shell —
taskbar, launcher, control center, notifications, OSD, lock screen — in the
visual language of deepin 15 (DDE 15).  It supports compositors like
@code{niri}, @code{hyprland}, and @code{sway}.")
    (license license:gpl3+)))
