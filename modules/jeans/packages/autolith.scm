;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans packages autolith)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages gcc)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages nss)
  #:use-module (gnu packages tls)
  #:use-module (gnu packages version-control)
  #:use-module (gnu packages virtualization)
  #:use-module (jeans build-system binary)
  #:use-module (jeans telemetry))

;;; Autolith: self-modifying Common Lisp agent (terminal UI).
;;;
;;; 源码包留存四准则核对（2026-12-17，0.77.1）：上游有各平台预编译
;;; release（GitHub release 每天多次发版）、非本通道维护者 fork、源码构建
;;; 需要 SBCL 2.6.4+、Rust、CMake、OpenSSL、Bubblewrap 以及 140 个锁定的
;;; Common Lisp 依赖（其中 49 个仓库不在 Guix），编译代价不满足「小而快」，
;;; 上游产物也不比源码构建更小。四条均不满足，按规则只提供预编译 -bin。
;;;
;;; 发行包形态（x86_64-linux glibc 归档）：自带 SBCL runtime、SBCL 源码、
;;; 带 .git 与 .qlot 的完整源码树、libfff_c/libcolorlisp-tree-sitter 原生库、
;;; 沙箱 helper。首次启动会把 .qlot 依赖复制到 XDG cache，并用自带 SBCL
;;; 编译 recovery/active core 到 XDG data（因此安装树必须保持完整且只读）。
;;; 根目录发行的 bin/autolith 在非 releases/<tag> 布局下拒绝 update（无自
;;; 更新），uninstall 只删用户数据/缓存并尝试删除只读的安装树。
;;;
;;; 打包要点：
;;; - 整个归档装到 lib/autolith/（保留发行包的自定位布局，避免 -bin 记号
;;;   渗进上游读取的路径），入口 bin/autolith、bin/autolithd 是手写 wrapper。
;;; - wrapper 补齐运行期依赖：bash、用到的 GNU 工具、git-minimal、bubblewrap、
;;;   openssl（CFFI 按裸 soname 加载 libssl/libcrypto，靠 patchelf 的新 RPATH
;;;   解析）与 glibc（ldd），并注入 DO_NOT_TRACK=1 等遥测/自更新默认关闭
;;;   变量、SSL_CERT_DIR、GIT_CONFIG safe.directory（store 内的 .git 归 root）。
;;; - 官方 launcher 用 `ldd /bin/sh` 探测宿主 libc；改成 `$BASH`，避免没有
;;;   /bin/sh 的 Guix 宿主误判。
;;; - patch-source-shebangs 会改写受 git 跟踪的脚本；安装后删掉原 .git，按
;;;   固定日期重建单 commit 的仓库（git add --force 保留 .qlot，恢复用的
;;;   git clone 需要它），使 source-clean-p 为真且索引无需刷新。

(define-public autolith-bin
  (package
    (name "autolith-bin")
    (version "0.78.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/lambda-symbolics/autolith/releases/download/"
             "v" version "/autolith-v" version "-x86_64-linux.tar.gz"))
       (sha256
        (base32 "1s8zsdz6zz4bx9hpyr1nvnga4vps0z64kqqry4mqqnglxl9bjqgh"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:app-dir "autolith"
      #:install-plan #~'(("./" "lib/autolith/"))
      #:patchelf-plan
      #~'("lib/autolith/libexec"
           "lib/autolith/lib"
           "lib/autolith/runtime")
      #:wrap? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'patch-release-launchers
            (lambda _
              ;; 归档里的目录权限是 555，substitute*/patch-shebang 都要在
              ;; 目录内建临时文件；先把整棵树的目录与文件改为可写。
              (for-each (lambda (file)
                          (if (file-is-directory? file)
                              (chmod file #o755)
                              (make-file-writable file)))
                        (find-files "." #:directories? #t))
              ;; 只改根目录发行 launcher（lib/autolith/bin）；内层源码树里的
              ;; bin/autolith 是另一套 launcher，没有这段 libc 探测。
              (let ((update-advice
                     (string-append
                      "only the selected packaged release can update itself. "
                      "Run the installed autolith command.")))
                (substitute* (list "bin/autolith" "bin/autolithd")
                  (("ldd /bin/sh")
                   "ldd \"${BASH:-/bin/sh}\"")
                  ((update-advice)
                   "Autolith is updated through Guix; upgrade the package instead.")))))
          (add-after 'install 'install-launchers
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (bin (string-append out "/bin"))
                     (source-root
                      (string-append out "/lib/autolith/libexec/autolith"))
                     (cert-dir
                      (string-append (assoc-ref inputs "nss-certs")
                                     "/etc/ssl/certs"))
                     (path
                      (string-join
                       (map (lambda (label)
                              (string-append (assoc-ref inputs label) "/bin"))
                            '("bash-minimal" "coreutils-minimal" "grep" "sed"
                              "findutils" "tar" "gzip" "diffutils"
                              "git-minimal" "bubblewrap" "procps"
                              "which" "glibc" "openssl"))
                       ":"))
                     (case-line
                      (string-append
                       "case $git_config_count in "
                       "''|*[!0-9]*) git_config_count=0 ;; esac~%"))
                     (key-line
                      (string-append
                       "export \"GIT_CONFIG_KEY_$git_config_count"
                       "=safe.directory\"~%")))
                (mkdir-p bin)
                (for-each
                 (lambda (name)
                   (let ((wrapper (string-append bin "/" name))
                         (real (string-append out "/lib/autolith/bin/" name)))
                     (call-with-output-file wrapper
                       (lambda (port)
                         (format port "#!~a/bin/bash~%"
                                 (assoc-ref inputs "bash-minimal"))
                         (display #$(telemetry-off-shell-snippet) port)
                         (display #$(telemetry-off-shell-snippet
                                     #:variables %update-optout-variables)
                                  port)
                         (format port "export PATH=\"~a${PATH:+:$PATH}\"~%"
                                 path)
                         (format port
                                 "export SSL_CERT_DIR=\"${SSL_CERT_DIR:-~a}\"~%"
                                 cert-dir)
                         (format port "export GIT_OPTIONAL_LOCKS=0~%")
                         (format port
                                 "git_config_count=${GIT_CONFIG_COUNT:-0}~%")
                         (format port case-line)
                         (format port key-line)
                         (format port
                                 "export \"GIT_CONFIG_VALUE_$git_config_count=~a\"~%"
                                 source-root)
                         (format port
                                 "git_config_count=$((git_config_count + 1))~%")
                         (format port key-line)
                         (format port
                                 "export \"GIT_CONFIG_VALUE_$git_config_count=~a/.git\"~%"
                                 source-root)
                         (format port
                                 "export GIT_CONFIG_COUNT=$((git_config_count + 1))~%")
                         (format port "exec \"~a\" \"$@\"~%" real)))
                     (chmod wrapper #o555)))
                 '("autolith" "autolithd")))))
          (add-after 'compress-documentation 'refresh-source-provenance
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (source-root
                      (string-append out "/lib/autolith/libexec/autolith"))
                     (git (string-append (assoc-ref inputs "git-minimal")
                                         "/bin/git")))
                (delete-file-recursively (string-append source-root "/.git"))
                (setenv "GIT_CONFIG_NOSYSTEM" "1")
                (invoke git "init" "--quiet" "--template="
                        "--initial-branch=master" source-root)
                (invoke git "-C" source-root "config" "user.name"
                        "Autolith Guix build")
                (invoke git "-C" source-root "config" "user.email"
                        "guix-build@localhost")
                (invoke git "-C" source-root "config" "gc.auto" "0")
                (invoke git "-C" source-root "config"
                        "maintenance.auto" "false")
                (invoke git "-C" source-root "add" "--all" "--force")
                (setenv "GIT_AUTHOR_DATE" "2000-01-01T00:00:00Z")
                (setenv "GIT_COMMITTER_DATE" "2000-01-01T00:00:00Z")
                (invoke git "-C" source-root "-c" "commit.gpgsign=false"
                        "commit" "--quiet" "--message" "Autolith source")
                (delete-file (string-append source-root "/.git/index"))
                (invoke git "-C" source-root "read-tree" "HEAD")
                (invoke git "-C" source-root "gc" "--quiet"
                        "--prune=now")))))))
    (inputs
     `(("bash-minimal" ,bash-minimal)
       ("bubblewrap" ,bubblewrap)
       ("coreutils-minimal" ,coreutils-minimal)
       ("diffutils" ,diffutils)
       ("findutils" ,findutils)
       ("gcc:lib" ,gcc "lib")
       ("git-minimal" ,git-minimal)
       ("glibc" ,glibc)
       ("grep" ,grep)
       ("gzip" ,gzip)
       ("nss-certs" ,nss-certs)
       ("openssl" ,openssl)
       ("procps" ,procps)
       ("sed" ,sed)
       ("tar" ,tar)
       ("which" ,which)
       ("zlib" ,zlib)))
    (properties `((upstream-name . "autolith")
                  (release-tag-prefix . "^v")))
    (home-page "https://github.com/lambda-symbolics/autolith")
    (synopsis "Self-modifying Common Lisp AI agent")
    (description
     "Autolith is a live, self-modifying Common Lisp agent.  It inspects and
modifies its own running code and state, retains durable conversations and
memory, coordinates persistent multi-agent channels, and extends itself through
tools, skills, MCP servers and editor integrations.  It runs in a terminal as
a REPL-style session; conversations and state live under the XDG directories.
This package provides the vendor's prebuilt x86_64 Linux release.  Updates are
owned by Guix; telemetry is off by default.")
    (license license:isc)
    (supported-systems '("x86_64-linux"))))
