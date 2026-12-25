;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans packages python-xyz)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages python-build)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages pkg-config)
  #:use-module ((guix build-system pyproject)
                #:select (pyproject-build-system pypi-uri))
  ;; pypi-uri re-exported by (guix build-system python) is deprecated.
  #:use-module ((guix build-system python) #:hide (pypi-uri))
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages))

;;; rjieba 是 jieba-rs 的 Python 绑定（messense/rjieba-py，MIT）。上游在 PyPI
;;; 提供 manylinux cp39-abi3 预编译 wheel；按源码包留存四准则，pyo3 + jieba-rs
;;; 的 Rust 依赖群不属于「小而快」，故直接分发预编译 wheel，包名加 -bin。
;;; 取源 URL 含文件哈希目录、随版本变化，自动更新靠 config.json 的
;;; stale_watch/stale_probe 提示人工改 version/URL/base32（无可用 updater）。
;;; 构建用 pyproject-build-system 的标准 PEP 427 install 阶段：替换 build
;;; 阶段仅把预取的 wheel 放进 wheel 输出（未声明 wheel 输出时退回 dist）；
;;; rjieba.abi3.so 的 libgcc_s 由 Python 解释器的 RUNPATH 提供，故跳过
;;; validate-runpath。
(define-public python-rjieba-bin
  (package
    (name "python-rjieba-bin")
    (version "0.2.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://files.pythonhosted.org/packages/54/c9/"
             "461eb0c49811fa87c34cb88275229ad077504f1e6c9b4a1d41714c87e2f5/"
             "rjieba-" version
             "-cp39-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl"))
       (sha256
        (base32 "1b2fz90a6c44yjplhdbfqz93p1gawwypqn6f7lnk7gchd35w9dll"))))
    (build-system pyproject-build-system)
    (arguments
     (list
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (replace 'build
            (lambda* (#:key source outputs #:allow-other-keys)
              (let ((wheel-dir (or (assoc-ref outputs "wheel") "dist")))
                (mkdir-p wheel-dir)
                (copy-file source
                           (string-append wheel-dir "/"
                                          (strip-store-file-name source))))))
          (delete 'validate-runpath))))
    (home-page "https://github.com/messense/rjieba-py")
    (synopsis "Python bindings for the jieba-rs Chinese segmentation library")
    (description
     "rjieba is the Python binding of jieba-rs, a fast Chinese text
segmentation library implemented in Rust.  It provides accurate-mode word
segmentation and part-of-speech tagging for Python 3.9 and later.  This
package installs the upstream prebuilt manylinux abi3 wheel.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))

;; cffi 在运行时 dlopen libwayland-client，故 wayland 进 inputs 而非
;; native-inputs；scanner 在构建期用 pkg-config 定位 wayland-protocols 的
;; 协议 XML 生成核心协议绑定。
(define-public python-pywayland
  (package
    (name "python-pywayland")
    (version "0.4.19")
    (source
     (origin
      (method url-fetch)
      (uri (pypi-uri "pywayland" version))
      (sha256
       (base32
        "17jlk1c8bylzvq2mhs4cqar50hdkx1gsb1fg7hrl0dfzn3spi14x"))))
    (build-system pyproject-build-system)
    ;; 测试套件需要真实 Wayland 会话（起 wayland-server socket）。
    (arguments (list #:tests? #f))
    (propagated-inputs (list python-cffi))
    (inputs (list wayland))
    (native-inputs (list pkg-config wayland-protocols python-setuptools))
    (home-page "https://github.com/flacjacket/pywayland")
    (synopsis "Python bindings for the Wayland protocol")
    (description
     "Pywayland provides Python bindings for the Wayland protocol, built
with cffi.  Core protocol bindings are generated at build time from the
protocol XML shipped in the source distribution.")
    ;; pyproject.toml at v0.4.19: license = "Apache-2.0".
    (license license:asl2.0)))
