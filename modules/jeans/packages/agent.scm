;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

;;; AI agent packages: prebuilt coding-agent binaries (CLI and desktop)
;;; and AI-powered editors, consolidated from tools.scm and desktop.scm.

(define-module (jeans packages agent)
  #:export (disable-electron-updater-phase
            prefer-electron-wayland-phase
            prefer-electron-wayland-hint-phase)
  #:use-module (gnu packages)
  #:use-module (gnu packages audio)        ; alsa-lib
  #:use-module (gnu packages backup)       ; libarchive
  #:use-module (gnu packages base)         ; glibc, binutils, coreutils, tar, sed
  #:use-module (gnu packages bash)         ; bash-minimal, static-bash
  #:use-module (gnu packages busybox)      ; busybox (layerfs Sandbox 镜像)
  #:use-module (gnu packages bootstrap)    ; glibc-dynamic-linker
  #:use-module (gnu packages compression)  ; xz, gzip, zstd
  #:use-module (gnu packages cups)         ; cups
  #:use-module (gnu packages curl)         ; curl
  #:use-module (gnu packages elf)          ; patchelf
  #:use-module (gnu packages fonts)        ; font-ibm-plex
  #:use-module (gnu packages fontutils)    ; fontconfig
  #:use-module (gnu packages freedesktop)  ; libappindicator
  #:use-module (gnu packages gcc)          ; gcc "lib"
  #:use-module (gnu packages gl)           ; mesa
  #:use-module (gnu packages glib)         ; glib, dbus
  #:use-module (gnu packages gnome)        ; libsoup, glib-networking, gnome-keyring,
                                           ; libsecret
  #:use-module (gnu packages golang)       ; go
  #:use-module (gnu packages gstreamer)    ; gstreamer, gst-plugins-base/good/bad
  #:use-module (gnu packages gtk)          ; gtk, gtk+, cairo, pango, harfbuzz,
                                           ; graphene, gdk-pixbuf, at-spi2-core,
                                           ; gtk4-layer-shell
  #:use-module (gnu packages image)        ; libjpeg-turbo, libpng
  #:use-module (gnu packages imagemagick)  ; convert（图标缩放）
  #:use-module (gnu packages linux)        ; eudev
  #:use-module (gnu packages nss)          ; nss, nss-certs
  #:use-module (gnu packages ncurses)
  #:use-module (gnu packages networking)   ; socat
  #:use-module (gnu packages node)         ; node
  #:use-module (gnu packages node-xyz)     ; node-bindings
  #:use-module (gnu packages pkg-config)   ; pkg-config
  #:use-module (gnu packages pulseaudio)   ; pulseaudio
  #:use-module (gnu packages python)       ; python (asar 定长替换, layerfs bundle)
  #:use-module (gnu packages regex)        ; oniguruma
  #:use-module (gnu packages rust)         ; rust
  #:use-module (gnu packages rust-apps)    ; ripgrep
  #:use-module (gnu packages sqlite)       ; sqlite-next
  #:use-module (gnu packages tls)          ; openssl
  #:use-module (gnu packages version-control) ; git
  #:use-module (gnu packages video)        ; libvpx
  #:use-module (gnu packages virtualization) ; bubblewrap
  #:use-module (gnu packages vulkan)       ; vulkan-loader
  #:use-module (gnu packages web)          ; json-c
  #:use-module (gnu packages webkit)       ; webkitgtk, webkitgtk-for-gtk3
  #:use-module (gnu packages xdisorg)      ; libxkbcommon
  #:use-module (gnu packages xml)          ; expat
  #:use-module (gnu packages xorg)         ; libx11, libxcb, libxcomposite, ...
  #:use-module (guix utils)                ; version-major+minor
  #:use-module (guix build-system cargo)   ; bot-glance, dsh-tui, oo7 等 Rust 源码包
  #:use-module (guix build-system copy)    ; opencode-bin
  #:use-module (guix build-system go)      ; cindy-browser-native
  #:use-module (guix build-system gnu)     ; the rest
  #:use-module (guix build-system node)    ; node-better-sqlite3
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)         ; layerfs (git-fetch)
  #:use-module (guix modules)              ; source-module-closure
  #:use-module (guix packages)
  #:use-module (jeans build-system binary)
  #:use-module (jeans build-system electron)
  #:use-module (jeans licenses)
  #:use-module (jeans packages rust-crates) ; bot-glance、dsh-tui 等 cargo inputs
  #:use-module (jeans telemetry)
  #:use-module ((guix licenses)
                #:prefix license:)
  #:use-module ((nonguix licenses)
                #:prefix license:))

;;; NOTE: 三个 helper 保留给尚未迁移到 electron-build-system 的包；实际逻辑
;;; 由 (jeans build electron) 的 builder procedure 提供。

(define (with-electron-build-module phase)
  (with-imported-modules '((jeans build electron))
    phase))

(define (disable-electron-updater-phase application-directory)
  (with-electron-build-module
   #~(begin
       (use-modules ((jeans build electron) #:prefix electron:))
       (lambda* (#:key outputs #:allow-other-keys)
         (electron:disable-electron-updater-phase
          #:outputs outputs
          #:application-directory #$application-directory)))))

(define (prefer-electron-wayland-phase program)
  (with-electron-build-module
   #~(begin
       (use-modules ((jeans build electron) #:prefix electron:))
       (lambda* (#:key outputs #:allow-other-keys)
         (electron:prefer-electron-wayland-phase
          #:outputs outputs
          #:program #$program
          #:wayland? 'inject-flags)))))

;; Variant for Electron apps whose own argv parser rejects Chromium's
;; --ozone-platform flags (Paseo): prefer Wayland by exporting Electron's
;; native ELECTRON_OZONE_PLATFORM_HINT instead of injecting flags.  Only
;; applied when the user has not chosen a platform themselves.
(define (prefer-electron-wayland-hint-phase program)
  (with-electron-build-module
   #~(begin
       (use-modules ((jeans build electron) #:prefix electron:))
       (lambda* (#:key outputs #:allow-other-keys)
         (electron:prefer-electron-wayland-hint-phase
          #:outputs outputs
          #:program #$program
          #:wayland? 'hint-env)))))

;;; CodeWhale: multi-provider AI coding agent for the terminal (Rust).
;;;
;;; The upstream tar.gz ships two statically-linked (static-pie) Rust
;;; ELF binaries with no interpreter and no NEEDED entries:
;;;   - codewhale      ; the entrypoint launcher (also serves as the TUI)
;;;   - codew          ; short alias of codewhale
;;;
;;; Upstream dropped the separate codewhale-tui binary in v0.9.5; the
;;; installer only refreshes a legacy codewhale-tui if one already exists.
;;; Being fully static, no patchelf or ld-linux wrapper is needed — just
;;; unpack the archive, restore the executable bit (the tarball stores the
;;; binaries as 0644) and install both into bin/.

(define-public codewhale-bin
  (package
    (name "codewhale-bin")
    (version "0.10.6")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/Hmbown/CodeWhale/releases/download/"
             "v" version "/codewhale-linux-x64.tar.gz"))
       (sha256
        (base32 "1xn8ffjzg8cqxdm0qmwna37i8kxywkbd72gdq6gwkppc6fdpg9xk"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:install-plan
      #~'(("codewhale" "bin/codewhale")
          ("codew" "bin/codew"))
      ;; Fully static: no patchelf.  The archive stores the binaries as
      ;; 0644, so restore the executable bit before install.
      #:patchelf? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'install 'fix-permissions
            (lambda _
              (for-each (lambda (b) (chmod b #o755))
                        '("codewhale" "codew")))))))
    (properties `((upstream-name . "codewhale")))
    (home-page "https://codewhale.net")
    (synopsis "Multi-provider AI coding agent for the terminal")
    (description
     "CodeWhale is a coding agent for the terminal that works with any model.
It reads code, edits files, runs commands, checks the results, and keeps going
until a task is done or it needs you.  It ships a TUI for interactive work and
@code{codewhale exec} for scripts and CI, supports 30+ providers (DeepSeek,
Claude, GPT, Kimi, GLM, OpenRouter, vLLM, Ollama, ...) through one runtime,
runs durable multi-worker fleets, and gates risk with OS sandboxing,
per-tool-call hooks and side-git snapshots.  Written in Rust, MIT-licensed,
and runs entirely on your machine.  This package provides the prebuilt binary
release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Pi is an MIT-licensed, Bun-compiled coding-agent CLI.  The Linux release
;;; keeps the executable and its themes, WASM asset, export templates and
;;; native X11 helper in one directory.  Bun compiled executables are
;;; self-locating, so keep that layout and the real pi filename intact.
(define-public pi-bin
  (package
    (name "pi-bin")
    (version "1.12.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/earendil-works/pi/releases/download/v"
             version "/pi-linux-x64.tar.gz"))
       (sha256
        (base32 "0rh939qp22y3cvpvwjvyj50g7w8sa91z6azaws80p6mlz2g56glr"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan #~'(("./" "libexec/pi/"))
      #:patchelf? #f
      #:wrap? #f
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (executable (string-append out "/libexec/pi/pi"))
                     (ld-so (string-append (assoc-ref inputs "glibc")
                                           #$(glibc-dynamic-linker)))
                     (library-path
                      (string-join
                       (map (lambda (label)
                              (string-append (assoc-ref inputs label) "/lib"))
                            '("glibc" "gcc:lib" "libxcb" "libxau"
                              "libxdmcp"))
                       ":"))
                     (wrapper (string-append bin "/pi")))
                (mkdir-p bin)
                (call-with-output-file wrapper
                  (lambda (port)
                    (format port "#!~a/bin/bash~%"
                            (assoc-ref inputs "bash-minimal"))
                    (format port "if [ -z \"$NIX_LD\" ]; then export NIX_LD=\"~a\"; fi~%"
                            ld-so)
                    (format port
                            (string-append
                             "if [ -n \"$NIX_LD_LIBRARY_PATH\" ]; then~%"
                             "  export NIX_LD_LIBRARY_PATH=\"~a:$NIX_LD_LIBRARY_PATH\"~%"
                             "else~%  export NIX_LD_LIBRARY_PATH=\"~a\"~%fi~%")
                            library-path library-path)
                    (format port
                            (string-append
                             "if [ -n \"$LD_LIBRARY_PATH\" ]; then~%"
                             "  export LD_LIBRARY_PATH=\"~a:$LD_LIBRARY_PATH\"~%"
                             "else~%  export LD_LIBRARY_PATH=\"~a\"~%fi~%")
                            library-path library-path)
                    (format port "exec ~a \"$@\"~%" executable)))
                (chmod wrapper #o755)))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("gcc:lib" ,gcc "lib")
       ("glibc" ,glibc)
       ("libxcb" ,libxcb)
       ("libxau" ,libxau)
       ("libxdmcp" ,libxdmcp)))
    (properties `((upstream-name . "pi")))
    (home-page "https://pi.dev")
    (synopsis "Minimal, extensible agent harness for the terminal")
    (description
     "Pi is a minimal, extensible agent harness for the terminal.  It can be
customized with extensions, skills, prompt templates and themes, and supports
interactive, print, JSON and RPC modes.  This package provides the upstream
prebuilt Linux release.  On Guix System, enable the nix-ld service to run this
prebuilt binary.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Cindy Chrome（my-browser 插件）的 native messaging host。
;;;
;;; 扩展在 Chrome 里调 chrome.runtime.sendNativeMessage 起这个 host：host 先
;;; 校验「调用方是不是可信浏览器」，再把连接令牌 POST 给 Cindy 本地桥，完成
;;; 自动配对。上游只认 /opt/google/chrome/chrome、/usr/lib/chromium/chromium
;;; 这类发行版路径（直接读 /proc/<ppid>/exe），Guix 的 store 路径一律判
;;; BROWSER_CALLER_UNVERIFIED，扩展就永远停在「等待配对」。
;;;
;;; 源码逐字取自上游 0.4.95（cindy-official-plugins/my-browser/native-host，
;;; Apache-2.0，只有 main.go + parent_linux.go + go.mod）；补丁见
;;; jeans/patches/cindy-browser-native-guix-browsers.patch。上游改协议时 diff
;;; 这三份文件即可，别在此处另写实现。
;;;
;;; 目录路径由 go.mod 定位：search-path 只认普通文件，对目录返回 #f；而
;;; -L modules 下 current-source-directory 也是 #f。
(define %cindy-native-host-directory
  (dirname (canonicalize-path
            (search-path %load-path
                         "jeans/packages/cindy/native-host/go.mod"))))

(define %cindy-browser-native-source
  (local-file %cindy-native-host-directory
              "cindy-browser-native-0.4.95"
              #:recursive? #t))

(define %cindy-browser-native-patch
  (local-file (canonicalize-path
               (search-path
                %load-path
                "jeans/patches/cindy-browser-native-guix-browsers.patch"))))

(define-public cindy-browser-native
  (package
    (name "cindy-browser-native")
    (version "0.4.95")
    (source %cindy-browser-native-source)
    (build-system go-build-system)
    (arguments
     (list #:import-path "cindy-browser-native"
           #:install-source? #f
           #:tests? #f
           ;; go-build-system 的 lower 不接 #:patches，只能在 unpack 后自己打。
           #:phases
           #~(modify-phases %standard-phases
               (add-after 'unpack 'patch-guix-browsers
                 (lambda* (#:key import-path #:allow-other-keys)
                   (with-directory-excursion
                       (string-append (getenv "GOPATH") "/src/" import-path)
                     (invoke "patch" "--batch" "-p1" "-i"
                             #$%cindy-browser-native-patch)))))))
    (home-page "https://github.com/makecindy/cindy-official-plugins")
    (synopsis "Native messaging host for the Cindy Chrome extension")
    (description
     "This package provides the native messaging host that the Cindy Chrome
browser extension uses to bind to the Cindy desktop application.  The
upstream host only trusts browsers installed under /opt and /usr/lib; this
build also accepts a browser packaged in the store, which is how Guix
installs Chromium and friends.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux" "aarch64-linux"))))

;;; Cindy: open-source AI agent desktop client (Electron, Apache-2.0).
;;;
;;; The upstream .deb (data.tar.zst, unlike the xz used by opencode/paseo)
;;; installs an Electron bundle under /usr/lib/cindy:
;;;   - Cindy                 the Electron main executable (GUI entry)
;;;   - chrome-sandbox        setuid sandbox helper; installed but not
;;;                           setuid-root (namespace sandbox suffices)
;;;   - resources/app.asar.unpacked/node_modules/...  native addons
;;;     (better-sqlite3, node-pty, sharp) in nested directories; sharp
;;;     carries its own $ORIGIN-relative RPATH pointing at the bundled
;;;     libvips, so patchelf must --prepend-rpath (existing RPATH kept)
;;;     rather than --set-rpath.
;;;   - resources/tools/ripgrep/rg   statically linked, shipped as-is.
;;;   - resources/tools/remote-desktop/cindy-linux-desktop-{capture,
;;;     clipboard,input}  Wayland 远程桌面 sidecar，NEEDED
;;;     libwayland-client/libturbojpeg/libpng——对应 wayland、
;;;     libjpeg-turbo、libpng 三个 input，升级时重查。
;;;
;;; @img/ 子树（sharp 的预编译 libvips 与 .node）自包含：$ORIGIN RPATH
;;; 已自足，patchelf-exclude 原样保留。libvips-cpp.so 的 .init 紧贴
;;; ELF 头（vaddr 0x25c），patchelf 扩 phdr 将其移位后不更新 DT_INIT，
;;; patch 即变砖（ld.so 调旧址段错误，0.1.103 实证）。
;;;
;;; Sidecars proxy.mjs / cc-mgr.mjs are "#!/usr/bin/env node" scripts;
;;; Electron spawns them via ELECTRON_RUN_AS_NODE, so no Node.js input.
;;; electron-updater: no resources/package-type file in this bundle, so
;;; the disable-electron-updater phase is unnecessary.
;;;
;;; Linux 分支的系统工具与浏览器探测全部写死成 /usr/bin/... 绝对路径（
;;; google-chrome、chromium、loginctl、wl-paste、python3、grim、xdotool、
;;; tar、hyprctl …），Guix System 只有 /usr/bin/env，于是浏览器自动化报
;;; 「未检测到本机浏览器」，锁屏、远程桌面凭据/输入 sidecar、本地模型
;;; 解包也一并静默降级。同一批代码还假设 POSIX 标配的 /bin/bash、/bin/zsh、
;;; /bin/ps、/bin/true（Guix 只有 /bin/sh），那些是 spawn/execFile 的目标，
;;; 落空即 ENOENT——强制退出、脚本导入、用户级工具安装、进程身份探测
;;; 全在里面。patch-guix-bin-paths 阶段（见 jeans/build/asar-guix-paths.py
;;; 的 cindy 表）注入 gxResolveBin() 把命中字面量改走
;;; /run/current-system/profile/bin → ~/.guix-home/profile/bin → $PATH；该
;;; 阶段整包重打包，必须排在 patch-bootstrap-tdz 之后。
;;; resources/ 下不在 asar 里的 pi-manager.mjs 另有固定 PATH，由
;;; patch-resource-paths 就地替换。

;;; 0.1.143 的 Linux bundle（app.asar 内成对的上游 .deb 字节一致）把
;;; withAvailabilityPolicyMutation 的 const 声明排在 bootstrap-electron-*.js
;;; 里使用它的模块之后：模块顶层构造 device-link settings 时触发
;;; "Cannot access 'withAvailabilityPolicyMutation' before initialization"，
;;; 主进程启动即死。这里等长移动声明到使用点之前（文件字节数不变，
;;; asar offset 表无需重算）；该 app 的 asar integrity fuse 已开启，
;;; header 里每个文件带 SHA256，故同步重算整文件与 4MiB 分块哈希。
;;; 上游修复后（声明已在使用点之前或锚点消失）脚本自行跳过。
(define %cindy-bootstrap-tdz-patch
  (string-append
   "import sys,json,struct,hashlib\n"
   "d=bytearray(open(sys.argv[1],'rb').read())\n"
   "hs=struct.unpack('<I',d[12:16])[0]\n"
   "h=json.loads(bytes(d[16:16+hs]))\n"
   "base=(16+hs+7)&~7\n"
   "def find(n):\n"
   "    for k,v in n.get('files',{}).items():\n"
   "        if 'files' in v:\n"
   "            r=find(v)\n"
   "            if r: return r\n"
   "        elif k.startswith('bootstrap-electron-'): return v\n"
   "    return None\n"
   "e=find(h)\n"
   "assert e is not None, 'bootstrap-electron-*.js not found'\n"
   "D='const{withAvailabilityPolicyLock,rememberAvailabilityShare,"
   "withAvailabilityPolicyMutation}=createAvailabilityPolicy("
   "disableShareAvailability);'\n"
   "U='withAvailabilityPolicyMutation}),settingsStore_desktop='\n"
   "A='const{readDeviceLinkSettings'\n"
   "off=int(e['offset']);size=int(e['size']);st=base+off\n"
   "s=bytes(d[st:st+size]).decode('utf-8','surrogateescape')\n"
   "if s.count(D)!=1 or U not in s or s.find(D)<s.find(U):\n"
   "    print('cindy: bootstrap TDZ already fixed, skipping')\n"
   "    sys.exit(0)\n"
   "ui=s.find(U);di=s.find(D);ai=s.rfind(A,0,ui)\n"
   "assert ai>0 and di>ui\n"
   "ns=s[:ai]+D+s[ai:di]+s[di+len(D):]\n"
   "assert len(ns)==len(s)\n"
   "nb=ns.encode('utf-8','surrogateescape')\n"
   "assert len(nb)==size\n"
   "it=e.get('integrity')\n"
   "if it:\n"
   "    nh=hashlib.sha256(nb).hexdigest()\n"
   "    nbl=[hashlib.sha256(nb[i:i+4194304]).hexdigest()"
   " for i in range(0,len(nb),4194304)]\n"
   "    hdr=bytearray(bytes(d[16:16+hs]))\n"
   "    assert bytes(hdr).count(it['hash'].encode())==1\n"
   "    hdr=bytearray(bytes(hdr).replace(it['hash'].encode(),nh.encode()))\n"
   "    assert len(nbl)==len(it['blocks'])\n"
   "    for o,n in zip(it['blocks'],nbl):\n"
   "        assert len(o)==64 and bytes(hdr).count(o.encode())==1\n"
   "        hdr=bytearray(bytes(hdr).replace(o.encode(),n.encode()))\n"
   "    d[16:16+hs]=hdr\n"
   "d[st:st+size]=nb\n"
   "open(sys.argv[1],'wb').write(d)\n"
   "print('cindy: moved withAvailabilityPolicyMutation declaration "
   "before use site')\n"))

;;; 预编译 Electron 应用共用：把 bundle 里写死的系统路径改走 Guix profile
;;; （详见 jeans/build/asar-guix-paths.py 与它在 SPECS 里的 per-app 锚点表）。
;;; 目前用它的是 cindy-cn-bin、qoder-cn、zcode；新包只需加一条 SPECS。
(define %asar-guix-paths-script
  (local-file (canonicalize-path
               (search-path %load-path "jeans/build/asar-guix-paths.py"))
              "asar-guix-paths.py"))

;;; 构建期从 app.asar 抽子树（并把 app.asar.unpacked 合并回来）。
;;; 目前用它的是 deepseek-harness-bin：官方桌面 AppImage 把 dsh 运行时打在
;;; app.asar 的 dsh/ 下，CLI 包需要把它还原成普通 node_modules 树。
(define %asar-extract-script
  (local-file (canonicalize-path
               (search-path %load-path "jeans/build/extract-asar.py"))
              "extract-asar.py"))

(define-public cindy-cn-bin
  (package
    (name "cindy-cn-bin")
    (version "0.1.218")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/makecindy/cindy/releases/download/"
             "v" version "/cindy-" version "-linux-x64-cn.deb"))
       (sha256
        (base32 "1jwjx24f378p8jbhvvkxwkm1vgdvjls22h5dagya3fl4ds2rmafi"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "cindy"
      #:app-dir "lib/cindy"
      #:application-directory "cindy"
      ;; safeStorage 凭据持久化需要会话 secrets 服务：inputs 能定位到 gdbus /
      ;; gnome-keyring-daemon / gcr-prompter（即含 glib:bin / gnome-keyring /
      ;; gcr-3 三个输入）便自动启用 build/electron.scm 的
      ;; ensure-secret-service-phase（探测在位就不动，缺服务才兜底拉
      ;; gnome-keyring；用户显式 --password-store 永远最优先）。
      #:unpack-method 'deb-zst
      #:install-plan
      #~'(("usr/lib/cindy" "lib/cindy")
          ("usr/share/applications/cindy.desktop"
           "share/applications/cindy.desktop")
          ("usr/share/pixmaps/cindy.png"
           "share/pixmaps/cindy.png"))
      ;; sharp's .node addons carry $ORIGIN-relative RPATH resolving the
      ;; bundled libvips: prepend instead of replacing.
      #:preserve-rpath? #t
      ;; @img/：$ORIGIN RPATH 自足，patch 反而触发 DT_INIT 失步 bug（见包
      ;; 上方注释）。
      #:patchelf-exclude
      #~'("lib/cindy/resources/app.asar.unpacked/node_modules/@img/")
      #:desktop-files
      #~'(("share/applications/cindy.desktop"
           "bin/cindy"
           "share/pixmaps/cindy.png"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          (add-after 'install 'install-native-host
            (lambda _
              ;; Cindy 把 host 复制到 ~/.local/share/Cindy/browser-native/ 再写
              ;; NativeMessagingHosts 清单；补丁后的 JS 优先读这里
              ;; （lib/cindy/native-host/），读不到才回落到插件自带的那份。
              (let* ((out #$output)
                     (dir (string-append out "/lib/cindy/native-host"))
                     (dst (string-append dir "/cindy-browser-native"))
                     (src (string-append #$(this-package-input
                                           "cindy-browser-native")
                                         "/bin/cindy-browser-native")))
                (mkdir-p dir)
                (copy-file src dst)
                (chmod dst #o755))))
          (add-after 'install 'patch-resource-paths
            (lambda _
              ;; pi-manager 用固定 PATH 起 `bash -c`。Node 使用子进程 env
              ;; 里的 PATH 去 execvp，Guix 下 /usr/bin:/bin:/usr/local/bin 里没有
              ;; bash，spawn 直接 ENOENT，pi 会话根本起不来。
              (substitute*
                  (string-append #$output
                                 "/lib/cindy/resources/pi-manager/pi-manager.mjs")
                (("PATH: \"/usr/bin:/bin:/usr/local/bin\",")
                 (string-append
                  "PATH: (process.env.PATH || \"\") + "
                  "\":/usr/bin:/bin:/usr/local/bin\",")))))
          (add-after 'install 'patch-bootstrap-tdz
            (lambda _
              (invoke "python3" "-c" #$%cindy-bootstrap-tdz-patch
                      (string-append #$output
                                     "/lib/cindy/resources/app.asar"))))
          ;; 必须在 patch-bootstrap-tdz 之后：那个脚本做定长替换并重算受影响
          ;; 成员的哈希，本阶段整包重打包（offset 与全部 integrity 重排），
          ;; 顺序反过来会把前者的成果算进旧偏移。
          (add-after 'patch-bootstrap-tdz 'patch-guix-bin-paths
            (lambda _
              (invoke "python3" #$%asar-guix-paths-script "cindy"
                      (string-append #$output
                                     "/lib/cindy/resources/app.asar"))))
          (add-after 'patchelf
                     'install-bin
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (exe (string-append out "/lib/cindy/Cindy")))
                (mkdir-p bin)
                (symlink exe (string-append bin "/cindy"))))))))
    (native-inputs (list binutils python tar xz zstd))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("cindy-browser-native" ,cindy-browser-native)
              ("nss-certs" ,nss-certs)
              ("cairo" ,cairo)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("gcr" ,gcr-3)
              ("glibc" ,glibc)
              ("glib" ,glib)
              ("glib:bin" ,glib "bin")
              ("gnome-keyring" ,gnome-keyring)
              ("gtk+" ,gtk+)
              ("json-c" ,json-c)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libjpeg-turbo" ,libjpeg-turbo)
              ("libpng" ,libpng)
              ("libsecret" ,libsecret)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nspr" ,nspr)
              ("nss" ,nss)
              ("pango" ,pango)
              ("wayland" ,wayland)))
    (properties `((upstream-name . "cindy")
                  (release-tag-prefix . "^v")))
    (home-page "https://github.com/makecindy/cindy")
    (synopsis "Open-source AI agent desktop client")
    (description
     "Cindy is an open-source AI agent desktop client that works out of the
box.  It provides task orchestration with multiple AI models, remote device
control, and a companion system.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

;;; codex-bin packages OpenAI's Codex CLI from the prebuilt "codex-package"
;;; release: the complete local package layout that 0.171.0+ requires to
;;; provision its app-server daemon -- bin/codex plus codex-code-mode-host,
;;; codex-exec-server, codex-path/rg and codex-resources/.  The bare
;;; single-binary tarball (codex-x86_64-unknown-linux-musl.tar.gz) makes the
;;; TUI exit with "this CLI has no complete local package".  Every ELF is
;;; static-pie with no interpreter, so it is installed as-is (no patchelf,
;;; no wrapper).  Upstream tags the Rust release line as "rust-vX.Y.Z" and
;;; mixes in -alpha pre-releases, hence the tag prefix.
(define-public codex-bin
  (package
    (name "codex-bin")
    (version "0.180.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/openai/codex/releases/download/rust-v"
             version
             "/codex-package-x86_64-unknown-linux-musl.tar.gz"))
       (sha256
        (base32 "1chcnw8dqcxgpaknnpd2mncx925x1wsxgfv7wwc5lzdbjb1vrf1c"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan
      #~'(("bin/" "bin/")
          ("codex-package.json" "codex-package.json")
          ("codex-path/" "codex-path/")
          ("codex-resources/" "codex-resources/"))
      #:patchelf? #f
      #:wrap? #f
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (replace 'unpack
            ;; 上游 tarball 没有统一顶层目录，gnu unpack 会 chdir 进第一个
            ;; 子目录 bin/，把 codex-package.json 与 codex-resources/ 留在
            ;; 上一层。直接 tar 解包，保持顶层布局。
            (lambda* (#:key source #:allow-other-keys)
              (invoke "tar" "xvf" source)))
          (add-after 'install 'make-executable
            (lambda _
              ;; daemon 安装前会校验这些文件的可执行位。
              (for-each (lambda (file)
                          (chmod (string-append #$output "/" file) #o755))
                        '("bin/codex"
                          "bin/codex-code-mode-host"
                          "bin/codex-exec-server"
                          "codex-path/rg"
                          "codex-resources/bwrap")))))))
    (properties '((upstream-name . "codex")
                  (release-tag-prefix . "^rust-v")))
    (home-page "https://github.com/openai/codex")
    (synopsis "OpenAI's coding agent that runs in the terminal")
    (description
     "Codex is OpenAI's local coding agent.  It reads and edits files and runs
commands in the current workspace, driving the model from the terminal.  This
package installs the upstream prebuilt Linux binary.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

;;; Crush: Charm's terminal coding agent (nonfree, FSL-1.1-MIT).  The .deb
;;; holds one `crush' Go ELF plus bash/fish/zsh completions and a man page.
;;; The 1.0.0 binary is fully static (no PT_INTERP, no .dynamic), so it is
;;; installed as-is: no patchelf and no glibc/gcc inputs.  Releases before
;;; 0.78.0 were dynamically linked — re-run `patchelf --print-interpreter'
;;; on every bump instead of trusting this comment (crush-bin 1bebb2e).
;;;
;;; bin/crush is a wrap-program wrapper; the real ELF lands in
;;; bin/.crush-real.  crush re-execs itself through os.Executable() for the
;;; detached server, pinentry and ssh-askpass helpers, which resolves to that
;;; same executable path inside the output, so the re-exec keeps working.
;;; The wrapper only fixes the environment:
;;;   - PATH gets bash (its `bash' tool and the interactive terminal run
;;;     `sh -c', shelling out to `$SHELL' or bare `sh'), coreutils, git (the
;;;     git tooling) and ripgrep (grep/glob shell out to `rg' and fall back to
;;;     an internal implementation without it);
;;;   - SSL_CERT_DIR is prefixed with nss-certs: Go's x509 pool honors it, and
;;;     a GUI-less session does not inherit Guix's store-provided value.
;;;
;;; Telemetry is PostHog and is off through the base opt-out table:
;;; shouldEnableMetrics() (internal/cmd/root.go) reads DO_NOT_TRACK.
;;;
;;; In-app update: the binary has no self-updater, but every start issues one
;;; GitHub `/releases/latest' request (internal/update) and shows a "new
;;; version" notice on mismatch.  Upstream exposes no env var or config key
;;; to switch that off (only DO_NOT_TRACK/CRUSH_DISABLE_METRICS for metrics
;;; and options.disable_metrics in crush.json), so it stays a read-only
;;; notification; version bumps remain with the channel auto-update CI.
;;;
;;; License evidence: LICENSE.md is FSL-1.1-MIT ("Functional Source License,
;;; Version 1.1, MIT Future License", Charmbracelet), source-available but
;;; nonfree, hence -bin and nonguix nonfree.
;;; Release evidence: tag v1.0.0 (stable, GitHub Latest), asset
;;; crush_1.0.0_amd64.deb (32 MB, sha256 taken from guix download).
(define-public crush-bin
  (package
    (name "crush-bin")
    (version "1.2.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/charmbracelet/crush/releases/download/v"
             version "/crush_" version "_amd64.deb"))
       (sha256
        (base32 "0ganr7jwx6ipkyx8pkgnxsq8sr1g58xhbhcif9m5ja6rfbap5bzv"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'deb
      #:install-plan
      #~'(;; No maintainer scripts in the .deb: bash/fish/zsh completions and
          ;; the man page sit at Debian paths, remapped to the Guix ones.
          ("usr/bin/crush" "bin/crush")
          ("etc/bash_completion.d/crush"
           "share/bash-completion/completions/crush")
          ("usr/share/fish/vendor_completions.d/crush.fish"
           "share/fish/vendor_completions.d/crush.fish")
          ("usr/share/zsh/site-functions/_crush"
           "share/zsh/site-functions/_crush")
          ("usr/share/man/man1/crush.1.gz"
           "share/man/man1/crush.1.gz"))
      #:patchelf? #f
      #:wrap-plan
      #~'(;; Path-type variables use prefix/append semantics so a user-set
          ;; value survives; SSL_CERT_DIR is a colon-separated directory list.
          ("bin/crush"
           ("PATH" ":" prefix
            (#$(file-append bash-minimal "/bin")
             #$(file-append coreutils-minimal "/bin")
             #$(file-append git "/bin")
             #$(file-append ripgrep "/bin")))
           ("SSL_CERT_DIR" ":" prefix
            (#$(file-append nss-certs "/etc/ssl/certs")))))))
    (inputs (list bash-minimal coreutils-minimal git ripgrep nss-certs))
    (properties `((upstream-name . "crush")))
    (home-page "https://github.com/charmbracelet/crush")
    (synopsis "AI-powered coding assistant that runs in the terminal")
    (description
     "Crush is an AI-powered coding assistant for the terminal.  It supports
multiple LLM providers over OpenAI- and Anthropic-compatible APIs, MCP servers,
LSP integration, and per-project sessions, and drives tools for file editing,
shell command execution and web fetching.  Configuration lives in
@file{~/.config/crush} (@code{crush.json}) and session data in
@file{~/.local/share/crush}.  This package provides the prebuilt Linux release.")
    (license (license:nonfree
              "https://github.com/charmbracelet/crush/blob/main/LICENSE.md"))
    (supported-systems '("x86_64-linux"))))

;;; Claude Code: Anthropic's agentic coding CLI (nonfree).  Every version is a
;;; GitHub release whose claude-linux-x64.tar.gz holds one `claude' ELF; the
;;; same build is also served from downloads.claude.ai (bare binary, zstd
;;; frame for 2.1.327+).  We take the GitHub tarball: it ships an
;;; upstream-signed SHASUMS256.txt, and its /download/v<version>/<asset> shape
;;; is what guix refresh can rewrite (asset name has no version, like
;;; omo-bin), so version bumps stay automatic with upstream-name "claude".
;;;
;;; The asset is a `bun build --compile' product: the JS bundle lives in the
;;; self-locating `.bun_*'/`.rodata' sections and bun finds it through
;;; /proc/self/exe, so patchelf (interpreter/RPATH rewrite) and stripping are
;;; both forbidden — they shift the ELF layout and bun then starts without its
;;; embedded bundle (nixpkgs pins dontStrip for the same reason).  Installed
;;; unpatched and unstripped; it runs through the system-wide
;;; nix-ld-service-type, whose default library list already covers its only
;;; NEEDED entries (readelf -d: libc/libm/libpthread/libdl/librt plus
;;; ld-linux-x86-64, max GLIBC_2.26 — all glibc).
;;;
;;; bin/claude is a thin launcher for the real Bun ELF in
;;; libexec/claude/claude.  It injects ripgrep, ps, bubblewrap and socat into
;;; PATH, sets the FHS compatibility variables, and defaults SSL_CERT_DIR to
;;; the nss-certs store while preserving a user-provided value.  Telemetry and
;;; the in-app updater are switched off by the opt-out phases from
;;; (jeans telemetry); FORCE_AUTOUPDATE_PLUGINS keeps plugin auto-update alive
;;; (plugin state is user-owned, under ~/.claude) despite DISABLE_AUTOUPDATER.
;;;
;;; License evidence: LICENSE.md is "© Anthropic PBC. All rights reserved.
;;; Use is subject to Anthropic's Commercial Terms of Service" — closed
;;; source, so no -bin marker and nonguix nonfree.
;;; Release evidence: tag v2.1.332 (stable, GitHub Latest), asset
;;; claude-linux-x64.tar.gz (184 MB), sha256 verified against SHASUMS256.txt.

(define-public claude-code
  (let ((native-env
         (telemetry-off-shell-snippet
          #:variables
          '(;; 内嵌的 rg 是 FHS 二进制，改走 PATH 上的 ripgrep。
            ("USE_BUILTIN_RIPGREP" . "0")
            ;; 抑制原生安装器的探测与迁移提示（store 只读，迁移必失败）。
            ("DISABLE_INSTALLATION_CHECKS" . "1")
            ;; 用系统 CA 库而非 bun 自带 roots，nss-certs / 企业 CA 才生效。
            ("CLAUDE_CODE_CERT_STORE" . "system")
            ;; DISABLE_AUTOUPDATER 会连带停掉插件市场更新；插件状态在用户
            ;; home，继续更新是安全的。
            ("FORCE_AUTOUPDATE_PLUGINS" . "1")))))
    (package
     (name "claude-code")
     (version "2.1.358")
     (source
      (origin
        (method url-fetch)
        (uri (string-append
              "https://github.com/anthropics/claude-code/releases/download/"
              "v" version "/claude-linux-x64.tar.gz"))
        (sha256
         (base32 "0xm4b7fxv79shp84dv4hlzyvg392x035n7h1fjclxhh54na07w6b"))))
     (build-system binary-build-system)
     (arguments
      (list
       #:unpack-method 'gnu-unpack
       #:install-plan
       #~'(("claude" "libexec/claude/claude"))
       ;; bun --compile self-locating binary: never patchelf, never strip, and
       ;; never wrap the ELF itself.  The launcher below execs this real file so
       ;; /proc/self/exe still resolves to the Bun binary.
       #:patchelf? #f
       #:wrap? #f
       #:phases
       #~(modify-phases %standard-phases
           (add-after 'install 'install-launcher
             (lambda* (#:key inputs #:allow-other-keys)
               (let* ((out #$output)
                      (bin (string-append out "/bin"))
                      (real (string-append out "/libexec/claude/claude"))
                      (launcher (string-append bin "/claude"))
                      (cert-dir (string-append
                                 (assoc-ref inputs "nss-certs")
                                 "/etc/ssl/certs"))
                      (path (string-join
                             (map (lambda (label)
                                    (string-append (assoc-ref inputs label)
                                                   "/bin"))
                                  '("ripgrep" "procps" "bubblewrap" "socat"))
                             ":")))
                 (mkdir-p bin)
                 (call-with-output-file launcher
                   (lambda (port)
                     (format port "#!~a/bin/bash~%"
                             (assoc-ref inputs "bash-minimal"))
                     (display #$native-env port)
                     (let ((path-suffix (string-append "$" "{PATH:+:$"
                                                        "PATH}")))
                       (format port "export PATH=\"~a~a\"~%" path path-suffix))
                     (format port
                             "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-~a}\"~%"
                             cert-dir)
                     (format port "exec \"~a\" \"$@\"~%" real)))
                 (chmod launcher #o555)))))))
     (inputs (list bash-minimal ripgrep procps bubblewrap socat nss-certs))
     (properties '((upstream-name . "claude")))
     (home-page "https://github.com/anthropics/claude-code")
     (synopsis "Anthropic's agentic coding tool that runs in the terminal")
     (description
      "Claude Code is Anthropic's agentic coding tool.  It reads and edits
files, runs commands, and drives long multi-step tasks from the terminal, with
MCP servers, sub-agents, hooks, skills and plugins.  Configuration and session
state live in @file{~/.claude}.  This package provides the prebuilt
@code{linux-x64} release and needs the @code{nix-ld} system service to run.")
     (license (license:nonfree
               "https://github.com/anthropics/claude-code/blob/main/LICENSE.md"))
     (supported-systems '("x86_64-linux")))))

;;; GitHub Copilot app: agent-native desktop client (Tauri + WebKitGTK).
;;;
;;; The upstream .deb bundles a 668 MB Tauri ELF (`github') plus a small
;;; `git-credential-copilot' helper, resources under usr/lib/GitHub Copilot/
;;; (onnxruntime .so, pulse audio plugin, copilot-sdk JS, terminal
;;; integration scripts, icons, sounds), and a .desktop entry + hicolor
;;; icons.  The data.tar is zstd-compressed, hence libarchive (bsdtar) is
;;; used for unpacking.
;;;
;;; Do not patchelf the giant binary: launch it via the Guix ld-linux
;;; wrapper with a --library-path assembled from every input's /lib.
;;; libsoup, javascriptcore and the rest come transitively from
;;; webkitgtk-for-gtk3.

;;; 跳过迁移：Tauri 包。resource_dir/sidecar 按 exe_dir 基准解析，基座通用
;;; install-plan 会打散布局；且主程序走手写 ld-linux wrapper（非 wrap-program），
;;; 基座表达不了，保留现状。
(define-public github-copilot
  (package
    (name "github-copilot")
    (version "1.8.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/github/app/releases/download/"
             "v" version "/GitHub-Copilot-linux-x64.deb"))
       (sha256
        (base32 "0vhgsnd0r8zaxzdpynvxn4cvdhfcrxgj52blpifcd9l7gb6k01qf"))))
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
              (invoke "bsdtar" "xf" #$source)
              (invoke "bsdtar" "xf" "data.tar.zst")))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (libexec (string-append out "/libexec/github-copilot"))
                     (bin (string-append out "/bin"))
                     ;; ld-linux dynamic loader from glibc.
                     (ld.so (string-append (assoc-ref inputs "glibc")
                                           #$(glibc-dynamic-linker)))
                     ;; Flat library-path of every input's /lib.
                     (lib-path (string-join
                                (map (lambda (input)
                                       (string-append (cdr input) "/lib"))
                                     inputs)
                                ":"))
                     (glib-lib (string-append (assoc-ref inputs "glib") "/lib"))
                     (gtk-lib (string-append (assoc-ref inputs "gtk+") "/lib"))
                     (gtk-share (string-append (assoc-ref inputs "gtk+") "/share"))
                     (webkitgtk-lib (string-append
                                     (assoc-ref inputs "webkitgtk-for-gtk3")
                                     "/lib"))
                     (webkitgtk-share (string-append
                                       (assoc-ref inputs "webkitgtk-for-gtk3")
                                       "/share"))
                     (gdk-pixbuf (assoc-ref inputs "gdk-pixbuf"))
                     (fontconf #$(this-package-input "fontconfig-minimal"))
                     (sh #$(this-package-input "bash-minimal")))
                ;; Main binary + credential helper.
                (mkdir-p libexec)
                (copy-file "usr/bin/github"
                           (string-append libexec "/github"))
                (chmod (string-append libexec "/github") #o755)
                (copy-file "usr/bin/git-credential-copilot"
                           (string-append libexec "/git-credential-copilot"))
                (chmod (string-append libexec "/git-credential-copilot") #o755)
                ;; Runtime resources (onnxruntime, native plugins, copilot-sdk,
                ;; terminal integration, icons, sounds).
                (copy-recursively "usr/lib/GitHub Copilot"
                                  (string-append libexec "/resources"))
                ;; ld-linux wrapper for the main app.
                (mkdir-p bin)
                (with-output-to-file (string-append bin "/github")
                  (lambda ()
                    (display
                     (string-append
                      "#!" sh "/bin/sh\n"
                      ;; 遥测默认关闭。github-copilot 二进制里 impeccable
                      ;; 分析库直接判 `IMPECCABLE_NO_TELEMETRY || DO_NOT_TRACK'，
                      ;; 因此通用表里的 DO_NOT_TRACK 就够；变量表见
                      ;; (jeans telemetry)，与其他包 wrapper 同源。
                      #$(telemetry-off-shell-snippet)
                      "export FONTCONFIG_FILE=" fontconf
                      "/etc/fonts/fonts.conf\n"
                      ;; Use prefix (not =) so the system XDG_DATA_DIRS
                      ;; (guix-home, current-system, shared-mime-info, ...)
                      ;; is preserved.  Overwriting it breaks gdk-pixbuf's
                      ;; loader/mime resolution: GTK aborts with
                      ;; "Unrecognized image file format (gdk-pixbuf-error-quark, 3)"
                      ;; before any window appears.
                      "export XDG_DATA_DIRS=" out "/share:"
                      gtk-share ":" webkitgtk-share
                      "${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\n"
                      "export GI_TYPELIB_PATH=" glib-lib "/girepository-1.0:"
                      gtk-lib "/girepository-1.0:"
                      webkitgtk-lib "/girepository-1.0:"
                      gdk-pixbuf "/lib/girepository-1.0\n"
                      "export GIO_EXTRA_MODULES=" glib-lib "/gio/modules\n"
                      ;; Let gdk-pixbuf pick up loaders via the Guix profile
                      ;; hook (GUIX_GDK_PIXBUF_MODULE_FILES) inherited from
                      ;; the environment, rather than pointing the upstream
                      ;; GDK_PIXBUF_MODULE_FILE at this package's partial
                      ;; 11-loader cache (no png/jpeg).
                      ;; The app dlopens native plugins / onnxruntime from its
                      ;; resource dir; keep it on the library path too.
                      "export LD_LIBRARY_PATH=" libexec "/resources"
                      "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\n"
                      "exec " ld.so " --argv0 " libexec "/github"
                      " --library-path " lib-path ":" libexec "/resources"
                      " " libexec "/github \"$@\"\n"))))
                (chmod (string-append bin "/github") #o755)
                ;; git-credential-copilot also needs ld-linux + libgcc_s.
                (with-output-to-file (string-append bin "/git-credential-copilot")
                  (lambda ()
                    (display
                     (string-append
                      "#!" sh "/bin/sh\n"
                      "exec " ld.so " --argv0 " libexec "/git-credential-copilot"
                      " --library-path " lib-path
                      " " libexec "/git-credential-copilot \"$@\"\n"))))
                (chmod (string-append bin "/git-credential-copilot") #o755))))
          (add-after 'install 'install-desktop-entry
            (lambda _
              (let* ((out #$output)
                     (apps (string-append out "/share/applications")))
                (mkdir-p apps)
                (copy-file "usr/share/applications/GitHub Copilot.desktop"
                           (string-append apps "/github-copilot.desktop"))
                (substitute* (string-append apps "/github-copilot.desktop")
                  (("Exec=github")
                   (string-append "Exec=" out "/bin/github"))
                  (("Icon=github")
                   "Icon=github")))))
          (add-after 'install-desktop-entry 'install-icons
            (lambda _
              (let* ((out #$output)
                     (icon-src "usr/share/icons/hicolor")
                     (icon-dst (string-append out "/share/icons/hicolor")))
                (copy-recursively icon-src icon-dst)))))))
    (native-inputs (list libarchive))
    (inputs `(("gcc:lib" ,gcc "lib")
              ("alsa-lib" ,alsa-lib)
              ("bash-minimal" ,bash-minimal)
              ("fontconfig-minimal" ,fontconfig)
              ("glibc" ,glibc)
              ("glib" ,glib)
              ("gtk+" ,gtk+)
              ("gdk-pixbuf" ,gdk-pixbuf)
              ;; tray-icon (used by Tauri for the taskbar tray) dlopens
              ;; libayatana-appindicator3.so.1 / libappindicator3.so.1 at
              ;; startup; missing it panics the whole app before any window
              ;; appears (see ~/.copilot/crash-reports/*).
              ("libappindicator" ,libappindicator)
              ("libsoup" ,libsoup)
              ("mesa" ,mesa)
              ("openssl" ,openssl)
              ("pulseaudio" ,pulseaudio)
              ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)))
    (properties `((upstream-name . "GitHub-Copilot")))
    (home-page "https://github.com/github/app")
    (synopsis "Agent-native GitHub Copilot desktop application")
    (description
     "The GitHub Copilot app is an agent-native desktop experience for
finding, running, steering, and landing software work across your GitHub
repositories.  It provides a single control center for starting and
steering local and cloud agent sessions, reviewing progress on shared
canvases, and tracking issues and pull requests.  Each local session runs
in its own isolated git worktree so multiple agents can work in parallel.
This is the unofficial Guix packaging of the prebuilt Linux x86_64
release; the application itself is proprietary.")
    (license (license:nonfree "https://github.com/github/app"))
    (supported-systems '("x86_64-linux"))))

;;; Herdr: terminal workspace manager that orchestrates multiple AI
;;; coding agents (Rust static-pie binary).
;;;
;;; The upstream release ships a single statically-linked (static-pie)
;;; Rust ELF binary with no interpreter and no NEEDED entries.  Being
;;; fully static, no patchelf or ld-linux wrapper is needed — just copy
;;; the raw binary to bin/ and make it executable (same approach as
;;; codewhale-bin).

(define-public herdr-bin
  (package
    (name "herdr-bin")
    (version "0.9.5")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ogulcancelik/herdr/releases/download/"
             "v" version "/herdr-linux-x86_64"))
       (sha256
        (base32 "17cjb6gxh2wna8vv4bil82dz0qflfrpjcckwswc037jaifyfin8l"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; Fully static raw ELF: 'file unpack restores the exec bit.
      #:unpack-method 'file
      #:install-plan
      #~'(("herdr-linux-x86_64" "bin/herdr"))
      #:patchelf? #f))
    (home-page "https://herdr.dev")
    (synopsis "Terminal workspace manager for AI coding agents")
    (description
     "Herdr is an agent multiplexer that lives in your terminal, orchestrating
multiple AI coding agents (Claude Code, Codex, and others) from a single
tmux-style session.  It owns persistent PTYs so sessions survive restarts and
can be reattached locally or over SSH, and exposes a Unix-domain socket API so
agents can spawn panes, run commands, read output and wait on each other.
This package provides the prebuilt binary release.")
    (license license:agpl3+)
    (properties `((upstream-name . "herdr")))
    (supported-systems '("x86_64-linux"))))

;;; Herdr desktop suite: the app window (herdrdev/herdr-app) and the core it
;;; drives (herdrdev/herdr-core), both Apache-2.0 with prebuilt releases from
;;; the vendor's own service.  Upstream's install.sh reads app/latest.json,
;;; unpacks <version>/herdr-app-linux-x86_64.tar.gz into ~/.local/share/herdr-app
;;; and installs the core from core/latest.json into ~/.local/bin only when no
;;; core exists; after that the app keeps the core current itself.
;;;
;;; The app tarball is a folder holding the ELF, its svg icon, LICENSE and
;;; THIRD-PARTY-NOTICES.  The ELF lives in lib/herdr-app/ so wrap-program's
;;; rename keeps it in a folder of its own; bin/herdr-app is the wrapper, and
;;; share/ carries the launcher entry and the icon.
;;;
;;; Self-update has to be switched off structurally.  src/update.rs calls a
;;; folder with herdr-app.svg next to the running executable "an installed
;;; release" (find_root), then downloads app/latest.json and unpacks the new
;;; build beside itself — in a read-only store every attempt fails and the
;;; window keeps offering a restart it can never apply.  Without that svg the
;;; build counts as "from source", which neither checks nor updates.  Hence the
;;; icon goes into share/icons/hicolor only, never beside the ELF.
;;;
;;; NEEDED is libxcb, libxkbcommon, libgcc_s, libm and libc; wgpu dlopen()s
;;; libEGL.so.1, libvulkan.so.1, libwayland-client.so.0, libwayland-egl.so.1,
;;; and xkbcommon-dl the xkbcommon-x11 plugin.  All of them are inputs and the
;;; RUNPATH #:app-dir puts on the ELF serves dlopen too (glibc looks up the
;;; caller's DT_RUNPATH), so the wrapper needs no LD_LIBRARY_PATH — which would
;;; otherwise leak into every terminal the app starts.
;;;
;;; Networking is always a subprocess: the app shells out to curl for manifests,
;;; release notes and feedback, and to `sh -c "curl … | sh"' (plus tar) for the
;;; herdr-core installer it offers when no core is on PATH.  Guix's curl has no
;;; compiled-in CA bundle, so the wrapper puts tar/curl/sh on PATH and adds
;;; nss-certs to SSL_CERT_DIR.
;;;
;;; Fonts panic the app on Guix, so this package ships the family GPUI asks
;;; for.  gpui-pre-linux's platform text system uses "IBM Plex Sans" as the
;;; system family (linux/platform.rs), and cosmic_text_system.rs resolves
;;; families by *exact* name against fontdb — fontconfig aliases and generic
;;; families never apply.  Its fallback stack is IBM Plex Sans, Lilex,
;;; Helvetica, Segoe UI, Ubuntu, Adwaita Sans, Cantarell, Noto Sans, DejaVu
;;; Sans, Arial.  A Guix profile that only carries Sarasa/Maple/LXGW matches
;;; none of them, so the first layout of ".SystemUIFont" (the Settings tooltip
;;; is enough) panics in text_system.rs:resolve_font_uncached.  fontdb also
;;; reads FONTCONFIG_FILE *instead of* ~/.config/fontconfig/fonts.conf, and
;;; Guix System has no /etc/fonts, so the wrapper points FONTCONFIG_FILE at
;;; share/herdr-app/fonts.conf: font-ibm-plex for the UI family plus the
;;; profile font roots so terminal glyph fallback (CJK) still finds them.  A
;;; session-set FONTCONFIG_FILE wins (`${VAR:-}`).  The override stops at the
;;; app: the wrapper also exports HERDR_APP_FONTCONFIG_ORIGINAL, and
;;; herdr-core-bin's wrapper puts that value back (or unsets it) before it
;;; hands out terminals — terminals and agents keep the session's fontconfig,
;;; only the app's own font database sees the extra family.
;;;
;;; The core is herdr-core-bin, installed as a hard input: the wrapper pins
;;; it with HERDR_CORE_DIRS, which src/core_bin.rs's find_host() reads before
;;; PATH and the usual install dirs (a settings.json "core" still wins; that
;;; is upstream's documented per-user override), and puts its bin/ ahead on
;;; PATH so mods and the terminals resolve the same hc.  A store core reports
;;; installed_by "system package manager" (client.rs::installed_by_path: the
;;; folder is not writable), so the app shows its version and leaves updating
;;; to this channel instead of running `hc update'.
;;;
;;; The two versions speak one protocol generation (app src/hc.rs GENERATION,
;;; core manifest "generation"); a core from a newer generation makes the app
;;; refuse it, so handlers/herdr_releases.py pins the constant and refuses
;;; cross-generation updates for both packages.

;;; Herdr core: the daemon that owns terminals and keeps them alive.
;;;
;;; Same release service as the app, its own version line and manifest
;;; (core/latest.json, "generation": 1).  The tarball is flat — herdr-core
;;; (static-pie, stripped), LICENSE, THIRD-PARTY-NOTICES — so there is no
;;; top-level folder to enter and nothing to patchelf.
;;;
;;; `hc' is the same binary under its short name: upstream's installer
;;; symlinks it only when no hc exists, and herdr-app looks for either name
;;; in the folder HERDR_CORE_DIRS names.
;;;
;;; bin/herdr-core is a two-line shell wrapper, not a patched binary: it takes
;;; the fontconfig override herdr-app-bin exports for its own window
;;; (HERDR_APP_FONTCONFIG_ORIGINAL) back out of the environment before
;;; exec'ing the real binary.  Terminals and agents are forked by the core, so
;;; that is the last point where the app's fontconfig can be kept from them.
;;; Run on its own (no marker) the wrapper is a no-op pass-through.  The
;;; telemetry/auto-update phases are off for this package: they only stamp
;;; env onto bin/ shell scripts, and this wrapper's whole job is to keep the
;;; app's environment out of the terminals it starts.
;;;
;;; Self-update: `hc update' refuses to replace a binary whose folder is not
;;; writable (cli/update.rs installed_by_path → "system package manager", and
;;; the _ arm of the refusal); `hc' never checks for releases on its own.

(define-public herdr-core-bin
  (package
    (name "herdr-core-bin")
    (version "0.1.23")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://releases.herdr.dev/core/" version
                           "/herdr-core-linux-x86_64.tar.gz"))
       (sha256
        (base32 "0v860af4m22s6ql68f16vbarakmjzjvr4d4aw21m3bld7lc9lxy2"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan
      #~'(("herdr-core" "bin/herdr-core")
          ("LICENSE" "share/doc/herdr-core-bin/")
          ("THIRD-PARTY-NOTICES" "share/doc/herdr-core-bin/"))
      ;; Fully static, stripped: nothing to patch; the only wrapper is the
      ;; fontconfig hand-off below.
      #:patchelf? #f
      #:telemetry-opt-out? #f
      #:auto-update-opt-out? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-hc-link
            (lambda _
              (symlink "herdr-core"
                       (string-append #$output "/bin/hc"))))
          (add-after 'install-hc-link 'wrap-fonconfig-handoff
            (lambda _
              (let ((bin (string-append #$output "/bin/herdr-core"))
                    (real (string-append #$output "/bin/.herdr-core-real")))
                (rename-file bin real)
                (call-with-output-file bin
                  (lambda (port)
                    (display
                     (string-append
                      "#!" #$(file-append bash-minimal "/bin/bash") "\n"
                      "# herdr-app-bin sets FONTCONFIG_FILE for its own font\n"
                      "# database; put the session's value back before any\n"
                      "# terminal or agent inherits it.\n"
                      "if [ -n \"${HERDR_APP_FONTCONFIG_ORIGINAL+x}\" ]; then\n"
                      "  if [ -n \"${HERDR_APP_FONTCONFIG_ORIGINAL}\" ]; then\n"
                      "    export FONTCONFIG_FILE=\"${HERDR_APP_FONTCONFIG_ORIGINAL}\"\n"
                      "  else\n"
                      "    unset FONTCONFIG_FILE\n"
                      "  fi\n"
                      "  unset HERDR_APP_FONTCONFIG_ORIGINAL\n"
                      "fi\n"
                      "exec -a \"${0##*/}\" \"" real "\" \"$@\"\n")
                     port)))
                (chmod bin #o755)))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)))
    (home-page "https://herdr.dev")
    (synopsis "Core that runs and keeps Herdr terminals and agents alive")
    (description
     "herdr-core (hc) runs the programs and coding agents of Herdr in
terminals that outlive the window that started them.  It owns persistent
PTYs, lets programs resume after a reboot or crash, and exposes a
Unix-domain socket API so apps and agents can start, read, wait on and talk
to each other's terminals.  Settings live in ~/.config/herdr-core/config.toml.
This package provides the vendor's prebuilt Linux x86_64 release.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

(define-public herdr-app-bin
  (package
    (name "herdr-app-bin")
    (version "0.1.21")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://releases.herdr.dev/app/" version
                           "/herdr-app-linux-x86_64.tar.gz"))
       (sha256
        (base32 "0d8xlnj49shwwv5ks4zvdxfbqfiyzbfvd93zkvfqq9h94ddhbmdw"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      ;; lib/herdr-app is the resource root: #:app-dir makes it the RPATH's
      ;; first entry and the directory patchelf walks when no plan is given.
      #:app-dir "herdr-app"
      ;; gnu-unpack enters the tarball's single top-level folder, so paths
      ;; below are relative to herdr-app/.
      #:install-plan
      #~'(("herdr-app" "lib/herdr-app/herdr-app")
          ("herdr-app.svg" "share/icons/hicolor/scalable/apps/")
          ("LICENSE" "share/doc/herdr-app-bin/")
          ("THIRD-PARTY-NOTICES" "share/doc/herdr-app-bin/"))
      #:wrap-plan
      #~'(("lib/herdr-app/herdr-app"
           ;; The core first: find_host() takes the first working hc on
           ;; PATH, and mods plus the terminals resolve the same one.
           ("PATH" ":" prefix
            (#$(file-append herdr-core-bin "/bin")
             #$(file-append bash-minimal "/bin")
             #$(file-append tar "/bin")
             #$(file-append curl "/bin")))
           ;; Exclusive pin: find_host() checks HERDR_CORE_DIRS before PATH
           ;; and never falls back to ~/.local/bin once it is set.  A
           ;; settings.json "core" still wins (upstream's user override).
           ("HERDR_CORE_DIRS" ":" = (#$(file-append herdr-core-bin "/bin")))
           ("SSL_CERT_DIR" ":" prefix
            (#$(file-append nss-certs "/etc/ssl/certs")))))
      #:phases
      #~(modify-phases %standard-phases
          ;; The wrapper lives in lib/, so the build system's
          ;; telemetry/auto-update phases (bin/ only) do not see it.
          (add-after 'wrap 'wrap-opt-outs
            (lambda* (#:key inputs #:allow-other-keys)
              (substitute*
                  (string-append #$output "/lib/herdr-app/herdr-app")
                (("^exec -a ")
                 (string-append
                  #$(telemetry-off-shell-snippet)
                  #$(telemetry-off-shell-snippet
                     #:variables %update-optout-variables)
                  ;; IBM Plex Sans is what .SystemUIFont maps to; without
                  ;; it (and without a fallback-list family) the first
                  ;; resolution panics.  See the Fonts comment above.  The
                  ;; session's value travels in HERDR_APP_FONTCONFIG_ORIGINAL
                  ;; so herdr-core-bin can hand it to terminals unchanged.
                  "export HERDR_APP_FONTCONFIG_ORIGINAL="
                  "\"${FONTCONFIG_FILE-}\"\n"
                  "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                  (string-append #$output "/share/herdr-app/fonts.conf")
                  "}\"\n"
                  "exec -a ")))))
          (add-after 'install 'install-fontconfig
            (lambda _
              (let ((conf (string-append #$output
                                         "/share/herdr-app/fonts.conf")))
                (mkdir-p (dirname conf))
                (call-with-output-file conf
                  (lambda (port)
                    (display
                     (string-append
                      "<?xml version=\"1.0\"?>\n<fontconfig>\n"
                      (apply string-append
                             (map (lambda (dir)
                                    (string-append "  <dir>" dir "</dir>\n"))
                                  (list #$(file-append font-ibm-plex
                                                       "/share/fonts")
                                        "/run/current-system/profile/share/fonts"
                                        "~/.guix-home/profile/share/fonts"
                                        "~/.guix-profile/share/fonts"
                                        "~/.local/share/fonts"
                                        "~/.fonts"
                                        "/usr/share/fonts"
                                        "/usr/local/share/fonts")))
                      "</fontconfig>\n")
                     port))))))
          (add-after 'wrap-opt-outs 'install-launcher
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (apps (string-append out "/share/applications")))
                (mkdir-p bin)
                (symlink (string-append out "/lib/herdr-app/herdr-app")
                         (string-append bin "/herdr-app"))
                (mkdir-p apps)
                (make-desktop-entry-file
                 (string-append apps "/herdr-app.desktop")
                 #:name "Herdr"
                 #:comment "Terminals and coding agents that keep running"
                 #:exec (string-append out "/bin/herdr-app")
                 #:icon "herdr-app"
                 #:categories '("Development")
                 #:startup-w-m-class "herdr-app")))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("curl" ,curl)
       ("font-ibm-plex" ,font-ibm-plex)
       ("gcc:lib" ,gcc "lib")
       ("glibc" ,glibc)
       ("herdr-core-bin" ,herdr-core-bin)
       ("libglvnd" ,libglvnd)
       ("libxcb" ,libxcb)
       ("libxkbcommon" ,libxkbcommon)
       ("nss-certs" ,nss-certs)
       ("tar" ,tar)
       ("vulkan-loader" ,vulkan-loader)
       ("wayland" ,wayland)))
    (home-page "https://herdr.dev")
    (synopsis "Desktop window for Herdr terminals and coding agents")
    (description
     "Herdr shows coding agents and their terminals as spaces and tabs in a
desktop window.  The window is only a view: terminals and agents run in
herdr-core (hc), which keeps them alive when the window closes and lets other
agents drive them through a socket API.  Window state, keys, layouts and mods
live in ~/.config/herdr-app; HERDR_APP_HOME picks another directory.  The
wrapper always uses the packaged herdr-core (a settings.json \"core\" entry
overrides it).  This package provides the vendor's prebuilt Linux x86_64
release.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

;;; Alma：AI agent harness 与 herdr 的 GUI 客户端（Go + mygo 原生窗口）。
;;;
;;; 源码 MIT，公开在 yetone/alma；GitHub Release 资产不在源码仓，而由
;;; yetone/alma-releases 发布（v<版本>，同仓另有 Android 的 android-v* tag，
;;; tag 不以数字或 v 开头，github updater 的 release->version 会跳过）。
;;; 本包分发上游预编译的 Linux amd64 .deb，按命名规则加 -bin。
;;;
;;; 布局：deb 的 opt/alma/ 是完整应用树——alma 主程序（mygo，91 MB）与同目录的
;;; alma-server/（Go 后端 63 MB、自带 Node runtime 122 MB、node_modules 209 MB、
;;; resources 214 MB）。主程序按自身 exe 目录找资源与 sidecar（mygo
;;; PathResources / sidecar BundleDir），故整树装进 lib/alma/；bin/alma 是手写
;;; 启动脚本（exec 原二进制，不做 wrap-program 改名）。
;;;
;;; 依赖加载：主程序 NEEDED 只有 libc/libdl/libpthread，GTK 3、WebKit2GTK 4.1、
;;; libappindicator、gtk-layer-shell、libsecret、alsa/pulse、GStreamer、X11 等
;;; 全是 purego 按裸 soname dlopen（deb 的 Depends 只写 libgtk-3-0 与
;;; libwebkit2gtk-4.1-0）。所以全部以 inputs 传入，由基座 patchelf 把各
;;; inputs/lib 写进 RPATH，launcher 再把裸 soname 目录前置进 LD_LIBRARY_PATH。
;;; 版本门槛：二进制内报 WebKitGTK 需 ≥ 2.42；Guix 现为 2.50.3。
;;; 自带 Node runtime 与 native .node（whisper、onnxruntime、sharp、
;;; better-sqlite3、node-pty 等）需要 libstdc++/libgcc_s（gcc:lib）和 glibc。
;;;
;;; patchelf 加 #:preserve-rpath? #t：sharp 的 sharp-linux-x64.node 与
;;; libvips-cpp.so.8.17.3、onnxruntime 的 .so 用 $ORIGIN 相对 RUNPATH 从
;;; node_modules/@img/... 互相找，丢了会断。
;;;
;;; GStreamer：WebKitGTK 的媒体播放走 GStreamer 插件，wrapper 以 prefix 语义
;;; 把 gstreamer + base/good/bad/ugly/libav 的 /lib/gstreamer-1.0 拼进
;;; GST_PLUGIN_SYSTEM_PATH（Debian 侧由 webkit2gtk-4.1-0 的依赖拉起同一组）。
;;;
;;; 自更新：nupdate.Load 读 exe 目录的 app-update.yml，但 Enabled() 的
;;; DisabledReason 会在 exe 目录试建临时目录（nupdate/config.go）——store 只读
;;; 目录判否，与 deb 装进 /opt 时「由包管理器更新」同路径，无需伪造开关；
;;; 基座注入的通用 auto-update 变量对 nupdate 无消费者。
;;;
;;; 遥测：PostHog key 编译进二进制（-ldflags -X gb1PHKey，strings 可见 phc_…），
;;; general.analyticsEnabled 缺省按开处理（gb1_analytics.go gb1OnSettings 的
;;; on 默认 #t）。上游没有关闭开关；gb1_posthog.go 的 gb1PHConfig 允许用非空
;;; ALMA_POSTHOG_KEY 覆盖编译期 key，随后 strings.TrimSpace 归空 → gb1NewPH
;;; 返回 nil、全部 capture 变 no-op 且不发请求。launcher 设成单个空格关闭；
;;; 基座默认注入的通用遥测关闭变量照常保留。
;;;
;;; 许可证：Alma 本体 MIT；发行包内第三方资产见 THIRD_PARTY_NOTICES.md（Strudel
;;; AGPL-3.0+、Twemoji CC-BY-4.0、elkjs EPL-2.0、PDF.js/pprof Apache-2.0、
;;; mammoth/entities/sourcemap BSD-2-Clause），故并列。
(define-public alma-bin
  (package
    (name "alma-bin")
    (version "0.4.3281")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/yetone/alma-releases/releases/download/v"
             version "/alma-" version "-linux-amd64.deb"))
       (sha256
        (base32 "19ch14lgf2aw2b8avf7sra3cnw12d5fm6j070v08rfzyjngw46vv"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; data.tar.gz 是 gzip，'deb 走 ar x + tar xzf。
      #:unpack-method 'deb
      ;; 资源根是上游名 lib/alma：主程序 exe 同目录找 alma-server/ 与 resources。
      #:app-dir "alma"
      #:install-plan
      #~'(("opt/alma/" "lib/alma/")
          ("usr/share/applications/" "share/applications/")
          ("usr/share/icons/" "share/icons/"))
      ;; sharp/libvips 与 onnxruntime 的 $ORIGIN 相对 RUNPATH 不能丢。
      #:preserve-rpath? #t
      #:desktop-files
      #~'(("share/applications/alma.desktop" "bin/alma" "alma"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bundle (string-append out "/lib/alma"))
                     (wrapper (string-append out "/bin/alma"))
                     (input (lambda (label)
                              (string-append (assoc-ref inputs label) "/")))
                     (sh (string-append (assoc-ref inputs "bash-minimal")
                                        "/bin/sh"))
                     (gtk (assoc-ref inputs "gtk+"))
                     (webkitgtk (assoc-ref inputs "webkitgtk-for-gtk3"))
                     (gdk-pixbuf (assoc-ref inputs "gdk-pixbuf"))
                     (mime (assoc-ref inputs "shared-mime-info"))
                     (hicolor (assoc-ref inputs "hicolor-icon-theme"))
                     (gsettings (assoc-ref inputs
                                          "gsettings-desktop-schemas")))
                (mkdir-p (dirname wrapper))
                (with-output-to-file wrapper
                  (lambda ()
                    (display (string-append "#!" sh "\n"))
                    (display
                     (string-append
                      "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                      (input "fontconfig-minimal")
                      "etc/fonts/fonts.conf}\"\n"))
                    ;; 保留会话原有 XDG_DATA_DIRS（桌面主题、字体等）；
                    ;; shared-mime-info 决定 gdk-pixbuf 对 PNG/JPEG 的格式
                    ;; 识别（缺了连 GTK 的 image-missing.png 都打不开、启动即
                    ;; SIGABRT），hicolor 给桌面图标主题兜底。
                    (display
                     (string-append
                      "export XDG_DATA_DIRS=\"" out "/share:"
                      gtk "/share:" webkitgtk "/share:"
                      mime "/share:" hicolor "/share:"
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
                      (input "gtk+") "lib/girepository-1.0:"
                      (input "webkitgtk-for-gtk3") "lib/girepository-1.0:"
                      (input "gdk-pixbuf") "lib/girepository-1.0:"
                      (input "at-spi2-core") "lib/girepository-1.0"
                      "${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}\"\n"))
                    (display
                     (string-append
                      "export GIO_EXTRA_MODULES=\""
                      (input "glib-networking") "lib/gio/modules"
                      "${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}\"\n"))
                    (display
                     (string-append
                      "export WEBKIT_EXEC_PATH=\""
                      webkitgtk "/libexec/webkit2gtk-4.1"
                      "${WEBKIT_EXEC_PATH:+:$WEBKIT_EXEC_PATH}\"\n"))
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
                    ;; dlopen 的裸 soname（gtk/webkit/gtk-layer-shell/secret…）
                    ;; 只认 LD_LIBRARY_PATH 与调用方 RUNPATH；bundle 目录在最前。
                    (display
                     (string-append
                      "export LD_LIBRARY_PATH=\"" bundle ":"
                      (string-join
                       (map (lambda (label)
                              (string-append (input label) "lib"))
                            '("glib" "gtk+" "webkitgtk-for-gtk3"
                              "at-spi2-core" "cairo" "pango" "harfbuzz"
                              "gdk-pixbuf" "glib-networking" "libsoup"
                              "gstreamer" "gst-plugins-base"
                              "gst-plugins-good" "gst-plugins-bad"
                              "gst-plugins-ugly" "gst-libav"
                              "alsa-lib" "pulseaudio" "libx11"
                              "libxext" "libxfixes" "libxscrnsaver"
                              "libsecret" "libappindicator"
                              "gtk-layer-shell" "fontconfig-minimal"
                              "gcc:lib"))
                       ":")
                      "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"))
                    (display
                     (string-append
                      "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-"
                      (input "nss-certs") "etc/ssl/certs}\"\n"))
                    ;; 关闭编译进二进制的 PostHog key（见上）。
                    (display "export ALMA_POSTHOG_KEY=\" \"\n")
                    (display (string-append "exec " bundle "/alma \"$@\"\n"))))
                (chmod wrapper #o755)))))))
    (inputs
     `(("alsa-lib" ,alsa-lib)
       ("at-spi2-core" ,at-spi2-core)
       ("bash-minimal" ,bash-minimal)
       ("cairo" ,cairo)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("gdk-pixbuf" ,gdk-pixbuf)
       ("glib" ,glib)
       ("glib-networking" ,glib-networking)
       ("glibc" ,glibc)
       ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
       ("gst-libav" ,gst-libav)
       ("gst-plugins-bad" ,gst-plugins-bad)
       ("gst-plugins-base" ,gst-plugins-base)
       ("gst-plugins-good" ,gst-plugins-good)
       ("gst-plugins-ugly" ,gst-plugins-ugly)
       ("gstreamer" ,gstreamer)
       ("gtk+" ,gtk+)
       ("gtk-layer-shell" ,gtk-layer-shell)
       ("harfbuzz" ,harfbuzz)
       ("hicolor-icon-theme" ,hicolor-icon-theme)
       ("libappindicator" ,libappindicator)
       ("libsecret" ,libsecret)
       ("libsoup" ,libsoup)
       ("libx11" ,libx11)
       ("libxext" ,libxext)
       ("libxfixes" ,libxfixes)
       ("libxscrnsaver" ,libxscrnsaver)
       ("nss-certs" ,nss-certs)
       ("pango" ,pango)
       ("pulseaudio" ,pulseaudio)
       ("shared-mime-info" ,shared-mime-info)
       ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)))
    (home-page "https://alma.now")
    (synopsis "AI agent harness and GUI client for herdr")
    (description
     "Alma is an AI agent harness and the graphical client for herdr.  It
shows Claude Code, Codex and pi agents as chats, surfaces the ones that need
attention and provides its own agent with model providers, skills, MCP, a
built-in browser and local memory.  This package provides the prebuilt
upstream Linux x86_64 release with its bundled @code{alma-server} backend
and Node runtime.")
    (properties `((upstream-name . "alma")))
    (license (list license:expat license:agpl3+ license:cc-by4.0
                   license:epl2.0 license:asl2.0 license:bsd-2))
    (supported-systems '("x86_64-linux"))))

;;; MiniMax Code: open-source AI coding agent for the terminal
;;; (MiniMax-AI/minimax-code, MIT).
;;;
;;; The upstream tarball is an npm-style package whose cli.js entry runs on
;;; Node (engines: >=22.19<23 or >=24.2<27) with all JavaScript bundled into
;;; cli.js + chunks/.  Since 0.9.4 package.json declares runtime npm
;;; dependencies and the tarball ships no node_modules; better-sqlite3 is
;;; required at runtime (upstream: install with npm and allow its install
;;; script).  node-better-sqlite3 below builds that native addon from the
;;; npm tarball against the store Node, and the install phase links it into
;;; lib/minimax-code/node_modules where createRequire(cli.js) resolves it.
;;; The only ELF in the tarball itself (vendor/seccomp/*/apply-seccomp) is
;;; statically linked, so the tree installs verbatim, with no patchelf and
;;; no ld-linux wrapper.  The bundle carries no @vscode/ripgrep Linux
;;; binary and falls back to `rg` from PATH, hence the wrapper export.
;;; bin/mcode execs cli.js through the store node.

;;; better-sqlite3: native SQLite binding required at runtime by
;;; minimax-code 0.9.4.  Private helper: its version is pinned by
;;; minimax-code's package.json and it exists only because the upstream
;;; release tarball omits node_modules.  prebuild-install is dropped so
;;; node-gyp compiles the bundled SQLite amalgamation; node-build-system's
;;; build-addon phase gives the .node its Guix RUNPATH.

(define node-better-sqlite3
  (package
    (name "node-better-sqlite3")
    (version "12.11.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://registry.npmjs.org/better-sqlite3/-/"
             "better-sqlite3-" version ".tgz"))
       (sha256
        (base32 "0d98zanqyakga6zxqjlf6ay1b7wxyi703gabnarvr7d5lxsyvw7b"))))
    (build-system node-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'patch-dependencies 'strip-deps
            (lambda _
              ;; prebuild-install would download a prebuilt binary from
              ;; GitHub; compile the bundled amalgamation with node-gyp.
              (modify-json "package.json"
                           (delete-dev-dependencies)
                           (delete-dependencies '("prebuild-install")))))
          (add-before 'install 'set-compiler
            (lambda _
              (setenv "CC" #$(cc-for-target))
              (setenv "CXX" "g++"))))))
    (native-inputs (list python))
    (inputs (list node-bindings))
    (home-page "https://github.com/WiseLibs/better-sqlite3")
    (synopsis "Node.js bindings for SQLite3")
    (description "better-sqlite3 provides synchronous Node.js bindings for
SQLite3, compiled as a native addon.")
    (license license:expat)))

(define-public minimax-code-bin
  (package
    (name "minimax-code-bin")
    (version "0.9.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/MiniMax-AI/minimax-code/releases/download/"
             "v" version "/minimax-code-" version ".tar.gz"))
       (sha256
        (base32 "0jm4jagxlv9c1nlkkz2fyg2wj5735z2ic5q18ai30kmb77f1b0ja"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; npm-style tree installs verbatim; nothing dynamic to patch.
      #:unpack-method 'tar
      #:install-plan #~'(("." "lib/minimax-code"))
      #:patchelf? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-node-modules
            (lambda _
              (let* ((out #$output)
                     (node-modules
                      (string-append out "/lib/minimax-code/node_modules")))
                (mkdir-p node-modules)
                (symlink
                 (string-append #$(this-package-input "node-better-sqlite3")
                                "/lib/node_modules/better-sqlite3")
                 (string-append node-modules "/better-sqlite3")))))
          (add-after 'install 'install-wrapper
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (sh #$(this-package-input "bash-minimal"))
                     (node #$(this-package-input "node"))
                     ;; The bundle ships no @vscode/ripgrep Linux binary
                     ;; and falls back to `rg` from PATH.
                     (rg (string-append #$(this-package-input "ripgrep")
                                        "/bin")))
                (mkdir-p bin)
                (with-output-to-file (string-append bin "/mcode")
                  (lambda ()
                    (display
                     (string-append
                      "#!" sh "/bin/sh\n"
                      "export PATH=" rg ":${PATH}\n"
                      "exec " node "/bin/node "
                      out "/lib/minimax-code/cli.js \"$@\"\n"))))
                (chmod (string-append bin "/mcode") #o755)))))))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("node" ,node)
              ("node-better-sqlite3" ,node-better-sqlite3)
              ("ripgrep" ,ripgrep)))
    (properties `((upstream-name . "minimax-code")))
    (home-page "https://github.com/MiniMax-AI/minimax-code")
    (synopsis "Open-source coding agent for your terminal, powered by MiniMax")
    (description
     "MiniMax Code (command @command{mcode}) is an open-source terminal
coding agent powered by MiniMax models.  It reads, edits and searches a
local code base, runs shell commands and drives sub-agents from an
interactive TUI, and authenticates with MiniMax or any custom
OpenAI-compatible endpoint.  This package installs the upstream
prebuilt distribution and launches it with the store Node.js runtime.")
    (license license:expat)))

;;; OpenCode (Rune)：anomalyco/opencode-rune 的预编译桌面端（MIT）。
;;;
;;; 与它替代的 Electron 版 opencode-desktop 完全不同：Rune 是 Rust 原生外壳
;;; （winit/wry）+ 自有浏览器引擎，首次启动从 anoma.ly 下载 Chromium 内核
;;; 到 ~/.local/share/rune-opencode：
;;;   - usr/bin/opencode-rune          原生外壳（GUI 入口，195 MB）
;;;   - usr/share/opencode-rune/opencode-cli
;;;                                    sidecar（297 MB 单文件，NEEDED 只有
;;;                                    libc），内嵌 agent core
;;;   - usr/share/opencode-rune/opencode-cli.version
;;;   - usr/share/opencode-rune/apparmor-profile（Guix 无 AppArmor，原样留档）
;;;
;;; 布局是硬约束：外壳按 current_exe 的父目录推
;;; <prefix>/share/opencode-rune/opencode-cli，所以必须保持
;;; bin/opencode-rune + share/opencode-rune/ 的前缀形状；换成 libexec 或
;;; 符号链接入口会让它找不到 sidecar。
;;;
;;; 主程序 NEEDED 只有 libc：wayland / libxkbcommon / GTK / X11 全是 dlopen，
;;; glibc 的 dlopen 不查 RUNPATH，必须由 wrapper 注入 LD_LIBRARY_PATH。winit
;;; 还要 xkbcommon 的键表：XKB_CONFIG_ROOT 指向 xkeyboard-config 的
;;; share/X11/xkb（Guix 没有 /usr/share/X11/xkb，缺了启动即
;;; panic: XKBNotFound）。
;;;
;;; 自更新：deb 构建里 updater 是 Disabled（实测 "updater: none in this
;;; build"），版本交给本通道。wrap-program 把真实二进制改名为同目录的
;;; .opencode-rune-real，前缀推导仍然成立（实测窗口正常打开）。
(define-public opencode-rune-bin
  (package
    (name "opencode-rune-bin")
    (version "0.0.0-dev-611")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/anomalyco/opencode-rune/releases/download/v"
             version "/OpenCode-Rune-" version "-linux-x64.deb"))
       (sha256
        (base32 "1r9imidzddjnms974nf2g5na4sqdf1ng3ld8y1x1dyp5hcslrc46"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'deb-xz
      #:install-plan
      #~'(("usr/bin/opencode-rune" "bin/opencode-rune")
          ("usr/share/opencode-rune/" "share/opencode-rune/")
          ("usr/share/applications/opencode-rune.desktop"
           "share/applications/opencode-rune.desktop")
          ("usr/share/icons/hicolor/" "share/icons/hicolor/")
          ("usr/share/doc/opencode-rune/" "share/doc/opencode-rune/"))
      #:patchelf-plan
      #~'(("bin/opencode-rune")
          ("share/opencode-rune/opencode-cli"))
      #:desktop-files
      #~'(("share/applications/opencode-rune.desktop"
           "bin/opencode-rune"))
      ;; 复写 wrap：主程序 dlopen wayland/xkbcommon/GTK，只认 LD_LIBRARY_PATH；
      ;; xkbcommon 的键表用 XKB_CONFIG_ROOT 精确指到 xkeyboard-config。
      #:phases
      #~(modify-phases %standard-phases
          (replace 'wrap
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (define (input-lib dir)
                (let ((lib (string-append dir "/lib")))
                  (and (file-exists? lib) lib)))
              (define runtime-labels
                '("alsa-lib" "at-spi2-core" "cups" "dbus" "eudev" "expat"
                  "fontconfig-minimal" "gcc:lib" "glib" "glibc" "gtk+"
                  "libsecret" "libx11" "libxcb" "libxcomposite" "libxdamage"
                  "libxext" "libxfixes" "libxkbcommon" "libxrandr" "mesa"
                  "nspr" "nss" "wayland"))
              (let* ((out (assoc-ref outputs "out"))
                     (libs (delete-duplicates
                            (filter-map
                             (lambda (label)
                               (let ((dir (assoc-ref inputs label)))
                                 (and dir (input-lib dir))))
                             runtime-labels)
                            string=?)))
                (wrap-program
                    (string-append out "/bin/opencode-rune")
                  `("LD_LIBRARY_PATH" ":" prefix ,libs)
                  `("XKB_CONFIG_ROOT" ":" = (,(string-append
                                               #$(this-package-input
                                                  "xkeyboard-config")
                                               "/share/X11/xkb"))))))))
      #:modules '((guix build utils)
                  (srfi srfi-1))))
    (native-inputs (list binutils tar xz))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("glib" ,glib)
              ("glibc" ,glibc)
              ("gtk+" ,gtk+)
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nspr" ,nspr)
              ("nss" ,nss)
              ("wayland" ,wayland)
              ("xkeyboard-config" ,xkeyboard-config)))
    (properties `((upstream-name . "opencode-rune")
                  (accept-pre-releases? . #t)))
    (home-page "https://github.com/anomalyco/opencode-rune")
    (synopsis "Native desktop client for OpenCode (Rune)")
    (description
     "OpenCode (Rune) is the native desktop client of the OpenCode coding
agent.  It runs the agent in a Rust shell with its own browser engine and
shares sessions, configuration and credentials with the OpenCode command
line.  This package installs the vendor's prebuilt x86_64 Linux release;
the browser engine is downloaded on first launch.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Paseo: self-hosted orchestrator for coding agents (Electron).
;;;
;;; The upstream .deb installs an Electron bundle under /opt/Paseo.  The
;;; bundle keeps its upstream layout under lib/paseo:
;;;   - Paseo                  POSIX launcher script (since 0.9.2, when the
;;;                            Electron binary moved to Paseo.bin).  Resolves
;;;                            its executable as "${0}.bin" via readlink, picks
;;;                            a sandbox strategy, then execs it.
;;;   - Paseo.bin              the Electron main executable (GUI entry)
;;;   - resources/bin/paseo    upstream CLI launcher; runs Paseo.bin with
;;;                            ELECTRON_RUN_AS_NODE=1.  Kept internal
;;;                            (not on PATH), matching the upstream .deb,
;;;                            which also leaves it out of /usr/bin.
;;;   - resources/app.asar.unpacked/node_modules/...  native addons
;;;     (node-pty pty.node, sherpa-onnx) in nested directories.  RPATH
;;;     entries therefore include $ORIGIN so addons resolve sibling
;;;     libraries (e.g. sherpa-onnx.node -> libsherpa-onnx-c-api.so)
;;;     without dragging their exact paths into the build recipe.
;;;
;;; Both shell launchers rely on commands from the host PATH (readlink,
;;; dirname, unshare, stat, findmnt, grep), so only their shebang is rewritten;
;;; they keep assuming a POSIX userland like the rest of the Electron bundle.
;;;
;;; License note: this release ships under Apache-2.0 (LICENSE at tag
;;; v0.7.0 is the full Apache text).  v0.6.1 shipped AGPLv3; upstream
;;; relicensed in commit a8734a9 (2026-08-27).
;;;
;;; Startup: the daemon compiles every built-in plugin from TypeScript on each
;;; launch, behind startPaused, and only then starts accepting WebSocket
;;; connections — the desktop window shows nothing but the logo until that is
;;; done.  Run from a store path, esbuild's boundary resolve (buildContext
;;; .resolve) enumerates /gnu/store, tens of thousands of entries, once per
;;; import: 2-30 s per plugin, ~74 s before the first paint on this bundle.
;;; The same tree outside the store compiles in 10-300 ms.  The build therefore
;;; precompiles the built-in plugins (see modules/jeans/packages/paseo):
;;; it patches app.asar so compileDirectoryPlugin() prefers
;;; <plugin>/.paseo-precompiled.json for built-in plugins (falling back to
;;; compiling when version/id do not match), re-packs the archive with
;;; recomputed offsets and per-file integrity, and fails loudly if the upstream
;;; anchor disappears.

(define %paseo-precompile-script
  (local-file (canonicalize-path
               (search-path %load-path "jeans/packages/paseo/precompile.mjs"))
              "paseo-precompile.mjs"))

(define-public paseo-bin
  (package
    (name "paseo-bin")
    (version "0.23.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/getpaseo/paseo/releases/download/"
             "v" version "/Paseo-" version "-amd64.deb"))
       (sha256
        (base32 "0m9fdyl4lp44dbrnkh07m866f929qq6z9xr6b2pz9vdss1dz663l"))))
    (build-system electron-build-system)
    (arguments
     (list
      ;; 不套 asar-guix-paths：扫过 0.17.4 的 app.asar，Linux 可达的写死路径
      ;; 只有 /usr/bin/which（外面套了 existsSync 守卫，且有库兜底）与
      ;; /bin/bash（userInfo().shell 缺失时的兜底，正常用户走 SHELL），
      ;; 其余是 macOS 的 scutil/plutil/open。为诊断文案重建一次不值得。
      #:program "paseo"
      #:app-dir "lib/paseo"
      #:application-directory "paseo"
      ;; Paseo's argv parser rejects injected --ozone-platform flags
      ;; ("error: unknown option"), so use the env-hint variant.
      #:wayland? 'hint-env
      #:unpack-method 'deb-xz
      #:install-plan
      #~'(("opt/Paseo" "lib/paseo"))
      ;; $ORIGIN-first RPATH so .node addons resolve sibling libraries
      ;; (e.g. sherpa-onnx.node -> libsherpa-onnx-c-api.so).
      #:preserve-rpath? #t
      ;; install-bin symlink, generated desktop/icons and the launcher
      ;; argv[0] fixup stay as escape-hatch phases on top of the electron
      ;; defaults.  The launcher scripts' #!/bin/sh shebangs are covered by
      ;; the retained patch-shebangs phase instead of a custom one.
      #:modules '((guix build utils)
                  (ice-9 ftw)
                  (ice-9 regex)
                  (srfi srfi-26))
      #:imported-modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          (add-after 'patchelf 'precompile-builtin-plugins
            ;; Run the bundled Electron in node mode (asar-aware fs) against the
            ;; already-patched tree, so the bundles are byte-identical to what
            ;; the daemon would compile from this very store path.
            (lambda _
              (let* ((app (string-append #$output "/lib/paseo"))
                     (home (string-append (getcwd) "/precompile-home")))
                ;; Electron-as-node looks at HOME/XDG_*; builders have no
                ;; writable home (/homeless-shelter), point them into the build
                ;; tree instead.
                (mkdir-p home)
                (setenv "HOME" home)
                (setenv "XDG_CACHE_HOME" (string-append home "/.cache"))
                (setenv "XDG_CONFIG_HOME" (string-append home "/.config"))
                (setenv "XDG_DATA_HOME" (string-append home "/.local/share"))
                ;; Only lib/paseo is needed here (bundled libffmpeg.so); the
                ;; wrapper with the full LD_LIBRARY_PATH does not exist yet.
                (setenv "LD_LIBRARY_PATH" app)
                (setenv "ELECTRON_RUN_AS_NODE" "1")
                (invoke (string-append app "/Paseo.bin")
                        #$%paseo-precompile-script app))))
          (add-after 'patchelf 'install-bin
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (exe (string-append out "/lib/paseo/Paseo")))
                (mkdir-p bin)
                (symlink exe (string-append bin "/paseo")))))
          (add-after 'install-bin 'install-desktop
            (lambda _
              (let* ((out #$output)
                     (apps (string-append out "/share/applications")))
                (mkdir-p apps)
                (make-desktop-entry-file
                 (string-append apps "/paseo.desktop")
                 #:name "Paseo"
                 #:type "Application"
                 #:comment #$(package-synopsis this-package)
                 #:exec (string-append #$output "/bin/paseo %U")
                 #:icon "paseo"
                 #:categories '("Development")
                 #:mime-type '("x-scheme-handler/paseo")
                 #:startup-w-m-class "Paseo"))))
          (add-after 'install-desktop 'install-icons
            (lambda _
              (let* ((icon-src "usr/share/icons/hicolor")
                     (icon-dst (string-append #$output
                                              "/share/icons/hicolor")))
                (for-each
                 (lambda (old)
                   (let* ((size (match:substring
                                  (string-match "/([0-9]+x[0-9]+)/apps/"
                                                old)
                                  1))
                          (new (string-append icon-dst "/" size
                                              "/apps/paseo.png")))
                     (mkdir-p (dirname new))
                     (copy-file old new)))
                 (find-files icon-src "Paseo\\.png$")))))
          (add-after 'prefer-wayland-hint 'point-wrapper-at-launcher
            ;; wrap-program passes a bare basename as argv[0]
            ;; (`exec -a "${0##*/}"`).  The launcher script derives its
            ;; Electron binary as "${0}.bin", so a basename would be resolved
            ;; against the caller's CWD; hand it the launcher's real path.
            (lambda _
              (substitute* (string-append #$output "/bin/paseo")
                (("exec -a \"[^\"]*\" ")
                 (string-append "exec -a \"" #$output
                                "/lib/paseo/Paseo\" "))))))))
    (native-inputs (list binutils tar xz))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("nss-certs" ,nss-certs)
              ("cairo" ,cairo)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("glibc" ,glibc)
              ("glib" ,glib)
              ("gtk+" ,gtk+)
              ("libnotify" ,libnotify)
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("libxscrnsaver" ,libxscrnsaver)
              ("libxtst" ,libxtst)
              ("mesa" ,mesa)
              ("nss" ,nss)
              ("pango" ,pango)
              ("util-linux:lib" ,util-linux "lib")))
    (properties '((upstream-name . "paseo") (release-tag-prefix . "^v")))
    (home-page "https://paseo.sh")
    (synopsis "Self-hosted desktop client for orchestrating coding agents")
    (description
     "Paseo is a self-hosted orchestrator for coding agents such as Claude
Code, Codex, Copilot, OpenCode, and Pi.  It runs a local daemon that manages
the agents on your own machine with your own tools and configuration, and
connects desktop, web, mobile, and CLI clients to it.  Agents run in
parallel, tasks can be dictated through voice mode, and Paseo ships no
telemetry or forced log-ins.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

;;; ThinkRail: JetBrains' AI coding environment ("Vibe code with pi"),
;;; shipped as an Electrobun desktop application (Apache-2.0).
;;;
;;; The release publishes the same tree twice: thinkrail-desktop-linux-x64
;;; .tar.gz wraps it in a Zig self-extractor that installs into
;;; ~/.local/share, while the plain "stable" update bundle
;;; (stable-linux-x64-ThinkRail-<version>.tar.zst, covered by the release's
;;; SHA256SUMS) is the bare application directory.  This package uses the
;;; latter (file lists verified identical):
;;;   bin/launcher              native GTK/WebKit host entry point (Zig)
;;;   bin/bun                   Bun runtime that executes Resources/main.js
;;;   bin/libElectrobunCore.so  core library, dlopen'd by main.js
;;;   bin/libNativeWrapper.so   GTK/WebKit window and tray layer
;;;   Resources/                app code (bun/index.js), views, skills, ...
;;;
;;; Packaging notes:
;;;  - launcher resolves Resources/ and bin/bun from its own path
;;;    (/proc/self/exe) and chdirs into bin/ before spawning bun, so the
;;;    upstream bin/ + Resources/ sibling layout is preserved under
;;;    lib/thinkrail/ (an ld-linux wrapper would break that lookup).
;;;    The directory keeps the upstream name: -bin is only the Guix
;;;    package name, and nothing the app resolves may carry it.
;;;    launcher gets the Guix interpreter plus an RPATH; bun only gets the
;;;    interpreter, because patchelf --set-rpath rewrites the dynamic
;;;    section and breaks the file-offset lookups into Bun's embedded blob
;;;    (SIGSEGV, reproduced with bun 1.4.0).  bun and the dlopen'd
;;;    libraries resolve their dependencies via the wrapper's
;;;    LD_LIBRARY_PATH, which every child process inherits.
;;;  - libNativeWrapper.so needs libayatana-appindicator3.so.1, which Guix
;;;    does not ship.  Guix's libappindicator exports the same unversioned
;;;    app_indicator_* symbols (all five referenced ones included), so the
;;;    NEEDED entry is repointed with patchelf.
;;;  - The bundled self-updater and uninstaller (bin/bspatch, bin/zig-zstd,
;;;    Resources/uninstall) are removed: upgrades are owned by the channel.
;;;    The upstream ThinkRail.desktop is dropped too: its Exec=launcher
;;;    would resolve wrongly here, and this package installs its own file.

;;; 跳过迁移：bun 自定位混合体。launcher 要 interpreter+RPATH 而 bun 只能动
;;; interpreter（动 RPATH 会破坏内嵌 .bun 段）；另需 replace-needed 改 soname、
;;; 手写 LD_LIBRARY_PATH wrapper、删除自带 updater。基座 patch-one 按文件类型
;;; 一刀切，做不到“同包内不同 ELF 不同打法”，保留现状。
(define-public thinkrail-bin
  (package
    (name "thinkrail-bin")
    (version "0.6.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/JetBrains/thinkrail/releases/download/"
             "v" version "/stable-linux-x64-ThinkRail-" version ".tar.zst"))
       (sha256
        (base32 "0nj1rshyxflngkbh2pyg0141gzbgnwbqa5m9yxigrrgj15ym84jd"))))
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
              (invoke "tar" "--zstd" "-xf" #$source)))
          (replace 'install
            (lambda _
              (let* ((out #$output)
                     (libdir (string-append out "/lib/thinkrail"))
                     (bindir (string-append libdir "/bin")))
                (copy-recursively "ThinkRail" libdir)
                ;; Upgrades are owned by the channel, not the app, and the
                ;; upstream desktop file points at a bare "launcher" name.
                (for-each delete-file
                          (list (string-append bindir "/bspatch")
                                (string-append bindir "/zig-zstd")
                                (string-append libdir "/Resources/uninstall")
                                (string-append libdir "/ThinkRail.desktop")))
                ;; wrap-program rewrites this symlink into a wrapper around
                ;; the real launcher; /proc/self/exe then still resolves to
                ;; the launcher itself.
                (mkdir-p (string-append out "/bin"))
                (symlink (string-append bindir "/launcher")
                         (string-append out "/bin/thinkrail")))))
          (add-after 'install 'patch-elf
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (libdir (string-append out "/lib/thinkrail"))
                     (bindir (string-append libdir "/bin"))
                     (ld.so (string-append #$(this-package-input "glibc")
                                           #$(glibc-dynamic-linker)))
                     ;; Flat RPATH of the runtime inputs only: taking every
                     ;; #:inputs entry would pull build tools (and even the
                     ;; source tarball) into the package's references.
                     (rpath (string-join
                             (cons* "$ORIGIN" bindir
                                    (map (lambda (name)
                                           (string-append
                                            (assoc-ref inputs name) "/lib"))
                                         '("cairo" "fontconfig-minimal"
                                           "gcc:lib" "gdk-pixbuf" "glib"
                                           "glibc" "gtk+" "libappindicator"
                                           "libsoup" "mesa"
                                           "webkitgtk-for-gtk3")))
                             ":")))
                ;; launcher is an ordinary Zig executable: interpreter + RPATH.
                (invoke "patchelf" "--set-interpreter" ld.so
                        "--set-rpath" rpath (string-append bindir "/launcher"))
                ;; bun keeps its dynamic section untouched: patchelf
                ;; --set-rpath rewrites it and breaks the file-offset
                ;; lookups into Bun's embedded blob (SIGSEGV; verified
                ;; against bun 1.4.0, while the interpreter alone is safe).
                (invoke "patchelf" "--set-interpreter" ld.so
                        (string-append bindir "/bun"))
                ;; libNativeWrapper.so's tray layer links against the
                ;; ayatana fork's soname, which Guix does not ship.  Guix's
                ;; libappindicator exports the same five unversioned
                ;; app_indicator_* symbols; the shorter replacement name is
                ;; rewritten in place.  The remaining shared libraries
                ;; (libElectrobunCore, libasar, librust_pty) are left
                ;; untouched and resolve everything via LD_LIBRARY_PATH.
                (invoke "patchelf" "--replace-needed"
                        "libayatana-appindicator3.so.1"
                        "libappindicator3.so.1"
                        (string-append bindir "/libNativeWrapper.so")))))
          (add-after 'patch-elf 'install-desktop
            (lambda _
              (let* ((out #$output)
                     (apps (string-append out "/share/applications")))
                (mkdir-p apps)
                (make-desktop-entry-file
                 (string-append apps "/thinkrail.desktop")
                 #:name "ThinkRail"
                 #:comment #$(package-synopsis this-package)
                 #:exec (string-append out "/bin/thinkrail")
                 #:icon "thinkrail"
                 #:categories '("Development" "IDE")
                 #:startup-w-m-class "ThinkRail"))))
          (add-after 'install-desktop 'install-icons
            (lambda _
              (let* ((src (string-append #$output "/lib/thinkrail"
                                         "/Resources/appIcon.png"))
                     (dst (string-append #$output "/share/icons/hicolor"
                                         "/512x512/apps/thinkrail.png")))
                (mkdir-p (dirname dst))
                (copy-file src dst))))
          (add-after 'install-icons 'wrap-program
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (libdir (string-append out "/lib/thinkrail"))
                     (fontconfig (assoc-ref inputs "fontconfig-minimal"))
                     (runtime-dirs
                      (map (lambda (name) (assoc-ref inputs name))
                           '("cairo" "fontconfig-minimal" "gcc:lib"
                             "gdk-pixbuf" "glib" "glibc" "gtk+"
                             "libappindicator" "libsoup" "mesa"
                             "webkitgtk-for-gtk3")))
                     (lib-paths (map (lambda (dir)
                                       (string-append dir "/lib"))
                                     runtime-dirs))
                     (share-paths (map (lambda (dir)
                                         (string-append dir "/share"))
                                       runtime-dirs)))
                (wrap-program (string-append out "/bin/thinkrail")
                  `("LD_LIBRARY_PATH" prefix
                    (,(string-append libdir "/bin") ,libdir ,@lib-paths))
                  ;; Keep the system value (prefix semantics): overwriting
                  ;; XDG_DATA_DIRS breaks gdk-pixbuf loader/mime resolution.
                  `("XDG_DATA_DIRS" prefix
                    (,(string-append out "/share") ,@share-paths))
                  `("GI_TYPELIB_PATH" prefix
                    (,(string-append (assoc-ref inputs "glib")
                                     "/lib/girepository-1.0")
                     ,(string-append (assoc-ref inputs "gtk+")
                                     "/lib/girepository-1.0")
                     ,(string-append
                       (assoc-ref inputs "webkitgtk-for-gtk3")
                       "/lib/girepository-1.0")))
                  `("GIO_EXTRA_MODULES" prefix
                    (,(string-append (assoc-ref inputs "glib")
                                     "/lib/gio/modules")))
                  `("FONTCONFIG_FILE" =
                    (,(string-append fontconfig "/etc/fonts/fonts.conf"))))
                ;; 遥测默认关闭：wrap-program 生成的 wrapper 末尾是
                ;; `exec -a "$0" …'，把通用 export 块插在它前面（变量表见
                ;; (jeans telemetry)，与 binary/electron build-system 同源）。
                (substitute* (string-append out "/bin/thinkrail")
                  (("^exec ") (string-append #$(telemetry-off-shell-snippet)
                                              "exec ")))))))))
    (native-inputs (list patchelf tar zstd))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("cairo" ,cairo)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("gdk-pixbuf" ,gdk-pixbuf)
              ("glib" ,glib)
              ("glibc" ,glibc)
              ("gtk+" ,gtk+)
              ;; libNativeWrapper.so's tray layer links against the
              ;; ayatana fork's soname; repointed to this implementation.
              ("libappindicator" ,libappindicator)
              ("libsoup" ,libsoup)
              ("mesa" ,mesa)
              ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)))
    ;; The github updater matches the release asset URL against
    ;; "<name>-<version>"-style patterns, so upstream-name must be the
    ;; asset filename prefix that precedes the version: the source asset is
    ;; stable-linux-x64-ThinkRail-<version>.tar.zst.  With "thinkrail" here,
    ;; guix refresh reports "no updater" and the package never gets updates.
    (properties `((upstream-name . "stable-linux-x64-ThinkRail")))
    (home-page "https://thinkrail.ai/")
    (synopsis "JetBrains' lightweight AI coding IDE with the pi agent")
    (description
     "ThinkRail is a desktop coding environment from JetBrains that pairs a
lightweight IDE with the pi coding agent.  The agent can read code, edit
files, run commands, and review its own results, while projects stay in
regular local git repositories and connect to the LLM providers you
configure.  This package provides the prebuilt desktop release.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

(define-public zcode
  (package
    (name "zcode")
    (version "4.2.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://cdn-zcode.z.ai/zcode/electron/releases/"
             version "/linux-x64/ZCode-" version "-linux-x64.deb"))
       (sha256
        (base32 "16b513fprc676vfc2q1dfpd18cc50l3z72gy4hb6rli884x484c0"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "zcode"
      #:app-dir "lib/zcode"
      #:application-directory "zcode"
      ;; safeStorage 凭据持久化需要会话 secrets 服务：inputs 能定位到 gdbus /
      ;; gnome-keyring-daemon / gcr-prompter（即含 glib:bin / gnome-keyring /
      ;; gcr-3 三个输入）便自动启用 build/electron.scm 的
      ;; ensure-secret-service-phase（探测在位就不动，缺服务才兜底拉
      ;; gnome-keyring；用户显式 --password-store 永远最优先）。
      #:unpack-method 'deb-xz
      #:install-plan
      #~'(("opt/ZCode" "lib/zcode"))
      ;; install-bin symlink, generated desktop entry and the hicolor
      ;; icon copy are beyond install-plan: kept as small escape-hatch
      ;; phases on top of the electron defaults.
      #:modules '((guix build utils)
                  (ice-9 ftw)
                  (ice-9 regex)
                  (srfi srfi-26))
      #:imported-modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          (add-after 'install 'patch-guix-bin-paths
            ;; Linux 分支的 login-env 默认 PATH 是发行版布局（/usr/sbin:
            ;; /usr/local/bin:…），登录 shell 捕获出来等于空环境。换成
            ;; gxProfilePath()（SPECS 里 zcode 那张表）。
            (lambda _
              (invoke "python3" #$%asar-guix-paths-script "zcode"
                      (string-append #$output
                                     "/lib/zcode/resources/app.asar"))))
          (add-after 'patchelf 'install-bin
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (exe (string-append out "/lib/zcode/zcode")))
                (mkdir-p bin)
                (symlink exe (string-append bin "/zcode")))))
          (add-after 'install-bin 'install-desktop
            (lambda _
              (let* ((out #$output)
                     (apps (string-append out "/share/applications")))
                (mkdir-p apps)
                (make-desktop-entry-file
                 (string-append apps "/zcode.desktop")
                 #:name "ZCode"
                 #:type "Application"
                 #:comment #$(package-synopsis this-package)
                 #:exec (string-append #$output "/bin/zcode %U")
                 #:icon "zcode"
                 #:categories '("Development")
                 #:mime-type '("x-scheme-handler/zcode")
                 #:startup-w-m-class "ZCode"))))
          (add-after 'install-desktop 'install-icons
            (lambda _
              (let* ((out #$output)
                     (icon-src "usr/share/icons/hicolor")
                     (icon-dst (string-append out "/share/icons/hicolor")))
                ;; Upstream hicolor icons are already named zcode.png, which is
                ;; what Icon=zcode looks up.  Copying each file onto that
                ;; same path and then deleting every zcode.png removes them.
                (when (file-exists? icon-src)
                  (copy-recursively icon-src icon-dst)))))
          ;; zcode 在 fork 子进程时用 $b() 构造环境：打包版只返回 4 个
          ;; OTEL/telemetry 变量（不读 .env），经 pa() 加工后 fork 出去的
          ;; zcode-host 完全没有会话环境。而 runPhase 里的凭据走
          ;; @napi-rs/keyring（dbus-secret-service → C libdbus），libdbus 只认
          ;; DBUS_SESSION_BUS_ADDRESS，缺失时退回编译期已禁用的 X11
          ;; autolaunch（"Using X11 for dbus-daemon autolaunch was disabled at
          ;; compile time"），表现为所有 oauth/credential RPC 报
          ;; CREDENTIAL_SECURE_STORAGE_UNAVAILABLE。wrapper 里 export 无效
          ;; （白名单会丢掉），所以必须让 fork 处展开 process.env：把锚点参数
          ;; （<var>.hostProcessLocalEnv）原位换成等长的 process.env，an()
          ;; 本身是 `{...e, ...yL()}`，传完整环境同样成立。
          ;; 替换保持字节数相同，asar 的 offset 表无需重算；锚点用正则匹配
          ;; minified 参数名与后随的 "()" 函数名都会随每个版本变，写死字面
          ;; 锚点每次升级都断（3.18.2–4.0.0 三次实证）。
          (add-after 'install-icons 'patch-host-process-env
            (lambda _
              (invoke "python3" "-c"
                      (string-append
                       "import re,sys\n"
                       "p=sys.argv[1]\n"
                       "d=open(p,'rb').read()\n"
                       "pat=re.compile(\n"
                       "    rb'\\.\\.\\.([A-Za-z_$][\\w$]*)'\n"
                       "    rb'\\(([A-Za-z_$][\\w$]*)'\n"
                       "    rb'\\.hostProcessLocalEnv\\)'\n"
                       "    rb'(?=,\\.\\.\\.)')\n"
                       "m=list(pat.finditer(d))\n"
                       "assert len(m)==1, ('unexpected anchor count:'\n"
                       "                   ' %d' % len(m))\n"
                       "m=m[0]\n"
                       "inner=m.group(2)+b'.hostProcessLocalEnv'\n"
                       "repl=b'process.env'\n"
                       "pad=len(inner)-len(repl)\n"
                       "assert pad>=0, 'anchor too short to pad'\n"
                       "i=m.start(2)\n"
                       "d=d[:i]+repl+b' '*pad+d[i+len(inner):]\n"
                       "open(p,'wb').write(d)\n")
                      (string-append #$output
                                     "/lib/zcode/resources/app.asar")))))))
    (native-inputs (list binutils python tar xz))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("nss-certs" ,nss-certs)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("gcr" ,gcr-3)
              ("glibc" ,glibc)
              ("glib" ,glib)
              ("glib:bin" ,glib "bin")
              ("gnome-keyring" ,gnome-keyring)
              ("gtk+" ,gtk+)
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("libappindicator" ,libappindicator)
              ("mesa" ,mesa)
              ("nss" ,nss)
              ("openssl" ,openssl)
              ("vulkan-loader" ,vulkan-loader)
              ("wayland" ,wayland)))
    (home-page "https://zcode.z.ai/")
    (synopsis "Desktop application for agent-assisted development")
    (description
     "Simple, Fast, Vibe‑Ready ! -- ZCode combines the best AI agents
with your existing tools so you can plan, code, review, and deploy
without friction.")
    (license (license:nonfree "https://zcode.z.ai/"))
    (supported-systems '("x86_64-linux"))))

;;; ZCode Proxy: local OpenAI/Anthropic-compatible proxy spending Z.AI and
;;; BigModel GLM coding-plan quotas (MIT, bun --compile single-file release).
;;;
;;; Upstream builds each release asset with `bun build --compile` (see the
;;; build:* scripts in package.json), so the linux-x64 asset is a self-contained
;;; binary with an embedded `.bun` section: `readelf -S` shows a PROGBITS `.bun`
;;; segment, and strings show bun's "Error writing .bun section to ELF"
;;; self-extraction message.  Rewriting the interpreter/RPATH with patchelf
;;; would shift the ELF layout and corrupt that section, and a Guix ld-linux
;;; wrapper would redirect /proc/self/exe away from the real binary — both are
;;; forbidden for this category (see conventions-prebuilt.md "自定位二进制").  The
;;; binary is therefore installed unpatched and runs through the system-wide
;;; nix-ld-service-type, whose default library list already covers the only
;;; NEEDED entries (`readelf -d`: libc.so.6, ld-linux-x86-64.so.2,
;;; libpthread.so.0, libdl.so.2, libm.so.6 — all glibc).
;;;
;;; No exe-relative resources: the release is a single file with no sidecars,
;;; config lives in ./config.yaml (auto-generated on first start) and every
;;; credential/cache path is homedir-relative (~/.zcode-proxy, ~/.zcode,
;;; ~/.zcode-captcha-cdn-cache — verified against src/), so installing the
;;; binary directly to bin/ under its upstream name is safe.
;;;
;;; License evidence: the repo carries no LICENSE file and package.json has
;;; no license field, but README.md ends with "## License / MIT".  Release
;;; evidence: tag v4.6.7 (stable, not prerelease), asset zcode-proxy-linux-x64
;;; (85 MB).  Tags are a single v* series, so no release-tag-prefix is needed;
;;; upstream-name matches the version-less asset filename prefix (same shape
;;; as herdr-bin).

(define-public zcode-proxy-bin
  (package
    (name "zcode-proxy-bin")
    (version "4.9.4")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/TriDefender/zcode-api/releases/download/"
             "v" version "/zcode-proxy-linux-x64"))
       (sha256
        (base32 "13s805nw94kh5b7ljjr5686cs6705949sm0kw61qjzzn2mmca7n8"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; bun --compile self-locating single file: install unpatched and
      ;; unwrapped, runs through the system-wide nix-ld service.
      #:unpack-method 'file
      #:install-plan
      #~'(("zcode-proxy-linux-x64" "bin/zcode-proxy"))
      #:patchelf? #f
      #:wrap? #f))
    (properties `((upstream-name . "zcode-proxy")))
    (home-page "https://github.com/TriDefender/zcode-api")
    (synopsis "Local proxy exposing GLM coding plans as OpenAI/Anthropic APIs")
    (description
     "ZCode Proxy is a local proxy that exposes Z.AI and BigModel GLM
coding-plan quotas through standard OpenAI, Anthropic, and Responses (Codex)
interfaces on @code{http://127.0.0.1:8080}, so tools such as Claude Code and
Codex CLI can spend plan quotas.  It ships an interactive terminal panel for
login and start/stop control, a built-in @code{/webui} chat page, and an
Android companion app.  This package provides the prebuilt @code{linux-x64}
release and needs the @code{nix-ld} system service to run.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; OmO is an AI coding-agent CLI built on the pi agent core (memory
;;; system, CodeMode, Anthropic subscriptions, installable extensions).
;;; Upstream naming is split three ways: the GitHub repo is
;;; oh-my-openagent, the npm package still carries the pre-rename name
;;; oh-my-opencode, while the product, release assets and CLI all say
;;; OmO/omo -- hence package name omo-bin with upstream-name "omo"
;;; (the release asset filename prefix).
;;;
;;; Upstream builds the release asset with `bun build --compile`:
;;; readelf -S shows the self-locating `.bun` / `.bun_builtins` sections,
;;; so patchelf and ld-linux wrappers are both forbidden here
;;; (conventions-prebuilt.md "自定位二进制").  Installed unpatched; runs
;;; through the system-wide nix-ld-service-type, whose default library
;;; list already covers the only NEEDED entries (readelf -d: libc.so.6,
;;; ld-linux-x86-64.so.2, libpthread.so.0, libdl.so.2, libm.so.6 -- all
;;; glibc).  The senpi-desktop-engine sidecar ships embedded in bunfs
;;; (/$bunfs/root/omo-runtime/native/prebuilds/linux-x64/...) and every
;;; config path is homedir-relative (~/.omo), so one file in bin/ is the
;;; whole runtime.
;;;
;;; License evidence: LICENSE.md is the Sustainable Use License 1.0 (the
;;; n8n model; package.json license field "SUL-1.0") -- source-visible
;;; but nonfree, so -bin naming with nonguix nonfree.  Release evidence:
;;; tag v5.1.28 (stable, GitHub Latest), asset omo-linux-x64 (150 MB).
;;; guix refresh handles the whole update cycle despite the version-less
;;; asset filename (verified end-to-end: with the package downgraded to
;;; 5.1.27, `refresh -u` rebuilt the download URL, recomputed the hash
;;; and restored 5.1.28), so it belongs on the auto-update workflow's
;;; refresh list.

(define-public omo-bin
  (package
    (name "omo-bin")
    (version "5.1.213")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/code-yeongyu/oh-my-openagent/releases/download/"
             "v" version "/omo-linux-x64"))
       (sha256
        (base32 "1kqg0gvcq1hjpnn289cfkj9ln37h86khi73121n7jbpknj337yjs"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; bun --compile self-locating single file: install unpatched and
      ;; unwrapped, runs through the system-wide nix-ld service.
      #:unpack-method 'file
      #:install-plan
      #~'(("omo-linux-x64" "bin/omo"))
      #:patchelf? #f
      #:wrap? #f))
    (properties `((upstream-name . "omo")))
    (home-page "https://github.com/code-yeongyu/oh-my-openagent")
    (synopsis "AI coding agent CLI with memory system and extensions")
    (description
     "OmO is an AI coding agent command-line interface built on the pi
agent core: it drives multi-model coding sessions with read, bash, edit
and write tools, a built-in memory system, durable scheduled prompts, and
installable extension packages (@command{omo install}).  Configuration
lives in @file{~/.omo}; on first start it migrates a pre-existing
@file{~/.pi/agent} directory.  This package provides the prebuilt
@code{linux-x64} release and needs the @code{nix-ld} system service to
run.")
    (license (license:nonfree
              "https://github.com/code-yeongyu/oh-my-openagent/blob/main/LICENSE.md"))
    (supported-systems '("x86_64-linux"))))

;;; cua-driver is the computer-use automation driver from the trycua/cua
;;; monorepo (MIT).  The release tarball ships an FHS dynamic ELF set that
;;; needs libX11/libXi/libxkbcommon and libgcc_s; every ELF gets the Guix
;;; interpreter and an explicit RPATH.  The payload lives in
;;; libexec/cua-driver/ mirroring the upstream release directory layout
;;; (0.87.0 dropped the cua-cursor-theme asset; the driver resolves its
;;; wayland-helper there), and bin/cua-driver is a thin wrapper that enables the
;;; native Wayland backend only when WAYLAND_DISPLAY is set (X11 capture
;;; is broken on pure-Wayland compositors like niri) and disables the
;;; default PostHog telemetry.
(define-public cua-driver-bin
  (package
    (name "cua-driver-bin")
    (version "0.92.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/trycua/cua/releases/download/"
             "cua-driver-rs-v" version
             "/cua-driver-rs-" version "-linux-x86_64-binary.tar.gz"))
       (sha256
        (base32 "05gspj0j01ik20124iby13qcdfqzz7paksd8708ykn0a4pnkf751"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; Flat tarball (no top-level dir); FHS ELF set with a thin
      ;; hand-written launcher.  wayland-helper/ installs verbatim and
      ;; stays unpatched, as before.
      #:unpack-method 'tar
      #:install-plan
      #~'(("cua-driver" "libexec/cua-driver/cua-driver")
          ("libcua_driver_sdk.so" "libexec/cua-driver/libcua_driver_sdk.so")
          ("cua_driver_node_runtime.node"
           "libexec/cua-driver/cua_driver_node_runtime.node")
          ("wayland-helper" "libexec/cua-driver/wayland-helper"))
      #:patchelf-plan
      #~'(("libexec/cua-driver/cua-driver"
           "libx11" "libxi" "libxkbcommon" "gcc:lib")
          ("libexec/cua-driver/libcua_driver_sdk.so"
           "libx11" "libxi" "libxkbcommon" "gcc:lib")
          ("libexec/cua-driver/cua_driver_node_runtime.node"
           "libx11" "libxi" "libxkbcommon" "gcc:lib"))
      #:phases
      #~(modify-phases %standard-phases
          ;; Flat tarball: several top-level files plus wayland-helper/.  The
          ;; default unpack would chdir into wayland-helper, so unpack flat.
          (replace 'unpack
            (lambda _
              (invoke "tar" "xvf" #$source)))
          (add-after 'install 'install-wrapper
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (libexec (string-append out "/libexec/cua-driver")))
                (mkdir-p bin)
                (call-with-output-file (string-append bin "/cua-driver")
                  (lambda (port)
                    (format port "#!~a/bin/bash
if [ -n \"${WAYLAND_DISPLAY:-}\" ]; then
  export CUA_DRIVER_RS_ENABLE_WAYLAND=1
fi
export CUA_DRIVER_RS_TELEMETRY_ENABLED=0
exec ~a \"$@\""
                            #$(this-package-input "bash-minimal")
                            (string-append libexec "/cua-driver"))))
                (chmod (string-append bin "/cua-driver") #o555)))))))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("gcc:lib" ,gcc "lib")
              ("glibc" ,glibc)
              ("libx11" ,libx11)
              ("libxi" ,libxi)
              ("libxkbcommon" ,libxkbcommon)))
    (home-page "https://github.com/trycua/cua")
    (synopsis "Cross-platform computer-use automation driver")
    (description
     "Cua is a computer-use automation driver that exposes screenshot
capture, window discovery, and keyboard/mouse input injection through a
stdio MCP server (cua-driver mcp).  It backs the computer_use toolset of
AI agent runtimes and speaks both X11 and native Wayland on Linux.
Runtime state lives in ~/.cua-driver; upgrades are owned by the channel
so the bundled self-updater should not be used.")
    (properties `((upstream-name . "cua-driver-rs")
                  (release-tag-prefix . "^cua-driver-rs-v")))
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Magpie: menu-bar hub that routes AI coding agents to any model
;;; (yetone/magpie, MIT).
;;;
;;; The Linux release is a single dynamically-linked Go ELF built with
;;; Wails (GTK3 + webkit2gtk-4.1, same stack as Tauri).  All web assets
;;; are embedded in the binary (Go embed) and no sidecar files ship in
;;; the release.
;;;
;;; patchelf must not touch this ELF: --set-interpreter/--set-rpath
;;; rewrite the program headers and leave the .note/.dynsym sections
;;; outside any PT_LOAD, after which the dynamic loader segfaults in
;;; dl_main before main() runs (gdb: "Loadable section outside of ELF
;;; segments"; the unpatched binary runs fine).  Same category as the
;;; bun --compile lesson — instead of patching, the unmodified ELF is
;;; installed under its upstream name in libexec/ and launched through
;;; the Guix ld-linux wrapper with --argv0 and --library-path (the
;;; github-copilot pattern).
;;;
;;; NEEDED at 0.1.1203 (re-check with `patchelf --print-needed` on
;;; upgrades; Go rebuilds can add or drop entries): libgtk-3, libgdk-3,
;;; libgdk_pixbuf-2.0, libgio-2.0, libgobject-2.0, libglib-2.0,
;;; libfontconfig (new in 0.1.1167 — must sit in --library-path),
;;; libX11, libwebkit2gtk-4.1, libsoup-3.0, libjavascriptcoregtk-4.1,
;;; libc.
;;;
;;; The Wails self-updater (wails:updater:* IPC) is runtime-only —
;;; there is no package-type file to remove — and upgrades are owned by
;;; the channel.  Plugins and sign-in state live under the user's XDG
;;; data dirs, which the wrapper leaves untouched (prefix semantics).
;;;
;;; Desktop integration mirrors upstream's install.sh: a menu entry
;;; claiming the x-scheme-handler/magpie MIME type (magpie://import
;;; links) plus a 256x256 icon.  The release ships neither, so the
;;; entry is generated and the icon is fetched from the very URL the
;;; installer downloads it from.
;;;
;;; magpie also keeps a copy of that entry in the user's XDG_DATA_HOME,
;;; rewritten on every start with os.Executable() as the command --
;;; which under this launcher is ld.so, so the copy cannot start
;;; anything.  It nevertheless decides what the menu runs, because
;;; launchers walk XDG_DATA_HOME before XDG_DATA_DIRS and keep the
;;; first entry they see for a given desktop file id.  The wrapper
;;; therefore re-seals that copy read-only whenever it is missing,
;;; stale or writable; see the comment there.
(define magpie-icon
  (origin
    (method url-fetch)
    (uri "https://usemagpie.ai/img/icon-256.png")
    (sha256
     (base32 "0167a1hh5mv99m35vqwzns3fs05a6308hhidqk7qynp0jrjpqhsp"))))

(define-public magpie-bin
  (package
    (name "magpie-bin")
    (version "0.1.8268")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/yetone/magpie-releases/releases/download/"
             "v" version "/magpie-linux-amd64"))
       (sha256
        (base32 "0zjrn59zk1daxx3cfqz0i196n0gcs3rlc03d36f79bwgrb6i0f7w"))))
    (build-system binary-build-system)
    (arguments
     (list
      ;; Single raw ELF, no archive; unpatched — see the comment above.
      #:unpack-method 'file
      #:install-plan
      #~'(("magpie-linux-amd64" "libexec/magpie/magpie"))
      #:patchelf? #f
      #:wrap? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-wrapper
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (real (string-append out "/libexec/magpie/magpie"))
                     (ld.so (string-append (assoc-ref inputs "glibc")
                                           #$(glibc-dynamic-linker)))
                     (libs (string-join
                            (map (lambda (name)
                                   (string-append
                                    (assoc-ref inputs name) "/lib"))
                                 '("fontconfig-minimal" "gdk-pixbuf"
                                   "glib" "glibc" "gtk+" "libx11"
                                   "libsoup" "wayland"
                                   "webkitgtk-for-gtk3"))
                            ":"))
                     (fontconf (assoc-ref inputs "fontconfig-minimal"))
                     (gtk-share (string-append (assoc-ref inputs "gtk+")
                                               "/share"))
                     (webkit-share
                      (string-append
                       (assoc-ref inputs "webkitgtk-for-gtk3") "/share")))
                (mkdir-p bin)
                (call-with-output-file (string-append bin "/magpie")
                  (lambda (port)
                    (format port "#!~a/bin/bash
export FONTCONFIG_FILE=~a/etc/fonts/fonts.conf
# Prefix (not =) so the system XDG_DATA_DIRS is kept behind the bundle.
export XDG_DATA_DIRS=~a:~a${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}
# magpie rewrites the user-level magpie.desktop on every start: it opens
# the file, replaces its Exec= line with os.Executable() -- ld.so under
# this launcher -- and writes it back.  That copy beats the one this
# package installs, because launchers walk XDG_DATA_HOME before
# XDG_DATA_DIRS.  Seal the file read-only (the rewrite's open then
# fails) and re-seal it whenever it went missing, writable or stale.
# The bare command name keeps the entry valid across package upgrades.
d=\"${XDG_DATA_HOME:-$HOME/.local/share}/applications\"
f=\"$d/magpie.desktop\"
want=$(cat <<'SEALED'
# Sealed by the magpie-bin Guix wrapper: left writable, magpie replaces
# this file's Exec line with os.Executable() (ld.so) on every start.
[Desktop Entry]
Type=Application
Name=magpie
Comment=Every agent's model. One place.
Exec=magpie %u
Icon=magpie
StartupWMClass=magpie
Categories=Development;Utility;
MimeType=x-scheme-handler/magpie;
Terminal=false
SEALED
);
if [ \"$(cat \"$f\" 2>/dev/null)\" != \"$want\" ] || [ -w \"$f\" ]; then
  mkdir -p \"$d\" 2>/dev/null
  chmod u+w \"$f\" 2>/dev/null
  printf '%s\\n' \"$want\" > \"$f\" 2>/dev/null
  chmod 444 \"$f\" 2>/dev/null
fi
exec ~a --argv0 ~a --library-path ~a ~a \"$@\""
                            (assoc-ref inputs "bash-minimal")
                            fontconf
                            gtk-share
                            webkit-share
                            ld.so real libs real)))
                (chmod (string-append bin "/magpie") #o555))))
          (add-after 'install 'install-desktop-entry
            (lambda _
              (let ((apps (string-append #$output "/share/applications"))
                    (icons (string-append #$output
                                          "/share/icons/hicolor/256x256/apps")))
                (mkdir-p apps)
                (mkdir-p icons)
                (copy-file #$magpie-icon (string-append icons "/magpie.png"))
                (make-desktop-entry-file
                 (string-append apps "/magpie.desktop")
                 #:name "magpie"
                 #:comment "Every agent's model. One place."
                 #:exec (string-append #$output "/bin/magpie %u")
                 #:icon "magpie"
                 #:categories '("Development" "Utility")
                 #:mime-type "x-scheme-handler/magpie"
                 #:startup-w-m-class "magpie"
                 #:terminal #f
                 #:startup-notify #f)))))))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("fontconfig-minimal" ,fontconfig)
              ("gdk-pixbuf" ,gdk-pixbuf)
              ("glib" ,glib)
              ("glibc" ,glibc)
              ("gtk+" ,gtk+)
              ("libx11" ,libx11)
              ("libsoup" ,libsoup)
              ("wayland" ,wayland)
              ("webkitgtk-for-gtk3" ,webkitgtk-for-gtk3)))
    (properties '((upstream-name . "magpie")))
    (home-page "https://usemagpie.ai")
    (synopsis "Menu-bar hub that routes AI coding agents to any model")
    (description
     "Magpie is a menu-bar companion for AI coding agents: it connects
agents such as Codex CLI and Claude Code to the provider of your choice
(DeepSeek, Kimi, GLM, Copilot, OpenRouter, and many more), keeps their
credentials and usage in one place, and exposes its own
OpenAI-compatible proxy endpoint.  This package provides the prebuilt
binary release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; WorkBuddy（中国版）：腾讯的 AI 办公智能体桌面端，闭源 Electron 应用。
;;;
;;; 版本信号。官网 Linux 一栏只写「到统信 UOS/银河麒麟应用商店下载」，官方
;;; 桌面更新通道却直接提供 Linux 构建：主信号取与产物同域的清单
;;;   https://download.codebuddy.cn/workbuddy/saas/version.json
;;; （linux-x64-deb.stable.version），备用信号取
;;;   https://copilot.tencent.com/v2/update?platform=workbuddy-linux-x64-deb
;;; 清单里的版本就是完整文件名主体（<semver>.<build>-<commit>），故 version
;;; 保留 commit 后缀：上游会用同一数字版本重切构建并换后缀，只留数字版本的
;;; 包永远等不到重钉。自动更新见 scripts/check-updates/handlers/workbuddy_cn.py。
;;;
;;; 源站。download.codebuddy.cn 是 CDN，上游会原地重传同名文件，重传窗口内
;;; 大陆与海外边缘可能给出不同字节；本包 hash 固定，故固定 COS 桶的全球加速
;;; 端点（同一对象、各处同字节），与 flatpark 的 resolve-update.sh 同款处理。
;;; 路径与文件名和 CDN 完全一致，只换主机。
;;;
;;; 布局。deb 把整棵 electron-builder 产物放在 /opt/WorkBuddy，里面另有捆绑的
;;; Node 与 CPython 运行时供智能体调用工具。主二进制 workbuddy 的 DT_RPATH 是
;;; $ORIGIN，NEEDED 里带同目录的 libffmpeg.so——#:preserve-rpath? 必须为 #t，
;;; 否则 RPATH 被换成 store 路径后 libffmpeg 解析失败，启动即挂。
;;;
;;; 数据目录。应用不读 XDG 变量：账号状态、插件、日志与它自己下载的运行时都
;;; 在 ~/.workbuddy，任务工作区在 ~/WorkBuddy，凭据回退密钥在
;;; ~/.workbuddy-key-fallback。

(define-public workbuddy-cn
  (package
    (name "workbuddy-cn")
    (version "5.11.8.45417984-2cb2a2cb")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://acc-1258344699.cos.accelerate.myqcloud.com/"
             "workbuddy/saas/linux-x64-deb/"
             "WorkBuddy-linux-x64-deb-" version ".deb"))
       (sha256
        (base32 "08kaazbyhzi3a2z7wgx0h2k5pqg31z9rkznnfrihnfzk1271lvci"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "workbuddy"
      ;; 安装路径用上游原名：-cn 只是本通道区分区域版本的记号，上游不认识它
      ;; （scripts/check-package-paths.py 的规则，cindy-cn-bin 同为 lib/cindy）。
      #:app-dir "lib/workbuddy"
      #:application-directory "workbuddy"
      #:unpack-method 'deb-xz
      ;; 捆绑的 .so/.node 用 $ORIGIN 定位同目录依赖（libffmpeg、pty.node 等），
      ;; RPATH 被替换即失效。
      #:preserve-rpath? #t
      #:install-plan
      #~'(("opt/WorkBuddy" "lib/workbuddy")
          ("usr/share/applications/workbuddy.desktop"
           "share/applications/workbuddy.desktop")
          ("usr/share/icons/hicolor" "share/icons/hicolor"))
      #:desktop-files
      #~'(("share/applications/workbuddy.desktop"
           "bin/workbuddy"
           "share/icons/hicolor/512x512/apps/workbuddy.png"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          (add-after 'patchelf 'install-bin
            (lambda _
              (let ((bin (string-append #$output "/bin")))
                (mkdir-p bin)
                (symlink (string-append #$output "/lib/workbuddy/workbuddy")
                         (string-append bin "/workbuddy"))))))))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("glib" ,glib)
              ("glibc" ,glibc)
              ("gtk+" ,gtk+)
              ;; 登录凭据走系统 secrets 服务（Electron safeStorage 运行时
              ;; dlopen libsecret-1.so.0，NEEDED 看不见）。
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nss" ,nss)
              ("nss-certs" ,nss-certs)))
    (home-page "https://www.workbuddy.cn/")
    (synopsis "AI agent desktop workspace from Tencent")
    (description
     "WorkBuddy is an Electron desktop application in which an AI agent plans
and carries out office work: it reads documents, edits files, drives
applications and reports progress while running.  This is the China build
distributed through Tencent's own update channel; signing in requires a
Tencent account.")
    (license (license:nonfree "https://www.workbuddy.cn/"))
    (supported-systems '("x86_64-linux"))))

;;; Qoder CN: Alibaba's agent workbench for human and AI software teams
;;; (closed-source Electron desktop client).
;;;
;;; 版本通道（2026-11-07 摸清）：上游不发 GitHub release，Linux .deb 只挂在
;;; 阿里云 OSS 上。官网和下载页给的是
;;;   .../qoder-app/releases/latest/Qoder-CN-linux-amd64.deb
;;; ——那是 OSS 里一次 CopyObject 出来的副本，每次发版被同名对象原地覆盖，
;;; 对 Guix 不可用（同一 URL 的内容会变，hash 必然漂移）。可固定的是桌面端
;;; 自更新通道的 electron-builder generic provider 清单，以及按版本归档的
;;; 资产目录：
;;;   https://static.qoder.com.cn/qoder-app/releases/latest-linux.yml
;;;   https://static.qoder.com.cn/qoder-app/releases/<version>/Qoder-CN-linux-amd64.deb
;;; 历史版本目录一直保留（0.3.0 起各版本实测仍可下载），所以 URI 指向
;;; releases/<version>/ 后，同一版本号的内容就是稳定的。版本发现交给
;;; scripts/check-updates/handlers/qoder_cn.py（读清单；同版本按清单 sha256
;;; 重钉，防上游原地重传）。
;;;
;;; 包内是 Electron 43（Chrome 150）的标准 /opt 布局：
;;;   - qoder-cn        主程序，RPATH=$ORIGIN 用于找同目录的 libffmpeg.so /
;;;                     libEGL / libGLESv2 / libvulkan / libvk_swiftshader
;;;   - chrome-sandbox  安装但非 setuid-root：Guix 下靠 user namespace
;;;                     sandbox（cindy-cn-bin 同一处理）
;;;   - resources/app.asar.unpacked/node_modules/ 原生模块：keytar 运行期
;;;                     dlopen libsecret-1.so.0（NEEDED 里看不见）、node-pty、
;;;                     sharp（自带 libvips-cpp.so，$ORIGIN RPATH 自足）、
;;;                     @napi-rs/canvas
;;;   - resources/package-type 是 electron-updater 的替换许可，由
;;;                     electron-build-system 的 disable-updater phase 删掉
;;;
;;; 登录链（2026-11-09 实证）：safeStorage/keytar dlopen libsecret-1.so.0 +
;;; 会话里的 org.freedesktop.secrets 服务，缺服务即退 basic_text 后端、
;;; isEncryptionAvailable() 报 false、应用拒绝持久化凭据（niri 下每次启动
;;; 都要重新登录）。wrapper 的 ensure-secret-service phase 在 exec 前补
;;; 服务并固定 --password-store=gnome-libsecret（cindy-cn-bin 同款）。
;;;
;;; 远程控制链（2026-11-09 实证）：utilityProcess.fork 用过滤后的 env
;;; （仅 HOME/PATH/LANG 等）重新 exec process.execPath，LD_LIBRARY_PATH
;;; 丢失；Guix 的 nss 库在 <nss>/lib/nss/，wrapper 的 LD_LIBRARY_PATH 特判
;;; 了它而 RUNPATH 没有 ⇒ 子进程 libnss3.so cannot open、退出 127。
;;; 基座 auto-lib-dirs 对 nss input 追加 /lib/nss 后自足。
;;;
;;; 闭源（.deb 的 License 字段为 unknown，随包只有 Electron/Chromium 的许可
;;; 文本），按通道惯例不加 -bin 后缀。

(define-public qoder-cn
  (package
    (name "qoder-cn")
    (version "0.6.14")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://static.qoder.com.cn/qoder-app/releases/"
             version "/Qoder-CN-linux-amd64.deb"))
       (sha256
        (base32 "0c43m0fshvw4cfbfrcfhv021cc8xffgj01jar384jmzpks61kcx0"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "qoder-cn"
      #:app-dir "lib/qoder-cn"
      #:application-directory "qoder-cn"
      ;; safeStorage 凭据持久化需要会话 secrets 服务：inputs 能定位到 gdbus /
      ;; gnome-keyring-daemon / gcr-prompter（即含 glib:bin / gnome-keyring /
      ;; gcr-3 三个输入）便自动启用 build/electron.scm 的
      ;; ensure-secret-service-phase（探测在位就不动，缺服务才兜底拉
      ;; gnome-keyring；用户显式 --password-store 永远最优先）。
      #:unpack-method 'deb-xz
      ;; 主程序 RPATH=$ORIGIN 用来找同目录 libffmpeg.so 等；sharp 的 .node
      ;; 也靠 $ORIGIN 相对路径找自带的 libvips。prepend 而不是替换。
      #:preserve-rpath? #t
      ;; @img/ 子树（sharp 的 .node 与自带 libvips-cpp.so）自包含，patch
      ;; 反而有 DT_INIT 失步风险（cindy-cn-bin 实证），整体跳过。
      #:patchelf-exclude
      #~'("lib/qoder-cn/resources/app.asar.unpacked/node_modules/@img/")
      #:install-plan
      #~'(("opt/Qoder-CN" "lib/qoder-cn")
          ("usr/share/applications/qoder-cn.desktop"
           "share/applications/qoder-cn.desktop")
          ("usr/share/icons/hicolor" "share/icons/hicolor")
          ("usr/share/doc/qoder-cn" "share/doc/qoder-cn"))
      #:desktop-files
      #~'(("share/applications/qoder-cn.desktop"
           "bin/qoder-cn"
           "share/icons/hicolor/256x256/apps/qoder-cn.png"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          (add-after 'install 'patch-guix-bin-paths
            ;; 重启脚本的 /bin/bash、ELECTRON_RUN_AS_NODE 包装的 /usr/bin/env、
            ;; 杀 esa-agent 的 /usr/bin/pkill，以及 which/lsof/nvidia-smi/lspci
            ;; 的绝对路径（SPECS 里 qoder-cn 那张表）。
            (lambda _
              (invoke "python3" #$%asar-guix-paths-script "qoder-cn"
                      (string-append #$output
                                     "/lib/qoder-cn/resources/app.asar"))))
          (add-after 'patchelf 'install-bin
            (lambda _
              (let* ((out #$output)
                     (bin (string-append out "/bin")))
                (mkdir-p bin)
                (symlink (string-append out "/lib/qoder-cn/qoder-cn")
                         (string-append bin "/qoder-cn"))))))))
    (native-inputs (list binutils python tar xz))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("cairo" ,cairo)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("gcr" ,gcr-3)
              ("glibc" ,glibc)
              ("glib" ,glib)
              ("glib:bin" ,glib "bin")
              ("gnome-keyring" ,gnome-keyring)
              ("gtk+" ,gtk+)
              ;; keytar 运行期 dlopen libsecret-1.so.0（NEEDED 里看不见）；
              ;; 登录凭据由系统 secrets 服务提供。
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nss" ,nss)
              ("nss-certs" ,nss-certs)
              ("pango" ,pango)))
    (home-page "https://qoder.com")
    (synopsis "Agent workbench for human and AI software teams")
    (description
     "Qoder is an AI coding workspace in which an agent plans, reads code,
edits files, runs commands and reports progress while working.  This is the
China build distributed through Qoder's own update channel; signing in
requires a Qoder account.")
    (license (license:nonfree "https://qoder.com"))
    (supported-systems '("x86_64-linux"))))

;;; CrommaCode: proprietary agent terminal / desktop (GPUI + wgpu, not
;;; Electron).  Upstream deb layout:
;;;   /opt/crommacode/cromma-bees      main program (103 MB, stripped)
;;;   /opt/crommacode/bees             swarm CLI (6 MB)
;;;   /usr/bin/crommacode              symlink to the main program
;;;   /usr/share/applications/ai.cromma.bees.desktop
;;;   /usr/share/icons/hicolor/*/apps/ai.cromma.bees.png
;;;
;;; Two layout constraints drive the install plan:
;;;
;;; 1. bees must sit next to the main binary.  cromma-bees resolves it from
;;;    the current_exe parent directory ("cromma-bees: no `bees` next to ")
;;;    and only then falls back to PATH.  wrap-program renames the real ELF
;;;    to .cromma-bees-real, which keeps current_exe inside lib/crommacode/,
;;;    so both ELFs are installed there; bin/bees is an extra symlink for
;;;    plain shells.
;;;
;;; 2. wgpu dlopen()s libEGL.so.1, libvulkan.so.1, libwayland-client.so.0
;;;    and libwayland-egl.so.1.  Only libxcb, libxkbcommon, libxkbcommon-x11,
;;;    libasound, libgcc_s and libc are NEEDED, so RPATH covers those while
;;;    the wrapper's LD_LIBRARY_PATH supplies the dlopen'd set.
;;;
;;; 3. The UI is GPUI, whose fontdb reads FONTCONFIG_FILE (and a few
;;;    homedir-relative paths) but never XDG_DATA_DIRS.  Guix has no
;;;    /etc/fonts/fonts.conf, so a launcher-started session without that
;;;    variable would panic in resolve_font; the wrapper therefore supplies
;;;    a default and keeps any value the session already set.
;;;
;;; Runtime state lives in ~/.cromma-bees (0600 credential file) and the
;;; bees hive, both homedir-relative and independent of the install prefix.

(define-public crommacode
  (package
    (name "crommacode")
    (version "1.1.14")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://dl.cromma.ai/code/artifacts/" version
             "/CrommaCode-" version "-linux-amd64.deb"))
       (sha256
        (base32 "08mcqgk47ws3bs8i558mv19l6bgx9hvjr9c4k0n4ir1q0ab8y22a"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'deb-xz
      #:app-dir "crommacode"
      ;; opt/crommacode/ contents (bees included) land in lib/crommacode/.
      ;; The deb's /usr/bin/crommacode is an absolute /opt symlink, so it is
      ;; skipped and recreated below.
      #:install-plan
      #~'(("opt/crommacode/" "lib/crommacode/")
          ("usr/share/applications/ai.cromma.bees.desktop"
           "share/applications/")
          ("usr/share/icons/hicolor/" "share/icons/hicolor/"))
      #:wrap-plan
      #~'(("lib/crommacode/cromma-bees"
           ("LD_LIBRARY_PATH" ":" prefix
            (#$(file-append libglvnd "/lib")
             #$(file-append vulkan-loader "/lib")
             #$(file-append wayland "/lib")))))
      #:desktop-files
      #~'(("share/applications/ai.cromma.bees.desktop" "bin/crommacode"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'wrap 'wrap-fontconfig
            (lambda _
              ;; fontdb only looks at FONTCONFIG_FILE; keep a session-supplied
              ;; value and fall back to fontconfig's own default otherwise.
              (substitute*
                  (string-append #$output "/lib/crommacode/cromma-bees")
                (("^exec -a ")
                 (string-append
                  "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                  #$(file-append fontconfig "/etc/fonts/fonts.conf")
                  "}\"\n"
                  "exec -a ")))))
          (add-after 'desktop-files 'install-bin
            (lambda _
              (let ((bin (string-append #$output "/bin")))
                (mkdir-p bin)
                (symlink (string-append #$output "/lib/crommacode/cromma-bees")
                         (string-append bin "/crommacode"))
                (symlink (string-append #$output "/lib/crommacode/bees")
                         (string-append bin "/bees"))))))))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("glibc" ,glibc)
              ("libglvnd" ,libglvnd)
              ("libxcb" ,libxcb)
              ("libxkbcommon" ,libxkbcommon)
              ("vulkan-loader" ,vulkan-loader)
              ("wayland" ,wayland)))
    (home-page "https://cromma.ai/code")
    (synopsis "Terminal that turns coding-agent work into a watchable game")
    (description
     "CrommaCode is a desktop terminal for coding agents such as Claude Code
and Codex.  It runs an agent in a real terminal and renders the session as a
side-view game console, turning tool calls, plans and sub-agents into
watchable activity.  Its @command{bees} helper flies parallel workers, each in
its own git worktree and branch, and collects them back into the hive.
This package installs the vendor's prebuilt Linux release; an account is
required for the hosted features.")
    (license (license:nonfree "https://vibeloft.ai/terms"))
    (supported-systems '("x86_64-linux"))))

;;; DeepSeek Harness CLI（dsh，MIT；取自官方桌面 AppImage 的 dsh 运行时）。
;;;
;;; 官方分发站（download.deepseek.com）的桌面 AppImage 在 app.asar 的 dsh/
;;; 下打包了完整的 dsh 运行时（@deepseek-ai/dsh@<version> 及全部插件包，
;;; 外加桌面壳用的 dsh-desktop-host）；原生模块在 app.asar.unpacked/dsh/。
;;; 本包在构建期用 extract-asar.py 把 dsh/ 从 app.asar 抽出并合并
;;; app.asar.unpacked，得到与运行时 asar 视图等价的 node_modules 树，
;;; 入口仍是 node_modules/@deepseek-ai/dsh/lib/bin.js（由 Guix node 运行）。
;;;
;;; 上游此前的独立 CLI zip 来自第三方打包仓 dsh-tauri/deepseek-harness-pkg；
;;; 改用官方 AppImage 里的同一棵 dsh 树更贴近上游，并与
;;; deepseek-harness-desktop-bin 共用同一份 source（store 去重）——桌面版
;;; 还把它的 resources/app/dsh 软链到这里的 lib/deepseek-harness，两边
;;; 只存一份 dsh 树（见后者头注释）。
;;;
;;; 布局：整树装 lib/deepseek-harness/（上游原名，不带 -bin 记号），
;;; bin/dsh 软链到入口后由 wrap-plan 注入 store node 的 PATH 运行
;;; （prettier-bin 同款）。node_modules 里混着 win32/darwin/arm64/musl
;;; 的同名预编译（node-pty、koffi、sherpa、libreoffice-kit 的
;;; frame-forwarding 等），patchelf-plan 只列 linux-x64 路径，其余
;;; 文件留置不 patch，在 x86_64-linux 上不会被加载。sharp 的 prebuilt
;;; （sharp-*.node 与自带 libvips-cpp.so）整体跳过 patchelf：$ORIGIN 相对
;;; RUNPATH 自足，而 libvips-cpp.so 的 .init 紧贴 ELF 头（vaddr 0x25c），
;;; patchelf 移位后 DT_INIT 仍指旧址，加载即段错误（cindy-cn-bin 同款
;;; 实证）；libvips 的 NEEDED libstdc++.so.6 由运行它的 Guix node 已加载
;;; 的同 soname 提供。libreoffice-kit-linux-x64-glibc（约 244M）是
;;; @deepseek-ai/libreoffice-kit 的文档转换后端，整装。rg
;;; （@vscode/ripgrep）是 static-pie、landlock-run 是静态 ELF，都不进
;;; patchelf-plan（静态文件 --set-rpath 必炸）。
;;;
;;; 自动更新：源是官方 CDN 的带版本 URL（更新 feed
;;; dsh-desk/feeds/linux-x64/stable-linux.yml 给出），guix refresh 没有
;;; updater；由 Python 兜底的 deepseek_harness 处理器读该 feed 跟踪
;;; （见 config.json refresh_exclude）。

(define-public deepseek-harness-bin
  (package
    (name "deepseek-harness-bin")
    (version "0.4.0-rc.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/"
             "deepseek-harness-" version "-linux-x86_64.AppImage"))
       (sha256
        (base32 "0jwbckh2wrpv90vv6905rs10mb743373jamazkhcpcckldh5rg8j"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'appimage-7z
      #:install-plan
      #~'(("dsh-extracted/" "lib/deepseek-harness/"))
      #:app-dir "lib/deepseek-harness"
      #:patchelf-exclude
      #~'("lib/deepseek-harness/node_modules/sharp/")
      #:patchelf-plan
      #~(list
         (string-append "lib/deepseek-harness/node_modules/"
                        "sherpa-onnx-linux-x64")
         (string-append "lib/deepseek-harness/node_modules/"
                        "node-addon-require-builtin-linux-x64-gnu"
                        "/prebuilt")
         (string-append "lib/deepseek-harness/node_modules/"
                        "node-pty/prebuilds/linux-x64")
         (string-append "lib/deepseek-harness/node_modules/"
                        "@koromix/koffi-linux-x64/linux_x64")
         (string-append "lib/deepseek-harness/node_modules/"
                        "@deepseek-ai/node-addon-system-linux-x64"
                        "/bin/glibc")
         (string-append "lib/deepseek-harness/node_modules/"
                        "@deepseek-ai/libreoffice-kit-linux-x64-glibc"
                        "/bin"))
      #:wrap-plan
      #~'(("bin/dsh"
           ("PATH" ":" prefix
            (#$(file-append node "/bin")))))
      #:modules '((jeans build binary)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          ;; AppImage 解包后，从 resources/app.asar 抽出 dsh 子树并合并
          ;; resources/app.asar.unpacked/dsh（原生模块）。
          (add-after 'unpack 'extract-dsh
            (lambda _
              (invoke "python3" #$%asar-extract-script
                      "resources/app.asar" "dsh" "dsh-extracted")))
          ;; bin.js 软链到 bin/dsh，chmod 后由 wrap-plan 包裹。
          (add-after 'install 'link-dsh
            (lambda _
              (let ((entry (string-append
                            #$output
                            "/lib/deepseek-harness/node_modules/"
                            "@deepseek-ai/dsh/lib/bin.js"))
                    (bin (string-append #$output "/bin/dsh")))
                (chmod entry #o555)
                (mkdir-p (string-append #$output "/bin"))
                (symlink entry bin))))
          ;; 产品遥测默认关：dsh 启动器读 DSH_TELEMETRY_MODE（FEEDBACK/
          ;; PRODUCT 组合，DISABLED 两项全停；见 @deepseek-ai/dsh-base 的
          ;; cordis.patch.yml 与 dsh-client-product-analytics 的 README）。
          ;; 通用表里的 DO_NOT_TRACK/OTEL_SDK_DISABLED 这些它都不读；
          ;; `${VAR:-DISABLED}' 保留用户 export DSH_TELEMETRY_MODE=PRODUCT
          ;; 等自选值。
          (add-after 'wrap 'wrap-telemetry-mode
            (lambda _
              (substitute* (string-append #$output "/bin/dsh")
                (("^exec -a ")
                 (string-append
                  #$(telemetry-off-shell-snippet
                     #:variables '(("DSH_TELEMETRY_MODE" . "DISABLED")))
                  "exec -a "))))))))
    (native-inputs (list p7zip python))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("gcc:lib" ,gcc "lib")
              ("glibc" ,glibc)
              ("node" ,node)
              ("zlib" ,zlib)))
    (home-page "https://github.com/deepseek-ai/deepseek-harness")
    (synopsis "DeepSeek Harness CLI")
    (description
     "DeepSeek Harness (dsh) is an everything-as-a-plugin agent platform:
it runs coding agents as composable plugins inside a single daemon with
profiles, sessions and tool access.  This package installs the @command{dsh}
command-line client from the runtime bundled in the vendor's official Linux
desktop release; it keeps its state in the @file{\\$DSH_HOME} directory
shared with the desktop shell.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; DeepSeek Harness 桌面版（MIT；官方 AppImage 预编译）。
;;;
;;; 官方分发站（download.deepseek.com）的 Electron 应用（Electron 44.11.5）：
;;; AppImage 根是主程序 deepseek-harness 与 Electron 资源（resources/、
;;; locales/ 等）。resources/app.asar 里打包了完整的 dsh 运行时
;;; （@deepseek-ai/dsh-desktop-runtime，含 @deepseek-ai/dsh CLI 与
;;; dsh-desktop-host），原生模块 unpack 在 resources/app.asar.unpacked/dsh/；
;;; resources/runtime/primary-runtime/dependencies/ 还自带插件用的
;;; node 24.22.3、pnpm 11.28.5 与 Python 3.12 运行时。
;;;
;;; dsh 运行时与 deepseek-harness-bin 共用同一棵树：桌面壳在打包态把 dsh
;;; 目录写死为 app.getAppPath()/dsh（DSH_DESKTOP_DSH_DIR 只在未打包的
;;; 开发态生效），所以这里把 app.asar 解成普通 resources/app 目录
;;; （Electron 支持的布局，app.getAppPath() 随之变成 resources/app），
;;; 再把 resources/app/dsh 软链到 deepseek-harness-bin 的
;;; lib/deepseek-harness——两边不再各存一份约 537MB 的 dsh 树。
;;; resources/runtime/cli/bin/dsh 里写死的 app.asar/dsh 路径由
;;; patch-runtime-cli 阶段改写成 app/dsh。
;;;
;;; 版本取 app.asar package.json 与 runtime.json 的 0.4.0-rc.1。取源用官方
;;; 更新 feed（dsh-desk/feeds/linux-x64/stable-linux.yml）给出的带版本 URL；
;;; dsh-latest-linux-x64.AppImage 是滚动别名，不用。自动更新：非 GitHub 源，
;;; guix refresh 无 updater，由 Python 兜底的 deepseek_harness 处理器读该
;;; feed 跟踪（见 config.json refresh_exclude）。
;;;
;;; 打包要点（不进 description）：
;;; - AppImage 用 appimage-7z 静态解包（p7zip 在 native-inputs），不执行
;;;   AppRun：它的 env 注入（LD_LIBRARY_PATH/XDG_DATA_DIRS/PATH）由 electron
;;;   wrapper 与 inputs 承担，它的 userns 探测加 --no-sandbox 在 Guix 上不
;;;   需要（user namespace 可用）。
;;; - 主程序按上游原名 deepseek-harness 装 lib/deepseek-harness-desktop/，
;;;   resources/ 必须与主程序同目录（Electron 的 process.resourcesPath）。
;;; - 不装 AppImage 自带的 usr/lib（libappindicator3/libnotify/libXtst/
;;;   libXss/libgconf-2/libindicator3）：主程序不引用它们，需要的
;;;   libnotify（Electron 通知 dlopen）与 libdbusmenu（托盘 dbusmenu dlopen）
;;;   走 Guix input，其余走 gtk+ 等输入。
;;; - disable-electron-updater 删 resources/app-update.yml（electron-updater
;;;   的 generic provider 清单；上游 enabled 判断 = app.isPackaged &&
;;;   app-update.yml 存在）。
;;; - dsh 树里的原生模块由 deepseek-harness-bin 的 patchelf-plan 打上它那套
;;;   inputs（glibc/gcc:lib/zlib/node）的 RPATH，sharp 子树在那边按
;;;   $ORIGIN 自足跳过 patchelf；它们只需要基础库，桌面侧无需重打。
;;; - Electron 主程序不链 libstdc++，wrapper 仍把 gcc:lib 加进
;;;   LD_LIBRARY_PATH 兜底（libvips 等需要它）。

(define-public deepseek-harness-desktop-bin
  (package
    (name "deepseek-harness-desktop-bin")
    (version "0.4.0-rc.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/"
             "deepseek-harness-" version "-linux-x86_64.AppImage"))
       (sha256
        (base32 "0jwbckh2wrpv90vv6905rs10mb743373jamazkhcpcckldh5rg8j"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "deepseek-harness"
      #:app-dir "lib/deepseek-harness-desktop"
      #:application-directory "deepseek-harness-desktop"
      #:unpack-method 'appimage-7z
      #:install-plan
      #~'(("deepseek-harness" "lib/deepseek-harness-desktop/deepseek-harness")
          ("chrome-sandbox" "lib/deepseek-harness-desktop/chrome-sandbox")
          ("chrome_crashpad_handler"
           "lib/deepseek-harness-desktop/chrome_crashpad_handler")
          ("chrome_100_percent.pak"
           "lib/deepseek-harness-desktop/chrome_100_percent.pak")
          ("chrome_200_percent.pak"
           "lib/deepseek-harness-desktop/chrome_200_percent.pak")
          ("icudtl.dat" "lib/deepseek-harness-desktop/icudtl.dat")
          ("libffmpeg.so" "lib/deepseek-harness-desktop/libffmpeg.so")
          ("libvk_swiftshader.so"
           "lib/deepseek-harness-desktop/libvk_swiftshader.so")
          ("libvulkan.so.1" "lib/deepseek-harness-desktop/libvulkan.so.1")
          ("locales/" "lib/deepseek-harness-desktop/locales/")
          ;; resources/ 里只挑需要的：app.asar（及其 unpacked 目录）换成
          ;; extract-app-asar 抽出来的普通目录 resources/app（dsh 子树排除
          ;; 在外，由 link-dsh-runtime 软链到 deepseek-harness-bin）。
          ("resources/default_app.asar"
           "lib/deepseek-harness-desktop/resources/default_app.asar")
          ("resources/icon.png"
           "lib/deepseek-harness-desktop/resources/icon.png")
          ("resources/runtime/"
           "lib/deepseek-harness-desktop/resources/runtime/")
          ("app-extracted/"
           "lib/deepseek-harness-desktop/resources/app/")
          ("resources.pak" "lib/deepseek-harness-desktop/resources.pak")
          ("snapshot_blob.bin"
           "lib/deepseek-harness-desktop/snapshot_blob.bin")
          ("v8_context_snapshot.bin"
           "lib/deepseek-harness-desktop/v8_context_snapshot.bin")
          ("version" "lib/deepseek-harness-desktop/version")
          ("vk_swiftshader_icd.json"
           "lib/deepseek-harness-desktop/vk_swiftshader_icd.json")
          ("LICENSE.electron.txt"
           "lib/deepseek-harness-desktop/LICENSE.electron.txt")
          ("LICENSES.chromium.html"
           "lib/deepseek-harness-desktop/LICENSES.chromium.html")
          ("deepseek-harness.desktop"
           "share/applications/deepseek-harness.desktop")
          ("usr/share/icons/hicolor/" "share/icons/hicolor/"))
      ;; deepseek-harness-bin 只提供数据树（无 /lib 顶层库），不进 RPATH。
      #:rpath-exclude-inputs '("deepseek-harness-bin")
      #:desktop-files
      #~'(("share/applications/deepseek-harness.desktop"
           "bin/deepseek-harness"))
      #:modules '((guix build utils))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          ;; AppImage 解包后把 app.asar 整棵树解成普通目录，只排除 dsh/
          ;; （dsh 运行时由 deepseek-harness-bin 提供，见 link-dsh-runtime）。
          (add-after 'unpack 'extract-app-asar
            (lambda _
              (invoke "python3" #$%asar-extract-script
                      "resources/app.asar" "." "app-extracted"
                      "--exclude" "dsh")))
          ;; 上游只给一张 1024x1024 的图标放进 hicolor/1024x1024/apps，而
          ;; hicolor 的 index.theme（Directories）最大只登记到 512x512@2，
          ;; GTK 图标主题按 index.theme 枚举目录 → Icon=deepseek-harness
          ;; 查不到（回落 image-missing）。用 convert 从 1024 源图缩出标准
          ;; 尺寸目录的副本。
          (add-after 'install 'install-icon-sizes
            (lambda _
              (let ((src (string-append
                          #$output
                          "/share/icons/hicolor/1024x1024/apps/"
                          "deepseek-harness.png")))
                (for-each
                 (lambda (size)
                   (let ((dir (string-append #$output
                                             "/share/icons/hicolor/"
                                             size "/apps")))
                     (mkdir-p dir)
                     (invoke "convert" src "-resize" size
                             (string-append dir "/deepseek-harness.png"))))
                 '("512x512" "256x256" "128x128"
                   "64x64" "48x48" "32x32")))))
          ;; resources/runtime/cli/bin/dsh 的脚本写死 app.asar/dsh/...，
          ;; app.asar 解成目录后路径要跟着改。
          (add-after 'install 'patch-runtime-cli
            (lambda _
              (substitute* (string-append
                            #$output
                            "/lib/deepseek-harness-desktop/resources/"
                            "runtime/cli/bin/dsh")
                (("app\\.asar/dsh/") "app/dsh/"))))
          (add-after 'patchelf 'install-bin
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (dsh-bin (assoc-ref inputs "deepseek-harness-bin")))
                (mkdir-p bin)
                (symlink (string-append out
                                        "/lib/deepseek-harness-desktop/"
                                        "deepseek-harness")
                         (string-append bin "/deepseek-harness"))
                ;; 桌面壳在打包态写死 app.getAppPath()/dsh，且
                ;; app.getAppPath() 现在是 resources/app 目录——dsh 软链到
                ;; CLI 包解出的同一棵 dsh 树（含 asar.unpacked 的原生模块）。
                (symlink (string-append dsh-bin "/lib/deepseek-harness")
                         (string-append out
                                        "/lib/deepseek-harness-desktop/"
                                        "resources/app/dsh")))))
          ;; Electron 主程序不链 libstdc++，而 dsh 树里跳过 patchelf 的
          ;; sharp/libvips-cpp 需要它；wrapper 的 LD_LIBRARY_PATH 追加
          ;; gcc:lib 兜底。同时注入产品遥测默认关：dsh 启动器读
          ;; DSH_TELEMETRY_MODE（DISABLED 停掉 FEEDBACK 与 PRODUCT 两项；
          ;; 通用表里的 DO_NOT_TRACK/OTEL_SDK_DISABLED 它不读），
          ;; `${VAR:-DISABLED}' 保留用户自选值。
          (add-after 'wrap-electron 'wrap-extra-env
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((wrapper (string-append #$output
                                            "/bin/deepseek-harness"))
                    (gcc-lib (string-append (assoc-ref inputs "gcc:lib")
                                            "/lib")))
                (substitute* wrapper
                  (("^exec -a ")
                   (string-append
                    #$(telemetry-off-shell-snippet
                       #:variables '(("DSH_TELEMETRY_MODE" . "DISABLED")))
                    "export LD_LIBRARY_PATH=\""
                    gcc-lib
                    "${LD_LIBRARY_PATH:+:}$LD_LIBRARY_PATH\"\n"
                    "exec -a ")))))))))
    (native-inputs (list imagemagick p7zip python))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("nss-certs" ,nss-certs)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("glibc" ,glibc)
              ;; 共用的 dsh 运行时树（resources/app/dsh 软链到这里）。
              ("deepseek-harness-bin" ,deepseek-harness-bin)
              ("glib" ,glib)
              ("gtk+" ,gtk+)
              ;; Electron 通知后端 dlopen libnotify.so.4；Linux 托盘
              ;; （StatusIconLinuxDbus）dlopen libdbusmenu-glib.so.4。
              ("libdbusmenu" ,libdbusmenu)
              ("libnotify" ,libnotify)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nss" ,nss)
              ("openssl" ,openssl)
              ("vulkan-loader" ,vulkan-loader)
              ("wayland" ,wayland)))
    (home-page "https://github.com/deepseek-ai/deepseek-harness")
    (synopsis "Desktop application for DeepSeek Harness")
    (description
     "DeepSeek Harness Desktop is an Electron shell for the DeepSeek Harness
agent platform: it bundles the @command{dsh} runtime and manages profiles,
sessions and credentials in the @file{\\$DSH_HOME} directory shared with the
command-line client.  This package installs the vendor's official prebuilt
Linux release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; bot-glance --- 极轻量双进程原生 Wayland 桌面伴侣（零 GTK 常驻守护进程
;;; + 按需 GTK4 前端），支持 Alma 与 DeepSeek Harness
;;; （ShineBreaker/monorepo 的 apps/agents/bot-glance，Rust）。0.1.0
;;; 起许可证为 MIT + NO CLAUDE（LicenseRef-MITNC-1.0，source-available，
;;; 非 OSI 开源）。
;;;
;;; 源码包留存四准则核对（2026-12-27，0.1.0）：本人项目（ShineBreaker/*），
;;; 符合第 2 条「自属/自 fork」；本通道从源码构建，故不加 -bin。
;;;
;;; 打包要点（不进 description）：
;;; - 取源是 Release 附带的源码包 bot-glance-<版本>.tar.gz（发版 workflow 用
;;;   git archive 切出项目目录，归档根即项目根，并把共享的 dsh-i18n 放进
;;;   vendor/dsh-i18n），不克隆整个 monorepo；版本跟踪由 Python updater 按
;;;   release-tag-prefix 属性认领 bot-glance-v* 这条发版线（config.json 的
;;;   always_update 名单）。
;;; - Cargo Workspace 根是虚拟清单，双进程二进制分别在成员包
;;;   crates/bot-glance（零 GTK Wayland 守护进程）与 crates/bot-glance-ui
;;;   （按需 GTK4 前端），两者都必须用 #:cargo-install-paths 显式指定。
;;; - 260 个 crate 依赖由 guix import crate --lockfile 导入 rust-crates.scm，
;;;   经 merge_crate_inputs.py 合并为 bot-glance 的 input 列表。
;;; - 系统库：libvpx（守护进程单线程直解 VP9-alpha）、Cairo/Pango/GLib、
;;;   GTK4、gtk4-layer-shell、Wayland、librsvg/gdk-pixbuf loader cache、
;;;   libtiff 与 xz；不再需要 WebKitGTK、GStreamer、oniguruma 或 zstd。
;;; - glib-or-gtk-build-system 的 wrap 阶段补 XDG_DATA_DIRS / GTK_PATH /
;;;   GIO_EXTRA_MODULES；daemon wrapper 写入 BOT_GLANCE_UI_BIN 指向同包的
;;;   bot-glance-ui，ui wrapper 固定 Cairo 渲染并关闭 GL/Vulkan。
;;; - 无应用内更新器（更新由 channel 管理）；Alma 桥接插件与 DSH 插件都是
;;;   纯 JS/TS，构建期不跑 Node，原样装到 share/bot-glance/{alma,dsh}-plugin。
(define-public bot-glance
  (package
    (name "bot-glance")
    (version "1.0.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "bot-glance-v" version "/bot-glance-" version ".tar.gz"))
       (sha256
        (base32 "15ar99isldznys8y3ijgahqyg546l07gmqfbw39amma7nkkqfqpq"))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      #:tests? #f
      #:rust rust
      #:cargo-build-flags ''("--release")
      ;; 双进程：零 GTK 常驻守护进程 + 按需 GTK4 前端，两个成员包都要安装。
      #:cargo-install-paths ''("crates/bot-glance" "crates/bot-glance-ui")
      ;; cargo-build-system 默认只导入自己的构建模块；自定义 #:modules 用到的
      ;; glib-or-gtk-build-system 必须显式列进 imported-modules，否则构建器找不到它。
      #:imported-modules (append %cargo-build-system-modules
                                 (source-module-closure
                                  '((guix build glib-or-gtk-build-system))))
      #:modules '((guix build cargo-build-system)
                  ((guix build glib-or-gtk-build-system) #:prefix glib-or-gtk:)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-desktop-file
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (desktop
                      (string-append out "/share/applications"
                                     "/bot-glance.desktop")))
                (mkdir-p (dirname desktop))
                (copy-file "assets/bot-glance.desktop" desktop)
                (substitute* desktop
                  (("@out@") out)))))
          (add-after 'install 'install-icons
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (svg (string-append out "/share/icons/hicolor"
                                         "/scalable/apps/bot-glance.svg"))
                     (png (string-append out "/share/icons/hicolor"
                                         "/512x512/apps/bot-glance.png")))
                (mkdir-p (dirname svg))
                (mkdir-p (dirname png))
                (copy-file "assets/bot-glance.svg" svg)
                (copy-file "assets/bot-glance.png" png))))
          ;; Alma 与 DSH 插件均为纯 JS/TS 文件，不需要构建期 Node。
          (add-after 'install 'install-bot-glance-alma-plugin
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (plugin (string-append out "/share/bot-glance/alma-plugin")))
                (mkdir-p plugin)
                (for-each (lambda (file)
                            (copy-file (string-append
                                        "plugins/bot-glance-alma-plugin/" file)
                                       (string-append plugin "/" file)))
                          '("manifest.json" "main.ts" "LICENSE"))
                (copy-file "plugins/shared/bot-glance-driver-client.mjs"
                           (string-append plugin "/driver-client.mjs")))))
          (add-after 'install-bot-glance-alma-plugin 'install-bot-glance-dsh-plugin
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (plugin (string-append out "/share/bot-glance/dsh-plugin")))
                (mkdir-p (string-append plugin "/lib"))
                (for-each (lambda (file)
                            (copy-file (string-append
                                        "plugins/bot-glance-dsh-plugin/" file)
                                       (string-append plugin "/" file)))
                          '("package.json" "cordis.patch.yml" "LICENSE"))
                (for-each (lambda (file)
                            (copy-file (string-append
                                        "plugins/bot-glance-dsh-plugin/lib/" file)
                                       (string-append plugin "/lib/" file)))
                          '("index.js" "client.js" "client.dsbot.js"))
                (copy-file "plugins/shared/bot-glance-driver-client.mjs"
                           (string-append plugin "/lib/driver-client.mjs")))))
          (add-after 'install 'glib-or-gtk-compile-schemas
            (assoc-ref glib-or-gtk:%standard-phases 'glib-or-gtk-compile-schemas))
          (add-after 'install 'glib-or-gtk-wrap
            (assoc-ref glib-or-gtk:%standard-phases 'glib-or-gtk-wrap))
          ;; cargo-build-system 不会自动跑 glib-or-gtk-wrap；它收集 XDG_DATA_DIRS / GTK_PATH /
          ;; GIO_EXTRA_MODULES，这里补齐 locale 与 gdk-pixbuf loader 路径，并把两个
          ;; 二进制互相绑定、给按需 UI 进程固定无 GL/Vulkan 的 Cairo 渲染环境。
          (add-after 'glib-or-gtk-wrap 'wrap-bot-glance-binaries
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (daemon (string-append out "/bin/bot-glance"))
                     (ui (string-append out "/bin/bot-glance-ui")))
                (wrap-program daemon
                  `("GUIX_LOCPATH" ":" =
                    (,(string-append #$glibc-utf8-locales "/lib/locale")))
                  `("BOT_GLANCE_UI_BIN" = (,ui)))
                (wrap-program ui
                  `("GUIX_LOCPATH" ":" =
                    (,(string-append #$glibc-utf8-locales "/lib/locale")))
                  `("GDK_DISABLE" = ("gl,vulkan"))
                  `("GSK_RENDERER" = ("cairo"))
                  `("MALLOC_ARENA_MAX" = ("2"))
                  `("GUIX_GDK_PIXBUF_MODULE_FILES" ":" prefix
                    (,(string-append #$gdk-pixbuf
                                     "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache")
                     ,(string-append #$librsvg
                                     "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"))))))))))
    (native-inputs (list pkg-config wayland-protocols))
    (inputs
     (append (cargo-inputs 'bot-glance
                           #:module '(jeans packages rust-crates))
             (list libvpx
                   cairo
                   pango
                   glib
                   gtk
                   gtk4-layer-shell
                   wayland
                   librsvg
                   gdk-pixbuf
                   libtiff
                   xz
                   bash-minimal
                   glibc-utf8-locales)))
    (properties '((release-tag-prefix . "^bot-glance-v")))
    (home-page
     (string-append "https://github.com/ShineBreaker/monorepo/tree/main/"
                    "apps/agents/bot-glance"))
    (synopsis "Ultra-lightweight dual-process Wayland desktop companion for Alma and DSH")
    (description
     "bot-glance splits its desktop companion into a zero-GTK, zero-GStreamer
resident Wayland daemon (native wl_shm + Cairo + single-threaded libvpx
VP9-alpha pet/badge + tray) and an on-demand GTK4 UI process for settings,
quick prompt, big bang and toasts.")
    (license mitnc-1.0)
    (supported-systems '("x86_64-linux"))))

;;; dsh-glance --- DeepSeek Harness Web 前端外壳（ShineBreaker/monorepo 的
;;; apps/agents/dsh-glance，Rust）。2.0.0 起以独立大版本区分旧 1.x dsh-glance
;;; 系列；许可证 MIT + NO CLAUDE（LicenseRef-MITNC-1.0）。
;;;
;;; 打包要点（不进 description）：
;;; - 取源是 Release 附带的源码包 dsh-glance-<版本>.tar.gz；版本跟踪由 Python
;;;   updater 按 release-tag-prefix 属性认领 dsh-glance-v* 这条发版线
;;;   （config.json 的 always_update 名单）。
;;; - 224 个 crate 依赖由 guix import crate --lockfile 导入 rust-crates.scm，
;;;   经 merge_crate_inputs.py 合并为 dsh-glance 的 input 列表。
;;; - 系统库：gtk4、webkitgtk 6.0、wayland、gstreamer（WebKit 媒体管线）、
;;;   glib-networking（WebKit TLS 走 GIO 模块）、librsvg/gdk-pixbuf loader cache。
;;; - 外观插件是纯 JS，构建期不跑 Node，装到 share/dsh-glance/plugin。
(define-public dsh-glance
  (package
    (name "dsh-glance")
    (version "2.0.5")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "dsh-glance-v" version "/dsh-glance-" version ".tar.gz"))
       (sha256
        (base32 "075y9gmxlg6pxpzl4fj1rk7wckfk0sjcdgg93p7l123xn6pzgkcq"))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      #:tests? #f
      #:rust rust
      #:cargo-build-flags ''("--release")
      #:imported-modules (append %cargo-build-system-modules
                                 (source-module-closure
                                  '((guix build glib-or-gtk-build-system))))
      #:modules '((guix build cargo-build-system)
                  ((guix build glib-or-gtk-build-system) #:prefix glib-or-gtk:)
                  (guix build utils))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-desktop-file
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (desktop
                      (string-append out "/share/applications"
                                     "/dsh-glance.desktop")))
                (mkdir-p (dirname desktop))
                (copy-file "assets/dsh-glance.desktop" desktop)
                (substitute* desktop
                  (("@out@") out)))))
          (add-after 'install-desktop-file 'install-icons
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (svg (string-append out "/share/icons/hicolor"
                                         "/scalable/apps/dsh-glance.svg"))
                     (png (string-append out "/share/icons/hicolor"
                                         "/512x512/apps/dsh-glance.png")))
                (mkdir-p (dirname svg))
                (mkdir-p (dirname png))
                (copy-file "assets/dsh-glance.svg" svg)
                (copy-file "assets/dsh-glance.png" png))))
          (add-after 'install 'install-dsh-glance-plugin
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (plugin (string-append out "/share/dsh-glance/plugin")))
                (mkdir-p (string-append plugin "/lib"))
                (for-each (lambda (file)
                            (copy-file (string-append
                                        "plugins/dsh-glance-plugin/" file)
                                       (string-append plugin "/" file)))
                          '("cordis.patch.yml" "package.json" "LICENSE"))
                (copy-recursively "plugins/dsh-glance-plugin/lib"
                                  (string-append plugin "/lib")))))
          (add-after 'install 'glib-or-gtk-compile-schemas
            (assoc-ref glib-or-gtk:%standard-phases 'glib-or-gtk-compile-schemas))
          (add-after 'install 'glib-or-gtk-wrap
            (assoc-ref glib-or-gtk:%standard-phases 'glib-or-gtk-wrap))
          (add-after 'glib-or-gtk-wrap 'wrap-dsh-glance
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let ((bin (string-append (assoc-ref outputs "out")
                                        "/bin/dsh-glance")))
                (wrap-program bin
                  `("GUIX_LOCPATH" ":" =
                    (,(string-append #$glibc-utf8-locales "/lib/locale")))
                  `("GUIX_GDK_PIXBUF_MODULE_FILES" ":" prefix
                    (,(string-append #$gdk-pixbuf
                                     "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache")
                     ,(string-append #$librsvg
                                     "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache")))
                  `("GST_PLUGIN_SYSTEM_PATH" ":" prefix
                    (,(string-append #$gstreamer "/lib/gstreamer-1.0")
                     ,(string-append #$gst-plugins-base "/lib/gstreamer-1.0")
                     ,(string-append #$gst-plugins-good "/lib/gstreamer-1.0")
                     ,(string-append #$gst-plugins-bad "/lib/gstreamer-1.0"))))))))))
    (native-inputs (list pkg-config wayland-protocols))
    (inputs
     (append (cargo-inputs 'dsh-glance
                           #:module '(jeans packages rust-crates))
             (list gtk
                   webkitgtk
                   wayland
                   librsvg
                   glib-networking
                   gdk-pixbuf
                   gstreamer
                   gst-plugins-base
                   gst-plugins-good
                   gst-plugins-bad
                   bash-minimal
                   glibc-utf8-locales)))
    (properties '((release-tag-prefix . "^dsh-glance-v")))
    (home-page
     (string-append "https://github.com/ShineBreaker/monorepo/tree/main/"
                    "apps/agents/dsh-glance"))
    (synopsis "Native GTK4 WebKit shell for the DeepSeek Harness web frontend")
    (description
     "dsh-glance is a standalone native GTK4 and WebKit6 shell for a local
DeepSeek Harness web frontend.  It handles dsh:// deep links, ships the DSH
appearance plugin, and keeps its own ~/.config/dsh-glance configuration namespace.")
    (license mitnc-1.0)
    (supported-systems '("x86_64-linux"))))

;;; dsh-tui --- DeepSeek Harness Workspace 与 DS-Bot 的纯终端客户端
;;; （ShineBreaker/monorepo 的 apps/agents/dsh-tui，Rust）。0.1.0 起许可证为
;;; MIT + NO CLAUDE（LicenseRef-MITNC-1.0，source-available，非 OSI 开源）。
;;;
;;; 源码包留存四准则核对（2026-12-27，0.1.0）：本人项目（ShineBreaker/*），
;;; 符合第 2 条「自属/自 fork」；本通道从源码构建，故不加 -bin。
;;;
;;; 打包要点（不进 description）：
;;; - 取源是 Release 附带的源码包 dsh-tui-<版本>.tar.gz；版本跟踪由 Python
;;;   updater 按 release-tag-prefix 属性认领 dsh-tui-v* 这条发版线
;;;   （config.json 的 always_update 名单）。
;;; - 独立单 Cargo 包，零 GTK/WebKit/GStreamer/Wayland 依赖；356 个 crate
;;;   依赖由 guix import crate --lockfile 导入 rust-crates.scm，经
;;;   merge_crate_inputs.py 合并为 dsh-tui 的 input 列表。
;;; - 系统库：oniguruma（syntect 的 onig 后端）；pkg-config 供 onig_sys 探测，
;;;   其 .pc 目录写进 PKG_CONFIG_PATH。

(define-public dsh-tui
  (package
    (name "dsh-tui")
    (version "0.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "dsh-tui-v" version "/dsh-tui-" version ".tar.gz"))
       (sha256
        (base32 "07lsifjbbrc1pqmfqyvk2zph9hq1aq4k5ykf6x006jydn6rl2b0i"))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      #:tests? #f
      #:rust rust
      #:cargo-build-flags ''("--release")
      #:phases
      #~(modify-phases %standard-phases
          ;; guix 的 cargo-build-system 总是设置 RUSTONIG_SYSTEM_LIBONIG=1，onig_sys
          ;; 会经 pkg-config 查找系统 oniguruma；必须让 oniguruma.pc 出现在
          ;; PKG_CONFIG_PATH 中，否则构建在 build.rs 阶段失败。
          (add-before 'configure 'set-oniguruma-pkg-config-path
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((pkgconfig (string-append (assoc-ref inputs "oniguruma")
                                              "/lib/pkgconfig")))
                (setenv "PKG_CONFIG_PATH"
                        (string-append pkgconfig ":"
                                       (or (getenv "PKG_CONFIG_PATH") "")))))))))
    (inputs
     (append (cargo-inputs 'dsh-tui
                           #:module '(jeans packages rust-crates))
             (list oniguruma)))
    (native-inputs (list pkg-config))
    (properties '((release-tag-prefix . "^dsh-tui-v")))
    (home-page
     (string-append "https://github.com/ShineBreaker/monorepo/tree/main/"
                    "apps/agents/dsh-tui"))
    (synopsis "Terminal client for DeepSeek Harness Workspace and DS-Bot")
    (description
     "dsh-tui is a self-contained terminal client for a local DeepSeek Harness
web workspace and the DS-Bot local API.  It renders an opencode-style terminal
interface and has no GTK, WebKit, GStreamer, or Wayland dependencies.")
    (license mitnc-1.0)))

;;; Eta Host：Eta 的常驻宿主（MIT，0xfe-project/eta）。桌面端与移动端都只是
;;; 客户端。agent loop、会话、插件与代码工作区都在宿主里跑，宿主对外
;;; 提供 Web UI（默认 http://127.0.0.1:8787）与客户端协议，可以装在笔记本、
;;; 服务器或容器里，多台设备连同一个宿主。
;;;
;;; 这是仓库的另一条发布线：`v*` 稳定 tag（asset eta-host-linux-x64，文件名不带
;;; 版本号，SHA256SUMS 与 eta-host.json 同发），与桌面线 `desktop-v*` 完全独立，
;;; GitHub 的 Latest 指针指的始终是这条。tag 是普通 v<version>、资产名以
;;; upstream-name 开头，本来最适合交给 guix refresh，但实测它报「would be
;;; upgraded from 0.4.0 to 0.5.0-rc.15」：该 repo 最近 30 条 release 全是
;;; pre-release（桌面线 rc 一天数发），guix github updater 过滤 pre-release 后
;;; 列表为空，于是回退成 keep everything（2026-11-28 实测）。CI 的 refresh 守卫
;;; （G2：正式版被推到 pre-release）会在写盘前拦下这条，实际更新由 Python
;;; updater 接管（config.json 的 tag_prefix "v" 走列表扫描并跳过 pre-release；
;;; /releases/latest 本身也恒指宿主稳定线）。
;;;
;;; 单文件是 `bun build --compile` 产物（readelf -S 有 .bun 段）。实测
;;; patchelf --set-interpreter/--set-rpath 之后启动即 SIGSEGV（`--version` 都过
;;; 不去），未打补丁的同一文件在 nix-ld 下正常输出
;;; {"version":"0.4.0","commit":...,"minDesktop":"0.1.0"}。故原样装进 bin/、不
;;; patch 不 wrap，运行依赖系统级 nix-ld-service-type；它只 NEED
;;; libc/ld-linux/libpthread/libdl/libm，服务默认库表已覆盖。
;;;
;;; 首次运行会在 ~/.eta/ 建库（eta.sqlite、secret.key、running-host.json、
;;; agents/、artifacts/、unpacked/ 等）；没有 systemd 的系统按上游 INSTALL.md
;;; 的「Quick trial」直接跑二进制，或交给 home shepherd 管理。
(define-public eta-host-bin
  (package
    (name "eta-host-bin")
    (version "0.6.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/0xfe-project/eta/releases/download/"
             "v" version "/eta-host-linux-x64"))
       (sha256
        (base32 "0fqyzq8bw11q76r5vnyagz4nq3k6awpl4mgjc3dwcn4n280c2imx"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'file
      #:install-plan #~'(("eta-host-linux-x64" "bin/eta-host"))
      ;; bun --compile 自定位单文件：不碰 ELF，走系统 nix-ld。
      #:patchelf? #f
      #:wrap? #f))
    (properties `((upstream-name . "eta-host")))
    (home-page "https://eta.0xfe.tech")
    (synopsis "Always-on host for the Eta multi-agent workspace")
    (description
     "Eta Host is the server side of Eta: it runs the agent loop, keeps
sessions and plugins, and serves the Eta Web UI on
@code{http://127.0.0.1:8787} for desktop, mobile and browser clients.  This
package installs the prebuilt @code{linux-x64} release and needs the
@code{nix-ld} system service to run.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Eta Desktop：Eta 的原生桌面客户端。Eta 本体（MIT，0xfe-project/eta）是
;;; 多 agent 工作台——Claude Code、Codex、Antigravity、OpenCode、Pi、任意 ACP
;;; agent 与 Eta 自带 runtime 共用一间群聊，底下是 git worktree 任务板、依赖
;;; 计划、自主 Captain 和远程 worker 机器。客户端用 longbridge/nsh（Native
;;; Shell：Rust + GTK4 + WebKitGTK 6.0）打包，不是 Electron，也不是 Tauri。
;;;
;;; 同一仓库并发两条发布线（README「Install」与 release-desktop.yml 都写明）：
;;; 宿主线 `v*`（eta-host-linux-x64，稳定版，GitHub 的 Latest 指针始终指向
;;; 它）与桌面线 `desktop-v*`（一律标 pre-release——正是为了不抢 Latest）。
;;; 本包只取桌面线。带 -bin 是因为分发上游预编译产物：源码是 bun + nsh 的
;;; monorepo，构建要先有 nsh 工具链，不在 Guix 里重建。
;;;
;;; 资产有两个同内容的名字：eta-desktop-linux-x64.tar.gz 与
;;; Eta-<version>-linux-x86_64.tar.gz（解包树相同）。这里取不带版本号的那个：
;;; Python 兜底 updater 按包定义里显式的 "desktop-v" 段 + version 变量重建
;;; URL，资产名里再嵌一遍版本号只是多一处要同步的地方。guix refresh 用不了
;;; 这条线：github updater 的 URL 形状匹配只认 /download/(v)?<version>/…，
;;; 而这里的 tag 是 desktop-v<version>（同 bun-bin 的 download/bun-v 盲区），
;;; 实测报 no updater，故由 Python updater + config.json 的
;;; check_pre_release 接管（整条桌面线都是 pre-release）。
;;;
;;; 布局是 nsh 的 app 目录，不能打散：
;;;   Eta/Eta                     nsh shell 本体（Rust，链 GTK4 + WebKitGTK 6.0）
;;;   Eta/nsh/bundle.nshc         编译好的前端 bundle
;;;   Eta/nsh/{app,capabilities}.json、nsh/assets/
;;;   Eta/nsh/eta-bootstrap       宿主安装器（bun --compile 单文件，见下）
;;; shell 按自身可执行文件所在目录找 nsh/，所以整棵树原样装进
;;; lib/dev.eta.client/。这正是上游 Flatpak 的布局（/app/lib/dev.eta.client/，
;;; release-desktop.yml 里逐项断言），bin/Eta 则只是下面的启动脚本。
;;;
;;; 两个 ELF 分两种待遇：
;;; - Eta 是普通动态 ELF，走 #:patchelf-plan。0.1.0 的 NEEDED（rc.22 实测同一
;;;   集合；升级时用 `patchelf --print-needed` 重查，WebKitGTK 会增减条目）：libharfbuzz、
;;;   libfontconfig、libpango{ft2,cairo}、libgobject/glib、libcairo、
;;;   libwebkitgtk-6.0、libgtk-4、libgraphene、libsoup-3.0、libgio、
;;;   libjavascriptcoregtk-6.0，加 libgcc_s/libm/libc。
;;; - nsh/eta-bootstrap 是 bun --compile 自定位单文件：patchelf 0.18 在它上面
;;;   直接 abort（`patchelf.cc:529 shiftFile: Assertion 'splitIndex == -1'
;;;   failed`），改 ELF 布局也会破坏它按 /proc/self/exe 找尾部载荷的假设
;;;   （conventions-prebuilt.md「自定位二进制」）。故原样安装、不 patch；
;;;   它只 NEED libc/ld/pthread/dl/m，运行时走系统级
;;;   nix-ld-service-type（服务默认库表已覆盖这几个）。
;;;
;;; 宿主不靠 app 现场下载：eta-host-bin 是本包的 input，启动脚本把它的 bin/
;;; 前置进 PATH。nsh 的宿主解析顺序是
;;;   $XDG_DATA_HOME/eta/host/eta-host -> ~/.eta/desktop/host/eta-host ->
;;;   PATH 上的 eta-host -> 都没有才从 GitHub 下 398 MB（scripts/nsh-host-bootstrap.ts）。
;;; 走下载那条路还要过 minDesktop 门：桌面线在 rc 阶段整体是 pre-release，semver
;;; 排序小于 0.1.0，而每个宿主 release 的 eta-host.json 都写 minDesktop 0.1.0，
;;; 所以 rc 客户端实测直接报
;;;   "has no host release this app 0.1.0-rc.20 can run: 0.4.0 needs the app 0.1.0"。
;;; 0.1.0 正式版发布后这道门自然放行，但 PATH 命中的宿主本来就不经过它。
;;; PATH 命中的宿主不经过那道过滤（gate 只在 downloadHost 里），所以
;;; 「Run on this computer」用我们打的宿主，既不用联网下 398 MB，也不会被那条
;;; 版本门挡住。宿主本身同样是 bun --compile 产物，同样需要 nix-ld。
;;;
;;; nsh 启动时会给 `eta://` 写自己的菜单项
;;; （$XDG_DATA_HOME/applications/dev.eta.client.desktop，X-NSH-Generated=true）：
;;; Exec 取 current_exe —— 也就是 lib/dev.eta.client/Eta 这个真实二进制，而不是
;;; 本包的 bin/Eta 启动脚本；Icon 取 <exe 目录>/<app-id>.png。后者本包装好了，
;;; 前者意味着从菜单/坞启动时拿不到 wrapper 注入的 PATH，nsh 的 host-bootstrap
;;; 找不到 eta-host 就会去下载 398 MB（实测写
;;; ~/.eta/desktop/host/eta-host.<pid>.download）。所以 bin/Eta 在 exec 之前先做
;;; 一次幂等维护：把宿主链到上游「已安装宿主」的位置
;;; $XDG_DATA_HOME/eta/host/eta-host —— 那是 host-bootstrap 候选链的第一项，此
;;; 后任何启动方式（包括 nsh 自己注册的菜单项）都直接用仓库版本，不联网。目标
;;; 优先取进来时 PATH 里的 eta-host（用户 profile 里装的会随 reconfigure 更新，
;;; 软链因此跨升级不悬空），否则用本包捆绑的那份；用户自己装的宿主是真实文件，
;;; 不动。剩下的边角只有「第一次打开就绕过了启动脚本」（例如手动跑
;;; lib/dev.eta.client/Eta）：那一次仍会走下载，之后再经启动脚本即回正。
;;;
;;; nsh 自带的 in-app updater（nsh/assets/nsh-updater.json）在 install 阶段删
;;; 掉：它下载整包 tar.gz 后替换 app 目录，而 store 只读，留下只会让设置页
;;; 显示一个永远失败的更新按钮。版本由 channel 管理（同 Electron 包删
;;; electron-updater 清单的处理）。
;;;
;;; 运行时环境（缺了是"能开窗但功能静默降级"）：XDG_DATA_DIRS 必须按 prefix
;;; 语义带上 gtk/webkitgtk 的 share（GTK4 的 gschemas、WebKitGTK 的 inspector
;;; 资源），GIO_EXTRA_MODULES 要含 glib-networking 的 gio 模块（libsoup 的
;;; TLS 走 GIO 模块，NEEDED 里看不到），gdk-pixbuf 通过
;;; GUIX_GDK_PIXBUF_MODULE_FILES 补 loader cache（不要设单数
;;; GDK_PIXBUF_MODULE_FILE）。FONTCONFIG_FILE 只在会话没给值时兜底。
;;;
;;; 许可证证据：仓库根 LICENSE 为 MIT（GitHub API 亦报 MIT）。发布证据：
;;; tag 形如 desktop-v<version>（rc 阶段一律 pre-release，0.1.0 起转正），资产
;;; eta-desktop-linux-x64.tar.gz（84 MiB）。
(define-public eta-desktop-bin
  (package
    (name "eta-desktop-bin")
    (version "0.6.4-rc.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/0xfe-project/eta/releases/download/"
             "desktop-v" version "/eta-desktop-linux-x64.tar.gz"))
       (sha256
        (base32 "0s8badxvc0sxkjcfzdss0sbsl7fr7dqhqkkp5fh613ygk45chgcb"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'tar
      #:app-dir "dev.eta.client"
      #:install-plan
      ;; gnu unpack 会剥掉唯一的顶层目录（Eta/），所以这里的路径相对解包根目录。
      #~'(;; 上游布局：shell 与 nsh/ 必须相邻（shell 按自身 exe 位置找 nsh/）。
          ("Eta" "lib/dev.eta.client/Eta")
          ("nsh/" "lib/dev.eta.client/nsh/")
          ;; nsh 给 eta:// 自己注册菜单项时，图标取 <exe 目录>/<app-id>.png
          ;; （nsh-platform-linux/src/links.rs），所以图标也要放在 shell 旁边，
          ;; 否则它写出的菜单项没有 Icon=（坞/任务栏显示空白）。
          ("dev.eta.client.png" "lib/dev.eta.client/dev.eta.client.png")
          ("dev.eta.client.desktop"
           "share/applications/dev.eta.client.desktop")
          ("dev.eta.client.metainfo.xml"
           "share/metainfo/dev.eta.client.metainfo.xml")
          ("dev.eta.client.png"
           "share/icons/hicolor/256x256/apps/dev.eta.client.png"))
      ;; 只打 shell 本体；nsh/eta-bootstrap 保持原样（见包前注释）。
      #:patchelf-plan #~'("lib/dev.eta.client/Eta")
      ;; bin/Eta 是手写启动脚本，不能再让 wrap-program 把它改名成 .Eta-real。
      #:wrap? #f
      #:desktop-files
      #~'(("share/applications/dev.eta.client.desktop" "bin/Eta"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (app (string-append out "/lib/dev.eta.client"))
                     (sh (assoc-ref inputs "bash-minimal"))
                     (eta-host (assoc-ref inputs "eta-host-bin"))
                     (gtk (assoc-ref inputs "gtk"))
                     (webkitgtk (assoc-ref inputs "webkitgtk"))
                     (glib (assoc-ref inputs "glib"))
                     (glib-networking (assoc-ref inputs "glib-networking"))
                     (gdk-pixbuf (assoc-ref inputs "gdk-pixbuf"))
                     ;; 两串多目录的值先在宿主侧拼好，免得脚本源码行超长。
                     (pixbuf-cache
                      (string-append
                       gdk-pixbuf
                       "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"))
                     (typelib-path
                      (string-append glib "/lib/girepository-1.0:"
                                     gtk "/lib/girepository-1.0:"
                                     webkitgtk "/lib/girepository-1.0"))
                     (fontconfig (assoc-ref inputs "fontconfig-minimal"))
                     ;; 基础工具用绝对路径：裸会话的 PATH 可能没有 coreutils
                     ;; （实测 PATH=/usr/bin:/bin 时 mkdir 直接不存在）。
                     (coreutils (assoc-ref inputs "coreutils-minimal"))
                     (bin-mkdir (string-append coreutils "/bin/mkdir"))
                     (bin-rm (string-append coreutils "/bin/rm"))
                     (bin-ln (string-append coreutils "/bin/ln"))
                     (bin-readlink (string-append coreutils "/bin/readlink")))
                ;; nsh 的 in-app updater 换不了只读 store 里的 app 目录。
                (delete-file (string-append app "/nsh/assets/nsh-updater.json"))
                (mkdir-p (string-append out "/bin"))
                ;; 整段脚本在宿主侧拼好再落盘：单条 format 串里塞不下这些
                ;; 变量名（会被 formatting checker 判行过长），也容易把
                ;; export 写到 exec 之后去。
                (let ((launcher
                       (string-append
                        "#!" sh "/bin/sh\n"
                        "# The nsh shell finds its nsh/ directory next to its own\n"
                        "# executable, so exec the real binary by its store path\n"
                        "# instead of letting wrap-program rename it.\n"
                        "# eta-host sits ahead of PATH: nsh looks its host up on\n"
                        "# PATH before it downloads one, so choosing this computer\n"
                        "# uses the packaged host instead of fetching 398 MB.\n"
                        ;; 目标优先取“进来时 PATH 里的 eta-host”（用户 profile 里
                        ;; 装的会随 reconfigure 更新，软链因此跨升级不悬空），否则
                        ;; 用本包捆绑的那份。
                        "host=" eta-host "/bin/eta-host\n"
                        "oldifs=$IFS; IFS=:\n"
                        "for d in ${PATH:-}; do\n"
                        "  if [ -n \"$d\" ] && [ -x \"$d/eta-host\" ]; then\n"
                        "    host=\"$d/eta-host\"; break\n"
                        "  fi\n"
                        "done\n"
                        "IFS=$oldifs\n"
                        "export PATH=\"" eta-host "/bin${PATH:+:$PATH}\"\n"
                        "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                        fontconfig "/etc/fonts/fonts.conf}\"\n"
                        "export XDG_DATA_DIRS=\"" out "/share:" gtk
                        "/share:" webkitgtk
                        "/share${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"\n"
                        "export GIO_EXTRA_MODULES=\"" glib-networking
                        "/lib/gio/modules${GIO_EXTRA_MODULES:+:"
                        "$GIO_EXTRA_MODULES}\"\n"
                        "export GUIX_GDK_PIXBUF_MODULE_FILES=\""
                        pixbuf-cache
                        "${GUIX_GDK_PIXBUF_MODULE_FILES:+:"
                        "$GUIX_GDK_PIXBUF_MODULE_FILES}\"\n"
                        "export GI_TYPELIB_PATH=\"" typelib-path
                        "${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}\"\n"
                        ;; nsh 给 eta:// 注册的菜单项 Exec 取真实二进制，从菜单
                        ;; 启动时没有本脚本注入的 PATH（见包前注释）。把宿主放到
                        ;; host-bootstrap 候选链第一项——上游 INSTALL.md Path C 的
                        ;; “宿主装在系统上”位置——那条路也能直接用仓库版本，不会
                        ;; 去下载 398 MB。每次启动幂等刷新；用户自己装的宿主是真
                        ;; 实文件，不动它。
                        "data=\"${XDG_DATA_HOME:-$HOME/.local/share}\"\n"
                        "hostdir=\"$data/eta/host\"\n"
                        "hostlink=\"$hostdir/eta-host\"\n"
                        ;; 基础工具走 store 绝对路径，不依赖会话 PATH
                        bin-mkdir " -p \"$hostdir\" 2>/dev/null || true\n"
                        "if [ ! -e \"$hostlink\" ] || [ -L \"$hostlink\" ]; then\n"
                        "  if [ \"$(" bin-readlink
                        " \"$hostlink\" 2>/dev/null)\" != \"$host\" ]; then\n"
                        "    " bin-rm " -f \"$hostlink\" 2>/dev/null\n"
                        "    " bin-ln
                        " -s \"$host\" \"$hostlink\" 2>/dev/null || true\n"
                        "  fi\n"
                        "fi\n"
                        "exec " app "/Eta \"$@\"\n")))
                  (call-with-output-file (string-append out "/bin/Eta")
                    (lambda (port)
                      (display launcher port)))
                  (chmod (string-append out "/bin/Eta") #o755))))))))
    (inputs `(("bash-minimal" ,bash-minimal)
              ("cairo" ,cairo)
              ;; 启动脚本用它的 mkdir/rm/ln/readlink 绝对路径（裸会话 PATH 可能没有）。
              ("coreutils-minimal" ,coreutils-minimal)
              ;; 本机宿主：nsh 在 PATH 上找不到 eta-host 才会联网下载（见包前注释）。
              ("eta-host-bin" ,eta-host-bin)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("gdk-pixbuf" ,gdk-pixbuf)
              ("glib" ,glib)
              ("glib-networking" ,glib-networking)
              ("glibc" ,glibc)
              ("graphene" ,graphene)
              ("gtk" ,gtk)
              ("harfbuzz" ,harfbuzz)
              ("libsoup" ,libsoup)
              ("pango" ,pango)
              ("webkitgtk" ,webkitgtk)))
    (properties `((upstream-name . "eta-desktop")
                  (release-tag-prefix . "^desktop-v")
                  (accept-pre-releases? . #t)))
    (home-page "https://eta.0xfe.tech")
    (synopsis "Native desktop client for the Eta multi-agent workspace")
    (description
     "Eta is a multi-agent workspace: Claude Code, Codex, Antigravity,
OpenCode, Pi and any ACP agent share one group chat on top of a
@command{git worktree} task board with dependency plans, an autonomous
Captain and remote worker machines.  This package installs the prebuilt
@code{linux-x64} desktop client together with the @command{eta-host} it
runs on this computer (from @code{eta-host-bin}), so the first start does
not download a host; a host elsewhere is reached by connecting to it.
Its launcher keeps that host where the client treats a host as installed,
so starting the app from the menu does not download one either; running a
host on this computer needs the @code{nix-ld} system service.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Orca IDE: MIT-licensed Electron IDE for orchestrating fleets of coding
;;; agents (https://github.com/stablyai/orca/blob/main/LICENSE).  The .deb
;;; installs the product under /opt/Orca; Guix keeps that upstream-readable
;;; name as lib/Orca.  bin/orca-ide is the GUI wrapper and bin/orca is a
;;; symlink to the upstream CLI shim (package.json's "orca" bin).
;;;
;;; Resources ship native helpers for several platforms under
;;; orcad-template/targets/; only glibc/x86-64 ELFs are patched, so the
;;; arm64, musl, darwin and win32 payloads stay byte-identical.  The
;;; setuid chrome-sandbox helper is excluded from patchelf as well.
;;;
;;; The upstream bundle carries electron-updater's package-type and
;;; app-update.yml; both are removed by the Electron build system, leaving
;;; version upgrades to this channel's auto-update CI.  The observable
;;; bundle checks DO_NOT_TRACK / ORCA_TELEMETRY_DISABLED /
;;; ORCA_DIAGNOSTICS_DISABLED (app.asar.unpacked/out/main/chunks/
;;; observability-BATanpeo.js); the GUI and CLI wrappers default the two
;;; vendor keys to 1 while letting users override them.
(define-public orca-ide-bin
  (package
    (name "orca-ide-bin")
    (version "1.4.329")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/stablyai/orca/releases/download/"
             "v" version "/orca-ide_" version "_amd64.deb"))
       (sha256
        (base32 "0fkxh2fg4f0brwzzdj8251hl2avcl519j0c1kd3ym1rpw922wnna"))))
    (build-system electron-build-system)
    (arguments
     (let ((python-version (version-major+minor (package-version python))))
       (list
        #:program "orca-ide"
        #:app-dir "lib/Orca"
        #:application-directory "Orca"
        #:unpack-method 'deb-xz
        #:install-plan
        #~'(("opt/Orca/" "lib/Orca/")
            ("usr/share/applications/orca-ide.desktop"
             "share/applications/orca-ide.desktop")
            ("usr/share/icons/hicolor/" "share/icons/hicolor/")
            ("usr/share/doc/orca-ide/" "share/doc/orca-ide-bin/"))
        #:patchelf-plan #~'("lib/Orca")
        #:preserve-rpath? #t
        #:patchelf-exclude
        #~'("lib/Orca/chrome-sandbox"
            "lib/Orca/resources/orcad-template/targets/darwin-"
            "lib/Orca/resources/orcad-template/targets/win32-"
            "lib/Orca/resources/orcad-template/targets/linux-arm64-"
            "lib/Orca/resources/orcad-template/targets/linux-x64-musl/"
            "lib/Orca/resources/orcad-template/targets/linux-arm64-musl/")
        #:wrap-plan
        #~(let ((python-path
                 (list (string-append #$python "/lib/python"
                                      #$python-version "/site-packages")
                       (string-append #$python-pygobject "/lib/python"
                                      #$python-version "/site-packages")))
                (typelib
                 (list (string-append #$(this-package-input "at-spi2-core")
                                      "/lib/girepository-1.0")
                       (string-append #$(this-package-input "glib")
                                      "/lib/girepository-1.0")
                       (string-append #$(this-package-input "gtk+")
                                      "/lib/girepository-1.0")))
                (helper-bin
                 (list (string-append #$(this-package-input "xdotool") "/bin")
                       (string-append #$(this-package-input "xclip") "/bin")))
                (library-path
                 (list (string-append #$output "/lib/Orca")
                       (string-append #$(this-package-input "mesa") "/lib")
                       (string-append #$(this-package-input "nss")
                                      "/lib/nss"))))
            (list
             (list "lib/Orca/resources/bin/orca-ide"
                   (list "LD_LIBRARY_PATH" ":" 'prefix library-path)
                   (list "XDG_DATA_DIRS" ":" 'prefix
                         (list (string-append #$output "/share")))
                   (list "PYTHONPATH" ":" 'prefix python-path)
                   (list "GI_TYPELIB_PATH" ":" 'prefix typelib)
                   (list "PATH" ":" 'prefix helper-bin))))
        #:desktop-files
        #~'(("share/applications/orca-ide.desktop"
             "bin/orca-ide"
             "share/icons/hicolor/256x256/apps/orca-ide.png"))
        #:modules '((guix build utils))
        #:phases
        #~(modify-phases (@ (jeans build electron) %standard-phases)
            (add-after 'install 'install-wrappers
              (lambda* (#:key inputs outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bin (string-append out "/bin"))
                       (gui (string-append bin "/orca-ide"))
                       (bash (assoc-ref inputs "bash-minimal")))
                  (mkdir-p bin)
                  (with-output-to-file gui
                    (lambda ()
                      (format #t "#!~a/bin/sh~%exec \"~a/lib/Orca/orca-ide\" \"$@\"~%"
                              bash out)))
                  (chmod gui #o755)
                  ;; package.json's "orca" bin: upstream's postinst symlinks
                  ;; /usr/bin/orca-ide to this CLI shim.  Use the distinct
                  ;; upstream CLI name so it cannot collide with the GUI.
                  (symlink "../lib/Orca/resources/bin/orca-ide"
                           (string-append bin "/orca")))))
            (add-after 'auto-update-opt-out 'orca-opt-outs
              (lambda* (#:key outputs #:allow-other-keys)
                (let ((out (assoc-ref outputs "out")))
                  (for-each
                   (lambda (wrapper)
                     (substitute* wrapper
                       (("^exec ")
                        (string-append
                         "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-"
                         #$(this-package-input "nss-certs")
                         "/etc/ssl/certs}\"\n"
                         #$(telemetry-off-shell-snippet
                            #:variables
                            '(("ORCA_TELEMETRY_DISABLED" . "1")
                              ("ORCA_DIAGNOSTICS_DISABLED" . "1")))
                         "exec "))))
                   (list (string-append out "/bin/orca-ide")
                         (string-append out
                                        "/lib/Orca/resources/bin/orca-ide"))))))))))
    (native-inputs (list tar xz))
    (inputs
     `(("alsa-lib" ,alsa-lib)
       ("at-spi2-core" ,at-spi2-core)
       ("bash-minimal" ,bash-minimal)
       ("cairo" ,cairo)
       ("cups" ,cups)
       ("dbus" ,dbus)
       ("eudev" ,eudev)
       ("expat" ,expat)
       ("fontconfig-minimal" ,fontconfig)
       ("gcc:lib" ,gcc "lib")
       ("gcr" ,gcr-3)                  ; wrapper-only: gdbus/keyring/prompter
       ("glib" ,glib)
       ("glib:bin" ,glib "bin")         ; gdbus used by the Electron wrapper
       ("glibc" ,glibc)
       ("gnome-keyring" ,gnome-keyring)
       ("gtk+" ,gtk+)
       ("libappindicator" ,libappindicator)
       ("libnotify" ,libnotify)
       ("libsecret" ,libsecret)
       ("libx11" ,libx11)
       ("libxcb" ,libxcb)
       ("libxcomposite" ,libxcomposite)
       ("libxdamage" ,libxdamage)
       ("libxext" ,libxext)
       ("libxfixes" ,libxfixes)
       ("libxkbcommon" ,libxkbcommon)
       ("libxrandr" ,libxrandr)
       ("libxscrnsaver" ,libxscrnsaver)
       ("libxtst" ,libxtst)
       ("mesa" ,mesa)
       ("nss" ,nss)
       ("nss-certs" ,nss-certs)         ; SSL_CERT_DIR in both wrappers
       ("python" ,python)
       ("python-pygobject" ,python-pygobject)
       ("vulkan-loader" ,vulkan-loader)
       ("xclip" ,xclip)
       ("xdotool" ,xdotool)))
    (properties '((upstream-name . "orca-ide")
                  (release-tag-prefix . "^v")))
    (home-page "https://github.com/stablyai/orca")
    (synopsis "IDE for running fleets of AI coding agents")
    (description
     "Orca is a desktop IDE for running a fleet of AI coding agents in
parallel worktrees.  It combines a terminal workspace, agent dashboards,
worktree management and a command-line client for agents such as Claude
Code, Codex, OpenCode and Grok.  This package installs the vendor's
prebuilt x86_64 Linux release.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; Google Antigravity: 闭源 agent 桌面工作台（Electron hub + Go language
;;; server，https://antigravity.google）。上游只发预编译 tarball，按通道
;;; 命名规范不带 -bin；归档顶层 Antigravity-x64/ 保持上游布局装进
;;; lib/antigravity：
;;;   - antigravity-app                 Electron 主程序（GUI 入口），RPATH 是
;;;                                     $ORIGIN，指向同目录的 libffmpeg.so
;;;   - resources/app.asar              主进程与 UI（electron-updater 在内）
;;;   - resources/bin/language_server   Go 写的 language server，只依赖 libc；
;;;                                     主进程用登录 shell 环境 spawn 它
;;;   - chrome-sandbox                  非 setuid 的沙箱 helper，Guix 下靠 user
;;;                                     namespace，patchelf-exclude 保持原状
;;;
;;; 版本号取存储桶路径里的完整目录名（2.38.0-4725664708952064）：上游会把
;;; 同一个 semver 重新切一次构建、只换后面的构建号，把整段当版本才能由
;;; version 完整重建 URI，不必在包定义里再钉一处字面量。下载页里的
;;; linux-x64 链接由 scripts/check-updates/handlers/antigravity.py 解析——
;;; guix refresh 对这种非 GitHub 源没有 updater。
;;;
;;; 自更新：bundle 带 electron-updater 的 resources/app-update.yml（无
;;; package-type），electron build-system 把配置删掉后 autoUpdater 退回未激活
;;; 的 AppImageUpdater，版本升级交给本仓库 auto-update CI。
;;;
;;; 遥测：language server 的 telemetry 由账号/管理员开关下发并持久化
;;; （GetDisableTelemetry / isTelemetryDisabledPersisted），bundle 里没有本地
;;; 设置项或 env 开关；上游自己给内置的 chrome-devtools-mcp 关了统计。这里
;;; 只有 jeans-electron 注入的通用关闭变量（DO_NOT_TRACK / DISABLE_TELEMETRY
;;; / OTEL_SDK_DISABLED，Go 的 OTel SDK 认后者），账号级关闭仍需用户自己在
;;; Antigravity 设置里点了才生效。
;;;
;;; tar 里没有独立图标文件：app.asar 根条目 /icon.png（512x512）在构建期
;;; 直接抽出（读 asar 头部 JSON 的 size/offset，见 install-icons），不随上游
;;; 升级自动更新。数据落在 ~/.gemini/antigravity（language server 的
;;; app_data_dir）与 Electron userData（~/.config/Antigravity）；登录走系统
;;; 浏览器 + 自定义协议 antigravity://oauth-success，desktop 条目注册
;;; x-scheme-handler/antigravity 供回跳。
(define-public antigravity
  (package
    (name "antigravity")
    ;; 存储桶目录名 = semver + 每次构建都变的构建号；只留 semver 会在上游
    ;; 重切同名版本时永远等不到重新钉 hash。
    (version "2.43.1-4643048328658944")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://storage.googleapis.com/antigravity-public/"
             "antigravity-hub/" version "/linux-x64/Antigravity.tar.gz"))
       (sha256
        (base32 "0jp4riqijkz5gkl0d1l0gpbwqgc7kfkhnl5pngv0vig8bfy5kv9a"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "antigravity"
      #:app-dir "lib/antigravity"
      #:application-directory "antigravity"
      #:unpack-method 'gnu-unpack
      ;; setuid helper 不在 store 里生效，原样留着，别让 patchelf 改它。
      #:patchelf-exclude
      #~'("lib/antigravity/chrome-sandbox"
          ;; Go 写的 language_server 要换 RPATH/interpreter 顺序，见
          ;; patch-language-server。
          "lib/antigravity/resources/bin/language_server")
      ;; electron 层会把 #:modules 换成 (jeans build electron) 开头的列表，
      ;; 包自己的 phase 因此拿不到 modify-phases / invoke / search-input-file，
      ;; 必须显式要回 (guix build utils)。
      #:modules '((guix build utils) (rnrs bytevectors) (rnrs io ports)
                  (ice-9 regex))
      ;; install-bin 符号链接、生成的 desktop 条目和 hicolor 图标超出
      ;; install-plan，作为 electron 默认阶段之上的小逃生舱。
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          ;; patchelf 的两个操作顺序有讲究：先 --set-rpath、再
          ;; --set-interpreter。基座的 patchelf 阶段是反的（interp 先），
          ;; 在这个 242 MiB 的 Go PIE 上第二次 page-shift 会把产物改坏，
          ;; 直接跑就 SIGSEGV（2026-12-07 实测）；主程序与 Electron 的 C++
          ;; 二进制不受影响，只单独处理这一个文件。
          (add-after 'patchelf 'patch-language-server
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (patchelf (string-append (assoc-ref inputs "patchelf")
                                              "/bin/patchelf"))
                     (glibc (assoc-ref inputs "glibc"))
                     (interpreter (search-input-file
                                   inputs "lib/ld-linux-x86-64.so.2"))
                     (ls (string-append
                          out "/lib/antigravity/resources/bin/language_server")))
                ;; 只 NEEDED libc 家族，glibc 的 lib 目录足够。
                (invoke patchelf "--set-rpath"
                        (string-append glibc "/lib") ls)
                (invoke patchelf "--set-interpreter" interpreter ls))))
          (add-after 'patch-language-server 'install-bin
            (lambda _
              (let ((bin (string-append #$output "/bin")))
                (mkdir-p bin)
                (symlink (string-append #$output "/lib/antigravity/antigravity-app")
                         (string-append bin "/antigravity")))))
          (add-after 'install-bin 'install-desktop
            (lambda _
              (let ((apps (string-append #$output "/share/applications")))
                (mkdir-p apps)
                (make-desktop-entry-file
                 (string-append apps "/antigravity.desktop")
                 #:name "Antigravity"
                 #:type "Application"
                 #:comment #$(package-synopsis this-package)
                 #:exec (string-append #$output "/bin/antigravity %U")
                 #:icon "antigravity"
                 #:categories '("Development")
                 #:mime-type '("x-scheme-handler/antigravity")
                 ;; 实测 WM_CLASS = ("antigravity", "antigravity")，
                 ;; 不是 Electron 的 app name。
                 #:startup-w-m-class "antigravity"))))
          (add-after 'install-desktop 'install-icons
            (lambda _
              ;; 上游图标只存在于 app.asar 根目录（tar 里没有单独文件）：读
              ;; asar 头部 JSON，按根条目 size/offset 把 icon.png 拷出来。
              (let* ((asar (string-append #$output
                                          "/lib/antigravity/resources/app.asar"))
                     (port (open-input-file asar))
                     (head (get-bytevector-n port 16))
                     (header-size (bytevector-u32-ref head 4
                                                      (endianness little)))
                     (json-size (bytevector-u32-ref head 12
                                                    (endianness little)))
                     (json (utf8->string (get-bytevector-n port json-size)))
                     (m (string-match
                         "\"icon\\.png\":\\{\"size\":([0-9]+),\"offset\":\"([0-9]+)\""
                         json)))
                (unless m
                  (error "app.asar: root icon.png entry not found"))
                (let* ((size (string->number (match:substring m 1)))
                       (offset (string->number (match:substring m 2)))
                       (dir (string-append #$output
                                           "/share/icons/hicolor/512x512/apps")))
                  (set-port-position! port (+ 8 header-size offset))
                  (let ((png (get-bytevector-n port size)))
                    (close-port port)
                    (mkdir-p dir)
                    (call-with-output-file (string-append dir "/antigravity.png")
                      (lambda (out)
                        (put-bytevector out png)))))))))))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("nss-certs" ,nss-certs)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ;; gdbus / gnome-keyring-daemon / gcr-prompter 三者齐备即启用
              ;; electron build-system 的 ensure-secret-service-phase：
              ;; 登录凭据持久化需要会话里的 org.freedesktop.secrets。
              ("gcr" ,gcr-3)
              ("glib" ,glib)
              ("glib:bin" ,glib "bin")
              ("glibc" ,glibc)
              ("gnome-keyring" ,gnome-keyring)
              ("gtk+" ,gtk+)
              ;; 托盘图标（resources 里的 trayTemplate.png）走
              ;; libappindicator / libnotify，RPATH 由 patchelf 阶段自动带上。
              ("libappindicator" ,libappindicator)
              ("libnotify" ,libnotify)
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nss" ,nss)))
    (home-page "https://antigravity.google")
    (synopsis "Google's agent-first desktop workspace")
    (description
     "Antigravity is Google's agent-first desktop workspace.  It runs
coding agents across a project and shows their plans, file edits and
browser sessions in one window; the agents read and edit files, run shell
commands and drive a built-in browser.  Sign-in happens with a Google
account in the system browser, and projects open as ordinary local
folders.  This package installs the vendor's prebuilt x86_64 Linux
release, which keeps its login state under @file{~/.gemini/antigravity}.")
    (license (license:nonfree "https://antigravity.google/terms"))
    (supported-systems '("x86_64-linux"))))

;;; Antigravity CLI（agy）：同一个 Antigravity 产品的终端形态，上游发的是
;;; 单个 Go 可执行文件（内嵌 language server，318 MiB），不带源码、许可证是
;;; Google 的 Antigravity 附加条款，所以按通道规范不带 -bin。
;;;
;;; 取源与版本：官方安装脚本 installer 从
;;; antigravity-cli-auto-updater-.../manifests/linux_amd64.json 取 version /
;;; url / sha512；url 的目录名是 <semver>-<构建号>。包版本取整段目录名（同
;;; antigravity），URI 才能由 version 完整重建。处理器见
;;; scripts/check-updates/handlers/antigravity_cli.py。
;;;
;;; 安装布局：真名放 libexec/antigravity-cli/antigravity，bin/agy 是手写
;;; wrapper（installer 也把它装成 agy）。不额外提供 bin/antigravity——那是
;;; 桌面包 antigravity 的入口，两个包同时装会撞 profile。
;;;
;;; 自更新：二进制内建后台自更新（third_party/jetski/cli/updater/
;;; auto_updater.go），它先检查可执行文件所在目录是否可写——store 只读时
;;; 直接跳过（实测日志 "Directory … is not fully accessible (writable:
;;; false), skipping update"）。wrapper 里再默认 AGY_CLI_DISABLE_AUTO_UPDATE=1
;;; （二进制里读的厂商开关），版本升级交给本仓库 auto-update CI。
;;;
;;; 注意别跑 `agy install`：上游那个子命令会把当前可执行文件的绝对路径写进
;;; shell rc（在 Guix 下就是 store 路径），升级后指向旧版本；PATH 交给用户
;;; 或 Guix Home 管理即可。
(define-public antigravity-cli
  (package
    (name "antigravity-cli")
    (version "1.6.7-6098544143237120")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://storage.googleapis.com/antigravity-public/"
             "antigravity-cli/" version "/linux-x64/cli_linux_x64.tar.gz"))
       (sha256
        (base32 "15zmszl685wz5x8i3x183z5khamdg0y0g29vfmir9jqw00a7d5sv"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      ;; tarball 顶层只有一个 antigravity 可执行文件（没有目录），所以显式
      ;; 指定落点：真名进 libexec，bin/ 留给 wrapper。
      #:install-plan
      #~'(("antigravity" "libexec/antigravity-cli/antigravity"))
      #:phases
      #~(modify-phases %standard-phases
          ;; patchelf 的操作顺序：先 --set-rpath、再 --set-interpreter。
          ;; 基座的 patchelf 阶段反着来（interp 先），在这个 318 MiB 的 Go
          ;; PIE 上第二次 page-shift 会把产物改坏：直接跑必然 SIGSEGV
          ;; （2026-12-07 实测，显式用 loader 跑同样崩）。整个阶段接管。
          (replace 'patchelf
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((file (string-append
                            (assoc-ref outputs "out")
                            "/libexec/antigravity-cli/antigravity"))
                     (patchelf (string-append (assoc-ref inputs "patchelf")
                                              "/bin/patchelf"))
                     ;; 基座 standard-packages 的 label 是 "libc"，老版本
                     ;; （以及本包显式声明的上游）可能叫 "glibc"，两个都认。
                     (glibc (or (assoc-ref inputs "glibc")
                                (assoc-ref inputs "libc")))
                     (interpreter (search-input-file
                                   inputs "lib/ld-linux-x86-64.so.2")))
                ;; NEEDED 只有 libc 家族，glibc 的 lib 目录足够。
                (invoke patchelf "--set-rpath"
                        (string-append glibc "/lib") file)
                (invoke patchelf "--set-interpreter" interpreter file))))
          (add-after 'install 'install-wrapper
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((bin (string-append #$output "/bin")))
                (mkdir-p bin)
                (with-output-to-file (string-append bin "/agy")
                  (lambda ()
                    (format #t
                            "#!~a/bin/bash~%\
export AGY_CLI_DISABLE_AUTO_UPDATE=\"${AGY_CLI_DISABLE_AUTO_UPDATE:-1}\"~%\
exec -a \"$0\" \"~a/libexec/antigravity-cli/antigravity\" \"$@\"~%"
                            (assoc-ref inputs "bash-minimal") #$output)))
                (chmod (string-append bin "/agy") #o755)))))))
    (inputs `(("bash-minimal" ,bash-minimal)))
    (home-page "https://antigravity.google/cli")
    (synopsis "Terminal front end for Google Antigravity's coding agents")
    (description
     "Antigravity CLI (@command{agy}) brings Google Antigravity's coding
agents to the terminal: it reads and edits the current workspace, runs
shell commands, drives the built-in browser, and can keep several agents
on one task.  It shares sign-in and settings with the Antigravity desktop
application through @file{~/.gemini/config}.  This package installs the
vendor's prebuilt x86_64 Linux binary; do not run @command{agy install},
which would write this store path into your shell profile.")
    (license (license:nonfree "https://antigravity.google/terms"))
    (supported-systems '("x86_64-linux"))))

;;; Hermes Agent（Nous Research）：Electron 桌面端 + 捆绑 agent 运行时的
;;; AppImage（上游资产名 "HermesBundled"）。源码 MIT（LICENSE 里另有一段
;;; fork 说明：不得复用 Nous 的 Google OAuth client），本通道分发的是预编译
;;; 产物 → -bin。
;;;
;;; 版本信号。上游只在自家 R2 桶（hermes-assets.nousresearch.com）发产物，
;;; GitHub release 不带任何资产。stable 通道的 electron-builder 清单
;;;   https://hermes-assets.nousresearch.com/releases/linux/stable/stable-linux.yml
;;; 给出 version 与 files[0].url，而 url 里的目录名是**提升该版本的 rc 候选
;;; tag**（1.0.0 → releases/tag/rc.3-v1.0.0/），与 version 无关、不可由
;;; version 重建。故 URI 里把该 tag 写成字面量，由
;;; scripts/check-updates/handlers/hermes_agent_bin.py 按清单整体改写
;;; （version + 归档 tag + hash），清单自带的 sha512/size 可交叉校验。
;;;
;;; 解包用 unsquashfs，不用基座的 'appimage-7z。该包的 agent-payload 里有
;;; 32 701 个内部相对符号链接（venv/bin 入口、npm .bin、pm-runtime/bin/python
;;; → ../../tools/...），7-Zip 26.04 以 "Dangerous link path was ignored"
;;; 丢掉其中 31 899 个，解出的树缺 python 解释器入口，不能用；unsquashfs
;;; 原样保留。AppImage 的 squashfs 段偏移由 "hsqs" 魔数扫描 + 超级块字段
;;; 校验得到（ELF runtime 内也会偶然命中该魔数，1.0.0 实测 194183 处）。
;;;
;;; 布局。AppImage 根即 electron-builder 的 AppDir：主程序 "Hermes Agent"、
;;; resources/{app.asar,app.asar.unpacked,agent-payload}、locales、usr/。
;;; 全部装进 lib/hermes-agent/，资源根与可执行文件同目录，于是
;;; process.resourcesPath 默认就对（上游 Nix 包要改的道理在这是白送的）。
;;; bin/hermes-desktop 指向主程序（wrap-electron 的三件套 + SSL_CERT_DIR）。
;;; 捆绑 agent 的三个 CLI 入口按上游 launchers 原样提供：bin/hermes
;;; （hermes_cli.main，日常 CLI/TUI）、bin/hermes-agent（agent.legacy_cli，
;;; 老命令行前端）、bin/hermes-acp（acp_adapter.entry，Zed 等编辑器走 ACP 时
;;; 调它）。它们与上游 AppImage 首启后写进 ~/.local/bin 的 shim 是同一批
;;; 入口——区别是那些 shim 直接指向 store 路径、GC 掉旧版本即失效，包内的
;;; bin/ 三个跟着 profile 走。
;;;
;;; 只读 store。payload 本身就是按 sealed 树设计的：pm/paths.py 的
;;; writable_store_root() 发现 tools/ 旁有 manifest.json 就把 PM 安装重定向到
;;; ~/.hermes/tools，下载 partials 落在 ~/.hermes/cache；CLI 把字节码写进
;;; PYTHONPYCACHEPREFIX（~/.cache/hermes-pycache）。导入版 AppImage 本来
;;; 就是 "runs the payload in place"，不会往 XDG_DATA_HOME 复制一份。
;;;
;;; 应用内更新默认关闭。install-stamp.json 的 updateMechanism 改成 external
;;; ——上游自己的「包管理器拥有更新」值（steward.py 的 UPDATE_MECHANISMS）：
;;; desktop 侧 resolveUpdaterMechanism 因此返回 external（无 in-app updater、
;;; 不预下载），CLI 侧 source_check 跳过联网版本检查、`hermes update` 走
;;; steward 拒绝分支。注意该 stamp 在打 bundle 时被 esbuild 定义成常量，
;;; 只改 install-stamp.json 不生效，还要替 resources/app.asar.unpacked/dist/
;;; 下 electron-chunk-*.mjs 里的 updateMechanism:"electron-updater" 字面量；
;;; 基座的 disable-electron-updater 另外删掉 app-update.yml（那张清单只指向
;;; R2 feed，留着等于留一条可用的更新通道）。用户侧还可把
;;; ~/.hermes/config.yaml 的 updates.check 设成 false 关掉 `--version` 的
;;; 版本检查——那是用户配置，本包不代改。
;;; 文案瑕疵：CLI 的 `hermes update` 拒绝语按 stamp 的 distribution 取
;;; （desktop-app → “Manage updates from within the desktop app”），对 Guix
;;; 用户读起来不对，但拒绝本身是对的、不会写坏任何东西；改词要动 payload 里的
;;; Python 源，不值当。
;;;
;;; 遥测。cua-driver 的 PostHog 由上游默认关（computer_use.cua_telemetry
;;; 默认 false）；wrapper 注入通用表 + PHOTON_TELEMETRY（Spectrum 消息插件
;;; 的私有开关，上游默认不写、按 ~/.hermes/.env 读）。
;;; CUA_DRIVER_RS_TELEMETRY_ENABLED 故意不进 wrapper：上游按用户配置显式
;;; 设置该变量，wrapper 的默认值会架空用户打开的 opt-in。

(define-public hermes-agent-bin
  (package
    (name "hermes-agent-bin")
    (version "1.1.3")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://hermes-assets.nousresearch.com/releases/tag/rc.1-v1.1.3/"
             "HermesBundled-" version "-linux-x86_64.AppImage"))
       (sha256
        (base32 "0ds7xqpms504jdzhhjwr92zc8j4ynyrplpxc8phc8f9bflgl2fin"))))
    (build-system electron-build-system)
    (arguments
     (list
      #:program "hermes-desktop"
      #:app-dir "lib/hermes-agent"
      #:application-directory "hermes-agent"
      ;; 解包在 replace 'unpack 里自己来（unsquashfs），基座不动。
      #:unpack-method 'none
      #:install-plan
      #~'(("extracted/" "lib/hermes-agent/")
          ("extracted/usr/share/icons/" "share/icons/")
          ("extracted/com.nousresearch.hermes-bundled.desktop"
           "share/applications/"))
      ;; 整个 AppDir 递归过一遍：主程序、libffmpeg/libvulkan 等随包 .so、
      ;; agent-payload 里的 node/python/ffmpeg 与 venv 扩展模块。
      #:patchelf-plan #~'(("lib/hermes-agent"))
      ;; 上游链接树的 $ORIGIN 依赖由 preserve 保留（python 的 $ORIGIN/../lib、
      ;; cua-driver 与 wheel 自带库都按它定位）。
      #:preserve-rpath? #t
      #:desktop-files
      #~(list (list "share/applications/com.nousresearch.hermes-bundled.desktop"
                    "bin/hermes-desktop"))
      #:modules '((guix build utils)
                  (ice-9 binary-ports)
                  (ice-9 ftw)
                  (ice-9 popen)
                  (ice-9 rdelim)
                  (ice-9 textual-ports)
                  (rnrs bytevectors)
                  (srfi srfi-1))
      #:phases
      #~(modify-phases (@ (jeans build electron) %standard-phases)
          (replace 'unpack
            (lambda* (#:key source #:allow-other-keys)
              ;; 定位 SquashFS 段：先按 "hsqs" 魔数扫描（grep 比 Scheme 逐字节
              ;; 快两个数量级），再用超级块字段校验 s_major=4、s_minor=0、
              ;; block_size 是 4 KiB–1 MiB 的 2 的幂。ELF runtime 段里会偶然
              ;; 出现同样四字节（1.0.0 实测 194183 处），只看魔数会选错。
              (define (plausible-superblock? file offset)
                (call-with-input-file file
                  (lambda (port)
                    (seek port offset SEEK_SET)
                    (let ((bv (get-bytevector-n port 32)))
                      (and bv
                           (= 32 (bytevector-length bv))
                           (= 4 (bytevector-u16-ref bv 28 (endianness little)))
                           (= 0 (bytevector-u16-ref bv 30 (endianness little)))
                           (let ((block (bytevector-u32-ref bv 12 (endianness little))))
                             (and (>= block 4096)
                                  (<= block 1048576)
                                  (zero? (remainder block 4096)))))))))
              (define (squashfs-offset file)
                (let ((port (open-pipe* OPEN_READ "grep" "-abo" "hsqs" file)))
                  (let loop ((found #f))
                    (let ((line (read-line port)))
                      (cond ((eof-object? line)
                             (close-pipe port)
                             found)
                            (else
                             (let* ((fields (string-split line #\:))
                                    (hit (string->number (car fields))))
                               (loop (if (and hit
                                              (not found)
                                              (plausible-superblock? file hit))
                                         hit
                                         found)))))))))
              (let ((appimage "hermes.AppImage"))
                (copy-file source appimage)
                (let ((offset (squashfs-offset appimage)))
                  (unless offset
                    (error "hermes: AppImage 里找不到 SquashFS 超级块" appimage))
                  (invoke "unsquashfs" "-o" (number->string offset)
                          "-d" "extracted" "-no-progress" appimage)
                  (delete-file appimage)))))
          ;; stamp 改成 external（理由见包前注释），并清掉 bundle 里被
          ;; esbuild 内联成常量的同一份声明。
          (add-after 'install 'externalise-update-ownership
            (lambda _
              (let* ((root (string-append #$output "/lib/hermes-agent"))
                     (dist (string-append root "/resources/app.asar.unpacked/dist"))
                     (stamp (string-append
                             root "/resources/install-stamp.json"))
                     (payload-stamp (string-append
                                     root "/resources/agent-payload/"
                                     "hermes-agent/install-stamp.json"))
                     (stamps (filter file-exists? (list stamp payload-stamp))))
                (unless (pair? stamps)
                  (error "hermes: 找不到 install-stamp.json"))
                (for-each
                 (lambda (file)
                   (substitute* file
                     (("\"updateMechanism\"[ \t]*:[ \t]*\"electron-updater\"")
                      "\"updateMechanism\": \"external\""))
                   (unless (string-contains (call-with-input-file file get-string-all)
                                            "\"updateMechanism\": \"external\"")
                     (error "hermes: stamp 不是 electron-updater 机制，无法改成 external"
                            file)))
                 stamps)
                (let ((patched
                       (filter-map
                        (lambda (file)
                          (let ((text (call-with-input-file file get-string-all)))
                            (and (string-contains
                                  text "updateMechanism:\"electron-updater\"")
                                 (begin
                                   (substitute* file
                                     (("updateMechanism:\"electron-updater\"")
                                      "updateMechanism:\"external\""))
                                   file))))
                        (find-files dist "\\.mjs$"))))
                  (when (null? patched)
                    (error "hermes: dist/*.mjs 里没有 updateMechanism 字面量，bundle 形状变了")))
                (when (pair? (filter-map
                              (lambda (file)
                                (and (string-contains
                                      (call-with-input-file file get-string-all)
                                      "updateMechanism:\"electron-updater\"")
                                     file))
                              (find-files dist "\\.mjs$")))
                  (error "hermes: 仍有 bundle 声明 electron-updater")))))
          ;; bin/hermes-desktop（GUI，wrap-electron 随后注入 LD_LIBRARY_PATH /
          ;; XDG_DATA_DIRS / SSL_CERT_DIR）与 bin/hermes（捆绑 CLI 的手写
          ;; wrapper：通用遥测/自更新表 + PHOTON_TELEMETRY。不能用 exec -a 改
          ;; argv[0]——payload 的启动脚本按 $0 反推安装根）。
          (add-after 'install 'install-launchers
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((bin (string-append #$output "/bin"))
                    (payload (string-append
                              #$output
                              "/lib/hermes-agent/resources/agent-payload/bin")))
                (mkdir-p bin)
                (symlink (string-append #$output "/lib/hermes-agent/Hermes Agent")
                         (string-append bin "/hermes-desktop"))
                ;; 上游把构建版本写进 .desktop 的 X-AppImage-Version；不跟着
                ;; version 走的话，auto-update 之后桌面文件永远显示首发版本。
                ;; 只匹配值、不写 "$"：substitute* 按行（含换行）替换，Guile
                ;; 正则的 "." 会吃掉行尾换行，写 "$" 会把下一行拼上来。
                (substitute* (string-append #$output "/share/applications/"
                                            "com.nousresearch.hermes-bundled.desktop")
                  (("^X-AppImage-Version=[0-9A-Za-z.+_-]+")
                   (string-append "X-AppImage-Version=" #$version)))
                ;; payload 的三个 CLI 入口（manifest.json 的 launchers）各配一层
                ;; wrapper：hermes = hermes_cli.main，hermes-agent =
                ;; agent.legacy_cli，hermes-acp = acp_adapter.entry（编辑器走 ACP
                ;; 时调它）。逐个写而不是 symlink，因为基座的遥测/自更新注入只
                ;; 认 bin/ 下的 bash 脚本、会跳过符号链接。exec 用绝对路径、不用
                ;; exec -a：上游脚本按 $0 反推安装根。
                (for-each
                 (lambda (name)
                   (let ((wrapper (string-append bin "/" name)))
                     (with-output-to-file wrapper
                       (lambda ()
                         (display (string-append "#!"
                                                 (assoc-ref inputs "bash-minimal")
                                                 "/bin/bash\n"))
                         (display #$(telemetry-off-shell-snippet))
                         (display #$(telemetry-off-shell-snippet
                                     #:variables %update-optout-variables))
                         (display "export PHOTON_TELEMETRY=")
                         (display "\"${PHOTON_TELEMETRY:-false}\"\n")
                         (format #t "exec ~a/~a \"$@\"~%" payload name)))
                     (chmod wrapper #o755)))
                 '("hermes" "hermes-agent" "hermes-acp"))))))))
    (native-inputs (list squashfs-tools))
    (inputs `(("alsa-lib" ,alsa-lib)
              ("at-spi2-core" ,at-spi2-core)
              ("bash-minimal" ,bash-minimal)
              ("cairo" ,cairo)
              ("cups" ,cups)
              ("dbus" ,dbus)
              ("eudev" ,eudev)
              ("expat" ,expat)
              ("fontconfig-minimal" ,fontconfig)
              ("gcc:lib" ,gcc "lib")
              ("gcr-3" ,gcr-3)
              ("glib" ,glib)
              ("glib:bin" ,glib "bin")
              ("glibc" ,glibc)
              ("gnome-keyring" ,gnome-keyring)
              ("gtk+" ,gtk+)
              ;; 托盘图标与桌面通知走 dlopen 的裸 soname（AppImage 里随包带了
              ;; usr/lib 副本，但不在 RPATH 上，用 Guix 的）。
              ("libappindicator" ,libappindicator)
              ("libnotify" ,libnotify)
              ;; safeStorage（hardening.ts 的 SAFE_STORAGE_ENCODING）运行期
              ;; dlopen libsecret-1.so.0，NEEDED 里看不见。
              ("libsecret" ,libsecret)
              ("libx11" ,libx11)
              ("libxcb" ,libxcb)
              ("libxcomposite" ,libxcomposite)
              ("libxdamage" ,libxdamage)
              ("libxext" ,libxext)
              ("libxfixes" ,libxfixes)
              ("libxkbcommon" ,libxkbcommon)
              ("libxrandr" ,libxrandr)
              ("mesa" ,mesa)
              ("nss" ,nss)
              ("nss-certs" ,nss-certs)
              ("pango" ,pango)))
    (home-page "https://hermes-agent.nousresearch.com")
    (synopsis "Self-improving AI agent with a desktop workspace")
    (description
     "Hermes Agent is an AI agent that keeps what it learns: skills, memory
and session history persist across runs and are shared by its command-line
interface, terminal UI and native desktop app.  The desktop app puts chat,
files, previews, terminals and settings in one window and drives the same
agent core as the CLI.  This package installs the vendor's bundled Linux
AppImage: the desktop shell plus the agent runtime (Python, Node, ffmpeg and
local inference engines) it runs on.  Updates are owned by Guix; in-app
updates and telemetry are off by default.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;;; layerfs --- 给 coding agent 用的临时工作区（MIT，Ephemeral-AI-Lab/layerfs）
;;;
;;; 源码包留存准则核对（2026-12-19，v2.0.0）：上游 release 明确 source-only，
;;; 无预编译资产，确需使用只能从源码构建，符合「无预编译资产但确需使用」例外。
;;; 注意：上游自述 v2.0.0 的 release gates 被 owner waived（未运行）、CI 关闭，
;;; 本包只做构建与 CLI 冒烟验证，不替上游质量背书。
;;;
;;; 打包要点（不进 description）：
;;; - 取源是 tag v2.0.0 的固定 checkout，hash 由 guix hash -rx 对干净 checkout 计算。
;;; - 204 个 crate 依赖由 guix import crate --lockfile 导入 rust-crates.scm，经
;;;   merge_crate_inputs.py 合并为 layerfs 的 input 列表；fuser 0.18.0 是 git 来源
;;;   （Ephemeral-AI-Lab/fuser fork，pin 到 7393bca），由 guix import 生成 git-fetch
;;;   origin。Guix 的 cargo vendor 只重定向 crates.io，故 unpack 阶段把 fuser 的 git
;;;   依赖改写成指向该 checkout 的 path 依赖才能离线构建。
;;; - layerfs-cli 的 build.rs 默认跑 git 取源码身份（构建环境无 git），用
;;;   LAYERFS_BUILD_COMMIT/LAYERFS_BUILD_DIRTY 环境变量注入干净 checkout 的提交身份绕过。
;;; - 系统库：openssl、zstd:lib（.pc 在 lib 输出）；pkg-config 供
;;;   openssl-sys 与 zstd-sys 探测。
;;; - overlay 把物理增长推导钉死在 SQLite 3.51.0 / 3.53.2 两个构建上；Guix 的
;;;   cargo-build-system 在 configure 阶段设置 LIBSQLITE3_SYS_USE_PKG_CONFIG=1，
;;;   会让 libsqlite3-sys 链接系统 sqlite（当前 3.53.4）而非 vendored 的 3.53.2，
;;;   运行时写操作报 "unqualified SQLite physical growth profile"。因此移除
;;;   sqlite-next 输入并在 configure 之后 unsetenv 该变量，使用 bundled SQLite。
;;; - bundle 必须自足：doctor 的 machine.bundle 与 `machine start` 要求
;;;   bundle.json、guest worker layerfs、layerfs-daemon、
;;;   layerfs-sandbox-helper、sandbox-image.tar 与 runtime/ 齐备。本包用
;;;   jeans/build/layerfs-bundle.py 在 Guix 内装配：worker 与上游 seal 一致用
;;;   --no-default-features 构建，镜像归档是 busybox-static 的 docker-archive，
;;;   runtime/lib 收 ldd 解析出的 loader 与库、runtime/bin 放静态 bash、busybox
;;;   与 glibc getent，再用 loader 逐库复核。
;;; - 上游 home.disk 硬编码 /bin/df，Guix System 的 /bin 只有 sh；补丁改为
;;;   缺 /bin/df 时按 PATH 找 df（layerfs-df-from-path.patch）。
;;; - telemetry 只写 stderr 与本地 0600 段文件（LFT1），不联网、不上传，无
;;;   opt-out 变量需要设置。
(define %layerfs-version "2.0.0")

(define %layerfs-build-commit "1a8d46c24de70d217fa95e510c85beb2575ecfc6")

;;; layerfs bootstrap
;;; 上游镜像用 Debian 静态 busybox；Guix 的 busybox 默认动态链接，关闭测试并打开 CONFIG_STATIC。
(define %layerfs-busybox-static
  (package
    (inherit busybox)
    (name "busybox-static")
    (arguments
     (substitute-keyword-arguments (package-arguments busybox)
       ((#:tests? _ #t) #f)
       ((#:phases phases)
        #~(modify-phases #$phases
            (replace 'configure
              (lambda* (#:key make-flags #:allow-other-keys)
                (apply invoke "make" "defconfig" make-flags)
                (substitute* ".config"
                  (("# CONFIG_STATIC is not set") "CONFIG_STATIC=y"))))))))))

(define-public layerfs
  (package
    (name "layerfs")
    (version %layerfs-version)
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/Ephemeral-AI-Lab/layerfs")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0z61c7473h1ljclb9xp0j8y5i2ws6s00jjwb8lkpp6imrmnx98xq"))
       (patches
        (list (local-file
               (canonicalize-path
                (search-path
                 %load-path
                 "jeans/patches/layerfs-df-from-path.patch")))))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'patch-fuser-git-dependency
            (lambda* (#:key inputs #:allow-other-keys)
              ;; Guix 的 cargo vendor 只重定向 crates.io 来源；fuser 是 git
              ;; 来源，改成 path 指向 vendored checkout 才能离线构建。
              (let ((fuser (assoc-ref inputs
                                      "rust-fuser-0.18.0.7393bca-checkout")))
                (substitute* "engine/crates/layerfs-fuse/Cargo.toml"
                  (("fuser = \\{.*default-features = false \\}")
                   (string-append "fuser = { path = \"" fuser
                                  "\", default-features = false }"))))
              (setenv "LAYERFS_BUILD_COMMIT" "1a8d46c24de70d217fa95e510c85beb2575ecfc6")
              (setenv "LAYERFS_BUILD_DIRTY" "false")))
          (add-after 'configure 'use-bundled-sqlite
            (lambda _
              ;; cargo-build-system 的 configure 导出了 pkg-config 开关；
              ;; 去掉后 libsqlite3-sys 才会编译 vendored 的 SQLite 3.53.2。
              (unsetenv "LIBSQLITE3_SYS_USE_PKG_CONFIG")))
          (add-after 'build 'build-bundle-programs
            (lambda _
              ;; 与上游 seal 的 worker 构建一致：guest 里不跑 machine 适配器；
              ;; 单独的 target 目录，免得覆盖 host CLI 的产物。
              (invoke "cargo" "build" "--offline" "--release"
                      "--target-dir" "target/bundle"
                      "-p" "layerfs-cli" "--no-default-features"
                      "--bin" "layerfs")
              (invoke "cargo" "build" "--offline" "--release"
                      "--target-dir" "target/bundle"
                      "-p" "layerfs-sandbox" "--bin" "layerfs-sandbox-helper")))
          (replace 'install
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bin (string-append out "/bin"))
                     (arch (car (string-split #$(%current-system) #\-)))
                     (machine (if (string=? arch "x86_64") "amd64" "arm64"))
                     (bundle (string-append out "/bundle/linux-" arch))
                     (glibc (assoc-ref inputs "glibc"))
                     (bash-static (assoc-ref inputs "bash-static"))
                     (busybox-static (assoc-ref inputs "busybox-static"))
                     (python #$(file-append python "/bin/python3"))
                     (assembler #$(local-file
                                   (canonicalize-path
                                    (search-path
                                     %load-path
                                     "jeans/build/layerfs-bundle.py")))))
                (mkdir-p bin)
                (mkdir-p bundle)
                (install-file "target/release/layerfs" bin)
                (for-each (lambda (name)
                            (copy-file (string-append "target/release/" name)
                                       (string-append bundle "/" name))
                            (chmod (string-append bundle "/" name) #o755))
                          '("layerfs-daemon"))
                (copy-file "target/bundle/release/layerfs"
                           (string-append bundle "/layerfs"))
                (copy-file "target/bundle/release/layerfs-sandbox-helper"
                           (string-append bundle "/layerfs-sandbox-helper"))
                (chmod (string-append bundle "/layerfs") #o755)
                (chmod (string-append bundle "/layerfs-sandbox-helper") #o755)
                (invoke python assembler "image" bundle
                        (string-append busybox-static "/bin/busybox") machine)
                (invoke python assembler "runtime" bundle
                        (string-append glibc "/bin/ldd")
                        (string-append bash-static "/bin/bash")
                        (string-append busybox-static "/bin/busybox")
                        (string-append glibc "/bin/getent")
                        (string-append bundle "/layerfs-daemon")
                        (string-append bundle "/layerfs"))
                (invoke python assembler "check" bundle
                        (string-append bundle "/layerfs-daemon")
                        (string-append bundle "/runtime/bin/getent"))
                (invoke python assembler "manifest" bundle
                        #$%layerfs-version
                        (string-append "linux-" arch)
                        #$%layerfs-build-commit
                        #$(package-version glibc))))))))
    (inputs
     (append (cargo-inputs 'layerfs #:module '(jeans packages rust-crates))
             (list openssl
                   (list zstd "lib")
                   glibc
                   static-bash
                   %layerfs-busybox-static)))
    (native-inputs (list pkg-config python))
    (properties `((release-tag-prefix . "^v")))
    (home-page "https://github.com/Ephemeral-AI-Lab/layerfs")
    (synopsis "Ephemeral workspaces with durable shared history for coding agents")
    (description
     "LayerFS gives coding agents ephemeral workspaces with durable shared
history: each branch keeps its own view of a project while commits flow back
to a shared Store.  This package installs the @command{layerfs} command for
Store, project, Branch and file operations.")
    (license license:expat)))

;;; akproxy：本地代理桌面应用（Go + Wails v3 + WebKitGTK 6.0 前端），把已有的
;;; Codex、Claude、Gemini、Kimi、Grok、Devin 订阅接到只认 OpenAI 接口的编程
;;; 工具上。仓库公开了完整 Go/TypeScript 源码，但没有 LICENSE 文件、仓库
;;; license 字段也为空 → 源码可见的非自由软件：包名加 -bin，nonguix nonfree。
;;;
;;; 取源：官方 Linux 完整安装包 akproxy-linux-amd64-full.tar.gz（顶层就是
;;; akproxy 与 akproxy-cli 两个同目录 ELF，无顶层目录）。不含 -full 的
;;; akproxy-linux-amd64.tar.gz 只装桌面程序，是 Wails 更新器专用资产（更新
;;; 后旁边的 CLI 会丢），不取。资产名不含版本号，github updater 的兜底
;;; regex「/releases/download/(v)?<version>/<name>.*<ext>」能匹配并只替换
;;; tag 段 → 设 upstream-name 后 guix refresh 可接管。
;;;
;;; 布局：两个 ELF 原样装进 libexec/akproxy/（必须同目录：桌面程序用
;;; os.Executable() 找同目录的 akproxy-cli，启动时把它复制到
;;; ~/.local/bin/akproxy，见上游 docs/adr/cli-path-install.md）。bin/akproxy
;;; 是手写 wrapper（设置 GTK/WebKit/GIO 环境），/proc/self/exe 仍指向
;;; libexec 里的真 ELF，BundledCLI 才能找到同目录的 CLI；bin/akproxy-cli
;;; 是另一种薄 wrapper（只补 SSL_CERT_DIR）。
;;;
;;; 依赖：readelf -d 的 NEEDED 直接是 libgtk-4.so.1、libwebkitgtk-6.0.so.4、
;;; libjavascriptcoregtk-6.0.so.1、libsoup-3.0.so.0、libglib/gio/gobject、
;;; libX11.so.6（cgo 直接链接，不是 dlopen）。WebKit 的 HTTPS 走 GIO 模块
;;; （glib-networking），OAuth 的浏览器跳转走 PATH 里的 xdg-open。
;;;
;;; patchelf：85 MiB 的 Go PIE。基座 patchelf 阶段顺序是 --set-interpreter
;;; 先、--set-rpath 后，第二次 page-shift 会破坏映像 → 直接跑 SIGSEGV 139
;;; （2026-12-07 antigravity 同型实证）；整个阶段接管，先 --set-rpath 再
;;; --set-interpreter，RPATH 仍按基座口径覆盖全部 inputs 的 /lib。
;;;
;;; 应用内自动更新：Wails v3 updater 在启动时（version != dev）按偏好检查并
;;; 安装；DefaultAppPrefs 的 AutoCheck/AutoUpdate 默认都为 true
;;; （internal/desktop/prefs.go），且没有环境变量或命令行开关。store 只读 →
;;; 下载完也装不进去。wrapper 只在 $XDG_CONFIG_HOME/akproxy/app.json 缺失时
;;; 写一份 {"autoUpdate":false,"autoCheck":false}（已有用户配置不动；用户可在
;;; 「关于」页自己再开）。遥测：源码与二进制里都没有 telemetry/analytics 上报，
;;; 基座的通用关闭变量照常注入。
;;;
;;; 注意：上游 syncCLIInstall() 每次启动都调用 ApplyCLIInstall(true, ...)，
;;; 不看 cliEnabled 偏好（上游行为）：会向 ~/.local/bin/akproxy 复制一份 CLI，
;;; 并往 ~/.profile / ~/.bashrc 追加 PATH 标记段。
(define-public akproxy-bin
  (package
    (name "akproxy-bin")
      (version "1.0.4")
      (source
       (origin
         (method url-fetch)
         (uri (string-append
               "https://github.com/aghub-app/akproxy/releases/download/"
               "v" version "/akproxy-linux-amd64-full.tar.gz"))
         (sha256
          (base32 "0a84fnqd3lrq5pi6vz3qiglwvlr18k0fa5mpiv4ciz9d0q8vcgrg"))))
      (build-system binary-build-system)
      (arguments
       ;; 图标不存进本 channel：从上游仓库随版本 tag 的 build/appicon.png
       ;; 取一个独立 origin（不在 package source 里，guix refresh 只改
       ;; source 的 version/url/hash，不会改这里）。sha256 是 v1.0.0 的；
       ;; 上游换图标后版本更新会炸 hash 不匹配，届时重算这一个即可。
       (let ((icon
              (origin
                (method url-fetch)
                (uri (string-append
                      "https://raw.githubusercontent.com/aghub-app/akproxy/"
                      "v" version "/build/appicon.png"))
                (sha256
                 (base32
                  "0iqpwwdh08qsfn2svcg1jl2lpzjhnnz0hi0h0glvxbxf7g3a1gcc"))
                (file-name "akproxy.png"))))
         (list
          #:unpack-method 'gnu-unpack
        ;; tarball 根就是两个 ELF，没有顶层目录。
        #:install-plan
        #~'(("akproxy" "libexec/akproxy/")
            ("akproxy-cli" "libexec/akproxy/"))
        #:wrap? #f
        #:phases
        #~(modify-phases %standard-phases
            ;; 见包前 patchelf 注释：Go PIE 必须先 --set-rpath、后
            ;; --set-interpreter。
            (replace 'patchelf
              (lambda* (#:key inputs outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (patchelf (search-input-file inputs "bin/patchelf"))
                       (interpreter (search-input-file
                                     inputs "lib/ld-linux-x86-64.so.2"))
                       (rpath (let loop ((rest inputs) (acc '()))
                                (if (null? rest)
                                    (string-join (reverse acc) ":")
                                    (let* ((entry (car rest))
                                           (lib (and (pair? entry)
                                                     (string? (cdr entry))
                                                     (string-append
                                                      (cdr entry) "/lib"))))
                                      (loop (cdr rest)
                                            (if (and lib (file-exists? lib))
                                                (cons lib acc)
                                                acc)))))))
                  (for-each
                   (lambda (name)
                     (let ((file (string-append out "/libexec/akproxy/" name)))
                       (make-file-writable file)
                       (invoke patchelf "--set-rpath" rpath file)
                       (invoke patchelf "--set-interpreter" interpreter file)))
                   '("akproxy" "akproxy-cli")))))
            (add-after 'install 'install-launcher
              (lambda* (#:key inputs #:allow-other-keys)
                (let* ((out #$output)
                       (bin (string-append out "/bin"))
                       (sh (string-append (assoc-ref inputs "bash-minimal")
                                          "/bin/sh"))
                       (gtk (assoc-ref inputs "gtk"))
                       (webkitgtk (assoc-ref inputs "webkitgtk"))
                       (gsettings (assoc-ref inputs
                                             "gsettings-desktop-schemas"))
                       (glib-networking (assoc-ref inputs "glib-networking"))
                       (gdk-pixbuf (assoc-ref inputs "gdk-pixbuf"))
                       (xdg-utils (assoc-ref inputs "xdg-utils"))
                       (nss-certs (assoc-ref inputs "nss-certs"))
                       (fontconfig (assoc-ref inputs "fontconfig-minimal"))
                       (lib-path (string-join
                                  (map (lambda (label)
                                         (string-append
                                          (assoc-ref inputs label) "/lib"))
                                       '("glib" "gtk" "webkitgtk" "libsoup"
                                         "gdk-pixbuf" "glib-networking"
                                         "gcc:lib"))
                                  ":")))
                  (mkdir-p bin)
                  (with-output-to-file (string-append bin "/akproxy")
                    (lambda ()
                      (display (string-append "#!" sh "\n"))
                      ;; 应用内自动更新默认关闭（store 只读，升级归 Guix）：
                      ;; 只在该文件缺失时落一份关闭的默认值，已有配置不动。
                      (display
                       (string-append
                        "akproxy_cfg="
                        "\"${XDG_CONFIG_HOME:-$HOME/.config}/akproxy\"\n"))
                      (display "if [ ! -e \"$akproxy_cfg/app.json\" ]; then\n")
                      (display "  mkdir -p \"$akproxy_cfg\"\n")
                      (display
                       "  printf '%s\\n'")
                      (display
                       " '{\"autoUpdate\":false,\"autoCheck\":false}'")
                      (display " > \"$akproxy_cfg/app.json\"\n")
                      (display "fi\n")
                      (display
                       (string-append "export PATH=\"" xdg-utils "/bin"
                                      "${PATH:+:$PATH}\"\n"))
                      (display
                       (string-append
                        "export FONTCONFIG_FILE=\"${FONTCONFIG_FILE:-"
                        fontconfig "/etc/fonts/fonts.conf}\"\n"))
                      ;; XDG_DATA_DIRS 必须用 prefix 语义：精确替换会杀死
                      ;; gdk-pixbuf 的 loader/mime 解析。
                      (display
                       (string-append
                        "export XDG_DATA_DIRS=\"" out "/share:" gtk "/share:"
                        webkitgtk "/share:" gsettings "/share"
                        "${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}\"\n"))
                      (display
                       (string-append
                        "export GSETTINGS_SCHEMA_DIR=\""
                        gsettings "/share/glib-2.0/schemas"
                        "${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}\"\n"))
                      ;; WebKitGTK 的 libsoup TLS 走 GIO 模块。
                      (display
                       (string-append
                        "export GIO_EXTRA_MODULES=\"" glib-networking
                        "/lib/gio/modules"
                        "${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}\"\n"))
                      (display
                       (string-append
                        "export GUIX_GDK_PIXBUF_MODULE_FILES=\""
                        gdk-pixbuf "/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
                        "${GUIX_GDK_PIXBUF_MODULE_FILES:+:"
                        "$GUIX_GDK_PIXBUF_MODULE_FILES}\"\n"))
                      (display
                       (string-append
                        "export WEBKIT_EXEC_PATH=\"" webkitgtk
                        "/libexec/webkitgtk-6.0"
                        "${WEBKIT_EXEC_PATH:+:$WEBKIT_EXEC_PATH}\"\n"))
                      (display
                       (string-append
                        "export LD_LIBRARY_PATH=\"" out "/libexec/akproxy:"
                        lib-path
                        "${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"\n"))
                      (display
                       (string-append
                        "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-" nss-certs
                        "/etc/ssl/certs}\"\n"))
                      (display
                       (string-append "exec " out "/libexec/akproxy/akproxy \"$@\"\n"))))
                  (chmod (string-append bin "/akproxy") #o755)
                  (with-output-to-file (string-append bin "/akproxy-cli")
                    (lambda ()
                      (display (string-append "#!" sh "\n"))
                      (display
                       (string-append
                        "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-" nss-certs
                        "/etc/ssl/certs}\"\n"))
                      (display
                       (string-append "exec " out
                                      "/libexec/akproxy/akproxy-cli \"$@\"\n"))))
                  (chmod (string-append bin "/akproxy-cli") #o755))))
            (add-after 'install-launcher 'install-desktop
              (lambda _
                (let ((apps (string-append #$output "/share/applications")))
                  (mkdir-p apps)
                  (make-desktop-entry-file
                   (string-append apps "/akproxy.desktop")
                   #:name "akproxy"
                   #:type "Application"
                   #:comment #$(package-synopsis this-package)
                   #:exec (string-append #$output "/bin/akproxy")
                   #:icon "akproxy"
                   #:categories '("Development" "Network")
                   #:startup-w-m-class "akproxy"))))
            (add-after 'install-desktop 'install-icon
              (lambda _
                ;; 上游 appicon.png 是 1024×1024，hicolor 里对应
                ;; 512x512@2（2x 缩放）目录。
                (let ((dir (string-append #$output
                                          "/share/icons/hicolor/512x512@2/apps")))
                  (mkdir-p dir)
                  (copy-file #$icon (string-append dir "/akproxy.png")))))))))
      (inputs
       `(("bash-minimal" ,bash-minimal)
         ("fontconfig-minimal" ,fontconfig)
         ("gcc:lib" ,gcc "lib")
         ("gdk-pixbuf" ,gdk-pixbuf)
         ("glib" ,glib)
         ("glib-networking" ,glib-networking)
         ("glibc" ,glibc)
         ("gsettings-desktop-schemas" ,gsettings-desktop-schemas)
         ("gtk" ,gtk)
         ("libsoup" ,libsoup)
         ("libx11" ,libx11)
         ("nss-certs" ,nss-certs)
         ("webkitgtk" ,webkitgtk)
         ("xdg-utils" ,xdg-utils)))
      (properties `((upstream-name . "akproxy")))
      (home-page "https://github.com/aghub-app/akproxy")
      (synopsis "Local proxy sharing AI subscriptions with OpenAI-compatible tools")
      (description
       "akproxy is a desktop local proxy that lets tools speaking only the
OpenAI API use existing subscriptions for Codex, Claude, Gemini, Kimi,
Grok and Devin.  It signs in to each provider in the browser, runs a
proxy on @code{127.0.0.1:8317}, and gives coding tools one base URL and
client key; configuration and accounts live in @file{~/.config/akproxy}.
This package installs the prebuilt x86_64 Linux release with the desktop
application and its @command{akproxy-cli} companion.  On first start it
writes default settings with automatic update checks off (Guix manages
upgrades) and installs the @command{akproxy} command to
@file{~/.local/bin}.")
      (license (license:nonfree "https://github.com/aghub-app/akproxy"))
      (supported-systems '("x86_64-linux"))))
