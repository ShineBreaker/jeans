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
;;; Usage:
;;;
;;;   GUIX_PACKAGE_PATH="$PWD/modules" guix repl -L modules -L /tmp/nonguix \
;;;       -- scripts/check-updates/package-scope.scm
;;;
;;; GUIX_PACKAGE_PATH is load-bearing: `guix repl -L' only extends %load-path,
;;; while the package scan walks %package-module-path, which is GUIX_PACKAGE_PATH
;;; plus the *current profile's* channels.  Without it this script enumerates
;;; whatever jeans checkout the profile has (an old one, or none — which is the
;;; 0-package CI failure of 2026-12-03), never the working tree.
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

;; Enumerate every channel package with its evaluated build system.  The scan
;; walks %package-module-path, so GUIX_PACKAGE_PATH (see the header) decides
;; which tree this reads.
(fold-packages
 (lambda (package accumulator)
   (when (channel-package? package)
     (format #t "~a\t~a~%"
             (package-name package)
             (build-system-name (package-build-system package))))
   accumulator)
 '())

;; Where the enumeration came from, for the CI log.  %package-module-path is
;; GUIX_PACKAGE_PATH plus the current profile's channels; the latter all live
;; under /gnu/store, so the non-store entries are the working-tree (or
;; explicitly requested) module directories.  Printing "none" means the scan
;; only saw profile channels — either the stale jeans checkout the profile
;; carries, or nothing at all (the 0-package CI failure of 2026-12-03).
(define working-tree-dirs '())

(for-each
 (lambda (entry)
   (let ((directory (if (pair? entry) (car entry) entry)))
     (when (and (string? directory)
                (not (string-prefix? "/gnu/store/" directory)))
       (set! working-tree-dirs (cons directory working-tree-dirs)))))
 (%package-module-path))

(format (current-error-port) "package-scope: working-tree module dirs: ~a~%"
        (if (null? working-tree-dirs)
            "none (GUIX_PACKAGE_PATH unset)"
            (string-join (reverse working-tree-dirs) " ")))
