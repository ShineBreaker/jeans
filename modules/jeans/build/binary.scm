;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

;;; jeans 预编译二进制包的 build-side 实现（基座；electron 层在其上扩展）。
;;;
;;; 配合 (jeans build-system binary) 使用。%standard-phases：
;;;
;;;   unpack → install → patchelf → wrap → telemetry-opt-out → auto-update-opt-out
;;;     → desktop-files
;;;
;;; 其余阶段（set-paths、patch-shebangs 等）沿用 gnu-build-system。
;;;
;;; 参数语义：
;;;
;;; - #:unpack-method：无探测，必须显式声明。'gnu-unpack（默认；
;;;   'tar/'zip 为同义别名，走 gnu 默认解包）、'deb（ar x +
;;;   tar xzf data.tar.gz）、'deb-xz/'deb-zst（ar x + tar xf，自动识别压缩；
;;;   两符号同义，留两个名字只为向后兼容）、'bsdtar（bsdtar xf 解两层，
;;;   .deb 的 ar 层也由 bsdtar 直接读）、'appimage-7z（7z x 静态解包，
;;;   绝不执行 AppImage 自身的 --appimage-extract）、'file（单文件
;;;   copy-file，裸 ELF 用）、'none（跳过）。'bsdtar 需 native-inputs 带
;;;   libarchive（提供 bsdtar），'appimage-7z 需 p7zip（提供 7z）。
;;; - #:install-plan：(SRC DST) 二元组列表，copy-build-system 语义的简化子集
;;;   （不支持 #:include/#:exclude 过滤器）。SRC 尾随 "/" 表示装其内容，
;;;   DST 尾随 "/" 表示把 SRC basename 装进该目录。默认把构建目录内容装到
;;;   lib/<dir>/（<dir> 优先取 #:app-dir 去 "lib/" 前缀后的名字；未传时由
;;;   derivation 名去掉版本后缀得到，启发式，见 derivation-name->package-name；
;;;   要精确控制请显式传 #:install-plan）。
;;; - #:app-dir（默认 #f）：资源根在 lib/ 下的名字，如 "opencode-desktop"
;;;   （electron 层透传的 "lib/<app>" 形式也接受，在此去掉 "lib/" 前缀）。
;;;   非 #f 时 lib-dir = out/lib/<app>（RPATH 首项即真实资源根，如
;;;   lib/opencode-desktop 而非 lib/opencode-desktop-bin），且默认 install-plan
;;;   与 desktop 自动查找都按此目录；#f 时行为与以前完全一致。
;;; - #:patchelf?（默认 #t）：#f 则跳过整个 patchelf 阶段（静态链接、
;;;   自定位二进制用；后者另需 #:wrap? #f）。
;;; - #:patchelf-plan：((PATH [SPEC ...]) ...)，PATH 为输出内相对路径
;;;   （文件或目录，目录递归取 ELF；裸字符串视为无 SPEC 条目）。SPEC 省略时
;;;   RPATH 自动取自带 lib-dir + 所有 inputs 的 /lib（nss 额外收 /lib/nss，
;;;   见 patchelf phase 内 auto-lib-dirs 注释）；显式给出时在
;;;   auto-lib-dirs 之前追加所列 inputs（元素为 "name" 或
;;;   ("name" "/subdir")，沿用 nonguix 形状；用于 inputs 顶层无 /lib 的
;;;   嵌套库目录，如 waywallen-bin 的 lib/waywallen/lib）。
;;;   逐文件先用 patchelf --print-interpreter 探测 dynamic，静态全跳过；
;;;   .so/.node 跳过 interpreter 只设 RPATH（设之前再用 --print-rpath 确认
;;;   有 .dynamic 段，静态 sidecar 不会炸）。executable 分支在
;;;   --set-interpreter 后自动体检 LOAD 重叠（见 repair-dynamic-load-permission：
;;;   store 长路径 page-shift 会把 .dynamic 压进只读段，ld 启动即段错误）。
;;; - #:preserve-rpath?（默认 #f）：#t 时新 RPATH =
;;;   $ORIGIN:旧RPATH:计算值（prepend 保 $ORIGIN 且保留旧值）。
;;; - #:origin-rpath?（默认 #f）：#t 时不再把 out/lib/<app> 的绝对 store
;;;   路径写进 RPATH，代之以裸 $ORIGIN（= 每个 ELF 自己所在目录，ld.so
;;;   按对象解析）。同一 input 集合的包因此得到完全相同的 RPATH 字符串，
;;;   同版本同 fuse 的 Electron 核心文件（主程序、libffmpeg.so 等）经
;;;   patchelf 后字节相同，guix gc --optimise 得以硬链接去重（zcode 与
;;;   deepseek-harness-desktop 的 229 MB 主程序实证）。代价：位于子目录的
;;;   ELF 失去 lib 根的搜索路径，上游自带的 $ORIGIN 相对段仍经
;;;   kept-rpath-entries 保留；打包后须用 ld.so --list 复查 NEEDED。
;;; - #:rpath-exclude-inputs：label 列表，auto-lib-dirs 跳过这些 input 的
;;;   /lib。构建期工具（native-inputs 的 binutils/python/xz 等）不该进
;;;   运行期 RPATH，且会破坏同族包的 RPATH 一致性。electron 层默认把
;;;   native-inputs 的 label 全量加入。
;;; - #:patchelf-exclude：输出内相对路径前缀列表（文件或目录均可），
;;;   命中的 ELF 整体跳过 patchelf，保留上游 RPATH/interpreter 原状。
;;;   用于自包含 bundle（如 sharp-libvips 的 $ORIGIN RPATH 本就自足），
;;;   以及规避 patchelf 扩 phdr 移位 .init/.plt 后不更新 DT_INIT/DT_FINI
;;;   的上游 bug——命中特征是 .init 紧贴 ELF 头（vaddr ~0x25c）的 .so，
;;;   patch 后 DT_INIT 仍指旧址，ld.so 调用即段错误。
;;; - #:wrap?（默认 #t）/#:wrap-plan：((PROG SPEC ...) ...)，直通 wrap-program；
;;;   PROG 为输出内相对路径或绝对路径。
;;; - #:telemetry-opt-out?（默认 #t）：把通用遥测关闭 export 注入 $out/bin 下每个
;;;   shell wrapper，见 (jeans build telemetry)；#f 整包跳过。变量表不可从包定义
;;;   覆盖，需要厂商私有键的包自己写 wrapper。
;;; - #:auto-update-opt-out?（默认 #t）：同一位置再注入一组关闭应用内自更新的
;;;   变量（store 只读，自更新必然失败且先联网检查）。
;;; - #:desktop-files：((DESKTOP [EXEC [ICON]]) ...)，只重写 [Desktop Entry]
;;;   组内的 Exec=/Icon= 为绝对路径（Action 组不动）；相对路径按输出内解析，
;;;   EXEC 省略时按 basename 自动到 bin/、lib/<pkg>/ 下找，找不到则告警保留原值。
;;;
;;; 不抽象清单（仍留各包自定义 phase，不进基座）：
;;;   - Tauri resource_dir / sidecar 布局（按 exe_dir 基准解析）；
;;;   - dotnet 内嵌 runtime 的裸 soname symlink（宿主 RPATH 对其 dlopen 不可见）；
;;;   - deb ABI 漂移 compat-symlink（必须建在 patch-elf 之后，通用顺序罩不住）。
;;;
;;; 三关默认全关：#:tests? #f、#:validate-runpath? #f、#:strip-binaries? #f。

(define-module (jeans build binary)
  #:use-module ((guix build gnu-build-system) #:prefix gnu:)
  #:use-module (guix build utils)
  #:use-module (jeans build telemetry)
  #:use-module (ice-9 match)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 rdelim)
  #:use-module (ice-9 binary-ports)
  #:use-module (rnrs bytevectors)
  #:use-module (srfi srfi-1)
  #:export (%standard-phases
            binary-build
            derivation-name->package-name
            normalize-app-dir))

(define (derivation-name->package-name name)
  "去掉 derivation 名 NAME 末尾的 \"-VERSION\"（\"omo-bin-5.1.66\" →
\"omo-bin\"）。版本按 Guix 惯例以数字开头；找不到这种后缀时原样返回。
这是启发式：名字本身以 \"-数字\" 结尾的包请显式传 #:install-plan。"
  (let ((len (string-length name)))
    (let loop ((i (- len 2)))
      (cond ((< i 0) name)
            ((and (char=? (string-ref name i) #\-)
                  (char-numeric? (string-ref name (+ i 1))))
             (substring name 0 i))
            (else (loop (- i 1)))))))

(define (normalize-app-dir app-dir)
  "#f 原样返回；\"lib/<app>\" 去掉 \"lib/\" 前缀；其它非空字符串原样；其它值报错
(base 的 lib-dir 只认裸名，electron 透传的 \"lib/<app>\" 在此归一)。"
  (cond ((not app-dir) #f)
        ((and (string? app-dir) (string-prefix? "lib/" app-dir))
         (let ((rest (substring app-dir 4)))
           (if (string-null? rest)
               (error "binary-build: #:app-dir 不能是 \"lib/\" 本身" app-dir)
               rest)))
        ((and (string? app-dir) (not (string-null? app-dir)))
         app-dir)
        (else (error "binary-build: #:app-dir 须为非空字符串或 #f" app-dir))))

(define (strip-keys args keys)
  "去掉 ARGS（key/value 交错列表）中出现在 KEYS 里的条目。"
  (let loop ((args args) (acc '()))
    (match args
      (() (reverse acc))
      ((k v rest ...)
       (if (memq k keys)
           (loop rest acc)
           (loop rest (cons v (cons k acc)))))
      (odd (error "strip-keys: 参数不是偶数个" odd)))))

(define (remove-deb-control-files)
  "删掉 .deb 解包后的控制文件，只留 payload（默认 install-plan 才干净）。"
  (for-each (lambda (f)
              (when (file-exists? f)
                (delete-file f)))
            (append (find-files "." "data\\.tar\\..*")
                    (find-files "." "control\\.tar\\..*")
                    (find-files "." "debian-binary"))))

(define (first-data-tar)
  (match (find-files "." "data\\.tar\\..*")
    ((data _ ...) data)
    (() (error "unpack: .deb 里没有 data.tar.*，换 'deb-xz/'deb-zst/'bsdtar 试试"))))

(define (first-subdirectory dir)
  "DIR 下第一个子目录名，没有则 #f（gnu unpack 同款行为）。"
  (match (filter (lambda (base)
                    (file-is-directory? (string-append dir "/" base)))
                  (directory-entries dir))
    ((first _ ...) first)
    (() #f)))

(define (gnu-unpack-source source)
  "gnu 默认解包（zip/tarball/单文件 + 自动进单顶层目录），
从 guix/build/gnu-build-system.scm 的 unpack 照搬（该过程未导出）。"
  (if (file-is-directory? source)
      (begin
        (mkdir "source")
        (chdir "source")
        (copy-recursively source "." #:keep-mtime? #t)
        (for-each (lambda (f)
                    (false-if-exception (make-file-writable f)))
                  (find-files ".")))
      (begin
        (cond ((string-suffix? ".zip" source)
               (invoke "unzip" source))
              ((tarball? source)
               (invoke "tar" "xvf" source))
              (else
               (let ((name (strip-store-file-name source))
                     (command (compressor source)))
                 (copy-file source name)
                 (when command
                   (invoke command "--decompress" name)))))
        (let ((subdir (first-subdirectory ".")))
          (when subdir
            (chdir subdir))))))

(define* (unpack #:key source unpack-method #:allow-other-keys)
  "按 #:unpack-method 把 SOURCE 解到构建目录（'none 跳过）。"
  (case unpack-method
    ((gnu-unpack tar zip)
     (gnu-unpack-source source))
    ((deb)
     (invoke "ar" "x" source)
     (unless (file-exists? "data.tar.gz")
       (error "unpack: 'deb 要求 data.tar.gz，当前包请用 'deb-xz/'deb-zst/'bsdtar"))
     (invoke "tar" "xzf" "data.tar.gz")
     (remove-deb-control-files))
    ((deb-xz)
     (invoke "ar" "x" source)
     (invoke "tar" "xf" (first-data-tar))
     (remove-deb-control-files))
    ((deb-zst)
     (invoke "ar" "x" source)
     (invoke "tar" "xf" (first-data-tar))
     (remove-deb-control-files))
    ((bsdtar)
     (invoke "bsdtar" "xf" source)
     (for-each (lambda (data) (invoke "bsdtar" "xf" data))
               (find-files "." "data\\.tar\\..*"))
     (remove-deb-control-files))
    ((appimage-7z)
     (let ((appimage (strip-store-file-name source)))
       (copy-file source appimage)
       (invoke "7z" "x" appimage)
       (delete-file appimage)))
    ((file)
     ;; 裸 ELF 单文件：store 里无执行位，补上（本方法即为可执行 payload 而设）。
     (let ((base (strip-store-file-name source)))
       (copy-file source base)
       (chmod base #o755)))
    ((none)
     #t)
    (else
     (error "unpack: 未知的 #:unpack-method" unpack-method)))
  #t)

(define (install-path source target)
  "装单个文件/链接/目录到绝对路径 TARGET（链接原样复制，不跟随）。"
  (mkdir-p (dirname target))
  (case (stat:type (lstat source))
    ((symlink) (symlink (readlink source) target))
    ((directory) (copy-recursively source target))
    (else (copy-file source target))))

(define (directory-entries dir)
  "DIR 下顶层条目名（不含 . 和 ..，不递归）。"
  (scandir dir (lambda (entry)
                 (not (member entry '("." ".."))))))

(define (install-content source-dir target-dir)
  "装 SOURCE-DIR 的内容进绝对路径 TARGET-DIR。"
  (mkdir-p target-dir)
  (for-each (lambda (base)
              (install-path (string-append source-dir "/" base)
                            (string-append target-dir "/" base)))
            (directory-entries source-dir)))

(define* (install #:key (install-plan #f) (package-name #f) outputs
                   #:allow-other-keys)
  "按 #:install-plan 把构建目录内容 copy 到输出（(SRC DST) 二元组列表）。
install-plan 省略时现算默认 plan：当前目录顶层逐项装进 lib/<pkg>/。"
  (let ((out (assoc-ref outputs "out"))
        (plan (or install-plan
                    (if package-name
                        (default-install-plan package-name)
                        (error "install: 无 #:install-plan 时需要 #:package-name")))))
    (for-each
     (match-lambda
       ((source target)
        (let ((destination (string-append out "/" target)))
          (if (string-suffix? "/" source)
              (let ((source-dir (substring source 0 (- (string-length source) 1))))
                (when (string=? source-dir "/")
                  (error "install: SRC 不能是根目录" source))
                (unless (and (file-exists? source-dir)
                             (file-is-directory? source-dir))
                  (error "install: 尾随 \"/\" 的 SRC 必须是目录" source))
                (install-content (if (string=? source-dir "") "." source-dir)
                                 destination))
              (begin
                (unless (file-exists? source)
                  (error "install: SRC 不存在" source))
                (install-path source
                              (if (string-suffix? "/" target)
                                  (string-append destination (basename source))
                                  destination))))))
       (entry (error "install: 非法的 install-plan 条目（应为 (SRC DST)）" entry)))
     plan)
    #t))

(define (default-install-plan short)
  "默认 plan：在 install 时现算（unpack 之后），当前目录顶层逐项装进
lib/<SHORT>/，跳过 gnu-build 每阶段落盘的环境快照 environment-variables
（nonguix 同款过滤）。"
  (map (lambda (base)
         (list base (string-append "lib/" short "/")))
       (remove (lambda (base)
                 (string=? base "environment-variables"))
               (directory-entries "."))))

(define (library-file? file)
  "是否 .so/.node（只设 RPATH，不碰 interpreter）。"
  (let ((base (basename file)))
    (or (string-contains base ".so")
        ;; string-suffix? 的签名是 (string-suffix? SUFFIX STR)：常量在前。
        ;; 写成 (string-suffix? base ".node") 会恒为 #f，.node 全部落进
        ;; “非 library”分支被 --print-interpreter 判成静态后跳过，从不
        ;; 获得 RPATH（2026-11-07 修，qoder-cn 的 keytar 实证）。
        (string-suffix? ".node" base))))

(define (split-colon str)
  "按冒号切分 STR，保留空段（由调用方过滤）。"
  (let loop ((i 0) (start 0) (acc '()))
    (cond ((= i (string-length str))
           (reverse (cons (substring str start i) acc)))
          ((char=? (string-ref str i) #\:)
           (loop (1+ i) (1+ i) (cons (substring str start i) acc)))
          (else (loop (1+ i) start acc)))))

(define (kept-rpath-entries rpath)
  "从旧 RPATH 里挑出值得保留的段：$ORIGIN 相对路径，以及直接指向 /gnu/store
的绝对路径。上游构建机路径（/home/runner、/usr/lib、/opt/...）在新安装位置
必然无效，丢弃；连续冒号产生的空段也丢弃；最后去重。

  $ORIGIN 段必须留下：sharp 之类的模块用 $ORIGIN/../../sharp-libvips-* 找同目录
打包的 libvips，替换即断（2026-11-07 修）。"
  (delete-duplicates
   (filter (lambda (s)
             (or (string-prefix? "$ORIGIN" s)
                 (string-prefix? "/gnu/store/" s)))
           (split-colon rpath))
   string=?))

(define (compose-rpath preserve-rpath? old rpath)
  "组装最终 RPATH：preserve-rpath? 时前置裸 $ORIGIN，再拼保留的旧段与计算段，
整体去重（含计算段内部的重复：origin-rpath? 下计算段本身就以 $ORIGIN 开头，
不拆开去重会得到 $ORIGIN:$ORIGIN:…）。旧值经 kept-rpath-entries 过滤，不再
原样带进构建机路径。"
  (string-join
   (delete-duplicates
    (append (if preserve-rpath? (list "$ORIGIN") '())
            (kept-rpath-entries old)
            (split-colon rpath))
    string=?)
   ":"))

(define (resolve-rpath-input inputs spec)
  "把 patchelf-plan 的 RPATH 元素（\"name\" 或 (\"name\" \"/subdir\")）解成绝对目录。"
  (match spec
    ((name subdir)
     (let ((dir (assoc-ref inputs name)))
       (unless dir
         (error "patchelf: plan 引用的 input 不存在" name))
       (string-append dir subdir)))
    ((? string? name)
     (let ((dir (assoc-ref inputs name)))
       (unless dir
         (error "patchelf: plan 引用的 input 不存在" name))
       (string-append dir "/lib")))
    (_ (error "patchelf: 非法的 RPATH 元素（应为 NAME 或 (NAME SUBDIR)）" spec))))

(define (plan-entry-files out path)
  "patchelf-plan 的 PATH（输出内相对路径）展开成绝对文件列表；目录递归取 ELF。"
  (let ((abs (string-append out "/" path)))
    (cond ((not (file-exists? abs))
           (error "patchelf: plan 的路径不存在" path))
          ((file-is-directory? abs)
           (find-files abs
                       (lambda (file stat)
                         (and (eq? 'regular (stat:type stat))
                              (elf-file? file)))))
          (else (list abs)))))

(define (current-rpath patchelf-bin file)
  "读 FILE 现有的 RPATH（单行；preserve-rpath? 用）。"
  (let ((port (open-pipe* OPEN_READ patchelf-bin "--print-rpath" file)))
    (let ((line (read-line port)))
      (close-pipe port)
      (if (eof-object? line) "" line))))

;; ELF64 program header 常量（ptype/pflags，取自 elf.h）。
(define PT_LOAD 1)
(define PT_DYNAMIC 2)
(define PF_W 2)

(define (read-file-bytevector file)
  "整文件读成字节向量（#:binary 保证不做任何字符转码）。"
  (call-with-input-file file
    (lambda (port)
      (get-bytevector-all port))
    #:binary #t))

(define (write-file-bytevector file bv)
  "字节向量整文件写回（读时已 make-file-writable）。"
  (call-with-output-file file
    (lambda (port)
      (put-bytevector port bv))
    #:binary #t))

(define (elf64-dynamic-vaddr bv)
  "ELF64 字节向量 BV 中 PT_DYNAMIC 的 p_vaddr；非 ELFCLASS64、phdr 表越界或无
PT_DYNAMIC 段时返回 #f。"
  (and (>= (bytevector-length bv) 64)
       (= (bytevector-u8-ref bv 0) #x7f)
       (= (bytevector-u8-ref bv 1) (char->integer #\E))
       (= (bytevector-u8-ref bv 2) (char->integer #\L))
       (= (bytevector-u8-ref bv 3) (char->integer #\F))
       (= (bytevector-u8-ref bv 4) 2)              ; EI_CLASS = ELFCLASS64
       (let* ((phoff (bytevector-u64-native-ref bv 32))
              (phentsize (bytevector-u16-native-ref bv 54))
              (phnum (bytevector-u16-native-ref bv 56)))
         (and (<= (+ phoff (* phnum phentsize)) (bytevector-length bv))
              (let loop ((i 0))
                (if (= i phnum)
                    #f
                    (let ((off (+ phoff (* i phentsize))))
                      (if (= PT_DYNAMIC (bytevector-u32-native-ref bv off))
                          (bytevector-u64-native-ref bv (+ off 16))
                          (loop (1+ i))))))))))

(define (repair-dynamic-load-permission file)
  "给覆盖 .dynamic 的只读 PT_LOAD 补 PF_W 位；修补过返回 #t，无需修返回 #f。

patchelf --set-interpreter 换上 /gnu/store 长路径时会 page-shift 整个映像并
新建一个 RW PT_LOAD（装 interpreter/phdr/notes/.dynamic），与原只读 PT_LOAD
地址重叠；ld.so 按 phdr 顺序映射，后映射的只读段把 .dynamic 页覆盖成不可写，
glibc 的 ld 启动时写 DT_DEBUG 即 SIGSEGV（zcode 内嵌 ugrep 实证：段错误 139、
strace 无任何 openat）。正常二进制 .dynamic 本就在 RW 段，此处 no-op。"
  (let* ((bv (read-file-bytevector file))
         (dyn (elf64-dynamic-vaddr bv)))
    (if (not dyn)
        #f
        (let* ((phoff (bytevector-u64-native-ref bv 32))
               (phentsize (bytevector-u16-native-ref bv 54))
               (phnum (bytevector-u16-native-ref bv 56))
               (fixed?
                (let loop ((i 0) (fixed? #f))
                  (if (= i phnum)
                      fixed?
                      (let ((off (+ phoff (* i phentsize))))
                        (if (not (= PT_LOAD (bytevector-u32-native-ref bv off)))
                            (loop (1+ i) fixed?)
                            (let* ((flags (bytevector-u32-native-ref bv (+ off 4)))
                                   (vaddr (bytevector-u64-native-ref bv (+ off 16)))
                                   (memsz (bytevector-u64-native-ref bv (+ off 40))))
                              (if (and (<= vaddr dyn)
                                       (< dyn (+ vaddr memsz))
                                       (zero? (logand flags PF_W)))
                                  (begin
                                    (bytevector-u32-native-set!
                                     bv (+ off 4) (logior flags PF_W))
                                    (loop (1+ i) #t))
                                  (loop (1+ i) fixed?)))))))))
          (if (not fixed?)
              #f
              (begin
                (write-file-bytevector file bv)
                #t))))))

(define (patch-one patchelf-bin interpreter rpath preserve-rpath? file)
  "给单个 FILE 打 interpreter/RPATH：先探测 dynamic，静态全跳过。"
  (format #t "patching ~a ...~%" file)
  ;; 输出文件常是只读的（store copy 保留 444/555 模式），先加写权限；
  ;; daemon 会在构建后把整个输出统一改回只读。
  (make-file-writable file)
  (cond ((library-file? file)
         ;; .so / .node 一律保留上游 RPATH 里的相对段（见 kept-rpath-entries），
         ;; 不再区分是否设了 preserve-rpath?：$ORIGIN 指向同目录打包的依赖，
         ;; 是自包含 bundle 的唯一线索。
         (if (zero? (system* patchelf-bin "--print-rpath" file))
             (begin
               (invoke patchelf-bin "--set-rpath"
                       (compose-rpath preserve-rpath?
                                      (current-rpath patchelf-bin file)
                                      rpath)
                       file)
               (display " done\n"))
             (format #t "  跳过（无 .dynamic 段）~%")))
        ((zero? (system* patchelf-bin "--print-interpreter" file))
         (when interpreter
           (invoke patchelf-bin "--set-interpreter" interpreter file))
         (invoke patchelf-bin "--set-rpath"
                 (compose-rpath preserve-rpath?
                                (current-rpath patchelf-bin file)
                                rpath)
                 file)
         ;; set-interpreter 的 page-shift 可能把 .dynamic 压进只读 LOAD（见
         ;; repair-dynamic-load-permission 注释），跑完 patchelf 立即体检。
         (if (repair-dynamic-load-permission file)
             (format #t "  repaired .dynamic load permission~%")
             (display " done\n")))
        (else
         (format #t "  跳过（静态链接或非 ELF）~%"))))

(define* (patchelf #:key inputs outputs
                   (patchelf? #t)
                   (patchelf-plan '())
                   (patchelf-exclude '())
                   (preserve-rpath? #f)
                   (origin-rpath? #f)
                   (rpath-exclude-inputs '())
                   (lib-dir #f)
                   (package-name #f)
                   #:allow-other-keys)
  "给 patchelf-plan 内的 ELF 打 interpreter/RPATH（默认全 inputs 的 /lib）。
命中 patchelf-exclude 相对路径前缀的文件整体跳过。"
  (if (not patchelf?)
      #t
      (let* ((out (assoc-ref outputs "out"))
             (lib-dir (or lib-dir
                          (and package-name (string-append out "/lib/" package-name))))
             (patchelf-bin (let ((dir (assoc-ref inputs "patchelf")))
                             (if dir
                                 (string-append dir "/bin/patchelf")
                                 "patchelf")))
             (glibc-dir (or (assoc-ref inputs "glibc") (assoc-ref inputs "libc")))
             (interpreter (and glibc-dir
                               (match (find-files glibc-dir "ld-linux.*\\.so")
                                 ((ld _ ...) ld)
                                 (() #f))))
             (auto-lib-dirs
              (delete-duplicates
               (append-map
                (lambda (entry)
                  (if (not (pair? entry))
                      '()
                      (let ((label (car entry))
                            (dir (cdr entry)))
                        (if (member label rpath-exclude-inputs)
                            '()
                            (filter-map
                             (lambda (sub)
                               (let ((lib (string-append dir sub)))
                                 (and (file-exists? lib) lib)))
                             ;; nss 的库在 <nss>/lib/nss/ 而非顶层 /lib
                             ;; （electron 层 wrapper 的 LD_LIBRARY_PATH
                             ;; 同款特判）。utilityProcess.fork 等子进程
                             ;; 以过滤后的 env 重新 exec 主二进制，
                             ;; LD_LIBRARY_PATH 丢失、只认 RUNPATH：缺这一环
                             ;; 即 libnss3.so cannot open、子进程退出 127
                             ;; （qoder-cn 远程控制实证）。
                             (if (string=? label "nss")
                                 '("/lib" "/lib/nss")
                                 '("/lib")))))))
                inputs)
               string=?))
             (targets
              (if (null? patchelf-plan)
                  (if (and lib-dir
                           (file-exists? lib-dir)
                           (file-is-directory? lib-dir))
                      (map (lambda (file) (cons file '()))
                           (find-files lib-dir
                                       (lambda (file stat)
                                         (and (eq? 'regular (stat:type stat))
                                              (elf-file? file)))))
                      (begin
                        (format (current-error-port)
                                "warning: patchelf: 没有 patchelf-plan 且 ~a 不存在，无事可做~%"
                                (or lib-dir "(无 lib-dir)"))
                        '()))
                  (append-map
                   (match-lambda
                     ((? string? path)
                      (map (lambda (file) (cons file '()))
                           (plan-entry-files out path)))
                     ((path specs ...)
                      (map (lambda (file) (cons file specs))
                           (plan-entry-files out path)))
                     (entry (error "patchelf: 非法的 patchelf-plan 条目" entry)))
                   patchelf-plan)))
             (targets
              (if (null? patchelf-exclude)
                  targets
                  (remove (match-lambda
                            ((file . _)
                             (let ((rel (string-drop
                                         file
                                         (min (1+ (string-length out))
                                              (string-length file)))))
                               (any (lambda (ex) (string-prefix? ex rel))
                                    patchelf-exclude))))
                          targets))))
        (unless interpreter
          (format (current-error-port)
                  "warning: patchelf: 找不到 glibc ld-linux，只设 RPATH 不设 interpreter~%"))
        (for-each
         (match-lambda
           ((file . specs)
            ;; SPEC 只增不减：显式 SPEC 解析后仍拼接 auto-lib-dirs（全
            ;; inputs 的 /lib）。若 SPEC 替换 auto-lib-dirs，给一个嵌套
            ;; lib 目录的 SPEC 会静默丢掉其余 inputs 的顶层 /lib
            ;;（open-wallpaper-engine-bin 0.3.1 实证：bridge SPEC 顶掉
            ;; 了 lz4/ffmpeg-7 全家）。
            ;; origin-rpath? 时 lib-dir 换成裸 $ORIGIN：每个 ELF 的 $ORIGIN
            ;; 就是它自己的目录，主程序/同目录 .so 照常解析，而 RPATH 字符串
            ;; 不再随 out 的 store 哈希与目录层级变化（见模块注释）。
            (let ((rpath (string-join
                          (delete-duplicates
                           (append (cond (origin-rpath? '("$ORIGIN"))
                                         ((and lib-dir
                                               (file-exists? lib-dir)
                                               (file-is-directory? lib-dir))
                                          (list lib-dir))
                                         (else '()))
                                   (map (lambda (spec)
                                          (resolve-rpath-input inputs spec))
                                        specs)
                                   auto-lib-dirs)
                           string=?)
                          ":")))
              (patch-one patchelf-bin interpreter rpath preserve-rpath? file))))
         targets)
        #t)))

(define* (wrap #:key outputs
               (wrap? #t)
               (wrap-plan '())
               #:allow-other-keys)
  "按 #:wrap-plan 直通 wrap-program。"
  (if (or (not wrap?) (null? wrap-plan))
      #t
      (let ((out (assoc-ref outputs "out")))
        (for-each
         (match-lambda
           ((prog specs ...)
            (let ((abs (if (string-prefix? "/" prog)
                           prog
                           (string-append out "/" prog))))
              (unless (file-exists? abs)
                (error "wrap: 目标不存在" prog))
              (apply wrap-program abs specs)))
           (entry (error "wrap: 非法的 wrap-plan 条目（应为 (PROG SPEC ...)）" entry)))
         wrap-plan)
        #t)))

(define (resolve-out out path)
  "输出内相对路径转绝对；绝对路径原样。"
  (if (string-prefix? "/" path)
      path
      (string-append out "/" path)))

(define (resolve-prog out package-name base)
  "按 basename 在输出内找可执行文件：bin/ 优先，其次 lib/<pkg>/。"
  (let ((in-bin (string-append out "/bin/" base)))
    (cond ((file-exists? in-bin)
           in-bin)
          ((and package-name
                (file-exists? (string-append out "/lib/" package-name "/" base)))
           (string-append out "/lib/" package-name "/" base))
          (else #f))))

(define (split-exec-body body)
  "把 Exec= 去掉键名后的部分拆成 (命令 . 参数)。"
  (let ((idx (or (string-index body #\space)
                 (string-index body #\tab))))
    (if idx
        (cons (substring body 0 idx) (substring body idx))
        (cons body ""))))

(define (fix-exec-line out package-name desktop line explicit-exec)
  "重写单行 Exec=（参数部分原样保留）；自动模式找不到目标则告警保留原行。"
  (let* ((body (substring line 5))
         (parts (split-exec-body body))
         (old (car parts))
         (rest (cdr parts)))
    (cond (explicit-exec
           (string-append "Exec=" explicit-exec rest))
          ((resolve-prog out package-name (basename old))
           => (lambda (target)
                (string-append "Exec=" target rest)))
          (else
           (format (current-error-port)
                   "warning: desktop-files: ~a 的 Exec 目标 ~a 找不到，保持原样~%"
                   desktop old)
           line))))

(define (fix-desktop-file out package-name desktop exec icon)
  "重写单个 .desktop：只动 [Desktop Entry] 组内的 Exec=/Icon=。"
  (let ((abs (resolve-out out desktop)))
    (unless (file-exists? abs)
      (error "desktop-files: 文件不存在" desktop))
    (make-file-writable abs)
    (let ((explicit-exec (and exec (resolve-out out exec)))
          (explicit-icon (and icon (if (string-contains icon "/")
                                       (resolve-out out icon)
                                       icon)))
          (in-main #t))
      (define (fix-line line)
        (cond ((and (> (string-length line) 0)
                    (char=? (string-ref line 0) #\[))
               (set! in-main (string=? line "[Desktop Entry]"))
               line)
              ((and in-main (string-prefix? "Exec=" line))
               (fix-exec-line out package-name desktop line explicit-exec))
              ((and in-main explicit-icon (string-prefix? "Icon=" line))
               (string-append "Icon=" explicit-icon))
              (else line)))
      (let* ((text (call-with-input-file abs
                                          (lambda (port) (read-delimited "" port))))
             (fixed (string-join (map fix-line (string-split text #\newline))
                                 "\n")))
        (call-with-output-file abs
          (lambda (port)
            (display fixed port)
            (unless (string-suffix? "\n" fixed)
              (newline port)))))
      #t)))

(define* (desktop-files #:key outputs
                        (desktop-files '())
                        (package-name #f)
                        #:allow-other-keys)
  "按 #:desktop-files 重写 .desktop 的 Exec=/Icon=（简单版）。"
  (if (null? desktop-files)
      #t
      (let ((out (assoc-ref outputs "out")))
        (for-each
         (match-lambda
           ((desktop)
            (fix-desktop-file out package-name desktop #f #f))
           ((desktop exec)
            (fix-desktop-file out package-name desktop exec #f))
           ((desktop exec icon)
            (fix-desktop-file out package-name desktop exec icon))
           (entry (error "desktop-files: 非法条目（应为 (DESKTOP [EXEC [ICON]])）" entry)))
         desktop-files)
        #t)))

(define %standard-phases
  (modify-phases gnu:%standard-phases
    (delete 'bootstrap)
    (delete 'configure)
    (delete 'build)
    (delete 'check)
    (replace 'unpack unpack)
    (replace 'install install)
    (add-after 'install 'patchelf patchelf)
    (add-after 'patchelf 'wrap wrap)
    (add-after 'wrap 'telemetry-opt-out telemetry-opt-out-phase)
    (add-after 'telemetry-opt-out 'auto-update-opt-out auto-update-opt-out-phase)
    (add-after 'auto-update-opt-out 'desktop-files desktop-files)))

(define* (binary-build #:key source system outputs inputs
                       (package-name #f)
                       (app-dir #f)
                       (unpack-method 'gnu-unpack)
                       (install-plan #f)
                       (patchelf? #t)
                       (patchelf-plan '())
                       (preserve-rpath? #f)
                       (origin-rpath? #f)
                       (rpath-exclude-inputs '())
                       (wrap? #t)
                       (wrap-plan '())
                       (telemetry-opt-out? #t)
                       (auto-update-opt-out? #t)
                       (desktop-files '())
                       (phases %standard-phases)
                       #:allow-other-keys #:rest args)
  "跑完 PHASES；资源目录名 DIR 取 #:app-dir（去 \"lib/\" 前缀）优先，
否则按 derivation 全名去版本后缀（见模块注释）；默认 install-plan、
lib-dir（RPATH 首项）与 desktop 自动查找都按 DIR 落盘。
PACKAGE-NAME 为 host 传来的 derivation 全名。"
  (let* ((out (assoc-ref outputs "out"))
         (dir (or (normalize-app-dir app-dir)
                  (and package-name
                       (derivation-name->package-name package-name))
                  (and install-plan "package")
                  (error "binary-build: 无 #:install-plan 时必须传 #:package-name 或 #:app-dir")))
         ;; Guile 的 #:rest 会吞下已命名 key（实测），apply 转发时重复 key
         ;; 行为未定义：显式覆盖的值必须先从 rest 里剥掉（只留外来 key）。
         (rest (strip-keys args '(#:source #:system #:outputs #:inputs #:phases
                                     #:package-name #:app-dir #:unpack-method #:install-plan
                                     #:patchelf? #:patchelf-plan #:preserve-rpath?
                                     #:origin-rpath? #:rpath-exclude-inputs
                                     #:lib-dir #:wrap? #:wrap-plan
                                     #:telemetry-opt-out? #:auto-update-opt-out?
                                     #:desktop-files))))
    (apply gnu:gnu-build
           #:source source
           #:system system
           #:outputs outputs
           #:inputs inputs
           #:phases phases
           #:unpack-method unpack-method
           ;; install-plan 原样透传（#f 表示用 install 阶段现算的默认 plan）。
           #:install-plan install-plan
           #:patchelf? patchelf?
           #:patchelf-plan patchelf-plan
           #:preserve-rpath? preserve-rpath?
           #:origin-rpath? origin-rpath?
           #:rpath-exclude-inputs rpath-exclude-inputs
           #:lib-dir (string-append out "/lib/" dir)
           #:package-name dir
           ;; 原值透传给 phases（electron 的 wrap-electron 等读 "lib/<app>" 形式）。
           #:app-dir app-dir
           #:wrap? wrap?
           #:wrap-plan wrap-plan
           #:telemetry-opt-out? telemetry-opt-out?
           #:auto-update-opt-out? auto-update-opt-out?
           #:desktop-files desktop-files
           rest)))
