;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans packages fonts)
  #:use-module (ice-9 regex)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module ((nonguix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix build-system font)
  #:use-module (guix build-system gnu)
  #:use-module (guix build-system meson)
  #:use-module (guix build-system trivial)
  #:use-module (guix build-system copy)
  #:use-module (gnu packages)
  #:use-module (gnu packages c)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages fontutils)
  #:use-module (gnu packages gd)
  #:use-module (gnu packages gettext)
  #:use-module (gnu packages glib)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages perl)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages python)
  #:use-module (gnu packages python-compression)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages sdl)
  #:use-module (gnu packages xorg))

(define-public font-maple-font-nf-cn
  (package
    (name "font-maple-font-nf-cn")
    (version "7.9")
    (source (origin
              (method url-fetch)
              (uri (string-append
                    "https://github.com/subframe7536/maple-font/releases/download/v"
                    version "/MapleMono-NF-CN-unhinted.zip"))
              (sha256
               (base32
                "1b3wbgd9gngwv61ybinwxkpmyam2b7fdxxmfzvgiah6g68lm525b"))))
    (build-system font-build-system)
    ;; Asset name carries no version ("MapleMono-NF-CN-unhinted.zip");
    ;; upstream-name must equal the asset prefix for the github updater's
    ;; /download/v<version>/<name>.* rewrite template to match.
    (properties `((upstream-name . "MapleMono-NF-CN-unhinted")))
    (home-page "https://font.subf.dev/")
    (synopsis "Rounded monospace font with ligatures and Nerd Font icons")
    (description
     "Maple Mono is an open source monospace font with rounded corners,
ligatures, Nerd Font icons for editors and terminals, and fine-grained
customization options.")
    (license license:silofl1.1)))

(define-public font-misans
  (package
    (name "font-misans")
    (version "2.0")
    (source
     (origin
       (method url-fetch)
       (uri "https://hyperos.mi.com/font-download/MiSans.zip")
       (sha256
        (base32
         "1nc1gfdmc112axbws98y8k2s3g09arpg7vgq5mhj4n834z41zamn"))))
    (build-system font-build-system)

    (native-inputs
     (list
      (list "font-license"
            (local-file
             (canonicalize-path
              (search-path %load-path "jeans/licenses/misans.txt"))
             "misans.txt"))))

    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'add-license
            (lambda* (#:key inputs #:allow-other-keys)
              (copy-file (assoc-ref inputs "font-license")
                         "LICENSE"))))))

    (home-page "https://hyperos.mi.com/font/")
    (synopsis "Font family for Xiaomi HyperOS")
    (description
     "MiSans is a font family for Xiaomi HyperOS, introduced in 2021 with MIUI 13.
A precursor, Mi Lanting, was launched with MIUI 8 in 2016.  MiSans Global
debuted in 2023.")
    (license (license:nonfree "file://LICENSE"))))

;; font-nerd-symbols is already in upstream Guix (gnu/packages/fonts.scm) at
;; the same version, built by running the nerd-fonts patcher.  A second
;; public package with that name makes `guix lint` and `guix install`
;; ambiguous.  Use the upstream package.

(define-public font-nerd-font-iosevka
  (package
    (name "font-nerd-font-iosevka")
    (version "3.5.1")
    (source
     (origin
      (method url-fetch)
      (uri (string-append
            "https://github.com/ryanoasis/nerd-fonts/releases/download/v"
            version "/Iosevka.tar.xz"))
      (sha256
       (base32 "0mzjnn1qwnj6z2k5bivbsmyr8wd6pivpcywp5xv5cmwmqcfym51v"))))
    (build-system font-build-system)
    ;; Versionless asset name; see font-maple-font-nf-cn for the rationale.
    (properties `((upstream-name . "Iosevka")))
    (license (list license:expat
                   license:cc-by4.0
                   license:unlicense
                   license:asl2.0
                   license:silofl1.1))
    (home-page "https://www.nerdfonts.com/")
    (synopsis "Iosevka font patched with Nerd Font icons")
    (description "Nerd Fonts patches developer-targeted fonts with many
additional glyphs and icons.  This package provides its patched Iosevka font,
including symbols from Font Awesome, Devicons, Octicons, and others.")))

;; ════════════════════════════════════════════════════════════════════
;; Sarasa Gothic Nerd Fonts（jonz94/Sarasa-Gothic-Nerd-Fonts）
;; ════════════════════════════════════════════════════════════════════
;;
;; 48 个预编译变体 zip（8 style × 6 region），每 zip 10 个平铺 TTF。
;; 以下区域由 scripts/check-updates/handlers/sarasa_nerd_fonts.py 专用
;; updater 维护：叶包块只改写第四个字符串实参（hash），共享版本变量
;; %sarasa-nerd-version 只改写它自己的 define 行——不要手工调整这些
;; 块的形状（一个字符串一行、hash 是最后一个字符串实参），否则
;; updater 解析失败。
;;
;; 模块化安装的动机（agenote 20261130-020632 / 20261109-014136）：
;; - Guix 官方 font-sarasa-gothic 只有 TTC 形态（10 TTC/480 face/818 MiB），
;;   Chromium 150+ 的 generic family 路径会静默拒绝 TTC，且不能按需安装；
;; - jonz94 的 Nerd 补丁版全部以单 TTF 发布，48 个 zip 总量约 14 GiB，
;;   整体安装太重——按 style × region 拆成叶包后可只装需要的部分。
;;
;; 自动更新：48 个叶包是 make-sarasa-gothic-nerd-font 构造器调用。guix
;; refresh 的 package-field-location 只认字面 (package ...) 形式（实证：
;; guix/packages.scm field-value-location 用 syntax-case 匹配 head 为
;; package/package-inherit 的表达式），构造器形式永远报 "no version
;; field"——config.json 的 refresh_exclude 已登记全部叶包。

(define %sarasa-nerd-version "1.0.43-0")

(define %sarasa-nerd-style-descriptions
  ;; style → 拉丁字形与引号/破折号宽度语义（上游 docs/ttf-font-family-name.md）
  '(("gothic" . "proportional Latin glyphs (Inter) with full-width quotes")
    ("ui"     . "proportional Latin glyphs (Inter) with narrow quotes")
    ("mono"   . "monospace Latin glyphs (Iosevka) with full-width em dashes")
    ("term"   . "monospace Latin glyphs (Iosevka) with half-width em dashes")
    ("fixed"  . "monospace Latin glyphs (Iosevka) without ligatures")))

(define %sarasa-nerd-region-descriptions
  ;; region → 汉字字形标准（沿用思源黑体记号）
  '(("cl" . "Classical orthography")
    ("hc" . "Hong Kong orthography")
    ("j"  . "Japanese orthography")
    ("k"  . "Korean orthography")
    ("sc" . "Simplified Chinese orthography")
    ("tc" . "Traditional Chinese orthography")))

(define* (make-sarasa-gothic-nerd-font version style region hash
                                       #:key (slab? #f))
  ;; 构造 Sarasa Gothic Nerd Fonts 的一个变体包。VERSION 是上游 release
  ;; tag 去掉前缀 v（形如 1.0.43-0，主版本与更纱黑体上游对齐，连字符后
  ;; 是该批 Nerd 补丁的序号）；STYLE 是 gothic/ui/mono/term/fixed 之一；
  ;; REGION 是 cl/hc/j/k/sc/tc 之一；SLAB? 选择 slab（粗衬线）变体；HASH
  ;; 是 sarasa-<style>[-slab]-<region>-nerd-font.zip 的 sha256 base32。
  ;; 上游 release 资产文件名不带版本号，uri 里唯一的版本成分在 tag 段。
  (let* ((style-key (if slab? (string-append style "-slab") style))
         (asset (string-append "sarasa-" style-key "-" region "-nerd-font"))
         (style-desc (assoc-ref %sarasa-nerd-style-descriptions style))
         (region-desc (assoc-ref %sarasa-nerd-region-descriptions region))
         (display-style (string-capitalize style)))
    (package
      (name (string-append "font-sarasa-gothic-nerd-" style-key "-" region))
      (version version)
      (source
       (origin
         (method url-fetch)
         (uri (string-append
               "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts"
               "/releases/download/v" version "/" asset ".zip"))
         (sha256 (base32 hash))))
      (build-system font-build-system)
      ;; 不设 upstream-name property：guix refresh 反正写不了盘（构造器
      ;; 形式），不识别资产反而让 refresh dry-run 对这 48 个包保持静默。
      (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
      (synopsis (string-append "Sarasa " display-style
                               (if slab? " Slab" "") " "
                               (string-upcase region)
                               " font patched with Nerd Font icons"))
      (description
       (string-append
        "Sarasa Gothic is a CJK programming font based on Inter, Iosevka and
Source Han Sans.  This package provides its " display-style
        (if slab? " Slab" "") " style (" style-desc ") for the "
        region-desc ", patched with Nerd Font icons.  This package distributes
the precompiled TTF files published by jonz94/Sarasa-Gothic-Nerd-Fonts.  It
installs ten individual TTF typefaces covering the regular and italic series
of five weights.  The TTF
family name is \"Sarasa " display-style (if slab? " Slab" "") " "
        (string-upcase region) " Nerd Font\" (plus \" SemiBold\" etc.
suffixes for the non-Regular weight families), distinct from the unpatched
Sarasa families."))
      ;; 字体本身是 SIL OFL-1.1（上游 README「Fonts are under the SIL Open
      ;; Font License 1.1」）；补丁工具的 MIT 许可证只覆盖仓库脚本。
      (license license:silofl1.1))))

;;
;; 48 个叶包（8 style × 6 region，按 style 分组）
;;

;;; gothic
(define-public font-sarasa-gothic-nerd-gothic-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "gothic"
    "cl"
    "1sgasj92q9v9wyznwi0vmmbkws0ri8nk5cm799f3663l6nkvv84l"))
(define-public font-sarasa-gothic-nerd-gothic-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "gothic"
    "hc"
    "0lacsyn388k5gkk8w5d0dp0v6pzh9qsyss0nfh6cv9ws6f8yll85"))
(define-public font-sarasa-gothic-nerd-gothic-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "gothic"
    "j"
    "1sfmxrmjz3v0cd0sbxrs8k6wcc57827ql7qqq0ph1jlg6mhd39yj"))
(define-public font-sarasa-gothic-nerd-gothic-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "gothic"
    "k"
    "06xa2aajxv54sw19jff76ika0r03778azpp6kcmj26k6n1m790k7"))
(define-public font-sarasa-gothic-nerd-gothic-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "gothic"
    "sc"
    "0anzl0qkw9l5aqszym8wn52aryp0fxrxfh29w8j2h5xg5h7iy2am"))
(define-public font-sarasa-gothic-nerd-gothic-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "gothic"
    "tc"
    "0cq4j6yvf9hy29hsiakxiyrg9fihahsgv92b2z7msbn9wm3a4fpr"))

;;; ui
(define-public font-sarasa-gothic-nerd-ui-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "ui"
    "cl"
    "157i8c7ry8phyfpsp1c75pivl94baiilil4jy5vshy0988khqr9r"))
(define-public font-sarasa-gothic-nerd-ui-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "ui"
    "hc"
    "1367mvxc3varwjxcjvbiiyg6qr406vlv5sqddx8k9y81rj4skqh8"))
(define-public font-sarasa-gothic-nerd-ui-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "ui"
    "j"
    "0g96q3g70swmcg6qhhpxdz8gdw6j67bsm9kym4b7ysll1f4xvvp7"))
(define-public font-sarasa-gothic-nerd-ui-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "ui"
    "k"
    "1r6xpnzb2pqdd7mh0fw3pnrspqb159b4qcy81kbk0gwdy8wi2h8f"))
(define-public font-sarasa-gothic-nerd-ui-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "ui"
    "sc"
    "1l79rri60c8dhv7v6cjhicbpq2rl3q0ghdfsq1yc7mn2s15ypmaj"))
(define-public font-sarasa-gothic-nerd-ui-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "ui"
    "tc"
    "11g9avl0iqdmw8p9cl8y62lqaxa2m8iwq46nypl66p1dm1nhw5hz"))

;;; mono
(define-public font-sarasa-gothic-nerd-mono-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "cl"
    "0s8fv8sx6kdg2sjhwc6k9xf1wg6wpfcgc5fldr6b2hj6n0sm2vql"))
(define-public font-sarasa-gothic-nerd-mono-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "hc"
    "1l7b92sf6y34b0fcnlsbrvyycqv4y8zwkjz1vq2sdz2m018ws7yi"))
(define-public font-sarasa-gothic-nerd-mono-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "j"
    "03imw9f2y4jldnw04v66kcq698w9ggdhsys0mvw1rgizypc3cr0k"))
(define-public font-sarasa-gothic-nerd-mono-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "k"
    "1fvarcc7k425mhrlx58b64jiidz2f59cnym6fkyf7wsmp7y5i24k"))
(define-public font-sarasa-gothic-nerd-mono-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "sc"
    "02fmxrl1nqjvrfg206xzqp2xbdh1j3sr8g55aamdmafhhxh9ldza"))
(define-public font-sarasa-gothic-nerd-mono-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "tc"
    "1p0zvpl8cd7ggm6gzpvk915s7xplgfs55ifkw3vy9573wq8ij1cg"))

;;; term
(define-public font-sarasa-gothic-nerd-term-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "cl"
    "1jdwr4vlvrgxz6q2qkw9af0r6gy93hs1krbs9xgbiyhmwy67kn88"))
(define-public font-sarasa-gothic-nerd-term-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "hc"
    "1jmffrwpvb9905jybz50bmg2qmhnqq9hd286rpw69dl021dqbhw9"))
(define-public font-sarasa-gothic-nerd-term-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "j"
    "0d3az56arazqfdwjbhsbpkmzalwk09bx074332k9rq6fj4q5sgpz"))
(define-public font-sarasa-gothic-nerd-term-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "k"
    "0kxvla2b4w2pcnp11vv0zi71d6ajjz2341zj077ygm5vigawqzhi"))
(define-public font-sarasa-gothic-nerd-term-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "sc"
    "1sm850i21bbv32a7lrqydfpqx4v8r3f5674mf18rx7r2wjsds5ny"))
(define-public font-sarasa-gothic-nerd-term-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "tc"
    "0bq1qlaznp9xqbk4m7js1k3zv53k3fn3ys8l3qdsl5fz3ss3cbhl"))

;;; fixed
(define-public font-sarasa-gothic-nerd-fixed-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "cl"
    "1lh80ygmfkkq07md0v02j40i3hpf6wivd4w5b0743va7j49n66a7"))
(define-public font-sarasa-gothic-nerd-fixed-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "hc"
    "099p5g119aljb9gmv7ws8j47x0aj58j8q0wdzngf88zygwhvkv0d"))
(define-public font-sarasa-gothic-nerd-fixed-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "j"
    "1bxvnydzx8nqbb9xrb6zc3h0g62wai2yahdh50q2bq321wrb5hg3"))
(define-public font-sarasa-gothic-nerd-fixed-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "k"
    "0zhj7basxx6irp6g39amlfgg22ndlhhqc8vl2ykfx4b4zblklhp9"))
(define-public font-sarasa-gothic-nerd-fixed-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "sc"
    "168i4i19lsahq40vi976mw7mr7r8rx0yd6sgavf88jph79m3n99r"))
(define-public font-sarasa-gothic-nerd-fixed-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "tc"
    "0ig6p5nr1g483q6k8czbk3c78jw5b2x4r5hs3m5pj717vzkx48k9"))

;;; mono-slab
(define-public font-sarasa-gothic-nerd-mono-slab-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "cl"
    "075wz9jr4clxfx1ar6n76s94dg34dx6pbg9ahswyqnbv3iaya3n8"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-mono-slab-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "hc"
    "1hyfflzk1hc1lnpk1qmlg1s5bx4fvzyhhli5jza2lzi4znxvwag3"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-mono-slab-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "j"
    "1fnmk3bzgnpfskkrp8hjnm9zf9qay57f5qz61gwm9x61b7025b5r"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-mono-slab-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "k"
    "00851ldgwjizm4ykp8k7i12wzibc59g6mrvrqcqrw6k1gy6spnpk"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-mono-slab-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "sc"
    "10b9v1bpn0msfkcmzcbajrl79piybss1fal94f43aczilvbig8kc"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-mono-slab-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "mono"
    "tc"
    "12rindz0nh03skl8ppib8dn17s2ba13a138c1bwa9br4z3hsrk30"
    #:slab? #t))

;;; term-slab
(define-public font-sarasa-gothic-nerd-term-slab-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "cl"
    "03120h62pw2sr6bvdw1r9hfpq95gn0kn2s6j7pfgwx3x6nqghl27"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-term-slab-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "hc"
    "0drh3n45djkc5qpny5mf157p8xzv09nrgaiha9jglyzp50cvzbgf"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-term-slab-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "j"
    "0vv4v9qmn73ymxc8riall4fqvb242cysy15fs5plza2y4in4ndm9"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-term-slab-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "k"
    "0wqaqnn3xmg7xybjxwh96d311m4n10xmijirb7nrjqip5hqasjld"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-term-slab-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "sc"
    "030vqlbzgjmanldsjlgzgslf9q4fiw06p1f1b4np4pvy4bfhh6mj"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-term-slab-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "term"
    "tc"
    "168f0z2j1kskzscrjkbsb7qlrxlnvdfccywg89hzpbj9hqj1868i"
    #:slab? #t))

;;; fixed-slab
(define-public font-sarasa-gothic-nerd-fixed-slab-cl
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "cl"
    "0n405kby9dgm9pvnj5hpvcfakkc255962z5mzakxr5mrj35vk2ln"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-fixed-slab-hc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "hc"
    "00n3ca0xpalnbwl3b8flrizwczhvdlwv66ni2iabh7cpi28i6k41"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-fixed-slab-j
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "j"
    "1xcwnj5cpz643lriwm83dr6r1zabljw92bfw96lk56vz26wbr4ac"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-fixed-slab-k
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "k"
    "1axrkgcw3h5f6xy8v2q8n9n00fsmrx3b4jh9bg79c64mi6zmbgqf"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-fixed-slab-sc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "sc"
    "14sx85k904p93z6vjflz707kkhzj14jpcrg6kshalz6n79kb8qyd"
    #:slab? #t))
(define-public font-sarasa-gothic-nerd-fixed-slab-tc
  (make-sarasa-gothic-nerd-font
    %sarasa-nerd-version
    "fixed"
    "tc"
    "1q54ybsyf643pd3njab7n2mmrmd4a948qp4z1pj6mwr2yc1jap2k"
    #:slab? #t))

;;
;; 地区聚合包：propagated-inputs 只引用该地区 8 个 style 叶包
;;

(define-public font-sarasa-gothic-nerd-cl
  (package
    (name "font-sarasa-gothic-nerd-cl")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-cl
        ,font-sarasa-gothic-nerd-ui-cl
        ,font-sarasa-gothic-nerd-mono-cl
        ,font-sarasa-gothic-nerd-term-cl
        ,font-sarasa-gothic-nerd-fixed-cl
        ,font-sarasa-gothic-nerd-mono-slab-cl
        ,font-sarasa-gothic-nerd-term-slab-cl
        ,font-sarasa-gothic-nerd-fixed-slab-cl))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis "Sarasa Gothic fonts patched with Nerd Font icons (Classical region)")
    (description
     "This is a convenience package pulling in all eight style variants of the
Sarasa Gothic Nerd Fonts family for the Classical (CL) region:
Gothic, UI, Mono, Term, Fixed, Mono Slab, Term Slab and Fixed Slab.  Each style
provides ten typefaces.  Install individual
font-sarasa-gothic-nerd-<style>-<region> packages instead when disk usage
matters.")
    (license license:silofl1.1)))

(define-public font-sarasa-gothic-nerd-hc
  (package
    (name "font-sarasa-gothic-nerd-hc")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-hc
        ,font-sarasa-gothic-nerd-ui-hc
        ,font-sarasa-gothic-nerd-mono-hc
        ,font-sarasa-gothic-nerd-term-hc
        ,font-sarasa-gothic-nerd-fixed-hc
        ,font-sarasa-gothic-nerd-mono-slab-hc
        ,font-sarasa-gothic-nerd-term-slab-hc
        ,font-sarasa-gothic-nerd-fixed-slab-hc))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis "Sarasa Gothic fonts patched with Nerd Font icons (Hong Kong region)")
    (description
     "This is a convenience package pulling in all eight style variants of the
Sarasa Gothic Nerd Fonts family for the Hong Kong (HC) region:
Gothic, UI, Mono, Term, Fixed, Mono Slab, Term Slab and Fixed Slab.  Each style
provides ten typefaces.  Install individual
font-sarasa-gothic-nerd-<style>-<region> packages instead when disk usage
matters.")
    (license license:silofl1.1)))

(define-public font-sarasa-gothic-nerd-j
  (package
    (name "font-sarasa-gothic-nerd-j")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-j
        ,font-sarasa-gothic-nerd-ui-j
        ,font-sarasa-gothic-nerd-mono-j
        ,font-sarasa-gothic-nerd-term-j
        ,font-sarasa-gothic-nerd-fixed-j
        ,font-sarasa-gothic-nerd-mono-slab-j
        ,font-sarasa-gothic-nerd-term-slab-j
        ,font-sarasa-gothic-nerd-fixed-slab-j))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis "Sarasa Gothic fonts patched with Nerd Font icons (Japanese region)")
    (description
     "This is a convenience package pulling in all eight style variants of the
Sarasa Gothic Nerd Fonts family for the Japanese (J) region:
Gothic, UI, Mono, Term, Fixed, Mono Slab, Term Slab and Fixed Slab.  Each style
provides ten typefaces.  Install individual
font-sarasa-gothic-nerd-<style>-<region> packages instead when disk usage
matters.")
    (license license:silofl1.1)))

(define-public font-sarasa-gothic-nerd-k
  (package
    (name "font-sarasa-gothic-nerd-k")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-k
        ,font-sarasa-gothic-nerd-ui-k
        ,font-sarasa-gothic-nerd-mono-k
        ,font-sarasa-gothic-nerd-term-k
        ,font-sarasa-gothic-nerd-fixed-k
        ,font-sarasa-gothic-nerd-mono-slab-k
        ,font-sarasa-gothic-nerd-term-slab-k
        ,font-sarasa-gothic-nerd-fixed-slab-k))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis "Sarasa Gothic fonts patched with Nerd Font icons (Korean region)")
    (description
     "This is a convenience package pulling in all eight style variants of the
Sarasa Gothic Nerd Fonts family for the Korean (K) region:
Gothic, UI, Mono, Term, Fixed, Mono Slab, Term Slab and Fixed Slab.  Each style
provides ten typefaces.  Install individual
font-sarasa-gothic-nerd-<style>-<region> packages instead when disk usage
matters.")
    (license license:silofl1.1)))

(define-public font-sarasa-gothic-nerd-sc
  (package
    (name "font-sarasa-gothic-nerd-sc")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-sc
        ,font-sarasa-gothic-nerd-ui-sc
        ,font-sarasa-gothic-nerd-mono-sc
        ,font-sarasa-gothic-nerd-term-sc
        ,font-sarasa-gothic-nerd-fixed-sc
        ,font-sarasa-gothic-nerd-mono-slab-sc
        ,font-sarasa-gothic-nerd-term-slab-sc
        ,font-sarasa-gothic-nerd-fixed-slab-sc))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis
     "Sarasa Gothic fonts patched with Nerd Font icons (Simplified Chinese)")
    (description
     "This is a convenience package pulling in all eight style variants of the
Sarasa Gothic Nerd Fonts family for the Simplified Chinese (SC) region:
Gothic, UI, Mono, Term, Fixed, Mono Slab, Term Slab and Fixed Slab.  Each style
provides ten typefaces.  Install individual
font-sarasa-gothic-nerd-<style>-<region> packages instead when disk usage
matters.")
    (license license:silofl1.1)))

(define-public font-sarasa-gothic-nerd-tc
  (package
    (name "font-sarasa-gothic-nerd-tc")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-tc
        ,font-sarasa-gothic-nerd-ui-tc
        ,font-sarasa-gothic-nerd-mono-tc
        ,font-sarasa-gothic-nerd-term-tc
        ,font-sarasa-gothic-nerd-fixed-tc
        ,font-sarasa-gothic-nerd-mono-slab-tc
        ,font-sarasa-gothic-nerd-term-slab-tc
        ,font-sarasa-gothic-nerd-fixed-slab-tc))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis
     "Sarasa Gothic fonts patched with Nerd Font icons (Traditional Chinese)")
    (description
     "This is a convenience package pulling in all eight style variants of the
Sarasa Gothic Nerd Fonts family for the Traditional Chinese (TC) region:
Gothic, UI, Mono, Term, Fixed, Mono Slab, Term Slab and Fixed Slab.  Each style
provides ten typefaces.  Install individual
font-sarasa-gothic-nerd-<style>-<region> packages instead when disk usage
matters.")
    (license license:silofl1.1)))

;;
;; 全量聚合包：propagated-inputs 引用全部 48 个叶包
;;

(define-public font-sarasa-gothic-nerd
  (package
    (name "font-sarasa-gothic-nerd")
    (version "1.0.43-0")
    (source #f)
    (build-system trivial-build-system)
    (arguments
     (list
      #:modules '((guix build utils))
      #:builder
      #~(begin
          (use-modules (guix build utils))
          (mkdir-p (string-append (assoc-ref %outputs "out") "/share/doc/"
                                  #$(package-name this-package))))))
    (propagated-inputs
     `(,font-sarasa-gothic-nerd-gothic-cl
        ,font-sarasa-gothic-nerd-gothic-hc
        ,font-sarasa-gothic-nerd-gothic-j
        ,font-sarasa-gothic-nerd-gothic-k
        ,font-sarasa-gothic-nerd-gothic-sc
        ,font-sarasa-gothic-nerd-gothic-tc
        ,font-sarasa-gothic-nerd-ui-cl
        ,font-sarasa-gothic-nerd-ui-hc
        ,font-sarasa-gothic-nerd-ui-j
        ,font-sarasa-gothic-nerd-ui-k
        ,font-sarasa-gothic-nerd-ui-sc
        ,font-sarasa-gothic-nerd-ui-tc
        ,font-sarasa-gothic-nerd-mono-cl
        ,font-sarasa-gothic-nerd-mono-hc
        ,font-sarasa-gothic-nerd-mono-j
        ,font-sarasa-gothic-nerd-mono-k
        ,font-sarasa-gothic-nerd-mono-sc
        ,font-sarasa-gothic-nerd-mono-tc
        ,font-sarasa-gothic-nerd-term-cl
        ,font-sarasa-gothic-nerd-term-hc
        ,font-sarasa-gothic-nerd-term-j
        ,font-sarasa-gothic-nerd-term-k
        ,font-sarasa-gothic-nerd-term-sc
        ,font-sarasa-gothic-nerd-term-tc
        ,font-sarasa-gothic-nerd-fixed-cl
        ,font-sarasa-gothic-nerd-fixed-hc
        ,font-sarasa-gothic-nerd-fixed-j
        ,font-sarasa-gothic-nerd-fixed-k
        ,font-sarasa-gothic-nerd-fixed-sc
        ,font-sarasa-gothic-nerd-fixed-tc
        ,font-sarasa-gothic-nerd-mono-slab-cl
        ,font-sarasa-gothic-nerd-mono-slab-hc
        ,font-sarasa-gothic-nerd-mono-slab-j
        ,font-sarasa-gothic-nerd-mono-slab-k
        ,font-sarasa-gothic-nerd-mono-slab-sc
        ,font-sarasa-gothic-nerd-mono-slab-tc
        ,font-sarasa-gothic-nerd-term-slab-cl
        ,font-sarasa-gothic-nerd-term-slab-hc
        ,font-sarasa-gothic-nerd-term-slab-j
        ,font-sarasa-gothic-nerd-term-slab-k
        ,font-sarasa-gothic-nerd-term-slab-sc
        ,font-sarasa-gothic-nerd-term-slab-tc
        ,font-sarasa-gothic-nerd-fixed-slab-cl
        ,font-sarasa-gothic-nerd-fixed-slab-hc
        ,font-sarasa-gothic-nerd-fixed-slab-j
        ,font-sarasa-gothic-nerd-fixed-slab-k
        ,font-sarasa-gothic-nerd-fixed-slab-sc
        ,font-sarasa-gothic-nerd-fixed-slab-tc))
    (home-page "https://github.com/jonz94/Sarasa-Gothic-Nerd-Fonts")
    (synopsis "Sarasa Gothic fonts patched with Nerd Font icons (all styles and regions)")
    (description
     "This is a convenience package pulling in all 48 variants of the Sarasa
Gothic Nerd Fonts family (eight styles across six regions, ten typefaces each,
480 typefaces in total).  The installed size is roughly 14 GiB; install
individual font-sarasa-gothic-nerd-<style>-<region> packages or a regional
aggregate such as font-sarasa-gothic-nerd-sc instead when disk usage matters.")
    (license license:silofl1.1)))
