;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

 (define-module (jeans packages hardware)
   #:use-module ((guix licenses) #:prefix license:)
   #:use-module (gnu packages base)
   #:use-module ((gnu packages base) #:prefix base-pkg:)
   #:use-module (gnu packages autotools)
   #:use-module (gnu packages backup)
   #:use-module (gnu packages bash)
   #:use-module (gnu packages bootstrap)
   #:use-module (gnu packages compression)
   #:use-module (gnu packages crypto)
   #:use-module (gnu packages cryptsetup)
   #:use-module (gnu packages curl)
   #:use-module (gnu packages textutils)
   #:use-module (gnu packages elf)
   #:use-module ((gnu packages freedesktop)
                 #:select ((fprintd . fprintd/upstream)
                           (libfprint . libfprint/upstream)))
   #:use-module (gnu packages gawk)
   #:use-module (gnu packages gcc)
   #:use-module (gnu packages glib)
   #:use-module (gnu packages gnupg)
   #:use-module (gnu packages gnome)
   #:use-module (gnu packages golang-build)
   #:use-module (gnu packages golang-crypto)
   #:use-module (gnu packages golang-web)
   #:use-module (gnu packages golang-xyz)
   #:use-module (gnu packages gtk)
   #:use-module (gnu packages hardware)
   #:use-module (gnu packages icu4c)
   #:use-module (gnu packages instrumentation)
   #:use-module (gnu packages jose)
   #:use-module (gnu packages kerberos)
   #:use-module (gnu packages linux)
   #:use-module (gnu packages man)
   #:use-module ((gnu packages power)
                 #:select ((tuned . tuned/upstream)))
   #:use-module (gnu packages libunwind)
   #:use-module (gnu packages nss)
   #:use-module (gnu packages pkg-config)
   #:use-module (gnu packages perl)
   #:use-module (gnu packages popt)
   #:use-module (gnu packages security-token)
   #:use-module (gnu packages sqlite)
   #:use-module (gnu packages tls)
   #:use-module (gnu packages web)
   #:use-module (gnu packages xorg)
   #:use-module (guix build utils)
  #:use-module (jeans build-system binary)
   #:use-module (jeans packages golang)
   #:use-module (guix build-system go)
   #:use-module (guix build-system gnu)
   #:use-module (guix build-system linux-module)
   #:use-module (guix build-system meson)
   #:use-module (guix download)
   #:use-module (guix git-download)
   #:use-module (guix gexp)
   #:use-module (guix packages)
   #:use-module (guix utils))

(define-public opentabletdriver-udev-rules
  (package
    (name "opentabletdriver-udev-rules")
    (version "0.6.8.1")
    (source
      (origin
        (method git-fetch)
        (uri (git-reference
              (url "https://github.com/OpenTabletDriver/OpenTabletDriver")
              (commit (string-append "v" version))))
        (file-name (git-file-name name version))
        (sha256
          (base32 "01xsnms8525a2k5n27z9z9dq2yxpbq4gx75wnp9iv77lhbz5dl5m"))))
    (build-system gnu-build-system)
    (arguments
      (list #:modules '((guix build utils)
                        (guix build gnu-build-system)
                        (ice-9 popen)
                        (ice-9 textual-ports))
            #:phases
            #~(modify-phases %standard-phases
                (delete 'configure)
                (delete 'check)
                (replace 'build
                  (lambda _
                    (let* ((pipe (open-input-pipe "bash generate-rules.sh"))
                           (output (get-string-all pipe))
                           (status (close-pipe pipe)))
                      (unless (eqv? 0 (status:exit-val status))
                        (error "generate-rules.sh failed" status))
                      (call-with-output-file "70-opentabletdriver.rules"
                        (lambda (port)
                          (put-string port output))))))
                (replace 'install
                  (lambda _
                    (install-file "70-opentabletdriver.rules"
                                  (string-append #$output "/lib/udev/rules.d")))))))
    (native-inputs (list bash-minimal jq))
    (home-page "https://opentabletdriver.net")
    (synopsis "UDev rules for OpenTabletDriver")
    (description "Open source, cross-platform, user-mode tablet driver.")
    (license license:lgpl3+)))
 ;;; OpenTabletDriver prebuilt .deb (https://github.com/OpenTabletDriver/OpenTabletDriver).
 ;;;
 ;;; License evidence: LGPL-3.0 (LICENSE at repo root, same as
 ;;; opentabletdriver-udev-rules above); open source + prebuilt => -bin.
 ;;; Release asset: opentabletdriver_<ver>-1_x64.deb, so
 ;;; upstream-name is "opentabletdriver" (lowercase asset prefix, not the
 ;;; mixed-case repo name) with release-tag-prefix "^v" (tags are v0.6.7).
 ;;;
 ;;; The three programs are framework-dependent .NET single-file bundles:
 ;;; managed assemblies are bundled in (no .dlls beside the ELFs) but the
 ;;; shared runtime is not -- running one without a runtime fails with
 ;;; "Failed to resolve libhostfxr.so" (verified 2026-09-08).  The
;;; embedded runtimeconfig demands Microsoft.NETCore.App 8.0.25, newer
;;; than nonguix's dotnet runtime (8.0.8), and roll-forward never selects
 ;;; a lower version, so a matching private runtime ships below.
 ;;; The runtime dlopen set (.NET host: ICU, OpenSSL, libunwind; daemon:
 ;;; libevdev; UX.Gtk: Gtk3) is absent from NEEDED, so those libraries go
 ;;; on RPATH alongside the static set.  That RPATH only covers dlopens
 ;;; the apphost's own libraries issue: glibc dlopen consults only the
 ;;; *caller's* RUNPATH, and bare-soname P/Invokes are issued by
 ;;; libcoreclr (whose RUNPATH is nonguix's runtime plan), so the apphost
 ;;; RPATH is invisible to them.  Those resolve via .NET's
 ;;; assembly-directory probe instead (NativeLibrary tries
 ;;; <BaseDir>/<soname> first): HidSharp dlopens libudev.so.1 for hidraw
 ;;; enumeration (without it the device list is silently empty -- "No
 ;;; tablets were detected"), artist mode dlopens libevdev.so.2 (Guix's
 ;;; libevdev also carries the libevdev_uinput_* symbols, so the one
 ;;; soname covers the virtual device too), the GUI dlopens
 ;;; libnotify.so.4, and display handling P/Invokes libX11.so.6 plus
 ;;; libXrandr.so.2 (XScreen, the X11 fallback); Wayland needs no native
 ;;; library at all (WaylandDisplay is the pure-managed WaylandNET
 ;;; client).  All these sonames are symlinked next to the bundles.  The
 ;;; display pick is env-driven (WAYLAND_DISPLAY else DISPLAY, else a
 ;;; doomed XScreen), so the daemon must be started inside the graphical
 ;;; session -- see the wait-for-display wrapper in jeans home services
 ;;; hardware.
 ;;;
 ;;; Upstream launches via sh wrappers (/usr/bin/otd* calling
 ;;; /usr/lib/opentabletdriver/*); reproduced as thin store-bash wrappers
 ;;; so the bundle keeps its exe-relative layout (no wrap-program rename).
 ;;; The wrappers point DOTNET_ROOT at the private runtime below.
 ;;; The .deb's modprobe install-overrides point at /usr/bin/true
 ;;; (Debian-only); the blacklist equivalent lives in
 ;;; opentabletdriver-service-type instead.
;;; Private .NET runtime matching OTD's embedded framework demand
;;; (Microsoft.NETCore.App 8.0.25; mirrors nonguix's dotnet patchelf plan
;;; for the runtime subset).  Not for general use: bump the version
;;; together with opentabletdriver-bin when its apphost demands newer
;;; (the "App host version" line in the libhostfxr error tells the target).
;;; Not on GitHub: guix refresh cannot track it.
 (define dotnet-runtime-8
   (package
     (name "dotnet-runtime-8")
     (version "8.0.25")
     (source
      (origin
        (method url-fetch/tarbomb)
        (uri (string-append
              "https://builds.dotnet.microsoft.com/dotnet/Runtime/"
              version "/dotnet-runtime-" version "-linux-x64.tar.gz"))
        (sha256
         (base32 "1q46wfbk8y5dcxr1yqf2h9giv2fg2s7jnwfq3mf2yhrkgiyyf102"))))
    (build-system binary-build-system)
    (arguments
     (list #:unpack-method 'tar
           ;; source 是 url-fetch/tarbomb（下载时已解包的目录）：目录分支只拷贝
           ;; 不 chdir；若是未解包的归档文件，散装 tarball 才会 chdir 进首个子目录。
           ;; 'bsdtar 在此不适用（它只能读归档文件）。
           #:install-plan
           #~'(("./" "share/dotnet/"))
           #:patchelf-plan
           ;; nonguix 形状 ((BIN (SPECS ...))) 展平为 ((PATH SPEC ...) ...)。
           ;; PATH 是输出内相对路径（nonguix 是构建目录相对，故多了 share/dotnet/ 前缀）。
           ;; 版本号写死面值，随 version 一起 bump（见上注释）。末两条同路径
           ;; （与现状一致：后者覆盖前者的 RPATH）。
           #~'(("share/dotnet/dotnet" "gcc:lib" "zlib")
               ("share/dotnet/host/fxr/8.0.25/libhostfxr.so" "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/createdump" "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libclrjit.so" "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libclrgc.so" "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libcoreclr.so"
                "gcc:lib" "icu4c")
               (#$(string-append "share/dotnet/shared/Microsoft.NETCore.App/8.0.25/"
                                 "libcoreclrtraceptprovider.so")
                "gcc:lib" "lttng-ust")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libhostpolicy.so"
                "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libmscordaccore.so"
                "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libmscordbi.so"
                "gcc:lib")
               ("share/dotnet/shared/Microsoft.NETCore.App/8.0.25/libSystem.Native.so"
                "gcc:lib")
               (#$(string-append "share/dotnet/shared/Microsoft.NETCore.App/8.0.25/"
                                 "libSystem.Globalization.Native.so")
                "gcc:lib")
               (#$(string-append "share/dotnet/shared/Microsoft.NETCore.App/8.0.25/"
                                 "libSystem.IO.Compression.Native.so")
                "zlib")
               (#$(string-append "share/dotnet/shared/Microsoft.NETCore.App/8.0.25/"
                                 "libSystem.Net.Security.Native.so")
                "gcc:lib")
               (#$(string-append "share/dotnet/shared/Microsoft.NETCore.App/8.0.25/"
                                 "libSystem.Net.Security.Native.so")
                "mit-krb5")
               (#$(string-append "share/dotnet/shared/Microsoft.NETCore.App/8.0.25/"
                                 "libSystem.Security.Cryptography.Native.OpenSsl.so")
                "openssl"))))
    ;; patchelf 由 jeans-binary 按 #:patchelf? 自动注入，无需 native-inputs。
    ;; 旧 nonguix 模板里的 patchelf-writable 阶段不再需要（基座逐文件 chmod）。
    (inputs
      `(("gcc:lib" ,gcc "lib")
        ("icu4c" ,icu4c)
        ("lttng-ust" ,lttng-ust)
        ("mit-krb5" ,mit-krb5)
        ("openssl" ,openssl)
        ("zlib" ,zlib)))
     (home-page "https://dotnet.microsoft.com/")
     (synopsis "Private .NET runtime for OpenTabletDriver")
     (description "Binary build of the .NET runtime matching the framework
 version demanded by OpenTabletDriver's bundled apphosts.  Private helper,
 not for general use.")
     (license license:expat)
     (supported-systems '("x86_64-linux"))))
(define-public opentabletdriver-bin
  (package
    (name "opentabletdriver-bin")
    (version "0.6.8.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/OpenTabletDriver/OpenTabletDriver/releases/download/"
             "v" version "/opentabletdriver_" version "-1_x64.deb"))
       (sha256
        (base32 "1cj21zz3kxf9y8c9907f6lsygdgncxbwn7zgsaj6mwjjs7690v1l"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:validate-runpath? #f
      #:strip-binaries? #f
      #:modules '((guix build utils)
                  (guix build gnu-build-system)
                  (ice-9 match))
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (delete 'build)
          (replace 'unpack
            (lambda _
              ;; .deb = ar archive with zstd-compressed data.tar;
              ;; bsdtar handles both layers (neomacs-bin precedent).
              (invoke "bsdtar" "xf" #$source)
              (invoke "bsdtar" "xf" "data.tar.zst")))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (libdir (string-append out "/lib/opentabletdriver"))
                     (bash-bin (string-append (assoc-ref inputs "bash-minimal")
                                              "/bin/sh"))
                     (dotnet-root (string-append (assoc-ref inputs "dotnet-runtime-8")
                                                 "/share/dotnet"))
                     (ldso (string-append (assoc-ref inputs "glibc")
                                          #$(glibc-dynamic-linker)))
                     (patchelf-bin
                      (string-append (assoc-ref inputs "patchelf")
                                     "/bin/patchelf"))
                     (rpath (string-join
                             (list (string-append (assoc-ref inputs "glibc") "/lib")
                                   (string-append (assoc-ref inputs "gcc:lib") "/lib")
                                   (string-append (assoc-ref inputs "libunwind") "/lib")
                                   (string-append (assoc-ref inputs "icu4c") "/lib")
                                   (string-append (assoc-ref inputs "openssl") "/lib")
                                   (string-append (assoc-ref inputs "zlib") "/lib")
                                   (string-append (assoc-ref inputs "libevdev") "/lib")
                                   (string-append (assoc-ref inputs "gtk+") "/lib"))
                             ":"))
                     ;; XDG_DATA_DIRS additions for the Gtk GUI only
                     (gui-data-dirs
                      (string-join
                       (list (string-append out "/share")
                             (string-append (assoc-ref inputs "gtk+") "/share")
                             (string-append (assoc-ref inputs "gsettings-desktop-schemas")
                                            "/share")
                             (string-append (assoc-ref inputs "hicolor-icon-theme")
                                            "/share"))
                       ":"))
                     ;; Pre-rendered so the wrapper writer stays short.
                     (gui-xdg-export
                      (string-append "export XDG_DATA_DIRS=\""
                                     gui-data-dirs
                                     ":${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"")))
                ;; Private directory: the real single-file ELFs under
                ;; their real names (bundle lookup is exe-relative).
                (mkdir-p libdir)
                (for-each
                 (lambda (f)
                   (install-file (string-append "usr/lib/opentabletdriver/" f)
                                 libdir))
                 '("OpenTabletDriver.Console"
                   "OpenTabletDriver.Daemon"
                   "OpenTabletDriver.UX.Gtk"))
                ;; Bare-soname dlopens from the .NET runtime (libudev for
                ;; HidSharp's hidraw enumeration, libevdev for artist
                ;; mode's uinput device, libnotify for GUI notifications,
                ;; libX11/libXrandr for the X11 fallback display): the
                ;; apphost RPATH is invisible to libcoreclr's dlopen, but
                ;; NativeLibrary probes this directory first.
                (symlink (string-append (assoc-ref inputs "eudev") "/lib/libudev.so.1")
                         (string-append libdir "/libudev.so.1"))
                (symlink (string-append (assoc-ref inputs "libevdev")
                                        "/lib/libevdev.so.2")
                         (string-append libdir "/libevdev.so.2"))
                (symlink (string-append (assoc-ref inputs "libnotify")
                                        "/lib/libnotify.so.4")
                         (string-append libdir "/libnotify.so.4"))
                (symlink (string-append (assoc-ref inputs "libx11")
                                        "/lib/libX11.so.6")
                         (string-append libdir "/libX11.so.6"))
                (symlink (string-append (assoc-ref inputs "libxrandr")
                                        "/lib/libXrandr.so.2")
                         (string-append libdir "/libXrandr.so.2"))
                ;; Thin wrappers mirroring upstream's /usr/bin/otd* scripts.
                (mkdir-p bin)
                (for-each
                 (match-lambda
                   ((wrapper . target)
                    (let ((file (string-append bin "/" wrapper)))
                      (call-with-output-file file
                        (lambda (port)
                          (format port "#!~a~%" bash-bin)
                          ;; Framework-dependent bundles: resolve the
                          ;; shared runtime without a system install.
                          ;; Telemetry opt-out mirrors nonguix's dotnet.
                          (format port "export DOTNET_ROOT=\"~a\"~%" dotnet-root)
                          (format port "export DOTNET_CLI_TELEMETRY_OPTOUT=\"1\"~%")
                          (when (string=? wrapper "otd-gui")
                            (display gui-xdg-export port)
                            (newline port))
                          (format port "exec ~a/~a \"$@\"~%"
                                  libdir target)))
                      (chmod file #o755))))
                 '(("otd" . "OpenTabletDriver.Console")
                   ("otd-daemon" . "OpenTabletDriver.Daemon")
                   ("otd-gui" . "OpenTabletDriver.UX.Gtk")))
                ;; udev rules, desktop entry, icons, man page, quirks.
                (install-file "usr/lib/udev/rules.d/70-opentabletdriver.rules"
                              (string-append out "/lib/udev/rules.d"))
                (let ((apps (string-append out "/share/applications")))
                  (mkdir-p apps)
                  (copy-file "usr/share/applications/opentabletdriver.desktop"
                             (string-append apps "/opentabletdriver.desktop"))
                  (substitute* (string-append apps "/opentabletdriver.desktop")
                    (("Exec=otd-gui")
                     (string-append "Exec=" out "/bin/otd-gui"))
                    (("Icon=/usr/share/pixmaps/otd.png")
                     (string-append "Icon=" out "/share/pixmaps/otd.png"))))
                (let ((pixmaps (string-append out "/share/pixmaps")))
                  (mkdir-p pixmaps)
                  (copy-file "usr/share/pixmaps/otd.png"
                             (string-append pixmaps "/otd.png"))
                  (copy-file "usr/share/pixmaps/otd.ico"
                             (string-append pixmaps "/otd.ico")))
                (let ((man (string-append out "/share/man/man8")))
                  (mkdir-p man)
                  (copy-file "usr/share/man/man8/opentabletdriver.8.gz"
                             (string-append man "/opentabletdriver.8.gz")))
                (let ((quirks (string-append out "/share/libinput")))
                  (mkdir-p quirks)
                  (copy-file "usr/share/libinput/30-vendor-opentabletdriver.quirks"
                             (string-append quirks "/30-vendor-opentabletdriver.quirks")))
                ;; Patch every ELF: interpreter + RPATH.
                (for-each
                 (lambda (elf)
                   (invoke patchelf-bin "--set-interpreter" ldso elf)
                   (invoke patchelf-bin "--set-rpath" rpath elf))
                 (map (lambda (f) (string-append libdir "/" f))
                      '("OpenTabletDriver.Console"
                        "OpenTabletDriver.Daemon"
                        "OpenTabletDriver.UX.Gtk")))))))))
    (native-inputs
     `(("libarchive" ,libarchive)
       ("patchelf" ,patchelf)))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("dotnet-runtime-8" ,dotnet-runtime-8)
       ("eudev" ,eudev)
       ("glibc" ,glibc)
       ("gcc:lib" ,gcc "lib")
       ("libnotify" ,libnotify)
       ("libunwind" ,libunwind)
       ("libx11" ,libx11)
       ("libxrandr" ,libxrandr)
       ("icu4c" ,icu4c)
       ("openssl" ,openssl)
       ("zlib" ,zlib)
       ("libevdev" ,libevdev)
       ("gtk+" ,gtk+)
       ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
       ("hicolor-icon-theme" ,hicolor-icon-theme)))
    (home-page "https://opentabletdriver.net")
    (synopsis "User-mode tablet driver for drawing tablets")
    (description "OpenTabletDriver is an open source, cross-platform,
user-mode tablet driver with support for tablets from Wacom, Huion, XP-Pen,
XenceLabs, Gaomon, Veikk and others, configured through a graphical interface.")
    (properties `((upstream-name . "opentabletdriver")
                  (release-tag-prefix . "^v")))
    (license license:lgpl3+)
    (supported-systems '("x86_64-linux"))))

;;; —— 指纹栈 ——
;;;
;;; 主线 libfprint 1.94.5 / fprintd 1.94.2 都早于 goodixmoc 驱动可用的
;;; 1.94.9（Goodix 27c6:689a 等 USB 传感器所需），而两包上游最新 release
;;; 分别是 1.94.100 与 1.94.5。以 -next 记号提供这两个最新 release，
;;; 不覆盖主线同名包：主线追上后删除本组定义即可。
;;;
;;; libfprint-next 只换 TLS 后端：goodixmoc 走 USB 传输，不需要 nss 的
;;; URU4x00 证书支持，改 openssl 可少拉一整棵嵌入运行时；同时必须覆盖
;;; configure-flags —— 主线的 -Dc_link_args 里写死了 lib/nss。
;;;
;;; fprintd-next 的 arguments 不能继承主线：1.94.5 把 systemd 依赖改成
;;; `dependency(get_option('libsystemd'))`，主线用 substitute 改
;;; `dependency('libsystemd')` 的补丁匹配不到，配置直接报
;;; "Dependency libsystemd not found"。这里改走 meson 自己的
;;; -Dlibsystemd=libelogind 选项（1.94.5 起提供），并保留把 dbus/polkit
;;; 输出目录改指 $out 的那段（Guix 的 meson 默认装到上游 owner 包）。

(define %libfprint-version "1.94.100")
(define %fprintd-version "1.94.5")

(define-public libfprint-next
  (package
    (inherit libfprint/upstream)
    (name "libfprint-next")
    (version %libfprint-version)
    (source
      (origin
        (method git-fetch)
        (uri (git-reference
              (url "https://gitlab.freedesktop.org/libfprint/libfprint")
              (commit (string-append "v" %libfprint-version))))
        (file-name (git-file-name "libfprint" %libfprint-version))
        (sha256
          (base32 "1c5n1xl7b32hssfs6yl4ndn1dfs6aqa26igmpahpym53l19zq017"))))
    (arguments
      (list #:configure-flags
            #~(list "-Dudev_hwdb=enabled"
                    (string-append "-Dudev_hwdb_dir=" #$output
                                   "/lib/udev/hwdb.d")
                    (string-append "-Dudev_rules_dir=" #$output
                                   "/lib/udev/rules.d"))))
    (inputs
      (modify-inputs (package-inputs libfprint/upstream)
                     (replace "nss" openssl)))
    (properties '((upstream-name . "libfprint")))))

(define-public fprintd-next
  (package
    (inherit fprintd/upstream)
    (name "fprintd-next")
    (version %fprintd-version)
    (source
      (origin
        (method git-fetch)
        (uri (git-reference
              (url "https://gitlab.freedesktop.org/libfprint/fprintd")
              (commit (string-append "v" %fprintd-version))))
        (file-name (git-file-name "fprintd" %fprintd-version))
        (sha256
          (base32 "1rf80qzx4fx5y3x04n7wb58ywga34agjd42ymlvz3kdl8kkk6qk8"))))
    (arguments
      (list #:configure-flags
            #~(list "-Dsystemd_system_unit_dir=/tmp"
                    "-Dlibsystemd=libelogind"
                    (string-append "-Ddbus_service_dir=" #$output
                                   "/share/dbus-1/system-services")
                    (string-append "-Dpam_modules_dir=" #$output
                                   "/lib/security"))
            #:phases
            #~(modify-phases %standard-phases
                (add-before 'configure 'patch-output-directories
                  (lambda* (#:key outputs #:allow-other-keys)
                    (let ((out (assoc-ref outputs "out")))
                      (substitute* "meson.build"
                        (("(dbus_interfaces_dir = ).*" _ set)
                         (string-append set "'" out
                                        "/share/dbus-1/interfaces'\n"))
                        (("(polkit_policy_directory = ).*" _ set)
                         (string-append set "'" out
                                        "/share/polkit-1/actions/'\n"))
                        (("(dbus_data_dir = ).*" _ set)
                         (string-append set "get_option('prefix')"
                                        " / get_option('datadir')\n")))))))
            #:tests? #f))
    (inputs
      (modify-inputs (package-inputs fprintd/upstream)
                     (replace "libfprint" libfprint-next)))
    (properties '((upstream-name . "fprintd")))))

;;; tuned 主线在 patch-paths 阶段把 tuned/consts.py 里所有 /etc/tuned 改写成
;;; $out/etc/tuned（覆盖 GLOBAL_CONFIG_FILE、USER_PROFILES_DIR、
;;; PPD_CONFIG_FILE 等全部运行时路径），而 tuned-service-type 的 activation
;;; 把配置写到 /etc/tuned：两条路径不搭界，activation 生成的 tuned-main.conf、
;;; profiles 与 ppd.conf 从未被读取，系统一直跑内置档位。这里在 install 后把
;;; store 内路径整体改回 /etc/tuned，让 activation 产物真正生效。
(define-public tuned
  (package
    (inherit tuned/upstream)
    (arguments
      (substitute-keyword-arguments (package-arguments tuned/upstream)
        ((#:phases phases '%standard-phases)
         #~(begin
             (use-modules (guix build utils))
             (modify-phases #$phases
               (add-after 'install 'point-tuned-at-etc
                 (lambda* (#:key outputs #:allow-other-keys)
                   (let ((consts (car (find-files
                                       (string-append (assoc-ref outputs "out")
                                                      "/lib")
                                       "^consts\\.py$"))))
                     (substitute* consts
                       (("/gnu/store/[^/]+/etc/tuned")
                        "/etc/tuned"))))))))))))

;;; —— Secure Boot 与 TPM 自动解锁 LUKS ——
;;;
;;; 方案面（2026-12-13 核查）：
;;; - 签名链：固件 db  enroll 本地密钥后直接信任签名后的 EFI 二进制
;;;   （sbctl 管理密钥并签名 Limine 等 EFI 文件；efivar/efibootmgr、
;;;   efitools 与 sbsigntools 已在 Guix 主仓），或经 shim→MOK 二级链
;;;   （mokutil 管理机器所有者密钥）。
;;; - 自动解锁：Clevis 把 LUKS 卷密钥绑到 TPM2 PCR（tpm2 pin）、远程
;;;   Tang 服务器（tang pin）、TPM1/PKCS11 令牌或 SSS 多 pin 分片。
;;;   Clevis 的 LUKS 支持在构建时要求 luksmeta 与 libcryptsetup 同时
;;;   存在，缺一则整套 clevis-luks-* 不安装——故先补 luksmeta。
;;; - 备选一体式方案：systemd 的 systemd-cryptenroll（TPM2 token）与
;;;   ukify（UKI 统一内核镜像）在 Guix 主仓均已打包，但不属本通道范围。
;;;
;;; 这些工具裸命令名调用彼此（clevis-luks-* 调 jose、tpm2_*、curl、
;;; cryptsetup、jq、luksmeta），Guix profile 里未必齐全，故各包用
;;; wrap-program 把运行时工具目录拼进 PATH。

;; luksmeta 把任意元数据存进 LUKS1 头部的预留槽位（LUKS2 走
;; cryptsetup 的 token API），是 Clevis LUKS 支持的构建前提。
(define-public luksmeta
  (package
    (name "luksmeta")
    (version "11")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/latchset/luksmeta/releases/download/v" version
             "/luksmeta-" version ".tar.bz2"))
       (sha256
        (base32 "1jx38yplkzvx9i3355cbh59ycm37hbhh3nlv68rxsg34qpz4k5ha"))))
    (build-system gnu-build-system)
    (arguments
     ;; 测试要 LUKS 环回设备与特权，构建沙箱内不可用。
     (list #:tests? #f))
    (native-inputs (list pkg-config))
    (inputs `(("cryptsetup" ,cryptsetup)
             ("eudev" ,eudev)
             ("json-c" ,json-c)
             ("libgcrypt" ,libgcrypt)
             ("lvm2" ,lvm2)
             ("util-linux:lib" ,util-linux "lib")))
    (home-page "https://github.com/latchset/luksmeta")
    (synopsis "Store metadata in LUKS device headers")
    (description "luksmeta is a library and command line tool to store
arbitrary metadata in the header of LUKS encrypted devices.  Clevis uses
it to record its unlocking metadata in LUKS1 volumes.")
    (properties `((release-tag-prefix . "^v")))
    (license license:lgpl2.1+)))

;;; Clevis 的 meson 在配置期用 find_program 探测 tpm2_*、curl、pcscd 与
;;; pkcs11-tool，缺任一则对应 pin 静默不装；把它们放进 inputs 使探测在
;;; 构建沙箱内成立。tpm1 pin 要已停更的 trousers 栈，显式关闭。
;;; 上游测试套件要 /dev/tpmrm0、LUKS 环回设备与 TPM 模拟器，沙箱内
;;; 不可跑，故 #:tests? #f。
;;;
;;; wrap-tools 的 PATH 有四处不能省（文件容器 + null pin 实测，缺任一
;;; 则 clevis luks bind / list / unlock 失败）：clevis-luks-* 开头
;;; `. clevis-luks-common-functions`，靠 PATH 找自己 bin 下的函数库；
;;; cryptsetup 的二进制在 sbin 不在 bin；clevis-luks-common-functions
;;; 还裸调 sed 与 grep，clevis_luks_get_hash 裸调 awk。
;;;
;;; PKCS#11 pin 另立 pkcs11 输出：它的脚本要 pkcs11-tool（opensc），加密
;;; 入口另用 openssl rsautl。opensc 及其依赖只进该输出的闭包，默认输出与
;;; 引用它的 initrd 不带；openssl 本来就在默认输出里。clevis 与
;;; clevis-decrypt 沿 PATH 找 `clevis-*-pkcs11`，没装该输出时这两个脚本
;;; 不在，pkcs11 的绑定与解锁都做不了。默认输出里的
;;; clevis-luks-common-functions 只在枚举 pin 名字时提到 pkcs11，不依赖移走
;;; 的文件。
;;; 包下来的入口到不了的上游路径，不替它们备依赖：函数库里的
;;; clevis_start_pcscd_server（拉起 pcscd、用 ps 查看）只有 dracut 与
;;; systemd 的脚本调用，那些脚本不随包安装，pkcs11-tool 要连的 pcscd 由
;;; 系统另行运行；交互重试调 systemd-ask-password。解密入口的 PIN 取自 URI
;;; 的 pin-value，否则读 CLEVIS_PKCS11_PIN_FILE 指向的文件（默认
;;; /run/systemd/clevis-pkcs11.pin）；生成该文件的 systemd 单元不随包安装，
;;; Guix 上要自己准备。
(define-public clevis
  (package
    (name "clevis")
    (version "25")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/latchset/clevis/releases/download/v" version
             "/clevis-" version ".tar.xz"))
       (sha256
        (base32 "17wjldb4k5bhhiq317q6mi8kz1flc9ldmkshda4k57gcxnypvh0l"))))
    (build-system meson-build-system)
    (outputs '("out" "pkcs11"))
    (arguments
     (list
      #:tests? #f
      #:configure-flags #~(list "-Dtpm1=disabled")
      #:phases
      #~(begin
          (use-modules (srfi srfi-1))
          (modify-phases %standard-phases
            (add-before 'configure 'patch-hardcoded-cat
              (lambda _
                ;; 个别 pin 脚本写死 /bin/cat，构建沙箱与 Guix 系统都没有
                ;; 这个路径，改走 PATH。
                (substitute* (find-files "src" "^clevis-")
                  (("/bin/cat") "cat"))))
            (add-after 'install 'split-pkcs11
              (lambda* (#:key outputs #:allow-other-keys)
                ;; 名字带 pkcs11 的四个文件是 PKCS#11 pin 的全部：两个入口
                ;; 脚本、函数库和一个只依赖 libc 的小程序。
                (let ((out (assoc-ref outputs "out"))
                      (pkcs11 (assoc-ref outputs "pkcs11")))
                  (mkdir-p (string-append pkcs11 "/bin"))
                  (for-each
                   (lambda (file)
                     (rename-file
                      file
                      (string-append pkcs11
                                     (string-drop file (string-length out)))))
                   (find-files (string-append out "/bin") "pkcs11")))))
            (add-after 'split-pkcs11 'wrap-tools
              (lambda* (#:key outputs inputs #:allow-other-keys)
                (define (input-dirs input)
                  (map (lambda (dir)
                         (string-append (assoc-ref inputs input) "/" dir))
                       '("bin" "sbin")))
                (define (wrap-programs directory programs path)
                  (for-each
                   (lambda (program)
                     (let ((file (string-append directory "/" program)))
                       (when (file-exists? file)
                         (wrap-program file `("PATH" prefix ,path)))))
                   programs))
                (let* ((out (assoc-ref outputs "out"))
                       (pkcs11 (assoc-ref outputs "pkcs11"))
                       ;; 默认输出各脚本共用的运行时 PATH
                       (luks-path
                        (append (list (string-append out "/bin"))
                                (append-map input-dirs
                                            '("coreutils-minimal" "cryptsetup"
                                              "curl" "gawk" "grep" "jq" "jose"
                                              "luksmeta" "sed"
                                              "tpm2-tools-openssl3"
                                              "util-linux"))))
                       ;; PKCS#11 脚本先 source 默认输出里的 LUKS 函数库，
                       ;; 所以接在 luks-path 后面，再补自己的两个依赖。
                       (pkcs11-path
                        (append (list (string-append pkcs11 "/bin"))
                                luks-path
                                (append-map input-dirs
                                            '("opensc" "openssl")))))
                  (wrap-programs
                   (string-append out "/bin")
                   '("clevis" "clevis-decrypt"
                     "clevis-luks-bind" "clevis-luks-edit" "clevis-luks-list"
                     "clevis-luks-pass" "clevis-luks-regen" "clevis-luks-report"
                     "clevis-luks-unbind" "clevis-luks-unlock"
                     "clevis-decrypt-tpm2" "clevis-encrypt-tpm2"
                     "clevis-decrypt-tang" "clevis-encrypt-tang"
                     "clevis-decrypt-file" "clevis-encrypt-file"
                     "clevis-decrypt-null" "clevis-encrypt-null")
                   luks-path)
                  (wrap-programs
                   (string-append pkcs11 "/bin")
                   '("clevis-decrypt-pkcs11" "clevis-encrypt-pkcs11")
                   pkcs11-path))))))))
    (native-inputs (list pkg-config))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("coreutils-minimal" ,coreutils-minimal)
       ("cryptsetup" ,cryptsetup)
       ("curl" ,curl)
       ("eudev" ,eudev)
       ("gawk" ,gawk)
       ("grep" ,grep)
       ("jansson" ,jansson)
       ("jq" ,jq)
       ("jose" ,jose)
       ("json-c" ,json-c)
       ("libgcrypt" ,libgcrypt)
       ("luksmeta" ,luksmeta)
       ("lvm2" ,lvm2)
       ("opensc" ,opensc)
       ("openssl" ,openssl)
       ("pcsc-lite" ,pcsc-lite)
       ("sed" ,sed)
       ;; 用修好 HMAC 的那份 tpm2-tools，主仓那份在 openssl 3.5 上
       ;; 建不了主密钥（见上方 tpm2-tss/openssl3 的注释）
       ("tpm2-tools-openssl3" ,tpm2-tools/openssl3)
       ("util-linux" ,util-linux)
       ("util-linux:lib" ,util-linux "lib")
       ("zlib" ,zlib)))
    (home-page "https://github.com/latchset/clevis")
    (synopsis "Automated encryption unlocking framework")
    (description "Clevis is a framework for automated unlocking of
encrypted volumes.  Its pins bind a LUKS volume key to a TPM 2.0 PCR
policy, a remote Tang server, a PKCS#11 token, a plain file, or a
Shamir secret sharing of arbitrary pins, so the volume unlocks during
early boot without a passphrase prompt.  The PKCS#11 pin lives in the
separate @code{pkcs11} output and has to be installed alongside this
package; this keeps the smart-card stack out of the default output and
of any initrd that embeds it.")
    (properties `((release-tag-prefix . "^v")))
    (license license:gpl3+)))

;; Tang 是 Clevis tang pin 的服务端：通过 HTTP 按客户端的 PCR 相关
;; 声明下发密钥份额，客户端身份由 jose 签名背书，服务器本身不存
;; 卷密钥。v16 起用 llhttp 代替 http-parser。tangd-keygen 等脚本
;; 裸调 jose 与 coreutils 工具，wrap 进 PATH；守护进程本体经
;; socket activation 或 inetd 风格的 stdin/stdout 运行，单元文件
;; 随包安装但 Guix System 无 systemd，实际部署时按其协议以服务
;; 形式自理（见包注释：tangd 本身即 socket 式服务程序）。
;; 上游测试要 curl/socat 与 socket 激活环境，沙箱内不跑。
(define-public tang
  (package
    (name "tang")
    (version "16")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/latchset/tang/releases/download/v" version
             "/tang-" version ".tar.xz"))
       (sha256
        (base32 "0rxvvs01z1j8mqxv7pm8s95bxrxiq3aj0jf4pwg23paz4ra5481c"))))
    (build-system meson-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'wrap-tools
            (lambda* (#:key outputs inputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (path (list (string-append (assoc-ref inputs "coreutils-minimal")
                                                "/bin")
                                 (string-append (assoc-ref inputs "jose")
                                                "/bin"))))
                (for-each
                 (lambda (file)
                   (when (file-exists? file)
                     (wrap-program file `("PATH" prefix ,path))))
                 (list (string-append out "/bin/tang-show-keys")
                       (string-append out "/libexec/tangd-keygen")
                       (string-append out "/libexec/tangd-rotate-keys")))))))))
    (native-inputs (list pkg-config))
    (inputs (list bash-minimal
                  coreutils-minimal
                  jansson
                  jose
                  llhttp
                  openssl
                  zlib))
    (home-page "https://github.com/latchset/tang")
    (synopsis "Network-bound decryption server for Clevis")
    (description "Tang is a small HTTP server that discloses a small
amount of cryptographic material to clients whose identity and boot
state check out.  It is the server side of the Clevis tang pin: the
server never sees the LUKS volume key itself, only vouches for
clients by signing their requests.")
    (properties `((release-tag-prefix . "^v")))
    (license license:gpl3+)))

;;; tpm2-tss 的 ESYS 加密后端（esys_crypto_ossl.c）用旧 API
;;; EVP_PKEY_new_mac_key 建 HMAC 密钥。openssl 3.5.9 上该 API 恒
;;; 返回 NULL（error:04000065 unknown nid），ESYS 的会话 HMAC
;;; 本地计算随即失败（Esys_CreatePrimary 报 0x70001），
;;; tpm2-tools 的建主密钥、建对象、解封都死在这一步，根本没碰到
;;; TPM。实测（2026-12-13）：同一 libcrypto 上 EVP_MAC_fetch
;;; 与 EVP_PKEY_new_raw_private_key(NID_hmac) 都正常，只有旧
;;; API 坏。主仓的包不能直接打补丁，jeans 这边继承一份，构建
;;; 期一行替换：EVP_PKEY_new_mac_key(EVP_PKEY_HMAC, NULL, key,
;;; size) 换成 EVP_PKEY_new_raw_private_key(EVP_PKEY_HMAC,
;;; NULL, key, size)。两者造出的密钥后续都走 DigestSignInit
;;; 的 HMAC 路径，语义等价；空口令时 raw 变体可接受 0 长度。
;;; --with-crypto 只支持 ossl/mbed，mbed 还要关 FAPI，故不换后端。
;;; 本通道提供的 tpm2-tools 与 tpm2-abrmd 都改链这份修好的
;;; tpm2-tss；clevis 的 wrapper PATH 指到本通道的 tpm2-tools。
(define-public tpm2-tss/openssl3
  (package
    (inherit tpm2-tss)
    (name "tpm2-tss-openssl3")
    (version "4.2.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://github.com/tpm2-software/tpm2-tss"
                           "/releases/download/" version "/tpm2-tss-" version ".tar.gz"))
       (sha256
        (base32 "1rfsr1kq7zg909yj6s29pmimdbdzx087pk1y2323f76c7k53yf4c"))))
    (inputs
     (modify-inputs (package-inputs tpm2-tss)
       (append (list util-linux "lib"))))
    (arguments
     (substitute-keyword-arguments (package-arguments tpm2-tss)
       ((#:phases phases '%standard-phases)
        #~(modify-phases #$phases
            (add-before 'configure 'patch-hmac-key-api
              (lambda _
                ;; openssl 3.5 下旧 API 恒失败；raw 变体在同一
                ;; libcrypto 上实测可用。EVP_PKEY_HMAC 就是
                ;; NID_hmac 的别名，签名兼容。
                (substitute* "src/tss2-esys/esys_crypto_ossl.c"
                  (("EVP_PKEY_new_mac_key")
                   "EVP_PKEY_new_raw_private_key"))))))))))

(define-public tpm2-tools/openssl3
  (package
    (inherit tpm2-tools)
    (name "tpm2-tools-openssl3")
    (version "5.8")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://github.com/tpm2-software/tpm2-tools"
                           "/releases/download/" version "/tpm2-tools-" version ".tar.gz"))
       (sha256
        (base32 "0wzg9gwfv4pxl5b42pvp92phyr1dchi0nbbwbkhv8578ra2k3dqw"))))
    ;; 主仓 tpm2-tools 的 inputs 是空的（inputs 字段里没有条目），
    ;; tpm2-tss 只在 native-inputs 里；链接探测时用的就是那一份。
    ;; label 必须与包名一致，故先删旧 label，再以新 label 追加，
    ;; 不能直接 replace（label 会跟着旧名字走）。
    (native-inputs
     (modify-inputs (package-native-inputs tpm2-tools)
       (delete "tpm2-tss")
       (append tpm2-tss/openssl3)))))

;;; tpm2-abrmd 是 tpm2-tss 的资源管理守护进程（独占 TPM，由它转交
;;; 授权会话）；Clevis 的 tpm2 pin 与 tpm2-tools 亦可经
;;; TCTI=tabrmd: 走它。上游测试要 TPM 模拟器（swtpm，已在主仓）与
;;; cmocka，构建沙箱内既无模拟器又无 /dev/tpmrm0，故 #:tests? #f。
;;;
;;; 其 configure 的 dbuspolicydir 默认写到 $out/etc/dbus-1，改到 Guix
;;; 系统约定的 $out/share/dbus-1/system.d；systemd 单元目录保持默认
;;; 的 $out/lib/systemd/system（对 Guix 无实际作用，仅文件摆放）。
(define-public tpm2-abrmd
  (package
    (name "tpm2-abrmd")
    (version "3.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/tpm2-software/tpm2-abrmd/releases/download/"
             version "/tpm2-abrmd-" version ".tar.gz"))
       (sha256
        (base32 "18wnp7ikp9c9yy7q2641nr9kxmc22p2mwda3s5nbr58hhx3xz1k4"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:configure-flags
      #~(list (string-append "--with-dbuspolicydir=" #$output
                             "/share/dbus-1/system.d"))))
    (native-inputs `(("glib:bin" ,glib "bin")
                    ("pkg-config" ,pkg-config)))
    (inputs (list glib tpm2-tss))
    (home-page "https://github.com/tpm2-software/tpm2-abrmd")
    (synopsis "TPM2 access broker daemon")
    (description "tpm2-abrmd is the access broker (resource manager) for
the TPM 2.0 Trusted Platform Module implementing the TSS2 system API
and Enhanced System API.  It exclusively owns the TPM device and
multiplexes authorization sessions among competing clients.")
    (license license:bsd-3)))

;; mokutil 通过 shim 的 Mok 变量协议（UEFI 运行时变量
;; MokList/MokListX/MokNew/MokDel 等）把机器所有者密钥（MOK）注册进
;; shim 的名单，使自签的二级引导（如 Limine）能在固件只信任微软/
;; 厂商密钥时仍被认可。上游无 release 资产，git-fetch 钉 0.7.3 标签；
;; 仓内无 configure，靠标准 bootstrap 阶段跑 autogen。模板文件
;; data/*.in 引用特定路径，标准安装不涉及。
(define-public mokutil
  (package
    (name "mokutil")
    (version "0.7.3")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/lcp/mokutil")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0q2kxiwp3qn6q1wf8c94w51i6kwzc6yh2sjd7n2pvp7hbk5lhhym"))))
    (build-system gnu-build-system)
    (arguments
     (list #:tests? #f
           #:configure-flags
           ;; bash-completion.pc 的 completionsdir 指向其自身 store
           ;; 目录，直装会因只读失败；显式装进本包输出。
           #~(list (string-append "--with-bash-completion-dir=" #$output
                                  "/share/bash-completion/completions"))))
    (native-inputs (list autoconf autoconf-archive automake libtool
                         pkg-config base-pkg:which))
    (inputs (list bash-completion efivar keyutils libxcrypt openssl))
    (home-page "https://github.com/lcp/mokutil")
    (synopsis "Tool to manage Machine Owner Keys (MOK) for shim")
    (description "mokutil manipulates the shim Machine Owner Key list
stored in EFI variables.  It enrolls new keys, revokes old ones and
imports or exports keys, so self-signed bootloaders can be loaded
through shim on systems whose firmware only trusts vendor keys.")
    (license license:gpl3+)))

;; pesign 116 而非最新 117：117 起的 ML-DSA（后量子）支持需要
;; NSS >= 3.118 的 SEC_OID_ML_DSA_* / CKM_ML_DSA_*，Guix 主仓的
;; nss 3.112.5 尚不提供，上游也无关闭该代码路径的开关。Guix 更新
;; nss 后再 bump 到最新版。
;;
;; pesign 是 RHEL 系的 EFI 签名工具：基于 NSS 证书库签名（含
;; attestation 证书的登记与吊销、SBAT 界面），当签名密钥来自
;; PKCS#11 / HSM 而非裸 PEM 文件、或要按 RHEL 方式管理厂商吊销表
;; 时与 sbsigntools（裸 key/cert 直接签名）互补。构建不用 autotools，
;; Makefile 自己管 PREFIX/libdir，所以显式传 $out 前缀并关文档构建
;; （asciidoc 未打包）。测试要生成 NSS 证书库夹具，沙箱内不跑。
(define-public pesign
  (package
    (name "pesign")
    (version "116")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/rhboot/pesign/releases/download/"
             version "/pesign-" version ".tar.bz2"))
       (sha256
        (base32 "15l99r18akgbd9fzlxld9drwwd69id5b0aszb6zfaqwqd1siycrm"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases #~(modify-phases %standard-phases (delete 'configure))
      #:make-flags
      ;; src/Makefile 的 install 规则把 /etc/pki 等路径写死，
      ;; 用 DESTDIR+$out、prefix=/ 的标准做法整体搬进输出。
      #~(list (string-append "DESTDIR=" #$output)
              "prefix=/"
              "libdir=/lib/"
              "ENABLE_DOCS=0"
              ;; 116 年代的代码在新版 GCC 下触发 -Wcalloc-transposed-args
              ;; 等新警告。上游把 -Werror 写在 compiler flags 中段，
              ;; 从 CFLAGS 注入压不过它；DIAGFLAGS 展开在后段，在此
              ;; 追加 -Wno-error 把新警告降级（不动上游源码）。
              "DIAGFLAGS=-Wno-error"
              ;; Guix 的 nss 把 .so 装在 lib/nss/ 子目录，pkg-config
              ;; 的 -L 不覆盖默认库路径，显式补 -L 与 rpath。
              (string-append "LDFLAGS=-L" #$nss "/lib/nss -Wl,-rpath,"
                             #$nss "/lib/nss"))))
    (native-inputs (list mandoc pkg-config))
    (inputs `(("efivar" ,efivar)
             ("nspr" ,nspr)
             ("nss" ,nss)
             ("popt" ,popt)
             ("sqlite" ,sqlite)
             ("util-linux:lib" ,util-linux "lib")))
    (home-page "https://github.com/rhboot/pesign")
    (synopsis "EFI binary signing tool based on NSS certificates")
    (description "pesign signs, verifies and inspects EFI binaries
using certificates stored in an NSS database, including attestation
certificates and Secure Boot revocation lists.  It complements bare
key-file signers when keys live in a PKCS#11 module or HSM.")
    (license license:gpl2)))

;;; sbctl 是面向 Limine 等 EFI 链的 Secure Boot 密钥管理器：生成
;;; PK/KEK/db 密钥、三方一体 enroll 进固件变量、按数据库追踪并签名
;;; ESP 上的 EFI 文件、校验签名链。上游只发源码 tarball；本包从
;;; 源码构建（小型 Go 程序、编译代价低，符合频道源码包留存准则第
;;; 3 条）。其 Go 依赖闭包经 `go list -deps ./cmd/sbctl` 实测
;;; （2026-12-13），缺失的三个模块在 jeans/packages/golang.scm，
;;; 其余直接用官方包当前版本。
;;;
;;; 运行时 sbctl 在 PATH 中找 util-linux 的 lsblk 与 binutils 的
;;; objcopy（拼 EFI stub 时用），wrap 进 PATH。上游测试要
;;; efivarfs/TPM 模拟器，沙箱内不可跑。
(define-public sbctl
  (package
    (name "sbctl")
    (version "0.18")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/foxboron/sbctl/releases/download/"
             version "/sbctl-" version ".tar.gz"))
       (sha256
        (base32 "0kaq7ibsf2p5rqslg3pmyd0anq9v8x2ss09dvz7sw2jv2hdlax6j"))))
    (build-system go-build-system)
    (arguments
     (list #:import-path "github.com/foxboron/sbctl/cmd/sbctl"
           #:unpack-path "github.com/foxboron/sbctl"
           #:install-source? #f
           #:tests? #f
           #:phases
           #~(begin
               (use-modules (guix build utils))
               (modify-phases %standard-phases
                 ;; GOPATH union 里依赖是符号链接树，go:embed 不跟随，
                 ;; piv-go 嵌入的 YubiICO CA PEM 会报 irregular file。
                 ;; 构建前把符号链接文件实体化（distrobox-se 同法）。
                 (add-before 'build 'materialize-symlinks
                   (lambda _
                     (for-each
                      (lambda (file)
                        (when (eq? (stat:type (lstat file)) 'symlink)
                          (let ((target (readlink file)))
                            (delete-file file)
                            (copy-recursively target file))))
                      (find-files (string-append (getenv "GOPATH") "/src")))))
                 ;; piv-go 经 cgo 链接 libpcsclite，pkg-config 只给
                 ;; -L 不给 rpath，补一条 -Wl,-rpath 让 validate-runpath
                 ;; 通过、运行时也能找到库。
                 (add-before 'build 'set-cgo-ldflags
                   (lambda* (#:key inputs #:allow-other-keys)
                     (let ((rpath (string-append
                                   "-Wl,-rpath,"
                                   (assoc-ref inputs "pcsc-lite") "/lib"))
                           (old (getenv "CGO_LDFLAGS")))
                       (setenv "CGO_LDFLAGS"
                               (if old (string-append old " " rpath) rpath)))))
                 (add-after 'install 'wrap-tools
                   (lambda* (#:key outputs inputs #:allow-other-keys)
                     (wrap-program
                      (string-append (assoc-ref outputs "out") "/bin/sbctl")
                      `("PATH" prefix
                        ,(list (string-append (assoc-ref inputs "util-linux")
                                              "/bin")
                               (string-append (assoc-ref inputs "binutils")
                                                "/bin"))))))))))
    (native-inputs (list pkg-config))
    (inputs
     (list binutils
           pcsc-lite
           util-linux
           go-github-com-fatih-color
           go-github-com-foxboron-go-tpm-keyfiles
           go-github-com-foxboron-go-uefi
           go-github-com-go-piv-piv-go-v2
           go-github-com-goccy-go-yaml
           go-github-com-google-certificate-transparency-go
           go-github-com-google-go-attestation
           go-github-com-google-go-tpm
           go-github-com-google-go-tspi
           go-github-com-google-uuid
           go-github-com-landlock-lsm-go-landlock
           go-github-com-pkg-errors
           go-github-com-spf13-afero
           go-github-com-spf13-cobra
           go-github-com-spf13-pflag
           go-golang-org-x-crypto
           go-golang-org-x-exp
           go-golang-org-x-sys
           go-golang-org-x-text
           go-golang-org-x-xerrors
           go-kernel-org-pub-linux-libs-security-libcap-psx))
    (home-page "https://github.com/foxboron/sbctl")
    (synopsis "Secure Boot key manager for EFI binaries")
    (description "sbctl is a Secure Boot manager: it creates the
platform, key-exchange and signature databases, enrolls them into
firmware variables, signs EFI binaries such as Limine, and verifies
that every file in the boot chain on the EFI system partition carries
a valid signature.")
    (license license:expat)))

;; shim 是 Secure Boot 链里固件之后的第一级：它由固件的微软/厂商
;; 密钥（或 enroll 进 db 的自有密钥）验证后加载，再用 MOK 名单验证
;; 第二级引导（本配置下为 Limine），MokManager 允许在开机时交互
;; enroll 新 MOK。本包从源码构建、未签名：从源码构建的 shim 不可能
;; 带微软签名（私钥在微软手中），固件信任须靠 enroll 自己的 PK/db
;; （见 sbctl）；无自有 PK enroll 权限的环境应使用发行版的
;; shim-signed 预签名二进制，本包不提供冒充。模块 gnu-efi 随
;; release tarball 一起分发。
;;
;; 安装走 install-as-data 落到 share/shim/<version>/x86_64/，不直接
;; 写 ESP——由用户按 Guix System 部署把文件放到 ESP 的
;; EFI/<EFIDIR>/ 下。DEFAULT_LOADER 指向 Limine，开机未设 BootOrder
;; 时 shim 直接加载 Limine。源码 SPDX 头多为 BSD-2-Clause-Patent，
;; 仓内 COPYRIGHT 为 BSD-3-Clause，此处按 COPYRIGHT 记 bsd-3。
(define-public shim
  (package
    (name "shim")
    (version "16.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/rhboot/shim/releases/download/"
             version "/shim-" version ".tar.bz2"))
       (sha256
        (base32 "00ynn4v6kkw2gz76yhrhqskjj8s18brw0ha2finc1wnq5399qca6"))))
    (build-system gnu-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (delete 'configure)
          (replace 'install
            (lambda* (#:key outputs #:allow-other-keys)
              (invoke "make" "install-as-data"
                      (string-append "prefix=" (assoc-ref outputs "out"))
                      "EFIDIR=BOOT"
                      "DEFAULT_LOADER=\\\\limine_x64.efi"))))
      #:make-flags
      #~(list (string-append "prefix=" #$output)
              "EFIDIR=BOOT"
              "DEFAULT_LOADER=\\\\limine_x64.efi")))
    (native-inputs (list dos2unix openssl perl))
    (inputs (list elfutils util-linux))
    (home-page "https://github.com/rhboot/shim")
    (synopsis "First-stage EFI bootloader for Secure Boot")
    (description "shim is a first-stage UEFI bootloader: firmware
verifies it against the Secure Boot signature database, then it uses
the Machine Owner Key list to verify and load the second-stage
bootloader.  Its MokManager lets users enroll new owner keys at boot
time.  Built from source here, so it is unsigned and must be signed
with a locally enrolled key before firmware will trust it.")
    (license license:bsd-3)
    (supported-systems '("x86_64-linux"))))
