;;; SPDX-FileCopyrightText: 2026 Raven Hallsby <raven@hallsby.com>
;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

;;; Terminal emulators and terminal-adjacent fonts/schemes.
;;;
;;; 2026-12: the source-built ghostty and its entire zig/imgui/CEF-adjacent
;;; helper chain (zig packages, imgui bindings, fontconfig snapshot, libxml2
;;; 2.11, pixels, dear-bindings) were removed under the channel's source-build
;;; retention rules — the build cost is borne locally and ghostty-bin covers
;;; the package.  See git history and AGENTS.md 「源码包留存准则」.

(define-module (jeans packages terminals)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system font)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (jeans build-system binary)
  #:use-module (gnu packages backup)           ; libarchive (bsdtar)
  #:use-module (gnu packages base)             ; glibc
  #:use-module (gnu packages bash)             ; bash-minimal
  #:use-module (gnu packages compression)      ; zlib
  #:use-module (gnu packages fontutils)        ; fontconfig, freetype
  #:use-module (gnu packages freedesktop)      ; wayland
  #:use-module (gnu packages gcc)              ; gcc "lib"
  #:use-module (gnu packages gl)               ; mesa
  #:use-module (gnu packages glib)             ; glib, gobject-introspection
  #:use-module (gnu packages gnome)            ; glib-networking, gsettings-desktop-schemas, libadwaita
  #:use-module (gnu packages gstreamer)        ; gstreamer, gst-plugins-base/good
  #:use-module (gnu packages gtk)              ; cairo, gdk-pixbuf, graphene, gtk, harfbuzz, pango
  #:use-module (gnu packages nss)              ; nss-certs
  #:use-module (gnu packages regex)            ; oniguruma
  #:use-module (gnu packages xorg)             ; libx11
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module ((nonguix licenses) #:prefix license:))

(define-public iterm2-color-schemes
  (package
    (name "iterm2-color-schemes")
    (version "20261228-150552-7694793")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
              (url "https://github.com/mbadolato/iTerm2-Color-Schemes")
              (commit (string-append "release-" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1w4al4g49yjivh0qqah221xx3rbin306l2rj23vm2bsi2g67ihzk"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("." "."))))
    ;; Tags are release-<date>-<sha>; the version field holds only the part
    ;; after the prefix.  Without this the updater reads the whole tag and
    ;; writes a doubled release-release-<...> commit (issue #96).
    (properties `((release-tag-prefix . "^release-")))
    (home-page "https://terminalthemes.com/")
    (synopsis "Color schemes for many TUI and GUI applications")
    (description
     "A set of color schemes for iTerm (aka iTerm2).  It also includes ports to
Terminal, Konsole, PuTTY, Xresources, XRDB, Remmina, Termite, XFCE, Tilda,
FreeBSD VT, Terminator, Kitty, Ghostty, MobaXterm, LXTerminal, Microsoft's
Windows Terminal, Visual Studio, Alacritty, Vim, and more.")
    (license license:expat)))

(define-public font-nerd-font-symbols-only
  (package
    (name "font-nerd-font-symbols-only")
    (version "3.5.1")
    (source
     (origin
       ;; Use url-fetch instead of git-fetch since Git repo is enormous
       (method url-fetch)
       (uri (string-append "https://github.com/ryanoasis/nerd-fonts/releases/download/v"
                           version "/NerdFontsSymbolsOnly.zip"))
       (sha256
        (base32 "1g3k4hzfjih96cjq0z6aisdpvxncc81mnd5jrkhnavsgaf13djpx"))))
    (build-system font-build-system)
    (home-page "https://www.nerdfonts.com")
    (synopsis "Nerd Fonts symbols-only icon font")
    (description
     "This font provides only the Nerd Fonts glyph set: a large collection of
icons and symbols (Powerline, Font Awesome, Material Design Icons, Octicons and
others) packaged as a single font for terminal and editor use.")
    (license
     (list license:expat
           license:silofl1.1
           license:cc-by4.0
           license:cc-by-sa4.0
           license:asl2.0
           (license:non-copyleft "https://github.com/ryanoasis/nerd-fonts/blob/master/license-audit.md")))))



;;; ghostty-bin
;;;
;;; Ghostty publishes no Linux binaries (its releases only carry macOS and wasm
;;; assets), so the reference build has to come from one of the distributions
;;; the upstream documentation points at.  conda-forge is the one that works
;;; here: Arch's build needs GLIBC_2.43 while Guix ships 2.41, whereas the
;;; conda-forge build only needs GLIBC_2.34.  It is also self-contained —
;;; terminfo, shell-integration and themes all live in the same package — and
;;; its RPATH is the relative $ORIGIN/../lib, which patchelf can replace
;;; wholesale with store paths.
;;;
;;; The conda-forge build's --version string carries a "-conda" suffix; the
;;; pkgforge AppImage and COPR/Arch builds were also evaluated (2026-11-12)
;;; and rejected on the same glibc grounds.

(define-public ghostty-bin
  (package
    (name "ghostty-bin")
    (version "1.4.0")
    (source
     (origin
       (method url-fetch)
       ;; conda 文件名里的 h<hash>_<build> 后缀不可由版本推导，换版本只能
       ;; 整段改写：由 Python updater 的 conda handler（ghostty-bin）接管。
       (uri (string-append
             "https://conda.anaconda.org/conda-forge/linux-64/"
             "ghostty-1.4.0-hc0dcdef_0.conda"))
       (sha256
        (base32 "1i35ms34vr05fp7yc1n73gqmry21j3a8y9xx7a8gh12v2rz5cx7j"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; .conda 是 zip，内含 pkg-*.tar.zst，基座没有对应 unpack-method。
      ;; 顺带：pkgforge 的 AppImage 需要 glibc 2.43（通道 glibc 2.41），
      ;; conda-forge 是唯一 ABI 兼容的现成二进制渠道（2026-11-12 实证）。
      #:unpack-method 'none
      #:install-plan
      #~'(("bin/ghostty" "bin/ghostty")
          ("lib" "lib")
          ("share" "share"))
      #:patchelf-plan
      #~'("bin/ghostty" "lib")
      #:wrap-plan
      ;; 用 (list ...) 构造而不是 #~'(...)：quote 里的 #$ 不会被 gexp 展开。
      #~(list
         (list "bin/ghostty"
               (list "GHOSTTY_RESOURCES_DIR" "=" '=
                     (list (string-append #$output "/share/ghostty")))
               (list "TERMINFO_DIRS" ":" 'prefix
                     (list (string-append #$output "/share/terminfo")))
               ;; Do not set GDK_PIXBUF_MODULE_FILE.  It replaces Guix's
               ;; aggregated loader cache, so loaders outside gdk-pixbuf's
               ;; own cache (for example SVG) disappear.
               (list "GIO_EXTRA_MODULES" ":" 'prefix
                     (list #$(file-append glib "/lib/gio/modules")))
               (list "GSETTINGS_SCHEMA_DIR" ":" 'prefix
                     (list #$(file-append gtk "/share/glib-2.0/schemas")
                           #$(file-append libadwaita "/share/glib-2.0/schemas")))
               ;; GDK/GTK 的主题与图标；XDG_DATA_DIRS 必须保留原值（prefix 语义）。
               (list "XDG_DATA_DIRS" ":" 'prefix
                     (list #$(file-append gtk "/share")
                           #$(file-append libadwaita "/share")
                           #$(file-append adwaita-icon-theme "/share")))))
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              (invoke "bsdtar" "-xf" source)
              (let ((pkg (car (find-files "." "^pkg-.*\\.tar\\.zst$"))))
                (invoke "bsdtar" "-xf" pkg)))))))
    (native-inputs (list libarchive))
    (inputs
     (list fontconfig
           freetype
           glib
           gtk
           gtk4-layer-shell
           harfbuzz
           libadwaita
           libx11
           mesa
           oniguruma
           wayland
           zlib))
    (supported-systems '("x86_64-linux"))
    (home-page "https://ghostty.org/")
    (synopsis "Fast, native, feature-rich terminal emulator")
    (description
     "Ghostty is a terminal emulator that differentiates itself by being fast,
feature-rich, and native.  This package is a prebuilt binary taken from
conda-forge, one of the distribution channels the Ghostty project points at
for Linux; upstream itself publishes no Linux binaries.")
    (license license:expat)))

;;; Nex: 跨平台终端模拟器（MIT，huacnlee/nex），采用 Rust + NSH（Native
;;; Shell，GTK4）。上游只分发预编译归档（Linux x86_64），解包树
;;; 内有 `Nex/Nex`、`Nex/nexd`、`Nex/nsh/` 与桌面文件、图标；从源码构建需要
;;; Zig、nsh 工具链与 WebKitGTK 开发包，故本包分发预编译产物并加 `-bin`。
;;; 发布归档有两份内容相同的资产：`Nex-<ver>-linux-x86_64.tar.gz` 与
;;; `nex-linux-x86_64.tar.gz`，本包取后者（名字不带版本号），与 README 的
;;; install.sh 一致；`properties` 的 `upstream-name` 取 "nex" 让 guix
;;; refresh 的 github updater 匹配 `release/download/v<ver>/nex-...`。
;;;
;;; 布局：`Nex` 是 GTK4 shell，`nexd` 是会话服务器（`Nex` 按自身 exe 同目录
;;; 找 `nexd`），`nsh/` 是 NSH 运行时资源树（bundle、assets、app.json），
;;; 因此两者与 `nsh/` 必须同居 `lib/nex/`，不能用 wrap-program（会把 Nex
;;; 改名为 `.Nex-real`，`/proc/self/exe` 随之偏移找不到同目录资源与 nexd）。
;;; `bin/nex` 是手写启动脚本直接 exec `lib/nex/Nex` 绝对路径；桌面文件与
;;; 图标放 `share/applications`、`share/icons/hicolor/256x256/apps`，图标基名
;;; 与 `StartupWMClass` 保持上游 app-id `com.huacnlee.nex`。
;;; `libexec/nex/rex` 与 `share/fish/vendor_conf.d/nex.fish` 是包装层
;;; 对 Guix 的适配：上游 nexd 会在 `~/.local/share/nex/bin/rex` 写一个写死
;;; 自身路径的垫片并前置在 pane 的 PATH 上，但写进用户数据目录的 store 路径
;;; 会随更新/GC 失效，而且 Guix 打过补丁的登录 fish 在 source /etc/profile
;;; 时 `unset PATH` 也会把它冲掉。改为随包装的稳定 rex 入口，fish 片段按
;;; 自身位置找到 libexec/nex，只在 `NEX=1`（Nex pane）时补回 PATH 首位。
;;;
;;; 运行时依赖：`Nex` NEEDED 为 GTK4/Pango/Cairo/HarfBuzz/Graphene/
;;; Fontconfig/GIO/glib/gcc:lib；`nexd` 只 NEED libc/libgcc_s，内嵌
;;; libghostty-vt（发布 workflow 静态编译进 nexd）。GStreamer 由
;;; nsh-platform-linux 的 sound 模块运行时 dlopen（不进 NEEDED），故 inputs
;;; 带 gstreamer 与 base/good 插件包，wrapper 以 prefix 语义设
;;; `GST_PLUGIN_SYSTEM_PATH`；alsa-lib 由 gst-plugins-base 自带 RUNPATH 解析。
;;; libepoxy 的 libGL/libEGL 也是 dlopen，需要 `LD_LIBRARY_PATH` 前置 mesa/lib
;;;（与仓库其他 GTK 包同做法）。TLS：nsh HTTP 客户端用 rustls-native-certs，
;;; 优先读 `SSL_CERT_DIR`，wrapper 以 `${VAR:-默认}` 保留用户覆盖。字体选择器
;;; 调 `fc-list`，把 fontconfig-minimal 的 bin 加到 PATH 前置。`XDG_DATA_DIRS`
;;; 必须保留原值（prefix 语义）：追加包自身 share、gtk、gsettings-desktop-schemas、
;;; adwaita-icon-theme 与 mesa 的 share（Vulkan ICD）。另设
;;; `GSETTINGS_SCHEMA_DIR`、`GIO_EXTRA_MODULES`（glib-networking TLS）、
;;; `GI_TYPELIB_PATH` 与复数 `GUIX_GDK_PIXBUF_MODULE_FILES`（不设单数
;;; `GDK_PIXBUF_MODULE_FILE`）。FONTCONFIG_FILE 仅兜底。
;;;
;;; 遥测与自更新：Nex 内建匿名统计（NsMetry）与 nsh in-app updater，默认都
;;; 开启。Nex 的 startAnalytics 只在 `updatesAvailableHere()` 为真时建客户端，
;;; 该判断只检查 `nsh/updater::shellInfo().version` 是否存在，而 version 来自
;;; 随包发布的 `nsh/assets/nsh-updater.json`（nsh-updater::Config::parse）。
;;; 安装阶段删除该文件后，shellInfo 的 version/build 为 null，统计客户端根本
;;; 不创建，nsh/updater 的 checkForUpdate 也因取不到配置直接返回 null 且不
;;; 联网，Settings 的更新卡片显示 unavailable；删除动作一举关闭两项，且不改
;;; bundle 或用户配置。
;;;
;;; 许可证：仓库根 LICENSE 为 MIT（Copyright (c) 2026 Jason Lee）。随包字体：
;;; MesloLGS 为 Apache-2.0；SymbolsNerdFontMono 为 MIT，其中各图标集各自带
;;; MIT/CC-BY-4.0/Apache-2.0/OFL-1.1 等许可证（见 assets/fonts/
;;; SymbolsNerdFont-LICENSE.txt）。内建 Rex 主题调色板与 `--super-*` 设计
;;; token 为 Copyright © Superlogical，All rights reserved（THIRD_PARTY_NOTICES.md
;;; 原文明示），故许可证列 expat 与 nonfree 并列；Ghostty libghostty-vt 为
;;; MIT、Lucide 图标为 ISC，均见上游 THIRD_PARTY_NOTICES.md。
(define-public nex-bin
  (package
    (name "nex-bin")
    (version "0.4.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/huacnlee/nex/releases/download/v"
             version "/nex-linux-x86_64.tar.gz"))
       (sha256
        (base32 "072gi6cy8ac5zy3apnzi07v0gvbg7c9h67504ib01rfwqi9rdn7p"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      ;; gnu-unpack 会剥掉唯一顶层目录 Nex/，install-plan 的 SRC 相对解包后
      ;; 根目录。`Nex`、`nexd` 与 `nsh/` 必须同居 lib/nex（按 exe 目录查找）。
      #:app-dir "nex"
      #:install-plan
      #~'(("Nex" "lib/nex/Nex")
          ("nexd" "lib/nex/nexd")
          ("nsh" "lib/nex/nsh")
          ("com.huacnlee.nex.desktop"
           "share/applications/com.huacnlee.nex.desktop")
          ("com.huacnlee.nex.metainfo.xml"
           "share/metainfo/com.huacnlee.nex.metainfo.xml")
          ("com.huacnlee.nex.png"
           "share/icons/hicolor/256x256/apps/com.huacnlee.nex.png"))
      ;; 两个动态 ELF 都打 interpreter/RPATH；Nex 全部 NEEDED 来自 inputs。
      #:patchelf-plan #~'("lib/nex/Nex" "lib/nex/nexd")
      ;; 手写启动脚本，不走 wrap-program（它会重命名真实二进制）。
      #:wrap? #f
      #:desktop-files
      #~'(("share/applications/com.huacnlee.nex.desktop" "bin/nex"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'remove-updater-config
            (lambda _
              ;; 删除 nsh-updater.json 同时停用匿名统计与 in-app updater：
              ;; shellInfo().version 来自该文件，缺失时 startAnalytics 不建
              ;; 客户端，nsh/updater 也返回 no update configuration 不联网。
              (delete-file (string-append #$output
                                          "/lib/nex/nsh/assets/nsh-updater.json"))))
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out #$output)
                     (app (string-append out "/lib/nex"))
                     (launcher (string-append out "/bin/nex"))
                     (sh (string-append (assoc-ref inputs "bash-minimal")
                                        "/bin/sh"))
                     (gtk (assoc-ref inputs "gtk"))
                     (glib (assoc-ref inputs "glib"))
                     (glib-networking (assoc-ref inputs "glib-networking"))
                     (gdk-pixbuf (assoc-ref inputs "gdk-pixbuf"))
                     (gsettings (assoc-ref inputs
                                           "gsettings-desktop-schemas"))
                     (adwaita (assoc-ref inputs "adwaita-icon-theme"))
                     (fontconfig (assoc-ref inputs "fontconfig-minimal"))
                     (gstreamer (assoc-ref inputs "gstreamer"))
                     (gst-base (assoc-ref inputs "gst-plugins-base"))
                     (gst-good (assoc-ref inputs "gst-plugins-good"))
                     (nss-certs (assoc-ref inputs "nss-certs"))
                     (mesa (assoc-ref inputs "mesa"))
                     (fontconfig-bin
                      (string-append fontconfig "/bin"))
                     (pixbuf-cache
                      (string-append
                       gdk-pixbuf
                       "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"))
                     (typelib-path
                      (string-append glib "/lib/girepository-1.0:"
                                     gtk "/lib/girepository-1.0:"
                                     gdk-pixbuf "/lib/girepository-1.0")))
                (mkdir-p (dirname launcher))
                (with-output-to-file launcher
                  (lambda ()
                    (display (string-append "#!" sh "\n"))
                    ;; 裸会话可能没有 fc-list（Nex 字体选择器依赖它）。
                    (display
                     (string-append
                      "export PATH=\"" fontconfig-bin
                      "${PATH:+:$PATH}\"\n"))
                    ;; XDG_DATA_DIRS 必须保留原值（prefix 语义），否则会杀死
                    ;; 系统 gdk-pixbuf/schema 搜索路径。
                    (display
                     (string-append
                      "export XDG_DATA_DIRS=\"" out "/share:"
                      gtk "/share:" gsettings "/share:"
                      adwaita "/share:" mesa "/share"
                      "${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"\n"))
                    (display
                     (string-append
                      "export GSETTINGS_SCHEMA_DIR=\""
                      gsettings "/share/glib-2.0/schemas:"
                      gtk "/share/glib-2.0/schemas"
                      "${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}\"\n"))
                    (display
                     (string-append
                      "export GIO_EXTRA_MODULES=\""
                      glib-networking "/lib/gio/modules"
                      "${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}\"\n"))
                    (display
                     (string-append
                      "export GI_TYPELIB_PATH=\"" typelib-path
                      "${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}\"\n"))
                    ;; 只设复数 GUIX_GDK_PIXBUF_MODULE_FILES，不设单数。
                    (display
                     (string-append
                      "export GUIX_GDK_PIXBUF_MODULE_FILES=\""
                      pixbuf-cache
                      "${GUIX_GDK_PIXBUF_MODULE_FILES:+:"
                      "$GUIX_GDK_PIXBUF_MODULE_FILES}\"\n"))
                    (display
                     (string-append
                      "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                      fontconfig "/etc/fonts/fonts.conf}\"\n"))
                    ;; GStreamer 运行时 dlopen，插件路径 prefix 语义。
                    (display
                     (string-append
                      "export GST_PLUGIN_SYSTEM_PATH=\""
                      gstreamer "/lib/gstreamer-1.0:"
                      gst-base "/lib/gstreamer-1.0:"
                      gst-good "/lib/gstreamer-1.0"
                      "${GST_PLUGIN_SYSTEM_PATH:+:$GST_PLUGIN_SYSTEM_PATH}\"\n"))
                    ;; libepoxy 经 dlopen 找 libGL/libEGL，只有
                    ;; LD_LIBRARY_PATH 能覆盖（其 RUNPATH 不含 mesa）。
                    (display
                     (string-append
                      "export LD_LIBRARY_PATH=\"" mesa "/lib"
                      "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"))
                    ;; rustls-native-certs 优先读 SSL_CERT_DIR；nss-certs 无
                    ;; 合并 bundle 文件，只设目录型变量并保留用户覆盖。
                    (display
                     (string-append
                      "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-"
                      nss-certs "/etc/ssl/certs}\"\n"))
                    (display
                     (string-append "exec " app "/Nex \"$@\"\n"))))
                (chmod launcher #o755))))
          (add-after 'install-launcher 'install-rex-command
            (lambda* (#:key inputs outputs #:allow-other-keys)
              ;; 不依赖 nexd 写进 ~/.local/share/nex/bin 的垫片（写死 store
              ;; 路径，更新/GC 后失效，也会被登录 fish 的 /etc/profile 冲掉）。
              ;; 包里自带 rex 入口，fish 片段只在 NEX=1 的 pane 里补进 PATH。
              (let* ((out #$output)
                     (rex (string-append out "/libexec/nex/rex"))
                     (conf (string-append
                            out "/share/fish/vendor_conf.d/nex.fish"))
                     (sh (string-append (assoc-ref inputs "bash-minimal")
                                        "/bin/sh")))
                (mkdir-p (dirname rex))
                (with-output-to-file rex
                  (lambda ()
                    (display (string-append "#!" sh "\n"))
                    (display
                     (string-append
                      "exec " out "/lib/nex/nexd rex \"$@\"\n"))))
                (chmod rex #o755)
                (mkdir-p (dirname conf))
                (with-output-to-file conf
                  (lambda ()
                    (display
                     (string-append
                      "# Guix 的 /etc/profile 会 unset PATH；Nex pane 里把本包\n"
                      "# libexec/nex 的 rex 入口补回 PATH 首位。\n"
                      "if set -q NEX\n"
                      "    set -l root (status filename)\n"
                      "    for i in 1 2 3 4\n"
                      "        set root (path dirname $root)\n"
                      "    end\n"
                      "    set -l rex_dir $root/libexec/nex\n"
                      "    if test -d $rex_dir; and not contains -- $rex_dir $PATH\n"
                      "        set -gx PATH $rex_dir $PATH\n"
                      "    end\n"
                      "end\n")))))))
          (add-after 'install 'update-desktop-entry
            (lambda* (#:key outputs #:allow-other-keys)
              ;; 上游 install.sh 把桌面文件标成终端模拟器并补 xdg-terminal-exec
              ;; 参数键；上游 tarball 自带的 .desktop 只有 Categories=Utility。
              (let ((desktop (string-append
                              #$output
                              "/share/applications/com.huacnlee.nex.desktop")))
                (substitute* desktop
                  (("Categories=Utility;")
                   (string-append
                    "Categories=System;TerminalEmulator;\n"
                    "X-TerminalArgExec=-e\n"
                    "X-TerminalArgDir=--working-directory=\n"
                    "X-TerminalArgTitle=--title=\n"
                    "X-TerminalArgAppId=--app-id=")))))))))
    (inputs
     `(("adwaita-icon-theme" ,adwaita-icon-theme)
       ("bash-minimal" ,bash-minimal)
       ("cairo" ,cairo)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("glib-networking" ,glib-networking)
       ("glibc" ,glibc)
       ("graphene" ,graphene)
       ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
       ("gstreamer" ,gstreamer)
       ("gst-plugins-base" ,gst-plugins-base)
       ("gst-plugins-good" ,gst-plugins-good)
       ("gtk" ,gtk)
       ("harfbuzz" ,harfbuzz)
       ("mesa" ,mesa)
       ("nss-certs" ,nss-certs)
       ("pango" ,pango)))
    (properties `((upstream-name . "nex")))
    (home-page "https://github.com/huacnlee/nex")
    (synopsis "Cross-platform terminal emulator with sessions, tabs and splits")
    (description
     "Nex is a terminal emulator built on NSH (Native Shell) with GTK 4,
featuring persistent sessions managed by a background server, tabs and split
panes, a command palette, agent activity indicators, and Rex-compatible
themes.  It embeds Ghostty's terminal engine (libghostty-vt).  This package
installs the prebuilt upstream Linux x86_64 release.")
    (license (list license:expat
                   (license:nonfree
                    (string-append
                     "https://github.com/huacnlee/nex/blob/v"
                     version "/THIRD_PARTY_NOTICES.md"))))
    (supported-systems '("x86_64-linux"))))
