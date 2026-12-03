;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;; SPDX-FileCopyrightText: 2026 Hilton Chain <hako@ultrarare.space>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

;; Guix Home service for Neomacs, adapted from Rosenthal's
;; home-emacs-service-type by Hilton Chain
;; (modules/rosenthal/home/services/emacs.scm of
;; https://codeberg.org/ferllings/rosenthal, itself inspired by
;; https://codeberg.org/guix/guix/pulls/2395).
;;
;; The Rosenthal mechanism is kept: neomacs and the extensions manifest
;; are combined into an internal profile; a program-file wrapper sets
;; the profile's aggregated search paths (EMACSLOADPATH et al.) and
;; execs the profile entry matching argv[0]'s basename (neomacs or
;; neomacsclient); a trivial wrapper package exposes those entry points
;; plus the desktop entry and icon, repointed at the wrapper.  This way
;; every launch path -- shell, desktop file, daemon -- sees the
;; extensions, regardless of whether the profile environment was
;; sourced.  Deviation from the original: the wrapper propagates the
;; child's exit status (system* returns a raw wait status; Rosenthal
;; leaves it as the script's unused return value, always exiting 0), so
;; e.g. neomacsclient used as $EDITOR reports failures to its caller.
;;
;; Unlike the Rosenthal original, the daemon is named.  Upstream 0.0.20
;; gave `--fg-daemon=NAME' a GNU-compatible lifecycle (socket, orderly
;; shutdown on TERM/HUP) and made daemon start-up headless-safe, but the
;; unnamed daemon still binds $XDG_RUNTIME_DIR/emacs/server, the same
;; socket a GNU Emacs daemon uses.  The named daemon binds
;; emacs/neomacs instead, so both can coexist (verified against 0.0.21).
;;
;; A daemon inherits the display available when it starts; one started
;; without a display cannot open its first graphical connection later
;; (upstream limitation as of 0.0.21).  The service therefore should be
;; given 'graphical-session in its shepherd-requirement: niri has
;; already pushed WAYLAND_DISPLAY/DISPLAY into the Shepherd environment
;; with `herd set-environment' by the time that service is up.
;;
;; The wrapper points neomacsclient at the named daemon through
;; EMACS_SOCKET_NAME, since the client's unnamed default would reach for
;; GNU's `server' socket.

(define-module (jeans home services emacs-xyz)
  ;; Utilities
  #:use-module (guix gexp)
  #:use-module (guix modules)
  #:use-module (guix packages)
  #:use-module (guix profiles)
  #:use-module (guix records)
  #:use-module (guix search-paths)
  ;; Guix System - services
  #:use-module (gnu services)
  #:use-module (gnu services configuration)
  ;; Guix Home - services
  #:use-module (gnu home services)
  #:use-module (gnu home services shepherd)
  ;; Guix build systems
  #:use-module (guix build-system trivial)
  ;; Jeans packages
  #:autoload   (jeans packages emacs-xyz) (neomacs-bin)
  #:export (home-neomacs-service-type
            home-neomacs-configuration
            home-neomacs-configuration?))

;;;
;;; Configuration record.
;;;

(define-configuration/no-serialization home-neomacs-configuration
  (neomacs
   (file-like neomacs-bin)
   "The Neomacs package to use.  This selects the version, the same way
Rosenthal's @code{home-emacs-service-type} takes an @code{emacs} package:
@code{neomacs-bin} (default) is the released @file{.deb} repackaged,
@code{neomacs-next} is the same editor built from source at a pinned
upstream commit.  Any package that installs @file{bin/neomacs},
@file{bin/neomacsclient} and the FHS layout the binary probes for
(@file{share/neomacs}, @file{libexec/neomacs}) works; both channel
packages do.")
  (packages
   (manifest (manifest '()))
   "A manifest (@pxref{Writing Manifests,,, guix, GNU Guix Reference Manual})
of Emacs Lisp extensions to install alongside Neomacs.  Extensions
byte-compiled by GNU Emacs load fine (Neomacs reads standard .elc); the
@code{site-start.el} shipped by the Neomacs package picks up their
versioned @file{share/emacs/site-lisp} directories through
@code{EMACSLOADPATH}.")
  (shepherd-requirement
   (list-of-symbols '())
   "List of Shepherd services that must be started before the Neomacs
daemon.  Include @code{'graphical-session} to let the daemon inherit the
session's display; a daemon started without one cannot open graphical
frames later."))

;;;
;;; Wrapper package.
;;;

(define home-neomacs-package
  (match-record-lambda <home-neomacs-configuration>
      (neomacs packages)
    (let* ((home-neomacs-profile
            (profile
              (name "home-neomacs-profile")
              (content (manifest
                         (cons (package->manifest-entry neomacs)
                               (manifest-entries packages))))))
           (home-neomacs-search-paths
            (map search-path-specification->sexp
                 (manifest-search-paths
                  (profile-content home-neomacs-profile))))
           (home-neomacs-program
            (program-file "home-neomacs-program"
              (with-imported-modules
                  (source-module-closure
                   '((guix search-paths)
                     (guix build utils)))
                #~(begin
                    (use-modules (ice-9 match)
                                 (guix search-paths)
                                 (guix build utils))
                    (let ((profile #$home-neomacs-profile))
                      ;; See also (@ (guix profiles) load-profile).
                      (for-each
                       (match-lambda
                         ((($ <search-path-specification> variable _ separator) . value)
                          (let ((current (getenv variable)))
                            (setenv variable
                                    (if current
                                        (if separator
                                            (string-append value separator current)
                                            value)
                                        value)))))
                       (evaluate-search-paths
                        (map sexp->search-path-specification
                             '#$home-neomacs-search-paths)
                        (list profile)))
                      (match (command-line)
                        ((cmd . args)
                         (let ((entry (basename cmd)))
                           ;; The daemon is named to coexist with GNU
                           ;; Emacs (see the header); keep the client's
                           ;; default endpoint in sync, but never
                           ;; override an explicit choice.
                           (when (and (string=? entry "neomacsclient")
                                      (not (getenv "EMACS_SOCKET_NAME")))
                             (setenv "EMACS_SOCKET_NAME" "neomacs"))
                           (let ((status
                                  (apply system*
                                         (string-append profile "/bin/" entry)
                                         args)))
                             (exit (cond
                                    ((status:exit-val status))
                                    ((status:term-sig status)
                                     => (lambda (sig) (+ 128 sig)))
                                    (else 1)))))))))))))
      (package
        (inherit neomacs)
        (name "neomacs-wrapper")
        (source #f)                         ;nothing to unpack
        (build-system trivial-build-system)
        (arguments
         (list #:modules '((guix build utils))
               #:builder
               #~(begin
                   (use-modules (guix build utils))
                   (let ((bin (in-vicinity #$output "bin")))
                     (mkdir-p bin)
                     ;; The runtime mode derives from argv[0]'s basename
                     ;; (neomacs vs. neomacsclient), so name the symlinks
                     ;; after the real entry points.
                     (with-directory-excursion bin
                       (for-each (lambda (name)
                                   (symlink #$home-neomacs-program name))
                                 '("neomacs" "neomacsclient"))))
                   ;; The profile is a symlink farm: single-provider
                   ;; directories, and the files inside merged ones, are
                   ;; symlinks into the entries.  Follow them, or the desktop
                   ;; file below would stay a symlink into the read-only store
                   ;; and substitute* could not rewrite it.
                   ;;
                   ;; A package may ship neither, either, or both of the
                   ;; mirrored trees; a missing one is not an error, it just
                   ;; leaves the wrapper without that asset.
                   (for-each
                    (lambda (path)
                      (let ((src (in-vicinity #$home-neomacs-profile path))
                            (dst (in-vicinity #$output path)))
                        (when (file-exists? src)
                          (mkdir-p (dirname dst))
                          (copy-recursively src dst #:follow-symlinks? #t))))
                    ;; Neither channel package installs share/info or
                    ;; share/man: the release .deb ships none, and
                    ;; neomacs-next keeps its manuals under
                    ;; share/neomacs/info, where the binary finds them
                    ;; through its runtime root.  So these two are all
                    ;; there is to mirror.
                    '("share/applications"
                      "share/icons"))
                   ;; Repoint the desktop entry at the wrapper, so that
                   ;; launching from a menu goes through the program that
                   ;; sets the search paths.  Two shapes occur: the package
                   ;; ships an absolute Exec naming its own store path (both
                   ;; channel packages, via patch-dot-desktop-files), or a
                   ;; bare Exec=neomacs, which would resolve through PATH.
                   ;; Substituting the bare name is anchored to Exec= so a
                   ;; file that mentions the word elsewhere is left alone.
                   (let ((applications
                          (in-vicinity #$output "share/applications")))
                     (when (directory-exists? applications)
                       (substitute*
                           (find-files applications "\\.desktop$")
                         ((#$neomacs) #$output)
                         (("^Exec=neomacs( |$)" _ rest)
                          (string-append "Exec=" #$output "/bin/neomacs"
                                         rest))))))))
        (native-inputs '())
        (inputs '())
        (propagated-inputs '())
        (outputs '("out"))))))

;;;
;;; Shepherd service.
;;;

(define (home-neomacs-shepherd config)
  (match-record config <home-neomacs-configuration>
      (shepherd-requirement)
    (let ((neomacs (home-neomacs-package config)))
      (list (shepherd-service
              (documentation "Run the Neomacs daemon.")
              (provision '(neomacs-daemon))
              (requirement shepherd-requirement)
              (modules '((shepherd support)))
              (start
               #~(lambda args
                   ((make-forkexec-constructor
                     (list #$(file-append neomacs "/bin/neomacs")
                           "--fg-daemon=neomacs")
                     #:log-file (in-vicinity %user-log-dir
                                             "neomacs-daemon.log")
                     ;; Inherit the environment pushed into Shepherd by
                     ;; `herd set-environment' after graphical-session;
                     ;; the daemon cannot open a display it did not
                     ;; inherit at start-up.
                     #:environment-variables (environ))
                    args)))
              (stop #~(make-kill-destructor)))))))

;;;
;;; Service type.
;;;

(define home-neomacs-service-type
  (service-type
    (name 'home-neomacs)
    (extensions
     (list (service-extension home-profile-service-type
                              (compose list home-neomacs-package))
           (service-extension home-shepherd-service-type
                              home-neomacs-shepherd)))
    (default-value (home-neomacs-configuration))
    (description "Install Neomacs, together with the Emacs Lisp extensions
of the configured manifest, into the home profile, and run its daemon.")))
