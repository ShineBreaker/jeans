;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;
;;; nosd 主题包定义移植自 nosd-pkgs channel 的 guix/nosd/themes.scm（44fbf88）。

(define-module (jeans packages theme)
  #:use-module (guix build-system trivial)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system copy)
  #:use-module (guix build-system meson)
  #:use-module (guix build-system python)
  #:use-module (guix build-system qt)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module ((guix licenses)
                #:prefix license:)
  #:use-module (gnu packages)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages build-tools)
  #:use-module (gnu packages check)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gettext)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages gstreamer)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages qt)
  #:use-module (gnu packages web)
  #:use-module (gnu packages xorg))

;; (base32 "0000000000000000000000000000000000000000000000000000")
; for test.

(define-public colloid-gtk-theme
  (package
    (name "colloid-gtk-theme")
    (version "2026-08-08")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/vinceliuice/Colloid-gtk-theme")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256

        (base32 "143j57cx1gapkb148bnhpzazg0wndrsc8iixisjwwdri5vjmflyq"))
       (modules '((guix build utils)))
       (snippet
        '(for-each (lambda (file)
                     (let ((css
                            (string-append
                             (substring file 0 (- (string-length file) 5))
                             ".css")))
                       (when (file-exists? css)
                         (delete-file css))))
                   (find-files "." "\\.scss$")))))
    (build-system gnu-build-system)
    (arguments
     `(#:configure-flags
       (list "--dest"
             (string-append (assoc-ref %outputs "out") "/share/themes")
             "--theme" "all")
       #:tests? #f ;no tests
       #:phases (modify-phases %standard-phases
                  (delete 'bootstrap)
                  (delete 'configure)
                  (delete 'build)
                  (replace 'install
                    (lambda* (#:key configure-flags #:allow-other-keys)
                      (mkdir-p (cadr (or (member "--dest" configure-flags)
                                         (member "-d" configure-flags))))
                      (apply invoke "./install.sh" configure-flags))))))
    (inputs (list gtk-engines))
    (native-inputs (list ;("coreutils" ,coreutils)
                         gtk+ sassc))
    (home-page "https://github.com/vinceliuice/Colloid-gtk-theme")
    (synopsis "Colloid GTK theme for Linux")
    (description
     "Colloid gtk theme for linux.")
    (license (list ;According to COPYING.
                   license:gpl3
                   ;Some style sheets.
                   license:lgpl2.1
                   ; Some icons
                   license:cc-by-sa4.0))))

(define-public vimix-gtk-themes
  (package
    (name "vimix-gtk-themes")
    (version "2025-06-20")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/vinceliuice/Vimix-gtk-themes")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0xgqgha21d198dc1cq4ysdylwn4db5w70mbixr7830sswszvl6dr"))
       (modules '((guix build utils)
                  (ice-9 regex)
                  (srfi srfi-26)))
       (snippet '(begin
                   (for-each (lambda (f)
                               (let* ((r (make-regexp "\\.scss"))
                                      (f* (regexp-substitute #f
                                                             (regexp-exec r f)
                                                             'pre ".css")))
                                 (if (file-exists? f*)
                                     (delete-file f*))))
                             (find-files "." ".*\\.scss")) #t))))
    (build-system gnu-build-system)
    (arguments
     `(#:configure-flags (list "--dest"
                               (string-append (assoc-ref %outputs "out")
                                              "/share/themes") "--theme" "all")
       #:tests? #f ;no tests
       #:phases (modify-phases %standard-phases
                  (delete 'bootstrap)
                  (delete 'configure)
                  (replace 'build
                    (lambda _
                      (invoke "./parse-sass.sh")))
                  (replace 'install
                    (lambda* (#:key configure-flags #:allow-other-keys)
                      (mkdir-p (cadr (or (member "--dest" configure-flags)
                                         (member "-d" configure-flags))))
                      (apply invoke "./install.sh" configure-flags) #t)))))
    (inputs (list gtk-engines))
    (native-inputs (list ;("coreutils" ,coreutils)
                         gtk+ sassc))
    (home-page "https://github.com/vinceliuice/Vimix-gtk-themes")
    (synopsis
     "Vimix is a flat Material Design theme for GTK 3, GTK 2 and Gnome-Shell etc.")
    (description
     "Vimix is a flat Material Design theme for GTK 3,
      GTK 2 and Gnome-Shell which supports GTK 3 and GTK 2 based desktop
      environments like Gnome, Unity, Budgie, Pantheon, XFCE, Mate, etc.")
    (license (list ;According to COPYING.
                   license:gpl3
                   ;Some style sheets.
                   license:lgpl2.1
                   ; Some icons
                   license:cc-by-sa4.0))))

;; The Qt5 style engine, split out like Arch's kvantum-qt5 package: Guix's
;; `kvantum' only builds the Qt6 engine.  The theme assets are deliberately
;; not duplicated here so that this package can coexist with `kvantum' in one
;; profile; install `kvantum' or a theme package for theme assets and put the
;; profile's lib/qt5/plugins directory on QT_PLUGIN_PATH.
(define-public kvantum-qt5
  (package
    (name "kvantum-qt5")
    (version "1.1.9")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/tsujan/Kvantum")
             (commit (string-append "V" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1w8m2k7534i04q18rc9zxil0759zzjzqlzryynkw304cbwz1zm62"))
       (patches (search-patches "jeans/patches/kvantum-qt5-xdg-dirs-support.patch"))))
    (build-system qt-build-system)
    (arguments
     (list
      #:tests? #f                       ;no tests
      #:qtbase qtbase-5
      #:configure-flags #~(list "-DENABLE_QT5=ON")
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'chdir
            (lambda _
              (chdir "Kvantum")))
          (add-after 'chdir 'patch-style-dir
            (lambda _
              (substitute* "style/CMakeLists.txt"
                (("\\$\\{KVANTUM_STYLE_DIR\\}")
                 (string-append #$output "/lib/qt5/plugins/styles"))))))))
    (inputs (list libx11 qtsvg-5 qtx11extras))
    (synopsis "SVG-based theme engine for Qt5")
    (description
     "Kvantum is an SVG-based theme engine for Qt, tuned to KDE and LXQt, with
an emphasis on elegance, usability and practicality.  This package provides
the Qt5 style plugin only; install @code{kvantum} for the theme manager, the
Qt6 engine and the bundled themes.")
    (home-page "https://github.com/tsujan/Kvantum")
    (properties `((release-tag-prefix . "^V")))
    (license license:gpl3+)))

;; Only the Kvantum themes are packaged from the Vimix-kde repository: full
;; KDE support is not available in Guix, so the remaining components are of
;; no use here.
(define-public vimix-kvantum-themes
  (package
    (name "vimix-kvantum-themes")
    (version "2021-09-05")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/vinceliuice/Vimix-kde")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "03gs4hxnwkvyxg6wmhlilvc3srdq7vhvsyhrmz5d36ad3n4ar8pm"))))
    (build-system copy-build-system)
    (arguments
     `(#:install-plan '(("Kvantum" "share/Kvantum"))
       #:phases (modify-phases %standard-phases
                  (delete 'build))))
    (inputs (list kvantum))
    (home-page "https://github.com/vinceliuice/Vimix-kde")
    (synopsis "Vimix Kvantum themes for KDE Plasma")
    (description
     "Vimix is a flat Design theme for KDE Plasma desktop.  This package
provides only its Kvantum themes.")
    (license (list license:gpl3 license:lgpl2.1 license:cc-by-sa4.0))))

(define-public orchis-kde-themes
  ;; 上游不打 tag，追踪 main 分支 HEAD；由 guix refresh 的
  ;; latest-git-commit updater 自动更新 commit 和 revision。
  (let ((commit "b2a96919eee40264e79db402b915f926436100ad")
        (revision "0"))
    (package
      (name "orchis-kde-themes")
      (version (git-version "2025-10-18" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/vinceliuice/Orchis-kde")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32
           "0jn0n8187nn1d1j2w3qj32nd3zvr2v2d2qzv8lvxhdfpp5b41vcq"))))
      (build-system copy-build-system)
      (arguments
       `(#:install-plan '(
         ("aurorae" "share/aurorae/themes")
         ("color-schemes" "share/color-schemes")
         ("Kvantum" "share/Kvantum")
         ("plasma/desktoptheme" "share/plasma/desktoptheme")
         ("plasma/look-and-feel" "share/plasma/look-and-feel"))
         #:phases (modify-phases %standard-phases
                    (delete 'build))))
      (inputs (list kvantum))
      (home-page "https://github.com/vinceliuice/Orchis-kde")
      (synopsis "Orchis themes for KDE Plasma")
      (description
       "Orchis is a Material Design theme for the KDE Plasma desktop.  This
package provides its Aurorae, color scheme, Kvantum, Plasma desktop, and look
and feel components.")
      (properties `((with-latest-git-commit . #t)))
      (license (list license:gpl3 license:lgpl2.1 license:cc-by-sa4.0)))))

(define-public colloid-kde-themes
  ;; 上游不打 tag，追踪 main 分支 HEAD；由 guix refresh 的
  ;; latest-git-commit updater 自动更新 commit 和 revision。
  (let ((commit "b768904d10ba9fcb95abfb59538eab100b1fed1e")
        (revision "0"))
    (package
      (name "colloid-kde-themes")
      (version (git-version "2025-07-06" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/vinceliuice/Colloid-kde")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
           (base32 "0c4nhc9nh8mb17iyi5vzqd4r3365sqggzxwyhyiqvlqgfcgblrh9"))))
      (build-system copy-build-system)
      (arguments
       `(#:install-plan '(
         ("aurorae" "share/aurorae/themes")
         ("color-schemes" "share/color-schemes")
         ("Kvantum" "share/Kvantum")
         ("plasma/desktoptheme" "share/plasma/desktoptheme")
         ("plasma/look-and-feel" "share/plasma/look-and-feel")
         ("wallpapers" "share/wallpapers"))
         #:phases (modify-phases %standard-phases
                    (delete 'build))))
      (inputs (list kvantum))
      (home-page "https://github.com/vinceliuice/Colloid-kde")
      (synopsis "Colloid themes for KDE Plasma")
      (description
       "Colloid is a Material Design theme for the KDE Plasma desktop.  This
package provides its Aurorae, color scheme, Kvantum, Plasma desktop, look and
feel, and wallpaper components.")
      (properties `((with-latest-git-commit . #t)))
      (license (list license:gpl3 license:lgpl2.1 license:cc-by-sa4.0)))))

;;;
;;; nosd theme components.  Taken over from the nosd-pkgs channel
;;; (guix/nosd/themes.scm at 44fbf88).  Each component is fetched from its own
;;; release archive on ShineBreaker/monorepo (the archive root is the component
;;; directory), so they can be bumped independently; the Python updater follows
;;; each <component>-v* series via release-tag-prefix.

(define-public nosd-gtk-theme
  (package
    (name "nosd-gtk-theme")
    (version "0.4.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "nosd-gtk-theme-v" version "/nosd-gtk-theme-" version ".tar.gz"))
       (sha256 (base32 "1ysarmy0rz3b8fcv4a7965vmrhy3bzrnv5q190ckzfbbp6cp3z2g"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("nosd" "share/themes/nosd")
          ("nosd-dark" "share/themes/nosd-dark")
          ("README.md" "share/doc/nosd-gtk-theme/")
          ("README.zh_CN.md" "share/doc/nosd-gtk-theme/")
          ("CHANGELOG.md" "share/doc/nosd-gtk-theme/")
          ("LICENSE" "share/doc/nosd-gtk-theme/"))))
    ;; gtk-engines supplies the GTK 2 murrine engine the themes draw with.
    (inputs (list gtk-engines))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "DDE 15-style GTK themes for the nosDshell desktop")
    (description
     "The nosd and nosd-dark GTK 2/3/4 themes (including Cinnamon,
GNOME Shell, Metacity, Unity and Xfwm4 skins).  Every colour literal is
routed through @@define-color so nosDshell can inject a wallpaper-derived
palette without editing any theme file.  Shape tokens follow
@file{spec/tokens.toml} in the nosd monorepo.")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^nosd-gtk-theme-v")))
    (license license:gpl3+)))

(define-public nosd-kvantum-theme
  (package
    (name "nosd-kvantum-theme")
    (version "0.5.2")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "nosd-kvantum-theme-v" version "/"
             "nosd-kvantum-theme-" version ".tar.gz"))
       (sha256 (base32 "1rzwqsrw6jf4xpckyg1zik5rqwk4wcs09gnjy883q9swihg9yqdw"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("nosd" "share/Kvantum/nosd")
          ("CHANGELOG.md" "share/doc/nosd-kvantum-theme/"))))
    ;; kvantum provides the Qt-side style plugin consuming the theme.
    (inputs (list kvantum))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "nosd Kvantum theme for Qt applications")
    (description
     "The nosd and nosdDark Kvantum widget themes shipped for nosDshell,
with the light theme and its dark variant in the same directory (the layout
Kvantum uses to pick a variant by QStyle key).  Installs as
@file{share/Kvantum/nosd}; nosDshell renders its own
wallpaper-derived colours into the user copy at runtime.")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^nosd-kvantum-theme-v")))
    (license license:gpl3+)))

(define-public fcitx5-theme-nosd
  (package
    (name "fcitx5-theme-nosd")
    (version "1.2.1")
    (source
     (origin
       (method url-fetch)
       (uri (string-append
             "https://github.com/ShineBreaker/monorepo/releases/download/"
             "fcitx5-theme-nosd-v" version "/"
             "fcitx5-theme-nosd-" version ".tar.gz"))
       (sha256 (base32 "14by283l9l1j9hhyc58dgvjllxbrgrjd42jcfj440509km5qkaqr"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("nosd" "share/fcitx5/themes/nosd")
          ("nosd-dark" "share/fcitx5/themes/nosd-dark")
          ("README.md" "share/doc/fcitx5-theme-nosd/")
          ("CHANGELOG.md" "share/doc/fcitx5-theme-nosd/"))))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "deepin-style fcitx5 input method skins")
    (description
     "The nosd and nosd-dark fcitx5 skins for the nosDshell desktop,
installed under @file{share/fcitx5/themes/}.")
    (properties `((upstream-name . "nosd")
                  (release-tag-prefix . "^fcitx5-theme-nosd-v")))
    (license license:gpl3+)))

;;; Union of all theme components — the one-stop install matching the old
;;; nosd-app-themes package's coverage (plus the fcitx5 skins).
(define-public nosd-themes
  (package
    (name "nosd-themes")
    (version (package-version nosd-gtk-theme))
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build union))
      #:builder
      #~(begin
          (use-modules (guix build union))
          (union-build #$output
                       (list #$nosd-gtk-theme
                             #$nosd-kvantum-theme
                             #$fcitx5-theme-nosd)))))
    (inputs (list nosd-gtk-theme nosd-kvantum-theme fcitx5-theme-nosd))
    (home-page "https://github.com/ShineBreaker/monorepo/tree/main/apps/linux/nosd")
    (synopsis "All nosd themes (GTK + Kvantum + fcitx5)")
    (description
     "Union package installing every nosd theme component at once:
nosd-gtk-theme, nosd-kvantum-theme and fcitx5-theme-nosd.")
    (license license:gpl3+)))
