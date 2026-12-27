;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

;;; (guix licenses) 未收录的命名许可证。

(define-module (jeans licenses)
  #:use-module ((guix licenses) #:prefix license:)
  #:export (mitnc-1.0))

;; 与上游 monorepo 的定义保持一致（modules/monorepo/utils.scm）：
;; source-available，非 OSI 开源。
(define mitnc-1.0
  (license:license "MITNC-1.0"
                   "https://github.com/the-shop/mitnc/blob/main/LICENSE"
                   "MIT + NO CLAUDE License (LicenseRef-MITNC-1.0), source-available and not OSI open source"))
