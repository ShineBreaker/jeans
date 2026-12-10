;;; SPDX-FileCopyrightText: 2026 gr1n <gr1n@noreply.codeberg.org>
;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (jeans packages tools)
  #:use-module (ice-9 match)
  #:use-module (guix packages)
  #:use-module (guix build-system cargo)
  #:use-module (guix build-system cmake)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system pyproject)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix build-system gnu)
  #:use-module (guix gexp)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module ((nonguix licenses) #:prefix license:)
  #:use-module (gnu packages)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages python-build) ; python-hatchling
  #:use-module (jeans build-system binary)
  #:use-module (jeans packages python-xyz) ; python-jieba
  #:use-module (gnu packages rdesktop)
  #:use-module (gnu packages gtk)      ; gtk+, cairo, gdk-pixbuf
  #:use-module (gnu packages java)     ; jbr25 (Wayland AWT toolkit)
  #:use-module (gnu packages qt)       ; qtbase
  #:use-module (gnu packages linux)    ; iproute
  #:use-module (gnu packages admin)    ; netcat-openbsd
  #:use-module (gnu packages gnome)    ; libnotify, libsoup
  #:use-module (gnu packages ncurses)  ; dialog
  #:use-module (gnu packages elf)      ; patchelf
  #:use-module (gnu packages webkit)   ; webkitgtk-for-gtk3
  #:use-module (gnu packages base)     ; glibc, binutils, coreutils
  #:use-module (gnu packages bootstrap) ; glibc-dynamic-linker
  #:use-module (gnu packages glib)     ; glib
  #:use-module (gnu packages icu4c)    ; icu4c (.NET 自包含二进制的 globalization)
  #:use-module (gnu packages freedesktop) ; libappindicator
  #:use-module (gnu packages gcc)         ; gcc:lib
  #:use-module (gnu packages backup)      ; libarchive (bsdtar 解 zip)
  #:use-module (gnu packages rust)        ; rust
  #:use-module (gnu packages tls)          ; openssl
  #:use-module (gnu packages compression) ; xz
  #:use-module (gnu packages version-control) ; git
  #:use-module (gnu packages node)        ; node
  #:use-module (gnu packages perl)        ; perl (aria2-next OpenSSL Configure)
  #:use-module (gnu packages pkg-config)  ; pkg-config
  #:use-module (gnu packages dns)         ; avahi
  #:use-module (gnu packages fontutils)   ; fontconfig, freetype, harfbuzz
  #:use-module (gnu packages gl)          ; mesa, libglvnd
  #:use-module (gnu packages gnupg)       ; libgpg-error
  #:use-module (gnu packages multiprecision) ; gmp
  #:use-module (gnu packages pulseaudio)  ; pipewire
  #:use-module (gnu packages video)       ; x265
  #:use-module (gnu packages xdisorg)     ; libdrm
  #:use-module (gnu packages vulkan)      ; vulkan-loader
  #:use-module (gnu packages xorg)        ; libx11, libxcb, libice, libsm
  #:use-module (gnu packages curl)        ; curl
  #:use-module (gnu packages ssh)         ; libssh2
  #:use-module (gnu packages sqlite)      ; sqlite
  )

(define-public winapps
  ;; 上游不打 tag，追踪 main 分支 HEAD；由 guix refresh 的
  ;; latest-git-commit updater 自动更新 commit 和 revision。
  (let ((commit "a8daa9046bb41d5182cd6790df49e041d6c9fc63")
        (revision "6"))
    (package
      (name "winapps")
      (version (git-version "0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/winapps-org/winapps")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "1zw5vi2l6k470phlv2f5b70iydjflqzf57acyh64mr1xyrw55dfv"))
         (patches
          (map canonicalize-path
               (search-patches
                "jeans/patches/winapps-fix-install-paths.patch")))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:tests? #f
        #:modules '((guix build gnu-build-system)
                    (guix build utils))
        #:phases
        #~(modify-phases %standard-phases
            (delete 'configure)
            (delete 'build)
            (add-after 'unpack 'patch-paths
              (lambda _
                (substitute* '("bin/winapps" "setup.sh")
                  (("@out@") #$output))
                (substitute* "install/inquirer.sh"
                  (("#!/bin/bash")
                   (string-append "#!" #$bash-minimal "/bin/bash")))
                ;; bash-minimal 不支持 /dev/tcp 网络重定向，而 wrap 又把它
                ;; 置于用户 PATH 之前，等待循环的 RDP 端口探测恒失败，冷启动
                ;; 必然超时；改用已注入 PATH 的 netcat-openbsd 探测。
                (substitute* "bin/winapps"
                  (("timeout 1 bash -c \">/dev/tcp/\\$RDP_IP/\\$RDP_PORT\"")
                   "timeout 1 nc -z \"$RDP_IP\" \"$RDP_PORT\""))))
            (replace 'install
              (lambda _
                (let ((bin (string-append #$output "/bin"))
                      (src (string-append #$output "/src")))
                  (mkdir-p bin)
                  (mkdir-p src)
                  (copy-recursively "." src)
                  (install-file "bin/winapps" bin)
                  (copy-file "setup.sh" (string-append bin "/winapps-setup"))
                  (chmod (string-append bin "/winapps") #o755)
                  (chmod (string-append bin "/winapps-setup") #o755)

                  (call-with-output-file (string-append bin "/xfreerdp3")
                    (lambda (port)
                      (format port "#!~a/bin/bash~%exec ~a/bin/xfreerdp \"$@\"~%"
                              #$bash-minimal #$freerdp)))
                  (chmod (string-append bin "/xfreerdp3") #o755))))
            (add-after 'install 'wrap-programs
              (lambda _
                (let ((bin (string-append #$output "/bin")))
                  (for-each
                   (lambda (prog)
                     (wrap-program (string-append bin "/" prog)
                       `("LIBVIRT_DEFAULT_URI" = ("qemu:///system"))
                       `("PATH" ":" prefix
                         ,(list bin
                                (string-append #$bash-minimal "/bin")
                                (string-append #$freerdp "/bin")
                                (string-append #$libnotify "/bin")
                                (string-append #$dialog "/bin")
                                (string-append #$netcat-openbsd "/bin")
                                (string-append #$iproute "/bin")))))
                   '("winapps" "winapps-setup"))))))))
      (inputs
       `(("bash-minimal" ,bash-minimal)
         ("freerdp" ,freerdp)
         ("dialog" ,dialog)
         ("libnotify" ,libnotify)
         ("netcat-openbsd" ,netcat-openbsd)
         ("iproute2" ,iproute)))
      (home-page "https://github.com/winapps-org/winapps")
      (synopsis "Run Windows applications on GNU/Linux")
      (description "Run Windows applications (including Microsoft 365
       and Adobe Creative Cloud) on GNU/Linux with KDE, GNOME or XFCE,
       integrated seamlessly as if they were native to the OS.")
      (properties `((with-latest-git-commit . #t)))
      (license license:agpl3+))))

;;; aria2-next: prebuilt binary of a maintained aria2 fork (GPL-2.0, same as aria2).
;;; This is the standalone CLI build; rayburst-bin bundles the same version as a
;;; Tauri sidecar, so the two packages no longer share a file.
;;;
;;; The upstream release ships a single raw ELF executable, dynamically linked
;;; against libstdc++/libgcc_s only (OpenSSL is statically linked in since 2.8.2).
;;; 已迁移到 binary-build-system：#:unpack-method 'file 直装 bin/（无
;;; 同目录 .so，RPATH 绝对路径即可，不必经 lib/ 中转）；file-name 取静态名，
;;; 使 'file 解包名与 install-plan 在版本更新时保持稳定。

(define-public aria2-next-bin
  (package
    (name "aria2-next-bin")
    (version "3.1.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/AnInsomniacy/aria2-next/releases/download/"
             "v" version "/aria2-next-" version "-linux-x86_64"))
       (file-name "aria2-next")
       (sha256
        (base32 "02i79lv668538vbi24p2va1yhyy0lf3pdsjajmz04giqzd2fmly2"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'file
      #:install-plan
      #~'(("aria2-next" "bin/aria2-next"))
      #:patchelf-plan
      #~'(("bin/aria2-next"))))
    (inputs
      `(("bash-minimal" ,bash-minimal)
        ("glibc" ,glibc)
        ("gcc:lib" ,gcc "lib")))
     (properties `((upstream-name . "aria2-next")))
     (home-page "https://github.com/AnInsomniacy/aria2-next")
     (synopsis "Maintained aria2 fork with bug fixes and modernized architecture")
     (description "aria2-next is a maintained fork of aria2, the lightweight
multi-protocol & multi-source command-line download utility.  It supports
HTTP/HTTPS, FTP, SFTP, BitTorrent and Metalink.  This package provides the
prebuilt binary release.")
     (license license:gpl2)))

;;; aria2-next (source build): same fork as aria2-next-bin, built from the
;;; upstream git tree.  Since 3.x upstream replaced autotools with a CMake
;;; superbuild that vendors the whole dependency stack (boost, curl, expat,
;;; ffmpeg, gpac, libssh2, libtorrent, nghttp2, openssl, sqlite, zlib) under
;;; third_party/, so the build needs no network.  Every dependency is built
;;; static and the engine links only libstdc++/libgcc_s dynamically — the
;;; same linkage as the release ELF.
;;;
;;; The superbuild skips the inner project's install step (INSTALL_COMMAND
;;; ""), so the snippet re-attaches it; the inner GNUInstallDirs rules then
;;; install bin/aria2-next.  ffmpeg is configured --disable-x86asm (no nasm
;;; needed) and --disable-autodetect; gpac is fully static with all optional
;;; packages disabled.  Perl (OpenSSL Configure) and pkg-config are the only
;;; extra native inputs.
;;;
;;; Two Guix-sandbox adaptations live in the snippet: (1) ffmpeg's configure
;;; sanity check executes a generated #!/bin/sh script, but the sandbox has no
;;; /bin/sh, so the shebang is rewritten to the store sh (same fix as Guix's
;;; own ffmpeg recipe); (2) CMake dependencies default to lib64 on 64-bit while
;;; the inner project searches lib/lib*.a, so CMAKE_INSTALL_LIBDIR=lib is forced
;;; on the external projects.

(define-public aria2-next
  (package
    (name "aria2-next")
    (version "3.1.4")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/AnInsomniacy/aria2-next")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "15ap6k3nlbng5a1dcqrjy37cp7d7kzk1yp0yihnp74kfqj1qlpx5"))
       (modules '((guix build utils)))
       (snippet
        #~(begin
            (substitute* "cmake/superbuild/Dependencies.cmake"
              (("INSTALL_COMMAND \"\"")
               (string-append
                "INSTALL_COMMAND ${CMAKE_COMMAND} --install <BINARY_DIR>"
                " --prefix ${CMAKE_INSTALL_PREFIX}"))
              ;; 64 位 GNUInstallDirs 默认把 CMake 依赖装进 lib64，而内层
              ;; 项目按 lib/lib*.a 硬搜索（OpenSSL 已 --libdir=lib）；统一
              ;; 强制 lib，避免 sqlite/zlib 等装到 lib64 后找不到。
              (("-DCMAKE_POSITION_INDEPENDENT_CODE=ON\\)")
               "-DCMAKE_POSITION_INDEPENDENT_CODE=ON\n  -DCMAKE_INSTALL_LIBDIR=lib)"))
            ;; ffmpeg 的 configure 会生成一个 #!/bin/sh 测试脚本并执行它做
            ;; sanity check；Guix 构建沙箱没有 /bin/sh，把该 shebang 指向
            ;; store 的 sh（与 Guix 官方 ffmpeg 包的 configure 阶段同一修复）。
            (substitute* "third_party/ffmpeg/configure"
              (("#!/bin/sh")
               (string-append "#!" #$(file-append bash-minimal "/bin/sh"))))))))
    (build-system cmake-build-system)
    (arguments
     (list
      #:configure-flags
      #~(list "-DARIA2_SUPERBUILD=ON"
              "-DBUILD_TESTING=OFF")
      #:tests? #f))
    (native-inputs (list bash-minimal perl pkg-config))
    (home-page "https://github.com/AnInsomniacy/aria2-next")
    (synopsis "Maintained aria2 fork with bug fixes and modernized architecture")
    (description "aria2-next is a maintained fork of aria2, the lightweight
multi-protocol & multi-source command-line download utility.  It supports
HTTP/HTTPS, FTP, SFTP, BitTorrent and Metalink.")
    (license license:gpl2)))

;;; Rayburst (formerly Motrix-Next): prebuilt binary download manager
;;; (Tauri/WebKitGTK app).
;;; non-migratable: Tauri resource/sidecar 按 exe_dir 解析，通用 install-plan 会打散。
;;;
;;; Upstream renamed the project from motrix-next to rayburst for 4.0.0 —
;;; repository, release asset names, bundled binaries, desktop entry and icon
;;; all changed — so the Guix package name follows the new upstream name.
;;;
;;; The upstream .deb ships three dynamically linked ELFs, all of which must
;;; end up in bin/ (see the sidecar note below):
;;;   - rayburst                  (Tauri app, links webkit2gtk-4.1, gtk3, ...)
;;;   - aria2-next                (download engine, bundled upstream since 4.0.0;
;;;                                no longer replaced by our aria2-next-bin)
;;;   - rayburst-browser-launcher (native messaging host for the browser
;;;                                extension)
;;; plus the lib/Rayburst/ resource tree (data/ GeoIP db, BT peer blocklist,
;;; ED2K bootstrap; native-messaging/ browser manifests).
;;;
;;; Because this is a prebuilt binary compiled on Ubuntu, we must:
;;;   1. Use patchelf to set the ELF interpreter to Guix's ld-linux.
;;;   2. Use patchelf to set RPATH so the binaries find all shared libs in the
;;;      store (the main binary directly NEEDs libdbus-1, hence the dbus input).
;;;
;;; The app resolves its resource dir via Tauri's resource_dir() (= lib/Rayburst/),
;;; then loads `data/dbip-country-lite.mmdb`, `data/bt-peer-blocklist.txt` and
;;; `data/ed2k-bootstrap/{server.met,nodes.dat}` relative to it.
;;;
;;; The engine and the browser launcher are Tauri sidecars resolved from the
;;; EXECUTABLE directory (bin/, via exe_dir of the real binary) by basename —
;;; NOT from the resource dir — so both must sit next to the main binary in bin/.
;;;
;;; `lib/Rayburst/native-messaging/manifests/*.json` are installed verbatim:
;;; the Windows paths they carry in the upstream deb are templates the launcher
;;; rewrites at runtime, not something to fix here.
;;;
;;; NOTE: bin/aria2-next shares its basename with the standalone aria2-next-bin
;;; package, so a profile holding both reports a collision warning.  It is
;;; harmless: Tauri resolves the sidecar from *this* package's bin/, so the app
;;; always runs the engine it ships (both currently carry upstream 2.8.2).

(define-public rayburst-bin
  (package
    (name "rayburst-bin")
    (version "4.1.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/AnInsomniacy/rayburst/releases/download/"
             "v" version "/Rayburst_" version "_amd64.deb"))
       (sha256
        (base32 "0zngp8fr9892yl8vi8v4yxh2jnd9qd8l25z7z1l05sgc2m2gxlyk"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build gnu-build-system)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (delete 'build)
          (replace 'unpack
            (lambda _
              (let ((debdir (string-append "rayburst-" #$version)))
                (mkdir debdir)
                (with-directory-excursion debdir
                  (invoke "ar" "x" #$source)
                  (invoke "tar" "xzf" "data.tar.gz"))
                (chdir debdir))))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (lib-resource (string-append out "/lib/Rayburst"))
                     (share (string-append out "/share"))
                     (patchelf-bin
                      (string-append (assoc-ref inputs "patchelf")
                                     "/bin/patchelf"))
                     (ldso (string-append (assoc-ref inputs "glibc")
                                          "/lib/ld-linux-x86-64.so.2"))
                     (rpath
                      (string-join
                       (map (lambda (pkg)
                              (string-append (assoc-ref inputs pkg) "/lib"))
                             '("webkitgtk-for-gtk3" "gtk+" "glib" "cairo"
                               "gdk-pixbuf" "libsoup" "dbus" "glibc" "gcc:lib"
                               "libappindicator"))
                       ":")))
                ;; Place all three ELFs directly in bin/.  wrap-program
                ;; will rename the main binary to .rayburst-real and create a
                ;; wrapper script.  When the wrapper execs the real binary,
                ;; /proc/self/exe points to bin/.rayburst-real, so Tauri's
                ;; resource_dir() computes:  exe_dir/../lib/<identifier>/
                ;;                        = bin/../lib/Rayburst/
                ;;                        = lib/Rayburst/          ✅
                ;; and the engine/launcher sidecars are found in that same bin/.
                (mkdir-p bin)
                (install-file "usr/bin/rayburst" bin)
                (install-file "usr/bin/aria2-next" bin)
                (install-file "usr/bin/rayburst-browser-launcher" bin)

                ;; Install the entire deb resource tree (data/ + native-messaging/)
                ;; under lib/Rayburst/ so every bundled asset is available relative
                ;; to resource_dir():
                ;;   - data/dbip-country-lite.mmdb       (GeoIP db)
                ;;   - data/bt-peer-blocklist.txt        (BT peer blocklist seed)
                ;;   - data/ed2k-bootstrap/server.met    (ED2K bootstrap)
                ;;   - data/ed2k-bootstrap/nodes.dat     (ED2K DHT nodes)
                ;;   - native-messaging/manifests/*.json (browser host manifests)
                ;; copy-recursively preserves the dir structure; :keep-mode? #t is
                ;; unnecessary (these are data files, not executables).
                (mkdir-p lib-resource)
                (copy-recursively "usr/lib/Rayburst" lib-resource)

                ;; Patch ELF interpreter and RPATH on every shipped binary.
                ;; The engine and the launcher link against a subset of the store
                ;; libs the main binary needs (engine: libstdc++/libgcc_s;
                ;; launcher: libgcc_s — its OpenSSL is statically linked), and
                ;; extra RPATH entries are harmless, so one rpath covers all three.
                (for-each
                 (lambda (elf)
                   (invoke patchelf-bin "--set-interpreter" ldso elf)
                   (invoke patchelf-bin "--set-rpath" rpath elf))
                 (list (string-append bin "/rayburst")
                       (string-append bin "/aria2-next")
                       (string-append bin "/rayburst-browser-launcher")))

                ;; wrap-program renames the real binary to .rayburst-real
                ;; and creates a bash wrapper that sets env vars before exec.
                (wrap-program (string-append bin "/rayburst")
                  `("XDG_DATA_DIRS" ":" prefix
                    ,(list (string-append out "/share")
                           (string-append #$gtk+ "/share")
                           (string-append #$glib "/share")
                           (string-append #$gdk-pixbuf "/share"))))

                ;; Install desktop entry.
                (mkdir-p (string-append share "/applications"))
                (copy-file "usr/share/applications/Rayburst.desktop"
                           (string-append share "/applications/Rayburst.desktop"))
                (substitute* (string-append share "/applications/Rayburst.desktop")
                  (("Exec=rayburst")
                   (string-append "Exec=" bin "/rayburst")))

                ;; Install icons.
                (for-each
                 (lambda (size-dir)
                   (let ((icon-src
                          (string-append "usr/share/icons/hicolor/"
                                         size-dir "/apps/rayburst.png"))
                         (icon-dst-dir
                          (string-append share "/icons/hicolor/"
                                         size-dir "/apps")))
                     (when (file-exists? icon-src)
                       (mkdir-p icon-dst-dir)
                       (copy-file icon-src
                                  (string-append icon-dst-dir
                                                 "/rayburst.png")))))
                 '("32x32" "128x128" "256x256@2"))))))))
     (native-inputs (list patchelf binutils))
     (inputs
      `(("bash-minimal" ,bash-minimal)
        ("glibc" ,glibc)
        ("gcc:lib" ,gcc "lib")
        ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)
        ("gtk+" ,gtk+)
        ("glib" ,glib)
        ("cairo" ,cairo)
        ("gdk-pixbuf" ,gdk-pixbuf)
        ("libsoup" ,libsoup)
        ("dbus" ,dbus)
        ("libappindicator" ,libappindicator)))
    (properties `((upstream-name . "Rayburst")))
    (home-page "https://github.com/AnInsomniacy/rayburst")
    (synopsis "Full-featured download manager")
    (description "Rayburst is a full-featured download manager that supports
downloading HTTP, FTP, BitTorrent, and Magnet links.  It is built with Tauri,
uses aria2 as the download backend, and integrates with browsers through a
companion extension.  This package provides the prebuilt binary release.")
    (license license:expat)))

;;; CC-Switch: prebuilt binary for AI coding assistant manager (Tauri/WebKitGTK).
;;; non-migratable: Tauri resource/sidecar 按 exe_dir 解析，通用 install-plan 会打散。
;;;
;;; The upstream .deb ships one ELF binary:
;;;   - cc-switch       (Tauri app, dynamically linked to webkit2gtk-4.1, gtk3, etc.)
;;;
;;; Because this is a prebuilt binary compiled on Ubuntu, we must:
;;;   1. Use patchelf to set the ELF interpreter to Guix's ld-linux.
;;;   2. Use patchelf to set RPATH so the binary finds all shared libs in the store.

(define-public cc-switch-bin
  (package
    (name "cc-switch-bin")
    (version "4.0.52")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/farion1231/cc-switch/releases/download/"
             "v" version "/CC-Switch-v" version "-Linux-x86_64.deb"))
       (sha256
        (base32 "0cziyc39cjikqw320icym4fa8f1dxan3bspqn91jlji2kg06fbkb"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build gnu-build-system)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (delete 'build)
          (replace 'unpack
            (lambda _
              (let ((debdir (string-append "cc-switch-" #$version)))
                (mkdir debdir)
                (with-directory-excursion debdir
                  (invoke "ar" "x" #$source)
                  (invoke "tar" "xzf" "data.tar.gz"))
                (chdir debdir))))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (share (string-append out "/share"))
                     (patchelf-bin
                      (string-append (assoc-ref inputs "patchelf")
                                     "/bin/patchelf"))
                     (ldso (string-append (assoc-ref inputs "glibc")
                                          "/lib/ld-linux-x86-64.so.2"))
                     (rpath
                      (string-join
                       (map (lambda (pkg)
                              (string-append (assoc-ref inputs pkg) "/lib"))
                            '("webkitgtk-for-gtk3" "gtk+" "glib" "cairo"
                              "gdk-pixbuf" "libsoup" "openssl" "xz"
                              "libappindicator" "wayland" "glibc" "gcc:lib"))
                       ":")))
                (mkdir-p bin)
                (install-file "usr/bin/cc-switch" bin)

                ;; Patch ELF interpreter and RPATH.
                (invoke patchelf-bin "--set-interpreter" ldso
                        (string-append bin "/cc-switch"))
                (invoke patchelf-bin "--set-rpath" rpath
                        (string-append bin "/cc-switch"))

                ;; Wrap program to set XDG_DATA_DIRS.
                (wrap-program (string-append bin "/cc-switch")
                  `("XDG_DATA_DIRS" ":" prefix
                    ,(list (string-append out "/share")
                           (string-append #$gtk+ "/share")
                           (string-append #$glib "/share")
                           (string-append #$gdk-pixbuf "/share"))))

                ;; Install desktop entry.  Upstream renamed it from
                ;; "CC Switch.desktop" to "cc-switch.desktop" in 4.0.47 (the
                ;; file name must match the Wayland app id), so install
                ;; whatever single entry the .deb ships.
                (let ((entries (find-files "usr/share/applications"
                                           "\\.desktop$")))
                  (unless (= 1 (length entries))
                    (error "cc-switch-bin: expected one desktop entry, got"
                           entries))
                  (mkdir-p (string-append share "/applications"))
                  (let ((target (string-append
                                 share "/applications/"
                                 (basename (car entries)))))
                    (copy-file (car entries) target)
                    (substitute* target
                      (("Exec=cc-switch")
                       (string-append "Exec=" bin "/cc-switch")))))

                ;; Install icons.
                (for-each
                 (lambda (size-dir)
                   (let ((icon-src
                          (string-append "usr/share/icons/hicolor/"
                                         size-dir "/apps/cc-switch.png"))
                         (icon-dst-dir
                          (string-append share "/icons/hicolor/"
                                         size-dir "/apps")))
                     (when (file-exists? icon-src)
                       (mkdir-p icon-dst-dir)
                       (copy-file icon-src
                                  (string-append icon-dst-dir
                                                 "/cc-switch.png")))))
                 '("32x32" "128x128" "256x256@2"))))))))
     (native-inputs (list patchelf binutils))
     (inputs
      `(("bash-minimal" ,bash-minimal)
        ("glibc" ,glibc)
        ("gcc:lib" ,gcc "lib")
        ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)
        ("gtk+" ,gtk+)
        ("glib" ,glib)
        ("cairo" ,cairo)
        ("gdk-pixbuf" ,gdk-pixbuf)
        ("libsoup" ,libsoup)
        ("openssl" ,openssl)
        ("xz" ,xz)
        ("libappindicator" ,libappindicator)
        ("wayland" ,wayland)))
     (properties `((upstream-name . "CC-Switch")))
    (home-page "https://github.com/farion1231/cc-switch")
     (synopsis "All-in-One assistant for Claude Code, Codex & Gemini CLI")
     (description "CC-Switch is a desktop application that provides an all-in-one
management tool for AI coding assistants including Claude Code, Codex, and
Gemini CLI.  It offers provider management, proxy configuration, session
handling, and usage monitoring.  This package provides the prebuilt
binary release.")
     (license license:expat)))
(define-public git-credential-keepassxc
  (package
    (name "git-credential-keepassxc")
    (version "0.14.4")
    (source
     (origin
       (method url-fetch)
       (uri (crate-uri "git-credential-keepassxc" version))
       (file-name (string-append name "-" version ".tar.gz"))
        (sha256
         (base32 "0r6v8pqb73ws4cpxf375xanlhh80bfxcc0g13p1m1i4h44j08yzz"))))
    (build-system cargo-build-system)
    ;; 0.14.4's Cargo.lock pulls sysinfo 0.39.6 (rust-version 1.95); the
    ;; default rust (1.98.1) now satisfies the MSRV that froze 0.14.2.
    (arguments
     (list
      #:rust rust
      #:install-source? #f))
    (inputs (cargo-inputs 'git-credential-keepassxc
                          #:module
                          '(jeans packages rust-crates)))
    (home-page "https://github.com/Frederick888/git-credential-keepassxc")
    (synopsis
     "Use KeePassXC as a command-line credential store")
    (description
     "@code{git-credential-keepassxc} is a @code{git} credential helper that
enables command-line applications to interact with @code{keepassxc} databases.")
    (license license:gpl3+)))

;;; APM (Amber Package Manager): container-based package manager using
;;; fuse-overlayfs and dpkg.  Installs shell scripts, helper binaries,
;;; and the ace-env container rootfs tarball.
;;;
;;; APM requires a writable @file{/var/lib/apm} at runtime for storing
;;; installed packages and overlayfs layers.  This directory must be
;;; created and initialised by the user (or a system service) before
;;; first use.  The Guix store copy under @file{share/apm/var-lib/}
;;; serves as the read-only seed that the init script copies into
;;; @file{/var/lib/apm}.

(define-public amber-pm
  (let ((commit "a1ca2c6475555d602c5d75f314442fe30aa442ce")
        (revision "11"))
    (package
      (name "amber-pm")
      (version (git-version "1.3.2" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://gitee.com/amber-ce/amber-pm")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "0nxfa1k07lx220jbi86f03n9hyjnljf2jspnaii6cbx4hirvx70x"))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:tests? #f
        #:modules '((guix build gnu-build-system)
                    (guix build utils))
        #:phases
        #~(modify-phases %standard-phases
            (delete 'configure)
            (delete 'build)
            (replace 'unpack
              (lambda _
                (copy-recursively #$source ".")))
            (add-after 'unpack 'substitute-paths
              (lambda _
                (let ((version #$(package-version this-package)))
                  (substitute* '("src/usr/libexec/apm/apm-main"
                                 "src/DEBIAN/control"
                                 "src/var/lib/apm/apm/files/feedback.sh")
                    (("@VERSION@") version))
                  (substitute* "src/usr/libexec/apm/apm-main"
                    (("/usr/libexec/apm/apm-eggs")
                     (string-append #$output "/libexec/apm/apm-eggs"))))))
            (replace 'install
              (lambda _
                (let* ((out #$output)
                       (bin (string-append out "/bin"))
                       (libexec (string-append out "/libexec/apm"))
                       (share (string-append out "/share/apm"))
                       (varlib (string-append share "/var-lib")))
                  (mkdir-p bin)
                  (mkdir-p libexec)

                  (install-file "src/usr/libexec/apm/apm-main" libexec)
                  (install-file "src/usr/libexec/apm/apm-eggs" libexec)
                  (chmod (string-append libexec "/apm-main") #o755)
                  (chmod (string-append libexec "/apm-eggs") #o755)

                  (symlink (string-append libexec "/apm-main")
                           (string-append bin "/apm"))

                  (for-each
                   (lambda (script)
                     (install-file (string-append "src/usr/bin/" script) bin)
                     (chmod (string-append bin "/" script) #o755))
                   '("amber-pm-app-launcher"
                     "amber-pm-app-uninstaller"
                     "amber-pm-configure-nvidia-host"
                     "amber-pm-convert"
                     "amber-pm-addons-maker"
                     "amber-pm-desktop-fix"
                     "amber-pm-dstore-patch"
                     "amber-pm-upgrade-notifier"))

                  (copy-recursively "src/var/lib/apm" varlib)

                  (let ((completions
                         (string-append
                          out "/share/bash-completion/completions")))
                    (mkdir-p completions)
                    (install-file "src/usr/share/bash-completion/completions/apm"
                                  completions))

                  (let ((zsh-fns (string-append out "/share/zsh/site-functions")))
                    (mkdir-p zsh-fns)
                    (install-file "src/usr/share/zsh/site-functions/_apm" zsh-fns))

                  (let ((icons (string-append out "/share/icons")))
                    (mkdir-p icons)
                    (install-file "src/usr/share/icons/apm.png" icons))

                  (let ((init-script (string-append bin "/amber-pm-init")))
                    (call-with-output-file init-script
                      (lambda (port)
                        (format port "#!~a/bin/bash
set -euo pipefail

APM_SEED=\"~a/share/apm/var-lib\"
APM_TARGET=\"/var/lib/apm\"

if [ \"$(id -u)\" -ne 0 ]; then
  echo \"ERROR: amber-pm-init must be run as root\" >&2
  exit 1
fi

if [ ! -d \"$APM_SEED\" ]; then
  echo \"ERROR: seed directory $APM_SEED not found\" >&2
  exit 1
fi

if [ -d \"$APM_TARGET/apm\" ] && \\
   [ -f \"$APM_TARGET/apm/files/ace-env.tar.xz\" ]; then
  echo \"APM data already initialised at $APM_TARGET — skipping.\"
  echo \"To reinitialise, remove $APM_TARGET and run again.\"
  exit 0
fi

echo \"Initialising APM data from $APM_SEED -> $APM_TARGET ...\"
mkdir -p \"$APM_TARGET\"
cp -rv \"$APM_SEED/\"* \"$APM_TARGET/\"

# ace-init expects to run inside the container; instead decompress here.
if [ -f \"$APM_TARGET/apm/files/ace-env.tar.xz\" ] && \\
   [ ! -d \"$APM_TARGET/apm/files/ace-env\" ]; then
  echo \"Decompressing ace-env.tar.xz ...\"
  tar -xJf \"$APM_TARGET/apm/files/ace-env.tar.xz\" -C \"$APM_TARGET/apm/files/\"
fi

echo \"APM initialised.  You may now use the 'apm' command.\"
"
                                #$bash-minimal
                                out)))
                    (chmod init-script #o755))))))))
      (inputs (list bash-minimal))
      (home-page "https://gitee.com/amber-ce/amber-pm")
      (synopsis "Container-based package manager using fuse-overlayfs")
      (description "APM (Amber Package Manager) is a package manager that
uses fuse-overlayfs, dpkg and AmberCE containers to run Debian-based
applications in isolated environments.  It supports converting regular
deb packages into APM format, managing container overlays, and
providing desktop integration.

It requires a writable @file{/var/lib/apm} directory at runtime; run the
@command{amber-pm-init} script as root before first use to initialise it.")
      (properties `((with-latest-git-commit . #t)))
      (license license:agpl3+))))

;;; agenote: cross-agent experience platform CLI.
;;;
;;; A pure-stdlib Python CLI (hatchling build backend) that manages a shared
;;; knowledge base of experience cards, memory, curation and workflow
;;; distillation across multiple AI coding agents.  The @code{jieba} extra
;;; (Chinese segmentation for the @code{dream} sub-command) is optional and
;;; not packaged here.
;;;
;;; Part of the ShineBreaker/agenote monorepo (ADR 0005): the CLI source sits
;;; in packages/agenote/ and releases are tagged per component
;;; (agenote-vX.Y.Z), so the build chdirs into that sub-directory.  Version
;;; tracking is the Python updater, which reads the release-tag-prefix
;;; property below (stripping the ^ anchor) and follows the agenote-v* series
;;; only.  The package is kept out of the CI guix refresh list: guix's GitHub
;;; updater takes precedence over generic-git and ignores release-tag-prefix,
;;; so it misreads sibling component tags (agenote-zcode-v0.1.0 became
;;; "zcode-v0.1.0" in a 2026-10-03 check).

(define-public agenote
  (package
    (name "agenote")
    (version "0.2.7")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/ShineBreaker/agenote")
             (commit (string-append "agenote-v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1my1yvxbrcmjsbj5hnk5c813q9hxw2qlbnz267x1gl11yk3z9apn"))))
    (build-system pyproject-build-system)
    (arguments
     (list
      ;; The upstream pytest suite does not survive the Guix build sandbox:
      ;; 2 of 484 tests fail there (the bash-completion runtime probe in
      ;; test_completions_derived.py and the bare-word search check in
      ;; test_noise_and_fingerprint.py) while passing in a normal user
      ;; environment.
      #:tests? #f
      #:phases #~(modify-phases %standard-phases
                   (add-after 'unpack 'chdir-package
                     (lambda _ (chdir "packages/agenote"))))))
    (native-inputs (list python-hatchling))
    ;; jieba (Chinese segmentation) is a hard runtime dependency since
    ;; 0.1.2: the @code{dream} sub-command imports it for real word
    ;; boundaries.  Propagated so it enters the profile of anything
    ;; depending on agenote; only the missing/corrupt case falls back
    ;; to the bundled 2-gram heuristic.
    (propagated-inputs (list python-jieba))
    (home-page "https://github.com/ShineBreaker/agenote")
    (synopsis "Cross-agent experience platform CLI")
    (description
     "agenote is a Python CLI for cross-agent knowledge management and
experience sharing.  It exposes a unified terminal API (29 sub-commands)
through which multiple AI coding agents can create, retrieve and curate
experience cards, maintain a shared memory system, run health and
curation checks, reconcile read-only indexes across agents, discover
heuristic candidates and distill workflows.  Three commands are
produced: @code{agenote} (main CLI), @code{agenote-cli} (lightweight
shim for hook extensions) and @code{orgfmt} (generic Org-mode
formatter).  Card data and runtime artefacts are written to a
configurable knowledge-base root (@env{KB_ROOT}, default
@file{~/Documents/Org}), not into the package itself.")
    (properties `((release-tag-prefix . "^agenote-v")))
    (license license:expat)))

;;; Prettier: opinionated code formatter (MIT).  Upstream publishes no
;;; binary release assets on GitHub; the npm tarball on registry.npmjs.org
;;; is the official prebuilt distribution — a self-contained ES-module
;;; bundle with zero runtime dependencies, executed directly by node.
;;; Installed in the standard lib/node_modules layout; bin/prettier.cjs
;;; ships non-executable (npm convention) so we chmod before wrapping.
;;; 已迁移到 binary-build-system：install-plan 装整树 + wrap-plan 声明
;;; PATH；无 ELF 故 #:patchelf? #f。
;;; guix refresh has no npm updater, so version bumps go through the
;;; Python updater's "prettier-bin" special handler (npm registry
;;; dist-tags; the URI embeds `version` so only the version field changes).
(define-public prettier-bin
  (package
    (name "prettier-bin")
    (version "3.10.2")
    (source
      (origin
        (method url-fetch)
        (uri (string-append
              "https://registry.npmjs.org/prettier/-/prettier-"
              version
              ".tgz"))
        (sha256
          (base32 "1fsk35manks02l7n96sly40i8slc857hjjkw450iy2rlr6z00pqv"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan
      #~'(("./" "lib/node_modules/prettier/"))
      #:patchelf? #f
      #:wrap-plan
      #~'(("lib/node_modules/prettier/bin/prettier.cjs"
           ("PATH" ":" prefix
            (#$(file-append node "/bin")))))
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          ;; npm tarballs always unpack to a generic "package/" directory,
          ;; which the default unpack phase already chdirs into.
          (add-after 'install 'chmod-and-link
            (lambda _
              (let ((cjs (string-append #$output
                                     "/lib/node_modules/prettier/bin/prettier.cjs")))
                (chmod cjs #o555)
                (mkdir-p (string-append #$output "/bin"))
                (symlink cjs (string-append #$output "/bin/prettier"))))))))
    (inputs `(("node" ,node)
              ("bash-minimal" ,bash-minimal)))
    (synopsis "Opinionated multi-language code formatter")
    (description "Prettier is an opinionated code formatter.  It enforces a
consistent style by parsing code and re-printing it with its own rules,
supporting many languages including JavaScript, TypeScript, CSS, HTML,
JSON, YAML, Markdown and GraphQL.")
    (home-page "https://prettier.io")
    (license license:expat)))

;;; officecli is a .NET command-line tool for reading, creating and editing
;;; Office documents (.docx/.xlsx/.pptx).  Upstream publishes a
;;; self-contained single-file Linux binary; its bundled runtime still
;;; resolves the system ICU for globalization, so icu4c must be an input
;;; (without it the binary aborts with "Couldn't find a valid ICU package").
;;; The same runtime dlopens libssl for its crypto shim; without openssl in
;;; the RPATH every command prints "No usable version of libssl was found"
;;; (and still exits 0, so callers see an empty file).
(define-public officecli-bin
  (package
    (name "officecli-bin")
    (version "1.0.164")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/iOfficeAI/OfficeCLI/releases/download/v"
             version
             "/officecli-linux-x64"))
       (sha256
        (base32 "1kgx76hb2qczpwk3grwpwqizb0qpl342xrv9507w48xrw3xwlm2l"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'file
      #:install-plan
      #~'(("officecli-linux-x64" "bin/officecli"))
      ;; 不传 patchelf-plan 时 basе 阶段不打任何 ELF，interpreter 仍指向
      ;; /lib64/ld-linux 且 RPATH 为空，于是 ICU / libstdc++ 都找不到。
      #:patchelf-plan
      #~'(("bin/officecli"))
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'make-executable
            (lambda _
              (chmod (string-append #$output "/bin/officecli") #o755))))))
    (inputs `(("icu4c" ,icu4c)
              ("openssl" ,openssl)
              ("gcc:lib" ,gcc "lib")))
    (properties '((upstream-name . "OfficeCLI")))
    (home-page "https://github.com/iOfficeAI/OfficeCLI")
    (synopsis "Command-line tool for creating and editing Office documents")
    (description
     "officecli reads, creates and edits @file{.docx}, @file{.xlsx} and
@file{.pptx} documents from the command line.  Every command accepts a
@option{--json} flag for machine-readable output, and a resident mode keeps a
document in memory between commands.  This package installs the upstream
prebuilt Linux binary.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

;;; biome-bin packages the upstream Biome CLI from its prebuilt
;;; x86_64-linux release.  The Rust sources pull ~700 crates, so building
;;; from source is not worth it for a formatter/linter binary.  The ELF
;;; only needs libgcc_s beyond glibc.
(define-public biome-bin
  (package
    (name "biome-bin")
    (version "2.6.10")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/biomejs/biome/releases/download/"
             "@biomejs/biome@" version "/biome-linux-x64"))
       (sha256
        (base32 "1imz44a1pkqfwvlvf75q59p75kbppjszh81jrlwmjw7iap2cr0cs"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'file
      #:install-plan
      #~'(("biome-linux-x64" "bin/biome"))
      #:patchelf-plan
      #~'(("bin/biome"))
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'make-executable
            (lambda _
              (chmod (string-append #$output "/bin/biome") #o755))))))
    (inputs `(("gcc:lib" ,gcc "lib")))
    (properties '((upstream-name . "biome")
                  (release-tag-prefix . "^@biomejs/biome@")))
    (home-page "https://biomejs.dev")
    (synopsis "Formatter and linter for JavaScript, TypeScript, CSS and JSON")
    (description
     "Biome is a toolchain for the web, combining a formatter and a linter for
JavaScript, TypeScript, JSX, CSS and JSON in a single fast binary built in
Rust.  This package installs the upstream prebuilt Linux binary.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;; Bun 官方 glibc 预编译 ELF 的 NEEDED 全部由 glibc 自满足（NEEDED 里的
;; ld-linux-x86-64.so.2 会被 loader 特殊跳过），patchelf 换 interpreter 即可，
;; patchelf 阶段顺带 repair page-shift 后 .dynamic 所在只读 LOAD 的权限——
;; 缺这步 bun 启动即 SIGSEGV（ld.so 写 DT_DEBUG）。
;; 两条不可行的替代路线：ld.so wrapper 会被 bun x 反咬——bun 自动安装时
;; re-exec 自身，复制的 ld.so 调用形态丢失中间的二进制参数
;; （execve(ld.so, ["add", ...]) → 127 "cannot open shared object file"）；
;; musl 资产则动态依赖 /lib/ld-musl-x86_64.so.1 与 musl libc，Guix 无解。
(define-public bun-bin
  (package
    (name "bun-bin")
    (version "1.4.5")
    (source
      (origin
        (method url-fetch)
        (uri (string-append
              "https://github.com/oven-sh/bun/releases/download/bun-v"
              version "/bun-linux-x64.zip"))
        (sha256
          (base32 "1sv66qnb056jih5002kfs3byzwklxi641wpraaaa95c9a8xrnmcl"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; bsdtar 解 zip（构建环境无 unzip；引入 (gnu packages zip) 会与
      ;; 本模块其余 import 传递冲突，guix build 全模块扫描即失败）。
      ;; bsdtar 分支不做顶层 chdir，SRC 带 bun-linux-x64/ 前缀。
      #:unpack-method 'bsdtar
      #:install-plan #~'(("bun-linux-x64/bun" "bin/"))
      #:patchelf-plan #~'(("bin/bun"))
      #:wrap? #f
      #:phases
      #~(modify-phases %standard-phases
          ;; bun 按 argv[0] 分发模式：basename 为 bunx 时等价 bun x
          ;; （symlink 实测生效；官方安装脚本同款做法）。
          (add-after 'install 'symlink-bunx
            (lambda _
              (symlink "bun" (string-append #$output "/bin/bunx")))))))
    (native-inputs (list libarchive))
    (inputs `(("glibc" ,glibc)))
    (supported-systems '("x86_64-linux"))
    (home-page "https://bun.sh")
    (synopsis "All-in-one JavaScript runtime, package manager and bundler")
    (description "Bun is an all-in-one JavaScript runtime, package manager,
bundler and test runner built on JavaScriptCore.  It runs Node.js projects
faster with native support for TypeScript and JSX, and replaces node, npm,
yarn and jest with a single binary.  This package provides the official
prebuilt binary.")
    ;; Bun's own code is MIT.  The official binary statically links
    ;; JavaScriptCore/WebKit (LGPL-2.0) and tinycc (LGPL-2.1).
    (license (list license:expat license:lgpl2.0 license:lgpl2.1))
    (properties `((upstream-name . "bun")
                  (release-tag-prefix . "^bun-v")))))


;; pnpm 官方预编译是 Node.js Single Executable Application：二进制按相对
;; 路径加载 ./dist/pnpm.mjs，所以真身与 dist/ 同住 lib/pnpm/，bin/ 只放
;; symlink。tarball 顶层有 pnpm 与 dist 两个条目，而 gnu unpack 无条件
;; chdir 进第一个子目录（dist），需要退回上层再 install。
(define-public pnpm-bin
  (package
    (name "pnpm-bin")
    (version "12.29.0")
    (source
      (origin
        (method url-fetch)
        (uri (string-append
              "https://github.com/pnpm/pnpm/releases/download/v"
              version "/pnpm-linux-x64.tar.gz"))
        (sha256
          (base32 "1bqynsw3sinxw5m1awsa06r55g8hb54hjx3y3ldhs42dadpm6fx5"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan #~'(("pnpm" "lib/pnpm/pnpm")
                         ("dist" "lib/pnpm/dist"))
      #:patchelf-plan #~'(("lib/pnpm/pnpm"))
      #:wrap? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'chdir-up
            (lambda _ (chdir "..")))
          (add-after 'install 'symlink-bin
            (lambda _
              (mkdir-p (string-append #$output "/bin"))
              (symlink (string-append #$output "/lib/pnpm/pnpm")
                       (string-append #$output "/bin/pnpm")))))))
    (inputs `(("glibc" ,glibc)
              ("gcc:lib" ,gcc "lib")))
    (supported-systems '("x86_64-linux"))
    (home-page "https://pnpm.io")
    (synopsis "Fast, disk space efficient package manager for Node.js")
    (description "pnpm is a fast, disk space efficient package manager for
Node.js.  It keeps all package files in a single content-addressable store and
hard links them into projects, saving disk space and speeding up installation.
This package provides the official prebuilt binary.")
    (license license:expat)
    (properties `((upstream-name . "pnpm")))))


;; Sunshine (GPL-3.0-only, LizardByte/Sunshine) is a self-hosted game stream
;; host for Moonlight.  Two prebuilt Linux shapes were evaluated for
;; v2026.906.222525, and only the AppImage is usable here:
;;
;; - The "sunshine.pkg.tar.gz" asset is just the Arch PKGBUILD recipe
;;   (3.5 KiB), not a binary.  Its sibling binary
;;   (sunshine-<ver>-1-x86_64.pkg.tar.zst) hardcodes SUNSHINE_ASSETS_DIR to
;;   /usr/share/sunshine (cmake/compile_definitions/unix.cmake prepends
;;   CMAKE_INSTALL_PREFIX) and needs Qt_6.11 symbols (readelf -V), newer
;;   than Guix's qtbase 6.9.2.
;; - The AppImage bundles its own Qt/ffmpeg/curl stack (108 .so) and its
;;   binary references assets as CWD-relative "./usr/share/sunshine", which
;;   is why upstream AppRun does `cd "$HERE"`.  Only stock system libraries
;;   stay external; the inputs below additionally cover transitive NEEDEDs
;;   of the bundled libs plus the dlopen()ed avahi-client, x265 and EGL/GL.
;;
;; The install preserves the AppRun layout verbatim under lib/sunshine and
;; bin/sunshine is a thin shell wrapper that only cds there before execing
;; (deliberately no wrap-program/LD_LIBRARY_PATH: the binary re-execs
;; /proc/self/exe on in-app restart, which would bypass wrapper-set env but
;; keeps the baked RPATH).  udev rules are copied to lib/udev/rules.d so the
;; sunshine-service-type picks them up; modules-load.d and the systemd user
;; unit ship in the payload for reference, Guix uses kernel-module-loader
;; and the home shepherd service instead.
;; 已迁移到 binary-build-system：解包/install/patchelf 走参数，thin wrapper、
;; udev 与 desktop 保留自定义 phase。
(define-public sunshine-bin
  (package
    (name "sunshine-bin")
    (version "2026.914.233613")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/LizardByte/Sunshine/releases/download/v"
             version "/Sunshine_" version "_x86_64.AppImage"))
       (sha256
        (base32 "0ik841a9rhq43zp3v71adbcs9jd8q2sk3wag27d8rkrvhmx2k03g"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'appimage-7z
      #:install-plan
      #~'(("usr" "lib/sunshine/usr")
          ("usr/share/applications/" "share/applications/")
          ("usr/share/icons/" "share/icons/"))
      ;; lib-dir 必须是旧 RPATH 首项的 usr/lib，故 app-dir 取嵌套路径。
      #:app-dir "sunshine/usr/lib"
      #:patchelf-plan
      #~'(("lib/sunshine"
           "glibc" "gcc:lib" "mesa" "libglvnd" "libdrm" "wayland"
           "libx11" "libxcb" "libice" "libsm" "pipewire"
           "fontconfig-minimal" "freetype" "harfbuzz" "zlib" "avahi"
           "x265" "e2fsprogs" "gmp" "libgpg-error"))
      #:modules '((jeans build binary)
                  (guix build utils)
                  (ice-9 ftw)
                  (ice-9 format))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'patchelf 'make-executable
            (lambda _
              (let ((root (string-append #$output "/lib/sunshine")))
                (chmod (string-append root "/usr/bin/sunshine") #o555)
                ;; The payload ships versioned .so symlinks; only chmod real
                ;; files, never follow (possibly dangling) links.
                (for-each (lambda (f)
                            (when (eq? 'regular (stat:type (lstat f)))
                              (chmod f #o555)))
                          (find-files root ".*\\.so.*")))))
          (add-after 'make-executable 'build-wrapper
            (lambda _
              ;; Mirror AppRun's contract: assets resolve as
              ;; "./usr/share/sunshine" against the working directory.
              (let* ((bin (string-append #$output "/bin"))
                     (root (string-append #$output "/lib/sunshine"))
                     (wrapper (string-append bin "/sunshine")))
                (mkdir-p bin)
                (call-with-output-file wrapper
                  (lambda (port)
                    (format port "#!~a/bin/bash~%" #$bash-minimal)
                    (format port "set -e~%")
                    (format port "ROOT=\"~a\"~%" root)
                    (format port "cd \"$ROOT\" || exit 1~%")
                    (format port (string-append
                                     "exec -a sunshine "
                                     "\"$ROOT/usr/bin/sunshine\" \"$@\""
                                     "~%"))))
                (chmod wrapper #o755))))
          (add-after 'build-wrapper 'install-udev-rules
            (lambda _
              (install-file
               (string-append #$output "/lib/sunshine/usr/share/sunshine/"
                              "udev/rules.d/60-sunshine.rules")
               (string-append #$output "/lib/udev/rules.d"))))
          (add-after 'install-udev-rules 'fix-desktop-entry
            (lambda _
              (substitute* (string-append #$output "/share/applications/"
                                          "dev.lizardbyte.app.Sunshine.desktop")
                (("^Exec=sunshine$")
                 (string-append "Exec=" #$output "/bin/sunshine"))))))))
    (native-inputs (list p7zip))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("mesa" ,mesa)
       ("libglvnd" ,libglvnd)
       ("libdrm" ,libdrm)
       ("wayland" ,wayland)
       ("libx11" ,libx11)
       ("libxcb" ,libxcb)
       ("libice" ,libice)
       ("libsm" ,libsm)
       ("pipewire" ,pipewire)
       ("fontconfig-minimal" ,fontconfig)
       ("freetype" ,freetype)
       ("harfbuzz" ,harfbuzz)
       ("zlib" ,zlib)
       ("avahi" ,avahi)
       ("x265" ,x265)
       ("e2fsprogs" ,e2fsprogs)
       ("gmp" ,gmp)
       ("libgpg-error" ,libgpg-error)))
    ;; Asset filenames are Sunshine_<version>_<arch>.AppImage; upstream-name
    ;; is the filename prefix before the version (case-sensitive).
    (properties `((upstream-name . "Sunshine")))
    (home-page "https://app.lizardbyte.dev/Sunshine")
    (synopsis "Self-hosted game stream host for Moonlight")
    (description "Sunshine is a self-hosted game stream host for Moonlight.
It streams the desktop and games to local devices with low latency, using
hardware encoding (NVENC, AMF, Quick Sync, VA-API, VideoToolbox) where
available.  Configuration happens through a local web UI; clients pair with
a PIN.  This package provides the prebuilt AppImage release.")
    (license license:gpl3)
    (supported-systems '("x86_64-linux"))))

;; EasyTier 的 Linux release zip 里有 4 个静态链接（musl）可执行文件：
;; easytier-core（守护进程）、easytier-cli（管理 CLI）、easytier-web 与
;; easytier-web-embed（Web 控制器）。全部没有 .so、没有 interpreter 段，
;; patchelf 与 wrapper 都不参与。包名带 -bin 只因为分发的是上游预编译产物
;; （上游是 LGPL-3.0 开源项目，本通道未从源码构建）。easytier-core 不含
;; 遥测，也没有自带更新器，版本由 auto-update CI 推进。
;;
;; 系统服务见 (jeans services networking) 的 easytier-service-type：一个
;; easytier-core 进程只承载一个网络实例，多实例由多条 shepherd 服务各自拉起。
(define-public easytier-bin
  (package
    (name "easytier-bin")
    (version "2.6.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/EasyTier/EasyTier/releases/download/v"
             version "/easytier-linux-x86_64-v" version ".zip"))
       (sha256
        (base32 "1mnz15y3bd3v8knmz89gs3jpgpbc8bhifzg4dyk8yrdsxpm5kdk1"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'zip
      #:install-plan
      ;; gnu unpack 会自动进入 zip 里唯一的顶层目录。
      #~'(("easytier-core" "bin/easytier-core")
          ("easytier-cli" "bin/easytier-cli")
          ("easytier-web" "bin/easytier-web")
          ("easytier-web-embed" "bin/easytier-web-embed"))
      #:patchelf? #f
      #:wrap? #f))
    ;; 'zip 走 gnu 的 unpack，构建环境里要自带 unzip。
    (native-inputs (list unzip))
    ;; 资产名是 easytier-linux-x86_64-v<version>.zip。upstream-name 取版本号
    ;; 之前的平台前缀，refresh 命中 downloads/v<ver>/<name>.*.<ext> 分支，
    ;; 把 tag 与资产名里的版本号一起替换。
    (properties `((upstream-name . "easytier-linux-x86_64")))
    (supported-systems '("x86_64-linux"))
    (home-page "https://github.com/EasyTier/EasyTier")
    (synopsis "Decentralized mesh VPN with a P2P virtual network")
    (description
     "EasyTier builds a virtual network between peers that are all equal: no
central server is required, NAT traversal and relay nodes are used to connect
them, and nodes can share subnet routes, exit-node traffic, WireGuard portals
and SOCKS5 access.  This package provides upstream's prebuilt
@command{easytier-core} daemon, @command{easytier-cli} management CLI, and the
@command{easytier-web} console for x86_64-linux.  Creating the TUN device needs
root (or CAP_NET_ADMIN); to run a network at boot, use
@code{easytier-service-type} from @code{(jeans services networking)}.")
    (license license:lgpl3)))

;; EasyTier 的 GUI 是 Tauri 2 应用，.deb 只带一个动态链接的 easytier-gui
;; （NEEDED: gtk3 / gdk-pixbuf / cairo / webkit2gtk-4.1 / javascriptcoregtk-4.1
;; / soup3 / glib），前端资源内嵌在二进制里，没有 lib/<identifier> 资源树，
;; 也没有 sidecar——easytier 核心以库的形式编进同一个 ELF，因此不依赖
;; easytier-bin。上游 tauri.conf.json 里 createUpdaterArtifacts=false 且没有
;; tauri-plugin-updater，不存在应用内更新器；也没有遥测。
;;
;; 两处发行版假设要照 Guix 改：
;; - WebKitGTK 的 TLS 经 GIO 模块加载 glib-networking，GTK 设置 schema 在
;;   gtk+ 的 share/ 下，字体配置由 fontconfig 提供；三者都靠 wrapper 注入
;;   （同 openidea-bin / rayburst-bin 的 Tauri 套餐）。
;; - 启动时 check_sudo() 发现 uid != 0 会用 `pkexec --disable-internal-agent`
;;   重新拉起自己并退出原进程，所以 GUI 实际以 root 运行；Guixt System 需要
;;   polkit 服务与一个认证 agent（GNOME/KDE 自带，niri 这类要另起
;;   polkit-gnome），否则会停在认证失败。pkexec 经 /run/privileged/bin 提供，
;;   不走 store。以 root 直接启动（sudo -E easytier-gui）可绕开这一层。
(define-public easytier-gui-bin
  (package
    (name "easytier-gui-bin")
    (version "2.6.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/EasyTier/EasyTier/releases/download/v"
             version "/easytier-gui_" version "_amd64.deb"))
       (sha256
        (base32 "1rfy68vb87nxzy7d414kai5mkil7yaxidig9rkhx9nqa89l6m48d"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'deb
      #:install-plan
      #~'(("usr/bin/easytier-gui" "bin/easytier-gui")
          ("usr/share/applications/easytier-gui.desktop"
           "share/applications/easytier-gui.desktop")
          ("usr/share/icons/hicolor" "share/icons/hicolor"))
      #:patchelf-plan
      #~'(("bin/easytier-gui"
           "cairo" "dbus" "fontconfig-minimal" "gcc:lib" "gdk-pixbuf"
           "glib" "glibc" "gtk+" "libappindicator" "libsoup" "wayland"
           "webkitgtk-for-gtk3"))
      ;; 手写 wrapper 而不是 #:wrap-plan：GUI 在 uid!=0 时用 pkexec 重新拉起
      ;; 自己，而 pkexec 只保留 DISPLAY/XAUTHORITY/HOME，wrap-program 注入的
      ;; XDG_DATA_DIRS / GIO_EXTRA_MODULES / FONTCONFIG_FILE 提权后会丢失
      ;; （实测：CJK 字体退化成方块、GTK 主题回退到无 schema 的默认值）。这里
      ;; 由 wrapper 先提权，并把同一组变量经参数带过 pkexec；WAYLAND_DISPLAY
      ;; 故意不传，提权后统一走 X11/Xwayland（与上游只传 DISPLAY 的行为一致）。
      #:wrap? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'patchelf 'elevating-wrapper
            (lambda _
              (let* ((bin (string-append #$output "/bin"))
                     (program (string-append bin "/easytier-gui"))
                     (real (string-append bin "/.easytier-gui-real")))
                (rename-file program real)
                (call-with-output-file program
                  (lambda (port)
                    (display
                     (string-append
                      "#!" #$bash-minimal "/bin/bash\n"
                      "export XDG_DATA_DIRS=\""
                      #$(file-append gtk+ "/share")
                      "${XDG_DATA_DIRS:+:}$XDG_DATA_DIRS\"\n"
                      "export GIO_EXTRA_MODULES=\""
                      #$(file-append glib-networking "/lib/gio/modules")
                      "${GIO_EXTRA_MODULES:+:}$GIO_EXTRA_MODULES\"\n"
                      "export FONTCONFIG_FILE=\""
                      #$(file-append fontconfig "/etc/fonts/fonts.conf")
                      "\"\n"
                      "if [ \"${UID:-0}\" -ne 0 ]; then\n"
                      "  if ! command -v pkexec >/dev/null 2>&1; then\n"
                      "    echo 'easytier-gui: pkexec not found;"
                      " run it as root, e.g. sudo easytier-gui' >&2\n"
                      "    exit 1\n"
                      "  fi\n"
                      "  self=\"$0\"\n"
                      "  case \"$self\" in\n"
                      "    /*) ;;\n"
                      "    *) self=\"$(cd \"$(dirname \"$self\")\""
                      " && pwd)/$(basename \"$self\")\" ;;\n"
                      "  esac\n"
                      "  environment=()\n"
                      "  for variable in HOME DISPLAY XAUTHORITY"
                      " XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS XDG_DATA_DIRS"
                      " GIO_EXTRA_MODULES FONTCONFIG_FILE; do\n"
                      "    value=\"${!variable-}\"\n"
                      "    if [ -n \"$value\" ]; then"
                      " environment+=(\"$variable=$value\"); fi\n"
                      "  done\n"
                      "  exec pkexec --disable-internal-agent \"$self\""
                      " --easytier-gui-elevated \"${environment[@]}\""
                      " -- \"$@\"\n"
                      "fi\n"
                      "if [ \"${1-}\" = '--easytier-gui-elevated' ]; then\n"
                      "  shift\n"
                      "  while [ \"$#\" -gt 0 ] && [ \"$1\" != '--' ]; do\n"
                      "    export \"$1\"\n"
                      "    shift\n"
                      "  done\n"
                      "  [ \"$#\" -gt 0 ] && shift\n"
                      "fi\n"
                      "exec -a \"$0\" \"" #$output "/bin/.easytier-gui-real\" \"$@\"\n")
                     port)))
                (chmod program #o755)))))
      #:desktop-files
      #~'(("share/applications/easytier-gui.desktop"))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("cairo" ,cairo)
       ("dbus" ,dbus)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("glib-networking" ,glib-networking)
       ("glibc" ,glibc)
       ("gtk+" ,gtk+)
       ("libappindicator" ,libappindicator)
       ("libsoup" ,libsoup)
       ("wayland" ,wayland)
       ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)))
    (properties `((upstream-name . "easytier-gui")))
    (supported-systems '("x86_64-linux"))
    (home-page "https://github.com/EasyTier/EasyTier")
    (synopsis "Graphical frontend for the EasyTier mesh VPN")
    (description
     "EasyTier GUI is the Tauri desktop frontend for EasyTier: it creates and
edits virtual-network configurations, starts and stops network instances, and
shows peers, routes and connection state without using the command line.  The
daemon is built into the application.  This package provides upstream's
prebuilt Linux release, which runs as root (it re-launches itself through
@command{pkexec}, so a Polkit authentication agent is needed on desktop
sessions that do not provide one).")
    (license license:lgpl3)))

;;; disktree is a Rust + GPUI (Zed's GPU UI framework) treemap for finding
;;; and removing what fills a disk.  Upstream builds from source only: there
;;; is no source package here because its workspace pins rust-version 1.97
;;; (rust-toolchain.toml and CI agree) while Guix ships rust 1.93, and the
;;; dependency chain (gpui-pre 0.3.6 uses std::hint::cold_path, gpui-base
;;; uses AtomicUsize::try_update) needs 1.95-stabilised std APIs.  Bumping
;;; Guix's chain to 1.97 is a four-step bootstrap, out of scope for a
;;; package.  The release tarball is therefore packaged as -bin.
;;;
;;; ELF linkage: the entry point NEEDs libxcb, libxkbcommon,
;;; libxkbcommon-x11, libgcc_s, libm and libc.  GPUI's Wayland backend and
;;; wgpu's Vulkan backend dlopen their libraries by bare soname
;;; (libwayland-client.so.0, libwayland-egl.so.1, libEGL.so.1,
;;; libvulkan.so.1), so those packages go on RPATH rather than being
;;; translated into NEEDED entries.  A working Vulkan device (or mesa's
;;; lavapipe software ICD) is a runtime concern of the host.
;;;
;;; The binary resolves its UI font through fontdb 0.23, which parses the
;;; fontconfig configuration and only falls back to /usr/share/fonts when
;;; that fails.  Guix has no /etc/fonts/fonts.conf -- the configuration ships
;;; in the fontconfig package and reaches applications through
;;; FONTCONFIG_FILE -- so without the wrapper below the font database comes
;;; up empty and the app panics with "failed to resolve font".  The wrapper
;;; keeps a caller-provided FONTCONFIG_FILE and only supplies the default.
(define-public disktree-bin
  (package
    (name "disktree-bin")
    (version "0.11.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/tobi/disktree/releases/download/v"
             version "/disktree-" version "-x86_64-linux.tar.gz"))
       (sha256
        (base32 "1ch5ripq5xzhrm624bgd7b0i97qdq2zssbnmj294z2rw52iayxby"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:install-plan
      #~'(("disktree" "libexec/disktree/disktree")
          ("disktree.svg"
           "share/icons/hicolor/scalable/apps/disktree.svg")
          ;; The release ships the .desktop template, not a rendered entry.
          ;; The desktop-files phase only rewrites Exec= inside [Desktop Entry],
          ;; so the @BINDIR@ in the [Desktop Action disk] group is substituted
          ;; by the phase below (patch-dot-desktop-files warns otherwise).
          ("disktree.desktop.in" "share/applications/disktree.desktop")
          ("README.md" "share/doc/disktree-bin/README.md"))
      #:patchelf-plan
      #~'(("libexec/disktree/disktree"))
      #:desktop-files
      #~'(("share/applications/disktree.desktop"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'patchelf 'wrap-fontconfig
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin/disktree"))
                     (real (string-append out "/libexec/disktree/disktree")))
                (mkdir-p (dirname bin))
                (call-with-output-file bin
                  (lambda (port)
                    (format port "#!~a/bin/bash~%" #$bash-minimal)
                    (format port
                            (string-append
                             "export FONTCONFIG_FILE="
                             "\"${FONTCONFIG_FILE:-~a/etc/fonts/fonts.conf}\"~%")
                            #$(this-package-input "fontconfig-minimal"))
                    (format port "exec ~a \"$@\"~%" real)))
                (chmod bin #o755))))
          (add-after 'install 'substitute-desktop-template
            (lambda _
              (substitute* (string-append #$output
                                          "/share/applications/disktree.desktop")
                (("@BINDIR@") (string-append #$output "/bin"))
                (("@VERSION@") #$version)))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("fontconfig-minimal" ,fontconfig)
       ("libxcb" ,libxcb)
       ("libxkbcommon" ,libxkbcommon)
       ("wayland" ,wayland)
       ("mesa" ,mesa)
       ("vulkan-loader" ,vulkan-loader)))
    (home-page "https://github.com/tobi/disktree")
    (synopsis "Treemap for finding and removing what fills your disk")
    (description
     "disktree renders the contents of a volume as a treemap sized by bytes,
so the directories that actually occupy space are visible at a glance.  Entries
can be marked for removal and deleted in one pass, from the largest downward,
instead of walking the tree a directory at a time.  It is written in Rust with
GPUI and follows the visual language of Omarchy.  This package provides the
prebuilt release binary.")
    (properties `((upstream-name . "disktree")))
    (license license:expat)))

;;; 自 panther 频道迁入：官方 release tarball + 三壳补全。
(define-public gh
  (package
    (name "gh")
    (version "2.106.1")
    (source
     (origin
       (method url-fetch)
       ;; source is not thunked: %current-system is read when the module
       ;; loads, so a later --system= would still fetch this tarball.
       (uri (string-append "https://github.com/cli/cli/releases/download/v"
                           version "/gh_" version "_linux_amd64.tar.gz"))
       (sha256
        (base32 "0v96alcr93q1j9ka53dkh6kb0n19b7flisi9nz7jv23c02kv3fhv"))))
    (build-system copy-build-system)
    (arguments
     '(#:install-plan
       '(("bin/gh" "bin/")
         ("share/man" "share/"))
       #:phases
       (modify-phases %standard-phases
         (add-after 'install 'generate-completions
           (lambda* (#:key outputs #:allow-other-keys)
             (let* ((out (assoc-ref outputs "out"))
                    (bash-comp (string-append out "/etc/bash_completion.d"))
                    (zsh-comp (string-append out "/share/zsh/site-functions"))
                    (fish-comp (string-append out "/share/fish/vendor_completions.d"))
                    (gh (string-append out "/bin/gh")))
               (mkdir-p bash-comp)
               (mkdir-p zsh-comp)
               (mkdir-p fish-comp)
               ;; Generate shell completions
               (with-output-to-file (string-append bash-comp "/gh")
                 (lambda () (invoke gh "completion" "-s" "bash")))
               (with-output-to-file (string-append zsh-comp "/_gh")
                 (lambda () (invoke gh "completion" "-s" "zsh")))
               (with-output-to-file (string-append fish-comp "/gh.fish")
                 (lambda () (invoke gh "completion" "-s" "fish")))
               #t))))))
    (properties `((upstream-name . "gh")))
    (supported-systems '("x86_64-linux"))
    (home-page "https://cli.github.com")
    (synopsis "GitHub command-line tool")
    (description
     "gh is GitHub on the command line.  It brings pull requests, issues, and
other GitHub concepts to the terminal next to where you are already working
with git and your code.")
    (license license:expat)))

;;; Zellij: terminal workspace / terminal multiplexer, built from the
;;; v0.44.3 tag, ported from GNU Guix PR 6878
;;; <https://codeberg.org/guix/guix/pulls/6878>.  Upstream's "vendored_curl"
;;; default feature would compile the bundled curl and OpenSSL sources; the
;;; snippet strips it so isahc links Guix's libcurl, and the build phase
;;; points openssl-sys/curl-sys at the system libraries.  Release builds
;;; embed the prebuilt default plugins from zellij-utils/assets/plugins/, so
;;; no wasm32 target is needed.
(define-public zellij
  (package
    (name "zellij")
    (version "0.46.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/zellij-org/zellij")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "13rwj3xvi0a2kiw03wirbspyh3lw671266h0mmja4qq33sizgcdh"))
       (modules '((guix build utils)))
       (snippet '(begin
                   ;; Remove vendored features from all Cargo.toml files
                   (for-each (lambda (file)
                               (substitute* file
                                 ;; Remove "vendored" features
                                 (("features = \\[([^]]*?)\"vendored\"([^]]*?)\\]"
                                   all before after)
                                  (string-append "features = [" before after
                                                 "]"))
                                 (("features = \\[\"vendored\"\\]")
                                  "features = []")
                                 ;; Remove "vendored_curl" from default features
                                 (("\"vendored_curl\"[,]?")
                                  "")
                                 ;; Remove trailing comma if present after removal
                                 (("\\[,")
                                  "[")
                                 ((",\\]")
                                  "]")))
                             (find-files "." "Cargo\\.toml$"))))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      #:tests? #f
      ;; The workspace's first member is a plugin crate with no binary
      ;; target, which would make has-executable-target? skip the install
      ;; phase; install the root package explicitly.
      #:cargo-install-paths ''(".")
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'build 'set-env
            (lambda _
              (setenv "OPENSSL_NO_VENDOR" "1")
              ;; Tell curl-sys to use system libcurl
              (setenv "CURL_SYS_NO_PKG_CONFIG" "0")
              (setenv "CURL_STATIC" "0"))))))
    (native-inputs (list pkg-config))
    (inputs (cons* libssh2 sqlite openssl curl
                   (cargo-inputs 'zellij #:module '(jeans packages rust-crates))))
    (properties `((release-tag-prefix . "^v")))
    (home-page "https://zellij.dev")
    (synopsis "Terminal workspace with batteries included")
    (description
     "This package provides a terminal workspace with batteries included.")
    (license license:expat)))

;;; zellij-bin: the same upstream release as the source package, shipped as
;;; upstream's musl static build (static-pie, no interpreter or RPATH), so it
;;; needs neither patchelf nor a wrapper.
(define-public zellij-bin
  (package
    (name "zellij-bin")
    (version "0.46.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/zellij-org/zellij/releases/download/v"
             version "/zellij-x86_64-unknown-linux-musl.tar.gz"))
       (sha256
        (base32 "193zn6hyr729bqqqgq78m8dgfzrzq8an9bnia4xhadn2aw9j2cqn"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan #~'(("zellij" "bin/"))
      #:patchelf? #f
      #:wrap? #f))
    (supported-systems '("x86_64-linux"))
    (properties `((upstream-name . "zellij")
                  (release-tag-prefix . "^v")))
    (home-page "https://zellij.dev")
    (synopsis "Terminal workspace with batteries included")
    (description
     "Zellij is a terminal workspace with batteries included.  This package
contains upstream's prebuilt static binary for x86_64-linux.")
    (license license:expat)))


;; PeaZip 的 Linux portable 构建是一棵可重定位目录树：peazip 与 pea 都按
;; 自身可执行文件所在位置定位 res/，所以整棵树原样装到 lib/peazip，再由
;; 手写 thin wrapper 启动。wrap-program 会把真实二进制改名成 .peazip-real，
;; 破坏这条自定位假设。
;;
;; bundle 只带 Lazarus 的 Qt6 绑定（libQt6Pas.so），不带 Qt 本体：qtbase、
;; libx11 与 gcc:lib 提供运行时库，QT_PLUGIN_PATH 暴露 Qt 的平台插件（bundle
;; 里没有 plugins/ 树）。res/portable 是上游的便携标记：存在时 PeaZip 把配置
;; 写在二进制旁边（store 只读），移除后改用 ~/.config/peazip。
;;
;; res/bin 是可选压缩后端。64 位动态后端与会话主程序一样 patchelf；ARC/PAQ
;; 后端（res/bin/arc、res/bin/lpaq、res/bin/paq）只有 32 位构建，在 Guix 的
;; 64 位 glibc 上无法运行，选中这些格式时会报错。7z、upx 与 SFX stub 是静态
;; 二进制，无需处理。
(define-public peazip-bin
  (package
    (name "peazip-bin")
    (version "11.5.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/peazip/PeaZip/releases/download/" version
             "/peazip_portable-" version ".LINUX.Qt6.x86_64.tar.gz"))
       (sha256
        (base32 "0iz9z1rgl59jm55xaknfkkd01vqpqz4g9hzs604n7j9zvc727bz7"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:app-dir "peazip"
      #:install-plan
      #~'(("peazip" "lib/peazip/")
          ("pea" "lib/peazip/")
          ("readme_Linux.txt" "lib/peazip/")
          ("libQt6Pas.so" "lib/peazip/")
          ("libQt6Pas.so.6" "lib/peazip/")
          ("libQt6Pas.so.6.2" "lib/peazip/")
          ("libQt6Pas.so.6.2.8" "lib/peazip/")
          ("res/" "lib/peazip/res/")
          ("res/share/icons/peazip.png"
           "share/icons/hicolor/256x256/apps/")
          ("res/share/icons/peazip_add.png"
           "share/icons/hicolor/256x256/apps/")
          ("res/share/icons/peazip_extract.png"
           "share/icons/hicolor/256x256/apps/"))
      #:patchelf-plan
      #~'(("lib/peazip/peazip")
          ("lib/peazip/pea")
          ("lib/peazip/libQt6Pas.so.6.2.8")
          ("lib/peazip/res/bin/7z/7zCon.linux.sfx")
          ("lib/peazip/res/bin/7z/7zalt")
          ("lib/peazip/res/bin/brotli/brotli")
          ("lib/peazip/res/bin/quad/bcm")
          ("lib/peazip/res/bin/zpaq/zpaq")
          ("lib/peazip/res/bin/zstd/zstd")
          ("lib/peazip/res/bin/7z/Codecs/Rar.so"))
      #:modules '((jeans build binary)
                  (guix build utils)
                  (ice-9 format))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'prepare-bundle
            (lambda _
              ;; 便携模式下配置会写到二进制旁边（store 只读）；删掉标记后
              ;; PeaZip 改用 ~/.config/peazip。
              (delete-file (string-append #$output "/lib/peazip/res/portable"))
              (let ((bin (string-append #$output "/bin/peazip"))
                    (real (string-append #$output "/lib/peazip/peazip")))
                (mkdir-p (dirname bin))
                (call-with-output-file bin
                  (lambda (port)
                    (format port "#!~a/bin/bash~%" #$bash-minimal)
                    (format port "export QT_PLUGIN_PATH=\"~a/lib/qt6/plugins\
${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}\"~%"
                            #$(this-package-input "qtbase"))
                    ;; argv[0] 与 /proc/self/exe 都指向真实二进制，
                    ;; PeaZip 据此找到同目录的 res/。
                    (format port "exec -a \"~a\" \"~a\" \"$@\"~%" real real)))
                (chmod bin #o755))))
          (add-after 'prepare-bundle 'install-desktop-entry
            (lambda _
              (let* ((apps (string-append #$output "/share/applications"))
                     (desktop (string-append apps "/peazip.desktop"))
                     (upstream (string-append
                                #$output
                                "/lib/peazip/res/share/batch/"
                                "freedesktop_integration/peazip.desktop")))
                (mkdir-p apps)
                (copy-file upstream desktop)
                ;; 主入口、四个 Action 与 TryExec 上游都是裸 "peazip"，
                ;; 一次替换全部（"Exec=peazip" 也命中 "TryExec=peazip"）。
                (substitute* desktop
                  (("Exec=peazip")
                   (string-append "Exec=" #$output "/bin/peazip")))))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("gcc:lib" ,gcc "lib")
       ("libx11" ,libx11)
       ("qtbase" ,qtbase)
       ("zlib" ,zlib)))
    (properties `((upstream-name . "peazip_portable")))
    (home-page "https://peazip.github.io/")
    (synopsis "Cross-platform archive manager")
    (description
     "PeaZip is an archive manager supporting over 200 archive formats,
including 7z, ZIP, RAR, TAR, Brotli, Zstandard and its own PEA format.  This
package provides the prebuilt Linux Qt6 portable bundle together with its
command-line front-end (@command{pea}).")
    (license license:lgpl3)))

;;; cargo-hua：huacnlee 的 Cargo fork（MIT OR Apache-2.0），把同一个仓库的
;;; 所有 worktree/clone 编进共享构建目录 ~/.cargo/targets，并按大小上限自己
;;; 回收；registry 与 git 依赖跨项目只编一次。上游仓库名是 cargo，包名里的
;;; cargo-hua 是描述性名字（别人的 fork，按 conventions-naming.md 不加 -se）。
;;;
;;; 从源码构建，不用 -bin：上游 release 走 all-static（内嵌 OpenSSL/curl/
;;; libgit2），本包用默认 features，按 Guix 惯例由 pkg-config 链系统库：
;;;   curl-sys 0.4.90+curl-8.21.0 ↔ curl 8.21.0
;;;   libgit2-sys 0.18.7+1.9.6     ↔ libgit2 1.9.7
;;;   libssh2-sys 0.3.4            ↔ libssh2 1.11.1
;;;   openssl-sys 0.9.117          ↔ openssl 3.5.9（configure 阶段设 OPENSSL_DIR）
;;;   libz-sys 1.1.29              ↔ zlib 1.3.1
;;;   libsqlite3-sys 0.38.1        ↔ sqlite-next 3.53.4（变量叫 sqlite-next，
;;;                                   包的 name 仍是 sqlite，lint 看的是后者）
;;; cargo-build-system 的 configure 阶段无条件设 LIBGIT2_SYS_USE_PKG_CONFIG /
;;; LIBSSH2_SYS_USE_PKG_CONFIG / LIBSQLITE3_SYS_USE_PKG_CONFIG，所以这几个系统库
;;; 必须在 inputs 里，pkg-config 在 native-inputs；缺了 build.rs 直接报 pkg-config
;;; 找不到。SQLite 不是测试依赖：这个 fork 把 cargo 的 global cache tracker 换
;;; 成了 SQLite（src/util/sqlite.rs、src/workspace/global_cache_tracker.rs），
;;; 它链进 cargo 主二进制。
;;;
;;; 只编工作区根包（--package cargo）：crates/* 其余成员（cargo-test-support、
;;; benches 的 criterion/varisat）只在测试与基准里用。上游整套 testsuite 关闭：
;;; 它要真工具链、git 和网络，单次构建跑不完（上游 CI 另有覆盖）；作为替代，
;;; install 后跑一次 --version。
;;;
;;; 不设 CARGO_FORK_RELEASE：version.rs 用 option_env! 读它，只有发布 CI 才注入；
;;; 不设时 cargo -V 显示 huacnlee/cargo（无版本号），self_update.rs 的后台自更新
;;; 也整个不编进去——store 里本来就不能原地升级。
;;;
;;; 依赖集由 guix import crate --lockfile 生成（481 个 registry crate，28 个
;;; 工作区成员已排除），再用 scripts/check-updates/merge_crate_inputs.py 合并，
;;; 不要手改 rust-crates.scm。
;;;
;;; 自动更新有意冻结（2026-11-26）：本包列在 config.json 的 refresh_exclude
;;; 与 skip_packages / stale_watch 三处（CI 的 refresh 从 2026-11-28 起默认
;;; 覆盖全通道，排除必须显式登记）。
;;; 原因就是上面那个 MSRV 差一个 stable——每个新 release 都得人工确认还能不能
;;; 用 1.98 编，自动升版本只会让构建闸门在无人看管时失败。人工升版本：改
;;; version + 重算 git hash、重跑 guix import crate --lockfile 与
;;; merge_crate_inputs.py、真构建一次。Guix 的 rust ≥ 1.99 后删掉上面两个
;;; phase，再从 config.json 的 refresh_exclude / skip_packages / stale_watch
;;; 三处移除。
(define-public cargo-hua
  (package
    (name "cargo-hua")
    (version "0.103.0-1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/huacnlee/cargo")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0mnljy0qnm265rmyrfy4m3ks79k34vjhvgvsh6262awdwxr9jwpw"))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:rust rust
      #:tests? #f
      #:install-source? #f
      ;; 工作区根就是 cargo 包本身；显式给安装路径，一是绕开
      ;; has-executable-target? 只看 packages[0] 的启发式，二是让
      ;; cargo install 针对根包而不是虚拟清单。
      #:cargo-install-paths ''(".")
      ;; 只编根包，不碰测试/基准成员。
      #:cargo-build-flags ''("--release" "--package" "cargo")
      #:phases
      #~(modify-phases %standard-phases
          ;; cargo master 用的是 Rust 1.99 才稳定的 std::fs::set_times（自由
          ;; 函数）与 rust-version = "1.99" 门禁，而 Guix 的 rust 是 1.98.1。
          ;; 这里是两处机械移植，语义不变：改用自 1.75 就稳定的
          ;; File::set_times（先以写模式打开文件）；MSRV 声明只是门禁，编译期
          ;; 不检查，整个工作区与 guix-vendor 的 Cargo.toml 一并降到 1.98。
          ;; Guix 的 rust 升到 1.99 后这段可删。
          (add-after 'unpack 'port-to-rust-1.98
            (lambda _
              (substitute* "crates/cargo-util/src/paths.rs"
                (("fs::set_times\\(path, times\\)")
                 (string-append
                  "fs::OpenOptions::new().write(true).open(path)"
                  "        .and_then(|file| file.set_times(times))")))
              (substitute* "src/sources/registry/mod.rs"
                (((string-append
                   "fs::set_times\\(&path, fs::FileTimes::new\\(\\)"
                   "\\.set_modified\\(mtime\\.into\\(\\)\\)\\)"))
                 (string-append
                  "OpenOptions::new().write(true).open(&path)"
                  "            .and_then(|file| file.set_times("
                  "fs::FileTimes::new().set_modified(mtime.into())))")))))
          (add-after 'configure 'relax-rust-version
            (lambda _
              (for-each (lambda (file)
                          (substitute* file
                            (("rust-version = \"1\\.99\"")
                             "rust-version = \"1.98\"")))
                        (find-files "." "Cargo\\.toml$"))))
          (add-after 'install 'smoke-test
            (lambda* (#:key outputs #:allow-other-keys)
              (invoke (string-append (assoc-ref outputs "out")
                                     "/bin/cargo")
                      "--version"))))))
    (native-inputs (list pkg-config))
    (inputs
     (cons* curl libgit2 libssh2 openssl sqlite-next zlib
            (cargo-inputs 'cargo-hua
                          #:module '(jeans packages rust-crates))))
    (properties `((upstream-name . "cargo")))
    (home-page "https://huacnlee.github.io/cargo/")
    (synopsis "Cargo fork with one shared, self-limiting build directory")
    (description
     "A Cargo fork for machines full of git worktrees and AI agents: every
worktree and clone of a repository builds into one shared directory,
@file{~/.cargo/targets}, which collects itself back under a size limit, and
registry and git dependencies build once for all projects.  @file{./target}
and @file{~/.cargo/targets} are fixed, so @option{--target-dir},
@env{CARGO_TARGET_DIR} and @option{build.build-dir} are ignored with a
warning.  It runs the @command{rustc} and @command{git} found on @env{PATH}.
Guix's @code{rust} keeps the stock @command{cargo} in a separate @code{cargo}
output; this package takes its place and supplies no compiler of its own.")
    (license (list license:expat license:asl2.0))))

;;; logisim-evolution-bin：上游 jpackage 预编译包（.deb），非源码构建。
;;;
;;; 上游是 jpackage app-image，不是普通 FHS 安装：bin/logisim-evolution 只是
;;; 17 KB 的 C launcher，用 /proc/self/exe 定位 app 根目录，读
;;; lib/app/<name>.cfg、dlopen lib/libapplauncher.so，再用 lib/runtime 这个
;;; jlink 运行时起 JVM。app 本体只有 lib/app 下的 all.jar；下面 Wayland 一段
;;; 说明为什么本包不用这套 launcher。
;;;
;;; Wayland：自带 runtime 是 JDK 26 的 jlink 产出（jar 的 class 版本 65 =
;;; Java 21），mainline OpenJDK 到 26 仍然只有 X11 AWT toolkit，在 Wayland
;;; 会话里必走 XWayland。原生 Wayland 的 AWT toolkit（WLToolkit）目前只在
;;; JetBrains Runtime 里（Guix 的 jbr25 包，包名 jbr）；所以整套替换掉自带
;;; runtime，用 jbr25 起 jar：Wayland 会话传 -Dawt.toolkit.name=WLToolkit（libawt_wlawt.so
;;; 直接走 libwayland，实测窗口 PID 就是 java 进程），X11 会话传 XToolkit
;;; 兜底。LOGISIM_AWT_TOOLKIT=XToolkit（或 WLToolkit）可强制指定。注意
;;; niri + fcitx5 下 WLToolkit 的 text-input-v3 有已知问题（JBR-9767），输入法
;;; 异常时用 LOGISIM_AWT_TOOLKIT=XToolkit 退回 XWayland。
;;;
;;; 窗口装饰：niri 应答 xdg-decoration 的 server 模式，WLToolkit 于是默认选
;;; ServerSideFrameDecoration（客户端不画标题栏）；logisim 在这种组合下首帧
;;; 只画出元件树和画布，菜单栏、工具栏、标签栏一片留白，要等指针扫过才补
;;; 画（jbr 25.0.4.1b635.79 实测；同类 niri 装饰问题见 JBR-10124）。强制客户
;;; 端装饰 -Dsun.awt.wl.WindowDecorationStyle=gtk 后首帧即完整，GTK3 不可用
;;; 时 WLToolkit 自己退回纯 Java 标题栏。LOGISIM_WL_DECORATION 可改回
;;; server（复现上述留白）或其他取值，想要无标题栏的窗口仍用 XToolkit。JDK
;;; 把 _JAVA_OPTIONS 排在命令行之后解析，所以 wrapper 把选择追加到
;;; _JAVA_OPTIONS 末尾，才能压过会话层面的同名属性。jbr 的
;;; libawt_wlawt.so NEEDED libwayland-client/libwayland-cursor/
;;; libxkbcommon，Guix 的 jbr25 已在 RUNPATH 里带上，不用再进 inputs。
;;;
;;; 不再装上游 bin/logisim-evolution 与 lib/runtime：前者是自定位的 jpackage
;;; C launcher，只服务于自带 runtime；app 本体只有 lib/app 下的 all.jar。
;;;
;;; 字体是包装的重点：libfontmanager 的 NEEDED 里没有 libfontconfig（它经
;;; Java 侧的 Fc* 调用按 soname 加载），漏掉就 "Fontconfig head is null,
;;; check your fonts or fonts configuration" 崩在 FlatLaf 取字体阶段——
;;; 所以 fontconfig 进 inputs 拿 RPATH，wrapper 再用 ${VAR:-} 语义设
;;; FONTCONFIG_FILE（Guix System 上 /etc/fonts 不一定存在；用户
;;; ~/.config/fontconfig 仍由 fontconfig 追加加载，不丢用户 alias）。
;;;
;;; .deb 的 postinst 用 xdg-desktop-menu / xdg-mime 注册菜单与 MIME 类型；
;;; Guix 下按 FHS 位置安装（share/applications、share/mime/packages、
;;; share/icons/hicolor），desktop 文件里的 /opt/... 由 #:desktop-files 重写。
;;;
;;; 上游无遥测端点、无应用内更新器（jpackage 只负责起 JVM），两个 opt-out
;;; 默认值即全貌，无需例外。
(define-public logisim-evolution-bin
  (package
    (name "logisim-evolution-bin")
    (version "5.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/logisim-evolution/logisim-evolution"
             "/releases/download/v" version
             "/logisim-evolution_" version "_amd64.deb"))
       (sha256
        (base32 "0w6fsf1mzsb1barhjphxs7rpwbbvhb8bq8xjy4ss1rbrlf6v4kqa"))))
    (build-system binary-build-system)
    (supported-systems '("x86_64-linux"))
    (arguments
     (list
      #:unpack-method 'deb-zst
      #:app-dir "logisim-evolution"
      ;; 只装 lib/app（all.jar + cfg）与 desktop/图标，没有 ELF 需要 patchelf。
      #:patchelf? #f
      #:wrap? #f
      #:install-plan
      #~'(("opt/logisim-evolution/lib/app" "lib/logisim-evolution/lib/app")
          ("opt/logisim-evolution/lib/logisim-evolution-logisim-evolution.desktop"
           "share/applications/logisim-evolution.desktop")
          ("opt/logisim-evolution/lib/logisim-evolution.png"
           "share/icons/hicolor/128x128/apps/logisim-evolution.png")
          ("opt/logisim-evolution/lib/application-x-logisim-circuit.png"
           "share/icons/hicolor/128x128/mimetypes/application-x-logisim-circuit.png")
          ("opt/logisim-evolution/lib/logisim-evolution-logisim-evolution-MimeInfo.xml"
           "share/mime/packages/logisim-evolution.xml"))
      #:desktop-files
      #~'(("share/applications/logisim-evolution.desktop"
          "bin/logisim-evolution"
          "share/icons/hicolor/128x128/apps/logisim-evolution.png"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda _
              (let ((bin (string-append #$output "/bin"))
                    (jar (string-append
                          #$output "/lib/logisim-evolution/lib/app/logisim-evolution-"
                          #$version "-all.jar"))
                    (bash #$(file-append (this-package-input "bash-minimal")
                                         "/bin/bash"))
                    (java #$(file-append (this-package-input "jbr") "/bin/java"))
                    (fonts #$(this-package-input "fontconfig-minimal")))
                (mkdir-p bin)
                (call-with-output-file (string-append bin "/logisim-evolution")
                  (lambda (port)
                    (format port
                            (string-append
                             "#!~a~%"
                             "export FONTCONFIG_FILE=~a~%"
                             "case \"${LOGISIM_AWT_TOOLKIT:-}\" in~%"
                             "  WLToolkit|wayland) "
                             "TOOLKIT=-Dawt.toolkit.name=WLToolkit ;;~%"
                             "  XToolkit|x11) "
                             "TOOLKIT=-Dawt.toolkit.name=XToolkit ;;~%"
                             "  *)~%"
                             "    if [ \"${XDG_SESSION_TYPE:-}\" = wayland ] || "
                             "[ -n \"${WAYLAND_DISPLAY:-}\" ]; then~%"
                             "      TOOLKIT=-Dawt.toolkit.name=WLToolkit~%"
                             "    else~%"
                             "      TOOLKIT=-Dawt.toolkit.name=XToolkit~%"
                             "    fi ;;~%"
                             "esac~%"
                             ;; 见上：niri 的 server 装饰让 Swing 首帧漏画。
                             "if [ \"$TOOLKIT\" = -Dawt.toolkit.name=WLToolkit ]; then~%"
                             "  TOOLKIT=\"$TOOLKIT "
                             "-Dsun.awt.wl.WindowDecorationStyle="
                             "${LOGISIM_WL_DECORATION:-gtk}\"~%"
                             "fi~%"
                             ;; _JAVA_OPTIONS 在命令行之后生效，必须把选择
                             ;; 追加到它末尾才能压过会话层面的同名属性。
                             "if [ -n \"${_JAVA_OPTIONS:-}\" ]; then~%"
                             "  export _JAVA_OPTIONS=\"$_JAVA_OPTIONS $TOOLKIT\"~%"
                             "else~%"
                             "  export _JAVA_OPTIONS=\"$TOOLKIT\"~%"
                             "fi~%"
                             "exec ~a -Djpackage.app-version=~a "
                             "--enable-native-access=ALL-UNNAMED "
                             "-cp ~a com.cburch.logisim.Main \"$@\"~%")
                            bash
                            (string-append "\"${FONTCONFIG_FILE:-"
                                           fonts "/etc/fonts/fonts.conf}\"")
                            java #$version jar)))
                (chmod (string-append bin "/logisim-evolution") #o555)))))))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("fontconfig-minimal" ,fontconfig)
              ("jbr" ,jbr25)))
    ;; 资产名 logisim-evolution_5.1.0_amd64.deb：文件名前缀（version 之前）
    ;; 就是 upstream-name。
    (properties `((upstream-name . "logisim-evolution")))
    (home-page "https://github.com/logisim-evolution/logisim-evolution")
    (synopsis "Digital logic design tool and simulator")
    (description "Logisim-evolution is an educational tool for designing and
simulating digital logic circuits.  Circuits are built from a palette of gates,
flip-flops and input/output pins, run inside the simulator to watch signal
propagation, and can be exported and analysed.  It targets courses on computer
organization, but its VHDL/Verilog and board layouts make it usable for larger
designs.  This package installs the upstream prebuilt bundle and runs it on the
JetBrains Runtime, which uses the native Wayland toolkit in Wayland sessions
instead of XWayland.")
    (license license:gpl3)))
