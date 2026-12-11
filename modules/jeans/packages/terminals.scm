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
  #:use-module (gnu packages compression)      ; zlib
  #:use-module (gnu packages fontutils)        ; fontconfig, freetype
  #:use-module (gnu packages freedesktop)      ; wayland
  #:use-module (gnu packages gl)               ; mesa
  #:use-module (gnu packages glib)             ; glib, gobject-introspection
  #:use-module (gnu packages gnome)            ; libadwaita
  #:use-module (gnu packages gtk)              ; gtk, gtk4-layer-shell, harfbuzz
  #:use-module (gnu packages regex)            ; oniguruma
  #:use-module (gnu packages xorg)             ; libx11
  #:use-module ((guix licenses) #:prefix license:))

(define-public iterm2-color-schemes
  (package
    (name "iterm2-color-schemes")
    (version "20261207-150629-efd3818")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
              (url "https://github.com/mbadolato/iTerm2-Color-Schemes")
              (commit (string-append "release-" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "14bv5c4vdnjrn24rvawgysf8f07pwhikws20kwni6lqqc8kdpss6"))))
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
