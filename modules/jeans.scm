;;; SPDX-FileCopyrightText: 2025 Hilton Chain <hako@ultrarare.space>
;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans))

(eval-when (eval load compile)
           (begin
             (define %public-modules
                '((gnu)
                  (guix utils)
                  (jeans licenses)
                  (jeans telemetry)
                  (jeans packages agent)
                  (jeans packages android)
                  (jeans packages autolith)
                  (jeans packages browser)
                  (jeans packages containers)
                  (jeans packages databases)
                  (jeans packages desktop)
                  (jeans packages editor)
                  (jeans packages emacs-xyz)
                  (jeans packages fonts)
                  (jeans packages games)
                  (jeans packages golang)
                  (jeans packages hardware)
                  (jeans packages java)
                  (jeans packages lisp)
                  (jeans packages rust-crates)
                  (jeans packages theme)
                  (jeans packages nix-ld)
                  (jeans packages npu)
                  (jeans packages python-xyz)
                  (jeans packages terminals)
                  (jeans packages tools)

                  (jeans home services desktop)
                  (jeans home services emacs-xyz)
                  (jeans home services hardware)
                  (jeans home services telemetry)
                  (jeans home services tools)
                  (jeans services android)
                  (jeans services hardware)
                  (jeans services networking)
                  (jeans services nix-ld)
                  (jeans services secure-boot)
                  (jeans services tools)))

             (for-each (let ((i (module-public-interface (current-module))))
                         (lambda (m)
                           (module-use! i
                                        (resolve-interface m))))
                       %public-modules)))
