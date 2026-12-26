;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans packages npu)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix build copy-build-system)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system pyproject)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (gnu packages base)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages elf)
  #:use-module (gnu packages gcc)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages tbb))

;;; OpenVINO PyPI 预编译 wheel 族（openvino / openvino-telemetry / openvino-tokenizers /
;;; openvino-genai），以及 Intel NPU 用户态驱动（intel/linux-npu-driver release tarball）。
;;; 数字与 URL 来自 PyPI JSON / GitHub release，hash 已用 guix download/hash 复核。

;;; openvino-telemetry 是纯 Python wheel（py3-none-any），其余三个 wheel 分别含
;;; 原生库/仅 x86_64；四个都按仓库预编译 wheel 模式（pyproject-build-system +
;;; replace build）安装，更新靠 config.json 的 stale_watch/stale_probe 手工推进。
(define-public python-openvino-telemetry-bin
  (package
    (name "python-openvino-telemetry-bin")
    (version "2026.5.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://files.pythonhosted.org/packages/ce/1b/"
             "9d0d1df4de2a1980a79568a7f2609a75c905112b6af3bd184ae5e548696e/"
             "openvino_telemetry-" version "-py3-none-any.whl"))
       (sha256 (base32 "1kv5dad825srr0wca426b42ywz08c8n7ppcgqx1d83x782zvxxc4"))))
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
    (home-page "https://github.com/openvinotoolkit/telemetry")
    (synopsis "Telemetry library used by OpenVINO")
    (description
     "OpenVINO Telemetry collects anonymous usage data for OpenVINO.  This package
installs the upstream prebuilt py3-none-any wheel from PyPI.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux" "aarch64-linux"))))

(define-public python-openvino-bin
  (package
    (name "python-openvino-bin")
    (version "2026.5.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://files.pythonhosted.org/packages/f3/ff/"
             "3a5d14755dd0ff549544f1119981d47d4bf1f26a7dac54f79be0b1c4a283/"
             "openvino-" version "-23908-cp312-cp312-manylinux_2_28_x86_64.whl"))
       (sha256 (base32 "004dam5l2vz77rk03bf8ccrx70di63zaa03pwjgikbf8dhfip1p5"))))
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
    (propagated-inputs (list python-numpy python-openvino-telemetry-bin))
    (home-page "https://github.com/openvinotoolkit/openvino")
    (synopsis "OpenVINO inference engine (Python bindings, prebuilt wheel)")
    (description
     "OpenVINO provides inference across CPU, GPU and NPU.  This package installs
the upstream prebuilt manylinux cp312 wheel with the runtime libraries.")
    ;; cp312 wheel：若 channel 的默认 python 不是 3.12 需要显式钉 python 版本。
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

(define-public python-openvino-tokenizers-bin
  (package
    (name "python-openvino-tokenizers-bin")
    (version "2026.5.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://files.pythonhosted.org/packages/0a/a1/"
             "75e63c451724bc0cc26f65cb84e1f9de68714ce861e50425746e3e036914/"
             "openvino_tokenizers-" version "-py3-none-manylinux_2_28_x86_64.whl"))
       (sha256 (base32 "1mw8aaxflxvmialw3sxwz977hqjyyfvhcrywgr5166girhd81m6z"))))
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
          (delete 'validate-runpath)
          (add-after 'install 'patch-rpath
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (ov (assoc-ref inputs "python-openvino-bin"))
                     (ovlibs (string-append ov "/lib/python3.12/site-packages/openvino/libs")))
                (unless ov (error "python-openvino-bin input missing"))
                (for-each (lambda (f)
                            (invoke "patchelf" "--set-rpath"
                                    (string-append ovlibs ":$ORIGIN") f))
                          (find-files out "\\.so"))))))))
    (native-inputs (list patchelf))
    (propagated-inputs (list python-openvino-bin))
    (home-page "https://github.com/openvinotoolkit/openvino_tokenizers")
    (synopsis "OpenVINO tokenizers and detokenizers")
    (description
     "OpenVINO Tokenizers converts Hugging Face tokenizers to OpenVINO IR.  This
package installs the upstream prebuilt wheel.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

(define-public python-openvino-genai-bin
  (package
    (name "python-openvino-genai-bin")
    (version "2026.5.1.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://files.pythonhosted.org/packages/c0/cc/"
             "9505665b3ce9485ba7b148b32a52b59e28423a6d48d7d8b31fdb5f59b4a8/"
             "openvino_genai-" version "-2906-cp312-cp312-manylinux_2_28_x86_64.whl"))
       (sha256 (base32 "0r517q6x9f8bw89hy5irfy16973h3kn1rqhs049m1gy0zfgl07jd"))))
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
          (delete 'validate-runpath)
          (add-after 'install 'patch-rpath
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (ov (assoc-ref inputs "python-openvino-bin"))
                     (ovlibs (string-append ov "/lib/python3.12/site-packages/openvino/libs")))
                (unless ov (error "python-openvino-bin input missing"))
                (for-each (lambda (f)
                            (invoke "patchelf" "--set-rpath"
                                    (string-append ovlibs ":$ORIGIN") f))
                          (find-files out "\\.so"))))))))
    (native-inputs (list patchelf))
    (propagated-inputs (list python-openvino-bin python-openvino-tokenizers-bin))
    (home-page "https://github.com/openvinotoolkit/openvino.genai")
    (synopsis "OpenVINO GenAI pipelines (WhisperPipeline and friends)")
    (description
     "OpenVINO GenAI provides generative AI pipelines including WhisperPipeline
for speech recognition.  This package installs the upstream prebuilt manylinux cp312
wheel.")
    (license license:asl2.0)
    (supported-systems '("x86_64-linux"))))

;;; Intel NPU 用户态驱动（intel/linux-npu-driver，MIT）：release tarball 内含
;;; intel-level-zero-npu / intel-driver-compiler-npu / intel-fw-npu 三个 .deb 与
;;; 签名文件；本包只抽取两个运行库 deb 的 usr/lib/x86_64-linux-gnu/*.so*，
;;; 不含内核模块 intel_vpu（内核侧）与固件（由 linux-firmware 提供）。
;;; 两个 deb 直接 URL 在 release 里不存在（实测 404），只能取整包 tarball；
;;; 版本号后的 build 时间戳随 release 变化，故手动更新（stale_watch）。
;;; 使用方需设 ZE_ENABLE_ALT_DRIVERS=libze_intel_npu.so.1 并把 $out/lib 加入
;;; LD_LIBRARY_PATH（npu-transcribe 脚本已做）。
(define-public intel-npu-driver-bin
  (package
    (name "intel-npu-driver-bin")
    (version "1.39.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/intel/linux-npu-driver/releases/download/v"
             version "/linux-npu-driver-v" version
             ".20261119-44517102376-ubuntu2404.tar.gz"))
       (sha256 (base32 "1z218wnmdv30fdh475ck5dqnhyd72ypahnb7rmcz50922ldlcjl8"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:validate-runpath? #f
      #:phases
      #~(modify-phases (@@ (guix build copy-build-system) %standard-phases)
          (add-after 'unpack 'extract-debs
            (lambda _
              (mkdir-p "extract")
              (for-each
               (lambda (deb)
                 (let* ((deb-abs (string-append (getcwd) "/" deb))
                        (dir (string-append "extract/" (basename deb))))
                   (mkdir-p dir)
                   (with-directory-excursion dir
                     (invoke "ar" "x" deb-abs)
                     (invoke "tar" "xf" "data.tar.gz"))))
               (find-files "." "\\.deb$"))))
          (replace 'install
            (lambda* (#:key outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (lib (string-append out "/lib")))
                (mkdir-p lib)
                (for-each
                 (lambda (f) (install-file f lib))
                 (append
                  (find-files "extract" "^libze_intel_npu\\.so\\.1\\.39\\.1$")
                  (find-files "extract" "^libopenvino_intel_npu_compiler\\.so$")
                  (find-files "extract" "^libopenvino_intel_npu_compiler_loader\\.so$")))
                (symlink "libze_intel_npu.so.1.39.1"
                         (string-append lib "/libze_intel_npu.so.1"))
                (symlink "libze_intel_npu.so.1"
                         (string-append lib "/libze_intel_npu.so")))))
          (add-after 'install 'patch-rpath
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((lib (string-append (assoc-ref outputs "out") "/lib"))
                     ;; 依赖 lib 路径用 search-input-file 取，兼容 zstd 的 lib 子输出。
                     (rpath (string-join
                             (map (lambda (libname)
                                    (dirname (search-input-file inputs libname)))
                                  '("lib/libstdc++.so.6" "lib/libtbb.so.12"
                                    "lib/libz.so.1" "lib/libzstd.so.1"))
                             ":")))
                (for-each (lambda (f) (invoke "patchelf" "--set-rpath" rpath f))
                          (find-files lib "\\.so"))))))))
    (inputs `(("gcc:lib" ,gcc "lib")
              ("tbb" ,tbb)
              ("zlib" ,zlib)
              ("zstd" ,zstd "lib")))
    (native-inputs (list binutils patchelf))
    (home-page "https://github.com/intel/linux-npu-driver")
    (synopsis "Intel NPU user-space driver libraries")
    (description
     "The Intel NPU user-space driver provides the Level Zero NPU driver and the
OpenVINO NPU compiler plugin.  This package installs the upstream prebuilt
libraries from the release tarball; the intel_vpu kernel module comes from the
kernel and firmware from linux-firmware.")
    (license license:expat)
    (supported-systems '("x86_64-linux"))))
