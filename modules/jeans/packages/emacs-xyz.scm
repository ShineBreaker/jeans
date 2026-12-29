;;; SPDX-FileCopyrightText: 2026 Andrew Tropin <andrew@trop.in>
;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (jeans packages emacs-xyz)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module (guix build-system cargo)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system emacs)
  #:use-module (guix build-system gnu)
  #:use-module (gnu packages)
  #:use-module (gnu packages backup)         ; libarchive (bsdtar for .zst deb)
  #:use-module (gnu packages base)           ; glibc
  #:use-module (gnu packages bash)
  #:use-module (gnu packages bootstrap)      ; glibc-dynamic-linker
  #:use-module (gnu packages elf)            ; patchelf
  #:use-module (gnu packages fontutils)      ; fontconfig, freetype
  #:use-module (gnu packages gawk)           ; gawk (neovm-core generates Lisp)
  #:use-module (gnu packages pkg-config)     ; pkg-config (-sys crates)
  #:use-module (gnu packages rust)           ; rust (cargo-build-system)
  #:use-module (gnu packages texinfo)        ; makeinfo, install-info
  #:use-module (gnu packages vulkan)         ; vulkan-loader (dlopen'd by wgpu)
  #:use-module (gnu packages freedesktop)    ; wayland (libwayland-*)
  #:use-module (gnu packages gcc)            ; gcc "lib"
  #:use-module (gnu packages ghostscript)    ; lcms (liblcms2)
  #:use-module (gnu packages gl)             ; mesa (libEGL)
  #:use-module (gnu packages glib)           ; glib (libglib/gobject/gio)
  #:use-module (gnu packages gstreamer)      ; gstreamer, gst-plugins-base
  #:use-module (gnu packages ncurses)        ; ncurses (libtinfo)
  #:use-module (gnu packages compression)    ; zlib
  #:use-module (gnu packages curl)           ; curl
  #:use-module (gnu packages version-control) ; git (emacs-superchat tests)
  #:use-module (gnu packages xdisorg)        ; libxkbcommon
  #:use-module (gnu packages xorg)           ; libx11, libxi, libxcursor
  #:use-module (gnu packages zig)
  #:use-module (gnu packages emacs)
  #:use-module (gnu packages emacs-xyz)
  #:use-module (gnu packages emacs-build)
  #:use-module (jeans build-system binary)
  #:use-module (jeans packages tools)          ; agenote (propagated by emacs-agenote)
  #:use-module ((guix licenses) #:prefix license:))

;; Ghostel vendors ghostty and uucode as build-time git sources.  Earlier
;; revisions inlined these origins inside a (let*) wrapping the package
;; body, which confuses scripts/check-updates/update_versions.py: its
;; r"\\(uri\s+(.+?)\)\s+\\(sha256" regex picks up the inner ghostty
;; origin as if it were the package source.  Hoisting the supporting
;; origins to module top level keeps the emacs-ghostel package definition
;; block free of nested (origin ...) forms.
(define %ghostel-patches
  (map canonicalize-path
       (search-patches "jeans/patches/emacs-ghostel-build.zig.patch")))

(define %ghostel-ghostty-patches
  (map canonicalize-path
       (search-patches
        "jeans/patches/emacs-ghostel-ghostty-build.zig.zon.patch"
        "jeans/patches/emacs-ghostel-ghostty-exe.zig.patch"
        "jeans/patches/emacs-ghostel-ghostty-bench.zig.patch"
        "jeans/patches/emacs-ghostel-ghostty-framedata.zig.patch"
        "jeans/patches/emacs-ghostel-ghostty-resources.zig.patch")))

(define %ghostel-ghostty-translate-c-source
  (origin
    (method url-fetch)
    (uri (string-append
          "https://codeberg.org/vancluever/translate-c/archive/"
          "4e879eb8aba615de112eabd1231ea6e01920cead.tar.gz"))
    (sha256
     (base32 "01ysbvxc4zkl3xzlcqpizpqzdg1h2ay3lp926l7bzcz8lg3gbc4g"))))

(define %ghostel-ghostty-aro-source
  (origin
    (method url-fetch)
    (uri (string-append
          "https://github.com/vancluever/arocc/archive/"
          "f97cdfc3779aec4b242299e2fc9a1c828c3547c6.tar.gz"))
    (sha256
     (base32 "113pkbzbfbsgfzbqxjmdcfw7hp053x35xp7pda7524jv2fwwmj22"))))

;; google/wuffs snapshot vendored by ghostty via deps.files.ghostty.org
;; (pkg/wuffs fetches it lazily, but the lazyDependency calls inside
;; pkg/wuffs/build.zig run while the libvt build graph is constructed,
;; so the sandbox needs local copies).
(define %ghostel-ghostty-wuffs-source
  (origin
    (method url-fetch)
    (uri "https://deps.files.ghostty.org/wuffs-7411f488fe2e2c205c3d3b3d28638b7356522930.tar.gz")
    (sha256
     (base32 "074sf6lv4x13c4s5wb24lq4nij057cp5pr32dhfnb23rdws7v1qp"))))

(define %ghostel-ghostty-pixels-source
  (origin
    (method url-fetch)
    (uri "https://deps.files.ghostty.org/pixels-12207ff340169c7d40c570b4b6a97db614fe47e0d83b5801a932dcd44917424c8806.tar.gz")
    (sha256
     (base32 "06pi3f3lhyxfzczhwrc2b4n0jhhzydbz96qlpw12a24is0b3ps2m"))))

(define %ghostel-ghostty-source
  (let ((commit "a2e440396403385680008e456a741a7776091412"))
    (origin
      (method url-fetch)
      (uri (string-append
             "https://github.com/ghostty-org/ghostty"
             "/archive/" commit ".tar.gz"))
      (sha256
       (base32 "1h99v4agc1451ynf2f1kb3hk4yw2h6lmngig1pg9cqigpdvs86c1"))
      (patches %ghostel-ghostty-patches))))

;; uucode is pinned to the exact revision ghostty's build.zig.zon vendors
;; (9d555245 since the ghostty a2e44039 pin used by ghostel 0.58.0).  Its
;; build.zig targets the zig 0.16 API (minimum_zig_version 0.16.0).
(define %ghostel-uucode-source
  (origin
    (method url-fetch)
    (uri (string-append
          "https://github.com/jacobsandlund/uucode/archive/"
          "9d55524551411b493cca41ca06363625d90aff1e.tar.gz"))
    (sha256
     (base32 "0cjisajgfffidgh2rdszbhm42v8cbqvki2zkppymsv1crd1kblk8"))))

(define-public emacs-ghostel
  (package
    (name "emacs-ghostel")
    (version "0.59.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/dakra/ghostel")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1rfs5jd2xgpilh9xv9mpjpqn7b71iixkgbnpmqi3nwzb8dz0rqnm"))
       (patches %ghostel-patches)))
      (build-system emacs-build-system)
      (arguments
       (list
        #:lisp-directory "lisp"
        #:tests? #f
        ;; 'redirect-ghostty-dependency' rewrites build.zig.zon in Scheme
        ;; using read-string (ice-9 rdelim) and regexp-substitute/global
        ;; (ice-9 regex).  emacs-build-system's default #:modules only
        ;; imports them privately, so the free variables are unbound in the
        ;; builder's (guile-user).  Add the modules explicitly.
        #:modules '((guix build emacs-build-system)
                    (guix build utils)
                    (ice-9 rdelim)
                    (ice-9 regex))
        #:phases
        #~(modify-phases %standard-phases
            (delete 'patch-el-files)
            ;; The Zig-built native module links against system libraries
            ;; and zig cache paths that don't satisfy Guix's RUNPATH
            ;; validator.  Disable the check rather than patch the build.
            (delete 'validate-runpath)
            (add-after 'unpack 'redirect-ghostty-dependency
              (lambda _
                ;; emacs-build-system 'unpack chdirs into 'lisp-directory,
                ;; so the source root is one level up.  Rewrite the
                ;; .ghostty dependency in build.zig.zon to point at the
                ;; ./deps/ghostty directory we populate below, so the build
                ;; never touches the network.  We do this in scheme by
                ;; rewriting the file rather than using a patch file
                ;; because the ghostty URL/hash inside the dependency
                ;; block changes between ghostel releases (e.g. 0.39.0 ->
                ;; 0.41.0) and a context-sensitive patch would need to be
                ;; regenerated for every bump.  substitute* is line-based
                ;; so it cannot collapse the four-line .url/.hash block
                ;; into the single-line .path form on its own.
                (let* ((source-root (dirname (getcwd)))
                       (zon (string-append source-root "/build.zig.zon"))
                       (original (with-input-from-file zon
                                   (lambda () (read-string)))))
                  ;; Replace the entire .ghostty dependency block (canonical
                  ;; multi-line .url/.hash form) with a single .path entry
                  ;; that points at the ./deps/ghostty directory populated in
                  ;; the next phase.  The block looks like:
                  ;;   .ghostty = .{
                  ;;       .url = "...tar.gz",
                  ;;       .hash = "...",
                  ;;   },
                  ;; so anchor on ".ghostty = .{" and consume up to and
                  ;; including the matching "}," (the first one after the
                  ;; opening brace, since ghostty has no nested braces here).
                  (let* ((pattern
                          "        \\.ghostty = \\.\\{[^}]+\\},")
                         (rewritten
                          (regexp-substitute/global #f pattern original
                            'pre
                            "        .ghostty = .{ .path = \"./deps/ghostty\" },"
                            'post)))
                    (call-with-output-file zon
                      (lambda (port) (display rewritten port)))))))
            (add-after 'redirect-ghostty-dependency 'unpack-zig-dependencies
              (lambda _
                (let* ((source-root (dirname (getcwd)))
                       (deps (string-append source-root "/deps")))
                  (setenv "GUIX_GHOSTEL_SOURCE_ROOT" source-root)
                  (mkdir-p deps)
                  ;; url-fetch origins are stored as tarballs; extract them
                  ;; rather than copy-recursively (which would copy the file as-is).
                  (let ((ghostty-dir (string-append deps "/ghostty")))
                    (mkdir-p ghostty-dir)
                    (invoke "tar" "xf" #$%ghostel-ghostty-source
                            "-C" ghostty-dir "--strip-components=1"))
                  (let ((uucode-dir (string-append deps "/uucode")))
                    (mkdir-p uucode-dir)
                    (invoke "tar" "xf" #$%ghostel-uucode-source
                            "-C" uucode-dir "--strip-components=1"))
                  ;; Since ghostty pin 0c2a290d, pkg/translate-c is a wrapper
                  ;; package whose build.zig.zon vendors vancluever/translate-c
                  ;; via URL, which in turn vendors arocc via URL.  Populate
                  ;; deps/translate-c and deps/aro and rewrite the wrapper's
                  ;; dependency to local paths (the rewrite must run before
                  ;; zig parses the dependency tree).
                  (let ((tc-dir (string-append deps "/translate-c")))
                    (mkdir-p tc-dir)
                    (invoke "tar" "xf" #$%ghostel-ghostty-translate-c-source
                            "-C" tc-dir "--strip-components=1")
                    (let ((aro-dir (string-append deps "/aro")))
                      (mkdir-p aro-dir)
                      (invoke "tar" "xf" #$%ghostel-ghostty-aro-source
                              "-C" aro-dir "--strip-components=1"))
                    (let ((wuffs-dir (string-append deps "/wuffs")))
                      (mkdir-p wuffs-dir)
                      (invoke "tar" "xf" #$%ghostel-ghostty-wuffs-source
                              "-C" wuffs-dir "--strip-components=1"))
                    (let ((pixels-dir (string-append deps "/pixels")))
                      (mkdir-p pixels-dir)
                      (invoke "tar" "xf" #$%ghostel-ghostty-pixels-source
                              "-C" pixels-dir "--strip-components=1"))
                    ;; translate-c vendors arocc via URL; point it at the
                    ;; local deps/aro copy the same way.
                    (substitute* (string-append tc-dir "/build.zig.zon")
                      (("\\.url = \"https://github\\.com/vancluever/arocc/archive/[^\"]*\"")
                       ".path = \"../aro\"")
                      (("\\.hash = \"aro-0.0.0-JSD1Qk6lNgDdcDV4Vh7Sfy-34m2TluIVOdPzMmj_0BjX\",")
                       "")))
                  (for-each make-file-writable
                            (find-files deps #:directories? #t)))))
            (add-after 'unpack-zig-dependencies 'patch-guix-specific-shell-paths
              (lambda _
                ;; Keep local /bin/sh references patched to the store, but
                ;; do not leak store paths into remote TRAMP and Docker hosts.
                (substitute* "ghostel.el"
                  (("\\(\"docker\" \"[^\"]*/bin/sh\"\\)")
                   "(\"docker\" \"/bin/sh\")")
                  (("\\(list \"([^\"]*/bin/sh)\" \"-c\"" _ shell)
                   (string-append
                    "(list (if remote-p \"/bin/sh\" \""
                    shell "\") \"-c\"")))))
            (add-after 'unpack-zig-dependencies 'build-native-module
              (lambda* (#:key outputs inputs #:allow-other-keys)
                ;; zig build must run from the source root where build.zig
                ;; lives; phases other than 'unpack see cwd under the
                ;; lisp directory or the ELPA install directory, so read
                ;; the source root that 'unpack-zig-dependencies stashed.
                (let* ((out (assoc-ref outputs "out"))
                       (root (getenv "GUIX_GHOSTEL_SOURCE_ROOT")))
                  (with-directory-excursion root
                    (mkdir-p "zig-cache/global")
                    (mkdir-p "zig-cache/local")
                    (setenv "HOME" root)
                    (setenv "EMACS_INCLUDE_DIR"
                            (string-append (assoc-ref inputs "emacs")
                                           "/include"))
                    (setenv "ZIG_GLOBAL_CACHE_DIR"
                            (string-append root "/zig-cache/global"))
                    (setenv "ZIG_LOCAL_CACHE_DIR"
                            (string-append root "/zig-cache/local"))
                    (invoke "zig" "build" "install"
                            "--prefix" out
                            "-Doptimize=ReleaseFast"
                            "-Dcpu=baseline")))))
            (add-after 'install 'install-resources
              (lambda* (#:key outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (root (getenv "GUIX_GHOSTEL_SOURCE_ROOT"))
                       (elpa-dir (elpa-directory out)))
                  (copy-recursively (string-append root "/etc")
                                    (string-append elpa-dir "/etc"))
                  ;; Since 0.42.0 ghostel's build.zig installs the native
                  ;; module via addInstallFile(lib.getEmittedBin(),
                  ;; moduleOutputName(target_os)) — i.e. directly to
                  ;; $out/ghostel-module.so (no 'lib/' prefix, no 'lib' soname
                  ;; prefix).  The version sidecar is likewise written by
                  ;; build.zig to $out/ghostel-module.version.  ghostel--load-
                  ;; module (ghostel-module-install.el) looks both up with
                  ;; (expand-file-name "ghostel-module" module-file-suffix)
                  ;; inside the ELPA directory, so relocate them there.  The
                  ;; pre-0.42 layout ($out/lib/libghostel-module.so produced by
                  ;; installArtifact) no longer exists.
                  (copy-file (string-append out "/ghostel-module.so")
                             (string-append elpa-dir "/ghostel-module.so"))
                  (copy-file (string-append out "/ghostel-module.version")
                             (string-append elpa-dir
                                            "/ghostel-module.version"))))))))
      (native-inputs (list zig-0.16))
      (home-page "https://github.com/dakra/ghostel")
      (synopsis "Terminal emulator powered by libghostty")
      (description
       "Ghostel is an Emacs terminal emulator powered by @code{libghostty-vt},
the VT engine from Ghostty.  It uses a native Zig dynamic module for terminal
state and rendering, while Emacs Lisp manages buffers, processes, keymaps,
shell integration, and user commands.")
      (license (list license:gpl3+
                     license:expat
                     license:asl2.0
                     license:unicode))))
;; Emacs plugins previously lived in tools.scm; migrated here so all
;;; emacs-* packages share one definition file.

(define-public emacs-msgu
  (package
    (name "emacs-msgu")
    (version "0.1.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/jcs-elpa/msgu")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "15brivkix3q0q32q8c3byzy7rl1x6zlgwkvz6ydx2dpyfpb1wyr6"))))
    (build-system emacs-build-system)
    (arguments
     (list #:tests? #f))
    (home-page "https://github.com/jcs-elpa/msgu")
    (synopsis "Utility functions for message output in Emacs")
    (description
     "msgu provides utility functions to help with outputting messages in Emacs.
It includes macros for silencing messages, preserving colored output in the
*Messages* buffer, and helper functions for sleep/sit-for with defaults.")
    (license license:gpl3+)))

(define-public emacs-ellsp
  (package
    (name "emacs-ellsp")
    (version "0.2.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/elisp-lsp/Ellsp")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "11jhr241rv0b4v6lw4532nps3c3izq62c0hf8h78d5ijwhyknlr6"))))
    (build-system emacs-build-system)
    (arguments
     (list #:tests? #f))
    (propagated-inputs
     (list emacs-lsp-mode
           emacs-company
           emacs-dash
           emacs-s
           emacs-msgu
           emacs-log4e))
    (home-page "https://github.com/elisp-lsp/Ellsp")
    (synopsis "Elisp Language Server Protocol server (Emacs backend)")
    (description
     "Ellsp is a Language Server Protocol (LSP) server for Emacs Lisp.
This package provides the Emacs Lisp backend that implements completion,
hover, signature help, and code actions for Elisp files via the LSP protocol.
It requires lsp-mode, company, and several utility libraries to function.")
    (properties `((accept-pre-releases? . #t)))
    (license license:gpl3+)))

(define-public ellsp-bin
  (package
    (name "ellsp-bin")
    (version "0.2.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/elisp-lsp/Ellsp/releases/download/"
             version "/ellsp_linux-x64.tar.gz"))
       (sha256
        (base32 "15ra839lvab22dm135swygn2v4l1ib4li52p0f7mh6y9yc5nbhaj"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan
      #~'(("ellsp" "libexec/ellsp/"))
      #:patchelf? #f
      #:wrap? #f
      #:modules '((guix build utils) (ice-9 format))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'make-binary-executable
            (lambda _
              (chmod (string-append #$output "/libexec/ellsp/ellsp") #o555)))
          (add-after 'make-binary-executable 'create-wrapper
            (lambda* (#:key inputs #:allow-other-keys)
              (let ((bin (string-append #$output "/bin"))
                    (libexec (string-append #$output "/libexec/ellsp/ellsp"))
                    (emacs-bin (search-input-file inputs "bin/emacs")))
                (mkdir-p bin)
                (call-with-output-file (string-append bin "/ellsp")
                  (lambda (port)
                    (format port
                            "#!~a/bin/sh\nexport ELLSP_EMACS=~a\nexec ~a \"$@\"\n"
                            #$(this-package-input "bash-minimal")
                            emacs-bin
                            libexec)))
                (chmod (string-append bin "/ellsp") #o755)))))))
    (inputs (list bash-minimal))
    (propagated-inputs
     (list emacs emacs-ellsp))
    (home-page "https://github.com/elisp-lsp/Ellsp")
    (synopsis "Elisp Language Server Protocol server")
    (description
     "Ellsp is a Language Server Protocol (LSP) server for Emacs Lisp.
It consists of a Node.js proxy that communicates with LSP clients via
stdin/stdout, and an Emacs Lisp backend that provides completion, hover,
signature help, and code actions for Elisp files.  This package provides
the prebuilt proxy binary.")
    (properties `((upstream-name . "ellsp") (accept-pre-releases? . #t)))
    (license license:gpl3+)
    (supported-systems '("x86_64-linux"))))

;;; Eask: CLI tool for building, testing and managing Emacs packages.
;;;
;;; The upstream release is a statically linked ELF binary built with
;;; @yao-pkg/pkg (Node.js runtime embedded).  It internally locates Emacs
;;; via the EMACS or ELLSP_EMACS environment variable, or the system PATH.
;;;
;;; The binary ships with a bundled lisp/ directory used at runtime to
;;; locate Emacs Lisp scripts.  We install the binary to libexec/ and
;;; create a bin/ wrapper that sets EMACS to Guix's emacs.

(define-public eask-bin
  (package
    (name "eask-bin")
    (version "0.12.9")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/emacs-eask/cli/releases/download/"
             version "/eask_" version "_linux-x64.tar.gz"))
       (sha256
        (base32 "0nkdmiii8biyyfjzz9pg7w2l4jwb2dkkh7inaxa807af0in38rk3"))))
    (build-system binary-build-system)
    (arguments
     (list
      #:unpack-method 'gnu-unpack
      #:install-plan
      #~'(("eask" "libexec/eask/")
          ("lisp/" "libexec/eask/lisp/"))
      #:patchelf? #f
      #:wrap? #f
      #:modules '((guix build utils) (ice-9 format))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'back-to-root
            (lambda _
              ;; gnu unpack chdirs into first subdir (lisp/);
              ;; go back so we can access both eask binary and lisp/.
              (chdir "..")))
          (add-after 'install 'install-wrapper
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (libexec (string-append out "/libexec/eask"))
                     (emacs-bin (search-input-file inputs "bin/emacs")))
                (chmod (string-append libexec "/eask") #o555)
                (mkdir-p bin)
                (call-with-output-file (string-append bin "/eask")
                  (lambda (port)
                    (format port
                            "#!~a/bin/sh\nexport EMACS=~a\nexec ~a \"$@\"\n"
                            #$(this-package-input "bash-minimal")
                            emacs-bin
                            (string-append libexec "/eask"))))
                (chmod (string-append bin "/eask") #o755)))))))
    (inputs (list bash-minimal emacs))
    (propagated-inputs '())
    (properties `((upstream-name . "eask")))
    (home-page "https://github.com/emacs-eask/cli")
    (synopsis "CLI tool for building, testing and managing Emacs packages")
    (description
     "Eask is a CLI tool that helps you build, test, and manage Emacs packages.
It provides a consistent build environment regardless of your Emacs
configuration, supporting batch operations, linting, testing, and packaging
of Emacs Lisp projects.  This package provides the prebuilt binary release.")
    (license license:gpl3+)
    (supported-systems '("x86_64-linux"))))

;;; Neomacs (NEO Emacs) is a from-scratch reimplementation of an
;;; Emacs-like, programmable text editor in Rust.  Instead of the Emacs
;;; C engine, it runs Emacs Lisp on top of a Neovim-derived virtual
;;; machine (neovm).  The GUI is rendered with wgpu and the layout comes
;;; from a dedicated engine; it can also embed terminals (alacritty).
;;;
;;; This package wraps the official prebuilt Linux .deb, which since
;;; 0.0.16 ships the upstream FHS layout; we reproduce it verbatim
;;; (the deb's data.tar is zstd-compressed, hence libarchive's bsdtar):
;;;
;;;   out/bin/{neomacs,neomacsclient}        (patchelf'd real ELFs)
;;;   out/libexec/neomacs/<ver>/<triple>/    (PATH_EXEC, see below)
;;;     {neomacs-temacs,bootstrap-neomacs}
;;;     neomacs.pdump                        (dump image, copied as data)
;;;     (0.0.19 also shipped a third role binary, mock-display; the
;;;      0.0.20 deb dropped it, so the install list tracks upstream.)
;;;   out/share/neomacs/{lisp,etc,leim}      (runtime root)
;;;   out/share/applications/neomacs.desktop (shipped by upstream)
;;;   out/share/icons/hicolor/scalable/apps/neomacs.svg
;;;
;;; == Why the store layout needs no wrappers ==
;;;
;;; Every path is existence-probed against the canonicalized
;;; current_exe(), all in FHS shape:
;;;
;;;   * Runtime root (lisp/load/mod.rs runtime_root_candidates, gated on
;;;     a lisp/ + etc/ signature): exe-dir, exe-dir/..,
;;;     exe-dir/../share/neomacs, exe-dir/../Resources/neomacs.  With
;;;     bin/neomacs the third candidate hits <out>/share/neomacs.
;;;   * PATH_EXEC (system/path_exec/mod.rs path_exec_candidates):
;;;     exe-dir/libexec, then <prefix>/libexec/neomacs/<version>/<triple>
;;;     (archlib_relative_path; version and triple are baked in at
;;;     compile time from CARGO_PKG_VERSION/NEOVM_HOST_TRIPLE), then the
;;;     exe dir.  With bin/neomacs the second candidate hits our archlib.
;;;   * Dump image (lisp/load/mod.rs, GNU load_pdump's four rungs):
;;;     exe-sibling .pdump, fingerprinted exe-sibling,
;;;     PATH_EXEC/neomacs-<fingerprint>.pdump, PATH_EXEC/<exe-stem>.pdump
;;;     -- the deb's file name neomacs.pdump matches the last rung.
;;;
;;; The runtime mode derives from argv[0]'s basename
;;; (neomacs-bin/src/main.rs runtime_mode_from_program_name:
;;; neomacs-temacs / bootstrap-neomacs are the developer roles, anything
;;; else is the final run), so the ELFs must be installed under their
;;; real names -- which the upstream layout does anyway.
;;;
;;; == Runtime ELF dependencies ==
;;;
;;; readelf NEEDED: libtinfo.so.6, libstdc++.so.6, the GStreamer stack
;;; (see below), libfontconfig.so.1, libdbus-1.so.3 (since 0.0.19, see
;;; below), libz.so.1, libgcc_s.so.1, libm/libc.so.6.  libtinfo comes
;;; from a private ncurses variant -- see ncurses-tinfo-versioned below
;;; for why the stock one will not do.
;;;
;;; 0.0.18 re-introduced the GStreamer stack that 0.0.16 had dropped:
;;; NEEDED carries libgstreamer-1.0 (gstreamer) together with
;;; libgstpbutils-1.0/libgstvideo-1.0/libgstapp-1.0/libgstallocators-1.0
;;; (gst-plugins-base) and glib's libglib-2.0/libgobject-2.0/
;;; libgio-2.0.  They are hard NEEDED entries, so all three packages
;;; belong on RUNPATH or the loader refuses to start the binary.
;;;
;;; dlopen'd at runtime and therefore on RUNPATH: libwayland-client/
;;; libwayland-egl (Wayland), libX11.so.6 + libX11-xcb.so.1 (X11),
;;; libxkbcommon{,-x11}, libXi, libXcursor, libEGL.so.1 (mesa),
;;; liblcms2.so.2 (lcms subrs).
;;;
;;; == Emacs environment-variable migration (from gnu/packages/emacs.scm) ==
;;;
;;; The wrap-emacs-paths PATH/EMACSLOADPATH wrapping does not apply:
;;; there are no wrappers, and the built-in lisp/ tree is derived from
;;; the probed runtime root (GNU init_lread semantics).  The profile
;;; level search paths are declared below, mirroring emacs-minimal's
;;; native-search-paths minus EMACSNATIVELOADPATH (neomacs has no
;;; native-comp .eln output).
;;;
;;; == Guix package autoloads integration (share/neomacs/lisp) ==
;;;
;;; Guix' own Emacs builds carry site-start.el + guix-emacs.el inside
;;; the emacs package's profile; that profile never shows up in the
;;; EMACSLOADPATH roots a foreign binary sees, and neomacs has no
;;; compiled-in site-lisp of its own.  Left alone every Guix package's
;;; *-autoloads.el stays unloaded, so inits referencing autoloads-time
;;; symbols die (telega-prefix-map), and TREE_SITTER_GRAMMAR_PATH is
;;; never wired into treesit-extra-load-path.
;;;
;;; neomacs loads `site-run-file' ("site-start") from the load-path
;;; before early-init.el like GNU Emacs, and its runtime lisp tree
;;; share/neomacs/lisp is always on the built-in load-path -- so we
;;; install neomacs/site-start.el plus a verbatim guix-emacs.el right
;;; there.  site-start.el also defvars native-comp-eln-load-path,
;;; which 0.0.16's startup.el references without defining (only
;;; native-comp builds defvar it), breaking startup-redirect-eln-cache
;;; with void-variable, and calls guix-emacs-autoload-packages without
;;; NO-RELOAD so the subdirs.el files of co-installed packages get
;;; loaded (GNU Emacs scans them natively at startup, neomacs does
;;; not).  All of these no-op themselves once fixed upstream; see the
;;; removal conditions in neomacs/site-start.el.

;;; neomacs' ELF links against libtinfo.so.6 and requires the
;;; NCURSES6_TINFO_5.0.19991023 version node that upstream's Ubuntu build
;;; emits.  Guix's ncurses has --enable-widec but neither --with-termlib
;;; nor --with-versioned-syms: it ships no standalone libtinfo.so.6, and
;;; libncursesw.so.6 carries no tinfo version node at all -- symlinking it
;;; as libtinfo.so.6 (the GHC-bootstrap trick in haskell.scm) does resolve
;;; the symbols but the loader still prints "no version information
;;; available" on every start.  Build the Ubuntu configuration instead:
;;; the tinfo termlib split out, with symbol versioning enabled.
(define ncurses-tinfo-versioned
  (package
    (inherit ncurses)
    (name "ncurses-tinfo-versioned")
    (arguments
     (substitute-keyword-arguments (package-arguments ncurses)
       ((#:configure-flags flags)
        #~(cons* "--with-termlib=tinfo" "--with-versioned-syms" #$flags))))))

;;; NOTE: neomacs-bin 永不迁移到 binary-build-system：自定位二进制
;;; （按 current_exe/argv[0] 探测资源与运行模式，wrap 改名即破坏），且
;;; archlib 版本化布局 + local-file 输入需手写 phases，通用参数覆盖不了。

;; Upstream's neomacs.desktop has no MimeType= line at all (never had;
;; the etc/emacs*.desktop files it carries are GNU Emacs' own and stay
;; under share/neomacs/etc, not share/applications), so the desktop
;; database never lists NEO Emacs for any file type.  Register the same
;; set GNU Emacs' etc/emacs.desktop and etc/emacsclient.desktop do.
(define %emacs-desktop-mime-types
  (string-append
   "text/english;text/plain;text/x-makefile;text/x-c++hdr;text/x-c++src;"
   "text/x-chdr;text/x-csrc;text/x-java;text/x-moc;text/x-pascal;"
   "text/x-tcl;text/x-tex;application/x-shellscript;text/x-c;text/x-c++;"
   "x-scheme-handler/org-protocol;"))

(define-public neomacs-bin
  (package
    (name "neomacs-bin")
    (version "0.0.23")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/eval-exec/neomacs/releases/download/"
             "v" version "/neomacs_" version "_amd64.deb"))
       (sha256
        (base32 "1b8qwa209q3knl1vb3if2q2lld8y81p9yqwqxdzvd3xir0j59lj8"))))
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
              ;; .deb = ar archive: debian-binary, control.tar.zst,
              ;; data.tar.zst.  bsdtar handles both the ar wrapper and
              ;; the zstd payload in one go.
              (invoke "bsdtar" "xf" #$source)
              (invoke "bsdtar" "xf" "data.tar.zst")))
          (replace 'install
            (lambda* (#:key inputs #:allow-other-keys)
              (let* ((out #$output)
                     (bin (string-append out "/bin"))
                     (share (string-append out "/share/neomacs"))
                     ;; Upstream's archlib_relative_path(): version and
                     ;; target triple are baked into the binary at compile
                     ;; time, the directory must exist exactly there.
                     (archlib (string-append
                               out "/libexec/neomacs/" #$version
                               "/x86_64-unknown-linux-gnu"))
                     (deb-archlib (string-append
                                   "usr/libexec/neomacs/" #$version
                                   "/x86_64-unknown-linux-gnu"))
                     (ldso (string-append (assoc-ref inputs "glibc")
                                          #$(glibc-dynamic-linker)))
                     (patchelf-bin
                      (string-append (assoc-ref inputs "patchelf")
                                     "/bin/patchelf"))
                     ;; NOTE: assoc-ref (not this-package-input) is used for
                     ;; every input on purpose: for multi-output inputs such
                     ;; as ("gcc:lib" ,gcc "lib"), assoc-ref returns the store
                     ;; path of the *bound output* (the lib output), whereas
                     ;; #$(this-package-input ...) yields the package record and
                     ;; the gexp then dereferences its DEFAULT output (the gcc
                     ;; main output, which lacks libgcc_s.so.1).  This is the
                     ;; "gexp default-output" footgun documented in AGENTS.md.
                     (gcc-lib (string-append (assoc-ref inputs "gcc:lib") "/lib"))
                     (ncurses-lib
                      (string-append
                       (assoc-ref inputs "ncurses-tinfo-versioned") "/lib"))
                     ;; RPATH over every runtime library input; archlib
                     ;; (the PATH_EXEC directory) comes first.
                     ;;
                     ;; The GUI windowing/GPU stack (wayland, mesa,
                     ;; libxkbcommon, the X11 libs, lcms) does not appear in
                     ;; readelf NEEDED -- it is dlopen'd at runtime.  Putting
                     ;; it on RUNPATH lets dlopen find it, since the dynamic
                     ;; loader searches RUNPATH for dlopen too.
                     (rpath (string-join
                             (list archlib
                                   (string-append (assoc-ref inputs "glibc") "/lib")
                                   gcc-lib
                                   ncurses-lib
                                   (string-append
                                    (assoc-ref inputs "fontconfig-minimal") "/lib")
                                   (string-append (assoc-ref inputs "zlib") "/lib")
                                   (string-append (assoc-ref inputs "lcms") "/lib")
                                   (string-append
                                    (assoc-ref inputs "gst-plugins-base") "/lib")
                                   (string-append (assoc-ref inputs "gstreamer") "/lib")
                                   (string-append (assoc-ref inputs "glib") "/lib")
                                   (string-append (assoc-ref inputs "dbus") "/lib")
                                   (string-append (assoc-ref inputs "wayland") "/lib")
                                   (string-append
                                    (assoc-ref inputs "libxkbcommon") "/lib")
                                   (string-append (assoc-ref inputs "mesa") "/lib")
                                   (string-append (assoc-ref inputs "libx11") "/lib")
                                   (string-append (assoc-ref inputs "libxi") "/lib")
                                   (string-append
                                    (assoc-ref inputs "libxcursor") "/lib"))
                             ":")))
                ;; User-facing entry points: the real ELFs under their real
                ;; names (the runtime mode keys off argv[0]'s basename).
                (mkdir-p bin)
                (install-file "usr/bin/neomacs" bin)
                (install-file "usr/bin/neomacsclient" bin)
                ;; Architecture-dependent private directory (PATH_EXEC):
                ;; developer/role binaries plus the dump image.
                (mkdir-p archlib)
                (for-each
                 (lambda (f)
                   (install-file (string-append deb-archlib "/" f) archlib))
                 '("neomacs-temacs" "bootstrap-neomacs"))
                ;; neomacs.pdump is NOT executable; copy as data.
                (copy-file (string-append deb-archlib "/neomacs.pdump")
                           (string-append archlib "/neomacs.pdump"))
                ;; Runtime data tree (lisp, etc, leim).
                (mkdir-p share)
                (copy-recursively "usr/share/neomacs/." share)
                ;; Guix package autoloads integration -- see the comment
                ;; block above.  share/neomacs/lisp is on the built-in
                ;; load-path and `site-run-file' loads "site-start" from
                ;; there before early-init.el.  copy-file (not
                ;; install-file): store item basenames carry the hash,
                ;; and site-run-file looks the names up verbatim.
                (copy-file (assoc-ref inputs "site-start.el")
                           (string-append out "/share/neomacs/lisp/site-start.el"))
                (copy-file (assoc-ref inputs "guix-emacs.el")
                           (string-append out "/share/neomacs/lisp/guix-emacs.el"))
                ;; Desktop entry (shipped upstream; Exec repointed at the
                ;; store path) and SVG icon.
                (let ((apps (string-append out "/share/applications"))
                      (icons (string-append
                              out "/share/icons/hicolor/scalable/apps")))
                  (mkdir-p apps)
                  (copy-file "usr/share/applications/neomacs.desktop"
                             (string-append apps "/neomacs.desktop"))
                  (substitute* (string-append apps "/neomacs.desktop")
                    (("Exec=neomacs")
                     (string-append "Exec=" out "/bin/neomacs"))
                    (("Categories=Development;TextEditor;")
                     (string-append "Categories=Development;TextEditor;\n"
                                    "MimeType=" #$%emacs-desktop-mime-types)))
                  (mkdir-p icons)
                  (copy-file "usr/share/icons/hicolor/scalable/apps/neomacs.svg"
                             (string-append icons "/neomacs.svg")))
                ;; Patch every ELF: interpreter + RPATH.
                (for-each
                 (lambda (elf)
                   (invoke patchelf-bin "--set-interpreter" ldso elf)
                   (invoke patchelf-bin "--set-rpath" rpath elf))
                 (append
                  (map (lambda (f) (string-append bin "/" f))
                       '("neomacs" "neomacsclient"))
                  (map (lambda (f) (string-append archlib "/" f))
                       '("neomacs-temacs" "bootstrap-neomacs"))))))))))
    (native-inputs
     `(("libarchive" ,libarchive)
       ("patchelf" ,patchelf)
       ("site-start.el"
        ,(local-file (search-path %load-path
                                  "jeans/packages/neomacs/site-start.el")))
       ("guix-emacs.el"
        ,(local-file (search-path %load-path
                                  "jeans/packages/neomacs/guix-emacs.el")))))
    (inputs `(("glibc" ,glibc)
              ("gcc:lib" ,gcc "lib")
              ("ncurses-tinfo-versioned" ,ncurses-tinfo-versioned)
              ("fontconfig-minimal" ,fontconfig)
              ("zlib" ,zlib)
              ;; GUI windowing/GPU stack — not in readelf NEEDED; loaded via
              ;; dlopen by winit/wgpu at runtime, so they must be on RUNPATH.
              ("wayland" ,wayland)
              ("libxkbcommon" ,libxkbcommon)
              ("mesa" ,mesa)
              ("libx11" ,libx11)
              ("libxi" ,libxi)
              ("libxcursor" ,libxcursor)
              ;; dlopen'd by the lcms subrs.
              ("lcms" ,lcms)
              ;; GStreamer stack: hard NEEDED again since 0.0.18, after
              ;; having been dropped in 0.0.16.
              ;; 0.0.19 added libdbus-1.so.3 (GStreamer's GLib event loop
              ;; links it; a hard NEEDED entry, not a dlopen).
              ("gstreamer" ,gstreamer)
              ("gst-plugins-base" ,gst-plugins-base)
              ("glib" ,glib)
              ("dbus" ,dbus)))
    ;; Mirrors the native-search-paths of gnu/packages/emacs.scm's
    ;; emacs-minimal.  EMACSLOADPATH must point at share/emacs/site-lisp
    ;; -- the layout every Guix Emacs package (emacs-build-system)
    ;; installs to -- so that co-installed packages aggregate into
    ;; EMACSLOADPATH when neomacs enters a profile; together with the
    ;; subdirs.el handling in neomacs/site-start.el this makes `guix
    ;; install neomacs-bin emacs-FOO' work out of the box.  Neomacs' own
    ;; share/neomacs/lisp tree stays out of this: it is on the built-in
    ;; load-path already.  EMACSNATIVELOADPATH is intentionally omitted:
    ;; neomacs is a Rust reimplementation with no native-compilation
    ;; (.eln) output tree.
    (native-search-paths
     (list (search-path-specification
            (variable "EMACSLOADPATH")
            (files '("share/emacs/site-lisp")))
           (search-path-specification
            (variable "INFOPATH")
            (files '("share/info")))
           (search-path-specification
            (variable "TREE_SITTER_GRAMMAR_PATH")
            (files '("lib/tree-sitter")))))
    (properties `((upstream-name . "neomacs")))
    (home-page "https://github.com/eval-exec/neomacs")
    (synopsis "Extensible text editor built on Emacs Lisp and the Neovim VM")
    (description
     "Neomacs (NEO Emacs) is an extensible, programmable text editor written
in Rust.  Instead of the GNU Emacs C engine it runs Emacs Lisp on top of a
Neovim-derived virtual machine (neovm), and renders its GUI with wgpu and a
dedicated layout engine.  This package wraps the official prebuilt Linux
x86_64 release.")
    (license license:gpl3+)
    (supported-systems '("x86_64-linux"))))

;;; neomacs-next builds the same editor from source at a pinned upstream
;;; commit.  It sits beside neomacs-bin above: that one repackages the
;;; released .deb, this one compiles the tree the release is cut from and
;;; follows the development line between releases (`-next').
;;;
;;; == What the build does ==
;;;
;;; The checkout is not only Rust: lisp/, etc/ and leim/ (the runtime the
;;; dump loads) and the Texinfo sources are data committed to the repo.  The
;;; build is two stages, the same pair nix/package.nix runs:
;;;
;;;   cargo build --release -p neomacs --features neomacs/video
;;;   target/release/xtask fresh-build --release --skip-build
;;;
;;; The second stage byte-compiles the Lisp tree with the editor it just
;;; built, generates all 66 Info manuals and dumps neomacs.pdump, so the
;;; build executes its own product.  That is also why #:tests? is #f: the
;;; suites compare against a pinned GNU Emacs 31.0.90 oracle and drive real
;;; GUI sessions.  `smoke-test' runs the installed binary instead: --batch
;;; must load the Lisp tree and the dump from their installed paths.
;;;
;;; == The [patch.crates-io] forks ==
;;;
;;; Cargo.toml patches eight crates onto seven forked repositories (winit,
;;; wgpu, cosmic-text, freetype-sys, sctk-adwaita, zune-image, arboard).  In
;;; three of them (winit, wgpu, zune-image) the patched crates are workspace members
;;; rather than the repository root package, and crate-src? can only vendor a
;;; directory that is a package itself -- so the crates cannot be vendored
;;; individually: each checkout is an input and `patch-rust-forks' rewrites
;;; the git declarations to path dependencies inside it, from where the
;;; crates resolve their own path members (the helix-steel / flea pattern).
;;;
;;; == Differences from the release artifacts ==
;;;
;;; * freetype comes from the system, not the fork's bundled submodule.  The
;;;   release passes neomacs-layout-engine/freetype-bundled, which compiles
;;;   freetype2 from a git submodule; a Guix package links the packaged
;;;   freetype instead (freetype-sys probes pkg-config and asks for 24.3.18;
;;;   Guix's freetype 2.13.3 reports 26.2.20).
;;; * cargo-build-system deletes Cargo.lock and writes .cargo/config for the
;;;   vendored sources, but Cargo prefers the .cargo/config.toml the repo
;;;   ships and ignores .cargo/config entirely.  That file carries
;;;   CARGO_WORKSPACE_DIR (neovm-core/build.rs panics without it) and the
;;;   release link flags, so `merge-cargo-config' appends the vendored-source
;;;   stanzas to config.toml, exports the workspace root, and repeats the
;;;   flags in RUSTFLAGS -- which cargo-build-system sets, and an environment
;;;   RUSTFLAGS replaces target.<cfg>.rustflags wholesale.
;;; * LIBSQLITE3_SYS_USE_PKG_CONFIG is unset: cargo-build-system forces it on
;;;   for every package and it would link a system sqlite behind rusqlite's
;;;   `bundled' feature (upstream ships SQLite inside the binary).
;;;
;;; == Install layout ==
;;;
;;; Exactly what scripts/package-release.sh stages, because the binary probes
;;; for it (crates/neovm-core/src/emacs_core/system/path_exec):
;;;
;;;   bin/{neomacs,neomacsclient}
;;;   libexec/neomacs/<cargo version>/x86_64-unknown-linux-gnu/
;;;     {neomacs-temacs,bootstrap-neomacs,neomacs.pdump}
;;;   share/neomacs/{lisp,etc,leim,info}
;;;
;;; The version in the archlib path is the Cargo workspace version the binary
;;; was compiled with, read from the checkout at install time rather than
;;; taken from the Guix package version, so a refresh that bumps it cannot
;;; silently install the dump where the binary will not look.  The GUI/GPU
;;; libraries (wayland, mesa, xkbcommon, X11, lcms, Vulkan) are dlopen'd and
;;; never enter NEEDED, so `add-runtime-runpath' puts the runtime inputs'
;;; /lib on RUNPATH -- the same set neomacs-bin's install phase patches in.
;;;
;;; The autoloads integration (site-start.el + guix-emacs.el in
;;; share/neomacs/lisp) and the native-search-paths are shared with
;;; neomacs-bin; see the comment block above it.  GStreamer plugins are not
;;; wired into the package: like the release artifacts, video playback uses
;;; whatever the profile's GST_PLUGIN_SYSTEM_PATH provides.
(define %neomacs-next-base-version "0.0.22")

;; The Guix autoloads glue neomacs-bin ships (see its comment block), as one
;; directory input: cargo-build-system probes every non-directory input with
;; tar to decide whether it is a crate tarball, so the two .el files cannot
;; travel as individual plain files.
(define %neomacs-next-guix-elisp
  (local-file (dirname (search-path %load-path
                                    "jeans/packages/neomacs/site-start.el"))
              "neomacs-elisp"
              #:recursive? #t))

;; The seven forked repositories Cargo.toml patches crates onto, each at the
;; revision the source pins.  Labels are (git-file-name ...) values, which is
;; what `patch-rust-forks' looks up in INPUTS.  Upstream moved these forks
;; from the eval-exec to the neomacs-deps organization (2026-12-08).
(define %neomacs-next-winit-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/winit")
          (commit "a0985aeda26d95824a25a4d41e75affd88cf253d")))
    (file-name (git-file-name "winit" "0.31.0-beta.5"))
    (sha256
     (base32 "084qv7vma2jrbcxji2f71gcxa58wnslmbmv35zvlr4v33046hldc"))))

(define %neomacs-next-wgpu-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/wgpu")
          (commit "c77c2cc6480cb8f2b7f83174ad7404a3e5ba6073")))
    (file-name (git-file-name "wgpu" "30.0.1"))
    (sha256
     (base32 "0z82j5d2r4ax5lf1hw58h81m3w93ms7q9pl0h40279zfv7mycn2g"))))

(define %neomacs-next-cosmic-text-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/cosmic-text")
          (commit "4d03b839bfbaf87c1a8426059b17208826c88b7f")))
    (file-name (git-file-name "cosmic-text" "0.18.2"))
    (sha256
     (base32 "0zdh7gsr9b8ca652phcqd44rz7jkzga4gkwlzgc9qijq3md45r7c"))))

(define %neomacs-next-freetype-sys-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/freetype-sys")
          (commit "a4eb0a7cf08d9b503bda7d7261c97f8973d34bf1")))
    (file-name (git-file-name "freetype-sys" "0.23.0"))
    (sha256
     (base32 "01xqfgg3x6rkwrjix235872bllwqlgv6pi18a8cz62ynhqr573sa"))))

(define %neomacs-next-sctk-adwaita-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/sctk-adwaita")
          (commit "2cf76b09b5c2044305baa493d9929fe8d5a8856c")))
    (file-name (git-file-name "sctk-adwaita" "0.12.0"))
    (sha256
     (base32 "0wilj9009wl6fzjdgz9m5lgscvgghnv3xmbzmhp7cbk34f2s74nc"))))

(define %neomacs-next-zune-image-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/zune-image")
          (commit "39dd805e32d74b2092405b5da0bec86747f04e34")))
    (file-name (git-file-name "zune-image" "0.5.3"))
    (sha256
     (base32 "0pg75qp6h8zhwnxs8gw5lwp616akggcnx8argz3nj2nxbmxc7jnd"))))

;; New in a112f33: Cargo.toml patches arboard onto the neomacs-deps fork so
;; X11 clipboard ownership can be checked on the same connection.  It is a
;; single-crate repo, so the path dependency points at the checkout root.
(define %neomacs-next-arboard-fork
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/neomacs-deps/arboard")
          (commit "488ee7bb9d546f1e4d20eff8b3509115a742acaa")))
    (file-name (git-file-name "arboard" "3.7.0"))
    (sha256
     (base32 "14jv00mhkmyrakhak0dzs47lrr8qi9msm3nhhn37f1rnvg3a4plj"))))

;; The inputs whose /lib directories the built editor links, or dlopen's at
;; runtime; `add-runtime-runpath' puts exactly these on RUNPATH.  Keep in step
;; with the library entries of the INPUTS alist below.
(define %neomacs-next-runtime-libs
  '("gstreamer" "gst-plugins-base" "glib" "dbus" "fontconfig-minimal" "freetype"
    "ncurses" "zlib" "lcms" "mesa" "wayland" "libxkbcommon" "libx11"
    "libxi" "libxcursor" "vulkan-loader" "gcc:lib"))

(define-public neomacs-next
  (let ((commit "ab45257722ab742c5e88f4583649becad20c7e9c")
        (revision "1"))
    (package
      (name "neomacs-next")
      (version (git-version %neomacs-next-base-version revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/eval-exec/neomacs")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "0p9sy60fii8k1hvxjxkri1brnn0p9d24rw2n462py8i3qvag36v3"))))
      (build-system cargo-build-system)
      (arguments
       (list
        #:rust rust
        #:tests? #f
        #:install-source? #f
        ;; The Linux production capability from Cargo.toml's
        ;; [workspace.metadata.neomacs-production-capabilities]; the inline
        ;; browser (webview) is a macOS-only capability.
        #:features ''("neomacs/video")
        #:cargo-build-flags ''("--release")
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'patch-rust-forks
              (lambda* (#:key inputs #:allow-other-keys)
                ;; Cargo.toml's [patch.crates-io] points several crates at
                ;; forked repositories; turn each declaration into a path
                ;; dependency inside the matching checkout input.
                ;; 只锁仓库名、不锁 GitHub 组织：上游把这些 fork 从 eval-exec
                ;; 搬到了 neomacs-deps（2026-12-08），写死 org 会让 substitute
                ;; 静默落空，git 声明留在 Cargo.toml 里，--offline 直接失败。
                (define (fork label)
                  (assoc-ref inputs label))
                (define (rewrite crate repo path)
                  (substitute* "Cargo.toml"
                    (((string-append crate " = \\{ git = \"https://github.com/"
                                     "[^/\"]+/" repo "\","
                                     " rev = \"[0-9a-f]+\" \\}"))
                     (string-append crate " = { path = \"" path "\" }"))))
                (rewrite "winit" "winit"
                         (string-append (fork "winit-0.31.0-beta.5-checkout")
                                        "/winit"))
                (rewrite "sctk-adwaita" "sctk-adwaita"
                         (fork "sctk-adwaita-0.12.0-checkout"))
                (rewrite "wgpu-hal" "wgpu"
                         (string-append (fork "wgpu-30.0.1-checkout")
                                        "/wgpu-hal"))
                (rewrite "cosmic-text" "cosmic-text"
                         (fork "cosmic-text-0.18.2-checkout"))
                (rewrite "freetype-sys" "freetype-sys"
                         (fork "freetype-sys-0.23.0-checkout"))
                (rewrite "zune-jpeg" "zune-image"
                         (string-append (fork "zune-image-0.5.3-checkout")
                                        "/crates/zune-jpeg"))
                (rewrite "zune-core" "zune-image"
                         (string-append (fork "zune-image-0.5.3-checkout")
                                        "/crates/zune-core"))
                (rewrite "arboard" "arboard"
                         (fork "arboard-3.7.0-checkout"))))
            (add-after 'configure 'merge-cargo-config
              (lambda _
                ;; Cargo reads .cargo/config.toml in preference to the
                ;; .cargo/config cargo-build-system just wrote, so the
                ;; vendored sources have to be declared in the file the
                ;; repository ships (which also keeps its [env] and [alias]).
                (let ((port (open-file ".cargo/config.toml" "a")))
                  (display "\n" port)
                  (call-with-input-file ".cargo/config"
                    (lambda (in) (dump-port in port)))
                  (close-port port))
                ;; neovm-core/build.rs refuses to run without it.
                (setenv "CARGO_WORKSPACE_DIR" (getcwd))
                ;; tikv-jemalloc-sys builds jemalloc's bundled autoconf
                ;; configure, which re-execs itself through $CONFIG_SHELL
                ;; (default /bin/sh, absent from the build chroot), and the
                ;; Makefile.in it generates hardcodes SHELL := /bin/sh, so
                ;; the template has to be rewritten as well -- make reads
                ;; SHELL from the makefile, not from the environment.
                (setenv "CONFIG_SHELL" (which "bash"))
                (for-each (lambda (makefile)
                            ;; find-files matches basenames, so the path is
                            ;; filtered here.
                            (when (string-contains makefile
                                                   "/jemalloc/Makefile.in")
                              (substitute* makefile
                                (("^SHELL := /bin/sh")
                                 (string-append "SHELL := "
                                                (which "bash"))))))
                          (find-files "guix-vendor" "^Makefile\\.in$"))
                ;; rusqlite builds its bundled SQLite; the pkg-config switch
                ;; cargo-build-system exports would replace it silently.
                (unsetenv "LIBSQLITE3_SYS_USE_PKG_CONFIG")
                ;; RUSTFLAGS replaced target.<cfg>.rustflags: repeat the two
                ;; flags the release build relies on -- 64-byte function
                ;; starts for the VM dispatch loop, and the 2 MiB page
                ;; alignment text_huge_pages folds.
                (setenv "RUSTFLAGS"
                        (string-append
                         (or (getenv "RUSTFLAGS") "")
                         " -Cllvm-args=-align-all-functions=6"
                         " -Clink-arg=-Wl,--build-id"
                         " -Clink-arg=-Wl,-z,max-page-size=0x200000"
                         " -Clink-arg=-Wl,-z,common-page-size=0x200000"))))
            (add-after 'build 'add-runtime-runpath
              (lambda* (#:key inputs #:allow-other-keys)
                ;; rustc embeds only the -L directories of libraries a build
                ;; script actually linked.  The windowing/GPU stack is
                ;; dlopen'd at runtime and never appears in NEEDED, so it goes
                ;; on RUNPATH explicitly.  The list names runtime inputs only:
                ;; a generic sweep over INPUTS would also pick up the native
                ;; inputs' /lib (the Rust toolchain among them) and pull them
                ;; into the closure.  Needed here already, because
                ;; `bootstrap-lisp' runs these binaries.
                (let ((rpath (string-join
                              (delete #f
                                      (map (lambda (label)
                                             (let ((lib (string-append
                                                         (assoc-ref inputs label)
                                                         "/lib")))
                                               (and (directory-exists? lib)
                                                    lib)))
                                           '#$%neomacs-next-runtime-libs))
                              ":")))
                  (for-each (lambda (elf)
                              (invoke "patchelf" "--set-rpath" rpath elf))
                            '("target/release/neomacs"
                              "target/release/neomacsclient")))))
            (add-after 'add-runtime-runpath 'bootstrap-lisp
              (lambda _
                ;; Byte-compile the Lisp tree, generate the Info manuals and
                ;; dump the pdump with the editor that was just built.
                ;; --skip-build: the standard build phase already compiled
                ;; the workspace (default members: neomacs and xtask).
                (setenv "HOME" (string-append (getcwd) "/.build-home"))
                (mkdir-p (getenv "HOME"))
                (invoke "target/release/xtask" "fresh-build"
                        "--release" "--skip-build")))
            (replace 'install
              (lambda* (#:key inputs outputs #:allow-other-keys)
                (let* ((out (assoc-ref outputs "out"))
                       (bin (string-append out "/bin"))
                       (share (string-append out "/share/neomacs"))
                       ;; The binary bakes in CARGO_PKG_VERSION (the workspace
                       ;; version), and probes PATH_EXEC for the dump there;
                       ;; read the same string from the manifest it compiled.
                       ;; (Plain string operations: the builder script only
                       ;; has (guix build utils) and the Guile core.)
                       (cargo-version
                        (let* ((slurp
                                (lambda (file)
                                  (call-with-output-string
                                    (lambda (out)
                                      (call-with-input-file
                                          file
                                        (lambda (in) (dump-port in out)))))))
                               (toml (slurp "Cargo.toml"))
                               (section (string-contains
                                         toml "[workspace.package]"))
                               (rest (and section
                                          (substring toml section
                                                     (string-length toml))))
                               (key "version = \"")
                               (start (and rest (string-contains rest key))))
                          (unless start
                            (error "cannot read [workspace.package] version"))
                          (let* ((tail (substring rest (+ start (string-length key))
                                                  (string-length rest)))
                                 (end (string-contains tail "\"")))
                            (substring tail 0 end))))
                       (archlib (string-append out "/libexec/neomacs/"
                                               cargo-version
                                               "/x86_64-unknown-linux-gnu")))
                  (for-each (lambda (file) (install-file file bin))
                            '("target/release/neomacs"
                              "target/release/neomacsclient"))
                  ;; PATH_EXEC holds the role binaries (byte copies the
                  ;; bootstrap made) and the dump; load_pdump's last rung is
                  ;; PATH_EXEC/<exe-stem>.pdump, hence the upstream file name.
                  (for-each (lambda (file) (install-file file archlib))
                            '("target/release/neomacs-temacs"
                              "target/release/bootstrap-neomacs"))
                  (install-file "target/release/neomacs.pdump" archlib)
                  (mkdir-p share)
                  (for-each (lambda (dir)
                              (copy-recursively dir
                                                (string-append share "/" dir)))
                            '("lisp" "etc" "leim" "info"))
                  ;; Guix package autoloads integration, identical to
                  ;; neomacs-bin: share/neomacs/lisp is on the built-in
                  ;; load-path and site-run-file loads "site-start" there.
                  ;; copy-file (not install-file) for the store basenames.
                  (let ((elisp (assoc-ref inputs "neomacs-elisp")))
                    (copy-file (string-append elisp "/site-start.el")
                               (string-append share "/lisp/site-start.el"))
                    (copy-file (string-append elisp "/guix-emacs.el")
                               (string-append share "/lisp/guix-emacs.el")))
                  ;; Desktop entry and icon, upstream's own assets.
                  (let ((apps (string-append out "/share/applications"))
                        (icons (string-append
                                out "/share/icons/hicolor/scalable/apps")))
                    (mkdir-p apps)
                    (mkdir-p icons)
                    (copy-file
                     "crates/neomacs-display-runtime/assets/neomacs.desktop"
                     (string-append apps "/neomacs.desktop"))
                    (substitute* (string-append apps "/neomacs.desktop")
                      (("Exec=neomacs")
                       (string-append "Exec=" bin "/neomacs"))
                      (("Categories=Development;TextEditor;")
                       (string-append "Categories=Development;TextEditor;\n"
                                      "MimeType=" #$%emacs-desktop-mime-types)))
                    (copy-file
                     "crates/neomacs-display-runtime/assets/window-icon.svg"
                     (string-append icons "/neomacs.svg")))
                  (let ((doc (string-append out "/share/doc/neomacs-next")))
                    (mkdir-p doc)
                    (install-file "README.md" doc)
                    (install-file "COPYING" doc)))))
            (add-after 'install 'smoke-test
              (lambda* (#:key outputs #:allow-other-keys)
                ;; Run the installed binary from the installed tree: --batch
                ;; resolves the Lisp tree through exe-dir/../share/neomacs
                ;; and the dump through PATH_EXEC, so this fails if either
                ;; landed somewhere else.
                (let ((neomacs (string-append (assoc-ref outputs "out")
                                              "/bin/neomacs"))
                      (home (string-append (getcwd) "/.smoke-home")))
                  (mkdir-p home)
                  (setenv "HOME" home)
                  (invoke neomacs "--batch" "--eval"
                          "(kill-emacs (if (= 3 (+ 1 2)) 0 1))")
                  (invoke neomacs "--version")))))))
      (native-inputs
       `(("pkg-config" ,pkg-config)
         ("texinfo" ,texinfo)
         ("gawk" ,gawk)
         ("patchelf" ,patchelf)))
      (inputs
       ;; Labelled alist, not the (list ...) form: an output selector written
       ;; as (list gcc "lib") is labelled "gcc" and shadows the implicit gcc
       ;; input, so cargo-build-system's configure would export CC as
       ;; <gcc-lib>/bin/gcc, which does not exist.  The vendored crates are
       ;; labelled the way the (list ...) form labels them, by their
       ;; <crate>-<version>.tar.gz file name.
       `(("winit-0.31.0-beta.5-checkout" ,%neomacs-next-winit-fork)
         ("wgpu-30.0.1-checkout" ,%neomacs-next-wgpu-fork)
         ("cosmic-text-0.18.2-checkout" ,%neomacs-next-cosmic-text-fork)
         ("freetype-sys-0.23.0-checkout" ,%neomacs-next-freetype-sys-fork)
         ("sctk-adwaita-0.12.0-checkout" ,%neomacs-next-sctk-adwaita-fork)
         ("zune-image-0.5.3-checkout" ,%neomacs-next-zune-image-fork)
         ("arboard-3.7.0-checkout" ,%neomacs-next-arboard-fork)
         ;; Runtime dependencies.  gst-plugins-base and gstreamer are hard
         ;; NEEDED entries once the video capability is on; glib, dbus and
         ;; fontconfig likewise; freetype and ncurses (ncursesw) are linked
         ;; by the layout engine and neomacs-terminfo.
         ("gstreamer" ,gstreamer)
         ("gst-plugins-base" ,gst-plugins-base)
         ("glib" ,glib)
         ("dbus" ,dbus)
         ("fontconfig-minimal" ,fontconfig)
         ("freetype" ,freetype)
         ("ncurses" ,ncurses)
         ("zlib" ,zlib)
         ;; dlopen'd: lcms subrs, libEGL/libgbm (mesa), Wayland, X11,
         ;; xkbcommon, Vulkan dispatch.
         ("lcms" ,lcms)
         ("mesa" ,mesa)
         ("wayland" ,wayland)
         ("libxkbcommon" ,libxkbcommon)
         ("libx11" ,libx11)
         ("libxi" ,libxi)
         ("libxcursor" ,libxcursor)
         ("vulkan-loader" ,vulkan-loader)
         ;; simdutf (via rio-vt) is C++ and needs libstdc++/libgcc_s.
         ("gcc:lib" ,gcc "lib")
         ;; The autoloads glue copied into share/neomacs/lisp.
         ("neomacs-elisp" ,%neomacs-next-guix-elisp)
         ,@(map (lambda (origin)
                  (list (origin-actual-file-name origin) origin))
                (cargo-inputs 'neomacs-next
                              #:module '(jeans packages rust-crates)))))
      (native-search-paths
       (list (search-path-specification
              (variable "EMACSLOADPATH")
              (files '("share/emacs/site-lisp")))
             (search-path-specification
              (variable "INFOPATH")
              (files '("share/info")))
             (search-path-specification
              (variable "TREE_SITTER_GRAMMAR_PATH")
              (files '("lib/tree-sitter")))))
      (home-page "https://github.com/eval-exec/neomacs")
      (synopsis "Extensible text editor built on Emacs Lisp and the Neovim VM")
      (description
       "Neomacs (NEO Emacs) is an extensible, programmable text editor written
in Rust.  Instead of the GNU Emacs C engine it runs Emacs Lisp on top of a
Neovim-derived virtual machine (neovm), and renders its GUI with wgpu and a
dedicated layout engine.  This package builds the editor from source at a
pinned upstream commit, with the runtime Lisp tree, the Info manuals and the
portable dump generated by the build itself (neomacs-bin repackages the
prebuilt release instead).")
      (properties `((with-latest-git-commit . #t)))
      (license license:gpl3+)
      (supported-systems '("x86_64-linux")))))

;;; agenote-el is the Emacs integration for the agenote cross-Agent
;;; experience platform knowledge-base CLI.  It ships six root-level .el
;;; files (agenote, agenote-knowledge, agenote-health, agenote-dashboard,
;;; agenote-keybinds, agenote-pkg) with no third-party Elisp dependencies
;;; (only cl-lib/json/org, all built in).
;;;
;;; The component lives in apps/agents/agenote/packages/agenote-el of
;;; ShineBreaker/monorepo (ADR 0005); releases are tagged per component
;;; (agenote-el-vX.Y.Z) and the source is the release's
;;; agenote-el-<version>-src.tar.gz (git archive of the whole project
;;; directory, keeping the repository layout), hence the chdir into the
;;; sub-directory.  Version tracking is the Python updater with the
;;; release-tag-prefix property below; guix refresh has no updater for a
;;; release-archive URL (see tools.scm).
;;;
;;; The agenote CLI is the hard runtime dependency (agenote.el resolves it
;;; on every call via (executable-find "agenote") so a long-lived daemon
;;; picks up a new agenote after a Guix profile switch); it is propagated so
;;; the CLI lands on the profile PATH.  Re-resolution is not defeated:
;;; propagate only guarantees presence on PATH, the lookup itself stays
;;; dynamic.

(define-public emacs-agenote
  (package
    (name "emacs-agenote")
    (version "0.1.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "agenote-el-v" version "/agenote-el-" version "-src.tar.gz"))
       (sha256 (base32 "0zzxfk0prarlwphxn6b4kx6kx1mfaf5xa8sgrj55vw82mj16z9rq"))))
    (build-system emacs-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases #~(modify-phases %standard-phases
                   (add-after 'unpack 'chdir-package
                     (lambda _
                       (chdir "apps/agents/agenote/packages/agenote-el"))))))
    (propagated-inputs (list agenote))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/agents/agenote")
    (synopsis "Emacs integration for the agenote knowledge-base CLI")
    (description
     "Agenote-el integrates the @command{agenote} cross-Agent experience
platform CLI with Emacs.  It provides interactive commands for knowledge-card
capture, search (by text and tag), inbox management, curation, a health panel,
and stateless dashboard data functions, plus a bare keymap
(@code{agenote-command-map}) that hosts can bind to a prefix of their choice.
All file-system operations are delegated to the @command{agenote} CLI through
the @code{agenote-call} adapter layer, so no logic drifts between the Emacs
frontend and the CLI.")
    (properties `((release-tag-prefix . "^agenote-el-v")))
    (license license:expat)))

;;; dsh-emacs is a pure-Elisp client for the DeepSeek Harness (@command{dsh})
;;; server: sixteen root-level .el files, no third-party Elisp dependency.
;;; Its server half is the external dsh CLI, resolved on every call through
;;; (executable-find "dsh"), the same runtime lookup emacs-agenote uses; the
;;; CLI is not propagated because dsh itself is not packaged in this channel.
;;;
;;; The 'patch-el-files' phase is dropped: emacs-build-system scans *.el
;;; recursively with find-files, so it also walks test/ and scripts/, and
;;; test/dsh-test.el binds the literal "/bin/sh".  The phase resolves such
;;; literals against 'inputs' and aborts with "patch-el-files: unable to
;;; locate" when nothing provides them -- no standard input does.  No
;;; production .el carries a /bin or /sbin literal (programs are located on
;;; PATH), so the phase has nothing to rewrite for this package anyway.
;;;
;;; Upstream declares an Emacs 27.1 baseline, yet three call sites use
;;; 'completion-table-with-metadata' unguarded -- dsh-emacs.el:1394 and
;;; :2808, dsh-emacs-reference.el:812 -- and that function first appears in
;;; Emacs 31.  On Emacs 30 and older those paths signal void-function, which
;;; breaks session switching (dsh-emacs.el:1588), the model picker and the
;;; @-reference completion.  This is not worked around at the packaging
;;; layer: upstream's own AGENTS.md forbids unguarded post-27.1 APIs, so the
;;; guard belongs upstream (reported as
;;; https://github.com/vritser/dsh-emacs/issues/7).  Emacs 31 builds
;;; (emacs-next) are unaffected.
;;; The upstream ERT suite cannot serve as our test phase either: loading it
;;; on Emacs 30 hits the same missing function at top level, so #:tests? is
;;; #f.

(define-public emacs-dsh
  (package
    (name "emacs-dsh")
    (version "0.9.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/vritser/dsh-emacs")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1jisk08iyc5pf2v9pcyh5m1c80sfs1qrs344z0gd64m9ka7x07hq"))))
    (build-system emacs-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases #~(modify-phases %standard-phases
                   (delete 'patch-el-files))))
    (home-page "https://github.com/vritser/dsh-emacs")
    (synopsis "Emacs client for the DeepSeek Harness server")
    (description
     "An Emacs client for the DeepSeek Harness (@command{dsh}) server.  It
talks to a running dsh server over HTTP with a WebSocket event stream and
provides a session list, a chat buffer with streaming replies, foldable tool
calls and thinking blocks, slash commands, @code{@@} references, one-read
agent question prompts, model and reasoning-effort selection, and a
mode-line statistics segment.  It uses only Emacs built-ins; the
@command{dsh} command-line tool is the runtime dependency, and dsh-emacs can
install it on demand when it is missing.")
    (license license:gpl3+)))

;;; minibuffer-frame is pure Elisp on Emacs builtins (icomplete; Emacs 28.1
;;; baseline).  Upstream declares Version: 1.0.0 in the library header but
;;; publishes no tags (the MELPA build rolls directly off main), so this
;;; package follows the main-branch HEAD with the let + git-version
;;; structure and the with-latest-git-commit property; the header version
;;; serves as the git-version base.
;;;
;;; The upstream Makefile has no "check" target, and its "test" target
;;; (emacs -Q -L . -l test/test.el) omits --batch, so it dies with
;;; "standard input is not a tty" in the headless build sandbox.  The
;;; test file is a load-and-enable smoke test, not an ERT suite; it is
;;; replicated here in batch mode, which is all it ever needed.

(define-public emacs-minibuffer-frame
  (let ((commit "e42c0c4fe88a0f151d7999ee1a7bdd2da4c0d5a0")
        (revision "2"))
    (package
      (name "emacs-minibuffer-frame")
      (version (git-version "1.0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/zHaOdANiuu/minibuffer-frame")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "09c5s2sxjpm166fdd0zv0aygr6r1v5r4h2sb953bb81d9jcmwmkw"))))
      (build-system emacs-build-system)
      (arguments
       (list #:test-command
             #~(list "emacs" "--batch" "-Q" "-L" "." "-l" "test/test.el")))
      (home-page "https://github.com/zHaOdANiuu/minibuffer-frame")
      (synopsis "Display the minibuffer in a centered child frame")
      (description
       "minibuffer-frame shows the Emacs minibuffer in a child frame centered
relative to its parent frame.  The frame is created on first minibuffer
activation, resizes to fit the icomplete/fido completion candidates, is reused
across recursive minibuffer sessions, and is hidden when the outermost
minibuffer exits, with focus kept on it while the minibuffer is active.  Width
and top offset are customizable as fractions of the parent frame size.")
      (properties `((with-latest-git-commit . #t)))
      (license license:gpl3+))))

;;; magit-fast is a single-file global minor mode that speeds up Magit:
;;; it swaps the diff-heavy status-buffer section functions (untracked
;;; files, unstaged/staged changes, recent commits) for cached
;;; `git status --porcelain' output and freezes static repository info
;;; across refresh cycles.  The hard runtime dependency is Magit >= 3.0
;;; (require 'magit at top level), hence the propagated emacs-magit.
;;;
;;; Upstream publishes no tags or releases; like emacs-minibuffer-frame
;;; above (same author) the header Version serves as the git-version
;;; base and main-branch HEAD is tracked via the let + git-version
;;; structure with the with-latest-git-commit property, picked up by
;;; the Python updater.  No test infrastructure ships with the single
;;; file (no Makefile, no ERT/buttercup tree), so #:tests? is #f.

(define-public emacs-magit-fast
  (let ((commit "cbb4de66d9d1469bdfee39ee5bb3aa38a9946437")
        (revision "2"))
    (package
      (name "emacs-magit-fast")
      (version (git-version "1.0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/zHaOdANiuu/magit-fast")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "0miii5s2mqsck5wbla13qjr6grlg13nprc42cr93hyq0izdjz6xy"))))
      (build-system emacs-build-system)
      (arguments
       (list #:tests? #f))
      (propagated-inputs (list emacs-magit))
      (home-page "https://github.com/zHaOdANiuu/magit-fast")
      (synopsis "Speed up Magit by caching Git status across refreshes")
      (description
       "Magit-fast is a global minor mode that reduces Magit's diff
overhead.  It replaces the expensive status-buffer sections (untracked
files, unstaged and staged changes, recent commits) with cached
@command{git status --porcelain} output, skips redundant Git invocations,
and disables a few Magit hooks that trigger avoidable work.  It is a
companion to Magit, not a replacement.")
      (properties `((with-latest-git-commit . #t)))
      (license license:gpl3+))))

;;; superchat runs its agent loop inside the user's Emacs.  Two things
;;; decide the install layout:
;;;
;;; - emacs-build-system installs only root-level .el files, and Guix adds
;;;   only the direct children of share/emacs/site-lisp to the load path.
;;;   The model client under bridge/lisp is required from the root files
;;;   (superchat-llm.el), so its .el files are copied into the source root
;;;   after 'check: 'install then picks them up as root files, and the
;;;   'build phase -- which compiles the store copy and resolves the
;;;   relative file names it is given against this source directory --
;;;   finds them there as well.  Upstream's own recipe puts both
;;;   directories on load-path (docs/reference.md, "Installing by hand").
;;;   The JSON model catalogs of bridge/data go to data/ in the same
;;;   package directory.
;;;
;;; - superchat-bridge-data-directory defaults to "../data/" relative to
;;;   the file being loaded, which holds in a checkout but not in the
;;;   store: Emacs here is native-compiled, so the file is loaded from its
;;;   .eln below lib/emacs/native-site-lisp and load-file-name names that
;;;   .eln, not the .el.  The default is patched to the absolute store
;;;   directory; the variable itself stays settable at runtime.
;;;
;;; Runtime requirements outside Elisp: curl (the bridge's HTTP client;
;;; propagated so it lands on the profile PATH, while the lookup stays a
;;; dynamic executable-find) and an Emacs 30.1+ built with SQLite (the
;;; Tape), which Guix's emacs is -- but emacs-minimal, emacs-build-system's
;;; default, is not, hence #:emacs below; sqlite-open is a void function
;;; there and every Tape test fails.  Upstream keeps its gates and ERT
;;; suite in scripts/check.sh; the ERT files live in test/, which the
;;; default check discovery would not find, so #:test-command loads them
;;; all in one batch Emacs the way check.sh does.  Those tests run git and
;;; grep, hence the git-minimal native input.

(define-public emacs-superchat
  (package
    (name "emacs-superchat")
    (version "2.1.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/yibie/superchat")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1pwg7zsnqjyfk2hwy6v73lpbvcf61hcq9mjawk060sy5bdmflhr1"))))
    (build-system emacs-build-system)
    (arguments
     (list
      #:emacs emacs
      #:test-command
      #~(list "emacs" "--batch" "-Q"
              "-L" "." "-L" "bridge/lisp" "-L" "test"
              "--eval" "(mapc #'load (file-expand-wildcards \"test/test-*.el\"))"
              "-f" "ert-run-tests-batch-and-exit")
      #:phases
      #~(modify-phases %standard-phases
          ;; The test suite expects a writable HOME (upstream's check.sh
          ;; points it at a temp directory); the build's is
          ;; /homeless-shelter, where e.g. the calendar test cannot create
          ;; its directory.
          (add-before 'check 'set-home
            (lambda _
              (let ((home (string-append (getcwd) "/home")))
                (mkdir-p home)
                (setenv "HOME" home))))
          ;; After 'check on purpose: the tests run against the source
          ;; tree, where the upstream "../data/" default resolves to
          ;; bridge/data; only the installed files need the store path.
          (add-after 'check 'patch-data-directory
            (lambda* (#:key outputs #:allow-other-keys)
              (let ((data-dir (string-append (assoc-ref outputs "out")
                                             "/share/emacs/site-lisp/superchat-"
                                             #$version "/data/")))
                (substitute* "bridge/lisp/superchat-bridge-model-catalog.el"
                  (("\"\\.\\./data/\"")
                   (string-append "\"" data-dir "\""))))))
          ;; 'install takes root-level .el files only; 'build resolves the
          ;; names of the files it compiles in the store against this
          ;; directory and requires them from the load path.
          (add-after 'patch-data-directory 'flatten-bridge
            (lambda _
              (for-each (lambda (file) (copy-file file (basename file)))
                        (find-files "bridge/lisp" "\\.el$"))))
          (add-after 'install 'install-data
            (lambda* (#:key outputs #:allow-other-keys)
              (let ((data-dir (string-append (assoc-ref outputs "out")
                                             "/share/emacs/site-lisp/superchat-"
                                             #$version "/data")))
                (mkdir-p data-dir)
                (for-each (lambda (file) (install-file file data-dir))
                          (find-files "bridge/data" "\\.json$"))))))))
    (native-inputs (list git-minimal))
    (propagated-inputs (list curl))
    (home-page "https://github.com/yibie/superchat")
    (synopsis "Agent loop that runs inside Emacs and keeps what it learns")
    (description
     "Superchat is an agent whose loop runs in the user's own Emacs.  It
reads and edits buffers and files, evaluates Elisp in the session, searches
with grep and find, runs shell commands, and looks up an installed package's
API in Emacs's documentation instead of guessing.  Every conversation, tool
call and result is appended to a single SQLite record, the Tape, which the
agent queries to recall earlier work; a recipe that worked can be distilled
into a skill with typed tools and used by later conversations.  Timers, an
inbox and background runs let it follow up later and ask only when it must.
It needs curl and an Emacs built with SQLite; @code{M-x superchat} opens a
conversation for the current project.")
    (properties `((upstream-name . "superchat")))
    (license license:gpl3+)))
