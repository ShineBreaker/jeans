;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only
;;;
;;; Print the build system of every package defined under this channel's
;;; modules/ directory, one "name<TAB>build-system" line per package.
;;;
;;; package_scope.py reads this to split the auto-update run in two: packages
;;; the channel compiles from source move on the weekly run, everything it only
;;; repackages (prebuilt binaries, fonts, themes, data) stays on the
;;; three-times-a-week run.
;;;
;;; The build system has to be read from the evaluated package, not from the
;;; .scm text: `inherit' and `hidden-package' wrappers make the source-level
;;; field unreliable, and the channel already leans on both.
;;;
;;; Usage: guix repl -L modules -L /tmp/nonguix \
;;;            scripts/check-updates/package-scope.scm
;;;
;;; `guix package -A' cannot be used instead: it prints one entry per package
;;; name, so a channel package shadowing a same-named upstream package
;;; (python-jieba, python-pywayland) is missing from its output.

(use-modules (gnu packages)
             (guix build-system)
             (guix diagnostics)                 ; location-file
             (guix packages))

(define (channel-package? package)
  "Return true if PACKAGE is defined in this channel's modules/ tree.

Location paths are relative to the load path, so the check is on the
`jeans/packages/' suffix rather than on `modules/jeans/'."
  (let ((location (package-location package)))
    (and location
         (string-contains (location-file location) "jeans/packages/"))))

(fold-packages
 (lambda (package accumulator)
   (when (channel-package? package)
     (format #t "~a\t~a~%"
             (package-name package)
             (build-system-name (package-build-system package))))
   accumulator)
 '())
