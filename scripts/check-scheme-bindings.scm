;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only
;;;
;;; Commentary:
;;;
;;; check-scheme-bindings.scm --- 检查 Scheme 脚本各分支里的未绑定全局引用
;;;
;;; 本脚本由 blueprint.scm 的 `check-bindings` 命令通过 `guix repl` 调用。
;;;
;;; program-file、gexp 生成的脚本在构建期不检查全局变量是否绑定：未绑定
;;; 的引用要到运行到那一行才报错，没走到的分支测不出来。这里把脚本的每个
;;; 顶层表达式编译到 tree-il——只执行顶层的 use-modules 来建立导入环境，
;;; 其余一律不求值——全局的引用与赋值都会落成 toplevel-ref / toplevel-set /
;;; module-ref / module-set 节点，再逐个对照「导入模块的导出 + core + 脚本内
;;; define」。
;;;
;;; core 名单按运行本脚本的这个 Guile 判断。产物脚本的 shebang 指向 store
;;; 里的另一个 Guile 时，再让那个版本核对一遍。
;;;
;;; 用法（一般用 `blue check-bindings` 即可）：
;;;
;;;   guix repl scripts/check-scheme-bindings.scm <脚本>
;;;
;;; 传入的必须是构建出来的脚本产物，所以要先构建再检查。
;;; 退出码：0 干净，1 有未绑定引用，2 用法不对。
;;;
;;; 覆盖边界：只回答「有没有绑定」。拼错成另一个已经存在的绑定、实参个数
;;; 不对、导入模块自身的惰性求值问题、经 eval 或 module-ref 动态取的名字，
;;; 都查不出来。

(use-modules (language tree-il)       ; tree-il-fold 与各类节点
             (system base compile)    ; compile
             (ice-9 match)            ; match
             (ice-9 popen)            ; open-pipe*
             (ice-9 rdelim)           ; read-line
             (ice-9 regex)            ; string-match
             (srfi srfi-1))           ; delete-duplicates、filter-map

(define target
  (match (command-line)
    ((_ file) file)
    (_ (begin
         (format (current-error-port)
                 "用法：guix repl ~a <脚本>~%"
                 (car (command-line)))
         (exit 2)))))

(define (read-forms file)
  (call-with-input-file file
    (lambda (port)
      (let loop ((acc '()))
        (let ((form (read port)))
          (if (eof-object? form)
              (reverse acc)
              (loop (cons form acc))))))))

;; 只在顶层序列（begin / eval-when）里执行 use-modules，建立导入环境
(define (import-top-level! form)
  (match form
    (('use-modules . _) (eval form (current-module)))
    (('begin . body) (for-each import-top-level! body))
    (('eval-when _ . body) (for-each import-top-level! body))
    (_ #f)))

;; 全局的引用与赋值在 tree-il 里只有四种形态：本模块的 define、引用与赋值，
;; 以及显式的 (@ 模块 名字) 引用与赋值
(define (collect form)
  (tree-il-fold
   (lambda (node acc)
     (cond ((toplevel-define? node)
            (cons (list 'define (toplevel-define-name node)) acc))
           ((module-ref? node)
            (cons (list 'module (module-ref-mod node)
                        (module-ref-name node) (module-ref-public? node))
                  acc))
           ((module-set? node)
            (cons (list 'module (module-set-mod node)
                        (module-set-name node) (module-set-public? node))
                  acc))
           ((toplevel-ref? node)
            (cons (list 'toplevel (toplevel-ref-name node)) acc))
           ;; set! 一个从未定义的全局，运行时和引用一样报未绑定
           ((toplevel-set? node)
            (cons (list 'toplevel (toplevel-set-name node)) acc))
           (else acc)))
   (lambda (node acc) acc)
   '()
   (compile form #:from 'scheme #:to 'tree-il #:env (current-module))))

(define (visible-here? name)
  ;; 与运行时的查找规则一致：先看本模块，再顺着 use-modules 导入找
  (and (module-variable (current-module) name) #t))

(define (in-guile? name)
  (and (module-variable (resolve-module '(guile)) name) #t))

(define (shebang-guile file)
  ;; 产物脚本的 shebang 指向 store 里某个版本的 Guile，未必是正在运行的这个
  (catch #t
    (lambda ()
      (call-with-input-file file
        (lambda (port)
          (let ((match (string-match "^#!([^ ]+)" (read-line port))))
            (and=> match
                   (lambda (match)
                     (let ((program (match:substring match 1)))
                       (and (string-suffix? "/guile" program) program))))))))
    (const #f)))

(define (ask-guile guile expr)
  ;; 在另一个 Guile 里求值 EXPR，返回它打印的那一行；起不来时返回 #f
  (catch #t
    (lambda ()
      (let* ((port (open-pipe* OPEN_READ guile "--no-auto-compile" "-c" expr))
             (line (read-line port))
             (status (close-pipe port)))
        (and (zero? status) (string? line) line)))
    (const #f)))

(define (check-with-script-guile names)
  ;; 让目标脚本自己的 Guile 判断这些 core 名字在它那里是否存在
  (cond ((null? names) #t)
        (else
         (let* ((guile (shebang-guile target))
                (version-there (and guile (ask-guile guile "(display (version))")))
                (expr (format #f "\
(let ((names '~a))
  (display (filter (lambda (name)
                     (not (module-variable (resolve-module '(guile)) name)))
                   names)))"
                              names))
                (missing (and version-there
                              (let ((line (ask-guile guile expr)))
                                (and line (with-input-from-string line read))))))
           (cond
            ((not guile) #t)
            ((not version-there)
             (format #t "脚本 shebang 里的 ~a 起不来，~a 个 core 名字未核对~%"
                     guile (length names))
             #f)
            ((equal? version-there (version)) #t)
            ((not missing)
             (format #t "脚本自身的 Guile ~a 未能核对 ~a 个 core 名字~%"
                     version-there (length names))
             #f)
            (else
             (format #t "脚本自身的 Guile ~a：~a 个 core 名字~a~%"
                     version-there (length names)
                     (if (null? missing)
                         "都存在"
                         (format #f "里缺 ~a" missing)))
             (null? missing)))))))

(define forms (read-forms target))
(for-each import-top-level! forms)

(let* ((nodes (append-map collect forms))
       (defined
        (delete-duplicates
         (filter-map (lambda (node)
                       (and (eq? (car node) 'define) (cadr node)))
                     nodes)))
       (globals
        (delete-duplicates
         (filter-map (lambda (node)
                       (and (eq? (car node) 'toplevel) (cadr node)))
                     nodes)))
       (unbound
        (remove (lambda (name)
                  (or (member name defined) (visible-here? name)))
                globals))
       ;; 显式的 (@ 模块 名字) 引用与赋值，编译期并不检查那个模块存不存在
       (unresolved
        (filter-map (lambda (node)
                      (match node
                        (('module module name _)
                         (and (not (catch #t
                                      (lambda ()
                                        (module-variable (resolve-module module)
                                                         name))
                                      (const #f)))
                              (cons module name)))
                        (_ #f)))
                    (delete-duplicates
                     (filter (lambda (node) (eq? (car node) 'module))
                             nodes))))
       (core (filter in-guile? (remove (lambda (name) (member name defined))
                                       globals))))
  (format #t "~a：全局引用 ~a 个，脚本内定义 ~a 个；按 Guile ~a 判断，未绑定 ~a 个~a~%"
          target (length globals) (length defined) (version)
          (+ (length unbound) (length unresolved))
          (cond ((null? unresolved)
                 (if (null? unbound) "" (format #f "：~a" unbound)))
                (else
                 (format #f "~a；引用或赋值了不存在模块里的名字 ~a"
                         (if (null? unbound) "" (format #f "：~a" unbound))
                         unresolved))))
  (exit (if (and (null? unbound)
                 (null? unresolved)
                 (check-with-script-guile core))
            0
            1)))
