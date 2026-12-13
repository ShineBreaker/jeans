# Guix 打包参考

通用 Guix 打包知识，作为 `guix` info 手册的精简索引。所有 Guix 包共享此结构：

```scheme
(define-public package-name
  (package
    (name "package-name")
    (version "1.0.0")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://example.com/package-" version ".tar.gz"))
       (sha256
        (base32 "hash-here"))))
    (build-system gnu-build-system)
    (arguments
     `(#:tests? #t
       #:configure-flags '("--enable-feature")))
    (native-inputs (list pkg-config))
    (inputs (list openssl zlib))
    (propagated-inputs (list python))
    (home-page "https://example.com")
    (synopsis "Short one-line description")
    (description "Longer multi-line description of the package.")
    (license license:expat)))
```

## 必填字段

- **name**：包名（字符串，kebab-case）
- **version**：版本（字符串）
- **source**：源码获取方式（origin 块）
- **build-system**：构建系统
- **synopsis**：单行描述（<80 字符）
- **description**：详细描述
- **license**：许可证（来自 `(guix licenses)`）
- **home-page**：项目 URL

## 源码获取方式

**URL 下载：**

```scheme
(source
 (origin
   (method url-fetch)
   (uri (string-append "https://example.com/" version ".tar.gz"))
   (sha256 (base32 "hash"))))
```

**Git 获取：**

```scheme
(source
 (origin
   (method git-fetch)
   (uri (git-reference
         (url "https://github.com/user/repo")
         (commit (string-append "v" version))))
   (file-name (git-file-name name version))
   (sha256 (base32 "hash"))))
```

**Crate URI（Rust）：**

```scheme
(source
 (origin
   (method url-fetch)
   (uri (crate-uri "package-name" version))
   (file-name (string-append name "-" version ".tar.gz"))
   (sha256 (base32 "hash"))))
```

## 获取源码 Hash

```bash
# URL
guix hash https://example.com/package-1.0.0.tar.gz

# 解压后的目录
guix hash -rx /path/to/source

# Git 仓库
guix hash -rx $(guix build --source package-name)
```

## 构建系统

### cargo-build-system（Rust）

```scheme
(build-system cargo-build-system)
(arguments
 `(#:install-source? #f
   #:cargo-test-flags
   '("--release" "--"
     "--skip=failing_test")))
(inputs (cargo-inputs 'package-name #:module '(<channel> packages rust-crates)))
```

要点：

- 使用 `cargo-inputs` 并指定 `#:module '(<channel> packages rust-crates)` 从当前 channel 解析依赖
- 依赖定义在 `rust-crates.scm` 文件中

### gnu-build-system

用于 autotools 项目（`./configure && make && make install`）：

```scheme
(build-system gnu-build-system)
(arguments
 `(#:configure-flags
   '("--enable-shared" "--with-feature")
   #:make-flags '("CC=gcc")
   #:tests? #t
   #:phases
   (modify-phases %standard-phases
     (add-after 'unpack 'patch-source
       (lambda _
         (substitute* "src/main.c"
           (("/usr/bin") (which "bin"))))))))
```

**标准阶段：**

1. `unpack` - 解压源码
2. `patch-source-shebangs` - 修复脚本解释器
3. `configure` - 运行 ./configure
4. `build` - 运行 make
5. `check` - 运行 make check
6. `install` - 运行 make install
7. `patch-shebangs` - 修复已安装脚本

### python-build-system / pyproject-build-system

```scheme
;; Legacy
(build-system python-build-system)
(arguments `(#:tests? #f #:python ,python-3))

;; Modern
(build-system pyproject-build-system)
(native-inputs (list python-setuptools python-wheel))
```

### cmake-build-system

```scheme
(build-system cmake-build-system)
(arguments
 `(#:tests? #f
   #:configure-flags
   '("-DUSE_SYSTEM_LIBS=ON" "-DBUILD_TESTS=OFF")))
```

## 输入类型与依赖

### native-inputs

**构建时**需要的工具（运行时不需要）：pkg-config、编译器（gcc/rust/clang）、构建工具（cmake/autoconf）、测试框架。

```scheme
(native-inputs (list pkg-config cmake python-pytest))
```

### inputs

运行时依赖：库（openssl、zlib）、程序调用的可执行文件、共享库。

```scheme
(inputs (list openssl curl libffi))
```

### propagated-inputs

必须对使用此包的用户可见的依赖：你导入的 Python 模块、头文件需要的头文件、库链接的库。

```scheme
(propagated-inputs (list python-requests python-numpy))
```

### cargo-inputs

Rust 包使用当前 channel 的依赖：

```scheme
(inputs (cargo-inputs 'package-name #:module '(<channel> packages rust-crates)))
```

## 阶段与修改

### 标准阶段操作

```scheme
(arguments
 `(#:phases
   (modify-phases %standard-phases
     ;; 删除阶段
     (delete 'configure)

     ;; 替换阶段
     (replace 'install
       (lambda* (#:key outputs #:allow-other-keys)
         (let ((out (assoc-ref outputs "out")))
           (install-file "binary" (string-append out "/bin")))))

     ;; 在已有阶段之前添加
     (add-before 'build 'set-environment
       (lambda _
         (setenv "CC" "gcc")))

     ;; 在已有阶段之后添加
     (add-after 'unpack 'patch-source
       (lambda _
         (substitute* "setup.py"
           (("/usr") (assoc-ref %outputs "out"))))))))
```

### 常见阶段修改

**修补 Shebangs：**

```scheme
(add-after 'unpack 'patch-shebangs
  (lambda _
    (substitute* "script.sh"
      (("/bin/bash") (which "bash"))
      (("/usr/bin/env") (which "env")))))
```

**跳过测试：**

```scheme
(arguments `(#:tests? #f))  ; 禁用所有测试

;; 或跳过特定测试:
(arguments
 `(#:cargo-test-flags
   '("--release" "--"
     "--skip=test_network"
     "--skip=test_timing")))
```

**自定义安装：**

```scheme
(add-after 'build 'install
  (lambda* (#:key outputs #:allow-other-keys)
    (let* ((out (assoc-ref outputs "out"))
           (bin (string-append out "/bin"))
           (lib (string-append out "/lib")))
      (mkdir-p bin)
      (copy-file "target/release/binary" (string-append bin "/binary"))
      (chmod (string-append bin "/binary") #o755))))
```


## 常用命令

```bash
guix import crate PACKAGE > packages/file.scm
guix build -L modules PACKAGE
guix lint -L modules PACKAGE
guix show PACKAGE
guix graph PACKAGE
guix hash FILE
guix hash -rx DIRECTORY
```

## 获取帮助

手册 `info guix`；在线：Guix 手册 https://guix.gnu.org/manual/ 、Cookbook https://guix.gnu.org/cookbook/ 、邮件列表 help-guix@gnu.org。
