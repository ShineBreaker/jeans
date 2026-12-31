;;; SPDX-FileCopyrightText: 2025 Hilton Chain <hako@ultrarare.space>
;;; SPDX-FileCopyrightText: 2025 Gabriel Santos <gabrielsantosdesouza@disroot.org>
;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

;;; GNU Guix --- Functional package management for GNU
;;; Copyright © 2025 Hilton Chain <hako@ultrarare.space>
;;; Copyright © 2025 Gabriel Santos <gabrielsantosdesouza@disroot.org>
;;;
;;; This file is not part of GNU Guix.
;;;
;;; This file is free software; you can redistribute it and/or modify it
;;; under the terms of the GNU General Public License as published by
;;; the Free Software Foundation; either version 3 of the License, or (at
;;; your option) any later version.
;;;
;;; This file is distributed in the hope that it will be useful, but
;;; WITHOUT ANY WARRANTY; without even the implied warranty of
;;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;;; GNU General Public License for more details.
;;;
;;; You should have received a copy of the GNU General Public License
;;; along with this file.  If not, see <http://www.gnu.org/licenses/>.

;;; Commentary:

;; Module featuring packages that usually constitute Rust library crates.
;; Basically, it's software that you shouldn't really
;; install in your system.

(define-module (jeans packages rust-crates)
  #:use-module (guix build-system cargo)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:export (lookup-cargo-inputs))

;;;
;;; This file is managed by 'guix import'.  Do NOT add definitions manually.
;;;

;;;
;;; Rust libraries fetched from crates.io and non-workspace development
;;; snapshots.
;;;

(define qqqq-separator 'begin-of-crates)

(define rust-adler2-2.0.1
  (crate-source "adler2" "2.0.1"
                "1ymy18s9hs7ya1pjc9864l30wk8p2qfqdi7mhhcc5nfakxbij09j"))

(define rust-aead-0.5.2
  (crate-source "aead" "0.5.2"
                "1c32aviraqag7926xcb9sybdm36v5vh9gnxpn4pxdwjc50zl28ni"))

(define rust-aes-0.7.5
  (crate-source "aes" "0.7.5"
                "1f0sdx2fsa8w3l7xzsyi9ry3shvnnsgc0znh50if9fm95vslg2wy"))

(define rust-aes-0.8.4
  (crate-source "aes" "0.8.4"
                "1853796anlwp4kqim0s6wm1srl4ib621nm0cl2h3c8klsjkgfsdi"))

(define rust-aes-gcm-0.10.3
  (crate-source "aes-gcm" "0.10.3"
                "1lgaqgg1gh9crg435509lqdhajg1m2vgma6f7fdj1qa2yyh10443"))

(define rust-ahash-0.8.12
  (crate-source "ahash" "0.8.12"
                "0xbsp9rlm5ki017c0w6ay8kjwinwm8knjncci95mii30rmwz25as"))

(define rust-aho-corasick-1.1.4
  (crate-source "aho-corasick" "1.1.4"
                "00a32wb2h07im3skkikc495jvncf62jl6s96vwc7bhi70h9imlyx"))

(define rust-aliasable-0.1.3
  (crate-source "aliasable" "0.1.3"
                "1z8548zdjlm4ps1k0d7x68lfdyji02crwcc9rw3q3bb106f643r5"))

(define rust-allocator-api2-0.2.21
  (crate-source "allocator-api2" "0.2.21"
                "08zrzs022xwndihvzdn78yqarv2b9696y67i6h78nla3ww87jgb8"))

(define rust-android-activity-0.6.1
  (crate-source "android-activity" "0.6.1"
                "1k8v4mw8kijvmjmqwr05cjvk2arklx2968bjjpa5szc5aaq1nahg"))

(define rust-android-properties-0.2.2
  (crate-source "android-properties" "0.2.2"
                "016slvg269c0y120p9qd8vdfqa2jbw4j0g18gfw6p3ain44v4zpw"))

(define rust-android-system-properties-0.1.5
  (crate-source "android_system_properties" "0.1.5"
                "04b3wrz12837j7mdczqd95b732gw5q7q66cv4yn4646lvccp57l1"))

(define rust-anstream-1.0.0
  (crate-source "anstream" "1.0.0"
                "13d2bj0xfg012s4rmq44zc8zgy1q8k9yp7yhvfnarscnmwpj2jl2"))

(define rust-anstyle-1.0.14
  (crate-source "anstyle" "1.0.14"
                "0030szmgj51fxkic1hpakxxgappxzwm6m154a3gfml83lq63l2wl"))

(define rust-anstyle-parse-1.0.0
  (crate-source "anstyle-parse" "1.0.0"
                "03hkv2690s0crssbnmfkr76kw1k7ah2i6s5amdy9yca2n8w7zkjj"))

(define rust-anstyle-query-1.1.5
  (crate-source "anstyle-query" "1.1.5"
                "1p6shfpnbghs6jsa0vnqd8bb8gd7pjd0jr7w0j8jikakzmr8zi20"))

(define rust-anstyle-wincon-3.0.11
  (crate-source "anstyle-wincon" "3.0.11"
                "0zblannm70sk3xny337mz7c6d8q8i24vhbqi42ld8v7q1wjnl7i9"))

(define rust-arrayvec-0.7.6
  (crate-source "arrayvec" "0.7.6"
                "0l1fz4ccgv6pm609rif37sl5nv5k6lbzi7kkppgzqzh1vwix20kw"))

(define rust-as-raw-xcb-connection-1.0.1
  (crate-source "as-raw-xcb-connection" "1.0.1"
                "0sqgpz2ymv5yx76r5j2npjq2x5qvvqnw0vrs35cyv30p3pfp2m8p"))

(define rust-async-broadcast-0.7.2
  (crate-source "async-broadcast" "0.7.2"
                "0ckmqcwyqwbl2cijk1y4r0vy60i89gqc86ijrxzz5f2m4yjqfnj3"))

(define rust-async-channel-2.5.0
  (crate-source "async-channel" "2.5.0"
                "1ljq24ig8lgs2555myrrjighycpx2mbjgrm3q7lpa6rdsmnxjklj"))

(define rust-async-executor-1.14.0
  (crate-source "async-executor" "1.14.0"
                "0al1rmxjy7p7r6h50z698q5lwssqs5a2vzmqbazm1z2sv1rgjsy9"))

(define rust-async-io-2.6.0
  (crate-source "async-io" "2.6.0"
                "1z16s18bm4jxlmp6rif38mvn55442yd3wjvdfhvx4hkgxf7qlss5"))

(define rust-async-lock-3.4.2
  (crate-source "async-lock" "3.4.2"
                "04c3xrrdrfrvh9v0ajxrangpy38qi76qq268zslphnxxjqjpy3r9"))

(define rust-async-process-2.5.0
  (crate-source "async-process" "2.5.0"
                "0xfswxmng6835hjlfhv7k0jrfp7czqxpfj6y2s5dsp05q0g94l7w"))

(define rust-async-signal-0.2.14
  (crate-source "async-signal" "0.2.14"
                "11dlpb15la279r5cazppy18gbk2xzzl60ahzl19m1kr0l2psmdaj"))

(define rust-async-task-4.7.1
  (crate-source "async-task" "4.7.1"
                "1pp3avr4ri2nbh7s6y9ws0397nkx1zymmcr14sq761ljarh3axcb"))

(define rust-atomic-waker-1.1.2
  (crate-source "atomic-waker" "1.1.2"
                "1h5av1lw56m0jf0fd3bchxq8a30xv0b4wv8s4zkp4s0i7mfvs18m"))

(define rust-atty-0.2.14
  (crate-source "atty" "0.2.14"
                "1s7yslcs6a28c5vz7jwj63lkfgyx8mx99fdirlhi9lbhhzhrpcyr"))

(define rust-autocfg-1.5.0
  (crate-source "autocfg" "1.5.0"
                "1s77f98id9l4af4alklmzq46f21c980v13z2r1pcxx6bqgw0d1n0"))

(define rust-base64-0.21.7
  (crate-source "base64" "0.21.7"
                "0rw52yvsk75kar9wgqfwgb414kvil1gn7mqkrhn9zf1537mpsacx"))

(define rust-base64-0.22.1
  (crate-source "base64" "0.22.1"
                "1imqzgh7bxcikp5vx3shqvw9j09g9ly0xr0jma0q66i52r7jbcvj"))

(define rust-bindgen-0.72.1
  (crate-source "bindgen" "0.72.1"
                "15bq73y3wd3x3vxh3z3g72hy08zs8rxg1f0i1xsrrd6g16spcdwr"))

(define rust-bit-set-0.8.0
  (crate-source "bit-set" "0.8.0"
                "18riaa10s6n59n39vix0cr7l2dgwdhcpbcm97x1xbyfp1q47x008"))

(define rust-bit-vec-0.8.0
  (crate-source "bit-vec" "0.8.0"
                "1xxa1s2cj291r7k1whbxq840jxvmdsq9xgh7bvrxl46m80fllxjy"))

(define rust-bitflags-1.3.2
  (crate-source "bitflags" "1.3.2"
                "12ki6w8gn1ldq7yz9y680llwk5gmrhrzszaa17g1sbrw2r2qvwxy"))

(define rust-block-buffer-0.9.0
  (crate-source "block-buffer" "0.9.0"
                "1r4pf90s7d7lj1wdjhlnqa26vvbm6pnc33z138lxpnp9srpi2lj1"))

(define rust-block-buffer-0.10.4
  (crate-source "block-buffer" "0.10.4"
                "0w9sa2ypmrsqqvc20nhwr75wbb5cjr4kkyhpjm1z1lv2kdicfy1h"))

(define rust-block-modes-0.8.1
  (crate-source "block-modes" "0.8.1"
                "13id7rw1lhi83i701za8w5is3a8qkf4vfigqw3f8jp8mxldkvc1c"))

(define rust-block-padding-0.2.1
  (crate-source "block-padding" "0.2.1"
                "1bickjlmfw9iv63dp781n589rfybw879mik1va59833m1hvnqscd"))

(define rust-block2-0.6.2
  (crate-source "block2" "0.6.2"
                "1xcfllzx6c3jc554nmb5qy6xmlkl6l6j5ib4wd11800n0n3rvsyd"))

(define rust-bumpalo-3.20.2
  (crate-source "bumpalo" "3.20.2"
                "1jrgxlff76k9glam0akhwpil2fr1w32gbjdf5hpipc7ld2c7h82x"))

(define rust-bytemuck-derive-1.10.2
  (crate-source "bytemuck_derive" "1.10.2"
                "1zvmjmw1sdmx9znzm4dpbb2yvz9vyim8w6gp4z256l46qqdvvazr"))

(define rust-byteorder-1.5.0
  (crate-source "byteorder" "1.5.0"
                "0jzncxyf404mwqdbspihyzpkndfgda450l0893pz5xj685cg5l0z"))

(define rust-bytes-1.11.1
  (crate-source "bytes" "1.11.1"
                "0czwlhbq8z29wq0ia87yass2mzy1y0jcasjb8ghriiybnwrqfx0y"))

(define rust-calloop-0.14.4
  (crate-source "calloop" "0.14.4"
                "1xsd8xk53v9zbvhjy7ynf4gya9s4rvvh8jqx9psi1b2v6rw9kgsd"))

(define rust-calloop-wayland-source-0.4.1
  (crate-source "calloop-wayland-source" "0.4.1"
                "1yi1c23naqhd8m94q3v366s4cak8l50zy7ldrkqfn0hajkqgr3hk"))

(define rust-cexpr-0.6.0
  (crate-source "cexpr" "0.6.0"
                "0rl77bwhs5p979ih4r0202cn5jrfsrbgrksp40lkfz5vk1x3ib3g"))

(define rust-cfg-if-1.0.4
  (crate-source "cfg-if" "1.0.4"
                "008q28ajc546z5p2hcwdnckmg0hia7rnx52fni04bwqkzyrghc4k"))

(define rust-cipher-0.3.0
  (crate-source "cipher" "0.3.0"
                "1dyzsv0c84rgz98d5glnhsz4320wl24x3bq511vnyf0mxir21rby"))

(define rust-cipher-0.4.4
  (crate-source "cipher" "0.4.4"
                "1b9x9agg67xq5nq879z66ni4l08m6m3hqcshk37d4is4ysd3ngvp"))

(define rust-clang-sys-1.8.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "clang-sys" "1.8.1"
                "1x1r9yqss76z8xwpdanw313ss6fniwc1r7dzb5ycjn0ph53kj0hb"))

(define rust-clap-3.2.25
  (crate-source "clap" "3.2.25"
                "08vi402vfqmfj9f07c4gl6082qxgf4c9x98pbndcnwbgaszq38af"))

(define rust-clap-4.6.1
  (crate-source "clap" "4.6.1"
                "0lcf88l7vlg796rrqr7wipbbmfa5sgsgx4211b7xmxxv8dz13nqx"))

(define rust-clap-builder-4.6.0
  (crate-source "clap_builder" "4.6.0"
                "17q6np22yxhh5y5v53y4l31ps3hlaz45mvz2n2nicr7n3c056jki"))

(define rust-clap-derive-3.2.25
  (crate-source "clap_derive" "3.2.25"
                "025hh66cyjk5xhhq8s1qw5wkxvrm8hnv5xwwksax7dy8pnw72qxf"))

(define rust-clap-derive-4.6.1
  (crate-source "clap_derive" "4.6.1"
                "1acpz49hi00iv9jkapixjzcv7s51x8qkfaqscjm36rqgf428dkpj"))

(define rust-clap-lex-0.2.4
  (crate-source "clap_lex" "0.2.4"
                "1ib1a9v55ybnaws11l63az0jgz5xiy24jkdgsmyl7grcm3sz4l18"))

(define rust-clap-lex-1.1.0
  (crate-source "clap_lex" "1.1.0"
                "1ycqkpygnlqnndghhcxjb44lzl0nmgsia64x9581030yifxs7m68"))

(define rust-colorchoice-1.0.5
  (crate-source "colorchoice" "1.0.5"
                "0w75k89hw39p0mnnhlrwr23q50rza1yjki44qvh2mgrnj065a1qx"))

(define rust-combine-4.6.7
  (crate-source "combine" "4.6.7"
                "1z8rh8wp59gf8k23ar010phgs0wgf5i8cx4fg01gwcnzfn5k0nms"))

(define rust-concurrent-queue-2.5.0
  (crate-source "concurrent-queue" "2.5.0"
                "0wrr3mzq2ijdkxwndhf79k952cp4zkz35ray8hvsxl96xrx1k82c"))

(define rust-core-foundation-0.9.4
  (crate-source "core-foundation" "0.9.4"
                "13zvbbj07yk3b61b8fhwfzhy35535a583irf23vlcg59j7h9bqci"))

(define rust-core-foundation-sys-0.8.7
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "core-foundation-sys" "0.8.7"
                "12w8j73lazxmr1z0h98hf3z623kl8ms7g07jch7n4p8f9nwlhdkp"))

(define rust-cpufeatures-0.2.17
  (crate-source "cpufeatures" "0.2.17"
                "10023dnnaghhdl70xcds12fsx2b966sxbxjq5sxs49mvxqw5ivar"))

(define rust-crc32fast-1.5.0
  (crate-source "crc32fast" "1.5.0"
                "04d51liy8rbssra92p0qnwjw8i9rm9c4m3bwy19wjamz1k4w30cl"))

(define rust-crossbeam-utils-0.8.21
  (crate-source "crossbeam-utils" "0.8.21"
                "0a3aa2bmc8q35fb67432w16wvi54sfmb69rk9h5bhd18vw0c99fh"))

(define rust-crypto-common-0.1.7
  (crate-source "crypto-common" "0.1.7"
                "02nn2rhfy7kvdkdjl457q2z0mklcvj9h662xrq6dzhfialh2kj3q"))

(define rust-crypto-mac-0.11.1
  (crate-source "crypto-mac" "0.11.1"
                "05672ncc54h66vph42s0a42ljl69bwnqjh0x4xgj2v1395psildi"))

(define rust-crypto-box-0.9.1
  (crate-source "crypto_box" "0.9.1"
                "02ghw0frbq99d9r52dmk3nxnac6s1i6cqm8ihnkchbm8757jn60n"))

(define rust-crypto-secretbox-0.1.1
  (crate-source "crypto_secretbox" "0.1.1"
                "1qa1w5s8dbyb88269zrmvbnillqahz394pl07bsds6gpmn3wzmmr"))

(define rust-ctr-0.9.2
  (crate-source "ctr" "0.9.2"
                "0d88b73waamgpfjdml78icxz45d95q7vi2aqa604b0visqdfws83"))

(define rust-cursor-icon-1.2.0
  (crate-source "cursor-icon" "1.2.0"
                "0bvkw7ak1mqwcpkgd9lh7n00hcvlh87jfl7188f231nz6zfy2ypj"))

(define rust-curve25519-dalek-4.1.3
  (crate-source "curve25519-dalek" "4.1.3"
                "1gmjb9dsknrr8lypmhkyjd67p1arb8mbfamlwxm7vph38my8pywp"))

(define rust-curve25519-dalek-derive-0.1.1
  (crate-source "curve25519-dalek-derive" "0.1.1"
                "1cry71xxrr0mcy5my3fb502cwfxy6822k4pm19cwrilrg7hq4s7l"))

(define rust-deranged-0.5.8
  (crate-source "deranged" "0.5.8"
                "0711df3w16vx80k55ivkwzwswziinj4dz05xci3rvmn15g615n3w"))

(define rust-digest-0.9.0
  (crate-source "digest" "0.9.0"
                "0rmhvk33rgvd6ll71z8sng91a52rw14p0drjn1da0mqa138n1pfk"))

(define rust-digest-0.10.7
  (crate-source "digest" "0.10.7"
                "14p2n6ih29x81akj097lvz7wi9b6b9hvls0lwrv7b6xwyy0s5ncy"))

(define rust-directories-next-2.0.0
  (crate-source "directories-next" "2.0.0"
                "1g1vq8d8mv0vp0l317gh9y46ipqg2fxjnbc7lnjhwqbsv4qf37ik"))

(define rust-dirs-sys-0.5.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "dirs-sys" "0.5.0"
                "1aqzpgq6ampza6v012gm2dppx9k35cdycbj54808ksbys9k366p0"))

(define rust-dirs-sys-next-0.1.2
  (crate-source "dirs-sys-next" "0.1.2"
                "0kavhavdxv4phzj4l0psvh55hszwnr0rcz8sxbvx20pyqi2a3gaf"))

(define rust-dispatch2-0.3.1
  (crate-source "dispatch2" "0.3.1"
                "0f5xmnbzpaz1g80m27kd804p75nswh0ikb6wvqh4ba3x9rz3c3hy"))

(define rust-dlib-0.5.3
  (crate-source "dlib" "0.5.3"
                "0jpr4smrwrv8xj70mz4ixnbc6ljm82f12z2mz1hv89056y3wv3mb"))

(define rust-downcast-0.11.0
  (crate-source "downcast" "0.11.0"
                "1wa78ahlc57wmqyq2ncr80l7plrkgz57xsg7kfzgpcnqac8gld8l"))

(define rust-downcast-rs-1.2.1
  (crate-source "downcast-rs" "1.2.1"
                "1lmrq383d1yszp7mg5i7i56b17x2lnn3kb91jwsq0zykvg2jbcvm"))

(define rust-either-1.15.0
  (crate-source "either" "1.15.0"
                "069p1fknsmzn9llaizh77kip0pqmcwpdsykv2x30xpjyija5gis8"))

(define rust-endi-1.1.1
  (crate-source "endi" "1.1.1"
                "16a0076dx41vgrzzimm9clcym77h732czqjiajanmzvd1i1y5dv6"))

(define rust-enumflags2-0.7.12
  (crate-source "enumflags2" "0.7.12"
                "1vzcskg4dca2jiflsfx1p9yw1fvgzcakcs7cpip0agl51ilgf9qh"))

(define rust-enumflags2-derive-0.7.12
  (crate-source "enumflags2_derive" "0.7.12"
                "09rqffacafl1b83ir55hrah9gza0x7pzjn6lr6jm76fzix6qmiv7"))

(define rust-equivalent-1.0.2
  (crate-source "equivalent" "1.0.2"
                "03swzqznragy8n0x31lqc78g2af054jwivp7lkrbrc0khz74lyl7"))

(define rust-erased-serde-0.3.31
  (crate-source "erased-serde" "0.3.31"
                "0v5jyid1v8irf2n2875iwhm80cw8x75gfkdh7qvzxrymz5s8j4vc"))

(define rust-errno-0.3.14
  (crate-source "errno" "0.3.14"
                "1szgccmh8vgryqyadg8xd58mnwwicf39zmin3bsn63df2wbbgjir"))

(define rust-event-listener-strategy-0.5.4
  (crate-source "event-listener-strategy" "0.5.4"
                "14rv18av8s7n8yixg38bxp5vg2qs394rl1w052by5npzmbgz7scb"))

(define rust-fastrand-2.4.1
  (crate-source "fastrand" "2.4.1"
                "1mnqxxnxvd69ma9mczabpbbsgwlhd6l78yv3vd681453a9s247wz"))

(define rust-fdeflate-0.3.7
  (crate-source "fdeflate" "0.3.7"
                "130ga18vyxbb5idbgi07njymdaavvk6j08yh1dfarm294ssm6s0y"))

(define rust-fiat-crypto-0.2.9
  (crate-source "fiat-crypto" "0.2.9"
                "07c1vknddv3ak7w89n85ik0g34nzzpms6yb845vrjnv9m4csbpi8"))

(define rust-fnv-1.0.7
  (crate-source "fnv" "1.0.7"
                "1hc2mcqha06aibcaza94vbi81j6pr9a1bbxrxjfhc91zin8yr7iz"))

(define rust-foldhash-0.1.5
  (crate-source "foldhash" "0.1.5"
                "1wisr1xlc2bj7hk4rgkcjkz3j2x4dhd1h9lwk7mj8p71qpdgbi6r"))

(define rust-futures-channel-0.3.32
  (crate-source "futures-channel" "0.3.32"
                "07fcyzrmbmh7fh4ainilf1s7gnwvnk07phdq77jkb9fpa2ffifq7"))

(define rust-futures-core-0.3.32
  (crate-source "futures-core" "0.3.32"
                "07bbvwjbm5g2i330nyr1kcvjapkmdqzl4r6mqv75ivvjaa0m0d3y"))

(define rust-futures-executor-0.3.32
  (crate-source "futures-executor" "0.3.32"
                "17aplz3ns74qn7a04qg7qlgsdx5iwwwkd4jvdfra6hl3h4w9rwms"))

(define rust-futures-lite-2.6.1
  (crate-source "futures-lite" "2.6.1"
                "1ba4dg26sc168vf60b1a23dv1d8rcf3v3ykz2psb7q70kxh113pp"))

(define rust-futures-macro-0.3.32
  (crate-source "futures-macro" "0.3.32"
                "0ys4b1lk7s0bsj29pv42bxsaavalch35rprp64s964p40c1bfdg8"))

(define rust-futures-task-0.3.32
  (crate-source "futures-task" "0.3.32"
                "14s3vqf8llz3kjza33vn4ixg6kwxp61xrysn716h0cwwsnri2xq3"))

(define rust-futures-util-0.3.32
  (crate-source "futures-util" "0.3.32"
                "1mn60lw5kh32hz9isinjlpw34zx708fk5q1x0m40n6g6jq9a971q"))

(define rust-generic-array-0.14.7
  (crate-source "generic-array" "0.14.7"
                "16lyyrzrljfq424c3n8kfwkqihlimmsg5nhshbbp48np3yjrqr45"))

(define rust-gethostname-1.1.0
  (crate-source "gethostname" "1.1.0"
                "1n6bj9gh503ggjblfjcai96gmxynxsrykaynljlrfdra34q95m0v"))

(define rust-getrandom-0.2.17
  (crate-source "getrandom" "0.2.17"
                "1l2ac6jfj9xhpjjgmcx6s1x89bbnw9x6j9258yy6xjkzpq0bqapz"))

(define rust-getrandom-0.3.4
  (crate-source "getrandom" "0.3.4"
                "1zbpvpicry9lrbjmkd4msgj3ihff1q92i334chk7pzf46xffz7c9"))

(define rust-ghash-0.5.1
  (crate-source "ghash" "0.5.1"
                "1wbg4vdgzwhkpkclz1g6bs4r5x984w5gnlsj4q5wnafb5hva9n7h"))

(define rust-gl-generator-0.14.0
  (crate-source "gl_generator" "0.14.0"
                "0k8j1hmfnff312gy7x1aqjzcm8zxid7ij7dlb8prljib7b1dz58s"))

(define rust-glob-0.3.3
  (crate-source "glob" "0.3.3"
                "106jpd3syfzjfj2k70mwm0v436qbx96wig98m4q8x071yrq35hhc"))

(define rust-hashbrown-0.12.3
  (crate-source "hashbrown" "0.12.3"
                "1268ka4750pyg2pbgsr43f0289l5zah4arir2k4igx5a8c6fg7la"))

(define rust-hashbrown-0.14.5
  (crate-source "hashbrown" "0.14.5"
                "1wa1vy1xs3mp11bn3z9dv0jricgr6a2j0zkf1g19yz3vw4il89z5"))

(define rust-hashbrown-0.15.5
  (crate-source "hashbrown" "0.15.5"
                "189qaczmjxnikm9db748xyhiw04kpmhm9xj9k9hg0sgx7pjwyacj"))

(define rust-hashbrown-0.16.1
  (crate-source "hashbrown" "0.16.1"
                "004i3njw38ji3bzdp9z178ba9x3k0c1pgy8x69pj7yfppv4iq7c4"))

(define rust-hashbrown-0.17.0
  (crate-source "hashbrown" "0.17.0"
                "0l8gvcz80lvinb7x22h53cqbi2y1fm603y2jhhh9qwygvkb7sijg"))

(define rust-heck-0.4.1
  (crate-source "heck" "0.4.1"
                "1a7mqsnycv5z4z5vnv1k34548jzmc0ajic7c1j8jsaspnhw5ql4m"))

(define rust-heck-0.5.0
  (crate-source "heck" "0.5.0"
                "1sjmpsdl8czyh9ywl3qcsfsq9a307dg4ni2vnlwgnzzqhc4y0113"))

(define rust-hermit-abi-0.1.19
  (crate-source "hermit-abi" "0.1.19"
                "0cxcm8093nf5fyn114w8vxbrbcyvv91d4015rdnlgfll7cs6gd32"))

(define rust-hermit-abi-0.3.9
  (crate-source "hermit-abi" "0.3.9"
                "092hxjbjnq5fmz66grd9plxd0sh6ssg5fhgwwwqbrzgzkjwdycfj"))

(define rust-hermit-abi-0.5.2
  (crate-source "hermit-abi" "0.5.2"
                "1744vaqkczpwncfy960j2hxrbjl1q01csm84jpd9dajbdr2yy3zw"))

(define rust-hex-0.4.3
  (crate-source "hex" "0.4.3"
                "0w1a4davm1lgzpamwnba907aysmlrnygbqmfis2mqjx5m552a93z"))

(define rust-hmac-0.11.0
  (crate-source "hmac" "0.11.0"
                "16z61aibdg4di40sqi4ks2s4rz6r29w4sx4gvblfph3yxch26aia"))

(define rust-hmac-0.12.1
  (crate-source "hmac" "0.12.1"
                "0pmbr069sfg76z7wsssfk5ddcqd9ncp79fyz6zcm6yn115yc6jbc"))

(define rust-iana-time-zone-0.1.65
  (crate-source "iana-time-zone" "0.1.65"
                "0w64khw5p8s4nzwcf36bwnsmqzf61vpwk9ca1920x82bk6nwj6z3"))

(define rust-iana-time-zone-haiku-0.1.2
  (crate-source "iana-time-zone-haiku" "0.1.2"
                "17r6jmj31chn7xs9698r122mapq85mfnv98bb4pg6spm0si2f67k"))

(define rust-indexmap-1.9.3
  (crate-source "indexmap" "1.9.3"
                "16dxmy7yvk51wvnih3a3im6fp5lmx0wx76i03n06wyak6cwhw1xx"))

(define rust-indexmap-2.14.0
  (crate-source "indexmap" "2.14.0"
                "1na9z6f0d5pkjr1lgsni470v98gv2r7c41j8w48skr089x2yjrnl"))

(define rust-inout-0.1.4
  (crate-source "inout" "0.1.4"
                "008xfl1jn9rxsq19phnhbimccf4p64880jmnpg59wqi07kk117w7"))

(define rust-io-lifetimes-1.0.11
  (crate-source "io-lifetimes" "1.0.11"
                "1hph5lz4wd3drnn6saakwxr497liznpfnv70via6s0v8x6pbkrza"))

(define rust-is-terminal-0.4.17
  (crate-source "is-terminal" "0.4.17"
                "0ilfr9n31m0k6fsm3gvfrqaa62kbzkjqpwcd9mc46klfig1w2h1n"))

(define rust-is-terminal-polyfill-1.70.2
  (crate-source "is_terminal_polyfill" "1.70.2"
                "15anlc47sbz0jfs9q8fhwf0h3vs2w4imc030shdnq54sny5i7jx6"))

(define rust-itertools-0.13.0
  (crate-source "itertools" "0.13.0"
                "11hiy3qzl643zcigknclh446qb9zlg4dpdzfkjaa9q9fqpgyfgj1"))

(define rust-itoa-1.0.18
  (crate-source "itoa" "1.0.18"
                "10jnd1vpfkb8kj38rlkn2a6k02afvj3qmw054dfpzagrpl6achlg"))

(define rust-jni-0.22.4
  (crate-source "jni" "0.22.4"
                "161lza8gz071h22pgyqyx4n91ixd691z2dbb1pq2g97k5i49mzay"))

(define rust-jni-macros-0.22.4
  (crate-source "jni-macros" "0.22.4"
                "18v02mcn5c7mb2yw6r930xg6ynsn7hwkxv8z2kdhn3qprjn0j0d0"))

(define rust-jni-sys-0.3.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "jni-sys" "0.3.1"
                "0n1j8fbz081w1igfrpc79n6vgm7h3ik34nziy5fjgq5nz7hm59j1"))

(define rust-jni-sys-0.4.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "jni-sys" "0.4.1"
                "1wlahx6f2zhczdjqyn8mk7kshb8x5vsd927sn3lvw41rrf47ldy6"))

(define rust-jni-sys-macros-0.4.1
  (crate-source "jni-sys-macros" "0.4.1"
                "0r32gbabrak15a7p487765b5wc0jcna2yv88mk6m1zjqyi1bkh1q"))

(define rust-jobserver-0.1.34
  (crate-source "jobserver" "0.1.34"
                "0cwx0fllqzdycqn4d6nb277qx5qwnmjdxdl0lxkkwssx77j3vyws"))

(define rust-khronos-api-3.1.0
  (crate-source "khronos_api" "3.1.0"
                "1p0xj5mlbagqyvvnv8wmv3cr7l9y1m153888pxqwg3vk3mg5inz2"))

(define rust-lazy-static-1.5.0
  (crate-source "lazy_static" "1.5.0"
                "1zk6dqqni0193xg6iijh7i3i44sryglwgvx20spdvwk3r6sbrlmv"))

(define rust-libloading-0.8.9
  (crate-source "libloading" "0.8.9"
                "0mfwxwjwi2cf0plxcd685yxzavlslz7xirss3b9cbrzyk4hv1i6p"))

(define rust-libm-0.2.16
  (crate-source "libm" "0.2.16"
                "10brh0a3qjmbzkr5mf5xqi887nhs5y9layvnki89ykz9xb1wxlmn"))

(define rust-libudev-sys-0.1.4
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libudev-sys" "0.1.4"
                "09236fdzlx9l0dlrsc6xx21v5x8flpfm3d5rjq9jr5ivlas6k11w"))

(define rust-libusb1-sys-0.5.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libusb1-sys" "0.5.0"
                "0gq27za2av9gvdz1pgwlzaw3bflyhlxj0inlqp31cs5yig88jbp2"))

(define rust-linux-raw-sys-0.12.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "linux-raw-sys" "0.12.1"
                "0lwasljrqxjjfk9l2j8lyib1babh2qjlnhylqzl01nihw14nk9ij"))

(define rust-linux-raw-sys-0.4.15
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "linux-raw-sys" "0.4.15"
                "1aq7r2g7786hyxhv40spzf2nhag5xbw2axxc1k8z5k1dsgdm4v6j"))

(define rust-log-0.4.29
  (crate-source "log" "0.4.29"
                "15q8j9c8g5zpkcw0hnd6cf2z7fxqnvsjh3rw5mv5q10r83i34l2y"))

(define rust-matchers-0.2.0
  (crate-source "matchers" "0.2.0"
                "1sasssspdj2vwcwmbq3ra18d3qniapkimfcbr47zmx6750m5llni"))

(define rust-memoffset-0.9.1
  (crate-source "memoffset" "0.9.1"
                "12i17wh9a9plx869g7j4whf62xw68k5zd4k0k5nh6ys5mszid028"))

(define rust-minimal-lexical-0.2.1
  (crate-source "minimal-lexical" "0.2.1"
                "16ppc5g84aijpri4jzv14rvcnslvlpphbszc7zzp6vfkddf4qdb8"))

(define rust-miniz-oxide-0.8.9
  (crate-source "miniz_oxide" "0.8.9"
                "05k3pdg8bjjzayq3rf0qhpirq9k37pxnasfn4arbs17phqn6m9qz"))

(define rust-named-pipe-0.4.1
  (crate-source "named_pipe" "0.4.1"
                "0azby10wzmsrf66m1bysbil0sjfybnvhsa8py093xz4irqy4975d"))

(define rust-ndk-0.9.0
  (crate-source "ndk" "0.9.0"
                "1m32zpmi5w1pf3j47k6k5fw395dc7aj8d0mdpsv53lqkprxjxx63"))

(define rust-ndk-context-0.1.1
  (crate-source "ndk-context" "0.1.1"
                "12sai3dqsblsvfd1l1zab0z6xsnlha3xsfl7kagdnmj3an3jvc17"))

(define rust-ndk-sys-0.6.0+11769913
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "ndk-sys" "0.6.0+11769913"
                "0wx8r6pji20if4xs04g73gxl98nmjrfc73z0v6w1ypv6a4qdlv7f"))

(define rust-nom-7.1.3
  (crate-source "nom" "7.1.3"
                "0jha9901wxam390jcf5pfa0qqfrgh8li787jx2ip0yk5b8y9hwyj"))

(define rust-nom-8.0.0
  (crate-source "nom" "8.0.0"
                "01cl5xng9d0gxf26h39m0l8lprgpa00fcc75ps1yzgbib1vn35yz"))

(define rust-ntapi-0.4.3
  (crate-source "ntapi" "0.4.3"
                "1bl0d73avwla7laa4pkqvzvifjbs0avg65w01zxjydgx3likbcy3"))

(define rust-nu-ansi-term-0.50.3
  (crate-source "nu-ansi-term" "0.50.3"
                "1ra088d885lbd21q1bxgpqdlk1zlndblmarn948jz2a40xsbjmvr"))

(define rust-num-traits-0.2.19
  (crate-source "num-traits" "0.2.19"
                "0h984rhdkkqd4ny9cif7y2azl3xdfb7768hb9irhpsch4q3gq787"))

(define rust-num-enum-0.7.6
  (crate-source "num_enum" "0.7.6"
                "09kg0c2y08npdv0c9dbm4m9a9wz8w2qaiqqxl4gj3v22hj1wl2sx"))

(define rust-num-enum-derive-0.7.6
  (crate-source "num_enum_derive" "0.7.6"
                "1y0x9z49s27vdas6mglqbv02sgkdmbr8ns2kwspzrp2ra81rh2b8"))

(define rust-objc2-0.6.4
  (crate-source "objc2" "0.6.4"
                "17x8qpl512frscfqbmgjr20kg3y4r0xdqxphja17dz5f0znsh4is"))

(define rust-objc2-core-foundation-0.3.2
  (crate-source "objc2-core-foundation" "0.3.2"
                "0dnmg7606n4zifyjw4ff554xvjmi256cs8fpgpdmr91gckc0s61a"))

(define rust-objc2-encode-4.1.0
  (crate-source "objc2-encode" "4.1.0"
                "0cqckp4cpf68mxyc2zgnazj8klv0z395nsgbafa61cjgsyyan9gg"))

(define rust-objc2-foundation-0.3.2
  (crate-source "objc2-foundation" "0.3.2"
                "0wijkxzzvw2xkzssds3fj8279cbykz2rz9agxf6qh7y2agpsvq73"))

(define rust-objc2-io-kit-0.3.2
  (crate-source "objc2-io-kit" "0.3.2"
                "05dvfcf97w39daaj5qsbfc399lw9hbx3s4h9nwgxrmlpjnizpyik"))

(define rust-once-cell-1.21.4
  (crate-source "once_cell" "1.21.4"
                "0l1v676wf71kjg2khch4dphwh1jp3291ffiymr2mvy1kxd5kwz4z"))

(define rust-once-cell-polyfill-1.70.2
  (crate-source "once_cell_polyfill" "1.70.2"
                "1zmla628f0sk3fhjdjqzgxhalr2xrfna958s632z65bjsfv8ljrq"))

(define rust-opaque-debug-0.3.1
  (crate-source "opaque-debug" "0.3.1"
                "10b3w0kydz5jf1ydyli5nv10gdfp97xh79bgz327d273bs46b3f0"))

(define rust-option-ext-0.2.0
  (crate-source "option-ext" "0.2.0"
                "0zbf7cx8ib99frnlanpyikm1bx8qn8x602sw1n7bg6p9x94lyx04"))

(define rust-ordered-float-5.3.0
  (crate-source "ordered-float" "5.3.0"
                "03mx5yg3ncp0g524y7zbyvhwcxpd8l9v30lgybm5bhqx2v551ndp"))

(define rust-ordered-stream-0.2.0
  (crate-source "ordered-stream" "0.2.0"
                "0l0xxp697q7wiix1gnfn66xsss7fdhfivl2k7bvpjs4i3lgb18ls"))

(define rust-os-str-bytes-6.6.1
  (crate-source "os_str_bytes" "6.6.1"
                "1885z1x4sm86v5p41ggrl49m58rbzzhd1kj72x46yy53p62msdg2"))

(define rust-parking-2.2.1
  (crate-source "parking" "2.2.1"
                "1fnfgmzkfpjd69v4j9x737b1k8pnn054bvzcn5dm3pkgq595d3gk"))

(define rust-paste-1.0.15
  (crate-source "paste" "1.0.15"
                "02pxffpdqkapy292harq6asfjvadgp1s005fip9ljfsn9fvxgh2p"))

(define rust-percent-encoding-2.3.2
  (crate-source "percent-encoding" "2.3.2"
                "083jv1ai930azvawz2khv7w73xh8mnylk7i578cifndjn5y64kwv"))

(define rust-phf-0.13.1
  (crate-source "phf" "0.13.1"
                "1pzswx5gdglgjgp4azyzwyr4gh031r0kcnpqq6jblga72z3jsmn1"))

(define rust-phf-generator-0.13.1
  (crate-source "phf_generator" "0.13.1"
                "0dwpp11l41dy9mag4phkyyvhpf66lwbp79q3ik44wmhyfqxcwnhk"))

(define rust-phf-shared-0.13.1
  (crate-source "phf_shared" "0.13.1"
                "0rpjchnswm0x5l4mz9xqfpw0j4w68sjvyqrdrv13h7lqqmmyyzz5"))

(define rust-pin-project-1.1.11
  (crate-source "pin-project" "1.1.11"
                "05zm3y3bl83ypsr6favxvny2kys4i19jiz1y18ylrbxwsiz9qx7i"))

(define rust-pin-project-internal-1.1.11
  (crate-source "pin-project-internal" "1.1.11"
                "1ik4mpb92da75inmjvxf2qm61vrnwml3x24wddvrjlqh1z9hxcnr"))

(define rust-pin-project-lite-0.2.17
  (crate-source "pin-project-lite" "0.2.17"
                "1kfmwvs271si96zay4mm8887v5khw0c27jc9srw1a75ykvgj54x8"))

(define rust-piper-0.2.5
  (crate-source "piper" "0.2.5"
                "1hd3j94mw5dwc457gs9ssb2r5b9iipywndf5srqx7pj38jd4fdf8"))

(define rust-pkg-config-0.3.33
  (crate-source "pkg-config" "0.3.33"
                "17jnqmcbxsnwhg9gjf0nh6dj5k0x3hgwi3mb9krjnmfa9v435w8r"))

(define rust-plain-0.2.3
  (crate-source "plain" "0.2.3"
                "19n1xbxb4wa7w891268bzf6cbwq4qvdb86bik1z129qb0xnnnndl"))

(define rust-png-0.18.1
  (crate-source "png" "0.18.1"
                "0qca282xp8a6d7mikxrwji3f52mjn4vnqxz2v9iz5adj665rnxk0"))

(define rust-polling-3.11.0
  (crate-source "polling" "3.11.0"
                "0622qfbxi3gb0ly2c99n3xawp878fkrd1sl83hjdhisx11cly3jx"))

(define rust-poly1305-0.8.0
  (crate-source "poly1305" "0.8.0"
                "1grs77skh7d8vi61ji44i8gpzs3r9x7vay50i6cg8baxfa8bsnc1"))

(define rust-polyval-0.6.2
  (crate-source "polyval" "0.6.2"
                "09gs56vm36ls6pyxgh06gw2875z2x77r8b2km8q28fql0q6yc7wx"))

(define rust-powerfmt-0.2.0
  (crate-source "powerfmt" "0.2.0"
                "14ckj2xdpkhv3h6l5sdmb9f1d57z8hbfpdldjc2vl5givq2y77j3"))

(define rust-ppv-lite86-0.2.21
  (crate-source "ppv-lite86" "0.2.21"
                "1abxx6qz5qnd43br1dd9b2savpihzjza8gb4fbzdql1gxp2f7sl5"))

(define rust-prctl-1.0.0
  (crate-source "prctl" "1.0.0"
                "0lkgnid3sjfbqf3sbcgyihlw80a6n9l6m0n23b7f5pm927qk96h5"))

(define rust-predicates-3.1.4
  (crate-source "predicates" "3.1.4"
                "1ziwwshyl5d7yf9anyb8ldamqrx0kv1w3mhdnzkpx8i85y9z5a5d"))

(define rust-predicates-core-1.0.10
  (crate-source "predicates-core" "1.0.10"
                "0i6ia05imr1fsppc1z2lg0g2kpalz7crmlx0n4ql0sqnyd38glya"))

(define rust-predicates-tree-1.0.13
  (crate-source "predicates-tree" "1.0.13"
                "1wp2farzvl4aarpa3sdq59bd1rk0zzqrszj6n0fi7j1rgf21ppnh"))

(define rust-prettyplease-0.2.37
  (crate-source "prettyplease" "0.2.37"
                "0azn11i1kh0byabhsgab6kqs74zyrg69xkirzgqyhz6xmjnsi727"))

(define rust-proc-macro-crate-3.5.0
  (crate-source "proc-macro-crate" "3.5.0"
                "0kv1g1d1zjwxlgcaba2qlshzyy32j03xic8rskqlcr5mnblsfyz6"))

(define rust-proc-macro-error-1.0.4
  (crate-source "proc-macro-error" "1.0.4"
                "1373bhxaf0pagd8zkyd03kkx6bchzf6g0dkwrwzsnal9z47lj9fs"))

(define rust-proc-macro-error-attr-1.0.4
  (crate-source "proc-macro-error-attr" "1.0.4"
                "0sgq6m5jfmasmwwy8x4mjygx5l7kp8s4j60bv25ckv2j1qc41gm1"))

(define rust-proc-macro-hack-0.4.3
  (crate-source "proc-macro-hack" "0.4.3"
                "1qlfck1fiwrj0wdv71z06bm0alpfsyq9pywfzx2cr607b145dyfp"))

(define rust-proc-macro-hack-impl-0.4.3
  (crate-source "proc-macro-hack-impl" "0.4.3"
                "09q0jvdm5g0balskv9q446l9h7k3bk0fzmnxqzbz8d8nmvq5prbv"))

(define rust-profiling-1.0.17
  (crate-source "profiling" "1.0.17"
                "0wqp6i1bl7azy9270dp92srbbr55mgdh9qnk5b1y44lyarmlif1y"))

(define rust-proptest-1.11.0
  (crate-source "proptest" "1.11.0"
                "0i27rr5drw4ic8hjzx6i1c6q8s7kmsgpfmzy4m80ys2c6k1gqiab"))

(define rust-quick-error-1.2.3
  (crate-source "quick-error" "1.2.3"
                "1q6za3v78hsspisc197bg3g7rpc989qycy8ypr8ap8igv10ikl51"))

(define rust-quick-xml-0.39.2
  (crate-source "quick-xml" "0.39.2"
                "0z86jkw618p0d7q3zqp7pzh7cnf7wwlanzx8gyma3dffwzl233wm"))

(define rust-quote-0.3.15
  (crate-source "quote" "0.3.15"
                "0yhnnix4dzsv8y4wwz4csbnqjfh73al33j35msr10py6cl5r4vks"))

(define rust-r-efi-5.3.0
  (crate-source "r-efi" "5.3.0"
                "03sbfm3g7myvzyylff6qaxk4z6fy76yv860yy66jiswc2m6b7kb9"))

(define rust-r-efi-6.0.0
  (crate-source "r-efi" "6.0.0"
                "1gyrl2k5fyzj9k7kchg2n296z5881lg7070msabid09asp3wkp7q"))

(define rust-rand-0.9.4
  (crate-source "rand" "0.9.4"
                "1sknbxgs6nfg0nxdd7689lwbyr2i4vaswchrv4b34z8vpc3azia4"))

(define rust-rand-chacha-0.3.1
  (crate-source "rand_chacha" "0.3.1"
                "123x2adin558xbhvqb8w4f6syjsdkmqff8cxwhmjacpsl1ihmhg6"))

(define rust-rand-chacha-0.9.0
  (crate-source "rand_chacha" "0.9.0"
                "1jr5ygix7r60pz0s1cv3ms1f6pd1i9pcdmnxzzhjc3zn3mgjn0nk"))

(define rust-rand-core-0.6.4
  (crate-source "rand_core" "0.6.4"
                "0b4j2v4cb5krak1pv6kakv4sz6xcwbrmy2zckc32hsigbrwy82zc"))

(define rust-rand-core-0.9.5
  (crate-source "rand_core" "0.9.5"
                "0g6qc5r3f0hdmz9b11nripyp9qqrzb0xqk9piip8w8qlvqkcibvn"))

(define rust-rand-xorshift-0.4.0
  (crate-source "rand_xorshift" "0.4.0"
                "0njsn25pis742gb6b89cpq7jp48v9n23a9fvks10yczwks8n4fai"))

(define rust-raw-window-handle-0.6.2
  (crate-source "raw-window-handle" "0.6.2"
                "0ff5c648hncwx7hm2a8fqgqlbvbl4xawb6v3xxv9wkpjyrr5arr0"))

(define rust-rayon-1.12.0
  (crate-source "rayon" "1.12.0"
                "0vcj63xgnk72c30vdrak7dhl53snnaqv9x2faf1d94hzg1kb2fgv"))

(define rust-rayon-core-1.13.0
  (crate-source "rayon-core" "1.13.0"
                "14dbr0sq83a6lf1rfjq5xdpk5r6zgzvmzs5j6110vlv2007qpq92"))

(define rust-redox-users-0.4.6
  (crate-source "redox_users" "0.4.6"
                "0hya2cxx6hxmjfxzv9n8rjl5igpychav7zfi1f81pz6i4krry05s"))

(define rust-redox-users-0.5.2
  (crate-source "redox_users" "0.5.2"
                "1b17q7gf7w8b1vvl53bxna24xl983yn7bd00gfbii74bcg30irm4"))

(define rust-regex-1.12.3
  (crate-source "regex" "1.12.3"
                "0xp2q0x7ybmpa5zlgaz00p8zswcirj9h8nry3rxxsdwi9fhm81z1"))

(define rust-regex-syntax-0.8.10
  (crate-source "regex-syntax" "0.8.10"
                "02jx311ka0daxxc7v45ikzhcl3iydjbbb0mdrpc1xgg8v7c7v2fw"))

(define rust-rusb-0.8.1
  (crate-source "rusb" "0.8.1"
                "1b80icrc7amkg1mz1cwi4hprslfcw1g3w2vm3ixyfnyc5130i9fr"))

(define rust-rustc-version-0.4.1
  (crate-source "rustc_version" "0.4.1"
                "14lvdsmr5si5qbqzrajgb6vfn69k0sfygrvfvr2mps26xwi3mjyg"))

(define rust-rustix-0.38.44
  (crate-source "rustix" "0.38.44"
                "0m61v0h15lf5rrnbjhcb9306bgqrhskrqv7i1n0939dsw8dbrdgx"))

(define rust-rusty-fork-0.3.1
  (crate-source "rusty-fork" "0.3.1"
                "1qkf9rvz2irb1wlbkrhrns8n9hnax48z1lgql5nqyr2fyagzfsyc"))

(define rust-salsa20-0.10.2
  (crate-source "salsa20" "0.10.2"
                "04w211x17xzny53f83p8f7cj7k2hi8zck282q5aajwqzydd2z8lp"))

(define rust-same-file-1.0.6
  (crate-source "same-file" "1.0.6"
                "00h5j1w87dmhnvbv9l8bic3y7xxsnjmssvifw2ayvgx9mb1ivz4k"))

(define rust-scoped-tls-1.0.1
  (crate-source "scoped-tls" "1.0.1"
                "15524h04mafihcvfpgxd8f4bgc3k95aclz8grjkg9a0rxcvn9kz1"))

(define rust-semver-1.0.28
  (crate-source "semver" "1.0.28"
                "1kaimrpy876bcgi8bfj0qqfxk77zm9iz2zhn1hp9hj685z854y4a"))

(define rust-serde-spanned-1.1.1
  (crate-source "serde_spanned" "1.1.1"
                "09jzk7i6wihn3d8i3wi4j4n98ghi93c3b8m8k64nxq0ijn3vaqk6"))

(define rust-sha-1-0.9.8
  (crate-source "sha-1" "0.9.8"
                "19jibp8l9k5v4dnhj5kfhaczdfd997h22qz0hin6pw9wvc9ngkcr"))

(define rust-sha-1-0.10.1
  (crate-source "sha-1" "0.10.1"
                "1700fs5aiiailpd5h0ax4sgs2ngys0mqf3p4j0ry6j2p2zd8l1gm"))

(define rust-sharded-slab-0.1.7
  (crate-source "sharded-slab" "0.1.7"
                "1xipjr4nqsgw34k7a2cgj9zaasl2ds6jwn89886kww93d32a637l"))

(define rust-shlex-1.3.0
  (crate-source "shlex" "1.3.0"
                "0r1y6bv26c1scpxvhg2cabimrmwgbp4p3wy6syj9n0c4s3q2znhg"))

(define rust-signal-hook-registry-1.4.8
  (crate-source "signal-hook-registry" "1.4.8"
                "06vc7pmnki6lmxar3z31gkyg9cw7py5x9g7px70gy2hil75nkny4"))

(define rust-simd-adler32-0.3.9
  (crate-source "simd-adler32" "0.3.9"
                "0532ysdwcvzyp2bwpk8qz0hijplcdwpssr5gy5r7qwqqy5z5qgbh"))

(define rust-simd-cesu8-1.1.1
  (crate-source "simd_cesu8" "1.1.1"
                "0crcbgvyycmazji2vqj9vxn2czdyl3gxmicp4xqdzkc7pdbh3ycl"))

(define rust-simdutf8-0.1.5
  (crate-source "simdutf8" "0.1.5"
                "0vmpf7xaa0dnaikib5jlx6y4dxd3hxqz6l830qb079g7wcsgxag3"))

(define rust-siphasher-1.0.2
  (crate-source "siphasher" "1.0.2"
                "13k7cfbpcm8qgj9p2n8dwg9skv9s0hxk5my30j5chy1p4l78bamj"))

(define rust-slab-0.4.12
  (crate-source "slab" "0.4.12"
                "1xcwik6s6zbd3lf51kkrcicdq2j4c1fw0yjdai2apy9467i0sy8c"))

(define rust-slog-2.8.2
  (crate-source "slog" "2.8.2"
                "1hcmd6fzkxqqjy6sv31cbw6gqdzq93njcr06zjyx48hvd5jqafwv"))

(define rust-slog-term-2.9.2
  (crate-source "slog-term" "2.9.2"
                "1d891y1lr41l1af4xalnikdq2b4xq1qkhay0skxddviq1dlgrcaw"))

(define rust-static-assertions-1.1.0
  (crate-source "static_assertions" "1.1.0"
                "0gsl6xmw10gvn3zs1rv99laj5ig7ylffnh71f9l34js4nr4r7sx2"))

(define rust-strsim-0.10.0
  (crate-source "strsim" "0.10.0"
                "08s69r4rcrahwnickvi0kq49z524ci50capybln83mg6b473qivk"))

(define rust-strsim-0.11.1
  (crate-source "strsim" "0.11.1"
                "0kzvqlw8hxqb7y598w1s0hxlnmi84sg5vsipp3yg5na5d1rvba3x"))

(define rust-structure-0.1.2
  (crate-source "structure" "0.1.2"
                "0ngss4aylxg0pjwj8x5pv159hvh92ldikn8lic0mp4zqkkmrldx8"))

(define rust-structure-macro-impl-0.1.2
  (crate-source "structure-macro-impl" "0.1.2"
                "1jksyxhp7z83rxm6x427pps8f03hgymzz3v8g1cbpj194jgm5h70"))

(define rust-strum-0.28.0
  (crate-source "strum" "0.28.0"
                "1ggr0if083c1mz9w33hkdjsp0iqk2fz9n49bvb73knwihydxwa4n"))

(define rust-strum-macros-0.28.0
  (crate-source "strum_macros" "0.28.0"
                "0r7n6v5b3x85m52isyc8wq78irmr22g0hmj1xn3pbq8f4yhfx1db"))

(define rust-subtle-2.4.1
  (crate-source "subtle" "2.4.1"
                "00b6jzh9gzb0h9n25g06nqr90z3xzqppfhhb260s1hjhh4pg7pkb"))

(define rust-syn-1.0.109
  (crate-source "syn" "1.0.109"
                "0ds2if4600bd59wsv7jjgfkayfzy3hnazs394kz6zdkmna8l3dkj"))

(define rust-system-deps-7.0.8
  (crate-source "system-deps" "7.0.8"
                "1rwnfw9dm6ck65a7lfjfpn2c91gwj88brz2i09z3fdbknvz3asir"))

(define rust-tabwriter-1.4.1
  (crate-source "tabwriter" "1.4.1"
                "0ch4823i90iw35an0g000f3ii8cs8dkv5gnbddzgyzf81qpizsgw"))

(define rust-tempfile-3.27.0
  (crate-source "tempfile" "3.27.0"
                "1gblhnyfjsbg9wjg194n89wrzah7jy3yzgnyzhp56f3v9jd7wj9j"))

(define rust-term-1.2.1
  (crate-source "term" "1.2.1"
                "1qgp7kcsh7q7b967hz4nzklly7wsgipzg64bq3zrjqran5vp3hnq"))

(define rust-termcolor-1.4.1
  (crate-source "termcolor" "1.4.1"
                "0mappjh3fj3p2nmrg4y7qv94rchwi9mzmgmfflr8p2awdj7lyy86"))

(define rust-termtree-0.5.1
  (crate-source "termtree" "0.5.1"
                "10s610ax6nb70yi7xfmwcb6d3wi9sj5isd0m63gy2pizr2zgwl4g"))

(define rust-thiserror-1.0.69
  (crate-source "thiserror" "1.0.69"
                "0lizjay08agcr5hs9yfzzj6axs53a2rgx070a1dsi3jpkcrzbamn"))

(define rust-thiserror-impl-1.0.69
  (crate-source "thiserror-impl" "1.0.69"
                "1h84fmn2nai41cxbhk6pqf46bxqq1b344v8yz089w1chzi76rvjg"))

(define rust-thread-local-1.1.9
  (crate-source "thread_local" "1.1.9"
                "1191jvl8d63agnq06pcnarivf63qzgpws5xa33hgc92gjjj4c0pn"))

(define rust-toml-1.1.2+spec-1.1.0
  (crate-source "toml" "1.1.2+spec-1.1.0"
                "1vpggpamqhw4852kic7465zsidczsla06wz6friqkkfbhigd3ww1"))

(define rust-toml-datetime-1.1.1+spec-1.1.0
  (crate-source "toml_datetime" "1.1.1+spec-1.1.0"
                "1mws2mkkf46l7inn77azhm0vdwxngv9vsbhbl0ah33p2c9gzcr9i"))

(define rust-toml-edit-0.25.11+spec-1.1.0
  (crate-source "toml_edit" "0.25.11+spec-1.1.0"
                "0awzffbkx33v9x4h19b5mfrwp3sn4ifr16y58sbk6j6l5v9c8n8b"))

(define rust-toml-parser-1.1.2+spec-1.1.0
  (crate-source "toml_parser" "1.1.2+spec-1.1.0"
                "09kmzc55a0j21whm290wlf5a8b18a0qc87a1s8sncrckc6wfkax2"))

(define rust-toml-writer-1.1.1+spec-1.1.0
  (crate-source "toml_writer" "1.1.1+spec-1.1.0"
                "1nwjhvvrxz8f4ck1qi4xcz2x9qhpci37nrknhxxf9sqk22dsyvbm"))

(define rust-tracing-0.1.44
  (crate-source "tracing" "0.1.44"
                "006ilqkg1lmfdh3xhg3z762izfwmxcvz0w7m4qx2qajbz9i1drv3"))

(define rust-tracing-attributes-0.1.31
  (crate-source "tracing-attributes" "0.1.31"
                "1np8d77shfvz0n7camx2bsf1qw0zg331lra0hxb4cdwnxjjwz43l"))

(define rust-tracing-core-0.1.36
  (crate-source "tracing-core" "0.1.36"
                "16mpbz6p8vd6j7sf925k9k8wzvm9vdfsjbynbmaxxyq6v7wwm5yv"))

(define rust-tracing-log-0.2.0
  (crate-source "tracing-log" "0.2.0"
                "1hs77z026k730ij1a9dhahzrl0s073gfa2hm5p0fbl0b80gmz1gf"))

(define rust-tracing-subscriber-0.3.23
  (crate-source "tracing-subscriber" "0.3.23"
                "06fkr0qhggvrs861d7f74pn3i3a10h5jsp4n70jj9ys5b675fzyb"))

(define rust-udev-0.9.3
  (crate-source "udev" "0.9.3"
                "17vy1yc6ipb5m2kc2d4lx2qpj45yr7grsjzm3y2gq0a4xblkfkmg"))

(define rust-uds-windows-1.2.1
  (crate-source "uds_windows" "1.2.1"
                "0vidqwwfgn8wyzvbxiqil787b4wyqjia50zpdbbjqx7n8wlgpxpj"))

(define rust-unarray-0.1.4
  (crate-source "unarray" "0.1.4"
                "154smf048k84prsdgh09nkm2n0w0336v84jd4zikyn6v6jrqbspa"))

(define rust-unicode-ident-1.0.24
  (crate-source "unicode-ident" "1.0.24"
                "0xfs8y1g7syl2iykji8zk5hgfi5jw819f5zsrbaxmlzwsly33r76"))

(define rust-unicode-linebreak-0.1.5
  (crate-source "unicode-linebreak" "0.1.5"
                "07spj2hh3daajg335m4wdav6nfkl0f6c0q72lc37blr97hych29v"))

(define rust-unicode-segmentation-1.13.2
  (crate-source "unicode-segmentation" "1.13.2"
                "135a26m4a0wj319gcw28j6a5aqvz00jmgwgmcs6szgxjf942facn"))

(define rust-unicode-width-0.2.2
  (crate-source "unicode-width" "0.2.2"
                "0m7jjzlcccw716dy9423xxh0clys8pfpllc5smvfxrzdf66h9b5l"))

(define rust-unicode-xid-0.2.6
  (crate-source "unicode-xid" "0.2.6"
                "0lzqaky89fq0bcrh6jj6bhlz37scfd8c7dsj5dq7y32if56c1hgb"))

(define rust-universal-hash-0.5.1
  (crate-source "universal-hash" "0.5.1"
                "1sh79x677zkncasa95wz05b36134822w6qxmi1ck05fwi33f47gw"))

(define rust-utf8parse-0.2.2
  (crate-source "utf8parse" "0.2.2"
                "088807qwjq46azicqwbhlmzwrbkz7l4hpw43sdkdyyk524vdxaq6"))

(define rust-valuable-0.1.1
  (crate-source "valuable" "0.1.1"
                "0r9srp55v7g27s5bg7a2m095fzckrcdca5maih6dy9bay6fflwxs"))

(define rust-vcpkg-0.2.15
  (crate-source "vcpkg" "0.2.15"
                "09i4nf5y8lig6xgj3f7fyrvzd3nlaw4znrihw8psidvv5yk4xkdc"))

(define rust-version-check-0.9.5
  (crate-source "version_check" "0.9.5"
                "0nhhi4i5x89gm911azqbn7avs9mdacw2i3vcz3cnmz3mv4rqz4hb"))

(define rust-version-compare-0.2.1
  (crate-source "version-compare" "0.2.1"
                "03nziqxwnxlizl42cwsx33vi5xd2cf2jnszhh9rzay7g6xl8bhh3"))

(define rust-wait-timeout-0.2.1
  (crate-source "wait-timeout" "0.2.1"
                "04azqv9mnfxgvnc8j2wp362xraybakh2dy1nj22gj51rdl93pb09"))

(define rust-walkdir-2.5.0
  (crate-source "walkdir" "2.5.0"
                "0jsy7a710qv8gld5957ybrnc07gavppp963gs32xk4ag8130jy99"))

(define rust-wasi-0.11.1+wasi-snapshot-preview1
  (crate-source "wasi" "0.11.1+wasi-snapshot-preview1"
                "0jx49r7nbkbhyfrfyhz0bm4817yrnxgd3jiwwwfv0zl439jyrwyc"))

(define rust-wayland-csd-frame-0.3.0
  (crate-source "wayland-csd-frame" "0.3.0"
                "0zjcmcqprfzx57hlm741n89ssp4sha5yh5cnmbk2agflvclm0p32"))

(define rust-wayland-cursor-0.31.14
  (crate-source "wayland-cursor" "0.31.14"
                "0kdk7xwj465idk54jf1f24024gdp63wyagca68a176xyh23x2lja"))

(define rust-wayland-protocols-misc-0.3.12
  (crate-source "wayland-protocols-misc" "0.3.12"
                "1j19dg8h98s153rj2fvbqkghjicdfgjjkr6nvaw0jgpjkrcng5bf"))

(define rust-wayland-protocols-plasma-0.3.12
  (crate-source "wayland-protocols-plasma" "0.3.12"
                "14adi3xgkldbih60705gshlq2lskds5chhsn3znk271cxgqqqv9b"))

(define rust-wayland-protocols-wlr-0.3.12
  (crate-source "wayland-protocols-wlr" "0.3.12"
                "0d424vn2hj27r4gjlshm6hy8fcqysr805jkqdjbwgmrng0pya17b"))

(define rust-wayland-scanner-0.31.10
  (crate-source "wayland-scanner" "0.31.10"
                "0jjbsb04pzz8kqiw0wy2ssqx6dqpy70ixrm3ck1vsvnq1y8llclw"))

(define rust-wayland-sys-0.31.11
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "wayland-sys" "0.31.11"
                "1gp3hlkxx13i55lyyi794vnw9a780z3skx0xhj71zr69xwzv5snq"))

(define rust-web-time-1.1.0
  (crate-source "web-time" "1.1.0"
                "1fx05yqx83dhx628wb70fyy10yjfq1jpl20qfqhdkymi13rq0ras"))

(define rust-winapi-0.3.9
  (crate-source "winapi" "0.3.9"
                "06gl025x418lchw1wxj64ycr7gha83m44cjr5sarhynd9xkrm0sw"))

(define rust-winapi-i686-pc-windows-gnu-0.4.0
  (crate-source "winapi-i686-pc-windows-gnu" "0.4.0"
                "1dmpa6mvcvzz16zg6d5vrfy4bxgg541wxrcip7cnshi06v38ffxc"))

(define rust-winapi-util-0.1.11
  (crate-source "winapi-util" "0.1.11"
                "08hdl7mkll7pz8whg869h58c1r9y7in0w0pk8fm24qc77k0b39y2"))

(define rust-winapi-x86-64-pc-windows-gnu-0.4.0
  (crate-source "winapi-x86_64-pc-windows-gnu" "0.4.0"
                "0gqq64czqb64kskjryj8isp62m2sgvx25yyj3kpc2myh85w24bki"))

(define rust-windows-0.62.2
  (crate-source "windows" "0.62.2"
                "10457l9ihrbw8j79z2v4plyjxkf6xvb5npd0lqwmkh702gpaszsj"))

(define rust-windows-aarch64-gnullvm-0.48.5
  (crate-source "windows_aarch64_gnullvm" "0.48.5"
                "1n05v7qblg1ci3i567inc7xrkmywczxrs1z3lj3rkkxw18py6f1b"))

(define rust-windows-aarch64-gnullvm-0.52.6
  (crate-source "windows_aarch64_gnullvm" "0.52.6"
                "1lrcq38cr2arvmz19v32qaggvj8bh1640mdm9c2fr877h0hn591j"))

(define rust-windows-aarch64-msvc-0.48.5
  (crate-source "windows_aarch64_msvc" "0.48.5"
                "1g5l4ry968p73g6bg6jgyvy9lb8fyhcs54067yzxpcpkf44k2dfw"))

(define rust-windows-aarch64-msvc-0.52.6
  (crate-source "windows_aarch64_msvc" "0.52.6"
                "0sfl0nysnz32yyfh773hpi49b1q700ah6y7sacmjbqjjn5xjmv09"))

(define rust-windows-collections-0.3.2
  (crate-source "windows-collections" "0.3.2"
                "0436rjbkqn3j9m2v2lcmwwk0l3n2r57yvqb7fcy4m8d8y5ddkci3"))

(define rust-windows-core-0.62.2
  (crate-source "windows-core" "0.62.2"
                "1swxpv1a8qvn3bkxv8cn663238h2jccq35ff3nsj61jdsca3ms5q"))

(define rust-windows-future-0.3.2
  (crate-source "windows-future" "0.3.2"
                "1jq5qs2dwzf6rl60f8gr49z2mifxsrdh4y4yfdws467ya41gkmp1"))

(define rust-windows-i686-gnu-0.48.5
  (crate-source "windows_i686_gnu" "0.48.5"
                "0gklnglwd9ilqx7ac3cn8hbhkraqisd0n83jxzf9837nvvkiand7"))

(define rust-windows-i686-gnu-0.52.6
  (crate-source "windows_i686_gnu" "0.52.6"
                "02zspglbykh1jh9pi7gn8g1f97jh1rrccni9ivmrfbl0mgamm6wf"))

(define rust-windows-i686-gnullvm-0.52.6
  (crate-source "windows_i686_gnullvm" "0.52.6"
                "0rpdx1537mw6slcpqa0rm3qixmsb79nbhqy5fsm3q2q9ik9m5vhf"))

(define rust-windows-i686-msvc-0.48.5
  (crate-source "windows_i686_msvc" "0.48.5"
                "01m4rik437dl9rdf0ndnm2syh10hizvq0dajdkv2fjqcywrw4mcg"))

(define rust-windows-i686-msvc-0.52.6
  (crate-source "windows_i686_msvc" "0.52.6"
                "0rkcqmp4zzmfvrrrx01260q3xkpzi6fzi2x2pgdcdry50ny4h294"))

(define rust-windows-implement-0.60.2
  (crate-source "windows-implement" "0.60.2"
                "1psxhmklzcf3wjs4b8qb42qb6znvc142cb5pa74rsyxm1822wgh5"))

(define rust-windows-interface-0.59.3
  (crate-source "windows-interface" "0.59.3"
                "0n73cwrn4247d0axrk7gjp08p34x1723483jxjxjdfkh4m56qc9z"))

(define rust-windows-link-0.2.1
  (crate-source "windows-link" "0.2.1"
                "1rag186yfr3xx7piv5rg8b6im2dwcf8zldiflvb22xbzwli5507h"))

(define rust-windows-numerics-0.3.1
  (crate-source "windows-numerics" "0.3.1"
                "09hgbg8pf89r4090yyhh9q29ppi7yyxkgmga9ascshy19a240bkf"))

(define rust-windows-result-0.4.1
  (crate-source "windows-result" "0.4.1"
                "1d9yhmrmmfqh56zlj751s5wfm9a2aa7az9rd7nn5027nxa4zm0bp"))

(define rust-windows-strings-0.5.1
  (crate-source "windows-strings" "0.5.1"
                "14bhng9jqv4fyl7lqjz3az7vzh8pw0w4am49fsqgcz67d67x0dvq"))

(define rust-windows-sys-0.48.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.48.0"
                "1aan23v5gs7gya1lc46hqn9mdh8yph3fhxmhxlw36pn6pqc28zb7"))

(define rust-windows-sys-0.52.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.52.0"
                "0gd3v4ji88490zgb6b5mq5zgbvwv7zx1ibn8v3x83rwcdbryaar8"))

(define rust-windows-sys-0.59.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.59.0"
                "0fw5672ziw8b3zpmnbp9pdv1famk74f1l9fcbc3zsrzdg56vqf0y"))

(define rust-windows-sys-0.61.2
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.61.2"
                "1z7k3y9b6b5h52kid57lvmvm05362zv1v8w0gc7xyv5xphlp44xf"))

(define rust-windows-targets-0.48.5
  (crate-source "windows-targets" "0.48.5"
                "034ljxqshifs1lan89xwpcy1hp0lhdh4b5n0d2z4fwjx2piacbws"))

(define rust-windows-targets-0.52.6
  (crate-source "windows-targets" "0.52.6"
                "0wwrx625nwlfp7k93r2rra568gad1mwd888h1jwnl0vfg5r4ywlv"))

(define rust-windows-threading-0.2.1
  (crate-source "windows-threading" "0.2.1"
                "0dsvsy33vxs0153z4n39sqkzx382cjjkrd46rb3z3zfak5dvsj9r"))

(define rust-windows-version-0.1.7
  (crate-source "windows-version" "0.1.7"
                "0c9nnqpcq770977k77mw1p66gpw45khwhqkjdcrd1f89l4fhl1p4"))

(define rust-windows-x86-64-gnu-0.48.5
  (crate-source "windows_x86_64_gnu" "0.48.5"
                "13kiqqcvz2vnyxzydjh73hwgigsdr2z1xpzx313kxll34nyhmm2k"))

(define rust-windows-x86-64-gnu-0.52.6
  (crate-source "windows_x86_64_gnu" "0.52.6"
                "0y0sifqcb56a56mvn7xjgs8g43p33mfqkd8wj1yhrgxzma05qyhl"))

(define rust-windows-x86-64-gnullvm-0.48.5
  (crate-source "windows_x86_64_gnullvm" "0.48.5"
                "1k24810wfbgz8k48c2yknqjmiigmql6kk3knmddkv8k8g1v54yqb"))

(define rust-windows-x86-64-gnullvm-0.52.6
  (crate-source "windows_x86_64_gnullvm" "0.52.6"
                "03gda7zjx1qh8k9nnlgb7m3w3s1xkysg55hkd1wjch8pqhyv5m94"))

(define rust-windows-x86-64-msvc-0.48.5
  (crate-source "windows_x86_64_msvc" "0.48.5"
                "0f4mdp895kkjh9zv8dxvn4pc10xr7839lf5pa9l0193i2pkgr57d"))

(define rust-windows-x86-64-msvc-0.52.6
  (crate-source "windows_x86_64_msvc" "0.52.6"
                "1v7rb5cibyzx8vak29pdrk8nx9hycsjs4w0jgms08qk49jl6v7sq"))

(define rust-x11-dl-2.21.0
  (crate-source "x11-dl" "2.21.0"
                "0vsiq62xpcfm0kn9zjw5c9iycvccxl22jya8wnk18lyxzqj5jwrq"))

(define rust-x11rb-0.13.2
  (crate-source "x11rb" "0.13.2"
                "053lvnaw9ycbl791mgwly2hw27q6vqgzrb1y5kz1as52wmdsm4wr"))

(define rust-x11rb-protocol-0.13.2
  (crate-source "x11rb-protocol" "0.13.2"
                "1g81cznbyn522b0fbis0i44wh3adad2vhsz5pzf99waf3sbc4vza"))

(define rust-xcursor-0.3.10
  (crate-source "xcursor" "0.3.10"
                "0awgy98awg4ydcfmynqfcwvl4bnnfcm4i2vvnk2n926a02jy9jdy"))

(define rust-xkbcommon-dl-0.4.2
  (crate-source "xkbcommon-dl" "0.4.2"
                "1iai0r3b5skd9vbr8z5b0qixiz8jblzfm778ddm8ba596a0dwffh"))

(define rust-xkeysym-0.2.1
  (crate-source "xkeysym" "0.2.1"
                "0mksx670cszyd7jln6s7dhkw11hdfv7blwwr3isq98k22ljh1k5r"))

(define rust-xml-rs-0.8.28
  (crate-source "xml-rs" "0.8.28"
                "0grdj7xwbki5zrkalrg8dljyf14y4yj3wrj34sbzqp06i9zk7s1s"))

(define rust-yansi-1.0.1
  (crate-source "yansi" "1.0.1"
                "0jdh55jyv0dpd38ij4qh60zglbw9aa8wafqai6m0wa7xaxk3mrfg"))

(define rust-yubico-manager-0.9.0
  (crate-source "yubico_manager" "0.9.0"
                "1vlf0vpfma3gfhlpdss9fhhmsispyakkzn9vd2w3cy7j3110jr7z"))

(define rust-zerocopy-0.8.48
  (crate-source "zerocopy" "0.8.48"
                "1sb8plax8jbrsng1jdval7bdhk7hhrx40dz3hwh074k6knzkgm7f"))

(define rust-zerocopy-derive-0.8.48
  (crate-source "zerocopy-derive" "0.8.48"
                "1m5s0g92cxggqc74j83k1priz24k3z93sj5gadppd20p9c4cvqvh"))

(define rust-zeroize-1.8.2
  (crate-source "zeroize" "1.8.2"
                "1l48zxgcv34d7kjskr610zqsm6j2b4fcr2vfh9jm9j1jgvk58wdr"))

(define rust-zmij-1.0.21
  (crate-source "zmij" "1.0.21"
                "1amb5i6gz7yjb0dnmz5y669674pqmwbj44p4yfxfv2ncgvk8x15q"))

(define rust-hash32-0.3.1
  (crate-source "hash32" "0.3.1"
                "01h68z8qi5gl9lnr17nz10lay8wjiidyjdyd60kqx8ibj090pmj7"))

(define rust-scroll-0.13.0
  (crate-source "scroll" "0.13.0"
                "1pbs3vxhrxcvj9hbjw4hiijbqlz0lkfxc9351mv34hcb4ka7q9f1"))

(define rust-stable-deref-trait-1.2.0
  (crate-source "stable_deref_trait" "1.2.0"
                "1lxjr8q2n534b2lhkxd6l6wcddzjvnksi58zv11f9y0jjmr15wd8"))

(define rust-abi-stable-0.11.3
  (crate-source "abi_stable" "0.11.3"
                "0if428pq8ly97zi6q1842nak977rwxnj17650i8gwpxh7qnm3mk9"))

(define rust-abi-stable-derive-0.11.3
  (crate-source "abi_stable_derive" "0.11.3"
                "16780mmr2hwx8ajcq59nhvq3krv5i8r7mg41x08fx907nil885yp"))

(define rust-abi-stable-shared-0.11.0
  (crate-source "abi_stable_shared" "0.11.0"
                "0qrbmlypvxx3zij1c6w6yykpp5pjcfx9qr2d9lzyc8y1i1vdzddj"))

(define rust-alloca-0.4.0
  (crate-source "alloca" "0.4.0"
                "1x6p4387rz6j7h342kp3b7bgvqzyl9mibf959pkfk9xflrgd19z5"))

(define rust-anes-0.1.6
  (crate-source "anes" "0.1.6"
                "16bj1ww1xkwzbckk32j2pnbn5vk6wgsl3q4p3j9551xbcarwnijb"))

(define rust-anymap3-1.1.0
  (crate-source "anymap3" "1.1.0"
                "1ya900mqwway69i1m32zc9sr0hgj3pb0ykdyrj4maryjv33gnpgv"))

(define rust-as-derive-utils-0.11.0
  (crate-source "as_derive_utils" "0.11.0"
                "1i2kwzxdhydicj9bqscz5w73nmx612yi3ha137qlr900b5j9cg7z"))

(define rust-autocfg-1.5.1
  (crate-source "autocfg" "1.5.1"
                "0lqasy5i30flcgih1b50kvsk6z32g09r1q4ql7q81pj6228jy0zj"))

(define rust-bincode-1.3.3
  (crate-source "bincode" "1.3.3"
                "1bfw3mnwzx5g1465kiqllp5n4r10qrqy88kdlp3jfwnq2ya5xx5i"))

(define rust-bitmaps-2.1.0
  (crate-source "bitmaps" "2.1.0"
                "18k4mcwxl96yvii5kcljkpb8pg5j4jj1zbsdn26nsx4r83846403"))

(define rust-bitmaps-3.2.1
  (crate-source "bitmaps" "3.2.1"
                "1mivd3wyyham6c8y21nq3ka29am6v8hqn7lzmwf91aks2fq89l51"))

(define rust-bumpalo-3.20.3
  (crate-source "bumpalo" "3.20.3"
                "0jc6va3nwcqikm7chnpdv1s87my3gs2j7g1sc7g3k91brg3arxbj"))

(define rust-cassowary-0.3.0
  (crate-source "cassowary" "0.3.0"
                "0lvanj0gsk6pc1chqrh4k5k0vi1rfbgzmsk46dwy3nmrqyw711nz"))

(define rust-cast-0.3.0
  (crate-source "cast" "0.3.0"
                "1dbyngbyz2qkk0jn2sxil8vrz3rnpcj142y184p9l4nbl9radcip"))

(define rust-castaway-0.2.4
  (crate-source "castaway" "0.2.4"
                "0nn5his5f8q20nkyg1nwb40xc19a08yaj4y76a8q2y3mdsmm3ify"))

(define rust-chardetng-1.0.0
  (crate-source "chardetng" "1.0.0"
                "0lwbp36klw475vw6c3jqy98frgs1kb2crkm5sgjlw1mm8i599phk"))

(define rust-chrono-0.4.45
  (crate-source "chrono" "0.4.45"
                "09rkcgk6is2sdhqs9142zv8xqnj8ryx8m9hknllqwyv9wxi9x9qs"))

(define rust-ciborium-0.2.2
  (crate-source "ciborium" "0.2.2"
                "03hgfw4674im1pdqblcp77m7rc8x2v828si5570ga5q9dzyrzrj2"))

(define rust-ciborium-io-0.2.2
  (crate-source "ciborium-io" "0.2.2"
                "0my7s5g24hvp1rs1zd1cxapz94inrvqpdf1rslrvxj8618gfmbq5"))

(define rust-ciborium-ll-0.2.2
  (crate-source "ciborium-ll" "0.2.2"
                "1n8g4j5rwkfs3rzfi6g1p7ngmz6m5yxsksryzf5k72ll7mjknrjp"))

(define rust-clru-0.6.3
  (crate-source "clru" "0.6.3"
                "1mb7vx7s8b3xzx7p2frly9w10b7k2yl3lvrpnvcxba0kn6fdjzqr"))

(define rust-codegen-0.2.0
  (crate-source "codegen" "0.2.0"
                "07f45z842ippz5kblcb4p7iv27kgqr8f1jfwwxq3073pxl52hqgz"))

(define rust-codespan-reporting-0.11.1
  (crate-source "codespan-reporting" "0.11.1"
                "0vkfay0aqk73d33kh79k1kqxx06ka22894xhqi89crnc6c6jff1m"))

(define rust-compact-str-0.8.2
  (crate-source "compact_str" "0.8.2"
                "0ki4hsi2cspj7d3v4xhpn6sakcny3j8jpcsinv6b59anpgmj5mkz"))

(define rust-convert-case-0.10.0
  (crate-source "convert_case" "0.10.0"
                "1fff1x78mp2c233g68my0ag0zrmjdbym8bfyahjbfy4cxza5hd33"))

(define rust-coolor-1.1.0
  (crate-source "coolor" "1.1.0"
                "1wr7q2c8l1cmigw3h7yfdpwcz5g5xbwkirsvbjhdchxgwkyjl34q"))

(define rust-core-extensions-1.5.4
  (crate-source "core_extensions" "1.5.4"
                "00vhspf51swhiq084xfflwkirn0nkkrdmkm6krrlzzb909fmxfs2"))

(define rust-core-extensions-proc-macros-1.5.4
  (crate-source "core_extensions_proc_macros" "1.5.4"
                "1sjr8bfdhxis6xkamrkr52kyk6gb9m8f864fzc47d6vhsbn3hgak"))

(define rust-criterion-0.8.2
  (crate-source "criterion" "0.8.2"
                "1wwq9pfildrkqgb5pq3mwmv297kvvsizkx7m6sjzk4i4mar4c04m"))

(define rust-criterion-plot-0.8.2
  (crate-source "criterion-plot" "0.8.2"
                "1si9mrnzgs0123mr6d5pmhxq29rxph2q6pbvwjal6mav9wphmn6q"))

(define rust-crossbeam-channel-0.5.15
  (crate-source "crossbeam-channel" "0.5.15"
                "1cicd9ins0fkpfgvz9vhz3m9rpkh6n8d3437c3wnfsdkd3wgif42"))

(define rust-crossterm-0.28.1
  (crate-source "crossterm" "0.28.1"
                "1im9vs6fvkql0sr378dfr4wdm1rrkrvr22v4i8byz05k1dd9b7c2"))

(define rust-crossterm-0.29.0
  (crate-source "crossterm" "0.29.0"
                "0yzqxxd90k7d2ac26xq1awsznsaq0qika2nv1ik3p0vzqvjg5ffq"))

(define rust-crossterm-winapi-0.9.1
  (crate-source "crossterm_winapi" "0.9.1"
                "0axbfb2ykbwbpf1hmxwpawwfs8wvmkcka5m561l7yp36ldi7rpdc"))

(define rust-crunchy-0.2.4
  (crate-source "crunchy" "0.2.4"
                "1mbp5navim2qr3x48lyvadqblcxc1dm0lqr0swrkkwy2qblvw3s6"))

(define rust-dashmap-6.2.1
  (crate-source "dashmap" "6.2.1"
                "1705w9fx4g30287dx2b0xlmy86l29hnvipba2y5cfq920rf1sdp6"))

(define rust-derive-more-2.1.1
  (crate-source "derive_more" "2.1.1"
                "0d5i10l4aff744jw7v4n8g6cv15rjk5mp0f1z522pc2nj7jfjlfp"))

(define rust-derive-more-impl-2.1.1
  (crate-source "derive_more-impl" "2.1.1"
                "1jwdp836vymp35d7mfvvalplkdgk2683nv3zjlx65n1194k9g6kr"))

(define rust-displaydoc-0.2.6
  (crate-source "displaydoc" "0.2.6"
                "0kyxwfbdmagd8afzb2pzja7wj8dhah7smxdsgw00iq8pa2jhmiqs"))

(define rust-document-features-0.2.12
  (crate-source "document-features" "0.2.12"
                "0qcgpialq3zgvjmsvar9n6v10rfbv6mk6ajl46dd4pj5hn3aif6l"))

(define rust-dunce-1.0.5
  (crate-source "dunce" "1.0.5"
                "04y8wwv3vvcqaqmqzssi6k0ii9gs6fpz96j5w9nky2ccsl23axwj"))

(define rust-encoding-rs-0.8.35
  (crate-source "encoding_rs" "0.8.35"
                "1wv64xdrr9v37rqqdjsyb8l8wzlcbab80ryxhrszvnj59wy0y0vm"))

(define rust-env-home-0.1.0
  (crate-source "env_home" "0.1.0"
                "1zn08mk95rjh97831rky1n944k024qrwjhbcgb0xv9zhrh94xy67"))

(define rust-error-code-3.3.2
  (crate-source "error-code" "3.3.2"
                "0nacxm9xr3s1rwd6fabk3qm89fyglahmbi4m512y0hr8ym6dz8ny"))

(define rust-etcetera-0.11.0
  (crate-source "etcetera" "0.11.0"
                "15myc4rl62iah8acdl1sxmrdxb8ci55zbphrv07s55qx3i6wqj6y"))

(define rust-faststr-0.2.34
  (crate-source "faststr" "0.2.34"
                "04r1031xq0gf97i9zr6amdsbpxy8d4rznfir3jk0ji00496x99qw"))

(define rust-filetime-0.2.29
  (crate-source "filetime" "0.2.29"
                "0napyyfccb26r7fyh9hg7ixrh4vph9h7y7k4iv1j19phqwrpla2w"))

(define rust-foldhash-0.2.0
  (crate-source "foldhash" "0.2.0"
                "1nvgylb099s11xpfm1kn2wcsql080nqmnhj1l25bp3r2b35j9kkp"))

(define rust-generational-arena-0.2.9
  (crate-source "generational-arena" "0.2.9"
                "1rwnfyprjwqafkwdz2irkds5a41jcjb3bsma3djknx4fy2pr8zl7"))

(define rust-generic-singleton-0.5.3
  (crate-source "generic_singleton" "0.5.3"
                "05mblr5c84afdn7v4qi6xbq207bxjv501qp2cg7mg3lpiqy94vmb"))

(define rust-getrandom-0.4.3
  (crate-source "getrandom" "0.4.3"
                "16b0202fkdwz3p2cyll82dv24ljbn0wiyy829v4lwbkbflyqh3ih"))

(define rust-gix-commitgraph-0.37.1
  (crate-source "gix-commitgraph" "0.37.1"
                "1frafvbz653dydj0afrjq13xk2gl38qnzgb4gsjgd9w4yh6msrvz"))

(define rust-gix-config-value-0.18.1
  (crate-source "gix-config-value" "0.18.1"
                "1axsw5zvajcaff1kddgd9gc4b78r0k0nb5phblp6qbsm561ichpd"))

(define rust-gix-features-0.48.1
  (crate-source "gix-features" "0.48.1"
                "1g1dlpxvkz87waa5v1q6wqzckqrq3s3zl55yhlql1g1q9laswj8q"))

(define rust-gix-fs-0.21.2
  (crate-source "gix-fs" "0.21.2"
                "1zki0xj5szadpc3hp79xvp9svidag69lpn17yzi4g3krp1nz9pvc"))

(define rust-gix-glob-0.26.1
  (crate-source "gix-glob" "0.26.1"
                "0mip7w7hmwsi861anrykfv49611wpf58vdp9mdsgig0nbgpviz6i"))

(define rust-gix-hash-0.25.1
  (crate-source "gix-hash" "0.25.1"
                "1kpd9vninaiplr9hfscvij5zcwqyj1a7fg70ni87g0wwh79jc2fb"))

(define rust-gix-ignore-0.21.1
  (crate-source "gix-ignore" "0.21.1"
                "13bxm6nfw79fp1kj2c8mlsn66gsx3p1jbx2lqwfk97rcpywvm4fl"))

(define rust-gix-lock-23.0.1
  (crate-source "gix-lock" "23.0.1"
                "0b1wbxszxwg5nywqfkin310jj2af74fj9vfj4ivd9c4hkvfxxjb5"))

(define rust-gix-packetline-0.21.5
  (crate-source "gix-packetline" "0.21.5"
                "1mwir05dq8v28vfg6r9p7xgd302g3fdm2jls2v7iw0n4w07ds5xj"))

(define rust-gix-pathspec-0.18.1
  (crate-source "gix-pathspec" "0.18.1"
                "17wcg713gsj89zqra0q3yja63041vwimdcwg3qg524gf84xphl1h"))

(define rust-gix-quote-0.7.2
  (crate-source "gix-quote" "0.7.2"
                "1vz6db830hm89kmgmj27lzna51hcb920s13rg4xphayc6gy43rd6"))

(define rust-gix-shallow-0.12.1
  (crate-source "gix-shallow" "0.12.1"
                "15ydacjzi1nkmv3gxwan5zfz3pdh8ns1d7a7fnjxzia8wlpzr4m2"))

(define rust-grep-matcher-0.1.8
  (crate-source "grep-matcher" "0.1.8"
                "08w0i8iai5y672fp3fhqnpmlmbk663gxfh0bg0nv4nijjc8bgmrn"))

(define rust-grep-regex-0.1.14
  (crate-source "grep-regex" "0.1.14"
                "1vqjf7dk8lk9jr7i45cf5q99ily1bsj1ab41gg0br0mdqdbc5q0c"))

(define rust-grep-searcher-0.1.16
  (crate-source "grep-searcher" "0.1.16"
                "0d6wfw2vr8n2pwqzar4fi0c670axj13q2d151arfnj6w499jjqxc"))

(define rust-half-2.7.1
  (crate-source "half" "2.7.1"
                "0jyq42xfa6sghc397mx84av7fayd4xfxr4jahsqv90lmjr5xi8kf"))

(define rust-hashbrown-0.17.1
  (crate-source "hashbrown" "0.17.1"
                "0jmqz7i4yl6cm7rbn0i2ffkfrmwi6xkmzkaldr2v8bcsx2v0jngd"))

(define rust-heapless-0.8.0
  (crate-source "heapless" "0.8.0"
                "1b9zpdjv4qkl2511s2c80fz16fx9in4m9qkhbaa8j73032v9xyqb"))

(define rust-home-0.5.12
  (crate-source "home" "0.5.12"
                "13bjyzgx6q9srnfvl43dvmhn93qc8mh5w7cylk2g13sj3i3pyqnc"))

(define rust-httparse-1.10.1
  (crate-source "httparse" "1.10.1"
                "11ycd554bw2dkgw0q61xsa7a4jn1wb1xbfacmf3dbwsikvkkvgvd"))

(define rust-icu-collections-2.2.0
  (crate-source "icu_collections" "2.2.0"
                "070r7xd0pynm0hnc1v2jzlbxka6wf50f81wybf9xg0y82v6x3119"))

(define rust-icu-locale-core-2.2.0
  (crate-source "icu_locale_core" "2.2.0"
                "0a9cmin5w1x3bg941dlmgszn33qgq428k7qiqn5did72ndi9n8cj"))

(define rust-icu-properties-2.2.0
  (crate-source "icu_properties" "2.2.0"
                "1pkh3s837808cbwxvfagwc28cvwrz2d9h5rl02jwrhm51ryvdqxy"))

(define rust-icu-properties-data-2.2.0
  (crate-source "icu_properties_data" "2.2.0"
                "052awny0qwkbcbpd5jg2cd7vl5ry26pq4hz1nfsgf10c3qhbnawf"))

(define rust-icu-provider-2.2.0
  (crate-source "icu_provider" "2.2.0"
                "08dl8pxbwr8zsz4c5vphqb7xw0hykkznwi4rw7bk6pwb3krlr70k"))

(define rust-im-15.1.0
  (crate-source "im" "15.1.0"
                "1sg0jy9y0l3lqjpjyclj6kspi027mx177dgrmacgjni8y0zx7b6h"))

(define rust-im-lists-0.12.2
  (crate-source "im-lists" "0.12.2"
                "141j9j30wssvy0jnrbhk5ikvvzzbkmhcy6hz3p615wrcv18lda7g"))

(define rust-im-rc-15.1.0
  (crate-source "im-rc" "15.1.0"
                "1zp5vdjj4b4lg8jnrz0wmdln2cdd9gn24a4psdvwd050bykma6dg"))

(define rust-imara-diff-0.2.0
  (crate-source "imara-diff" "0.2.0"
                "0p2wmak4pbqfa93fihply18kq8q0nxg6zl0dhampipv6yxid809g"))

(define rust-imbl-sized-chunks-0.1.3
  (crate-source "imbl-sized-chunks" "0.1.3"
                "0bf2abqdcpzw7ma2hirh6w0nxf8ga41bvzmjay6jz9hqaq042hlg"))

(define rust-is-docker-0.2.0
  (crate-source "is-docker" "0.2.0"
                "1cyibrv6817cqcpf391m327ss40xlbik8wxcv5h9pj9byhksx2wj"))

(define rust-is-wsl-0.4.0
  (crate-source "is-wsl" "0.4.0"
                "19bs5pq221d4bknnwiqqkqrnsx2in0fsk8fylxm1747iim4hjdhp"))

(define rust-jiff-tzdb-platform-0.1.3
  (crate-source "jiff-tzdb-platform" "0.1.3"
                "1s1ja692wyhbv7f60mc0x90h7kn1pv65xkqi2y4imarbmilmlnl7"))

(define rust-kstring-2.0.2
  (crate-source "kstring" "2.0.2"
                "1lfvqlqkg2x23nglznb7ah6fk3vv3y5i759h5l2151ami98gk2sm"))

(define rust-lasso-0.7.3
  (crate-source "lasso" "0.7.3"
                "1yz92fy2zv6wslfwwf3j7lw1wxja8d91rrcwgfzv751l1ajys53f"))

(define rust-libloading-0.7.4
  (crate-source "libloading" "0.7.4"
                "17wbccnjvhjd9ibh019xcd8kjvqws8lqgq86lqkpbgig7gyq0wxn"))

(define rust-litemap-0.8.2
  (crate-source "litemap" "0.8.2"
                "1w7628bc7wwcxc4n4s5kw0610xk06710nh2hn5kwwk2wa91z9nlj"))

(define rust-litrs-1.0.0
  (crate-source "litrs" "1.0.0"
                "14p0kzzkavnngvybl88nvfwv031cc2qx4vaxpfwsiifm8grdglqi"))

(define rust-lock-api-0.4.14
  (crate-source "lock_api" "0.4.14"
                "0rg9mhx7vdpajfxvdjmgmlyrn20ligzqvn8ifmaz7dc79gkrjhr2"))

(define rust-maybe-async-0.2.11
  (crate-source "maybe-async" "0.2.11"
                "036anp4dzz7sjgdq3zfwzf52ggblpbx1sivlvg2ssq5dhjip6s3l"))

(define rust-md-5-0.10.6
  (crate-source "md-5" "0.10.6"
                "1kvq5rnpm4fzwmyv5nmnxygdhhb2369888a06gdc9pxyrzh7x7nq"))

(define rust-minimad-0.13.1
  (crate-source "minimad" "0.13.1"
                "1lj5szpri8hjf38qrmg0i7vabp9b1rwakm5nly86a63d484dgid9"))

(define rust-munge-0.4.7
  (crate-source "munge" "0.4.7"
                "032sj47l2174dirkjkhi18x92wlgdqdld4b4l5n9bfly4lgl05sy"))

(define rust-munge-macro-0.4.7
  (crate-source "munge_macro" "0.4.7"
                "0cgrm4q8a6qm0802d08pacbv2mpcq4c47hrxc3avannlrdfg4s25"))

(define rust-nonempty-0.12.0
  (crate-source "nonempty" "0.12.0"
                "1dpc3xi8bd8dynkh42b0ysv8w4b5hvidmvcqdxrx0p1y6lkf0dwp"))

(define rust-nucleo-0.5.0
  (crate-source "nucleo" "0.5.0"
                "1m1rq0cp02hk31z7jsn2inqcpy9a1j8gfvxcqm32c74jji6ayqjj"))

(define rust-nucleo-matcher-0.3.1
  (crate-source "nucleo-matcher" "0.3.1"
                "11dc5kfin1n561qdcg0x9aflvw876a8vldmqjhs5l6ixfcwgacxz"))

(define rust-num-bigint-0.4.6
  (crate-source "num-bigint" "0.4.6"
                "1f903zd33i6hkjpsgwhqwi2wffnvkxbn6rv4mkgcjcqi7xr4zr55"))

(define rust-num-integer-0.1.46
  (crate-source "num-integer" "0.1.46"
                "13w5g54a9184cqlbsq80rnxw4jj4s0d8wv75jsq5r2lms8gncsbr"))

(define rust-num-rational-0.4.2
  (crate-source "num-rational" "0.4.2"
                "093qndy02817vpgcqjnj139im3jl7vkq4h68kykdqqh577d18ggq"))

(define rust-num-cpus-1.17.0
  (crate-source "num_cpus" "1.17.0"
                "0fxjazlng4z8cgbmsvbzv411wrg7x3hyxdq8nxixgzjswyylppwi"))

(define rust-oorandom-11.1.5
  (crate-source "oorandom" "11.1.5"
                "07mlf13z453fq01qff38big1lh83j8l6aaglf63ksqzzqxc0yyfn"))

(define rust-page-size-0.6.0
  (crate-source "page_size" "0.6.0"
                "1nj0rrwpvagagssljbm29ww1iyrrg15p1q4sk70r2cfi9qcv5m9h"))

(define rust-parking-lot-0.12.5
  (crate-source "parking_lot" "0.12.5"
                "06jsqh9aqmc94j2rlm8gpccilqm6bskbd67zf6ypfc0f4m9p91ck"))

(define rust-parking-lot-core-0.9.12
  (crate-source "parking_lot_core" "0.9.12"
                "1hb4rggy70fwa1w9nb0svbyflzdc69h047482v2z3sx2hmcnh896"))

(define rust-portable-atomic-1.13.1
  (crate-source "portable-atomic" "1.13.1"
                "0j8vlar3n5acyigq8q6f4wjx3k3s5yz0rlpqrv76j73gi5qr8fn3"))

(define rust-portable-atomic-util-0.2.7
  (crate-source "portable-atomic-util" "0.2.7"
                "0616j0fhy6y71hyxg3n86f6hng0fmsc269s3wp4gl8ww4p8hd8f2"))

(define rust-potential-utf-0.1.5
  (crate-source "potential_utf" "0.1.5"
                "0r0518fr32xbkgzqap509s3r60cr0iancsg9j1jgf37cyz7b20q1"))

(define rust-quickcheck-1.1.0
  (crate-source "quickcheck" "1.1.0"
                "02zpl1i6xkfr2kw09j3h2ig0z4n63xxx4z4a2sm6l3yv6prqkicm"))

(define rust-rand-0.8.6
  (crate-source "rand" "0.8.6"
                "12kd4rljn86m00rcaz4c1rcya4mb4gk5ig6i8xq00a8wjgxfr82w"))

(define rust-rand-core-0.10.1
  (crate-source "rand_core" "0.10.1"
                "0s9wiacxrr100icl7i41308gcj85nlcclrc5jx1jd6p10dhigf33"))

(define rust-rand-xoshiro-0.6.0
  (crate-source "rand_xoshiro" "0.6.0"
                "1ajsic84rzwz5qr0mzlay8vi17swqi684bqvwqyiim3flfrcv5vg"))

(define rust-rand-xoshiro-0.7.0
  (crate-source "rand_xoshiro" "0.7.0"
                "0h9dv9mn703zb2z5dys7vc4rzy3az8xg99fc5m8zbnh0axkg80zp"))

(define rust-redox-syscall-0.5.18
  (crate-source "redox_syscall" "0.5.18"
                "0b9n38zsxylql36vybw18if68yc9jczxmbyzdwyhb9sifmag4azd"))

(define rust-regex-cursor-0.1.5
  (crate-source "regex-cursor" "0.1.5"
                "07d64dfcg361mn7mxahxajj5hzl7dbp2m4yjhj1ax0prsa0wg5q4"))

(define rust-repr-offset-0.2.2
  (crate-source "repr_offset" "0.2.2"
                "1skj3cy77j7vwslnjjzgladq61z6jjvwlw89kp0zz7fjbdsp047v"))

(define rust-ropey-1.6.1
  (crate-source "ropey" "1.6.1"
                "1dckf3likfi1my2ilqwhq2ifsm9iq8cayg6ws7fpa6nd1d11whck"))

(define rust-ryu-1.0.23
  (crate-source "ryu" "1.0.23"
                "0zs70sg00l2fb9jwrf6cbkdyscjs53anrvai2hf7npyyfi5blx4p"))

(define rust-safe-arch-0.7.4
  (crate-source "safe_arch" "0.7.4"
                "08sk47n1kcm5w2di6bpgi2hsw8r2caz2230pwqvbdqfv5pl2vc4n"))

(define rust-scopeguard-1.2.0
  (crate-source "scopeguard" "1.2.0"
                "0jcz9sd47zlsgcnm1hdw0664krxwb5gczlif4qngj2aif8vky54l"))

(define rust-sha1-checked-0.10.0
  (crate-source "sha1-checked" "0.10.0"
                "08s4h1drgwxzfn1mk11rn0r9i0rbjra1m0l2c0fbngij1jn9kxc9"))

(define rust-shared-vector-0.4.5
  (crate-source "shared_vector" "0.4.5"
                "18kjcv1fbm7xf7gd0b89n52gzqm3q86i806pd4g2gkxgm7zaqfk7"))

(define rust-shell-words-1.1.1
  (crate-source "shell-words" "1.1.1"
                "0xzd5p53xl0ndnk63r0by52rhdrh6pd37szfxszkg73zb6ffcvyw"))

(define rust-shlex-2.0.1
  (crate-source "shlex" "2.0.1"
                "1fjsll1cd7d2bcpdij9kd6w62rpbc7qqzvydvs021vsmr1cxvypq"))

(define rust-signal-hook-0.3.18
  (crate-source "signal-hook" "0.3.18"
                "1qnnbq4g2vixfmlv28i1whkr0hikrf1bsc4xjy2aasj2yina30fq"))

(define rust-signal-hook-0.4.4
  (crate-source "signal-hook" "0.4.4"
                "0gdm8kmi1mcd30gkxcwagxiqiasq0fhdlvrfsnybv3chln6c585j"))

(define rust-signal-hook-mio-0.2.5
  (crate-source "signal-hook-mio" "0.2.5"
                "1k20rr76ngvmzr6kskkl7dv8iyb84cbydpjbjk3mpcj0lykijnmp"))

(define rust-signal-hook-tokio-0.4.0
  (crate-source "signal-hook-tokio" "0.4.0"
                "1w4c6wnjvjl3d7j00kawzc49g1xp12kx0a8g4w1012l9m0sy84z5"))

(define rust-sized-chunks-0.6.5
  (crate-source "sized-chunks" "0.6.5"
                "07ix5fsdnpf2xsb0k5rbiwlmsicm2237fcx7blirp9p7pljr5mhn"))

(define rust-slotmap-1.1.1
  (crate-source "slotmap" "1.1.1"
                "0f20xf53zaysx9ydzkwwqm6hsjyb8lj2j6amhg57iln3jcy8rmdx"))

(define rust-smallvec-1.15.2
  (crate-source "smallvec" "1.15.2"
                "143wzbqf6vgapdp2z4qpl0yvlqcn17s8cnk8m28rqly808zsdmlf"))

(define rust-smartstring-1.0.1
  (crate-source "smartstring" "1.0.1"
                "0agf4x0jz79r30aqibyfjm1h9hrjdh0harcqcvb2vapv7rijrdrz"))

(define rust-smawk-0.3.3
  (crate-source "smawk" "0.3.3"
                "006id1vx7vv7vdnmj0ss5dla34ggymlavv9b5wb4vfws947zpqp8"))

(define rust-sonic-simd-0.1.4
  (crate-source "sonic-simd" "0.1.4"
                "1m0pz10lmmd4mf2fjpc3kvm4gxliwv7s7iz3hy6ad19drm76d7pr"))

(define rust-stable-deref-trait-1.2.1
  (crate-source "stable_deref_trait" "1.2.1"
                "15h5h73ppqyhdhx6ywxfj88azmrpml9gl6zp3pwy2malqa6vxqkc"))

(define rust-steel-imbl-7.1.0
  (crate-source "steel-imbl" "7.1.0"
                "07fif1skvjihwfqi4j74bl8bjk3jqr0hfb19pqzgcx4iaswkipzr"))

(define rust-str-indices-0.4.4
  (crate-source "str_indices" "0.4.4"
                "1rj7xrvv5m97qiqwqk1sqxazyggrw7h8kbb6vc438s08akn8k26h"))

(define rust-strict-0.2.0
  (crate-source "strict" "0.2.0"
                "01j0h28xzg07kd1km5m0wz88asp6hwh45n8q8bdkjymqlpz4897l"))

(define rust-synstructure-0.13.2
  (crate-source "synstructure" "0.13.2"
                "1lh9lx3r3jb18f8sbj29am5hm9jymvbwh6jb1izsnnxgvgrp12kj"))

(define rust-termimad-0.31.3
  (crate-source "termimad" "0.31.3"
                "1dnbqanrhahx6vy94h74vvpqy7ri2cy0vdvnagr9g74kqk1dj0bk"))

(define rust-termina-0.3.3
  (crate-source "termina" "0.3.3"
                "0km0c8zdpprqin2i1r9vr9nv362i519pzbz0vv6sad7yxy4shj4h"))

(define rust-termini-1.0.0
  (crate-source "termini" "1.0.0"
                "0n8dvbwkp2k673xqwivb01iqg5ir91zgpwhwngpcb2yrgpc43m1a"))

(define rust-threadpool-1.8.1
  (crate-source "threadpool" "1.8.1"
                "1amgfyzvynbm8pacniivzq9r0fh3chhs7kijic81j76l6c5ycl6h"))

(define rust-tinystr-0.8.3
  (crate-source "tinystr" "0.8.3"
                "0vfr8x285w6zsqhna0a9jyhylwiafb2kc8pj2qaqaahw48236cn8"))

(define rust-tinytemplate-1.2.1
  (crate-source "tinytemplate" "1.2.1"
                "1g5n77cqkdh9hy75zdb01adxn45mkh9y40wdr7l68xpz35gnnkdy"))

(define rust-tinyvec-1.11.0
  (crate-source "tinyvec" "1.11.0"
                "1wvycrghzmaysnw34kzwnf0mfx6r75045s24r214wnnjadqfcq9y"))

(define rust-tinyvec-macros-0.1.1
  (crate-source "tinyvec_macros" "0.1.1"
                "081gag86208sc3y6sdkshgw3vysm5d34p431dzw0bshz66ncng0z"))

(define rust-tokio-macros-2.7.0
  (crate-source "tokio-macros" "2.7.0"
                "15m4f37mdafs0gg36sh0rskm1i768lb7zmp8bw67kaxr3avnqniq"))

(define rust-tree-house-0.4.0
  (crate-source "tree-house" "0.4.0"
                "1cfp46r6ysl34hscq9y7jw3kvnskmrix5km896r5l8425127cd1k"))

(define rust-tree-house-bindings-0.3.2
  (crate-source "tree-house-bindings" "0.3.2"
                "03zbbpfkh76p8a12zwg1mlmifz1z85pqz2srirhpi1dr1pnhwpbg"))

(define rust-tstr-0.2.4
  (crate-source "tstr" "0.2.4"
                "19yvgfipfrqjymvfi7cs6ipdc91f1dw2s2nxs1vf9ajby6a053kz"))

(define rust-tstr-proc-macros-0.2.2
  (crate-source "tstr_proc_macros" "0.2.2"
                "0yklq0k0s3c4y0k5f0qm13lw7nvz5z97x3yhmyw1if0cdc3250g7"))

(define rust-typed-arena-2.0.2
  (crate-source "typed-arena" "2.0.2"
                "0shj0jpmglhgw2f1i4b33ycdzwd1z205pbs1rd5wx7ks2qhaxxka"))

(define rust-typenum-1.20.1
  (crate-source "typenum" "1.20.1"
                "086s9ly0906kw5yw41249fba97w5zfxf03pyfwdkffvcprqfixdn"))

(define rust-typewit-1.15.2
  (crate-source "typewit" "1.15.2"
                "1xmmbcykcn6xrsrp8dd3bfdy6j70c4ccmf89cb0cp18p36ra0k11"))

(define rust-uluru-3.1.0
  (crate-source "uluru" "3.1.0"
                "1njp6vvy1mm8idnsp6ljyxx5znfsk3xkmk9cr2am0vkfwmlj92kw"))

(define rust-unicode-bom-2.0.3
  (crate-source "unicode-bom" "2.0.3"
                "05s2sqyjanqrbds3fxam35f92npp5ci2wz9zg7v690r0448mvv3y"))

(define rust-unicode-general-category-1.1.0
  (crate-source "unicode-general-category" "1.1.0"
                "0zv7q4fdnlawjxd75bpxfll33sf3db09xd13sv85pblkq7fkp68b"))

(define rust-unicode-segmentation-1.13.3
  (crate-source "unicode-segmentation" "1.13.3"
                "1a47zaq83p386r3baq4m018xd5q4q0grdg56i1x042dzn71x7xf6"))

(define rust-unicode-width-0.1.12
  (crate-source "unicode-width" "0.1.12"
                "1mk6mybsmi5py8hf8zy9vbgs4rw4gkdqdq3gzywd9kwf2prybxb8"))

(define rust-utf8-iter-1.0.4
  (crate-source "utf8_iter" "1.0.4"
                "1gmna9flnj8dbyd8ba17zigrp9c4c3zclngf5lnb5yvz1ri41hdn"))

(define rust-wasip2-1.0.4+wasi-0.2.12
  (crate-source "wasip2" "1.0.4+wasi-0.2.12"
                "11wl7lqwq4pbmlmzr6n7bwz0hzy1z6sxc4554bkmrr86w4vznzmn"))

(define rust-weak-table-0.3.2
  (crate-source "weak-table" "0.3.2"
                "0ja5zqr1bp5z8wv928y670frnxlj71v6x75g3sg6d6iyaallsgrj"))

(define rust-wide-0.7.33
  (crate-source "wide" "0.7.33"
                "00yd2sg83xvfrjjlwndyk49fjx8jlmlrz8byigndig32rf7dmr8c"))

(define rust-wit-bindgen-0.57.1
  (crate-source "wit-bindgen" "0.57.1"
                "0vjk2jb593ri9k1aq4iqs2si9mrw5q46wxnn78im7hm7hx799gqy"))

(define rust-writeable-0.6.3
  (crate-source "writeable" "0.6.3"
                "1i54d13h9bpap2hf13xcry1s4lxh7ap3923g8f3c0grd7c9fbyhz"))

(define rust-xdg-3.0.0
  (crate-source "xdg" "3.0.0"
                "1dc5jpkkylp7z54c4xwxzwxx1jb5cklwfjs5493k9y9d7wik7d1g"))

(define rust-yoke-0.8.3
  (crate-source "yoke" "0.8.3"
                "1xgyj6c2lxj2bp891ynmhws87c6z7yyv2li1v0ss9di40hxf57vh"))

(define rust-yoke-derive-0.8.2
  (crate-source "yoke-derive" "0.8.2"
                "13l5y5sz4lqm7rmyakjbh6vwgikxiql51xfff9hq2j485hk4r16y"))

(define rust-zerofrom-0.1.8
  (crate-source "zerofrom" "0.1.8"
                "0wjjdj7gdmd0iq91gzkxl7dlv0nhkk80l4bmdpzh3a1yh48mmh0f"))

(define rust-zerofrom-derive-0.1.7
  (crate-source "zerofrom-derive" "0.1.7"
                "18c4wsnznhdxx6m80piil1lbyszdiwsshgjrybqcm4b6qic22lqi"))

(define rust-zerotrie-0.2.4
  (crate-source "zerotrie" "0.2.4"
                "1gr0pkcn3qsr6in6iixqyp0vbzwf2j1jzyvh7yl2yydh3p9m548g"))

(define rust-zerovec-0.11.6
  (crate-source "zerovec" "0.11.6"
                "0fdjsy6b31q9i0d73sl7xjd12xadbwi45lkpfgqnmasrqg5i3ych"))

(define rust-zerovec-derive-0.11.3
  (crate-source "zerovec-derive" "0.11.3"
                "0m85qj92mmfvhjra6ziqky5b1p4kcmp5069k7kfadp5hr8jw8pb2"))

(define rust-bitflags-2.13.2
  (crate-source "bitflags" "2.13.2"
                "01hbgjwvid66850fzi76mvn5f2bqycx6sf165ng1kfjqq9bl1v9x"))

(define rust-bytemuck-1.25.2
  (crate-source "bytemuck" "1.25.2"
                "15rp2m7j7kq22s76cbjwmrkd5r8lvacnm0mnrj013cnzka22x0wm"))

(define rust-byteorder-lite-0.1.0
  (crate-source "byteorder-lite" "0.1.0"
                "15alafmz4b9az56z6x7glcbcb6a8bfgyd109qc3bvx07zx4fj7wg"))

(define rust-cfg-if-1.0.5
  (crate-source "cfg-if" "1.0.5"
                "0026j56901nzjraap3da0a8njw42j66zcxnn6s2s9aa5bcblhxjf"))

(define rust-flate2-1.1.10
  (crate-source "flate2" "1.1.10"
                "1jvd2cl8j5hyf8imi62y1x7gwzz1hajirni0801yxhds1qp4wqvf"))

(define rust-image-webp-0.2.4
  (crate-source "image-webp" "0.2.4"
                "1hz814csyi9283vinzlkix6qpnd6hs3fkw7xl6z2zgm4w7rrypjj"))

(define rust-miniz-oxide-0.9.1
  (crate-source "miniz_oxide" "0.9.1"
                "0k2bgjzk2sbsynpsv4wizwxbqp6vs7g08y5anbkrh3l6a15bqgxn"))

(define rust-quick-error-2.0.1
  (crate-source "quick-error" "2.0.1"
                "18z6r2rcjvvf8cn92xjhm2qc3jpd1ljvcbf12zv0k9p565gmb4x9"))

(define rust-indexmap-2.14.2
  (crate-source "indexmap" "2.14.2"
                "0mf86hbjkkcd82cpq683bblbs0zwa8ndla96ci8p1ji6bl7ijknc"))

(define rust-memchr-2.8.3
  (crate-source "memchr" "2.8.3"
                "161xa63ipfanf8v3nb82xd5hqgydv55nzw59wyngqbz6alfaz2yg"))

(define rust-proc-macro2-1.0.107
  (crate-source "proc-macro2" "1.0.107"
                "1nb6ly8kp65f724kj73ippc7lvydss24sm2vagk6qpklpg4pwplq"))

(define rust-quote-1.0.47
  (crate-source "quote" "1.0.47"
                "00ch0yyzvv6s671ik0kcsbw8nigdaj2g3fr61kcahwx48aqlvgqz"))

(define rust-serde-1.0.229
  (crate-source "serde" "1.0.229"
                "1fp04fq4a79bpm61xz1zy0pbz4kpc7d771zii1k3inmszq55jj21"))

(define rust-serde-core-1.0.229
  (crate-source "serde_core" "1.0.229"
                "0j1ajiha76h3nmd976il9li6975k121xa7jb39ws8n0yqp4s5p37"))

(define rust-serde-derive-1.0.229
  (crate-source "serde_derive" "1.0.229"
                "0j4k63i7h1bikxwz2c89ig0hrwbnl9mz1czn85xx99x5cc9dg9g7"))

(define rust-serde-json-1.0.151
  (crate-source "serde_json" "1.0.151"
                "051zww7lvpw147vvwss1ng6w587qyrkzg75fvj08q2dfrmgbahf8"))

(define rust-winnow-1.0.4
  (crate-source "winnow" "1.0.4"
                "10fzxipa7lx16172p3aca9j60hzbqgjki2f95kqksd5qywcp7f93"))

(define rust-zmij-1.0.23
  (crate-source "zmij" "1.0.23"
                "06zwri21nnrl34rwinmvbciap8yk1mrl8qfg9pff7lgspc56sri9"))

(define rust-android-system-properties-0.1.6
  (crate-source "android_system_properties" "0.1.6"
                "1g3z4ga15a9022vbgi31qqyb7pgk23saq7xfarn6yslpr54ic8mf"))

(define rust-anyhow-1.0.104
  (crate-source "anyhow" "1.0.104"
                "0w34jjcm02p5g9kvsjr1dvpw0zs2fi7igi6nr414fkm5gz85w2ik"))

(define rust-async-recursion-1.2.0
  (crate-source "async-recursion" "1.2.0"
                "0lg4v61ax9wnfb5b5m11895qddcmq5a6h57cihf6n9mdp89br2jg"))

(define rust-async-trait-0.1.92
  (crate-source "async-trait" "0.1.92"
                "0rqn5iga1hlv2lm8xzav1zhar46jb4dvx89i6kfv93kb53maxxl2"))

(define rust-base64-0.23.1
  (crate-source "base64" "0.23.1"
                "19cdw4vh3d8qndbxjmbf6ddvmpicyddg704b4fjxjlchz7ncs1xc"))

(define rust-blocking-1.7.0
  (crate-source "blocking" "1.7.0"
                "1ykd0gj18r4v4b8r692hds5dsg2w6y9fq4nlxs2l7fbcvwll63m7"))

(define rust-cfg-aliases-0.1.1
  (crate-source "cfg_aliases" "0.1.1"
                "17p821nc6jm830vzl2lmwz60g3a30hcm33nk6l257i1rjdqw85px"))

(define rust-crossbeam-utils-0.8.23
  (crate-source "crossbeam-utils" "0.8.23"
                "1ilan2nw7fvka8hki80fr57a5dgd4mvcsvwq60437j6yvlwyw7m3"))

(define rust-event-listener-5.4.2
  (crate-source "event-listener" "5.4.2"
                "1lk9sv7r07l58jk263s18896l55mx9jv0g1rm4hj2mpi3paas8ss"))

(define rust-fastrand-2.5.0
  (crate-source "fastrand" "2.5.0"
                "08q2r30y62winysimnlpbvw9kiwn0rmdlidqlmzd6z90mv764z6s"))

(define rust-filedescriptor-0.8.3
  (crate-source "filedescriptor" "0.8.3"
                "0bb8qqa9h9sj2mzf09yqxn260qkcqvmhmyrmdjvyxcn94knmh1z4"))

(define rust-find-msvc-tools-0.1.14
  (crate-source "find-msvc-tools" "0.1.14"
                "112ljldlv150fpl8xr2jl5czg51k3kdfn6cy5fqdsvkl14sgpp5f"))

(define rust-futures-core-0.3.34
  (crate-source "futures-core" "0.3.34"
                "0pjgv4fx0np6hrs5sz5a2phabwv0z70yr51v03injbi44bjrkmlj"))

(define rust-futures-io-0.3.34
  (crate-source "futures-io" "0.3.34"
                "1v9z6wj92ra18kpv0xig21hgpzrvcwmcr8fszyzh64yyay0zmh2k"))

(define rust-futures-task-0.3.34
  (crate-source "futures-task" "0.3.34"
                "1zfilqs8nwlfqz4prk7ihvpp5avvzins87ibzlxzq5fhs7ipshfd"))

(define rust-futures-util-0.3.34
  (crate-source "futures-util" "0.3.34"
                "1g3r9ghzq7c2fh34lis43i72xavk9p84npgfwgb5vfpqcwjajl0d"))

(define rust-hermit-abi-0.5.3
  (crate-source "hermit-abi" "0.5.3"
                "115jzi6ixx2nhkzbr2ijj36634agz32n6ilz2rg7vk5s1vb94xg1"))

(define rust-js-sys-0.3.106
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "js-sys" "0.3.106"
                "1icwmpjw54lb7vg5926k5y4y5jbiih0zxhwgjwnzn475v90xk0vq"))

(define rust-lazy-static-1.5.1
  (crate-source "lazy_static" "1.5.1"
                "1yqaqmp510xw2ldpw88mx9b5s5qj8flb4rw0wd9ks1zpk9j0z1r0"))

(define rust-libc-0.2.190
  (crate-source "libc" "0.2.190"
                "0y5yap4bfp7rfsldcbk9pb5alcgygca5xn1n2pmh181zdpf3spff"))

(define rust-log-0.4.34
  (crate-source "log" "0.4.34"
                "1ihkzn0m33ab79fcl4mkb04n5iwqzbxzyw7l7hazqkffaqzbvy7r"))

(define rust-nix-0.28.0
  (crate-source "nix" "0.28.0"
                "1r0rylax4ycx3iqakwjvaa178jrrwiiwghcw95ndzy72zk25c8db"))

(define rust-portable-pty-0.9.0
  (crate-source "portable-pty" "0.9.0"
                "07k710gj2ixgp4r1lcfxvl2qfyvkjr52vb0zyna2sxfjnfi9d9dl"))

(define rust-ring-0.17.14
  (crate-source "ring" "0.17.14"
                "1dw32gv19ccq4hsx3ribhpdzri1vnrlcfqb2vj41xn4l49n9ws54"))

(define rust-rustix-1.1.5
  (crate-source "rustix" "1.1.5"
                "17b2srw7rcqmrs1shj89g8i3r1447lihv7qrbxvp11j1psxgl7l9"))

(define rust-rustls-pki-types-1.15.1
  (crate-source "rustls-pki-types" "1.15.1"
                "15hakk4pcvr5278cazgw9qf2r7gdg09rg5pivbyd3dbyih12aj9g"))

(define rust-rustversion-1.0.23
  (crate-source "rustversion" "1.0.23"
                "07z2a843fs80fawwflj9jwn49k9b0bd0dhhbvy0ar69vaxd72m6g"))

(define rust-serde-repr-0.1.21
  (crate-source "serde_repr" "0.1.21"
                "01l987ghc17h1y9cf9xbzmcs77575mbrjf4ca2h70g15vqlicfwd"))

(define rust-shared-library-0.1.9
  (crate-source "shared_library" "0.1.9"
                "04fs37kdak051hm524a360978g58ayrcarjsbf54vqps5c7px7js"))

(define rust-subtle-2.6.1
  (crate-source "subtle" "2.6.1"
                "14ijxaymghbl1p0wql9cib5zlwiina7kall6w7g89csprkgbvhhk"))

(define rust-syn-2.0.119
  (crate-source "syn" "2.0.119"
                "15vjy620l91a3q4n4f4gzhnflmdr6pnm38v2m6cpk86i8av32a47"))

(define rust-tokio-macros-2.7.2
  (crate-source "tokio-macros" "2.7.2"
                "03kvy2r5gr4zccm4vdx8vvv3q69kbjc1b006rs11aibz74m3lxvq"))

(define rust-untrusted-0.9.0
  (crate-source "untrusted" "0.9.0"
                "1ha7ib98vkc538x0z60gfn0fc5whqdd85mb87dvisdcaifi6vjwf"))

(define rust-utf8-zero-0.8.1
  (crate-source "utf8-zero" "0.8.1"
                "0vjsmwd1k2wwlsn1phi7mrcjxn4bv8fzk24caxyaw2slr51s1h5q"))

(define rust-wasm-bindgen-0.2.129
  (crate-source "wasm-bindgen" "0.2.129"
                "02flhqld01jqb6vbfyx1gb8s78g1pnq2164daxad93y6mhrlzdcv"))

(define rust-wasm-bindgen-macro-0.2.129
  (crate-source "wasm-bindgen-macro" "0.2.129"
                "0dc5xq09sy1v9ns1fhb0cnyqz5p1wcjjvkdmxskj9qhnbg1x0a9f"))

(define rust-wasm-bindgen-macro-support-0.2.129
  (crate-source "wasm-bindgen-macro-support" "0.2.129"
                "1dx6w90f14avmhri7ss9lyz03060g6475r4axy3bm7biqf5ill3g"))

(define rust-wasm-bindgen-shared-0.2.129
  (crate-source "wasm-bindgen-shared" "0.2.129"
                "1ilmp5d3sl8lrq9djhcs90gk66yvk8mgwk4sfrvpvkd75b2wkw13"))

(define rust-winreg-0.10.1
  (crate-source "winreg" "0.10.1"
                "17c6h02z88ijjba02bnxi5k94q5cz490nf3njh9yypf8fbig9l40"))

(define rust-zbus-5.19.0
  (crate-source "zbus" "5.19.0"
                "01sram5sgwsg3x8mghx77cjbsfa2c10mar7fnzj23d2w0xybxd2x"))

(define rust-zbus-macros-5.19.0
  (crate-source "zbus_macros" "5.19.0"
                "0h4gr26kyhdyn503rgg8h44sjxm8d6n8qbzpd0cdzrmd15fn7419"))

(define rust-zbus-names-4.3.4
  (crate-source "zbus_names" "4.3.4"
                "0kk250s3x1fxpz9fvhdr64ydbacpn8ah23hy021yhlzzlfs8igyq"))

(define rust-zcheapstr-1.1.0
  (crate-source "zcheapstr" "1.1.0"
                "0wwlv70bi2rydvvzfq249q6i51mjx85c4m2wxcx1hra5c18yrbyi"))

(define rust-zvariant-5.15.0
  (crate-source "zvariant" "5.15.0"
                "0iwihslxshfhalihp6kv7xz7nbv1p3b9sl97hi2izpbcrhklrly1"))

(define rust-zvariant-derive-5.15.0
  (crate-source "zvariant_derive" "5.15.0"
                "15y4z1rkcpvrz7dv7j2rfv8wiq6i8nzifj9pgw6dnlj3kgk5ahc6"))

(define rust-zvariant-utils-4.2.0
  (crate-source "zvariant_utils" "4.2.0"
                "18q80094ci64myzvcp0g2l3c6mnx7b3hsii8lfabc853c51jkl5s"))

(define rust-pkg-config-0.3.34
  (crate-source "pkg-config" "0.3.34"
                "0j05h08nzg0q8rf6lzw7nry0b7kn7x97vc9n4hwrl52fqzxn9d7n"))

(define rust-quick-xml-0.41.0
  (crate-source "quick-xml" "0.41.0"
                "1h9y8zry34r3mxfd5vqfj50vvvzvri4kzbx5d657jkqjalg4aq76"))

(define rust-wayland-backend-0.3.17
  (crate-source "wayland-backend" "0.3.17"
                "0y50cw56f09cdcsinbbl94naz91xf7iqaj87s4f7py6zmm71pa9q"))

(define rust-wayland-client-0.31.15
  (crate-source "wayland-client" "0.31.15"
                "0ww0d0r6rn2h0sn8ma1f7zvxj40l6930p07j044nvmqshq7nmhz3"))

(define rust-wayland-protocols-0.32.13
  (crate-source "wayland-protocols" "0.32.13"
                "1dn4injzx1lnmacnhl3q60m743lvshxmmy0aabb2xaixvq9wil13"))

(define rust-cc-1.10.0
  (crate-source "cc" "1.10.0"
                "185yfn6np0m5x7hz1q7qf595sqzbbs2vc9dshxhssh1ydvx5bq46"))

(define rust-embedded-io-0.7.1
  (crate-source "embedded-io" "0.7.1"
                "1ivwy30m48mkw6si51wwj7zv6ad1h55p9np1cxz5rdvn8xqsmccy"))

(define rust-find-msvc-tools-0.1.15
  (crate-source "find-msvc-tools" "0.1.15"
                "0j5sh4lb7g8xh6kd67s0vz037ah5hlp9f2rbgbg9f41rqmf92rhw"))

(define rust-goblin-0.10.7
  (crate-source "goblin" "0.10.7"
                "1j542pyn5whjaxlqb6lb3b0sxi67fr5573n1rracm33ilwb2cn0p"))

(define rust-heapless-0.9.3
  (crate-source "heapless" "0.9.3"
                "192s7fnk1mqacc16qr74bc86lqkfqwa5gp6q9s5va5cl7zc4pfi5"))

(define rust-block-buffer-0.12.1
  (crate-source "block-buffer" "0.12.1"
                "1ak0cvmxz3yifqmzv6aba9606brsz7d5g3piv5xdcvjsx7dwgxnj"))

(define rust-block-padding-0.4.2
  (crate-source "block-padding" "0.4.2"
                "12q66364a5j80iqsi9jg8c447xp7inavmd1qlkw96kpg4b81s3vi"))

(define rust-cbc-0.2.1
  (crate-source "cbc" "0.2.1"
                "15l8zvdhfazl994ijjww6b8z0p4a7jrqhb44xc5ixlc8bzpcjbff"))

(define rust-cesu8-1.1.0
  (crate-source "cesu8" "1.1.0"
                "0g6q58wa7khxrxcxgnqyi9s1z2cjywwwd3hzr5c55wskhx6s0hvd"))

(define rust-cipher-0.5.2
  (crate-source "cipher" "0.5.2"
                "0v7sic43nmz4rgql62wmxq0z63s80gnmd0w5q1vlhw6djcn2mkz8"))

(define rust-clap-builder-4.6.7
  (crate-source "clap_builder" "4.6.7"
                "0kbhai5rv1vj9r4np52g2b9fmhvy3y82digs9v40c57bgbxrf1zc"))

(define rust-cmov-0.5.4
  (crate-source "cmov" "0.5.4"
                "0yh22sqdvcdrfbhvnja4kaq5dyklpb4s70w5r6rplfdw4jna17hc"))

(define rust-colored-3.1.1
  (crate-source "colored" "3.1.1"
                "0d5cpbgvyvmmky199s885s6385ykd75q6qg3d2kcxjxq563ldygs"))

(define rust-core-foundation-0.10.1
  (crate-source "core-foundation" "0.10.1"
                "1xjns6dqf36rni2x9f47b65grxwdm20kwdg9lhmzdrrkwadcv9mj"))

(define rust-cpubits-0.1.1
  (crate-source "cpubits" "0.1.1"
                "1bh6rvanxm00myf1rmnh44hq2jdxn69971c92s4klz0k76f5zf0m"))

(define rust-cpufeatures-0.3.0
  (crate-source "cpufeatures" "0.3.0"
                "00fjhygsqmh4kbxxlb99mcsbspxcai6hjydv4c46pwb67wwl2alb"))

(define rust-crossbeam-channel-0.5.17
  (crate-source "crossbeam-channel" "0.5.17"
                "1wcy7y77hw7z5m140114iqxb90gsq062djd9zpkndisvgcrcrc4q"))

(define rust-crypto-common-0.2.2
  (crate-source "crypto-common" "0.2.2"
                "0lql5wjlrjkd3r0w32rwbgqfmgg84ms3h65ldnlckmkc3nb4qvnf"))

(define rust-darling-0.24.1
  (crate-source "darling" "0.24.1"
                "1v625grpyqddgaslgc0kzha41vzqy91yyg80ra9vjc363f8ga5zd"))

(define rust-darling-core-0.24.1
  (crate-source "darling_core" "0.24.1"
                "1zyxlb9ypzb3pzm0l8jy09x2kvd7x7qd50b1z0caxal5fk7y4dv8"))

(define rust-darling-macro-0.24.1
  (crate-source "darling_macro" "0.24.1"
                "1197l1qqsxssys3nnz58x36nv5kzpbjipsxv6dw2yazh7rf17ira"))

(define rust-digest-0.11.3
  (crate-source "digest" "0.11.3"
                "1hnmhd4rkybr11292w42pz9ppzx1h49glrhqg107k4s1b2xnvpgi"))

(define rust-euclid-0.22.14
  (crate-source "euclid" "0.22.14"
                "01ksjl4vb8ms89laswnjpld3z4n6c1s7qlqq0djx3imiwdjm787i"))

(define rust-fallible-iterator-0.3.0
  (crate-source "fallible-iterator" "0.3.0"
                "0ja6l56yka5vn4y4pk6hn88z0bpny7a8k1919aqjzp0j1yhy9k1a"))

(define rust-fallible-streaming-iterator-0.1.9
  (crate-source "fallible-streaming-iterator" "0.1.9"
                "0nj6j26p71bjy8h42x6jahx1hn0ng6mc2miwpgwnp8vnwqf4jq3k"))

(define rust-futures-sink-0.3.32
  (crate-source "futures-sink" "0.3.32"
                "14q8ml7hn5a6gyy9ri236j28kh0svqmrk4gcg0wh26rkazhm95y3"))

(define rust-hmac-0.13.0
  (crate-source "hmac" "0.13.0"
                "0gw6avmix6ah63lf70dapxhml4dlcakl9f2lnm6b0hdf6abvq0v3"))

(define rust-httpdate-1.0.3
  (crate-source "httpdate" "1.0.3"
                "1aa9rd2sac0zhjqh24c9xvir96g188zldkx0hr6dnnlx5904cfyz"))

(define rust-hyper-util-0.1.20
  (crate-source "hyper-util" "0.1.20"
                "186zdc58hmm663csmjvrzgkr6jdh93sfmi3q2pxi57gcaqjpqm4n"))

(define rust-icu-normalizer-2.2.0
  (crate-source "icu_normalizer" "2.2.0"
                "1d7krxr0xpc4x9635k1100a24nh0nrc59n65j6yk6gbfkplmwvn5"))

(define rust-icu-normalizer-data-2.2.0
  (crate-source "icu_normalizer_data" "2.2.0"
                "0f5d5d5fhhr9937m2z6z38fzh6agf14z24kwlr6lyczafypf0fys"))

(define rust-ident-case-1.0.1
  (crate-source "ident_case" "1.0.1"
                "0fac21q6pwns8gh1hz3nbq15j8fi441ncl6w4vlnd1cmc55kiq5r"))

(define rust-idna-1.1.0
  (crate-source "idna" "1.1.0"
                "1pp4n7hppm480zcx411dsv9wfibai00wbpgnjj4qj0xa7kr7a21v"))

(define rust-idna-adapter-1.2.2
  (crate-source "idna_adapter" "1.2.2"
                "0557p76l8hj35r9zn1yv7c6x1c0qbrsffmg80n0yy8361ly3fs6b"))

(define rust-inout-0.2.2
  (crate-source "inout" "0.2.2"
                "1iq39s01d3y56j2r6hf75yqhpa7s2ifwr316yzyi0879a9jcwl22"))

(define rust-itertools-0.14.0
  (crate-source "itertools" "0.14.0"
                "118j6l1vs2mx65dqhwyssbrxpawa90886m3mzafdvyip41w2q69b"))

(define rust-jni-0.21.1
  (crate-source "jni" "0.21.1"
                "15wczfkr2r45slsljby12ymf2hij8wi5b104ghck9byjnwmsm1qs"))

(define rust-keyboard-types-0.8.3
  (crate-source "keyboard-types" "0.8.3"
                "13dj6jsk4rr4kqghlxyr3ql7ajfrg65awc1h4c21mris80xqbghg"))

(define rust-libdbus-sys-0.2.7
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libdbus-sys" "0.2.7"
                "0hzhq0dz6lfzmhsym9m95cfhjzrwq74qdg85xkpg2012sj4lg31j"))

(define rust-libsqlite3-sys-0.39.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libsqlite3-sys" "0.39.1"
                "1cx2z7q7rqacffszy2qsv0vlcxmwdkwhcg23gg80a9xrhwdz198l"))

(define rust-mio-1.2.0
  (crate-source "mio" "1.2.0"
                "1hanrh4fwsfkdqdaqfidz48zz1wdix23zwn3r2x78am0garfbdsh"))

(define rust-new-debug-unreachable-1.0.6
  (crate-source "new_debug_unreachable" "1.0.6"
                "11phpf1mjxq6khk91yzcbd3ympm78m3ivl7xg6lg2c0lf66fy3k5"))

(define rust-nix-0.31.3
  (crate-source "nix" "0.31.3"
                "0gbwnjfny9rq9hl5bz4ry520n9rnfknna4bg88n66f7zx3yx486g"))

(define rust-num-conv-0.2.2
  (crate-source "num-conv" "0.2.2"
                "0hg4f9bwmy7cwpxdkm165dmkfc8jhkkayci234jsmi5ssb33j5sj"))

(define rust-num-derive-0.4.2
  (crate-source "num-derive" "0.4.2"
                "00p2am9ma8jgd2v6xpsz621wc7wbn1yqi71g15gc3h67m7qmafgd"))

(define rust-num-threads-0.1.7
  (crate-source "num_threads" "0.1.7"
                "1ngajbmhrgyhzrlc4d5ga9ych1vrfcvfsiqz6zv0h2dpr2wrhwsw"))

(define rust-objc2-0.6.5
  (crate-source "objc2" "0.6.5"
                "1y41g7xhc3idzymsgr5vh414xzl43jp5cs39ayaaxpv78yyrp108"))

(define rust-objc2-app-kit-0.3.2
  (crate-source "objc2-app-kit" "0.3.2"
                "132ijwni8lsi8phq7wnmialkxp46zx998fns3zq5np0ya1mr77nl"))

(define rust-objc2-cloud-kit-0.3.2
  (crate-source "objc2-cloud-kit" "0.3.2"
                "0714xrydi9wvh25s2110sjfpx9mv4xs9p4ys71q8fhxvh3c79bbk"))

(define rust-objc2-core-data-0.3.2
  (crate-source "objc2-core-data" "0.3.2"
                "1ylqsa6hpma7k4090pkil8b7c0i8dcxnh46zwhnfidgv7rjjlh0b"))

(define rust-objc2-core-graphics-0.3.2
  (crate-source "objc2-core-graphics" "0.3.2"
                "01x8413pxq0m5rwidlaczni8v5cz9dc3xqzq8l9zlpl9cv8cj8p0"))

(define rust-objc2-core-image-0.3.2
  (crate-source "objc2-core-image" "0.3.2"
                "01phi7cx2k32a8x45qr0y1623l2b8gg764c6isgj15rbinrn7mg5"))

(define rust-objc2-core-text-0.3.2
  (crate-source "objc2-core-text" "0.3.2"
                "0bfrzqxhgh4y1imk1bb9g0v28g0frigls6hnc942npfj93xhvphc"))

(define rust-objc2-core-video-0.3.2
  (crate-source "objc2-core-video" "0.3.2"
                "19j1a7f863gh30nq03w70x1js3f3vdg3wp4azllky8vkvzqwl9fl"))

(define rust-objc2-io-surface-0.3.2
  (crate-source "objc2-io-surface" "0.3.2"
                "07fqx4fmwydf2arrc4xs4awv7zyzzxh60fyqdfmrpm9n148qh1qq"))

(define rust-objc2-metal-0.3.2
  (crate-source "objc2-metal" "0.3.2"
                "1527q158b8kagmdzlmvg782s5m7h15j62x1d2ps0ml0hd9vmy4m0"))

(define rust-objc2-quartz-core-0.3.2
  (crate-source "objc2-quartz-core" "0.3.2"
                "07vzaf6y1lk7zygkgvpp23mm19ipdm9yq8af22gvywdkaa23bhcn"))

(define rust-objc2-ui-kit-0.3.2
  (crate-source "objc2-ui-kit" "0.3.2"
                "08mbgqg8pffclyxpz2lr8r1fv8wn2i4m1k6bk1s5fvy06f766zfq"))

(define rust-objc2-web-kit-0.3.2
  (crate-source "objc2-web-kit" "0.3.2"
                "0zqyflb4r2igpg5s48fmjbcajikvdbwpm7fzf3s3qhqck2msmrdj"))

(define rust-pbkdf2-0.13.0
  (crate-source "pbkdf2" "0.13.0"
                "0a867f3jikfwjfni9fhmrjhdb7qcjzjd917lk96m5gy5p3784b8i"))

(define rust-phf-0.11.3
  (crate-source "phf" "0.11.3"
                "0y6hxp1d48rx2434wgi5g8j1pr8s5jja29ha2b65435fh057imhz"))

(define rust-phf-codegen-0.11.3
  (crate-source "phf_codegen" "0.11.3"
                "0si1n6zr93kzjs3wah04ikw8z6npsr39jw4dam8yi9czg2609y5f"))

(define rust-phf-codegen-0.13.1
  (crate-source "phf_codegen" "0.13.1"
                "1qfnsl2hiny0yg4lwn888xla5iwccszgxnx8dhbwl6s2h2fpzaj9"))

(define rust-phf-generator-0.11.3
  (crate-source "phf_generator" "0.11.3"
                "0gc4np7s91ynrgw73s2i7iakhb4lzdv1gcyx7yhlc0n214a2701w"))

(define rust-phf-shared-0.11.3
  (crate-source "phf_shared" "0.11.3"
                "1rallyvh28jqd9i916gk5gk2igdmzlgvv5q0l3xbf3m6y8pbrsk7"))

(define rust-ref-cast-1.0.27
  (crate-source "ref-cast" "1.0.27"
                "1hv5sf0j7b65gz2g57c3wp0fzr5r3807dywf6fap455lwjs0yi3y"))

(define rust-ref-cast-impl-1.0.27
  (crate-source "ref-cast-impl" "1.0.27"
                "0fnzgkvddgl9xs3884x5ypi9rd0dgc1p5vd1k4b74lw49ybdiv4j"))

(define rust-rusqlite-0.41.1
  (crate-source "rusqlite" "0.41.1"
                "1555j4yrk3zc9dm68036i4c8vd0qpq2xz1k51895w4q66mpvm6ys"))

(define rust-rustix-1.1.6
  (crate-source "rustix" "1.1.6"
                "1ajqv2zxmfms30hhvp5bdzpixn5xqnz7s871vpa56h99wm16grz5"))

(define rust-rustls-0.23.46
  (crate-source "rustls" "0.23.46"
                "1pwg7i8drr70374amj96952cils9mpwyijd5rx1mqdp9q3c3pqa8"))

(define rust-rustls-webpki-0.103.16
  (crate-source "rustls-webpki" "0.103.16"
                "10djm2f00xzi5qlbcfqjhhn2smk2h9aw8b4l74qncz4xsfvb2hs4"))

(define rust-serde-json-1.0.154
  (crate-source "serde_json" "1.0.154"
                "1mjby21g8fxhrsfp73yz8wg6n2f4h23ah0nczds409l53f5wrsg7"))

(define rust-serde-urlencoded-0.7.1
  (crate-source "serde_urlencoded" "0.7.1"
                "1zgklbdaysj3230xivihs30qi5vkhigg323a9m62k8jwf4a1qjfk"))

(define rust-sha1-0.11.0
  (crate-source "sha1" "0.11.0"
                "05025pf8d8zr2qq5xyh5m3wqls1fn7813gz1mfs7551mk724rk5a"))

(define rust-sha2-0.11.1
  (crate-source "sha2" "0.11.1"
                "06ddr559jvwx17d7847l6i1g4hrlwy39j0yimjwwfskxxfdhdms7"))

(define rust-sync-wrapper-1.0.2
  (crate-source "sync_wrapper" "1.0.2"
                "0qvjyasd6w18mjg5xlaq5jgy84jsjfsvmnn12c13gypxbv75dwhb"))

(define rust-target-lexicon-0.12.16
  (crate-source "target-lexicon" "0.12.16"
                "1cg3bnx1gdkdr5hac1hzxy64fhw4g7dqkd0n3dxy5lfngpr1mi31"))

(define rust-thiserror-2.0.21
  (crate-source "thiserror" "2.0.21"
                "17hq1lh5dyr3bkc7zzjrbrp4qgkvhc48kgq1n5fdxkindaw2rr89"))

(define rust-thiserror-impl-2.0.21
  (crate-source "thiserror-impl" "2.0.21"
                "0945n8agp7kg6n6b35yyjb4g5xv2q22vrw15h6jj1nw76a99flgy"))

(define rust-tokio-1.54.1
  (crate-source "tokio" "1.54.1"
                "18wn0c3yvy6ld8yis0fw6rqkc4rwnmv5mav4fan6zljqa8jx6bxm"))

(define rust-tower-0.5.3
  (crate-source "tower" "0.5.3"
                "1m5i3a2z1sgs8nnz1hgfq2nr4clpdmizlp1d9qsg358ma5iyzrgb"))

(define rust-tower-layer-0.3.3
  (crate-source "tower-layer" "0.3.3"
                "03kq92fdzxin51w8iqix06dcfgydyvx7yr6izjq0p626v9n2l70j"))

(define rust-tower-service-0.3.3
  (crate-source "tower-service" "0.3.3"
                "1hzfkvkci33ra94xjx64vv3pp0sq346w06fpkcdwjcid7zhvdycd"))

(define rust-try-lock-0.2.5
  (crate-source "try-lock" "0.2.5"
                "0jqijrrvm1pyq34zn1jmy2vihd4jcrjlvsh4alkjahhssjnsn8g4"))

(define rust-ucd-trie-0.1.7
  (crate-source "ucd-trie" "0.1.7"
                "0wc9p07sqwz320848i52nvyjvpsxkx3kv5bfbmm6s35809fdk5i8"))

(define rust-unicode-width-0.2.3
  (crate-source "unicode-width" "0.2.3"
                "0mymrsdklcgys4fndds2h2hasij36gyalcqy4nghb4k9hxqq8wfa"))

(define rust-want-0.3.1
  (crate-source "want" "0.3.1"
                "03hbfrnvqqdchb5kgxyavb9jabwza0dmh2vw5kg0dq8rxl57d9xz"))

(define rust-webview2-com-0.39.1
  (crate-source "webview2-com" "0.39.1"
                "1rnplwvyqnzpi8sif69g2f1if7clp3dw2m1nrc6y3kh4lykzr29z"))

(define rust-webview2-com-macros-0.8.1
  (crate-source "webview2-com-macros" "0.8.1"
                "0m4vkg7pgcwv3743ka9hgp3ywszrwv6x8g425dxkck4inv0j3ab7"))

(define rust-webview2-com-sys-0.39.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "webview2-com-sys" "0.39.1"
                "1yzdxgnwgqmwsqlp3r4d487ckf2ph4bx3nakb03dc5sifwr7385k"))

(define rust-windows-aarch64-gnullvm-0.42.2
  (crate-source "windows_aarch64_gnullvm" "0.42.2"
                "1y4q0qmvl0lvp7syxvfykafvmwal5hrjb4fmv04bqs0bawc52yjr"))

(define rust-windows-aarch64-msvc-0.42.2
  (crate-source "windows_aarch64_msvc" "0.42.2"
                "0hsdikjl5sa1fva5qskpwlxzpc5q9l909fpl1w6yy1hglrj8i3p0"))

(define rust-windows-i686-gnu-0.42.2
  (crate-source "windows_i686_gnu" "0.42.2"
                "0kx866dfrby88lqs9v1vgmrkk1z6af9lhaghh5maj7d4imyr47f6"))

(define rust-windows-i686-msvc-0.42.2
  (crate-source "windows_i686_msvc" "0.42.2"
                "0q0h9m2aq1pygc199pa5jgc952qhcnf0zn688454i7v4xjv41n24"))

(define rust-windows-sys-0.45.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.45.0"
                "1l36bcqm4g89pknfp8r9rl1w4bn017q6a8qlx8viv0xjxzjkna3m"))

(define rust-windows-targets-0.42.2
  (crate-source "windows-targets" "0.42.2"
                "0wfhnib2fisxlx8c507dbmh97kgij4r6kcxdi0f9nk6l1k080lcf"))

(define rust-windows-x86-64-gnu-0.42.2
  (crate-source "windows_x86_64_gnu" "0.42.2"
                "0dnbf2xnp3xrvy8v9mgs3var4zq9v9yh9kv79035rdgyp2w15scd"))

(define rust-windows-x86-64-gnullvm-0.42.2
  (crate-source "windows_x86_64_gnullvm" "0.42.2"
                "18wl9r8qbsl475j39zvawlidp1bsbinliwfymr43fibdld31pm16"))

(define rust-windows-x86-64-msvc-0.42.2
  (crate-source "windows_x86_64_msvc" "0.42.2"
                "1w5r0q0yzx827d10dpjza2ww0j8iajqhmb54s735hhaj66imvv4s"))

(define rust-zlib-rs-0.6.7
  (crate-source "zlib-rs" "0.6.7"
                "04mz6314vrfwg8k91qfgs9c71c1icvixcikvki7mls4xilc1vcrl"))

(define rust-bitflags-2.13.1
  (crate-source "bitflags" "2.13.1"
                "1nl76mpykmwmb8rq1l5vw1azdh1wvxdrnsk4sy3rdrzx01nvg25m"))

(define rust-core-maths-0.1.1
  (crate-source "core_maths" "0.1.1"
                "0c0dv11ixxpc9bsx5xasvl98mb1dlprzcm6qq6ls3nsygw0mwx3p"))

(define rust-fontconfig-0.11.0
  (crate-source "fontconfig" "0.11.0"
                "17avmk88vgnn8iwgfk3j1j61q12cbfy9jwiv0mszdalg2js1w3hd"))

(define rust-fragile-2.1.0
  (crate-source "fragile" "2.1.0"
                "1ygw6asivdkyiy7a427hq17bvspr31pzsas1ia0nxf2bl55qcy48"))

(define rust-image-0.25.10
  (crate-source "image" "0.25.10"
                "0131b9fsd5grxf3lchfs2ci0rg8ga2mh1ygai7k2zh1k8cwq1aw5"))

(define rust-itertools-0.15.0
  (crate-source "itertools" "0.15.0"
                "1p412hriqm4kxn7x1539vz2p5c5s1v2m36m4kis2ai4dyn9syjwb"))

(define rust-libloading-0.9.0
  (crate-source "libloading" "0.9.0"
                "0q4bvhp4kqy2v3bw4cn2bmyq73hskqd1ansa9125gfq5x0ns4k3m"))

(define rust-moxcms-0.8.1
  (crate-source "moxcms" "0.8.1"
                "0jz4fd5f7pdn1rngqc96lxriqjkym1lswdhdbjr037s8p9ac31dv"))

(define rust-rgb-0.8.53
  (crate-source "rgb" "0.8.53"
                "1i0c55whln68zs6f5qqrkbg1mzai0p3qk1mwkwzdgr9i3dw4pcs7"))

(define rust-rustybuzz-0.20.1
  (crate-source "rustybuzz" "0.20.1"
                "00hp1gwykjfli258zs7lqg8p2zdh94dv2mw8zx7f73m0z2b7qg7x"))

(define rust-spin-0.9.9
  (crate-source "spin" "0.9.9"
                "03psal0vh1xdxp7agphw09p7kf50v3bj1zshijq1s5bkdd7jcqrp"))

(define rust-target-lexicon-0.13.5
  (crate-source "target-lexicon" "0.13.5"
                "1jm6lmf9hsn7ri2d6v9gg6fy24lylhskh6pbxh71f82wdxd97dmd"))

(define rust-ttf-parser-0.25.1
  (crate-source "ttf-parser" "0.25.1"
                "0cbgqglcwwjg3hirwq6xlza54w04mb5x02kf7zx4hrw50xmr1pyj"))

(define rust-unicode-bidi-0.3.18
  (crate-source "unicode-bidi" "0.3.18"
                "1xcxwbsqa24b8vfchhzyyzgj0l6bn51ib5v8j6krha0m77dva72w"))

(define rust-unicode-bidi-mirroring-0.4.0
  (crate-source "unicode-bidi-mirroring" "0.4.0"
                "1zirs1z3ahlwy7swg7apnm3pc6vix1g15q0kn6fx8rmvc266xyjx"))

(define rust-unicode-ccc-0.4.0
  (crate-source "unicode-ccc" "0.4.0"
                "0gjhxwx27ywm3rcbb0m5q20w8zxi51440b3ps6swi6ywpj4d8qff"))

(define rust-unicode-properties-0.1.4
  (crate-source "unicode-properties" "0.1.4"
                "07fpm3sqq7lm9gmgpxa93z31q933h3c3ypfwy4cdh6l42g3miw3x"))

(define rust-unicode-script-0.5.8
  (crate-source "unicode-script" "0.5.8"
                "1vmifpgd0map3frmvhszhl96k82crcry083prv05wii7p45x8fiq"))

(define rust-yeslogic-fontconfig-sys-6.0.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "yeslogic-fontconfig-sys" "6.0.1"
                "0xjgmw2nh3hr6wh72s9ss41njqrkgk4p25if27zjk6ibj6zqm2qx"))

(define rust-ab-glyph-0.2.32
  (crate-source "ab_glyph" "0.2.32"
                "1hkc7y8yjd261d5cm9771dawnwc26rgdlniv3jysb3n3f9s4bh01"))

(define rust-ab-glyph-rasterizer-0.1.10
  (crate-source "ab_glyph_rasterizer" "0.1.10"
                "065n6bj7kqk6f12336lm87fqmvf4lxg7rkg2j56nix228jmgnvrn"))

(define rust-arboard-3.6.1
  (crate-source "arboard" "3.6.1"
                "1byx6q5iipxkb0pyjp80k7c4akp4n5m7nsmqdbz4n7s9ak0a2j03"))

(define rust-arrayref-0.3.9
  (crate-source "arrayref" "0.3.9"
                "1jzyp0nvp10dmahaq9a2rnxqdd5wxgbvp8xaibps3zai8c9fi8kn"))

(define rust-ash-0.38.0+1.3.281
  (crate-source "ash" "0.38.0+1.3.281"
                "0vx4yf689v1rc680jvy8bnysx5sgd8f33wnp2vqaizh0v0v4kd0b"))

(define rust-block-0.1.6
  (crate-source "block" "0.1.6"
                "16k9jgll25pzsq14f244q22cdv0zb4bqacldg3kx6h89d7piz30d"))

(define rust-block-buffer-0.12.0
  (crate-source "block-buffer" "0.12.0"
                "1glh8w49a7cj0wlkalyn9j605jzf2ss0lg8dqq5xh8cr2q451lyd"))

(define rust-clipboard-win-5.4.3
  (crate-source "clipboard-win" "5.4.3"
                "16isdlcwrj0jgjs5k5c0jvr15mqrs1knlyms2bdcrzk6hj3zfah5"))

(define rust-const-oid-0.10.2
  (crate-source "const-oid" "0.10.2"
                "0p7m286mp8aai4sa72g7ji6qm0d4ns8wg4i4b2hj9p9615zm3vx6"))

(define rust-crossbeam-epoch-0.9.21
  (crate-source "crossbeam-epoch" "0.9.21"
                "17bdp2linl0milbmx00s3bda3fphgc85im1gqwa3p6hhhw39hx6w"))

(define rust-dirs-6.0.0
  (crate-source "dirs" "6.0.0"
                "0knfikii29761g22pwfrb8d0nqpbgw77sni9h2224haisyaams63"))

(define rust-glutin-wgl-sys-0.6.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "glutin_wgl_sys" "0.6.1"
                "0gng2810jb5x133lmy17qifjx6s90lnprm86afg7mfls505y0kic"))

(define rust-gpu-allocator-0.28.0
  (crate-source "gpu-allocator" "0.28.0"
                "15c7izilxm5j52d9hr9kqjb2pjram293xm182mgnrnxarykmw9ai"))

(define rust-hybrid-array-0.4.11
  (crate-source "hybrid-array" "0.4.11"
                "1i878m874s249357fx3rzj4fx8b4rlrxw19vpnazwlgdl0vnim08"))

(define rust-khronos-egl-6.0.0
  (crate-source "khronos-egl" "6.0.0"
                "0xnzdx0n1bil06xmh8i1x6dbxvk7kd2m70bbm6nw1qzc43r1vbka"))

(define rust-malloc-buf-0.0.6
  (crate-source "malloc_buf" "0.0.6"
                "1jqr77j89pwszv51fmnknzvd53i1nkmcr8rjrvcxhm4dx1zr1fv2"))

(define rust-miow-0.6.1
  (crate-source "miow" "0.6.1"
                "023g6jamln6hmspcllgrm99ri38ypbm8w945jh36579hgb9zlssk"))

(define rust-objc-0.2.7
  (crate-source "objc" "0.2.7"
                "1cbpf6kz8a244nn1qzl3xyhmp05gsg4n313c9m3567625d3innwi"))

(define rust-os-pipe-1.2.3
  (crate-source "os_pipe" "1.2.3"
                "0rqrvm7fdp790b4ks3kcdzsgkz2528xrn3vxc9l4nf1inj2ax3vx"))

(define rust-owned-ttf-parser-0.25.1
  (crate-source "owned_ttf_parser" "0.25.1"
                "0fsqzcbc4sq8qhkmc3rgcfg1xg389nmhlxvmvi6h38dca680x0in"))

(define rust-presser-0.3.1
  (crate-source "presser" "0.3.1"
                "1ykvqx861sjmhkdh540aafqba7i7li7gqgwrcczy6v56i9m8xkz8"))

(define rust-pulldown-cmark-0.13.6
  (crate-source "pulldown-cmark" "0.13.6"
                "0yxvd4k7xpdvjhmzxdpbaixphdy509s5yzzsyk9ks0azhd3bxcix"))

(define rust-range-alloc-0.1.5
  (crate-source "range-alloc" "0.1.5"
                "020xrpn0qaabkxg49wpi0hgy92d8ikji55cyancphnmfi6bl2ifa"))

(define rust-renderdoc-sys-1.1.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "renderdoc-sys" "1.1.0"
                "0cj8zjs7k0gvchcx3jhpg8r9bbqy8b1hsgbz0flcq2ydn12hmcqr"))

(define rust-rustc-hash-1.1.0
  (crate-source "rustc-hash" "1.1.0"
                "1qkc5khrmv5pqi5l5ca9p5nl5hs742cagrndhbrlk3dhlrx3zm08"))

(define rust-self-cell-1.2.2
  (crate-source "self_cell" "1.2.2"
                "12cdmh9p2h72rmw923kj841jji4k0vrykihvx19fn059az8pcbmi"))

(define rust-serial2-0.2.36
  (crate-source "serial2" "0.2.36"
                "1wqj7kr53n56zbrnb4jrsw9km1hd9z5spdf2ivac6bl8ldmc9nzw"))

(define rust-streaming-iterator-0.1.9
  (crate-source "streaming-iterator" "0.1.9"
                "0845zdv8qb7zwqzglpqc0830i43xh3fb6vqms155wz85qfvk28ib"))

(define rust-strict-num-0.1.1
  (crate-source "strict-num" "0.1.1"
                "0cb7l1vhb8zj90mzm8avlk815k40sql9515s865rqdrdfavvldv6"))

(define rust-tar-0.4.46
  (crate-source "tar" "0.4.46"
                "0h68bc0y1nma3h2ypj28vxc84msjydlrj8rviqwphg00lvcj2qiz"))

(define rust-tree-sitter-json-0.24.8
  (crate-source "tree-sitter-json" "0.24.8"
                "0wf4gsa5mcrcprg8wh647n76rwv4cx8kbky6zw605h06lk67lwjd"))

(define rust-typenum-1.20.0
  (crate-source "typenum" "1.20.0"
                "1pj35y6q11d3y55gdl6g1h2dfhmybjming0jdi9bh0bpnqm11kj0"))

(define rust-urlencoding-2.1.3
  (crate-source "urlencoding" "2.1.3"
                "1nj99jp37k47n0hvaz5fvz7z6jd0sb4ppvfy3nphr1zbnyixpy6s"))

(define rust-vt100-0.16.2
  (crate-source "vt100" "0.16.2"
                "1nbgsgamgibyx6y4xiyk6nkz7zggzbs6s445wq4yd0zsp1gzfkq5"))

(define rust-vte-0.15.0
  (crate-source "vte" "0.15.0"
                "1g9xgnw7q7zdwgfqa6zfcfsp92wn0j0h13kzsqy0dq3c80c414m5"))

(define rust-wasip2-1.0.3+wasi-0.2.9
  (crate-source "wasip2" "1.0.3+wasi-0.2.9"
                "1mi3w855dz99xzjqc4aa8c9q5b6z1y5c963pkk4cvmr6vdr4c1i0"))

(define rust-which-8.0.6
  (crate-source "which" "8.0.6"
                "0kq3r101j662briq4hrlrd9jv090ppsr3k0smcf7lr0np2rg5qms"))

(define rust-windows-result-0.1.2
  (crate-source "windows-result" "0.1.2"
                "1y274q1v0vy21lhkgslpxpq1m08hvr1mcs2l88h1b1gcx0136f2y"))

(define rust-winnow-1.0.2
  (crate-source "winnow" "1.0.2"
                "1l7xnfvlgy4da6gq5ip2bgcm8i9d0rwzaxg1p88nlw8lxy5p1q9f"))

(define rust-xattr-1.6.1
  (crate-source "xattr" "1.6.1"
                "0ml1mb43gqasawillql6b344m0zgq8mz0isi11wj8vbg43a5mr1j"))

(define rust-zopfli-0.8.3
  (crate-source "zopfli" "0.8.3"
                "0jaj5dyh3mks0805h4ldrsh5pwq4i2jc9dc9zwjm91k3gmwxhp7h"))

(define rust-adler-1.0.2
  (crate-source "adler" "1.0.2"
                "1zim79cvzd5yrkzl3nyfx0avijwgk9fqv3yrscdy1cc79ih02qpj"))

(define rust-android-tzdata-0.1.1
  (crate-source "android-tzdata" "0.1.1"
                "1w7ynjxrfs97xg3qlcdns4kgfpwcdv824g611fq32cag4cdr96g9"))

(define rust-async-trait-0.1.80
  (crate-source "async-trait" "0.1.80"
                "1jip2xkv8l67bbg6jrz3b1sdb7api77vy38wrjl7sfkmya3j1yn6"))

(define rust-bumpalo-3.16.0
  (crate-source "bumpalo" "3.16.0"
                "0b015qb4knwanbdlp1x48pkb4pm57b8gidbhhhxr900q2wb6fabr"))

(define rust-cfg-if-1.0.0
  (crate-source "cfg-if" "1.0.0"
                "1za0vb97n4brpzpv8lsbnzmq5r8f2b0cpqqr0sy8h5bn751xxwds"))

(define rust-encoding-rs-0.8.34
  (crate-source "encoding_rs" "0.8.34"
                "0nagpi1rjqdpvakymwmnlxzq908ncg868lml5b70n08bm82fjpdl"))

(define rust-equivalent-1.0.1
  (crate-source "equivalent" "1.0.1"
                "1malmx5f4lkfvqasz319lq6gb3ddg19yzf9s8cykfsgzdmyq0hsl"))

(define rust-fastrand-2.1.0
  (crate-source "fastrand" "2.1.0"
                "06p5d0rxq7by260m4ym9ial0bwgi0v42lrvhl6nm2g7h0h2m3h4z"))

(define rust-form-urlencoded-1.2.1
  (crate-source "form_urlencoded" "1.2.1"
                "0milh8x7nl4f450s3ddhg57a3flcv6yq8hlkyk6fyr3mcb128dp1"))

(define rust-iana-time-zone-0.1.60
  (crate-source "iana-time-zone" "0.1.60"
                "0hdid5xz3jznm04lysjm3vi93h3c523w0hcc3xba47jl3ddbpzz7"))

(define rust-ipnet-2.9.0
  (crate-source "ipnet" "2.9.0"
                "1hzrcysgwf0knf83ahb3535hrkw63mil88iqc6kjaryfblrqylcg"))

(define rust-matchit-0.8.4
  (crate-source "matchit" "0.8.4"
                "1hzl48fwq1cn5dvshfly6vzkzqhfihya65zpj7nz7lfx82mgzqa7"))

(define rust-mime-0.3.17
  (crate-source "mime" "0.3.17"
                "16hkibgvb9klh0w0jk5crr5xv90l3wlf77ggymzjmvl1818vnxv8"))

(define rust-mio-0.8.11
  (crate-source "mio" "0.8.11"
                "034byyl0ardml5yliy1hmvx8arkmn9rv479pid794sm07ia519m4"))

(define rust-openssl-probe-0.1.5
  (crate-source "openssl-probe" "0.1.5"
                "1kq18qm48rvkwgcggfkqq6pm948190czqc94d6bm2sir5hq1l0gz"))

(define rust-percent-encoding-2.3.1
  (crate-source "percent-encoding" "2.3.1"
                "0gi8wgx0dcy8rnv1kywdv98lwcx67hz0a0zwpib5v2i08r88y573"))

(define rust-pin-project-lite-0.2.14
  (crate-source "pin-project-lite" "0.2.14"
                "00nx3f04agwjlsmd3mc5rx5haibj2v8q9b52b0kwn63wcv4nz9mx"))

(define rust-pin-utils-0.1.0
  (crate-source "pin-utils" "0.1.0"
                "117ir7vslsl2z1a7qzhws4pd01cg2d3338c47swjyvqv2n60v1wb"))

(define rust-quote-1.0.36
  (crate-source "quote" "1.0.36"
                "19xcmh445bg6simirnnd4fvkmp6v2qiwxh5f6rw4a70h76pnm9qg"))

(define rust-smallvec-1.13.2
  (crate-source "smallvec" "1.13.2"
                "0rsw5samawl3wsw6glrsb127rx6sh89a8wyikicw6dkdcjd1lpiw"))

(define rust-socket2-0.5.7
  (crate-source "socket2" "0.5.7"
                "070r941wbq76xpy039an4pyiy3rfj7mp7pvibf1rcri9njq5wc6f"))

(define rust-tempfile-3.10.1
  (crate-source "tempfile" "3.10.1"
                "1wdzz35ri168jn9al4s1g2rnsrr5ci91khgarc2rvpb3nappzdw5"))

(define rust-wasi-0.11.0+wasi-snapshot-preview1
  (crate-source "wasi" "0.11.0+wasi-snapshot-preview1"
                "08z4hxwkpdpalxjps1ai9y7ihin26y9f476i53dv98v45gkqg3cw"))

(define rust-windows-core-0.52.0
  (crate-source "windows-core" "0.52.0"
                "1nc3qv7sy24x0nlnb32f7alzpd6f72l4p24vl65vydbyil669ark"))

(define rust-addr2line-0.25.1
  (crate-source "addr2line" "0.25.1"
                "0jwb96gv17vdr29hbzi0ha5q6jkpgjyn7rjlg5nis65k41rk0p8v"))

(define rust-aho-corasick-1.1.5
  (crate-source "aho-corasick" "1.1.5"
                "1fhjkp2nbs7gg4y1b68hpc8028rpax8aiscfh9b60q78m4pn90n9"))

(define rust-aligned-0.4.3
  (crate-source "aligned" "0.4.3"
                "1186lhb3gb4x6spzw7ff0zcraa8cr9zqk4ldpm5g1vb2ijc0higf"))

(define rust-aligned-vec-0.6.4
  (crate-source "aligned-vec" "0.6.4"
                "16vnf78hvfix5cwzd5xs5a2g6afmgb4h7n6yfsc36bv0r22072fw"))

(define rust-arg-enum-proc-macro-0.3.4
  (crate-source "arg_enum_proc_macro" "0.3.4"
                "1sjdfd5a8j6r99cf0bpqrd6b160x9vz97y5rysycsjda358jms8a"))

(define rust-as-slice-0.2.1
  (crate-source "as-slice" "0.2.1"
                "05j52y1ws8kir5zjxnl48ann0if79sb56p9nm76hvma01r7nnssi"))

(define rust-async-fs-2.2.0
  (crate-source "async-fs" "2.2.0"
                "1iclw9970mh4ndb0bd68a6901kqy81rf9yypvf78pvaavy0scd40"))

(define rust-av-scenechange-0.14.1
  (crate-source "av-scenechange" "0.14.1"
                "1543y7riwcy4mmsgcalxcm3bnb41hvwiqiz774nbj68fq9vischg"))

(define rust-av1-grain-0.2.5
  (crate-source "av1-grain" "0.2.5"
                "1y3p43i5xncbny0pfh8kw09am3l3mgyg82ln65r3f434443xpzcc"))

(define rust-backtrace-0.3.76
  (crate-source "backtrace" "0.3.76"
                "1mibx75x4jf6wz7qjifynld3hpw3vq6sy3d3c9y5s88sg59ihlxv"))

(define rust-bit-field-0.10.3
  (crate-source "bit_field" "0.10.3"
                "1ikhbph4ap4w692c33r8bbv6yd2qxm1q3f64845grp1s6b3l0jqy"))

(define rust-bit-vec-0.9.1
  (crate-source "bit-vec" "0.9.1"
                "0l9zc1dkjmqykbfx1j14rnfy9rl1pjj5hwjs8j311zn1lby9h5xp"))

(define rust-bitstream-io-4.10.0
  (crate-source "bitstream-io" "4.10.0"
                "07zxcy47l51k6vsxphzhgcnqyzl21pprs7212687c64s56z01zvy"))

(define rust-cc-1.8.0
  (crate-source "cc" "1.8.0"
                "0f6q6vc8fj6xn4j1wd4yakiza6lhgwai49gp1zdwgzggh3nwjlb6"))

(define rust-cfg-aliases-0.2.2
  (crate-source "cfg_aliases" "0.2.2"
                "09rm3dv28gbsal7w6q76lg2nfyn8wp789ska9b8vr1w750xfhygh"))

(define rust-codespan-reporting-0.13.1
  (crate-source "codespan-reporting" "0.13.1"
                "10gnryisncjpfv7wi3jv9mhmrvqz6ksvfzddw3gf99q9k5b1sjdg"))

(define rust-color-quant-1.1.0
  (crate-source "color_quant" "1.1.0"
                "12q1n427h2bbmmm1mnglr57jaz2dj9apk0plcxw7nwqiai7qjyrx"))

(define rust-convert-case-0.11.0
  (crate-source "convert_case" "0.11.0"
                "0jfv1ajyr65bjlx533n5alfkfjdl8ks4zxfywdiz1jnj1qcz1yxg"))

(define rust-core-detect-1.0.0
  (crate-source "core_detect" "1.0.0"
                "0j0xp1j6f9lrp4ybylc3d0zdg8jq2hkmr1122qyil14qk84q13vz"))

(define rust-cpufeatures-0.3.1
  (crate-source "cpufeatures" "0.3.1"
                "0rkm1l35jy1z1yfg723fddsxc7vr0gc1hhfvc138hnqiwc58p8jw"))

(define rust-crossbeam-deque-0.8.8
  (crate-source "crossbeam-deque" "0.8.8"
                "06kip6ay8wcx5y4flg6wxbnyd44ay8308c8lf8y3iglh6v3kybv2"))

(define rust-crossbeam-queue-0.3.14
  (crate-source "crossbeam-queue" "0.3.14"
                "1bizbcv98anbink3gr3xhnb757d9vj6pcv7df2f4hybl5xvbvs03"))

(define rust-data-url-0.3.2
  (crate-source "data-url" "0.3.2"
                "0xl30jidc8s3kh2z3nvnn1nyzhbq5b2wpiqwzj9gjdrndk50n7my"))

(define rust-deranged-0.5.9
  (crate-source "deranged" "0.5.9"
                "13nj445c8frp617vx84g1m5yp1gg63sg09gscbf907xdw8nfg7cy"))

(define rust-displaydoc-0.2.7
  (crate-source "displaydoc" "0.2.7"
                "1a42mwpgpwcqq2qqgkcc630wvsc2p2dkmgacjnclginwfz9js8y6"))

(define rust-dwrote-0.11.5
  (crate-source "dwrote" "0.11.5"
                "00jd7grrf7sz10y4zzipl0z8s27sbpirdl7fkjqwib1j4i9ka6wy"))

(define rust-either-1.19.0
  (crate-source "either" "1.19.0"
                "1gjq21g0sgk5ylpj85zafcinwhh3jj91i6drhb4278vw2v17370f"))

(define rust-equator-0.4.2
  (crate-source "equator" "0.4.2"
                "1z760z5r0haxjyakbqxvswrz9mq7c29arrivgq8y1zldhc9v44a7"))

(define rust-equator-macro-0.4.2
  (crate-source "equator-macro" "0.4.2"
                "1cqzx3cqn9rxln3a607xr54wippzff56zs5chqdf3z2bnks3rwj4"))

(define rust-equivalent-1.0.3
  (crate-source "equivalent" "1.0.3"
                "09nqddaa84mix3vil6r02jlmya3qypi4j45dhzb8yphf83ap9l80"))

(define rust-fax-0.2.7
  (crate-source "fax" "0.2.7"
                "0nmc65jjdym0f7lr4qm2q7awz1p5arm8i19wv1cmsg92cfahgwfa"))

(define rust-float-cmp-0.9.0
  (crate-source "float-cmp" "0.9.0"
                "1i799ksbq7fj9rm9m82g1yqgm6xi3jnrmylddmqknmksajylpplq"))

(define rust-font-types-0.11.3
  (crate-source "font-types" "0.11.3"
                "1mygnhm4xrnm803w2ax63ka3nm0s56l4h26mrs9xkbbdby8ssf2v"))

(define rust-fontconfig-parser-0.5.8
  (crate-source "fontconfig-parser" "0.5.8"
                "0ijnbzg31sl6v49g7q2l7sl76hjj8z0hvlsz77cdvm029vi77ixv"))

(define rust-fontdb-0.23.0
  (crate-source "fontdb" "0.23.0"
                "0199vry9x8zn9ix4x4rqvv53dy2ryhy68l53jwr580hj7ndphzj5"))

(define rust-futures-channel-0.3.34
  (crate-source "futures-channel" "0.3.34"
                "1i4kwcanpaphn1ax62ci3nx176kglxqx0gnhzqpqdr1rkpbf7ydi"))

(define rust-futures-executor-0.3.34
  (crate-source "futures-executor" "0.3.34"
                "0cjl3y7jgg60wwb96ikxj23r6q91ylvx8v675yychv1w3b7lf6q3"))

(define rust-futures-macro-0.3.34
  (crate-source "futures-macro" "0.3.34"
                "0i0czvcvsqq4hrccibq2f23004si5z34zjwdxfmqhlrmm15nbfcz"))

(define rust-gif-0.14.2
  (crate-source "gif" "0.14.2"
                "0n81js7vlb9bwrjb765sicza3k0vrihjddrgm2mvpbfr272gr37f"))

(define rust-gimli-0.32.3
  (crate-source "gimli" "0.32.3"
                "1iqk5xznimn5bfa8jy4h7pa1dv3c624hzgd2dkz8mpgkiswvjag6"))

(define rust-glow-0.17.0
  (crate-source "glow" "0.17.0"
                "1dddw6wh5lm4apn1w6ikgh92w00n33pgwy6gndmwqr1k90f8w0r9"))

(define rust-harfrust-0.5.2
  (crate-source "harfrust" "0.5.2"
                "1ya5d0j39lf15vk27vncz616cbbadm6rggvp95k9cvhzhapfb8lx"))

(define rust-http-body-1.1.0
  (crate-source "http-body" "1.1.0"
                "0b5wj0rdj8p03k20q8x0jy249amg2db919fnmh7zcrgf2clqyana"))

(define rust-imagesize-0.15.0
  (crate-source "imagesize" "0.15.0"
                "0ah45pw3bjwwca0nfq13z7yz6hikkbnkiicl7xzh6ay9q9h79ck5"))

(define rust-interpolate-name-0.2.4
  (crate-source "interpolate_name" "0.2.4"
                "0q7s5mrfkx4p56dl8q9zq71y1ysdj4shh6f28qf9gly35l21jj63"))

(define rust-lebe-0.5.3
  (crate-source "lebe" "0.5.3"
                "1f459clndzzm35nyd15vj5dlasyagfasp7hcgl6lh2b658rs6ybs"))

(define rust-libc-0.2.191
  (crate-source "libc" "0.2.191"
                "02i4j7pjh129y92rijaia4576131fa2xjsii1dc3c1fnlv4qgkb5"))

(define rust-libredox-0.1.25
  (crate-source "libredox" "0.1.25"
                "078pc91l1c1w9hbzi7m4ph5qjnk4i2zgsqhg4hx80yh7yv591zv1"))

(define rust-linebender-resource-handle-0.1.1
  (crate-source "linebender_resource_handle" "0.1.1"
                "1x34mrmqan0m3m9xf2iy6vpkcx6vwiiyzm2g3ixqdi56rimzz9fl"))

(define rust-litemap-0.8.3
  (crate-source "litemap" "0.8.3"
                "1bpgpj87560hmckh3875fbahpmfxbk4g8pzns84h3ykf3nfx3na7"))

(define rust-loop9-0.1.5
  (crate-source "loop9" "0.1.5"
                "0qphc1c0cbbx43pwm6isnwzwbg6nsxjh7jah04n1sg5h4p0qgbhg"))

(define rust-mac-notification-sys-0.6.15
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "mac-notification-sys" "0.6.15"
                "1jmyr75x4py3wzr1w8rgxw36a55sjvxw14qiaqdw3p4djmrljq7x"))

(define rust-maybe-rayon-0.1.1
  (crate-source "maybe-rayon" "0.1.1"
                "06cmvhj4n36459g327ng5dnj8d58qs472pv5ahlhm7ynxl6g78cf"))

(define rust-memmap2-0.9.11
  (crate-source "memmap2" "0.9.11"
                "1h4qnzgarnn488ljjpg9ns5y4bw0sq0xv0fj0iqywagjnz8rw8fi"))

(define rust-multiversion-no-op-1.0.0
  (crate-source "multiversion_no_op" "1.0.0"
                "03d2k7xk7vky38q48h08miw4jca34ymckggnrqggn60vlddvagvl"))

(define rust-no-std-io2-0.9.4
  (crate-source "no_std_io2" "0.9.4"
                "00w0ggkaaacbwiv4qw188ih5llmhf53qgp20wk5gdyrldldvv2j1"))

(define rust-noop-proc-macro-0.3.0
  (crate-source "noop_proc_macro" "0.3.0"
                "1j2v1c6ric4w9v12h34jghzmngcwmn0hll1ywly4h6lcm4rbnxh6"))

(define rust-notify-rust-4.18.2
  (crate-source "notify-rust" "4.18.2"
                "1bzqpf3rprd0dkms6v2kdb2l0lr01aipbpxk54s36x00k953d1s5"))

(define rust-num-0.4.3
  (crate-source "num" "0.4.3"
                "08yb2fc1psig7pkzaplm495yp7c30m4pykpkwmi5bxrgid705g9m"))

(define rust-num-bigint-0.4.8
  (crate-source "num-bigint" "0.4.8"
                "0ry3xjal8f5xhdinani268ci13h14mf7j4w0y1gflfzhw3knk7n8"))

(define rust-num-bigint-dig-0.9.1
  (crate-source "num-bigint-dig" "0.9.1"
                "16g0xa96dc9nh2vxprw63rkm94lbyp16fmp6s1x1h3bv15paiyd7"))

(define rust-num-complex-0.4.6
  (crate-source "num-complex" "0.4.6"
                "15cla16mnw12xzf5g041nxbjjm9m85hdgadd5dl5d0b30w9qmy3k"))

(define rust-num-integer-0.1.47
  (crate-source "num-integer" "0.1.47"
                "02z1p3azy6p10n99skrab4a6hhfd4amf2i9gm8sxqd1p9dfxkqkw"))

(define rust-num-iter-0.1.46
  (crate-source "num-iter" "0.1.46"
                "12q4x0lp9l6bvsak1p5q24lvfzl99ak9vzmwhqbwksm1d6yh0a69"))

(define rust-objc-foundation-0.1.1
  (crate-source "objc-foundation" "0.1.1"
                "1y9bwb3m5fdq7w7i4bnds067dhm4qxv4m1mbg9y61j9nkrjipp8s"))

(define rust-objc-id-0.1.1
  (crate-source "objc_id" "0.1.1"
                "0fq71hnp2sdblaighjc82yrac3adfmqzhpr11irhvdfp9gdlsbf9"))

(define rust-object-0.37.3
  (crate-source "object" "0.37.3"
                "1zikiy9xhk6lfx1dn2gn2pxbnfpmlkn0byd7ib1n720x0cgj0xpz"))

(define rust-pastey-0.1.1
  (crate-source "pastey" "0.1.1"
                "1v389jkifv757903flrrps67dvc6q6giwlyx3xi33hcfjmgjxyrm"))

(define rust-pathfinder-geometry-0.5.1
  (crate-source "pathfinder_geometry" "0.5.1"
                "1lssir0s1cmrpzzrk49jm31nkssh2j715gryww6700x79rxpwyqb"))

(define rust-pathfinder-simd-0.5.6
  (crate-source "pathfinder_simd" "0.5.6"
                "0xsp8dh6pgrkm3anwdc4870bdv0sinaknvzk4gag2jif60606025"))

(define rust-pico-args-0.5.0
  (crate-source "pico-args" "0.5.0"
                "05d30pvxd6zlnkg2i3ilr5a70v3f3z2in18m67z25vinmykngqav"))

(define rust-portable-atomic-1.15.0
  (crate-source "portable-atomic" "1.15.0"
                "11csag858ndk5w4yz17h91vy53ynh67r2903gwwdn2cnilzbdj05"))

(define rust-portable-atomic-util-0.2.8
  (crate-source "portable-atomic-util" "0.2.8"
                "059729m166s1ccvqfyj6lv0wz5kr4qh6yb2gphf3mk5yyfvkxaqh"))

(define rust-potential-utf-0.1.6
  (crate-source "potential_utf" "0.1.6"
                "0qbndl2fpphq7mph41m11vaixs05xrh1s451wxlgap4fdnybjgnq"))

(define rust-powerfmt-0.2.1
  (crate-source "powerfmt" "0.2.1"
                "0n293rvnpisjmxdqhq6zmrvcdql7j1c4zrcy5053vrv5x6wr8qsa"))

(define rust-profiling-procmacros-1.0.18
  (crate-source "profiling-procmacros" "1.0.18"
                "1jxvqff6j1z7ph3qghw2xhv18z7pf6cs6cja6fwscjwsdfis9224"))

(define rust-qoi-0.4.1
  (crate-source "qoi" "0.4.1"
                "00c0wkb112annn2wl72ixyd78mf56p4lxkhlmsggx65l3v3n8vbz"))

(define rust-rand-0.8.8
  (crate-source "rand" "0.8.8"
                "0k3d9psya5icpiylff1w1wjbnc3q4pb1953n1iw7gbr61ggcfn70"))

(define rust-rand-0.9.5
  (crate-source "rand" "0.9.5"
                "0hbvllk8g28mqjld6hqmckk69w296qpzg95whm3didsyg46ivvxr"))

(define rust-rav1e-0.8.1
  (crate-source "rav1e" "0.8.1"
                "0axk3ji3jmlr81svmsy5zvj8shmhpp8lz5nyghkq752xx1bdvdj3"))

(define rust-ravif-0.13.0
  (crate-source "ravif" "0.13.0"
                "0ifcpczxf6kcsqlky08vbjrvw9yd1m9mfszywxdhy6wpglci08z5"))

(define rust-raw-window-metal-1.1.0
  (crate-source "raw-window-metal" "1.1.0"
                "0dg1ghsngiwhp0g42hls9h8zipblw0q76g112j9ca7azb92i7lj0"))

(define rust-read-fonts-0.37.0
  (crate-source "read-fonts" "0.37.0"
                "1r82vwrmsai9i7bgmnblb7sn08k2kca75lpz0x9v3yijy2mlyqvv"))

(define rust-regex-automata-0.4.18
  (crate-source "regex-automata" "0.4.18"
                "1cml0rm0ssqfkibh9nh3gy4b6hbsbicj1rihpwf2a4v4nawm71dd"))

(define rust-roxmltree-0.20.0
  (crate-source "roxmltree" "0.20.0"
                "15vw91ps91wkmmgy62khf9zb63bdinvm80957dascbsw7dwvc83c"))

(define rust-roxmltree-0.21.1
  (crate-source "roxmltree" "0.21.1"
                "1fxc3jgvl2rk05bw0hj86azqg6mzlijh06gyi9pw69b1qw84p5pi"))

(define rust-rustc-demangle-0.1.28
  (crate-source "rustc-demangle" "0.1.28"
                "1sr083jamg89zcxmchia1pdn584smsy2r32kk9q30a5vm3zmcjxp"))

(define rust-rustc-hash-2.1.3
  (crate-source "rustc-hash" "2.1.3"
                "0bbla578m87qmf3yr55q49l97gxn7z0ha1dwqlnvwwc58ad7y7kb"))

(define rust-serde-bytes-0.11.19
  (crate-source "serde_bytes" "0.11.19"
                "1a1y1v0r9akqyvprxnmpgc0i8wybqqpvgi01mi8qxn3rkrq41m55"))

(define rust-simd-helpers-0.1.0
  (crate-source "simd_helpers" "0.1.0"
                "19idqicn9k4vhd04ifh2ff41wvna79zphdf2c81rlmpc7f3hz2cm"))

(define rust-simplecss-0.2.2
  (crate-source "simplecss" "0.2.2"
                "0v0kid7b2602kcka2x2xs9wwfjf8lnvpgpl8x287qg4wra1ni73s"))

(define rust-skrifa-0.40.0
  (crate-source "skrifa" "0.40.0"
                "1b1lfid1326df2aq4cjqz7jv63m3i21czrgks7fxgyvm4hyzxgbz"))

(define rust-smol-str-0.3.6
  (crate-source "smol_str" "0.3.6"
                "08qm7y1k2fkzrs8k78m03h4z4wbarv5g0bfr5m62m1glzil77aja"))

(define rust-spin-0.10.1
  (crate-source "spin" "0.10.1"
                "1lvxq2sdaissp7dzij94fsbrkxl9mmh2bcw0hr1vr38kncf22fh2"))

(define rust-spirv-0.4.0+sdk-1.4.341.0
  (crate-source "spirv" "0.4.0+sdk-1.4.341.0"
                "0kvlfqliwrrbdca9cpvwy43avimxkmzx4gjbmy34rn7b22liwmyr"))

(define rust-svgtypes-0.16.1
  (crate-source "svgtypes" "0.16.1"
                "0gdw5a7znyv5sh4a575ddlhkvnvf45dd5grvkflsy78knf85fnv9"))

(define rust-swash-0.2.10
  (crate-source "swash" "0.2.10"
                "0bprhdib5yjpzvfb0nkqplwpm47di9qnh8ibhy416lr6v319j93c"))

(define rust-syn-3.0.9
  (crate-source "syn" "3.0.9"
                "0fw28lhl90kls24q2h2sp39yjb0lsvz5cwh9fd3f3w3v9kp8v36p"))

(define rust-synstructure-0.14.0
  (crate-source "synstructure" "0.14.0"
                "00kzyz38xqvs7x1dn6rp64y0ckly4m7ywf3qk3qkgqfzs3nh85wh"))

(define rust-sys-locale-0.3.2
  (crate-source "sys-locale" "0.3.2"
                "1i16hq9mkwpzqvixjfy1ph4i2q5klgagjg4hibz6k894l2crmawf"))

(define rust-tauri-winrt-notification-0.8.1
  (crate-source "tauri-winrt-notification" "0.8.1"
                "0dnbghfcx348ryhqxmf952nnsmsr75zd96zd4biwk3yj9wsnqypk"))

(define rust-tiff-0.11.3
  (crate-source "tiff" "0.11.3"
                "0lmw68ic77sixk17r4rl2vsv00rqhja3yj2h9p5bcd9x6krylgxn"))

(define rust-time-0.3.55
  (crate-source "time" "0.3.55"
                "0d6iyws47z50zlksf5m3cflxvjrcgfhjglhn112gmpahxjappf6d"))

(define rust-time-core-0.1.9
  (crate-source "time-core" "0.1.9"
                "028ix0ax7ixp1h1k5zsqwgw85w6y1q32irslma7ci6ddd5kr074y"))

(define rust-tiny-skia-0.12.0
  (crate-source "tiny-skia" "0.12.0"
                "1sliba6ghl038ig7r4wds7aq9v5x1swmdqxh1xipylpmm9gfxzs7"))

(define rust-tiny-skia-path-0.12.0
  (crate-source "tiny-skia-path" "0.12.0"
                "1fgfzl0mzf2vfcqk3817wxynhmvcza05jg2r0rysdk5c7xf3djpd"))

(define rust-tinyvec-1.13.3
  (crate-source "tinyvec" "1.13.3"
                "1vphg4gnlpykjy5h4v7r8nl38ij4zr9qyh7qd34ddvwjyqaa6g7x"))

(define rust-toml-datetime-1.1.2+spec-1.1.0
  (crate-source "toml_datetime" "1.1.2+spec-1.1.0"
                "0lrhcmqvhjr259w4f2kijya7fgi0kpmhg9fb3m144v3cj1kxg1ib"))

(define rust-toml-edit-0.25.17+spec-1.1.0
  (crate-source "toml_edit" "0.25.17+spec-1.1.0"
                "174w1b2fjg1jb0wi7384v1m59g7ga79458i022gafjakpddisr73"))

(define rust-toml-parser-1.1.5+spec-1.1.0
  (crate-source "toml_parser" "1.1.5+spec-1.1.0"
                "0k3lljyi4zxchdklaqghkwbl7wkd2ab1w16hlyniqzid0fl979ms"))

(define rust-unicode-ident-1.0.27
  (crate-source "unicode-ident" "1.0.27"
                "0qv54hz0sxmspjyr162z3435pnyylzjjhx3j4k1s359pqgb59ix2"))

(define rust-unicode-vo-0.1.0
  (crate-source "unicode-vo" "0.1.0"
                "151sha088v9jyfvbg5164xh4dk72g53b82xm4zzbf5dlagzqdlxi"))

(define rust-uuid-1.28.0
  (crate-source "uuid" "1.28.0"
                "01mnlhz09hwdjaxwzjd6bql3fjb5zl9n8dzaxn7dvdxyhiiiihbw"))

(define rust-v-frame-0.3.9
  (crate-source "v_frame" "0.3.9"
                "1qkvb4ks33zck931vzqckjn36hkngj6l2cwmvfsnlpc7r0kpfsv6"))

(define rust-weezl-0.1.12
  (crate-source "weezl" "0.1.12"
                "122a1dhha6cib5az4ihcqlh60ns2bi6rskdv875p94lbvj6wk2m2"))

(define rust-winreg-0.56.0
  (crate-source "winreg" "0.56.0"
                "046a5jpvc0yzr9c0wgik743k6yalr2f0bchy4c0nz7sazyh34vvx"))

(define rust-wio-0.2.2
  (crate-source "wio" "0.2.2"
                "199p404fp96w1f1c93bf1jrvaqwypxf3hmmldhww4jk4yhr9j4jx"))

(define rust-writeable-0.6.4
  (crate-source "writeable" "0.6.4"
                "1p3r4s4wbf3dksfpj3xyrn7id5p0f7r74mj6qx6ngjfd6cm2vn1s"))

(define rust-xmlwriter-0.1.0
  (crate-source "xmlwriter" "0.1.0"
                "1fg0ldmkgiis6hnxpi1c9gy7v23y0lpi824bp8yp12fi3r82lypc"))

(define rust-y4m-0.8.0
  (crate-source "y4m" "0.8.0"
                "0j24y2zf60lpxwd7kyg737hqfyqx16y32s0fjyi6fax6w4hlnnks"))

(define rust-yazi-0.2.1
  (crate-source "yazi" "0.2.1"
                "1dgv0dd0329dcbs57z2wj03daz8y1axgprw3pf5yf5jsbcjkh5z0"))

(define rust-yoke-derive-0.8.4
  (crate-source "yoke-derive" "0.8.4"
                "0wbdvvdv9birwxrr9ynxj0k7as0f0ci7ihhck34yi09nvgibv3pc"))

(define rust-zeno-0.3.3
  (crate-source "zeno" "0.3.3"
                "0915lg3b1qiixizic9kwj2bw42x35baxqvl9dn0m2plkj91drwvd"))

(define rust-zerocopy-0.8.63
  (crate-source "zerocopy" "0.8.63"
                "1n1fm40mq4adw83hvn56j6rhnph0lldccx11jq01l6863f7izzp5"))

(define rust-zerocopy-derive-0.8.63
  (crate-source "zerocopy-derive" "0.8.63"
                "0zqc4g3yf378dkbsr68h1jjx3n0d4k4zvnxf83bv8gr9hfnd6fl6"))

(define rust-zerofrom-derive-0.1.8
  (crate-source "zerofrom-derive" "0.1.8"
                "0jhdy4p9c6ja3dynsdck14g2iilq8ai5ch6nsi455x67ys1lcnzp"))

(define rust-zeroize-1.9.1
  (crate-source "zeroize" "1.9.1"
                "0yb8iykihpl3hfw5c4silw2lklpfxajkaa9yj1qw6jsy5hwq8c71"))

(define rust-zeroize-derive-1.5.0
  (crate-source "zeroize_derive" "1.5.0"
                "0a7kq8srk81pn23xqn7c9jw1jpnfy41ffn802x1zrqqgpdf6al1w"))

(define rust-zerotrie-0.2.5
  (crate-source "zerotrie" "0.2.5"
                "0gss16krjzk22m57dz5hkdjg99ibj6pa41qr68na7w1jpp1nk8jf"))

(define rust-zune-inflate-0.2.54
  (crate-source "zune-inflate" "0.2.54"
                "00kg24jh3zqa3i6rg6yksnb71bch9yi1casqydl00s7nw8pk7avk"))

(define rust-mockall-0.15.0
  (crate-source "mockall" "0.15.0"
                "12mgvvd7c9k2rs71cak3dknmpvnwnbyj1x3bx4jljcyfwggysv0s"))

(define rust-mockall-derive-0.15.0
  (crate-source "mockall_derive" "0.15.0"
                "1n3g84c6m7av8x2v1filfvlj7qdic17c46l61gnaw553x3xidzlw"))

(define rust-objc2-open-directory-0.3.2
  (crate-source "objc2-open-directory" "0.3.2"
                "0vb77yig142s54vrhlcq98ykv8qm82x2n1yzzqfj1xgd4z9bx0mv"))

(define rust-sysinfo-0.39.6
  (crate-source "sysinfo" "0.39.6"
                "1rk12gjbharifw5m80ag4fyi4by2y7m5vlp69wfbf5c98kwis1yj"))

(define rust-textwrap-0.16.4
  (crate-source "textwrap" "0.16.4"
                "0jfdxds0k50c3cy5a2s31l37lzp55r0iw75ry9vsb05w79navkvf"))

(define rust-thread-local-1.1.10
  (crate-source "thread_local" "1.1.10"
                "0w20g2pfdcp8pz3gds0bzksv6mxk802szca8qlr3701jdm69rn8s"))

(define rust-time-macros-0.2.32
  (crate-source "time-macros" "0.2.32"
                "11gdd3b81mj8i0h114qfjjzm8j2rz2mhr9byr0ksjbldli196s3y"))

(define rust-aes-0.9.4
  (crate-source "aes" "0.9.4"
                "1labw01pbfwqc8f62k01ppmmdq403si0ifk8ajs1bl20finw63zw"))

;; oo7 0.7.2+ 的 SecretImpl::retrieve 带 RetrieveOptions 参数，只有 ashpd
;; 0.14.1 起提供该签名；0.14.0 会报 E0050 / E0599 构建失败（issue #103）。

(define rust-async-lock-3.5.0
  (crate-source "async-lock" "3.5.0"
                "0vwz6v1hnvaq1lx6dgwnsbv9mby3b515m1h8amfx4yh01l5p0xh8"))

(define rust-blowfish-0.10.0
  (crate-source "blowfish" "0.10.0"
                "1652y7y7idaf2gg9agq40pd9xkkka0wfq1xy3cfyfdbvam33kkk2"))

(define rust-cargo-credential-0.4.11
  (crate-source "cargo-credential" "0.4.11"
                "0hjvda456cq0jyx2j7wh1spir0klm9sv9l10va8c0arv54145rsx"))

(define rust-ctutils-0.4.8
  (crate-source "ctutils" "0.4.8"
                "0ks7pq37idp67pdiwkm1dq6m65rlpb5xh5w7g998msh6gbfg86i6"))

(define rust-ecb-0.2.1
  (crate-source "ecb" "0.2.1"
                "1b213xmmrpd4yc9nsbl89rwqa0xd0cvk9p13fa3s1sv4wnrsiwi6"))

(define rust-foreign-types-0.3.2
  (crate-source "foreign-types" "0.3.2"
                "1cgk0vyd7r45cj769jym4a6s7vwshvd0z4bqrb92q1fwibmkkwzn"))

(define rust-foreign-types-shared-0.1.1
  (crate-source "foreign-types-shared" "0.1.1"
                "0jxgzd04ra4imjv8jgkmdq59kj8fsz6w4zxsbmlai34h26225c00"))

(define rust-formatx-0.4.2
  (crate-source "formatx" "0.4.2"
                "18r3abm18snqmc40q9mzqk32wx830517m3855rgxsvrx6114p7f5"))

(define rust-gettext-rs-0.8.0
  (crate-source "gettext-rs" "0.8.0"
                "100x1fc5k1hv89qipmd6maw67mkkpki31qcczbyiayq7ikxf7xcx"))

(define rust-gettext-sys-0.27.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gettext-sys" "0.27.0"
                "1187b4pw4jiwfnk3ws7n6izvnvcbir42j9mvq5y115mic127xajc"))

(define rust-hkdf-0.13.0
  (crate-source "hkdf" "0.13.0"
                "061halz93gjbshffck2xzrrz9rmkch95rvwn5ipqd2y6433jdaja"))

(define rust-hybrid-array-0.4.15
  (crate-source "hybrid-array" "0.4.15"
                "05wsyp2n5gyf49qk51mblj9qyb15aay74m6fwmf74mpv1pqn9y17"))

(define rust-inout-0.2.6
  (crate-source "inout" "0.2.6"
                "1ydvvz2v7pbgmaixjmhnbqf0a9mp84d6ngyx8bpkbhzzy09hqn1s"))

(define rust-itoa-1.0.19
  (crate-source "itoa" "1.0.19"
                "1m44ca6ihrapjhlfy1vn4zj207qyhizbv0c1iwgnr6ksc575gl9v"))

(define rust-js-sys-0.3.107
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "js-sys" "0.3.107"
                "0fjdb084avbdxqb6n14lzszwn91wg88npasfym7bz2q9ahhrvh4d"))

(define rust-locale-config-0.3.0
  (crate-source "locale_config" "0.3.0"
                "0d399alr1i7h7yji4vydbdbzd8hp0xaykr7h4rn3yj7l2rdw7lh8"))

(define rust-log-0.4.35
  (crate-source "log" "0.4.35"
                "0p002750b2hab9bnlxxrvk5g9dvyaf23kiy39s6wsi6s29nzh5ax"))

(define rust-md-5-0.11.0
  (crate-source "md-5" "0.11.0"
                "166yqj8b11pawpys7knnn77cr618cby2iywpp0dq4dh3b4gl9dk9"))

(define rust-num-threads-0.1.8
  (crate-source "num_threads" "0.1.8"
                "1m1743lc8mycn2hiaihgn9wjry9fws6ja5aipkhzjqb811acdg6a"))

(define rust-openssl-0.10.82
  (crate-source "openssl" "0.10.82"
                "18is34plw86lmkn6njxpd7mrvya2dmdkcv7yxfkxqsm5jhg13s2d"))

(define rust-openssl-macros-0.1.1
  (crate-source "openssl-macros" "0.1.1"
                "173xxvfc63rr5ybwqwylsir0vq6xsj4kxiv4hmg4c3vscdmncj59"))

(define rust-openssl-sys-0.9.118
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "openssl-sys" "0.9.118"
                "1bk07k72zm9116z3bw80sxw3fy4z7v5mblr9r3hzbflyxkb17i0r"))

(define rust-rtoolbox-0.0.6
  (crate-source "rtoolbox" "0.0.6"
                "17c16l2h8c671rmh8wacbk628jggnv0bwppzwv8555s6l49gw7ls"))

(define rust-socket2-0.6.5
  (crate-source "socket2" "0.6.5"
                "1m7diygswpvlpvrxd6ap169nxgax014jr8220nqlr3bzyb3y5lf3"))

(define rust-syn-3.0.10
  (crate-source "syn" "3.0.10"
                "0ygaz8ccgap0vb0faifk1xv1p2sayg490r038fab1c57lfzcrsaa"))

(define rust-temp-dir-0.1.16
  (crate-source "temp-dir" "0.1.16"
                "0r09qwiiqm8pk6inaqmmp0h6zjg9py6m1dkcwqgghv21x5cnf5w3"))

(define rust-tokio-stream-0.1.19
  (crate-source "tokio-stream" "0.1.19"
                "02s2ag7j40z8kx3yjy2g28l1wangawp3f1wlnwk7r99b105nzl53"))

(define rust-tracing-journald-0.3.2
  (crate-source "tracing-journald" "0.3.2"
                "1l1q4jpwq4jsls1pcjd0wr7djmknwx9w2aqy5dcn5ysv4knq2fid"))

(define rust-wasm-bindgen-0.2.130
  (crate-source "wasm-bindgen" "0.2.130"
                "071xi9mqha1vdrxsjgndjgcf0azkl8g5yahkn2qbiiynvla1q650"))

(define rust-wasm-bindgen-macro-0.2.130
  (crate-source "wasm-bindgen-macro" "0.2.130"
                "1ncfybmdiczbsjz8a257a13k8n7dnl15khvgjrkbzgcslc11m4vf"))

(define rust-wasm-bindgen-macro-support-0.2.130
  (crate-source "wasm-bindgen-macro-support" "0.2.130"
                "0fm58fh6gkhlmi15rhzvcgz35x5s6kkvi9ik3s1vsmg4h11bb91c"))

(define rust-wasm-bindgen-shared-0.2.130
  (crate-source "wasm-bindgen-shared" "0.2.130"
                "17iq85zyk1z7hq533c0apj5ix0y0ks35fbszxv31cl3jk0vrq7rv"))

(define rust-winnow-1.0.5
  (crate-source "winnow" "1.0.5"
                "1vvs4zmisyxxp1igpjpi87z26d6wl3q98shcvx68gazhklcr6fwc"))

(define rust-zbus-utils-6.1.0
  (crate-source "zbus_utils" "6.1.0"
                "1ivfwwc94f6ff00kc814gbljh3h23wiaxg25ihv1nccml8nyamdg"))

(define rust-zcheapstr-1.2.0
  (crate-source "zcheapstr" "1.2.0"
                "084rpjymhbqcb96rbp1a2lhvr2sng1pnvjx52m1h9gnfkrnii7wk"))

(define rust-zgvariant-2.0.0
  (crate-source "zgvariant" "2.0.0"
                "0h5jrh7mq62dwf66sdrkcwi826cr2icmvczkdv1b6rl2yn2yfxjm"))

(define rust-zgvariant-derive-2.0.0
  (crate-source "zgvariant_derive" "2.0.0"
                "1scnhgavx8fdssjs6g3l1qi5n13rk760h3x319qk8xq9nx5sjv5x"))

(define rust-pyo3-0.30.1
  (crate-source "pyo3" "0.30.1"
                "1r0d5vj3cq0v049876j92qs535ydpxsvj6mqhwa0vfqmi8xs3712"))

(define rust-pyo3-async-runtimes-0.30.0
  (crate-source "pyo3-async-runtimes" "0.30.0"
                "1z73hpgig1qjfr9fb1m3s3ql208njdls06cxkqvvdk0pg0f36xxq"))

(define rust-pyo3-build-config-0.30.1
  (crate-source "pyo3-build-config" "0.30.1"
                "0027wbdfv0i29j8sfbvsz905rjk1jm16l0l8hyd5ivnidlmhw4vh"))

(define rust-pyo3-ffi-0.30.1
  (crate-source "pyo3-ffi" "0.30.1"
                "1i6i0hm3qb2z1wb5zgb19wy9fnl4vbxybrsc5lhnsa2walygfzsy"))

(define rust-pyo3-macros-0.30.1
  (crate-source "pyo3-macros" "0.30.1"
                "0q0vd5d3q08xq5a42y246j9rki53vl9zffdnwc3q5fy7c9c2wvf4"))

(define rust-pyo3-macros-backend-0.30.1
  (crate-source "pyo3-macros-backend" "0.30.1"
                "16svl8w0gabsx43fxbdz1r209lgwl9y57lajxwm2mrradw39zf1q"))

(define rust-asn1-rs-0.7.2
  (crate-source "asn1-rs" "0.7.2"
                "1n6raa3ak53nhjk98m76vqf0lzwr6nw22p48ivgsbp2gmi83mx5p"))

(define rust-asn1-rs-derive-0.6.0
  (crate-source "asn1-rs-derive" "0.6.0"
                "0b7fpyjs2kyb2i922br5mbg8rml46rihr8qmcpdyj2a93sdy829i"))

(define rust-asn1-rs-impl-0.2.0
  (crate-source "asn1-rs-impl" "0.2.0"
                "1xv56m0wrwix4av3w86sih1nsa5g1dgfz135lz1qdznn5h60a63v"))

(define rust-axum-core-0.5.6
  (crate-source "axum-core" "0.5.6"
                "1lcjhxysnbc64rh21ag9m9fpiryd1iwcdh9mwxz1yadiswqqziq8"))

(define rust-der-parser-10.0.0
  (crate-source "der-parser" "10.0.0"
                "19n13gjidjcbj23ps6fww322zx8mz4kfs4cvsd6kqnjx84b51nh7"))

(define rust-error-code-3.4.0
  (crate-source "error-code" "3.4.0"
                "1dv1fs1h1zkgvpvck23cgw61jji3rysdm26579j5ldm8sjpl6lqb"))

(define rust-inotify-sys-0.1.8
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "inotify-sys" "0.1.8"
                "0zgkxmqa7wlsc348166rr9np4560rflzlcvsmf8xyg0i5h5zhcy0"))

(define rust-oid-registry-0.8.1
  (crate-source "oid-registry" "0.8.1"
                "1dxm6qkkkk4dq3ln1v83d80k8bvicm6mspsxrj3n06yy7pzhrx0j"))

(define rust-rusticata-macros-4.1.0
  (crate-source "rusticata-macros" "4.1.0"
                "0ch67lljmgl5pfrlb90bl5kkp2x6yby1qaxnpnd0p5g9xjkc9w7s"))

(define rust-sha2-0.11.0
  (crate-source "sha2" "0.11.0"
                "1x15x22c5yf54ac0np5bfqnq5x0hdw4wqzpi48zwn94ma0bsfss4"))

(define rust-x509-parser-0.18.1
  (crate-source "x509-parser" "0.18.1"
                "00jj31m702vxas7xs0vjn2863y7k4kp266w5q1ms0z85rrqhyfyl"))

(define rust-addr2line-0.22.0
  (crate-source "addr2line" "0.22.0"
                "0y66f1sa27i9kvmlh76ynk60rxfrmkba9ja8x527h32wdb206ibf"))

(define rust-aho-corasick-1.1.3
  (crate-source "aho-corasick" "1.1.3"
                "05mrpkvdgp5d20y2p989f187ry9diliijgwrs254fs9s1m1x6q4f"))

(define rust-anyhow-1.0.92
  (crate-source "anyhow" "1.0.92"
                "04xgvbdlgcfd80ahvgsk1dq9q4969ilj9n4xp62052nlsxk73wvl"))

(define rust-auto-impl-1.2.0
  (crate-source "auto_impl" "1.2.0"
                "0hmfcahj0vrnzq7rayk7r428zp54x9a8awgw6wil753pbvqz71rw"))

(define rust-autocfg-1.3.0
  (crate-source "autocfg" "1.3.0"
                "1c3njkfzpil03k92q0mij5y1pkhhfr4j3bf0h53bgl2vs85lsjqc"))

(define rust-backtrace-0.3.73
  (crate-source "backtrace" "0.3.73"
                "02iffg2pkg5nc36pgml8il7f77s138hhjw9f9l56v5zqlilk5hjw"))

(define rust-bitflags-2.5.0
  (crate-source "bitflags" "2.5.0"
                "1h91vdx1il069vdiiissj8ymzj130rbiic0dbs77yxjgjim9sjyg"))

(define rust-bytes-1.6.0
  (crate-source "bytes" "1.6.0"
                "1jf2awc1fywpk15m6pxay3wqcg65ararg9xi4b08vnszwiyy2kai"))

(define rust-cc-1.0.99
  (crate-source "cc" "1.0.99"
                "15gnhjiyl323b6lmm05sn8rasyckjqf4n2w7gym4y4j4zmki1icn"))

(define rust-chrono-0.4.38
  (crate-source "chrono" "0.4.38"
                "009l8vc5p8750vn02z30mblg4pv2qhkbfizhfwmzc6vpy5nr67x2"))

(define rust-chrono-humanize-0.2.3
  (crate-source "chrono-humanize" "0.2.3"
                "0fq25fcdqd7s39dx81hq123210q4lpcbjdz82jl2fy6jnkk2g5kr"))

(define rust-core-foundation-sys-0.8.6
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "core-foundation-sys" "0.8.6"
                "13w6sdf06r0hn7bx2b45zxsg1mm2phz34jikm6xc5qrbr6djpsh6"))

(define rust-dashmap-5.5.3
  (crate-source "dashmap" "5.5.3"
                "0miqnlxi501vfbv6mw5jbmzgnj0wjrch3p4abvpd59s9v30lg1wp"))

(define rust-deranged-0.3.11
  (crate-source "deranged" "0.3.11"
                "1d1ibqqnr5qdrpw8rclwrf1myn3wf0dygl04idf4j2s49ah6yaxl"))

(define rust-either-1.13.0
  (crate-source "either" "1.13.0"
                "1w2c1mybrd7vljyxk77y9f4w9dyjrmp3yp82mk7bcm8848fazcb0"))

(define rust-errno-0.3.9
  (crate-source "errno" "0.3.9"
                "1fi0m0493maq1jygcf1bya9cymz2pc1mqxj26bdv7yjd37v5qk2k"))

(define rust-futures-0.3.30
  (crate-source "futures" "0.3.30"
                "1c04g14bccmprwsvx2j9m2blhwrynq7vhl151lsvcv4gi0b6jp34"))

(define rust-futures-channel-0.3.30
  (crate-source "futures-channel" "0.3.30"
                "0y6b7xxqdjm9hlcjpakcg41qfl7lihf6gavk8fyqijsxhvbzgj7a"))

(define rust-futures-core-0.3.30
  (crate-source "futures-core" "0.3.30"
                "07aslayrn3lbggj54kci0ishmd1pr367fp7iks7adia1p05miinz"))

(define rust-futures-io-0.3.30
  (crate-source "futures-io" "0.3.30"
                "1hgh25isvsr4ybibywhr4dpys8mjnscw4wfxxwca70cn1gi26im4"))

(define rust-futures-macro-0.3.30
  (crate-source "futures-macro" "0.3.30"
                "1b49qh9d402y8nka4q6wvvj0c88qq91wbr192mdn5h54nzs0qxc7"))

(define rust-futures-sink-0.3.30
  (crate-source "futures-sink" "0.3.30"
                "1dag8xyyaya8n8mh8smx7x6w2dpmafg2din145v973a3hw7f1f4z"))

(define rust-futures-task-0.3.30
  (crate-source "futures-task" "0.3.30"
                "013h1724454hj8qczp8vvs10qfiqrxr937qsrv6rhii68ahlzn1q"))

(define rust-futures-util-0.3.30
  (crate-source "futures-util" "0.3.30"
                "0j0xqhcir1zf2dcbpd421kgw6wvsk0rpxflylcysn1rlp3g02r1x"))

(define rust-gimli-0.29.0
  (crate-source "gimli" "0.29.0"
                "1zgzprnjaawmg6zyic4f2q2hc39kdhn116qnkqpgvsasgc3x9v20"))

(define rust-h2-0.3.26
  (crate-source "h2" "0.3.26"
                "1s7msnfv7xprzs6xzfj5sg6p8bjcdpcqcmjjbkd345cyi1x55zl1"))

(define rust-http-0.2.12
  (crate-source "http" "0.2.12"
                "1w81s4bcbmcj9bjp7mllm8jlz6b31wzvirz8bgpzbqkpwmbvn730"))

(define rust-http-body-0.4.6
  (crate-source "http-body" "0.4.6"
                "1lmyjfk6bqk6k9gkn1dxq770sb78pqbqshga241hr5p995bb5skw"))

(define rust-httparse-1.9.4
  (crate-source "httparse" "1.9.4"
                "1nc2s1pziq5ncl39xm7ybdhpnw5xsm505smqirr0py2v2550pk0g"))

(define rust-hyper-0.14.29
  (crate-source "hyper" "0.14.29"
                "0csbcdsnffb2fwvp12m51m0kzvnmvxn781s31li1la09y7icsqgk"))

(define rust-hyper-tls-0.5.0
  (crate-source "hyper-tls" "0.5.0"
                "01crgy13102iagakf6q4mb75dprzr7ps1gj0l5hxm1cvm7gks66n"))

(define rust-idna-0.5.0
  (crate-source "idna" "0.5.0"
                "1xhjrcjqq0l5bpzvdgylvpkgk94panxgsirzhjnnqfdgc4a9nkb3"))

(define rust-indexmap-2.2.6
  (crate-source "indexmap" "2.2.6"
                "09hgwi2ig0wyj5rjziia76zmhgfj95k0jb4ic3iiawm4vlavg3qn"))

(define rust-itertools-0.5.10
  (crate-source "itertools" "0.5.10"
                "1z4lyrakgynvhylya72qb3vizmxmd62whjmg4r8k01d4inbxccs8"))

(define rust-itoa-1.0.11
  (crate-source "itoa" "1.0.11"
                "0nv9cqjwzr3q58qz84dcz63ggc54yhf1yqar1m858m1kfd4g3wa9"))

(define rust-js-sys-0.3.69
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "js-sys" "0.3.69"
                "0v99rz97asnzapb0jsc3jjhvxpfxr7h7qd97yqyrf9i7viimbh99"))

(define rust-libc-0.2.155
  (crate-source "libc" "0.2.155"
                "0z44c53z54znna8n322k5iwg80arxxpdzjj5260pxxzc9a58icwp"))

(define rust-linux-raw-sys-0.4.14
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "linux-raw-sys" "0.4.14"
                "12gsjgbhhjwywpqcrizv80vrp7p7grsz5laqq773i33wphjsxcvq"))

(define rust-lock-api-0.4.12
  (crate-source "lock_api" "0.4.12"
                "05qvxa6g27yyva25a5ghsg85apdxkvr77yhkyhapj6r8vnf8pbq7"))

(define rust-log-0.4.21
  (crate-source "log" "0.4.21"
                "074hldq1q8rlzq2s2qa8f25hj4s3gpw71w64vdwzjd01a4g8rvch"))

(define rust-lsp-types-0.94.1
  (crate-source "lsp-types" "0.94.1"
                "18aym1qfgyaf9f9504yz911gssck5rv190izzr3hdqbal12gssy6"))

(define rust-memchr-2.7.4
  (crate-source "memchr" "2.7.4"
                "18z32bhxrax0fnjikv475z7ii718hq457qwmaryixfxsl2qrmjkq"))

(define rust-miniz-oxide-0.7.4
  (crate-source "miniz_oxide" "0.7.4"
                "024wv14aa75cvik7005s5y2nfc8zfidddbd7g55g7sjgnzfl18mq"))

(define rust-native-tls-0.2.12
  (crate-source "native-tls" "0.2.12"
                "0rkl65z70n7sy4d5w0qa99klg1hr43wx6kcprk4d2n9xr2r4wqd8"))

(define rust-num-conv-0.1.0
  (crate-source "num-conv" "0.1.0"
                "1ndiyg82q73783jq18isi71a7mjh56wxrk52rlvyx0mi5z9ibmai"))

(define rust-num-cpus-1.16.0
  (crate-source "num_cpus" "1.16.0"
                "0hra6ihpnh06dvfvz9ipscys0xfqa9ca9hzp384d5m02ssvgqqa1"))

(define rust-object-0.36.0
  (crate-source "object" "0.36.0"
                "0d3l415005kqs1xamy7va1vnyiyh55x7d78mpd531pzrr0gzwvap"))

(define rust-once-cell-1.19.0
  (crate-source "once_cell" "1.19.0"
                "14kvw7px5z96dk4dwdm1r9cqhhy2cyj1l5n5b29mynbb8yr15nrz"))

(define rust-openssl-0.10.64
  (crate-source "openssl" "0.10.64"
                "07vb455yh08qh3n493ssw1qsa3zg3zfj438kk2180453hq94i84m"))

(define rust-openssl-sys-0.9.102
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "openssl-sys" "0.9.102"
                "18jzni7xzdcqwf9r8kp6j46abrxqn82dvc2ylf9kij7varyn75y5"))

(define rust-parking-lot-0.12.3
  (crate-source "parking_lot" "0.12.3"
                "09ws9g6245iiq8z975h8ycf818a66q3c6zv4b5h8skpm7hc1igzi"))

(define rust-parking-lot-core-0.9.10
  (crate-source "parking_lot_core" "0.9.10"
                "1y3cf9ld9ijf7i4igwzffcn0xl16dxyn4c5bwgjck1dkgabiyh0y"))

(define rust-pin-project-1.1.5
  (crate-source "pin-project" "1.1.5"
                "1cxl146x0q7lawp0m1826wsgj8mmmfs6ja8q7m6f7ff5j6vl7gxn"))

(define rust-pin-project-internal-1.1.5
  (crate-source "pin-project-internal" "1.1.5"
                "0r9r4ivwiyqf45sv6b30l1dx282lxaax2f6gl84jwa3q590s8f1g"))

(define rust-pkg-config-0.3.30
  (crate-source "pkg-config" "0.3.30"
                "1v07557dj1sa0aly9c90wsygc0i8xv5vnmyv0g94lpkvj8qb4cfj"))

(define rust-proc-macro2-1.0.86
  (crate-source "proc-macro2" "1.0.86"
                "0xrv22p8lqlfdf1w0pj4si8n2ws4aw0kilmziwf0vpv5ys6rwway"))

(define rust-redox-syscall-0.5.2
  (crate-source "redox_syscall" "0.5.2"
                "1zg03n8rjbqnnbzp5nvai2pjgzxf7cw42hpcamgh8mj4y77zhb68"))

(define rust-regex-1.10.5
  (crate-source "regex" "1.10.5"
                "0zsiqk2sxc1kd46qw0yp87s2a14ialwyxinpl0k266ddkm1i64mr"))

(define rust-regex-automata-0.4.7
  (crate-source "regex-automata" "0.4.7"
                "1pwjdi4jckpbaivpl6x4v5g4crb37zr2wac93wlfsbzgqn6gbjiq"))

(define rust-regex-syntax-0.8.4
  (crate-source "regex-syntax" "0.8.4"
                "16r0kjy20vx33dr4mhasj5l1f87czas714x2fz6zl0f8wwxa0rks"))

(define rust-reqwest-0.11.27
  (crate-source "reqwest" "0.11.27"
                "0qjary4hpplpgdi62d2m0xvbn6lnzckwffm0rgkm2x51023m6ryx"))

(define rust-rustc-demangle-0.1.24
  (crate-source "rustc-demangle" "0.1.24"
                "07zysaafgrkzy2rjgwqdj2a8qdpsm6zv6f5pgpk9x0lm40z9b6vi"))

(define rust-rustix-0.38.34
  (crate-source "rustix" "0.38.34"
                "03vkqa2ism7q56rkifyy8mns0wwqrk70f4i4fd53r97p8b05xp3h"))

(define rust-rustls-pemfile-1.0.4
  (crate-source "rustls-pemfile" "1.0.4"
                "1324n5bcns0rnw6vywr5agff3rwfvzphi7rmbyzwnv6glkhclx0w"))

(define rust-ryu-1.0.18
  (crate-source "ryu" "1.0.18"
                "17xx2s8j1lln7iackzd9p0sv546vjq71i779gphjq923vjh5pjzk"))

(define rust-schannel-0.1.23
  (crate-source "schannel" "0.1.23"
                "0d1m156bsjrws6xzzr1wyfyih9i22mb2csb5pc5kmkrvci2ibjgv"))

(define rust-security-framework-2.11.0
  (crate-source "security-framework" "2.11.0"
                "1h0ipvv8wi9wvhad0a9w7jpmb189jng4jhfgnp6vl1lps0zp49y6"))

(define rust-security-framework-sys-2.11.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "security-framework-sys" "2.11.0"
                "1mq7ykz3fi0ba55aj4afz24v9qvwdpkbjiirb197f8h5pnxkcy9i"))

(define rust-semver-rs-0.2.0
  (crate-source "semver_rs" "0.2.0"
                "11i58yfy3909ksp6njv42bfa0yqwynz581rkpgnbbrbjp6mf354m"))

(define rust-serde-1.0.203
  (crate-source "serde" "1.0.203"
                "1500ghq198n6py5anvz5qbqagd9h1hq04f4qpsvjzrvix56snlvj"))

(define rust-serde-derive-1.0.203
  (crate-source "serde_derive" "1.0.203"
                "1fmmqmfza3mwxb1v80737dj01gznrh8mhgqgylkndx5npq7bq32h"))

(define rust-serde-json-1.0.117
  (crate-source "serde_json" "1.0.117"
                "1hxziifjlc0kn1cci9d4crmjc7qwnfi20lxwyj9lzca2c7m84la5"))

(define rust-serde-repr-0.1.19
  (crate-source "serde_repr" "0.1.19"
                "1sb4cplc33z86pzlx38234xr141wr3cmviqgssiadisgl8dlar3c"))

(define rust-signal-hook-registry-1.4.2
  (crate-source "signal-hook-registry" "1.4.2"
                "1cb5akgq8ajnd5spyn587srvs4n26ryq0p78nswffwhv46sf1sd9"))

(define rust-slab-0.4.9
  (crate-source "slab" "0.4.9"
                "0rxvsgir0qw5lkycrqgb1cxsvxzjv9bmx73bk5y42svnzfba94lg"))

(define rust-syn-2.0.87
  (crate-source "syn" "2.0.87"
                "0bd3mfcswvn4jkrp7ich5kk58kmpph8412yxd36nsfnh8vilrai5"))

(define rust-sync-wrapper-0.1.2
  (crate-source "sync_wrapper" "0.1.2"
                "0q01lyj0gr9a93n10nxsn8lwbzq97jqd6b768x17c8f7v7gccir0"))

(define rust-system-configuration-0.5.1
  (crate-source "system-configuration" "0.5.1"
                "1rz0r30xn7fiyqay2dvzfy56cvaa3km74hnbz2d72p97bkf3lfms"))

(define rust-system-configuration-sys-0.5.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "system-configuration-sys" "0.5.0"
                "1jckxvdr37bay3i9v52izgy52dg690x5xfg3hd394sv2xf4b2px7"))

(define rust-thiserror-1.0.68
  (crate-source "thiserror" "1.0.68"
                "14m8zrzcgwczrnpd1qpsz3qrspfcw69m4s1rccc9gfqbh3f9kp82"))

(define rust-thiserror-impl-1.0.68
  (crate-source "thiserror-impl" "1.0.68"
                "0zjckd8jp6q0db1l8vc85bbcxqzv3sianpx4v29jfkgnlv4ixim7"))

(define rust-time-0.3.36
  (crate-source "time" "0.3.36"
                "11g8hdpahgrf1wwl2rpsg5nxq3aj7ri6xr672v4qcij6cgjqizax"))

(define rust-time-core-0.1.2
  (crate-source "time-core" "0.1.2"
                "1wx3qizcihw6z151hywfzzyd1y5dl804ydyxci6qm07vbakpr4pg"))

(define rust-time-macros-0.2.18
  (crate-source "time-macros" "0.2.18"
                "1kqwxvfh2jkpg38fy673d6danh1bhcmmbsmffww3mphgail2l99z"))

(define rust-tinyvec-1.6.0
  (crate-source "tinyvec" "1.6.0"
                "0l6bl2h62a5m44jdnpn7lmj14rd44via8180i7121fvm73mmrk47"))

(define rust-tokio-1.38.0
  (crate-source "tokio" "1.38.0"
                "0jjsb2c9dqi93yij3rqzsh9bk0z3qyasmw1n8qkny3d8lw14lkxs"))

(define rust-tokio-macros-2.3.0
  (crate-source "tokio-macros" "2.3.0"
                "16nkan0x9b62hnqmjqcyd71j1mgpda2sv7gfm2mvbm39l2cfjnjz"))

(define rust-tokio-native-tls-0.3.1
  (crate-source "tokio-native-tls" "0.3.1"
                "1wkfg6zn85zckmv4im7mv20ca6b1vmlib5xwz9p7g19wjfmpdbmv"))

(define rust-tokio-util-0.7.11
  (crate-source "tokio-util" "0.7.11"
                "1qcz30db6m8lxkl61b3nic4bim1symi636nhbb3rmi3i6xxv9xlw"))

(define rust-tower-0.4.13
  (crate-source "tower" "0.4.13"
                "073wncyqav4sak1p755hf6vl66njgfc1z1g1di9rxx3cvvh9pymq"))

(define rust-tower-layer-0.3.2
  (crate-source "tower-layer" "0.3.2"
                "1l7i17k9vlssrdg4s3b0ia5jjkmmxsvv8s9y9ih0jfi8ssz8s362"))

(define rust-tower-lsp-0.20.0
  (crate-source "tower-lsp" "0.20.0"
                "0245266rj84zgd4wv6nsnxcq7nkydqblrhxkv4l7cqm6ahmhbfnl"))

(define rust-tower-lsp-macros-0.9.0
  (crate-source "tower-lsp-macros" "0.9.0"
                "1yi2ahsndbb1xkw05dx95237bq9lq26i0h7ly8klp6hb9qnr1zc4"))

(define rust-tower-service-0.3.2
  (crate-source "tower-service" "0.3.2"
                "0lmfzmmvid2yp2l36mbavhmqgsvzqf7r2wiwz73ml4xmwaf1rg5n"))

(define rust-tracing-0.1.40
  (crate-source "tracing" "0.1.40"
                "1vv48dac9zgj9650pg2b4d0j3w6f3x9gbggf43scq5hrlysklln3"))

(define rust-tracing-attributes-0.1.27
  (crate-source "tracing-attributes" "0.1.27"
                "1rvb5dn9z6d0xdj14r403z0af0bbaqhg02hq4jc97g5wds6lqw1l"))

(define rust-tracing-core-0.1.32
  (crate-source "tracing-core" "0.1.32"
                "0m5aglin3cdwxpvbg6kz0r9r0k31j48n0kcfwsp6l49z26k3svf0"))

(define rust-tree-sitter-0.22.6
  (crate-source "tree-sitter" "0.22.6"
                "1jkda5n43m7cxmx2h7l20zxc74nf9v1wpm66gvgxrm5drscw8z6z"))

(define rust-tree-sitter-json-0.21.0
  (crate-source "tree-sitter-json" "0.21.0"
                "1nq57g9508fzpzicxwrb05mch4w12pg3spsassvp8pf3fg5pswsv"))

(define rust-unicase-2.8.0
  (crate-source "unicase" "2.8.0"
                "1pznbipizi6yg481167c9mp0xgn1s4cv379pnr9zhmzihf0bclby"))

(define rust-unicode-bidi-0.3.15
  (crate-source "unicode-bidi" "0.3.15"
                "0xcdxm7h0ydyprwpcbh436rbs6s6lph7f3gr527lzgv6lw053y88"))

(define rust-unicode-ident-1.0.12
  (crate-source "unicode-ident" "1.0.12"
                "0jzf1znfpb2gx8nr8mvmyqs1crnv79l57nxnbiszc7xf7ynbjm1k"))

(define rust-unicode-normalization-0.1.23
  (crate-source "unicode-normalization" "0.1.23"
                "1x81a50h2zxigj74b9bqjsirxxbyhmis54kg600xj213vf31cvd5"))

(define rust-url-2.5.2
  (crate-source "url" "2.5.2"
                "0v2dx50mx7xzl9454cl5qmpjnhkbahmn59gd3apyipbgyyylsy12"))

(define rust-wasm-bindgen-0.2.92
  (crate-source "wasm-bindgen" "0.2.92"
                "1a4mcw13nsk3fr8fxjzf9kk1wj88xkfsmnm0pjraw01ryqfm7qjb"))

(define rust-wasm-bindgen-backend-0.2.92
  (crate-source "wasm-bindgen-backend" "0.2.92"
                "1nj7wxbi49f0rw9d44rjzms26xlw6r76b2mrggx8jfbdjrxphkb1"))

(define rust-wasm-bindgen-futures-0.4.42
  (crate-source "wasm-bindgen-futures" "0.4.42"
                "1h322zjvpjllcpj7dahfxjsv6inkr6y0baw7nkdwivr1c4v19g3n"))

(define rust-wasm-bindgen-macro-0.2.92
  (crate-source "wasm-bindgen-macro" "0.2.92"
                "09npa1srjjabd6nfph5yc03jb26sycjlxhy0c2a1pdrpx4yq5y51"))

(define rust-wasm-bindgen-macro-support-0.2.92
  (crate-source "wasm-bindgen-macro-support" "0.2.92"
                "1dqv2xs8zcyw4kjgzj84bknp2h76phmsb3n7j6hn396h4ssifkz9"))

(define rust-wasm-bindgen-shared-0.2.92
  (crate-source "wasm-bindgen-shared" "0.2.92"
                "15kyavsrna2cvy30kg03va257fraf9x00ny554vxngvpyaa0q6dg"))

(define rust-web-sys-0.3.69
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "web-sys" "0.3.69"
                "1vqkxk935xa8zcnsi4bd88sb267ly2i24xl1yiq26d1n32hskbvp"))

(define rust-windows-aarch64-gnullvm-0.52.5
  (crate-source "windows_aarch64_gnullvm" "0.52.5"
                "0qrjimbj67nnyn7zqy15mzzmqg0mn5gsr2yciqjxm3cb3vbyx23h"))

(define rust-windows-aarch64-msvc-0.52.5
  (crate-source "windows_aarch64_msvc" "0.52.5"
                "1dmga8kqlmln2ibckk6mxc9n59vdg8ziqa2zr8awcl720hazv1cr"))

(define rust-windows-i686-gnu-0.52.5
  (crate-source "windows_i686_gnu" "0.52.5"
                "0w4np3l6qwlra9s2xpflqrs60qk1pz6ahhn91rr74lvdy4y0gfl8"))

(define rust-windows-i686-gnullvm-0.52.5
  (crate-source "windows_i686_gnullvm" "0.52.5"
                "1s9f4gff0cixd86mw3n63rpmsm4pmr4ffndl6s7qa2h35492dx47"))

(define rust-windows-i686-msvc-0.52.5
  (crate-source "windows_i686_msvc" "0.52.5"
                "1gw7fklxywgpnwbwg43alb4hm0qjmx72hqrlwy5nanrxs7rjng6v"))

(define rust-windows-targets-0.52.5
  (crate-source "windows-targets" "0.52.5"
                "1sz7jrnkygmmlj1ia8fk85wbyil450kq5qkh5qh9sh2rcnj161vg"))

(define rust-windows-x86-64-gnu-0.52.5
  (crate-source "windows_x86_64_gnu" "0.52.5"
                "1n8p2mcf3lw6300k77a0knksssmgwb9hynl793mhkzyydgvlchjf"))

(define rust-windows-x86-64-gnullvm-0.52.5
  (crate-source "windows_x86_64_gnullvm" "0.52.5"
                "15n56jrh4s5bz66zimavr1rmcaw6wa306myrvmbc6rydhbj9h8l5"))

(define rust-windows-x86-64-msvc-0.52.5
  (crate-source "windows_x86_64_msvc" "0.52.5"
                "1w1bn24ap8dp9i85s8mlg8cim2bl2368bd6qyvm0xzqvzmdpxi5y"))

(define rust-winreg-0.50.0
  (crate-source "winreg" "0.50.0"
                "1cddmp929k882mdh6i9f2as848f13qqna6czwsqzkh1pqnr5fkjj"))

(define rust-faster-hex-0.10.1
  (crate-source "faster-hex" "0.10.1"
                "1va32nj4ynyqd75w7srshy0anan75y2nplgs0rlgc44ckpgrp0q4"))

(define rust-http-1.4.2
  (crate-source "http" "1.4.2"
                "09b4p8fiivkg7wm0b59fyrn1jkm7px298ci7zb9igz6n647gaw39"))

(define rust-hyper-1.10.1
  (crate-source "hyper" "1.10.1"
                "1624nwrh1ci34psqcl3q8q266kha8kd6fmqjj14qck49l59iqa2m"))

(define rust-prodash-31.0.1
  (crate-source "prodash" "31.0.1"
                "19fb1a3bcs0n64zqqnlmkdbv7iryn7cfgj0afsimlz1451sdhlng"))

(define rust-rsqlite-vfs-0.1.1
  (crate-source "rsqlite-vfs" "0.1.1"
                "0b0rrh8qpi0gx5whhr9w7b7yqdrwz8hwdx9x211blzwavzj9l765"))

(define rust-sqlite-wasm-rs-0.5.5
  (crate-source "sqlite-wasm-rs" "0.5.5"
                "0xax662vn9vi9zmnrwqbbmjbjylczaxkn1fhrvhxfd96m06zqgnw"))

(define rust-ashpd-0.14.2
  (crate-source "ashpd" "0.14.2"
                "19czrzawp1xp7g3gz5bc32vhfm5kz0f4gbk8m283mg3z7pyaxkdj"))

(define rust-bumpalo-3.20.4
  (crate-source "bumpalo" "3.20.4"
                "1nrq69ym33pmydashsxw1447a0r3v1q87drch9xzpchyzmkcz847"))

(define rust-bytes-1.12.2
  (crate-source "bytes" "1.12.2"
                "0z6xjs7a66qmhag9nlvv8m4wnk370c8cg8l4qqr8fbay06yzwvbp"))

(define rust-cc-1.11.2
  (crate-source "cc" "1.11.2"
                "0i8xv6psbly5zn2vpmv283cnl402jwlw3x6gjmx5r92lh4z9xvrk"))

(define rust-clap-4.6.8
  (crate-source "clap" "4.6.8"
                "0jnd0ilrh7yx5vlxjrnzanfm0lgad6p852wrsvc6j0kxb1w088xc"))

(define rust-clap-derive-4.6.8
  (crate-source "clap_derive" "4.6.8"
                "0yknfahwc1bkz618rhzqpkgadaiawwa4lwpk5658ppf25a6rsp49"))

(define rust-clap-lex-1.1.2
  (crate-source "clap_lex" "1.1.2"
                "0y9asv286gc92n02i11f5h15h91ljizjx4cz3j5dz8dkfqw1p4p0"))

(define rust-const-oid-0.10.3
  (crate-source "const-oid" "0.10.3"
                "16is3l224m0m7lc2zqhmnfhv8mljkv1274v8k6hj32imhjld95dy"))

(define rust-errno-0.3.15
  (crate-source "errno" "0.3.15"
                "0xj7g0gdrgylxchyzxpfvvb5322j87zbhgal3pjr1fyfyiw6wpg3"))

(define rust-mio-1.2.5
  (crate-source "mio" "1.2.5"
                "0jlwrib8a3yp5h4j9s8z6qyh9k50lp8fjh38rmrsbc027y81lli0"))

(define rust-regex-1.13.2
  (crate-source "regex" "1.13.2"
                "0mq8jm4w2by1xsxwh8s04xqqyamzj4bn0khvm99yf4lccc7ay1wq"))

(define rust-regex-automata-0.4.19
  (crate-source "regex-automata" "0.4.19"
                "0n0i8kyv1lbpvb1i6a5x7mrybaml5q8p680s19m50mzlgpq0xmj1"))

(define rust-regex-syntax-0.8.12
  (crate-source "regex-syntax" "0.8.12"
                "1xplhpgv7827jixdkhh17y899s8irsh5hwmrrb1y9898d9p080nr"))

(define rust-rpassword-7.5.5
  (crate-source "rpassword" "7.5.5"
                "0r04pvgl73dvmd4jm44l7m58bqf6hls3szzi3zv8sqab63cwb8hz"))

(define rust-smallvec-1.16.6
  (crate-source "smallvec" "1.16.6"
                "0nbvgy2346gisl3kj8hh2dxvplhgzysx2mgcj2frbpnm6ljm8i1j"))

(define rust-target-lexicon-0.13.6
  (crate-source "target-lexicon" "0.13.6"
                "1nliw82yf6wixhv7pqkdhrrjhsxx01kcb00nv6r89ymblbipni4c"))

(define rust-uuid-1.29.3
  (crate-source "uuid" "1.29.3"
                "0r1v5bh3xrdqgrywfmg9yqplyjm018a5gs0345qvvx52zxfv251w"))

(define rust-zbus-6.3.0
  (crate-source "zbus" "6.3.0"
                "1r40ynds0b86mfxyb1gqyywyzkdjp8d46qnrpvm7r4i31dsawjkb"))

(define rust-zbus-macros-6.3.0
  (crate-source "zbus_macros" "6.3.0"
                "0ac5ddzd38b4vy6kdp8kxm5fb1nsa0pqc0i9rdpw2igix95xvj9p"))

(define rust-zeroize-1.9.2
  (crate-source "zeroize" "1.9.2"
                "1an5zxp4cnc9gz1zyygxylndsmvmkzagqjndlkma3aq5925gzk45"))

(define rust-zruntime-0.2.3
  (crate-source "zruntime" "0.2.3"
                "0wmw1rgivpaljiq7hi43vi08rzh8jmvrcyqgldsh8xi1ypa5asnf"))

(define rust-arc-swap-1.9.5
  (crate-source "arc-swap" "1.9.5"
                "199jy040f53mq2a2mr13i2l8vjqa68yv781p7pl6v7r0a5fjp8l4"))

(define rust-form-urlencoded-1.2.3
  (crate-source "form_urlencoded" "1.2.3"
                "0vph40jb1qvkvl52aigslr0hvbg1dhiwdwaxg48i5yxgkqcqk95g"))

(define rust-unicode-normalization-0.1.26
  (crate-source "unicode-normalization" "0.1.26"
                "0pd8b0kx8kf0zkfzhr1xn3q5kfwwgsn07q8ykaxb722j7nq3zkbm"))

(define rust-url-2.5.9
  (crate-source "url" "2.5.9"
                "06ivkcv3ljdrp34vlr8n2byyzk7m43q4r3g8ggqhwb5lgd0d437h"))

(define rust-axum-0.8.9
  (crate-source "axum" "0.8.9"
                "146df5x8dhczm1sp939gr3839220wl6rxc1k65bzc450z72ridii"))

(define rust-http-body-util-0.1.5
  (crate-source "http-body-util" "0.1.5"
                "07773iilap808wjp6vywlq15zkgwnswqzrv270zxvg2z9biry5i3"))

(define rust-serde-path-to-error-0.1.20
  (crate-source "serde_path_to_error" "0.1.20"
                "0mxls44p2ycmnxh03zpnlxxygq42w61ws7ir7r0ba6rp5s1gza8h"))

(define rust-aes-0.9.1
  (crate-source "aes" "0.9.1"
                "0f71l2rwx3jdghbrgvjppz2x1jcfvpzx8rn40r2idjf4xbm7dz7i"))

(define rust-alloc-no-stdlib-2.0.4
  (crate-source "alloc-no-stdlib" "2.0.4"
                "1cy6r2sfv5y5cigv86vms7n5nlwhx1rbyxwcraqnmm1rxiib2yyc"))

(define rust-alloc-stdlib-0.2.2
  (crate-source "alloc-stdlib" "0.2.2"
                "1kkfbld20ab4165p29v172h8g0wvq8i06z8vnng14whw0isq5ywl"))

(define rust-allsorts-0.17.0
  (crate-source "allsorts" "0.17.0"
                "0dnb5zc9bnmz2azkz7v9nvw0y20yb0sg3sgj16jqnbvi4mf57dc3"))

(define rust-alsa-0.9.1
  (crate-source "alsa" "0.9.1"
                "0hvxc447bsynyhzhmznw6w2kwbid83p712dls4h1x8w3pavp4xgd"))

(define rust-alsa-sys-0.3.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "alsa-sys" "0.3.1"
                "09qmmnpmlcj23zcgx2xsi4phcgm5i02g9xaf801y7i067mkfx3yv"))

(define rust-ar-archive-writer-0.5.1
  (crate-source "ar_archive_writer" "0.5.1"
                "02rlgsw6k2dh3dk616qyrsl939fwznns1cvf9x0jghmrcfxkpfby"))

(define rust-arbitrary-1.4.2
  (crate-source "arbitrary" "1.4.2"
                "1wcbi4x7i3lzcrkjda4810nqv03lpmvfhb0a85xrq1mbqjikdl63"))

(define rust-atomic-refcell-0.1.14
  (crate-source "atomic_refcell" "0.1.14"
                "193ijlkf4lyi7mpds3izvyn9p06dw31yd5injh2l5zxyg5rj5r11"))

(define rust-avif-serialize-0.8.8
  (crate-source "avif-serialize" "0.8.8"
                "0gd5hr9vd2rkf9gn60f39rham6lzn8a4cdy0p57ihrxx0zq84l1p"))

(define rust-bincode-2.0.1
  (crate-source "bincode" "2.0.1"
                "0h5pxp3dqkigjwy926a03sl69n9wv7aq4142a20kw9lhn3bzbsin"))

(define rust-bit-set-0.10.0
  (crate-source "bit-set" "0.10.0"
                "0z8ag0syljqc5i3px4dv4j6jd19xh995pg4yvc4hy1n3dj92zv09"))

(define rust-bitreader-0.3.11
  (crate-source "bitreader" "0.3.11"
                "0rn010p46g7fv08la915yq4q1vjfpgz8baf3bdv6rmb3w6qmjrc8"))

(define rust-bon-3.10.0
  (crate-source "bon" "3.10.0"
                "1ilcrp7krkyrrak1jl9v8jvgkhxw29aa4n44740759kdlsaaqgwy"))

(define rust-bon-macros-3.10.0
  (crate-source "bon-macros" "3.10.0"
                "1xgbxfbvl7cbcc0xjffhjafrpbnh9k5v8q2w9ivy9504mmhljrfl"))

(define rust-borsh-1.5.7
  (crate-source "borsh" "1.5.7"
                "1kikljm5yr3l9qsw5xvdccragxj4445s4s3fqsgy6hmmipwld1md"))

(define rust-brotli-decompressor-5.0.0
  (crate-source "brotli-decompressor" "5.0.0"
                "00yyswj1rj20ma4wr4wcci4r9ywlgvxa87nqsv5rik5y588vhjw7"))

(define rust-built-0.8.0
  (crate-source "built" "0.8.0"
                "0r5f08lpjsr6j5ajkbmd0ymfmajpq8ddbfvi8ji8rx48y88qzbgl"))

(define rust-cc-1.4.5
  (crate-source "cc" "1.4.5"
                "102dznr5n781pj0shcjncv6pdi9fanai38gpiphzlm551ivc4ph0"))

(define rust-cfg-expr-0.17.2
  (crate-source "cfg-expr" "0.17.2"
                "12a7zr6ff4i6mfwcv711dll0w5pr3dw1lvkaf4c4a66i1gjacjwd"))

(define rust-claxon-0.4.3
  (crate-source "claxon" "0.4.3"
                "1206mxvw833ysg10029apcsjjwly8zmsvksgza5cm7ma4ikzbysb"))

(define rust-command-group-5.0.1
  (crate-source "command-group" "5.0.1"
                "02glrkp0r79r7dfzidsq4hzfmcyg48q1mhj4izask4h3an3sg3x6"))

(define rust-corcovado-0.5.29
  (crate-source "corcovado" "0.5.29"
                "0hcpi0wxz6y48qxlki3n8cwq26v6xhfmdiq16p6ilp40a5g6kflw"))

(define rust-coreaudio-rs-0.11.3
  (crate-source "coreaudio-rs" "0.11.3"
                "1kmssby4rqhv2iq1a8zmaav5p3bl40qs0wah9zv65ikr5lbpf41j"))

(define rust-coreaudio-sys-0.2.17
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "coreaudio-sys" "0.2.17"
                "1dk4k2agjkn9ldhi9v5wjljqjjhzflx6zbrb3a9nybg6cxh7mv6f"))

(define rust-cpal-0.15.3
  (crate-source "cpal" "0.15.3"
                "0yd7d51kcf8ml0bfkjrac12zgfjzk21wa97maxg0fhzpr03sngc7"))

(define rust-cranelift-assembler-x64-0.134.3
  (crate-source "cranelift-assembler-x64" "0.134.3"
                "0b8b8mwh6c8aa0xqf8qgnl6zl652a479c70yxc5cfvd5nwrvslnm"))

(define rust-cranelift-assembler-x64-meta-0.134.3
  (crate-source "cranelift-assembler-x64-meta" "0.134.3"
                "1pcl8pfgxph9kxm1cls4dlaxyzd7dhjimapn60rrw9r2qbj813h7"))

(define rust-cranelift-bforest-0.134.3
  (crate-source "cranelift-bforest" "0.134.3"
                "0zkk65yjz103k4sd2s0s17kh7m1l0inpp9ii7ihjsmnk99fy2342"))

(define rust-cranelift-bitset-0.134.3
  (crate-source "cranelift-bitset" "0.134.3"
                "1cwapw3c3l6p62hlylpwl0rvnfbhyabpzqnr51cjhvdqsiisbg31"))

(define rust-cranelift-codegen-0.134.3
  (crate-source "cranelift-codegen" "0.134.3"
                "16llh74vjm77i9kyj3bzgg6rl564pmzw1dfmb0k9azdm1xy4p7vh"))

(define rust-cranelift-codegen-meta-0.134.3
  (crate-source "cranelift-codegen-meta" "0.134.3"
                "07ifa6j0rx27dvsxd7l9mawq1yikinbaaf8gklfssapnba8whgch"))

(define rust-cranelift-codegen-shared-0.134.3
  (crate-source "cranelift-codegen-shared" "0.134.3"
                "0s8l9596jrzdbdq6car6hf8g1r3a908m61db97yz6jby496df8h5"))

(define rust-cranelift-control-0.134.3
  (crate-source "cranelift-control" "0.134.3"
                "06ncc9ikq5xjvapqr7nkr5lk2bds7lk6vr0q1cbjxxyfqnhhwmk6"))

(define rust-cranelift-entity-0.134.3
  (crate-source "cranelift-entity" "0.134.3"
                "09jmn029vfcb0iwd99jmmjwf4k0fv935nsmnjrzd4568gjqzabmn"))

(define rust-cranelift-frontend-0.134.3
  (crate-source "cranelift-frontend" "0.134.3"
                "0bc4z42i0iwq0hafz7wgxq21f484b7j238j8nf9hdxyv76m0lzm8"))

(define rust-cranelift-isle-0.134.3
  (crate-source "cranelift-isle" "0.134.3"
                "1ds0isrcjz9q9zhn1698d0158vr3smm4911vgzldbvm1pwz00yfg"))

(define rust-cranelift-jit-0.134.3
  (crate-source "cranelift-jit" "0.134.3"
                "03cdqz8m5fzm8f19s0g6q8hpjzg4iwlqp615zwdjn29sfyndjdi3"))

(define rust-cranelift-module-0.134.3
  (crate-source "cranelift-module" "0.134.3"
                "1kvjaprqqacy15pcpk5m5n6j0lscg3pd9h59r6wycsifjcmqi2cc"))

(define rust-cranelift-native-0.134.3
  (crate-source "cranelift-native" "0.134.3"
                "0ww2sl64w6hgxrswbkzhsdc5vdm0lk2igdjdxrkixj23awilzgq5"))

(define rust-cranelift-object-0.134.3
  (crate-source "cranelift-object" "0.134.3"
                "1gx07cg0l2qhl59ndrr7s0bk32qwb9bay3by33nla0zsk1nk8qny"))

(define rust-cranelift-srcgen-0.134.3
  (crate-source "cranelift-srcgen" "0.134.3"
                "08l90l30ldla5zar6zg4vk209alqlh8v8rprc8g0s7mbf4m7r5zn"))

(define rust-crossbeam-deque-0.8.7
  (crate-source "crossbeam-deque" "0.8.7"
                "1sqcxia1mmz2fw8ba1v72jjrvbkvg7c6sz9l3sl07sv1gggf10ai"))

(define rust-crossbeam-epoch-0.9.20
  (crate-source "crossbeam-epoch" "0.9.20"
                "0gzg0v8in20iajikalg5i5qgpp0m26r426f0fs8nwk953w218s9d"))

(define rust-ctutils-0.4.5
  (crate-source "ctutils" "0.4.5"
                "182gbkq9y4j8rpwyf2iwlvdpn5sw257fd8yizyrq1mkxmav8zliq"))

(define rust-cty-0.2.2
  (crate-source "cty" "0.2.2"
                "0d8z0pbr87wgzqqb2jk5pvj0afzc6d3rb772ach6fijhg6yglrdk"))

(define rust-darling-0.21.3
  (crate-source "darling" "0.21.3"
                "1h281ah78pz05450r71h3gwm2n24hy8yngbz58g426l4j1q37pww"))

(define rust-darling-core-0.21.3
  (crate-source "darling_core" "0.21.3"
                "193ya45qgac0a4siwghk0bl8im8h89p3cald7kw8ag3yrmg1jiqj"))

(define rust-darling-macro-0.21.3
  (crate-source "darling_macro" "0.21.3"
                "10ac85n4lnx3rmf5rw8lijl2c0sbl6ghcpgfmzh0s26ihbghi0yk"))

(define rust-dasp-sample-0.11.0
  (crate-source "dasp_sample" "0.11.0"
                "0zzw35akm3qs2rixbmlijk6h0l4g9ry6g74qc59zv1q8vs1f31qc"))

(define rust-data-encoding-2.11.0
  (crate-source "data-encoding" "2.11.0"
                "1j00wfmk4dzn4bnib07qlhylmd6a3kizwjz8mp00iix3vlamzbm4"))

(define rust-dbus-0.9.11
  (crate-source "dbus" "0.9.11"
                "0wxzld0baycxa4z6zrmnh68yy456b0f82j8wyp8wyymvj8ln0hmr"))

(define rust-debugid-0.8.0
  (crate-source "debugid" "0.8.0"
                "13f15dfvn07fa7087pmacixqqv0lmj4hv93biw4ldr48ypk55xdy"))

(define rust-dissimilar-1.0.11
  (crate-source "dissimilar" "1.0.11"
                "0gh99yfpjqv5gqzk2fwfm8c7ncl1r7lwkfgjhcmgviar82midnmf"))

(define rust-dns-lookup-4.0.1
  (crate-source "dns-lookup" "4.0.1"
                "1wjwkp4w05fizpc5likbpv6pfwvrwa4z7pj9wfc01jfivkjyf831"))

(define rust-enum-dispatch-0.3.13
  (crate-source "enum_dispatch" "0.3.13"
                "1kby2jz173ggg7wk41vjsskmkdyx7749ll8lhqhv6mb5qqmww65a"))

(define rust-enum-map-3.1.0
  (crate-source "enum-map" "3.1.0"
                "01isy509hxcch80b5i7668y4gk0f0hqydvp9alpvl5ac0dh2jlyl"))

(define rust-enum-map-derive-1.0.1
  (crate-source "enum-map-derive" "1.0.1"
                "1zzr3a5qbp3h4g21kllnz2zpkf4141khsd8zv3vriq5kchpjf9vi"))

(define rust-enumset-1.1.14
  (crate-source "enumset" "1.1.14"
                "1q04c8ml3wircsxlz79jlhn2m3simk9023a23r6y4qhps4gq1ifc"))

(define rust-enumset-derive-0.15.0
  (crate-source "enumset_derive" "0.15.0"
                "0fnnffq4w1vpkvqj61i6zwzcsizzznd1kyxq2yr85ijqgdakdmab"))

(define rust-expect-test-1.5.1
  (crate-source "expect-test" "1.5.1"
                "1c5c081ykm4k5rlsam9jw56w4wgs2h7r4aj78zxlis1i8kzl7bv3"))

(define rust-exr-1.74.0
  (crate-source "exr" "1.74.0"
                "1gk3cc2qkfm0jqw4v1d7g4c356k9iz583bq17iiwp8kalm1y0023"))

(define rust-find-msvc-tools-0.1.12
  (crate-source "find-msvc-tools" "0.1.12"
                "0bcxgbc8g33fkpzx71ws9307ad2jyxsm35my1bc6zikj79y1q3ry"))

(define rust-findshlibs-0.10.2
  (crate-source "findshlibs" "0.10.2"
                "0r3zy2r12rxzwqgz53830bk38r6b7rl8kq2br9n81q7ps2ffbfa0"))

(define rust-freetype-rs-0.38.0
  (crate-source "freetype-rs" "0.38.0"
                "1d09d1rfn9g56dqx4qhc328386s494c387rlhmsxv43cwmnqs8kd"))

(define rust-fs4-1.1.0
  (crate-source "fs4" "1.1.0"
                "1mfzy7kz6bdpszzn2vs4g90ylqx11kb8k74fz286453wns9fswky"))

(define rust-gimli-0.33.0
  (crate-source "gimli" "0.33.0"
                "0v0jgyxdakhn8z74dvm9l38a0bwvfhrc9b3wiigq0ncmz11z1xqb"))

(define rust-gio-0.22.8
  (crate-source "gio" "0.22.8"
                "1vcxfs28jrhkvck57x3qgl5ckf4p41s5mpiv86wjdhq9k5k1yglb"))

(define rust-gio-sys-0.22.8
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gio-sys" "0.22.8"
                "1mdhnh532ridfi6hv8mar34hwf6ywzjf1c84c68xl5ndlxyxqgrm"))

(define rust-glib-0.22.8
  (crate-source "glib" "0.22.8"
                "0041i04ba9r8sicbvpff7gdg8wr8x2s54khfjqdzr08qplagbg6x"))

(define rust-glib-macros-0.22.6
  (crate-source "glib-macros" "0.22.6"
                "06bgdnz54l50vxkcp8iraab1v1x3v7l5g5s2k0l19iq7jx4j6vah"))

(define rust-glib-sys-0.22.6
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "glib-sys" "0.22.6"
                "0iclvgbp4il2wilg1my23i2g3kdrw7lbvdsrhfic4nzd6k1blzsz"))

(define rust-glyph-names-0.2.0
  (crate-source "glyph-names" "0.2.0"
                "0zw0pkjcpbvp22alk8kwirn4g33v9i05mdaz5alkn6kc5mq1sly3"))

(define rust-gobject-sys-0.22.6
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gobject-sys" "0.22.6"
                "0b57dwgs2yp56892kp990bxxhmvsr69c2n8k8v7pjyl8kf2n3a12"))

(define rust-gstreamer-0.25.3
  (crate-source "gstreamer" "0.25.3"
                "09yhd9yj5ghcwz30zl1sy5w8zbn8xswfbg9pw6fd5s5sp7hjfidb"))

(define rust-gstreamer-allocators-0.25.3
  (crate-source "gstreamer-allocators" "0.25.3"
                "0jaa8dwa6s5nhsa46kqxb2w822zcbm3cfwkn6zcb4lj8sv9y16gw"))

(define rust-gstreamer-allocators-sys-0.25.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-allocators-sys" "0.25.0"
                "0313cnplr4v42bqkbvkgbnaq2pyxpxyrn5v0sb7wv6xkhr5fwi7a"))

(define rust-gstreamer-app-0.25.0
  (crate-source "gstreamer-app" "0.25.0"
                "05i9p1n43lwx0c3b3s6h7sy9wrnpp4qd2ayw5lchbs3mky178j3i"))

(define rust-gstreamer-app-sys-0.25.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-app-sys" "0.25.0"
                "0n71884dsikw5vbqx7l79vgjpfanvx6jhb31bgsg4zax3qhshx3s"))

(define rust-gstreamer-audio-0.25.3
  (crate-source "gstreamer-audio" "0.25.3"
                "1833j7iy5va03clqji4arx534rwkx362i8v38plsd1qjwb1k4xgr"))

(define rust-gstreamer-audio-sys-0.25.3
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-audio-sys" "0.25.3"
                "05kxkpsrwv0in0xi4agsx6g6c3s3nr3ryqx32nqqyp1w0wdbigra"))

(define rust-gstreamer-base-0.25.0
  (crate-source "gstreamer-base" "0.25.0"
                "1lgsvjmz223xr3nymq9rcip8lvxx79mw9fazn54rmgl2lfl570y0"))

(define rust-gstreamer-base-sys-0.25.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-base-sys" "0.25.0"
                "0fmcrr8phvsp9v1923pgvkx87v0a1x5acxk4bbwzr75qxrpn0sb5"))

(define rust-gstreamer-pbutils-0.25.2
  (crate-source "gstreamer-pbutils" "0.25.2"
                "0rpv9pvmzzbdv78mrmlwnbqqhn7zn5iakrjhhd9v4qph5df3jc12"))

(define rust-gstreamer-pbutils-sys-0.25.2
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-pbutils-sys" "0.25.2"
                "1djh2cfd6b2hb92cchgxwfs614054b7yzk1ajfp4z81wybw0gz7f"))

(define rust-gstreamer-sys-0.25.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-sys" "0.25.0"
                "0246ab6rgpj1s7gcrrqp8sdcqq48b52gdw9mxyrn8gf2ni1r7l45"))

(define rust-gstreamer-video-0.25.3
  (crate-source "gstreamer-video" "0.25.3"
                "0cwifga8qr2rgs6bl8znxmxmn91cpdq77pp5g7r8rjgdff5cn1vr"))

(define rust-gstreamer-video-sys-0.25.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-video-sys" "0.25.0"
                "0x9fh7ml7amyvmgdpkr2f7k8krmw1yx5ffjq21y0aqsh39iq53s5"))

(define rust-hashlink-0.12.1
  (crate-source "hashlink" "0.12.1"
                "0j52mgsswr1zy5mw0awzjs2vn17q7cwy6rdbgsk8zqw1pfbrs1ij"))

(define rust-hostname-0.4.2
  (crate-source "hostname" "0.4.2"
                "1g8cfg0a1v8y5a0zkncbns8hh24amjgskl39cc583wxfawsslyk1"))

(define rust-hound-3.5.1
  (crate-source "hound" "3.5.1"
                "0kw5yybfc7hdwxwm6d3m3h4ms52fkw0n0zch35drb52ci2xsmbb2"))

(define rust-htmlize-1.1.0
  (crate-source "htmlize" "1.1.0"
                "09kjb0dd05mxblqxymmpvl6jc24w2gnfcc6pj0kbl4g4v585v09f"))

(define rust-image-extras-0.1.1
  (crate-source "image-extras" "0.1.1"
                "0hmqrnbb4rqk2yinb3i6b577pgn3gd6f7z1q0m3spfycr6r2xl30"))

(define rust-imagesize-0.14.0
  (crate-source "imagesize" "0.14.0"
                "1725g398w4v35qrv9s3gl8gl5cqj5cwkamn7mvvl12y4niblxr89"))

(define rust-imgref-1.12.1
  (crate-source "imgref" "1.12.1"
                "18llbizjwm5fyl07yr22m98xdqp80lrnifnxiwcpnhyndvawkyj0"))

(define rust-inferno-0.11.21
  (crate-source "inferno" "0.11.21"
                "126v1njhhx1shw0ammn3ngxxp20dmlb78p1xd9brks2zszhjja93"))

(define rust-inferno-0.12.8
  (crate-source "inferno" "0.12.8"
                "1w8ll3ira6s8rw0f3yvdmrakf4s5h2dbc2kj81r6c8v2l17hsihc"))

(define rust-inotify-0.11.5
  (crate-source "inotify" "0.11.5"
                "14p5gkhk95yk536zncfrjywy2yxrxf06yrfsnx89bd6a0ylhxh2c"))

(define rust-jpeg-encoder-0.7.1
  (crate-source "jpeg-encoder" "0.7.1"
                "19k7jkkw5fv0vmd8cgvgr3w276p6nn986aczdcawlzkgp1s0adx0"))

(define rust-js-sys-0.3.105
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "js-sys" "0.3.105"
                "17pr58p55pxbflkjl2wz6pyz854j80nlgavjq4mcwr583q6x4myf"))

(define rust-keccak-0.2.2
  (crate-source "keccak" "0.2.2"
                "160myyi46qkh2fyldxzqd3sj97wx34fj14x4nm04j3kjvg8riwfq"))

(define rust-keysymdefs-0.2.0
  (crate-source "keysymdefs" "0.2.0"
                "1wdl4r9mmja7snnkm5vk2rpkf1bacah24yjrd8rlc5a9avian15d"))

(define rust-kinded-0.5.1
  (crate-source "kinded" "0.5.1"
                "1lpqj85zv7s4r1i2gvychwwhm0gfbaflmb7dwxrlqb5asx470rr1"))

(define rust-kinded-macros-0.5.1
  (crate-source "kinded_macros" "0.5.1"
                "07ami6bn98anc9zfgyxy3bsagd2f99acjv3mclbv4faywkkh9akf"))

(define rust-kurbo-0.13.0
  (crate-source "kurbo" "0.13.0"
                "1yrvgfqzi68wnshacgr1v6hfmahvn8i57j8b3wg7gmf0wc7yjr3m"))

(define rust-lewton-0.10.2
  (crate-source "lewton" "0.10.2"
                "0c60fn004awg5c3cvx82d6na2pirf0qdz9w3b93mbcdakbglhyvp"))

(define rust-libc-0.2.189
  (crate-source "libc" "0.2.189"
                "1whjfs375vlng2q6yrbzs73cvp5lm3w1n2gfqajb2vgf7zg3xbry"))

(define rust-libfuzzer-sys-0.4.12
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libfuzzer-sys" "0.4.12"
                "13ghagfsynmqda1pkpalila6kf0llqxh3214ynzi5knqgldnhapi"))

(define rust-libmimalloc-sys-0.1.49
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libmimalloc-sys" "0.1.49"
                "1sdqq31sbf8dbdng8fsyzl2c5xxphn6dvr6ggik6zhg18cpsaiba"))

(define rust-libredox-0.1.23
  (crate-source "libredox" "0.1.23"
                "1v885rvnqvazkjikw1yr4b2azy8acg0vbjgnr9fl1lqzyaiix3wd"))

(define rust-libz-sys-1.1.33
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libz-sys" "1.1.33"
                "0ic0jc13vgz6fwcm12p7ss5bvl09mbkl52c2ip3v1ni18fgzbqzy"))

(define rust-linear-map-1.2.0
  (crate-source "linear-map" "1.2.0"
                "1vh3sczl4xb5asdlpafdf3y4g9bp63fgs8y2a2sjgmcsn7v21bmz"))

(define rust-linux-perf-data-0.13.0
  (crate-source "linux-perf-data" "0.13.0"
                "0l37kh1n7r14zj2friig0v8c14yagxxsz1sz1v8y4vv2ybm4sm3r"))

(define rust-linux-perf-event-reader-0.10.2
  (crate-source "linux-perf-event-reader" "0.10.2"
                "0pv6iq9wsg72svcgj530y7r02d3xcdaicnc44yg3psh977lcg3xa"))

(define rust-mach2-0.4.3
  (crate-source "mach2" "0.4.3"
                "0i6vcnbq5v51whgyidzhf7cbxqrmj2nkw8z0m2ib02rc60mjhh6n"))

(define rust-malachite-0.9.1
  (crate-source "malachite" "0.9.1"
                "11sf2xx0ppb3b8dq0rr0a449p1b7diy8wzlrahzgmk0b1mg1ks4d"))

(define rust-malachite-base-0.9.1
  (crate-source "malachite-base" "0.9.1"
                "1kaw9y2qr6zwsl3vnl8svfnb1z4x4dsigsbbjiarksxivdpzidm8"))

(define rust-malachite-float-0.9.1
  (crate-source "malachite-float" "0.9.1"
                "0a7xavblclxg56d4yywhxzy1vp7s2w443rqcn4h2hmf1fcbh5ma7"))

(define rust-malachite-nz-0.9.1
  (crate-source "malachite-nz" "0.9.1"
                "1xh9mab3hsfb1bsdqakaw8rr56m7dif9i0p2g28xa6gfrzss55q1"))

(define rust-malachite-q-0.9.1
  (crate-source "malachite-q" "0.9.1"
                "0sqiri3gh4c1b12am01irr3qhckxx8dya3lgqj8f1v9a2saxsamy"))

(define rust-mimalloc-0.1.52
  (crate-source "mimalloc" "0.1.52"
                "0qkqr4yga7fkyqwnn89d2xp346q54n4fpm91rzxd2jni52xkjh9d"))

(define rust-miow-0.5.0
  (crate-source "miow" "0.5.0"
                "08qi8xm2zf8dqacdbnrp19aqk2xiwmw75n1mpq43rqsmysibrzsj"))

(define rust-muldiv-1.0.1
  (crate-source "muldiv" "1.0.1"
                "1c6ljsp41n8ijsx7zicwfm135drgyhcms12668ivvsbm1r98frwm"))

(define rust-naga-30.0.1
  (crate-source "naga" "30.0.1"
                "0c71da763r85ngb1nxpddc27d1f1srliyn1sfb16llc9ikxx45m6"))

(define rust-naga-types-30.0.0
  (crate-source "naga-types" "30.0.0"
                "048fncpsgsff78iq18xpmw7lqa0v5l9nsla70y37nv2wqbfh10k5"))

(define rust-ndk-0.8.0
  (crate-source "ndk" "0.8.0"
                "1dx5yyqh32bi161mipg4br4i33syjidw81qrq0w7mc8hf0ds6xi0"))

(define rust-ndk-sys-0.5.0+25.2.9519653
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "ndk-sys" "0.5.0+25.2.9519653"
                "14bnxww0f17xl8pyn6j5kpkl98snjl9lin8i7qv4zzb0vmlnf6cc"))

(define rust-network-interface-2.0.5
  (crate-source "network-interface" "2.0.5"
                "19mjc2iv00in84i32yw6j7qzpjxfy07glbzl487rbnfkba3bip2d"))

(define rust-nix-0.26.4
  (crate-source "nix" "0.26.4"
                "06xgl4ybb8pvjrbmc3xggbgk3kbs1j0c4c0nzdfrmpbgrkrym2sr"))

(define rust-nix-0.27.1
  (crate-source "nix" "0.27.1"
                "0ly0kkmij5f0sqz35lx9czlbk6zpihb7yh1bsy4irzwfd2f4xc1f"))

(define rust-num-format-0.4.4
  (crate-source "num-format" "0.4.4"
                "1hvjmib117jspyixfr76f900mhz5zfn71dnyqg9iywb339vxjlm6"))

(define rust-nutype-0.8.0
  (crate-source "nutype" "0.8.0"
                "0xvgsnd2f7b2y8f2sjf73w9nkshgjgvqb6b4vs8ik29rgfz3snmf"))

(define rust-nutype-macros-0.8.0
  (crate-source "nutype_macros" "0.8.0"
                "08nmkj6abn1m6iy0r978lia4kwdcgygjkgbpq9yphcx2cl1bz3pa"))

(define rust-objc2-av-foundation-0.3.2
  (crate-source "objc2-av-foundation" "0.3.2"
                "1h5nhjipihjgr88baqid7s5g13kbcry3h0l3vcc0mpy9r8zy72j7"))

(define rust-objc2-avf-audio-0.3.2
  (crate-source "objc2-avf-audio" "0.3.2"
                "1glh82g1yi74hwxy2d60hyllqhys6xcw8r80n2fykn7f3l1q18qk"))

(define rust-objc2-core-audio-0.3.2
  (crate-source "objc2-core-audio" "0.3.2"
                "1cn3d7cni2ngr18j14s4xfin3h4gqq3k2kshr3vzbgqdigmbrvp1"))

(define rust-objc2-core-audio-types-0.3.2
  (crate-source "objc2-core-audio-types" "0.3.2"
                "075xj0j67n59m6v7pa0d556l06imicg9kcj24siz832a4zng52as"))

(define rust-objc2-core-media-0.3.2
  (crate-source "objc2-core-media" "0.3.2"
                "07gkxp5cdyfih8s9s59jylqlxsrba7kvwzyfkzfiayhnc1l5gv05"))

(define rust-objc2-image-io-0.3.2
  (crate-source "objc2-image-io" "0.3.2"
                "1sn4agws92n7rwbcch9q8slflziizwapf5x0qx67hjngk1p49c1j"))

(define rust-objc2-javascript-core-0.3.2
  (crate-source "objc2-javascript-core" "0.3.2"
                "11j50w71gip729hsjkzdvfqhp9zczz4p0cyfas4k9vfaqi86a7ia"))

(define rust-objc2-media-toolbox-0.3.2
  (crate-source "objc2-media-toolbox" "0.3.2"
                "0c7vh5kxa9vbv64zlyfmbjmygh80220rg45v8rqdmwqdfbggvngd"))

(define rust-objc2-security-0.3.2
  (crate-source "objc2-security" "0.3.2"
                "0nl9dnnjj0z6yaw5s70szkd62acbgmxgg44km6syilcv20vy37vh"))

(define rust-objc2-system-configuration-0.3.2
  (crate-source "objc2-system-configuration" "0.3.2"
                "15m39m325yhkjpcagcygbv3qx19vr4ym4kdqramwqm6src8vs5kj"))

(define rust-object-0.39.1
  (crate-source "object" "0.39.1"
                "16vkcaamik55jd9f04g73hvgsm5w636gb4w06x3nafvsih4nqnif"))

(define rust-oboe-0.6.1
  (crate-source "oboe" "0.6.1"
                "1yv7x06mwk61nsy3ckcmqwgg9q0n3j4y4zncz3sl6pcyskmipdp8"))

(define rust-oboe-sys-0.6.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "oboe-sys" "0.6.1"
                "17g7yb4kk6bakc4rhv1izfcqjgqhpkasgq6gf20nc79b9adb12vc"))

(define rust-ogg-0.8.0
  (crate-source "ogg" "0.8.0"
                "0vjxmqcv9252aj8byy70iy2krqfjknfcxg11lcyikj11pzlb8lb9"))

(define rust-option-operations-0.6.1
  (crate-source "option-operations" "0.6.1"
                "0m17ykxb3w68ymirnc096hsw78rf71b9psvfq40889h35gsrr8xc"))

(define rust-orbclient-0.4.6
  (crate-source "orbclient" "0.4.6"
                "0sry8hmkxv87l056qhkgmnq2zzvgjdlx7pqjg4yj107i72kl1w81"))

(define rust-ouroboros-0.18.5
  (crate-source "ouroboros" "0.18.5"
                "0ndy8hvp24gs7yxw9wj81hs5rb36wxmpw4i38ylrfjy4p46ha3qy"))

(define rust-ouroboros-macro-0.18.5
  (crate-source "ouroboros_macro" "0.18.5"
                "1l343ss6hlh0abbwjk6zah6mdlyhh1v1imflv3v86c6lsfyjhw1w"))

(define rust-pastey-0.2.2
  (crate-source "pastey" "0.2.2"
                "0alq9j866cji66ls6c8wi4i6rv1867y7habl2lfhgpvvw3q9g9y5"))

(define rust-plotters-0.3.7
  (crate-source "plotters" "0.3.7"
                "0ixpy9svpmr2rkzkxvvdpysjjky4gw104d73n7pi2jbs7m06zsss"))

(define rust-plotters-backend-0.3.7
  (crate-source "plotters-backend" "0.3.7"
                "0ahpliim4hrrf7d4ispc2hwr7rzkn6d6nf7lyyrid2lm28yf2hnz"))

(define rust-plotters-svg-0.3.7
  (crate-source "plotters-svg" "0.3.7"
                "0w56sxaa2crpasa1zj0bhxzihlapqfkncggavyngg0w86anf5fji"))

(define rust-pollster-1.0.1
  (crate-source "pollster" "1.0.1"
                "0dl39wiizpbj5qdbnaz1v8gil0da7jgwfmv7bf3n550wks4maqxw"))

(define rust-pp-rs-0.2.1
  (crate-source "pp-rs" "0.2.1"
                "1vkd9lgwf5rxy7qgzl8mka7vnghaq6nnn0nmg7mycl72ysvqnidv"))

(define rust-pprof-0.15.0
  (crate-source "pprof" "0.15.0"
                "11xi8bm2bcas75zf11cnv0bijkr1v3pzhaq37dksgvvmfsj1v81q"))

(define rust-prettyplease-0.3.0
  (crate-source "prettyplease" "0.3.0"
                "1h203bs7923vf7508nsxh8i7jx1lq7qm89pnzb10yi9ffm60zzib"))

(define rust-proc-macro2-diagnostics-0.10.1
  (crate-source "proc-macro2-diagnostics" "0.10.1"
                "1j48ipc80pykvhx6yhndfa774s58ax1h6sm6mlhf09ls76f6l1mg"))

(define rust-prost-0.14.4
  (crate-source "prost" "0.14.4"
                "1qas5v5rap45f43v3ja0jngxrrafrkcwl0iw5a3ld1pz2rscd2jj"))

(define rust-prost-derive-0.14.4
  (crate-source "prost-derive" "0.14.4"
                "1pqa77d7da5pf6ba3kjj7510m5cynz6902ax01ckvr0pfrgv4w5m"))

(define rust-protobuf-3.7.2
  (crate-source "protobuf" "3.7.2"
                "1x4riz4znnjsqpdxnhxj0aq8rfivmbv4hfqmd3gbbn77v96isnnn"))

(define rust-protobuf-codegen-3.7.2
  (crate-source "protobuf-codegen" "3.7.2"
                "1kjaakqk0595akxdhv68w23zw136hw0h0kxkyg9bn500bj17cfax"))

(define rust-protobuf-parse-3.7.2
  (crate-source "protobuf-parse" "3.7.2"
                "0wy9pnfrsk2iz2ghhvzdpp0riklrm6p8dvdfxr4d7wb04hgsmbml"))

(define rust-protobuf-support-3.7.2
  (crate-source "protobuf-support" "3.7.2"
                "1mnpn2q96bxm2vidh86m5p2x5z0z8rgfyixk1wlgjiqa3vrw4diy"))

(define rust-psm-0.1.31
  (crate-source "psm" "0.1.31"
                "1sk1wzb8j64b9f3z863lv45cgri6ikhys5pgwdfrnv9ldr4bwpb4"))

(define rust-pty-process-0.5.3
  (crate-source "pty-process" "0.5.3"
                "0rm27rzyq6rwzfwm1m8x16wz6sj3fhy7cxz4p7mwa1q2czickkki"))

(define rust-pxfm-0.1.29
  (crate-source "pxfm" "0.1.29"
                "0gvfd9r73i2mqf1cdc2y5yf0m0skhc16a5aglxiwsv2c57swrig0"))

(define rust-quick-xml-0.26.0
  (crate-source "quick-xml" "0.26.0"
                "1kckgj8qscpi23y62zrfmni73k6h78nvhs3z9myiwq9q7g3b2l3z"))

(define rust-rangemap-1.7.1
  (crate-source "rangemap" "1.7.1"
                "0s7am2w72siggn668h03gn3g06gsinv6m1jaaxmnbj59177l6d4p"))

(define rust-redox-event-0.4.8
  (crate-source "redox_event" "0.4.8"
                "058v00q7mfnmd60wf5xb0gmx2rwhgqbqvsia6ncm8bvd7mc8s0f5"))

(define rust-redox-syscall-0.9.4
  (crate-source "redox_syscall" "0.9.4"
                "03p257wq9i52i5h5ns9v0xx03fycgcq17bdcwwqzmil7ka9p0ybk"))

(define rust-regalloc2-0.15.1
  (crate-source "regalloc2" "0.15.1"
                "11n18m6hy4ljy8f4nbbp4p0xb8jl53idwxgrjjg61y1pfxrm4b6y"))

(define rust-region-3.0.2
  (crate-source "region" "3.0.2"
                "19wrf7fg741jfnyz2314dv9m9hwssh816v27rpwsw2f07g8ypdp6"))

(define rust-resvg-0.47.0
  (crate-source "resvg" "0.47.0"
                "10cfzm1ldb2vmwcrsdfjdzmb7f4814xh7j746dpsjsi1danq7qcv"))

(define rust-rio-grapheme-width-0.5.29
  (crate-source "rio-grapheme-width" "0.5.29"
                "0b20bv3ph0xbagnf5br5pfw4caj0qibak635gfra0mimrrzliyby"))

(define rust-rio-graphics-0.5.29
  (crate-source "rio-graphics" "0.5.29"
                "06fg5dwwc4vfxsd4m198x5niv0qsjy7x26lbymb75nrvm8bv6vkk"))

(define rust-rio-unicode-0.5.29
  (crate-source "rio-unicode" "0.5.29"
                "1mbr2vxah8m6iz15lc60l69bzfhybygykv28qb57644mxvmcjs7d"))

(define rust-rio-vt-0.5.29
  (crate-source "rio-vt" "0.5.29"
                "0fggn265y2hhy5apyk0mjp9yc04pbs96cnpjfxbwm533qlbwic98"))

(define rust-rodio-0.20.1
  (crate-source "rodio" "0.20.1"
                "1c8g2h6lih880rnbk7cbr275rkdp97rfya6br2dwjf6pgmhbdkp7"))

(define rust-safe-arch-1.0.0
  (crate-source "safe_arch" "1.0.0"
                "1vgg8l61kqpg3wsrb29k3xfiyg0cf9576rylpicihmmxjk8alz0z"))

(define rust-sha3-0.11.0
  (crate-source "sha3" "0.11.0"
                "1qawj01q5z06raviyq0iz1a5kpk8jwnj4rm1q4qksknfawd6y5xy"))

(define rust-simdutf-0.7.0
  (crate-source "simdutf" "0.7.0"
                "0hci1yilg8xc83lc7hkfddx5lhd17hn130dvwxs92nikqx92fm2z"))

(define rust-smithay-client-toolkit-0.20.0
  (crate-source "smithay-client-toolkit" "0.20.0"
                "1h2cacmsh9zpw6sgmap49zx7cqhksfwas91mm40i5cz2ylwdl4h5"))

(define rust-smithay-client-toolkit-0.21.1
  (crate-source "smithay-client-toolkit" "0.21.1"
                "003zc6547msmwh729lkpm6acjw60rax42qamz4svbp0g9ghrxp3l"))

(define rust-smithay-clipboard-0.7.3
  (crate-source "smithay-clipboard" "0.7.3"
                "09hjm3dyjq4s3nxfzi65bg95hv540fi5zr5xad879xrryw1lqw3i"))

(define rust-stacker-0.1.25
  (crate-source "stacker" "0.1.25"
                "0rwrws4iyh8cay7pghzf2dy55pprwfn1vm805f5czfh6cza4jzvh"))

(define rust-str-stack-0.1.1
  (crate-source "str_stack" "0.1.1"
                "0sh5xwkfss28b5994fsba89466b9g3z1q3g3s87nvmlrns464i3z"))

(define rust-symbolic-common-12.18.3
  (crate-source "symbolic-common" "12.18.3"
                "1zfwn177adywrsn4q6zibj60spgnx6xwjkd8hspyxn0i07cia9ik"))

(define rust-symbolic-demangle-12.18.3
  (crate-source "symbolic-demangle" "12.18.3"
                "0wf4mwhndrv4aqhmqnk72p7xrjbm6jdayib2ahq1klmlirqif84i"))

(define rust-symlink-0.1.0
  (crate-source "symlink" "0.1.0"
                "02h1i0b81mxb4vns4xrvrfibpcvs7jqqav8p3yilwik8cv73r5x7"))

(define rust-symphonia-0.5.5
  (crate-source "symphonia" "0.5.5"
                "0fbhlmvf1m9rb5xdy057vzymvirmzx39gx4hl3x9p7d1630a8wsp"))

(define rust-symphonia-bundle-mp3-0.5.5
  (crate-source "symphonia-bundle-mp3" "0.5.5"
                "1vapgi7haxmi4fnf09rvc4z6q24136m5gsg3k73ymxbbnmmxswj8"))

(define rust-symphonia-core-0.5.5
  (crate-source "symphonia-core" "0.5.5"
                "1by293wrwb37as89fx8qzr1klvq6l5jw1pbyz1zvpxmpg57wq07a"))

(define rust-symphonia-metadata-0.5.5
  (crate-source "symphonia-metadata" "0.5.5"
                "05kbkshrzqj83mlbkdwxkgkjzmhb3q99xm4rzid6xzlz5gs6yc1n"))

(define rust-target-tuple-1.0.2
  (crate-source "target-tuple" "1.0.2"
                "0zqys0p3nrq9dickhrp82kiijrdqqy9bmfswmk4dvjyvgqafyvw7"))

(define rust-teletypewriter-0.5.29
  (crate-source "teletypewriter" "0.5.29"
                "1y5dj8klyh70868gmybq135s5zfy21z8f73mca4r0f4q1rfask8q"))

(define rust-thiserror-2.0.20
  (crate-source "thiserror" "2.0.20"
                "0kxs6p295jffxhzaxpxv1dwaaf5iqlm6sx8h0djp6ancbxgj71pc"))

(define rust-thiserror-impl-2.0.20
  (crate-source "thiserror-impl" "2.0.20"
                "1bwjc94gi0xn5jz26h1a8bjj1wdkvvr6jifamyc4mp9n28zcs15w"))

(define rust-tikv-jemalloc-sys-0.7.1+5.3.1-0-g81034ce1f1373e37dc865038e1bc8eeecf559ce8
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "tikv-jemalloc-sys" "0.7.1+5.3.1-0-g81034ce1f1373e37dc865038e1bc8eeecf559ce8"
                "1w17qfz5r09q5jchapwlvrsphmx91f36fj072h1sxd46hg3jaa0s"))

(define rust-tikv-jemallocator-0.7.0
  (crate-source "tikv-jemallocator" "0.7.0"
                "1gb1fn21vp4vjfgi2pwmda6x3shv4f26wxscycv98q5ikbj0k7r4"))

(define rust-tl-0.7.8
  (crate-source "tl" "0.7.8"
                "1xz3ar8d2qf53zm2zk7n5gc2gfd7khiv85z28i5j4qy1b25bsc5i"))

(define rust-tracing-appender-0.2.5
  (crate-source "tracing-appender" "0.2.5"
                "0g4a6q5s3wafid5lqw1ljzvh1nhk3a4zmb627fxv96dr7qcqc1h5"))

(define rust-tracing-test-0.2.6
  (crate-source "tracing-test" "0.2.6"
                "0l80kq8x2hm11dbhrkr6qljgn6z75qzzgffxqlj4ykaivd4c990r"))

(define rust-tracing-test-macro-0.2.6
  (crate-source "tracing-test-macro" "0.2.6"
                "179jcllv4gq1kwlp2kzaihqmx28bqislnrinda3cfrgvg9xq81md"))

(define rust-tree-sitter-0.27.0
  (crate-source "tree-sitter" "0.27.0"
                "07c592cdga4nd585kb662674mkmb5vv1j9ih2w6vmvaq0176hf10"))

(define rust-tree-sitter-language-0.1.8
  (crate-source "tree-sitter-language" "0.1.8"
                "10f0v84sqy7ll1klxr9rxyfkav854zsq53qrwlxf81nqzpv1n3fa"))

(define rust-trybuild-1.0.121
  (crate-source "trybuild" "1.0.121"
                "0z6l6nnp5c329ca6kkvvqw1kwd168pcnp1hklcqp74g11fhvmjn0"))

(define rust-typed-index-collections-3.5.0
  (crate-source "typed-index-collections" "3.5.0"
                "1kdcir5638f3zyv26ywk8hfcbwv2glm53w0p5vlv90ykvzqn10c9"))

(define rust-typed-path-0.13.0
  (crate-source "typed-path" "0.13.0"
                "07jy8i3k23d02g9g30xyr5f0mbxijjb38brdcqlg1l4c7n19is4w"))

(define rust-unicode-canonical-combining-class-1.0.0
  (crate-source "unicode-canonical-combining-class" "1.0.0"
                "0qcm4f827y92krfy65616a7y26vsb4kfh62lfv704b85fi8rvja1"))

(define rust-unicode-joining-type-1.0.0
  (crate-source "unicode-joining-type" "1.0.0"
                "1071k2nh8ijg7q8nn619p0msnngrjadx9yc3vdzrcw092xw0ml6q"))

(define rust-unicode-names2-3.1.0
  (crate-source "unicode_names2" "3.1.0"
                "17625iwnlz0s5dxpwff20lmmfppn197nbr9mfzaypdhbhn6y3hw2"))

(define rust-unicode-names2-generator-3.1.0
  (crate-source "unicode_names2_generator" "3.1.0"
                "0sni6nrfcskp4z1jshgh7rhn4arigyjpq3ci4kzj54a7ijjl95w4"))

(define rust-unty-0.0.4
  (crate-source "unty" "0.0.4"
                "1blhyv01qiv5sb72sal3xa1l8nzck3answawxkkiw3fd2x1phjbd"))

(define rust-ureq-3.4.0
  (crate-source "ureq" "3.4.0"
                "0kd966vrf14zyix8s75ajirs84pdyryyv2hb86ajcpvkr017jbcp"))

(define rust-ureq-proto-0.6.1
  (crate-source "ureq-proto" "0.6.1"
                "04qnjyrmgfwlnl8yq2jy9nspf0qj9dg6j3p3yahf2hb9ksq7hpys"))

(define rust-usvg-0.47.0
  (crate-source "usvg" "0.47.0"
                "1ph7khq3vp5h94i1pml964qbj2sw0ykwcfv9m6vkd3a9bxngjv6l"))

(define rust-uuid-1.23.5
  (crate-source "uuid" "1.23.5"
                "02na4kbrccvqj99hfgib9qqxd8f7sh1wn2as11qaw09wdh6snpza"))

(define rust-vergen-10.0.3
  (crate-source "vergen" "10.0.3"
                "090qyang5yq5jcb518jis1yk27h29qjk4kg0iqff195dkacil26p"))

(define rust-vergen-gitcl-10.0.3
  (crate-source "vergen-gitcl" "10.0.3"
                "12bjqpa15y3c1kijygcyrh1ilkln361in4lspsg777lc0zpi7n2m"))

(define rust-vergen-lib-10.0.3
  (crate-source "vergen-lib" "10.0.3"
                "0w7dngxzgmm64mmxpxz07h1zfsdkd36lx4bjrx07wmxy6rkhchqk"))

(define rust-visibility-0.1.1
  (crate-source "visibility" "0.1.1"
                "14dx30i16lsy09k30cl0lvjaw243lp4x3y722gldghd8nhsx2x6n"))

(define rust-wasi-0.14.7+wasi-0.2.4
  (crate-source "wasi" "0.14.7+wasi-0.2.4"
                "133fq3mq7h65mzrsphcm7bbbx1gsz7srrbwh01624zin43g7hd48"))

(define rust-wasite-1.0.2
  (crate-source "wasite" "1.0.2"
                "0hhsyylwsnbyz6dsr7i0gadzgk34nw4ljhnmafkji03b98mr1zk6"))

(define rust-wasm-bindgen-0.2.128
  (crate-source "wasm-bindgen" "0.2.128"
                "1gsi4ggm03dqr3j9bcc1sbxzmkw6ykm3cqx4g8xmw31v7niqgjxf"))

(define rust-wasm-bindgen-futures-0.4.78
  (crate-source "wasm-bindgen-futures" "0.4.78"
                "0a6r1q1v2qvi3ypmy0nva3il422iyml1f61i897wbxfdsb9wbx3f"))

(define rust-wasm-bindgen-macro-0.2.128
  (crate-source "wasm-bindgen-macro" "0.2.128"
                "1vdrjrb7yqh8p0r0yr93rlaq9iq05hy1wl9kbsjv7a61wc8xb456"))

(define rust-wasm-bindgen-macro-support-0.2.128
  (crate-source "wasm-bindgen-macro-support" "0.2.128"
                "12p4jm9dr88h1j5sglycizvvxvr05pgmz7aa2v9g47h7y23lh7j1"))

(define rust-wasm-bindgen-shared-0.2.128
  (crate-source "wasm-bindgen-shared" "0.2.128"
                "0ghh8hqx038h9c9zj1rlmzlv2k2shh917q756dn054hcipbir541"))

(define rust-wasmtime-internal-core-47.0.3
  (crate-source "wasmtime-internal-core" "47.0.3"
                "08b3g4pnkd02fnjpqd7hj10j2way1yqhsvcb4xgaqw6hp729404a"))

(define rust-wasmtime-internal-jit-icache-coherence-47.0.3
  (crate-source "wasmtime-internal-jit-icache-coherence" "47.0.3"
                "11cf0mcr4zxz4zpfnakw0vlb0bqfb4y6ys95lw3avfji14bbm12n"))

(define rust-wayland-protocols-experimental-20250721.0.1
  (crate-source "wayland-protocols-experimental" "20250721.0.1"
                "1cfbimd2qbbcgv21i3l7kq3pm6lvrjbb7d6pj33sxjld29izi8a0"))

(define rust-wayland-protocols-experimental-20251230.0.3
  (crate-source "wayland-protocols-experimental" "20251230.0.3"
                "04yg4ny7pkla5iqdswfxvslzxakrphr916a67l4ksmcf2zkw7ili"))

(define rust-web-sys-0.3.105
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "web-sys" "0.3.105"
                "1y57whpj5ncrl0cljmfsj5m31jqm66ylad68317yq03g0d5drgcz"))

(define rust-webpki-roots-1.0.11
  (crate-source "webpki-roots" "1.0.11"
                "0wgidma8qmksdhmx8pnbpg8m1zx08llqbqz7gn7br1xjnaxq1wpm"))

(define rust-wgpu-30.0.1
  (crate-source "wgpu" "30.0.1"
                "17mbapmx4v6bknbc2w2vp2hv1fz2037896gddrkyicnm7pscsz2j"))

(define rust-wgpu-core-30.0.0
  (crate-source "wgpu-core" "30.0.0"
                "18kzp0p2i1wiv1ldjb8padx4h546as1dx15zlyy81jbgwwh3cxh8"))

(define rust-wgpu-core-deps-apple-30.0.0
  (crate-source "wgpu-core-deps-apple" "30.0.0"
                "09djjawwfwxiwa7fhyf4rg8bb0b3ldd22h2qx4nqkz6pf3dbd0rj"))

(define rust-wgpu-core-deps-emscripten-30.0.0
  (crate-source "wgpu-core-deps-emscripten" "30.0.0"
                "1bannraxc8pjmbdysllyyd5k0w75lj3hlmsclvnvkby2wnrg5p45"))

(define rust-wgpu-core-deps-windows-linux-android-30.0.0
  (crate-source "wgpu-core-deps-windows-linux-android" "30.0.0"
                "0hqyrfia27jwk8jca1rrcpb7j74c7k4j9lp0aj83vzw6q70wjszp"))

(define rust-wgpu-naga-bridge-30.0.0
  (crate-source "wgpu-naga-bridge" "30.0.0"
                "1rb6dsxygbfsqxzw2g55apd87vv6klmjfzang1f9422h9rjarsn9"))

(define rust-wgpu-types-30.0.0
  (crate-source "wgpu-types" "30.0.0"
                "0r9mv6504gylf25pdmhi62n4x1pmq3jdxzv0vwkf7payng19770s"))

(define rust-which-4.4.2
  (crate-source "which" "4.4.2"
                "1ixzmx3svsv5hbdvd8vdhd3qwvf6ns8jdpif1wmwsy10k90j9fl7"))

(define rust-whoami-2.1.3
  (crate-source "whoami" "2.1.3"
                "0b68vl8w5j02mblis170p6b1knsiqzmb40fb2by6zmsmcyn4nv32"))

(define rust-wide-1.4.0
  (crate-source "wide" "1.4.0"
                "0fk9ldd84wkz7y5y3glmfqwc49cks2jlviv78qan79ih0k6i8xws"))

(define rust-windows-0.54.0
  (crate-source "windows" "0.54.0"
                "0j8vd8sg2rbln6g3a608qg1a7r2lwxcga78mmxjjin5ybmrfallj"))

(define rust-windows-core-0.54.0
  (crate-source "windows-core" "0.54.0"
                "0r8x2sgl4qq1h23ldf4z7cj213k0bz7479m8a156h79mi6f1nrhj"))

(define rust-windows-sys-0.42.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.42.0"
                "19waf8aryvyq9pzk0gamgfwjycgzk4gnrazpfvv171cby0h1hgjs"))

(define rust-zip-9.1.0
  (crate-source "zip" "9.1.0"
                "0167fmj70i225bf2gn3li98b4cwdj0sgqb7lwg74qb570c0b11i8"))

(define rust-ahash-0.8.15
  (crate-source "ahash" "0.8.15"
                "06853kp3sn0xlf0qhpi4gn08gh33yiz437hjydys3a43v2wc069h"))

(define rust-allocator-api2-0.2.22
  (crate-source "allocator-api2" "0.2.22"
                "05504n260ykbrm1ppwp4n26facx4ifs7x2vpvp6b29z8ybd15cjp"))

(define rust-android-system-properties-0.1.7
  (crate-source "android_system_properties" "0.1.7"
                "03sdp7zl3i4v00mrqk6k6h64vahc30iivvrwknwg87qchs5xsk90"))

(define rust-anstyle-1.0.15
  (crate-source "anstyle" "1.0.15"
                "1mxkpqqgz4ww5222pnsjlai5l3grq8jz87z5fdwfyarm9cs9wykc"))

(define rust-anyhow-1.0.105
  (crate-source "anyhow" "1.0.105"
                "00nrrzik3z7jyc4x4ga1mkhp31j19lfx9yjwkbb86mmqi70k3f9c"))

(define rust-arrayvec-0.7.9
  (crate-source "arrayvec" "0.7.9"
                "0pb7z6bfckqqrznj702y32wclzgi591h3bgk7jg3w4kfs07lm9j7"))

(define rust-async-ffi-0.5.1
  (crate-source "async-ffi" "0.5.1"
                "10s0r3jmzp104wg8vfk1mf4idzyz6jafysvc45dnv64rfgj9vk9r"))

(define rust-bigdecimal-0.4.11
  (crate-source "bigdecimal" "0.4.11"
                "0ls69lmy7gs923a9vgpc16j0kxdy2b863pli97zgrpzlrgcg78wg"))

(define rust-bstr-1.14.0
  (crate-source "bstr" "1.14.0"
                "0522ikahbmb862gvcd3ic1gsh1d9dqi14ikw0s409g672263k056"))

(define rust-byteorder-1.5.1
  (crate-source "byteorder" "1.5.1"
                "05n8g7cr2y6x9cv0q4vidixq841wwzgrgj4dmz3lgxdrqfm0gyrl"))

(define rust-cc-1.12.0
  (crate-source "cc" "1.12.0"
                "0rldgzb9pvp7gl1kvjm7cc8716qpr51dk7lswixlcb8bk3r5rr4m"))

(define rust-clap-4.6.10
  (crate-source "clap" "4.6.10"
                "1cq4kgcrk7rxk74fknr0ys7llhhr5xsn2lz1gsashg41cslnq1jh"))

(define rust-clap-builder-4.6.10
  (crate-source "clap_builder" "4.6.10"
                "141m6d4mgr6rn7bkiv146b6ffqs4vy4a77z0hk6b7vzldv4rgvd0"))

(define rust-const-panic-0.2.17
  (crate-source "const_panic" "0.2.17"
                "18yaswwm286qndxr174y4m3gwv5k3h9352bg94y1ds7c52azf0wn"))

(define rust-crc32fast-1.5.6
  (crate-source "crc32fast" "1.5.6"
                "0ib9brzcw1m9i48941zxx1figfq662qzzd1qcfrb0wgangyfi6px"))

(define rust-crokey-1.5.1
  (crate-source "crokey" "1.5.1"
                "1wk608z803751lfz8r5iq4ya3hy7kbkzw5xaipsbcw5sbn6my7y4"))

(define rust-crokey-proc-macros-1.5.1
  (crate-source "crokey-proc_macros" "1.5.1"
                "066lh6ykwwdyyhqbby06gb7in4l185bxbc95h1a16aa14qhi599c"))

(define rust-crossbeam-0.8.5
  (crate-source "crossbeam" "0.8.5"
                "07nz85g99gyf8f1m4pznzllzi61fsg6s96grq9x5ywh7i36hc577"))

(define rust-defmt-0.3.101
  (crate-source "defmt" "0.3.101"
                "0lyvrlvpvzvdjzb1m3firjq1s4mbsh9sj1gnim2kqdqfcrvzkvjd"))

(define rust-defmt-1.2.0
  (crate-source "defmt" "1.2.0"
                "1qg3w0w7f0fn74xp60aci37swsjz6hbrqp3pngbm9js0qxd7k874"))

(define rust-defmt-macros-1.2.0
  (crate-source "defmt-macros" "1.2.0"
                "0rl3dlnl8lc4dqzdnr6q0vrpjz3qmdca5641334rbi4rpmbb02w4"))

(define rust-defmt-parser-1.1.0
  (crate-source "defmt-parser" "1.1.0"
                "1849z1vp502s77sip4wzj6jimjl6x5vr7b2ivp2mds1dzdlqz5bi"))

(define rust-encoding-rs-0.8.44
  (crate-source "encoding_rs" "0.8.44"
                "1xb9w64hibnyh68sfh9qll8h43k3716j5nzr0jdqdaq4wxsk29c9"))

(define rust-encoding-rs-io-0.1.8
  (crate-source "encoding_rs_io" "0.1.8"
                "08hbw2v9wshcpwzxcfj5iiki9f8dm29q44ww9dwzzv25f22gx8zv"))

(define rust-filetime-0.2.30
  (crate-source "filetime" "0.2.30"
                "1mxy9l7kls28dipa56ryw4y3spa9gwpmz9qh9h6ij0hrkxx5w9g1"))

(define rust-find-msvc-tools-0.1.16
  (crate-source "find-msvc-tools" "0.1.16"
                "1j5r41nkns8g6na58c7k3d7yspclhd8d9rsik9awczbps48g2i1y"))

(define rust-gix-0.85.0
  (crate-source "gix" "0.85.0"
                "19kcx5510pbpyqzl3diydxg2idxbz35dv045xzgq8i7wxcw2x2zs"))

(define rust-gix-actor-0.41.2
  (crate-source "gix-actor" "0.41.2"
                "0nrcwp4gg54pg8f65wcy9agfaaqvqrx13r6bcnlb4dgxss531y9k"))

(define rust-gix-attributes-0.33.2
  (crate-source "gix-attributes" "0.33.2"
                "192v5qr3qi0qnwjnfwmb4sflqc7hxcgcdkd68h3mqhgds240id1r"))

(define rust-gix-bitmap-0.3.3
  (crate-source "gix-bitmap" "0.3.3"
                "1xv6a0vw2dpddz104jmdgrwz9zkmcib3pqgnwsb8pn7ms0cd3lbw"))

(define rust-gix-chunk-0.7.3
  (crate-source "gix-chunk" "0.7.3"
                "1k61b7a4qd6f113pzd2fq2rzzvyy0lslf52philaaaxirbjp3a5j"))

(define rust-gix-command-0.9.2
  (crate-source "gix-command" "0.9.2"
                "04lv6wfzfah2vgx1kndfm828lhdp3992s7c7c6l7pvznrnn66hyg"))

(define rust-gix-config-0.58.0
  (crate-source "gix-config" "0.58.0"
                "10z5mp2prk036ij7a44insp8gfamwr6as92wafg7bbydqikg56x2"))

(define rust-gix-date-0.15.6
  (crate-source "gix-date" "0.15.6"
                "0rs5z8k9va5lwzfmcwgd1qg8py3hwn6l41mp15k2k266rplbjivy"))

(define rust-gix-diff-0.65.0
  (crate-source "gix-diff" "0.65.0"
                "1wx5i3zj433xkmmxwplmnq85xqvhywbd871s41w2vygdjindbilj"))

(define rust-gix-dir-0.27.0
  (crate-source "gix-dir" "0.27.0"
                "07zh1f655x6zy88spxw6gzy83yrdsiwh6k6b3hv2jvlw5fx8y290"))

(define rust-gix-discover-0.53.0
  (crate-source "gix-discover" "0.53.0"
                "08m76gdv52g6bkfpnspniymrbb2kwfmjflk46x9xih8h7frda96n"))

(define rust-gix-error-0.2.5
  (crate-source "gix-error" "0.2.5"
                "0agknnfggffbwzfynvv4vd98isvg7b0d75iw58dyfi6rkwq954ja"))

(define rust-gix-filter-0.32.0
  (crate-source "gix-filter" "0.32.0"
                "173m2brdma1ifg913y1nwkbh6wa5dcv9y8svcxwc4a3rz4pgni36"))

(define rust-gix-hashtable-0.15.2
  (crate-source "gix-hashtable" "0.15.2"
                "0knjk5xgvgc8ivjy2zb91b3dw6q7iia58gy8kdr1q38z15a1s9ky"))

(define rust-gix-imara-diff-0.2.5
  (crate-source "gix-imara-diff" "0.2.5"
                "15bmfcdq980gvq2gg6zkihxiharbs0dq2cr2m29r9168zb7xi48w"))

(define rust-gix-index-0.53.0
  (crate-source "gix-index" "0.53.0"
                "10d6cfgldkydkyyfa8gjnj66rqh3dv8rlpjrx917akasxj15zm1n"))

(define rust-gix-object-0.62.0
  (crate-source "gix-object" "0.62.0"
                "0gkq8875sybq6q7g998g295bl4xkciv356p0kwgy9hgaqfpki6q1"))

(define rust-gix-odb-0.82.0
  (crate-source "gix-odb" "0.82.0"
                "0akqbd9xnrzmfz39znj8gxawln9b18363vnfbr2dvyd0dygwbbbz"))

(define rust-gix-pack-0.72.0
  (crate-source "gix-pack" "0.72.0"
                "12vmrp49pyvchgyddy7icfqz08z6m3l0phhzrz8hqb6d4qbpygna"))

(define rust-gix-path-0.12.6
  (crate-source "gix-path" "0.12.6"
                "0xfl0blfminbvagrvcrj546kcj2sq2cgscxxphyfhzd6kq16zz1q"))

(define rust-gix-protocol-0.63.0
  (crate-source "gix-protocol" "0.63.0"
                "1wj1w3hfclxm8cvai18b170s0j5mpp820fyvf86g4bgawjx6i14p"))

(define rust-gix-ref-0.65.0
  (crate-source "gix-ref" "0.65.0"
                "0knjjgwqxrf31yz3q5cg6ijgdbvnhd8x7xnykm3gimypvzhvrgwv"))

(define rust-gix-refspec-0.43.0
  (crate-source "gix-refspec" "0.43.0"
                "0kwxb80w8ks4r8ckyamhfji3yx4061w9i91drxchnm51n57nmhvv"))

(define rust-gix-revision-0.47.0
  (crate-source "gix-revision" "0.47.0"
                "0vwq7q79h08qr3kww781q7hh8b4kln5p5cz31dpc1f8yqb1pal48"))

(define rust-gix-revwalk-0.33.0
  (crate-source "gix-revwalk" "0.33.0"
                "0mcld0z12kj5bsjwfk3h7a48s052fphhpghbsz9r6laql9ygw4cg"))

(define rust-gix-sec-0.14.2
  (crate-source "gix-sec" "0.14.2"
                "0byf8x789mgxs30zwckq601y6dyd09bq56gj6vm0mmf1ab0yckxg"))

(define rust-gix-status-0.32.0
  (crate-source "gix-status" "0.32.0"
                "0bm72g7kpz8p39zprjggbjwsw3y3f2y2r0qpjbwi44nvflzjkhxf"))

(define rust-gix-submodule-0.32.0
  (crate-source "gix-submodule" "0.32.0"
                "1j0srl03hqqnd8cbq9sxvjn02ybvk8z3nqvbp8w0pnnbyyagbyd7"))

(define rust-gix-tempfile-23.0.2
  (crate-source "gix-tempfile" "23.0.2"
                "0zxizmbhrym4fhbj48mqvriawy2c3g3lqi2fz1xyd11l8h90ixkf"))

(define rust-gix-trace-0.1.21
  (crate-source "gix-trace" "0.1.21"
                "0508lrknnm0c2g27dlbjdbyyw7smkj1543g54dck6569klfvhgmy"))

(define rust-gix-transport-0.57.2
  (crate-source "gix-transport" "0.57.2"
                "1czw901czadlwbpa1hblxxxhipgrqymjv75ayaigkchzmpvp8s0q"))

(define rust-gix-traverse-0.59.0
  (crate-source "gix-traverse" "0.59.0"
                "18b23c9c3rjjxjdmzdmyjf99vg5rplfw6vk6myxnaxcpyalcqqjh"))

(define rust-gix-url-0.36.2
  (crate-source "gix-url" "0.36.2"
                "0aabbfwd07dgaizkqj5v40d0xzg095imdwbir3wyb83dx5q8xmjp"))

(define rust-gix-utils-0.3.6
  (crate-source "gix-utils" "0.3.6"
                "15qa4ikwwly6m052wx4h4961dy30b04g0xnc8sj5i55lj5jc988d"))

(define rust-gix-validate-0.11.4
  (crate-source "gix-validate" "0.11.4"
                "0sjsakvb86swhznhxdf8j92xgigmlmxbvaxxp01sin1yys08gbjd"))

(define rust-gix-worktree-0.54.0
  (crate-source "gix-worktree" "0.54.0"
                "0dkhwbc22bmak0yvirl7iqpml2ay220drnbf1h2r5595dzb9wfcj"))

(define rust-gix-worktree-stream-0.34.0
  (crate-source "gix-worktree-stream" "0.34.0"
                "03w4fq8z9r0zwhlxsm28l86m6z3p2l04nr4cv454f1csr1waiwsm"))

(define rust-glob-0.3.4
  (crate-source "glob" "0.3.4"
                "02zby4rsidb2ksrnysyrsaap7rk6wpp7vl5chflndafhl5gaisz4"))

(define rust-globset-0.4.22
  (crate-source "globset" "0.4.22"
                "1q5fwlqmy351ji9zghv2czxagy0hnrvkn80lij9v8j0by83pl8bi"))

(define rust-hashbrown-0.17.2
  (crate-source "hashbrown" "0.17.2"
                "1g1194xfmdlc8wl098vwg4cqxfh51jwsxyk28glb5zx5lqhslpkk"))

(define rust-icu-casemap-2.4.0
  (crate-source "icu_casemap" "2.4.0"
                "155bh5dv5dr4icd6gcnqarbw95s7bp16w6h7ms07n9j9jcz18vqs"))

(define rust-icu-casemap-data-2.4.0
  (crate-source "icu_casemap_data" "2.4.0"
                "0fnzxvn5smd2sqnzkbp0yvj3knfsnlmbqmdgjqb72dw540hw79bi"))

(define rust-icu-collections-2.4.0
  (crate-source "icu_collections" "2.4.0"
                "1p85w6wf2bfyv1ffbgzln8n440nczv8kw9k3iknhy56kl110l2gy"))

(define rust-icu-locale-core-2.4.0
  (crate-source "icu_locale_core" "2.4.0"
                "1h44m6jbiff814wpllybb93010nhlb7l28acvk82hrbwq5brpli5"))

(define rust-icu-locale-fallback-2.4.0
  (crate-source "icu_locale_fallback" "2.4.0"
                "0g54g2m49svh5piax3c4s5r62skn3f9had19nrys72jxp7jrlvj0"))

(define rust-icu-locale-fallback-data-2.4.0
  (crate-source "icu_locale_fallback_data" "2.4.0"
                "0z58pb7xfwzwsmlili3kiqkd5f9ciwlgiga03ax3fdjw1jyyncin"))

(define rust-icu-properties-2.4.0
  (crate-source "icu_properties" "2.4.0"
                "17rpgbrwk5963yaqizl2xq3przhxdi1qdgwqz1y8y5an3jckva1f"))

(define rust-icu-properties-data-2.4.0
  (crate-source "icu_properties_data" "2.4.0"
                "1kyzmmgm1jqlfcpqr3nc0wqvnhz7a21khq81wlzicayhhapjk3xr"))

(define rust-icu-provider-2.4.0
  (crate-source "icu_provider" "2.4.0"
                "05458rwq7bnw05z1b7dfiyda0wdr56rr0481izp8ii9naqqrjc21"))

(define rust-icu-segmenter-2.4.0
  (crate-source "icu_segmenter" "2.4.0"
                "0457qxr9gjkqymm4yr740fwp3k169v8kp6zc3ccam0azc3f9bcb1"))

(define rust-icu-segmenter-data-2.4.0
  (crate-source "icu_segmenter_data" "2.4.0"
                "18xrchfahqfw1yvilba8s8byrqyykwq0f88m953lfmnh98lpsfli"))

(define rust-ignore-0.4.35
  (crate-source "ignore" "0.4.35"
                "0w22yg30dw8nmxdc6bpik8y2sm28y15a9l5y0akbsxjy21gps2nz"))

(define rust-indoc-2.0.8
  (crate-source "indoc" "2.0.8"
                "1lc4agds9bqf3lin6kkz2jgmahaqwrkaq1fkij5fpzvcg68jcyx3"))

(define rust-jiff-0.2.46
  (crate-source "jiff" "0.2.46"
                "0zsak2pdr6j7krzv8jwn41nw23fmzqfbdy2vk2wrlfyv6iiwcp8p"))

(define rust-jiff-core-0.1.8
  (crate-source "jiff-core" "0.1.8"
                "06rc38qrwph31vvdzixqvyfrb8myykijsf9yifdh35z5j81bi6g5"))

(define rust-jiff-static-0.2.46
  (crate-source "jiff-static" "0.2.46"
                "1fpiakx7mcjapb2q0mqqin7xw6v0ahw7wycd8fy58wyl8xsszcf7"))

(define rust-jiff-tzdb-0.1.10
  (crate-source "jiff-tzdb" "0.1.10"
                "1wh8738bn09kj9vzvpj8kvfkmwx9gdh9f8z8c2yna917rjigr009"))

(define rust-kstring-2.0.0
  (crate-source "kstring" "2.0.0"
                "0isp7kmk4q0qxpcd877q77ykgb3ryfbmj18djmnwv8c210sncc7c"))

(define rust-lazy-regex-3.6.2
  (crate-source "lazy-regex" "3.6.2"
                "0rwz871b2b2cw9baigpqpjgxv7njll51gjf8vjgs4819lblcr8ph"))

(define rust-lazy-regex-proc-macros-3.6.2
  (crate-source "lazy-regex-proc_macros" "3.6.2"
                "19mshs9gbnjmfq4xqzgnvp95yi068vn5089bzysfswcc3lgln7kg"))

(define rust-litrs-1.1.0
  (crate-source "litrs" "1.1.0"
                "0xc15nqb4hw0k9m0m4bdm55cj6gynbr7jrg6msgm5kj7isbi9dh2"))

(define rust-memmap2-0.9.12
  (crate-source "memmap2" "0.9.12"
                "0my158ms3h2akj1l8bzabwjz1v9jkw8klcg82am2bk4yb8as233b"))

(define rust-open-5.4.5
  (crate-source "open" "5.4.5"
                "15faqj24cm451lhj148x9xxhlji9ckqb4vl9sq269ljsfa78p34d"))

(define rust-ordered-float-5.5.1
  (crate-source "ordered-float" "5.5.1"
                "1aq0yvv3fk65mvgmd4vv8ycwlyri9nvkb1b3aq4w6172w5n00nbz"))

(define rust-pin-project-lite-0.2.19
  (crate-source "pin-project-lite" "0.2.19"
                "1zhg936sbx39c5mxhs1y9b2xdg3wd2bfxmzzyb9and0v0bawh87i"))

(define rust-ptr-meta-0.3.2
  (crate-source "ptr_meta" "0.3.2"
                "1h0cyxzaw3m9mj0gr6d59p7mxwkn3cwgg3k2x3dir4lcp4bahgbl"))

(define rust-ptr-meta-derive-0.3.2
  (crate-source "ptr_meta_derive" "0.3.2"
                "1l6b3zzdc6r8acwr2aqwx9l22i8b898rsz3svgadb1gi6ajrr38w"))

(define rust-rancor-0.1.3
  (crate-source "rancor" "0.1.3"
                "0wi5gplf0v6hvcv23g1m4cx2kdikdnn9qg9pdzb5bnzws1148lwv"))

(define rust-rand-0.10.4
  (crate-source "rand" "0.10.4"
                "04cv998yj3apwm1hcizych49yl6bhbzc613g8s8aavkyqrvs4vwg"))

(define rust-rend-0.5.4
  (crate-source "rend" "0.5.4"
                "0h322w0nak1s3jwprm6i0sdn2bj1520xc47y0qa8fvpr0w3sffv6"))

(define rust-rkyv-0.8.18
  (crate-source "rkyv" "0.8.18"
                "16fkq8jyzckzjm10cv6wa5yab5vxgd7ra1hlmda085yany9n0xyr"))

(define rust-rkyv-derive-0.8.18
  (crate-source "rkyv_derive" "0.8.18"
                "0vmhkfnz6b7dn1qzckqjdy39fg525salhinn8jfq7pf799hfy98w"))

(define rust-serde-spanned-1.1.3
  (crate-source "serde_spanned" "1.1.3"
                "10mpm2i41lx4jnp530fjk942myplsibbm302mx8cawcl6q57w64w"))

(define rust-sha1-0.10.7
  (crate-source "sha1" "0.10.7"
                "1f632d529qzz95yrprr632w1fxqkrv6b6jksjc11vnzl049lay59"))

(define rust-sha2-0.11.3
  (crate-source "sha2" "0.11.3"
                "072jwg7zdqv4b9v2mlprss2idxmwijcgq8s4hfzn8a6563a86042"))

(define rust-signal-hook-0.4.6
  (crate-source "signal-hook" "0.4.6"
                "0x1a06g3wn874zc0z6c09g5z03bb5abs7q3ss6dafb3pzmx49xs9"))

(define rust-sonic-number-0.1.3
  (crate-source "sonic-number" "0.1.3"
                "1l0hc660bdnx4jk934jaj1qdn41w8j5sz8skq4pr4pr9byh51hyp"))

(define rust-sonic-rs-0.5.12
  (crate-source "sonic-rs" "0.5.12"
                "0kfpdaisfbfbllj42vmi7wz1as8n6fd0n4q1147inz5xlwdpx9br"))

(define rust-steel-core-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-core" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-steel-derive-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-derive" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-steel-doc-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-doc" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-steel-gen-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-gen" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-steel-parser-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-parser" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-steel-quickscope-0.3.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-quickscope" "0.3.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-steel-rc-0.8.3.b4c8eb6
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/mattwparas/steel.git")
          (commit "b4c8eb61d75926527ef56a15d61ef09cc7a1bbc2")))
    (file-name (git-file-name "rust-steel-rc" "0.8.3.b4c8eb6"))
    (sha256 (base32 "02kyp0yxl7nvfdzlhbq6rgs0zml73yp7gc29jabyw3gpfciccc0i"))))

(define rust-thin-vec-0.2.21
  (crate-source "thin-vec" "0.2.21"
                "0gm6kc1z58h5gaw2ad5pbvkpbm6gprkf4dwx757lmjrqhyxbk96n"))

(define rust-tinystr-0.8.5
  (crate-source "tinystr" "0.8.5"
                "06l0g5wy57a43bd1qvk92xd5dpnz3qk949vbx3wmhk8m73141j5b"))

(define rust-toml-1.2.3+spec-1.1.0
  (crate-source "toml" "1.2.3+spec-1.1.0"
                "0wyhhdmlk1ynnja8azr2pd92x7pvyglpdzl9xr1zmhc5jipg5c96"))

(define rust-toml-datetime-1.1.3+spec-1.1.0
  (crate-source "toml_datetime" "1.1.3+spec-1.1.0"
                "0jbfdgsl0vw6f394cifqm62d8q0aiiima891v2i7c8fdhg42agqp"))

(define rust-toml-parser-1.1.7+spec-1.1.0
  (crate-source "toml_parser" "1.1.7+spec-1.1.0"
                "06j3yfigg3h1jyxhcyf8vqrb3xbrc5p35a4ipp1nd5ws0ip8vchb"))

(define rust-toml-writer-1.2.0+spec-1.1.0
  (crate-source "toml_writer" "1.2.0+spec-1.1.0"
                "0fp14qh313y31pqddn2bhk01l7ygx70f9fxfhgpma77i01vvp780"))

(define rust-unicase-2.10.0
  (crate-source "unicase" "2.10.0"
                "13x2h9s4jhch7rknqkqb1pb35irpj00fswy9ssgh0dm0qsnc6z1m"))

(define rust-utf-types-1.0.0
  (crate-source "utf_types" "1.0.0"
                "1dhbsnxfxxbg9a13anjfax5i7jyd51nkngs5g1r3c2lqhr944frs"))

(define rust-utf8-iter-1.1.0
  (crate-source "utf8_iter" "1.1.0"
                "1w7d0f7xc46qfmb7m6zy5y6in1mblmzbhcyhx766zhkiwp9xjfxg"))

(define rust-walkdir-2.5.1
  (crate-source "walkdir" "2.5.1"
                "00sl8ykyfwcpr9xwdjh1nawdkjhz0238a398h94n1i2jfidjjbml"))

(define rust-windows-link-0.101.0
  (crate-source "windows-link" "0.101.0"
                "1r5w8y4aj42j1ikqw3axgxsgmmgqx9irl1k55g3418jkmqm7prgl"))

(define rust-windows-sys-0.101.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "windows-sys" "0.101.0"
                "0b01sbrijg62hhmnpxiv8c35n24k1n7pbxipfk4691j5bygxzlpf"))

(define rust-yoke-0.8.4
  (crate-source "yoke" "0.8.4"
                "1cs06ci8h7pdhr3wzwrnslmc0cb9fhd571awsbdvf063yvyg6zj1"))

(define rust-zerocopy-0.8.66
  (crate-source "zerocopy" "0.8.66"
                "0apldxqs5yj8qq99ldlsb8cbfjix9f2n1bq8qb38rz0lxrmaia6b"))

(define rust-zerocopy-derive-0.8.66
  (crate-source "zerocopy-derive" "0.8.66"
                "152zqmh8f9dw9r8aifajs9q24i3pz4108ybj8p5wzcyfjqxwm6zq"))

(define rust-zerovec-0.11.9
  (crate-source "zerovec" "0.11.9"
                "0h3amsfmvqx93grkpy576z5r7nwfxx9bvvd8gq66g8g9rycjg2pm"))

(define rust-zerovec-derive-0.11.7
  (crate-source "zerovec-derive" "0.11.7"
                "0ypr1gq2nvb4mvwawcgyknbn408dsjcy3qhsrllxjf3pykdksx63"))

(define rust-zlib-rs-0.6.9
  (crate-source "zlib-rs" "0.6.9"
                "1b2885zgfabfsn9i8xs9fh9j3l18w85h6wfk6kfxjxnpjn4r2xma"))

(define rust-cairo-rs-0.21.5
  (crate-source "cairo-rs" "0.21.5"
                "1r679k0wbrxa773cw207wmnhx8sypm4s7pmncbiay5mxq0sy27xh"))

(define rust-cairo-sys-rs-0.21.5
  (crate-source "cairo-sys-rs" "0.21.5"
                "0p14dpy8ar6gqi493nn04w5n7rp438km8icywfsma85iqs085hh6"))

(define rust-cc-1.14.0
  (crate-source "cc" "1.14.0"
                "1jczkyxhhxcziakj06cjjzira10k9lpncdsfcj3mbjwvgw23pj72"))

(define rust-cfg-expr-0.20.11
  (crate-source "cfg-expr" "0.20.11"
                "1zv3arr0gny5zwy2cpqxzq7dl8p5sy6sz78dn47j3fazfn14vm7d"))

(define rust-chacha20-0.10.2
  (crate-source "chacha20" "0.10.2"
                "01hvvbgdmqkcgs2s4f12s9wa5h2gbq05rqvypv61azlwd55mxhv5"))

(define rust-cpufeatures-0.3.2
  (crate-source "cpufeatures" "0.3.2"
                "0kxsm8x6qca563r04815yb4j49afvj7zh6k7ypzixagw7gspaa3r"))

(define rust-data-encoding-2.11.1
  (crate-source "data-encoding" "2.11.1"
                "01hzn6jwv19320gvk85vvvay5ljhx12srvicz292fvpl3mas90s5"))

(define rust-field-offset-0.3.6
  (crate-source "field-offset" "0.3.6"
                "0zq5sssaa2ckmcmxxbly8qgz3sxpb8g1lwv90sdh1z74qif2gqiq"))

(define rust-find-msvc-tools-0.1.18
  (crate-source "find-msvc-tools" "0.1.18"
                "1hb0246jmyc8dd4baa85cg7mm9l7fq6xlv320jhsfjcbpjjqbpsb"))

(define rust-futures-sink-0.3.34
  (crate-source "futures-sink" "0.3.34"
                "07cfvrgc3vxk6sw5g8a8dnrm1mzg6d5mwy08ywa1sgyhyxml4i0r"))

(define rust-gdk-pixbuf-0.21.5
  (crate-source "gdk-pixbuf" "0.21.5"
                "0350zm38d7sf3ilnwy9fxyhajbdslvjdcm7xxlk4dn6dwcwhvfyy"))

(define rust-gdk-pixbuf-sys-0.21.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gdk-pixbuf-sys" "0.21.5"
                "1rqc1bv3ln6hx4a4bn3jagz75dzhmy96hkyx4lg5blm3p58av5dx"))

(define rust-gdk4-0.10.3
  (crate-source "gdk4" "0.10.3"
                "1gxzhk55r0nh48ld7l1j700cc6jqh8jvvzw8bph4qjmy5chn8rbm"))

(define rust-gdk4-sys-0.10.3
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gdk4-sys" "0.10.3"
                "0d5hk2agfifnn0hgcjyb4lcrvrdlaxgkzj6w99m854gmrjrybm56"))

(define rust-gdk4-wayland-sys-0.10.3
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gdk4-wayland-sys" "0.10.3"
                "1syg0nwpckdrkg0bnq7v9w894xsas66qnbdb05gv3ax1x55alffp"))

(define rust-getrandom-0.4.4
  (crate-source "getrandom" "0.4.4"
                "0gwg306rk0gnssq865nm4svq662rphzk0b8jasbpg2h4vmn3fxaz"))

(define rust-gio-0.21.5
  (crate-source "gio" "0.21.5"
                "06l1nlq5r0dvm0xmhrpgvs8ypx7jcb3vgihxwrvb8s0cc2zlizy5"))

(define rust-gio-sys-0.21.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gio-sys" "0.21.5"
                "08hgv0lqm94hyhdisjrl52bg9699c9ibp6zzr2301r58vf4gww80"))

(define rust-gl-0.14.0
  (crate-source "gl" "0.14.0"
                "015lgy3qpzdw7mnh59a4y4hdjq1fhv7nkqlmh1h6fzc212qxlkm9"))

(define rust-glib-0.21.5
  (crate-source "glib" "0.21.5"
                "12xxy5js4bfpjz9k6831xj090r5y37g30wrvawxwx43c5qy15phn"))

(define rust-glib-macros-0.21.5
  (crate-source "glib-macros" "0.21.5"
                "05vzv1m4dg1cpkakxk3n1846acv4fhwhghq1zsbaca0j61svcnfg"))

(define rust-glib-sys-0.21.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "glib-sys" "0.21.5"
                "0v1ymxb51sbwv242slq21kbn8g38j2day53f52kn9r4sl6iy359d"))

(define rust-gobject-sys-0.21.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gobject-sys" "0.21.5"
                "157jv8ga4f7p4vrn4mmg84lrl0ly3kz9kjzkfm2qz88r1pd3bjid"))

(define rust-graphene-rs-0.21.5
  (crate-source "graphene-rs" "0.21.5"
                "1yg23ws354622ya5qccwvf9gpjn188vhkrz1pzc3yrnvr4506c17"))

(define rust-graphene-sys-0.21.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "graphene-sys" "0.21.5"
                "14zxhk20yypksyh8kx14xf5ddhjifcmzcjh49cg29bd93q4k4pli"))

(define rust-gsk4-0.10.3
  (crate-source "gsk4" "0.10.3"
                "0lx17acgawg9xn216lgikcdpy1lxjvhqk2q2mazcb5jqijfxwmg7"))

(define rust-gsk4-sys-0.10.3
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gsk4-sys" "0.10.3"
                "1xzlf8yidajc86cm7fcmn5br11lgdn3l242z0s1g8ihi75r19sbw"))

(define rust-gstreamer-0.24.5
  (crate-source "gstreamer" "0.24.5"
                "08shjvd85qdrv3msqbfi7h9ak08my7v1jgdgxyd8v8rw4bdm30hy"))

(define rust-gstreamer-app-0.24.5
  (crate-source "gstreamer-app" "0.24.5"
                "088rh5685pqi6ikym86fv3v78hd2gsa065iv2bwwv99g59xh39rx"))

(define rust-gstreamer-app-sys-0.24.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-app-sys" "0.24.5"
                "0p3jqi5zpadn69x3avaglw17jqakbaygv80m7iaflsjl5fqz3aag"))

(define rust-gstreamer-base-0.24.5
  (crate-source "gstreamer-base" "0.24.5"
                "0wj9qw0cnnm083pb0xzgiljwwq9qnb4idj35nwbyxa1046hzjxck"))

(define rust-gstreamer-base-sys-0.24.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-base-sys" "0.24.5"
                "0lmpcv7plfz38rgmy7d7zzhf8fkq8cb2cwdpniwh7axnb4slz10v"))

(define rust-gstreamer-sys-0.24.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-sys" "0.24.5"
                "0n97rxdsi2dl501417gap92c1grdkxlxb2wlhs0pprcsb4d7rlxm"))

(define rust-gtk4-0.10.3
  (crate-source "gtk4" "0.10.3"
                "1971514d9kadzj61rn28fgc4gjk77g2335sl8fpvzxy6rx9ivcmc"))

(define rust-gtk4-layer-shell-0.7.1
  (crate-source "gtk4-layer-shell" "0.7.1"
                "0j3fzfdfyp0b7aag2sij1lwabc37vzp86l3sdf8lay9nx7625m61"))

(define rust-gtk4-layer-shell-sys-0.5.2
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gtk4-layer-shell-sys" "0.5.2"
                "1k7s5qyp2w300vjrlgq1x8lzmfpbsh39fza5xvj35aw37lgli1p3"))

(define rust-gtk4-macros-0.10.3
  (crate-source "gtk4-macros" "0.10.3"
                "0hiy02q0gnfqg1bj8iycb5xmgm0jz80q2psxh521551x9ahvbkrw"))

(define rust-gtk4-sys-0.10.3
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gtk4-sys" "0.10.3"
                "1pc803r3921h44pa773qpirn3aqcrq2fibykdhb5vq8ybbz7f9c4"))

(define rust-http-1.6.0
  (crate-source "http" "1.6.0"
                "01bwhmdilbfw6wznrrsikz44yfig4nncicx5za11fbc0hb8c4zd0"))

(define rust-hyper-1.13.1
  (crate-source "hyper" "1.13.1"
                "037b4qjv4j3lqbg7prihc3rilsld4pi9939cf5pq2n9383i06h8b"))

(define rust-hyper-rustls-0.27.10
  (crate-source "hyper-rustls" "0.27.10"
                "0lvz2bxpphyxmkws5ysfnydvsd0q4smbwgy254g92irjf1afda6z"))

(define rust-hyper-util-0.1.22
  (crate-source "hyper-util" "0.1.22"
                "12i6iqv84axyf8hc57wq5gqz72c42jdbw7n3m9lgn04697q69bwl"))

(define rust-icu-normalizer-2.4.0
  (crate-source "icu_normalizer" "2.4.0"
                "16f5hzppvfl136p72ikfdpblljnqjilan8vzzs3mq83g9263njj0"))

(define rust-icu-normalizer-data-2.4.0
  (crate-source "icu_normalizer_data" "2.4.0"
                "1g4cir7jji6wlv98rkmrqv5a3jz9n46f5jd0gyizfhblzf5hiw10"))

(define rust-indexmap-2.15.0
  (crate-source "indexmap" "2.15.0"
                "0y2bl7pvzwl5wqr79py3l3w7rmj2lsdy8x8sr4h2pcxdqprxkxvr"))

(define rust-ipnet-2.12.3
  (crate-source "ipnet" "2.12.3"
                "0cy49pzixmxw6n885in5v86p1q480p6wdk022dwr8w09j5mnwz80"))

(define rust-javascriptcore6-0.5.0
  (crate-source "javascriptcore6" "0.5.0"
                "0dhp2djwfayb202dnsj71d5hkl7d0i9jzmkvh0hhy3g7wqkcpxm9"))

(define rust-javascriptcore6-sys-0.5.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "javascriptcore6-sys" "0.5.0"
                "0fs3hfgjw60j8kjj2xppry6659rw5qvmz74xiz3wca9s7zk4fz56"))

(define rust-kstring-2.0.5
  (crate-source "kstring" "2.0.5"
                "17mxj7jy9rf12rqh5lsyl6glk98g189jg6yxq0nx07kpgwmbh2bs"))

(define rust-lru-slab-0.1.3
  (crate-source "lru-slab" "0.1.3"
                "07y5xcnggc4f2ki68kzj93aycjc5z0j8y7scs4f31zx66yc4cl20"))

(define rust-memchr-2.8.4
  (crate-source "memchr" "2.8.4"
                "0dpbhrfz8165pbmsc9rfiqdi5ck5i26hzh2y1d9b2z513ydxfrj5"))

(define rust-mio-1.2.6
  (crate-source "mio" "1.2.6"
                "02ywxgxcxzyr1y8xh5j9xygsz77hrgij8bb7q2s1cs2700p2ip1c"))

(define rust-pango-0.21.5
  (crate-source "pango" "0.21.5"
                "0sgb6xls3l07f7b257rp3gjx9g6mhckhgz5pbc37l1vq41gdilaj"))

(define rust-pango-sys-0.21.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "pango-sys" "0.21.5"
                "1zbcw3b2i5ixzy0ds65z2xdvllifzh8m5xid7lqgzmbfsckndw5l"))

(define rust-pastey-0.2.3
  (crate-source "pastey" "0.2.3"
                "1d1mk45ma9w54ppws8x096q96qhqirxmj9j3hchj7fmi1087zrif"))

(define rust-quinn-0.11.12
  (crate-source "quinn" "0.11.12"
                "04cxgnriz43bzhicvvjjj0sjv8l7rbdrrx9ywfkmbhl5j4zf4la0"))

(define rust-quinn-proto-0.11.19
  (crate-source "quinn-proto" "0.11.19"
                "1gpg5d36v8wrm1hjrrz8jfcyflcnv8lva2sxl4wh8kzyap50qx8f"))

(define rust-quinn-udp-0.5.16
  (crate-source "quinn-udp" "0.5.16"
                "05phk0ragk1655pxkbfvjxxb5i5b1i4nbjjnvgsdqfc6y5yr0rmg"))

(define rust-r-efi-7.2.0
  (crate-source "r-efi" "7.2.0"
                "1i3if0m28dp9i3y941qkiprhxbvqj5y7h65sd71kcsg94xxxwplq"))

(define rust-rand-0.10.5
  (crate-source "rand" "0.10.5"
                "1mwp4smjw8j1pznn36aafghybqn5d8k6d8a72qvjyml9b94rxhy3"))

(define rust-rand-pcg-0.10.3
  (crate-source "rand_pcg" "0.10.3"
                "1psj03xmmg8qv87dxy1f0bkcyg19c6r4p659mrljqihl3qm8i5gb"))

(define rust-reqwest-0.12.28
  (crate-source "reqwest" "0.12.28"
                "0iqidijghgqbzl3bjg5hb4zmigwa4r612bgi0yiq0c90b6jkrpgd"))

(define rust-rustc-hash-2.1.4
  (crate-source "rustc-hash" "2.1.4"
                "0dlkln5c9gdqciq2m6201gh5wl0x66yviv700ykldralapghshna"))

(define rust-rustls-0.23.49
  (crate-source "rustls" "0.23.49"
                "07y1psv5wmsissblqkid6vmzhrfyxjiiqclzkjsaawjc8ag5cl2g"))

(define rust-rustls-pki-types-1.16.0
  (crate-source "rustls-pki-types" "1.16.0"
                "1yv38vs71zaxmmx8cx0w8gm0sgi5yn96bzqw3z3dh1kvvvvkabqh"))

(define rust-rustls-webpki-0.103.17
  (crate-source "rustls-webpki" "0.103.17"
                "1m9zhn7hxx8xkn16833cd6634z6l045rf72sr8zq453wi057d873"))

(define rust-serde-1.0.230
  (crate-source "serde" "1.0.230"
                "1agphjlp1ay4cakcyjnniwpyc3kn3k980d3p1k771rqyc2sahdw4"))

(define rust-serde-core-1.0.230
  (crate-source "serde_core" "1.0.230"
                "0a4xgplrx7pi5c4bhr68cgkfw90n9xg6jscnv78kin5hv7sbil8h"))

(define rust-serde-derive-1.0.230
  (crate-source "serde_derive" "1.0.230"
                "0pmqrwi79ni485v1cm8pai5qyvg9kcydapahy2qij7rx9akprbmh"))

(define rust-serde-json-1.0.157
  (crate-source "serde_json" "1.0.157"
                "1k5rgrb1glikgq6gqn0lb9zgmj6v6gc1wp5px74xyn2bhpbhgg6y"))

(define rust-serde-spanned-0.6.9
  (crate-source "serde_spanned" "0.6.9"
                "18vmxq6qfrm110caszxrzibjhy2s54n1g5w1bshxq9kjmz7y0hdz"))

(define rust-sha2-0.10.9
  (crate-source "sha2" "0.10.9"
                "10xjj843v31ghsksd9sl9y12qfc48157j1xpb8v1ml39jy0psl57"))

(define rust-socket2-0.6.7
  (crate-source "socket2" "0.6.7"
                "0yzi6daanzgjs1z9gdjzq0qp01v1x553323qbywxq3zcsfvfr0kc"))

(define rust-soup3-0.8.0
  (crate-source "soup3" "0.8.0"
                "0x5cx9jhddf1wfh91356p0nlnvcgwik5r2nf1hf4j67xbb2qykfl"))

(define rust-soup3-sys-0.8.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "soup3-sys" "0.8.0"
                "1xr0m6086crsbgf8i1xyb2m6f5sk8rn7nnwsbwpixk2nry1q60ay"))

(define rust-sync-wrapper-1.0.3
  (crate-source "sync_wrapper" "1.0.3"
                "1fxfym3nxfiywj6kfihg67m2pa8sbjgb8qnija1rnccrk2gybqiq"))

(define rust-tokio-1.54.2
  (crate-source "tokio" "1.54.2"
                "04kksrh2zimyd0177vb379h8v26aqd35y5jiv62mvhl69qyjsw7p"))

(define rust-tokio-rustls-0.26.6
  (crate-source "tokio-rustls" "0.26.6"
                "1nq5s413p6hkwrgjrpag1gi2mnjajpbszqhmhbpnkmfdq9w2dk69"))

(define rust-tokio-tungstenite-0.28.0
  (crate-source "tokio-tungstenite" "0.28.0"
                "0mzqgc94csy5ai6kx5yxj548shppq2kwdbyrsdsilhycvmn40nnj"))

(define rust-toml-0.8.23
  (crate-source "toml" "0.8.23"
                "0qnkrq4lm2sdhp3l6cb6f26i8zbnhqb7mhbmksd550wxdfcyn6yw"))

(define rust-toml-datetime-0.6.11
  (crate-source "toml_datetime" "0.6.11"
                "077ix2hb1dcya49hmi1avalwbixmrs75zgzb3b2i7g2gizwdmk92"))

(define rust-toml-edit-0.22.27
  (crate-source "toml_edit" "0.22.27"
                "16l15xm40404asih8vyjvnka9g0xs9i4hfb6ry3ph9g419k8rzj1"))

(define rust-toml-edit-0.25.21+spec-1.1.0
  (crate-source "toml_edit" "0.25.21+spec-1.1.0"
                "1946x2mzf8x8f05cfw4i7qzj3ij83qjmrc36xi1z6nyy8smpsjc8"))

(define rust-toml-write-0.1.2
  (crate-source "toml_write" "0.1.2"
                "008qlhqlqvljp1gpp9rn5cqs74gwvdgbvs92wnpq8y3jlz4zi6ax"))

(define rust-tower-http-0.6.11
  (crate-source "tower-http" "0.6.11"
                "0h08wjgs3hwnq11iwwzlmnabn1h4cl0fzd48svaccvqffkiggz2c"))

(define rust-tracing-core-0.1.37
  (crate-source "tracing-core" "0.1.37"
                "0prisppgkkpsrby6rdzb4llgzb64yvllamxknpnd09198jnnikim"))

(define rust-tungstenite-0.28.0
  (crate-source "tungstenite" "0.28.0"
                "0hll4l62lk77zqzgps04689skpk555lcpmi3hhyyn2as9v4dqa46"))

(define rust-utf-8-0.7.6
  (crate-source "utf-8" "0.7.6"
                "1a9ns3fvgird0snjkd3wbdhwd3zdpc2h5gpyybrfr6ra5pkqxk09"))

(define rust-want-0.3.2
  (crate-source "want" "0.3.2"
                "02zdlaqarwm9x3z1l0vm61mv8f6mv0kp4izgnxlfibqhv46xsk7c"))

(define rust-wasm-bindgen-futures-0.4.80
  (crate-source "wasm-bindgen-futures" "0.4.80"
                "00f5mq5rx8wzbq98svcjbb4r79i7k15d08nb1kb8ldmmghrf052y"))

(define rust-web-sys-0.3.107
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "web-sys" "0.3.107"
                "125b0y934gyfwjkd60wnqjf2irmx250dar6vwinhzv7mdxcpklfp"))

(define rust-webkit6-0.5.0
  (crate-source "webkit6" "0.5.0"
                "0p3g0zy3clvczx6mkr5zrd5w1nkr4b4n3g22cwx2sj1sp0073lxs"))

(define rust-webkit6-sys-0.5.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "webkit6-sys" "0.5.0"
                "154c0a0aabs21la0ss3icc7mj878zvfzbaln8frijjskg5r1ij2s"))

(define rust-webpki-roots-0.26.11
  (crate-source "webpki-roots" "0.26.11"
                "1agpayg5zzf7m1a01q30jahlgmn5nwggbabdhq0in008pf5c66sj"))

(define rust-webpki-roots-1.0.12
  (crate-source "webpki-roots" "1.0.12"
                "15qjddsxq07bvzb8456m3r5zazp71slqsb9ck4f73a0n3hqcjrbj"))

(define rust-winnow-0.7.15
  (crate-source "winnow" "0.7.15"
                "0i9rkl2rqpbnnxlgs20gmkj3nd0b2k8q55mjmpc2ybb84xwxjyfz"))

(define rust-xml-rs-0.8.29
  (crate-source "xml-rs" "0.8.29"
                "19y8s93sh2dx21bqlpagkixld2c66f3rln0j9k4k7zqxxnrgjl74"))


(define rust-crc32fast-1.5.2
  (crate-source "crc32fast" "1.5.2"
                "0y0f955n2hr5a8rd9nw9sr23nhjc42ddx3bjc47dnlmqssgpk9q1"))

(define rust-image-0.25.8
  (crate-source "image" "0.25.8"
                "1rwill018gn2kwzv332kfs72ns0kwwnfxwacbhvk9lk9cwzfp7sj"))

(define rust-moxcms-0.7.11
  (crate-source "moxcms" "0.7.11"
                "15qa5znj029i7677l0hdv0lwmjggrg920bhjgs3cjvydb72mg5dc"))

(define rust-pxfm-0.1.30
  (crate-source "pxfm" "0.1.30"
                "1slrnbxd0nc96sny6x50ss1sm9ci0gig0fp1w8mw0pkgm5prapfm"))

(define rust-simd-adler32-0.3.10
  (crate-source "simd-adler32" "0.3.10"
                "1sny4y2qa5mwyxx5x59ln2p02vsdh92004njlslnx98imjc9489s"))

(define rust-zlib-rs-0.6.8
  (crate-source "zlib-rs" "0.6.8"
                "04j158293bx73kv5pj1i89ai411q7fxc9zwk3wkpqgb9gj7fas5j"))

(define rust-zune-core-0.4.12
  (crate-source "zune-core" "0.4.12"
                "0jj1ra86klzlcj9aha9als9d1dzs7pqv3azs1j3n96822wn3lhiz"))

(define rust-zune-jpeg-0.4.21
  (crate-source "zune-jpeg" "0.4.21"
                "04r7g6y9jp7d4c9bq23rz3gwzlr1dsl7vdk4yly35bc4jf52rki9"))


(define rust-bytes-1.12.1
  (crate-source "bytes" "1.12.1"
                "017z19dpg4f942h051m7bpnzcgng042hhcpd7bmg7bjjqd42lrgw"))

(define rust-cc-1.6.0
  (crate-source "cc" "1.6.0"
                "0c3n82hdi355xa6z9x4zgnpjwsh1szkkcs0zl8q8nl5ggk874j7p"))

(define rust-chrono-tz-0.10.4
  (crate-source "chrono-tz" "0.10.4"
                "1hr6rmdvqwgk748g2f69mnk97fzhdkfzaczvdn0wz4pdjy2rl4x6"))

(define rust-http-1.5.0
  (crate-source "http" "1.5.0"
                "1q4wpz5hb4cf37g3jrdyffrpa6ngidmd9wrfph92fddzprl3b3ci"))

(define rust-phf-0.12.1
  (crate-source "phf" "0.12.1"
                "1dz85g1wshfca83mrq3va9rm9n8qcdjlpv1i3908y5zc9j4p6cli"))

(define rust-phf-shared-0.12.1
  (crate-source "phf_shared" "0.12.1"
                "10cr16wpmbjxd7w6k98sxw9yw3zxnzscybl9jzyq3digi045a006"))

(define rust-rustls-0.23.45
  (crate-source "rustls" "0.23.45"
                "0d6n90q52x5cjyxb6bwcnf9hwg6yb31cwr63rk8n5yfjqwqxfh8d"))

(define rust-rustls-webpki-0.103.15
  (crate-source "rustls-webpki" "0.103.15"
                "1hhanq3lz384v4nccacnjfwsyy99n3yc6m6iw8kljz8yicfwzhzk"))

(define rust-serial2-0.2.38
  (crate-source "serial2" "0.2.38"
                "0c07302614zdvb7rfya82mzr7qywq15r4lqc9v71jfvr6ny0js5i"))

(define rust-siphasher-1.0.4
  (crate-source "siphasher" "1.0.4"
                "0mn28y43123jdpskdn6r9wibmn066f7h30zkkqn88bd6hj8zxx1k"))

(define rust-smallvec-1.16.2
  (crate-source "smallvec" "1.16.2"
                "13iai5hhwyp8z0pbn8r11q4j5956jaxhcbvvf2drm17f1q7myfgr"))

(define rust-syn-3.0.6
  (crate-source "syn" "3.0.6"
                "1vmw7s58rzrs926nv5m06x7qbgswm1aa9iw3s1bj5var47kyi4w5"))

(define rust-tokio-1.53.2
  (crate-source "tokio" "1.53.2"
                "0i202ksji8q2asvii0adzgi8m0z93z3j7apn62qfh8d6qzy92pz9"))

(define rust-toml-edit-0.25.15+spec-1.1.0
  (crate-source "toml_edit" "0.25.15+spec-1.1.0"
                "0556lgzcvgfy16b8sxskr391s6cbfwnb0r4h5i4k6qw5lnaflh0k"))

(define rust-toml-parser-1.1.3+spec-1.1.0
  (crate-source "toml_parser" "1.1.3+spec-1.1.0"
                "0mjdvihdkmjd4ykh574xgii71hpxw7ns7h4n4bisqpxrz4faqf0x"))

(define rust-unicode-ident-1.0.26
  (crate-source "unicode-ident" "1.0.26"
                "0m3915ipi4zz7isncf5k1dz47ys0nq9j7l4l2n2rm03zaxwg8ifj"))

(define rust-ureq-3.4.2
  (crate-source "ureq" "3.4.2"
                "1z6pmhf27s54f3sn2ja1rnqsrnbnjq2lr5xzpl5nwwmpx45w4yls"))

(define rust-ureq-proto-0.6.4
  (crate-source "ureq-proto" "0.6.4"
                "1gl32l71mdak562scwp66vpsjr894bbbvdk1ix2rwmnarird2vzq"))

(define rust-uuid-1.27.0
  (crate-source "uuid" "1.27.0"
                "16h5h6bf5ybh1lj97lcdl41g7fqbiczpavpsb0zf3b63p4v7s9wp"))

(define rust-wayland-protocols-wlr-0.3.9
  (crate-source "wayland-protocols-wlr" "0.3.9"
                "1v3qbg18vsb3i62c6042xhjm7dcflmylzjlhl0w9kks3xmilkngg"))

(define rust-wayland-scanner-0.31.11
  (crate-source "wayland-scanner" "0.31.11"
                "1h0al3271l2w124sxlh77s1kmjg0z24ns2mk1vbnfars3d3313ik"))

(define rust-webpki-roots-1.0.9
  (crate-source "webpki-roots" "1.0.9"
                "0apja04243wz3vi26pqjg4sq8cqaac66prj490sgb1crlc4rvkbx"))

(define rust-zeroize-1.9.0
  (crate-source "zeroize" "1.9.0"
                "0kpnij2v1ig6g2mhc0bnci0lrdfdhiq40afbc0fahajqc9jiag71"))


(define rust-flate2-1.1.2
  (crate-source "flate2" "1.1.2"
                "07abz7v50lkdr5fjw8zaw2v8gm2vbppc0f7nqm8x3v3gb6wpsgaa"))

(define rust-toml-1.1.6+spec-1.1.0
  (crate-source "toml" "1.1.6+spec-1.1.0"
                "0sj0g89pyrkm9g5zaaqsdlclr98xf1chvi8jv9qsn4897xa041lj"))

(define rust-toml-writer-1.1.2+spec-1.1.0
  (crate-source "toml_writer" "1.1.2+spec-1.1.0"
                "1lk6pqf9mac3v1x6282n6a66qx5b18c8f4a23bsd0nk658x3amkx"))


(define rust-arrayvec-0.7.8
  (crate-source "arrayvec" "0.7.8"
                "0mmd8lrijbvg1qp4c5zis5dq41a3mjv2rb6bxkyj9kwaw2k6gyyk"))

(define rust-blake2-0.10.6
  (crate-source "blake2" "0.10.6"
                "1zlf7w7gql12v61d9jcbbswa3dw8qxsjglylsiljp9f9b3a2ll26"))

(define rust-blake3-1.8.5
  (crate-source "blake3" "1.8.5"
                "1khz6wq61fnr0gl1kmy4bxadc7gbcv4gbq05z4jdjhr8wqs3ra0a"))

(define rust-chacha20-0.9.1
  (crate-source "chacha20" "0.9.1"
                "0678wipx6kghp71hpzhl2qvx80q7caz3vm8vsvd07b1fpms3yqf3"))

(define rust-chacha20poly1305-0.10.1
  (crate-source "chacha20poly1305" "0.10.1"
                "0dfwq9ag7x7lnd0znafpcn8h7k4nfr9gkzm0w7sc1lcj451pkk8h"))

(define rust-clang-sys-1.9.1
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "clang-sys" "1.9.1"
                "12kqa3wywpxw3jk7n2dqz9fjm8p0qczx37y0yib3nwc0njkqnyhm"))

(define rust-constant-time-eq-0.4.2
  (crate-source "constant_time_eq" "0.4.2"
                "16zamq60dq80k3rqlzh9j9cpjhishmh924lnwbplgrnmkkvfylix"))

(define rust-convert-case-0.6.0
  (crate-source "convert_case" "0.6.0"
                "1jn1pq6fp3rri88zyw6jlhwwgf6qiyc08d6gjv0qypgkl862n67c"))

(define rust-ctor-0.2.9
  (crate-source "ctor" "0.2.9"
                "00b5vprqi4a2cr29xhqijg800b4dwkhrr5wj2kf3s7vnambpi8ij"))

(define rust-ctutils-0.4.2
  (crate-source "ctutils" "0.4.2"
                "17m2s9jv7i780k26cq2fcyslg0pakv9plwdrmygdwha1hfiiambx"))

(define rust-either-1.18.0
  (crate-source "either" "1.18.0"
                "0d7dx31sf8rakcgp63070ngb2vkjynrni866pnx879pawndgnai5"))

(define rust-fallible-iterator-0.2.0
  (crate-source "fallible-iterator" "0.2.0"
                "1xq759lsr8gqss7hva42azn3whgrbrs2sd9xpn92c5ickxm1fhs4"))

(define rust-fuser-0.18.0.7393bca
  ;; TODO REVIEW: Define standalone package if this is a workspace.
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/Ephemeral-AI-Lab/fuser.git")
          (commit "7393bca050fcbd0ed2a03f7e79bec0f8bd9755c4")))
    (file-name (git-file-name "rust-fuser" "0.18.0.7393bca"))
    (sha256 (base32 "0xgmy7np2fkc423fy1b1hw6dhvfvrd7ajzr50vrchxhrhapzyd1h"))))

(define rust-hashlink-0.12.2
  (crate-source "hashlink" "0.12.2"
                "1ywhg7p92fdslbvhqv7hc1q0an3jpjp4l5hsqk55xk6j1srg35m5"))

(define rust-jobserver-0.1.35
  (crate-source "jobserver" "0.1.35"
                "1crwgbb0wjph42ni4hqryjxlv4vlr0hyk81g76id9fpa56ysq00w"))

(define rust-libproc-0.14.11
  (crate-source "libproc" "0.14.11"
                "0mq7k52kc1m43sbnragb3ybynkq03hjr8apxbwfk1icbickxfjm5"))

(define rust-libsqlite3-sys-0.38.2
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "libsqlite3-sys" "0.38.2"
                "1s01ckmldqx09m71z5whsxrd173nhwqj6cj502rvj4zm2zphplpi"))

(define rust-mio-1.2.4
  (crate-source "mio" "1.2.4"
                "1vl6px9zy0pwhlwnw3cknsqyzkg8bcpiwiq4cgicf2fwgywfv20p"))

(define rust-napi-2.16.17
  (crate-source "napi" "2.16.17"
                "1ww4j4x42p5sjfj7n7073fgvrsaz1rfzvnlgqxrnfsfqw550qx2m"))

(define rust-napi-build-2.1.6
  (crate-source "napi-build" "2.1.6"
                "1nm6fdgp7bvr9z6sy070ivqmdz2kl8dy11m7akigd0y0ayjwz2p2"))

(define rust-napi-derive-2.16.13
  (crate-source "napi-derive" "2.16.13"
                "035bp25a2zp5vvlcrk1jqfwlwpwx9d1h2dzi6iyky8mcv22jbgkw"))

(define rust-napi-derive-backend-1.0.75
  (crate-source "napi-derive-backend" "1.0.75"
                "1gwiziraxb5byj2yr6ayi39ir4lyx3iqrnk6mv392vmpxslslf8n"))

(define rust-napi-sys-2.4.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "napi-sys" "2.4.0"
                "18sfjqbvf2lj602rbhavvks1zkhhlaa5a0y1zqql6wrsxkl04y22"))

(define rust-native-tls-0.2.18
  (crate-source "native-tls" "0.2.18"
                "1wmv0g5p6jwyyslyw88w5fv9kc9qvjd1hi2d4sfl4qm19vhh0ma6"))

(define rust-openssl-0.10.81
  (crate-source "openssl" "0.10.81"
                "0ibsv2ppsjrp62jqyzprhay9vczk1bw9xvdr3h4h7fxsy0kkm0kp"))

(define rust-openssl-probe-0.2.2
  (crate-source "openssl-probe" "0.2.2"
                "1c90103d6q2qqf2ihgd9dxhczi8kk97bg52fnzb2y4sl2x0nn0vy"))

(define rust-openssl-sys-0.9.117
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "openssl-sys" "0.9.117"
                "159nf6jsqnmsynkh6gjzx088q1ifll7v88sss8qdk363n9mpwzml"))

(define rust-postgres-0.19.14
  (crate-source "postgres" "0.19.14"
                "1g852rl6m91sgv6cw99bna18j90xg26ggd7ajjiza90bmbh21b9k"))

(define rust-postgres-native-tls-0.5.3
  (crate-source "postgres-native-tls" "0.5.3"
                "1g1ycmmvjk4zjr01dzqk8x47dq8an6hm7wga7l67wiw1pd3xxx7y"))

(define rust-postgres-protocol-0.6.12
  (crate-source "postgres-protocol" "0.6.12"
                "0565lrm7x316l60bny4xnnnxawzl6j1wflc022cyjiiw90y8x008"))

(define rust-postgres-types-0.2.14
  (crate-source "postgres-types" "0.2.14"
                "1gk8kf4x8h6x34k6jiqafh7pl233pqd1p0gaydljv4rj97dsj745"))

(define rust-rand-0.10.3
  (crate-source "rand" "0.10.3"
                "1bxlhj4m9zrgfgk1yirf0nny86izrngscydfx9w387n9rfbgpjb5"))

(define rust-regex-1.13.1
  (crate-source "regex" "1.13.1"
                "1391a0a4100ik8cp7l577p3ip3haqq03rd9c5vdr7vcfdixj687h"))

(define rust-regex-syntax-0.8.11
  (crate-source "regex-syntax" "0.8.11"
                "1m25h5q2wp976fb9gc3dsc9l99svcvd5cri8lncb51c46ydgzxnn"))

(define rust-rusqlite-0.40.2
  (crate-source "rusqlite" "0.40.2"
                "1cxmqcl6k6j9v1r8vypfn7h9bzs0bjrp2biardrkr1z3ldyskwi3"))

(define rust-schannel-0.1.30
  (crate-source "schannel" "0.1.30"
                "1das969n0zgq630zx56mcw062aky4g57fdl19nxl3s4f9m13rclw"))

(define rust-security-framework-3.7.0
  (crate-source "security-framework" "3.7.0"
                "07fd0j29j8yczb3hd430vwz784lx9knb5xwbvqna1nbkbivvrx5p"))

(define rust-security-framework-sys-2.17.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "security-framework-sys" "2.17.0"
                "1qr0w0y9iwvmv3hwg653q1igngnc5b74xcf0679cbv23z0fnkqkc"))

(define rust-smallvec-1.16.0
  (crate-source "smallvec" "1.16.0"
                "03qz1zl899bzxzh8zr7lmi5hgcgla9zs78sacmawaqd81bsl5gmr"))

(define rust-snow-0.9.6
  (crate-source "snow" "0.9.6"
                "119g3wk6pw27h7yj3dn3nim6f2fiqjny23w6mfw17rv8w2z4h2c5"))

(define rust-stringprep-0.1.5
  (crate-source "stringprep" "0.1.5"
                "1cb3jis4h2b767csk272zw92lc6jzfzvh8d6m1cd86yqjb9z6kbv"))

(define rust-syn-3.0.5
  (crate-source "syn" "3.0.5"
                "1yc9vbm1wqs68fyj5f1f3f9isyh6i7wpxccvfrgpfnzn200jxpqj"))

(define rust-tokio-postgres-0.7.18
  (crate-source "tokio-postgres" "0.7.18"
                "1lq972lnjld23z9q2zf69dslkl0dbdqchdcn2k6vkmgnh39gfa55"))

(define rust-tokio-util-0.7.20
  (crate-source "tokio-util" "0.7.20"
                "0jwagxx9vr940rlxjh0y7zimd2cbxqbjym5nz73byvm93d2wyr74"))

(define rust-unicode-normalization-0.1.25
  (crate-source "unicode-normalization" "0.1.25"
                "1s76dcrxw7vs32yhpi0p074apdc3s7lak7809f3qvclwij3zdm2z"))

(define rust-web-sys-0.3.106
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "web-sys" "0.3.106"
                "195bd1m14w3hsw5fg3sr938mh7y4cb260d0sq6a6brffxjfin9l8"))

(define rust-zerocopy-0.8.57
  (crate-source "zerocopy" "0.8.57"
                "0wr85plmrkz0nh5grbqap23l9ghqq4mq1ip4x759q23dyflh4lfk"))

(define rust-zerocopy-derive-0.8.57
  (crate-source "zerocopy-derive" "0.8.57"
                "1g5js10p1q1d7wn6b74wjvrjznv34x5cfxpj7jj8s9a4mgsh2v0l"))

(define rust-zstd-sys-2.0.16+zstd.1.5.7
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "zstd-sys" "2.0.16+zstd.1.5.7"
                "0j1pd2iaqpvaxlgqmmijj68wma7xwdv9grrr63j873yw5ay9xqci"))


(define rust-adler32-1.2.0
  (crate-source "adler32" "1.2.0"
                "0d7jq7jsjyhsgbhnfq5fvrlh9j0i9g1fqrl2735ibv5f75yjgqda"))

(define rust-ansi-to-tui-9.0.0
  (crate-source "ansi-to-tui" "9.0.0"
                "116agals2xm8a90iixhaimvnqcjapqcz6mjjbjjvgyg5g3hrg0w1"))

(define rust-approx-0.5.1
  (crate-source "approx" "0.5.1"
                "1ilpv3dgd58rasslss0labarq7jawxmivk17wsh8wmkdm3q15cfa"))

(define rust-ar-archive-writer-0.5.5
  (crate-source "ar_archive_writer" "0.5.5"
                "1v65ddqp4vywcrzha5l32lyyqhyalh6cz76is6wgqdpzgwc5wgjj"))

(define rust-bit-set-0.5.3
  (crate-source "bit-set" "0.5.3"
                "1wcm9vxi00ma4rcxkl3pzzjli6ihrpn9cfdi0c5b4cvga2mxs007"))

(define rust-bit-vec-0.6.3
  (crate-source "bit-vec" "0.6.3"
                "1ywqjnv60cdh1slhz67psnp422md6jdliji6alq0gmly2xm9p7rl"))

(define rust-by-address-1.2.1
  (crate-source "by_address" "1.2.1"
                "01idmag3lcwnnqrnnyik2gmbrr34drsi97q15ihvcbbidf2kryk4"))

(define rust-bytecount-0.6.9
  (crate-source "bytecount" "0.6.9"
                "0pinq0n8zza8qr2lyc3yf17k963129kdbf0bwnmvdk1bpvh14n0p"))

(define rust-compact-str-0.9.1
  (crate-source "compact_str" "0.9.1"
                "1aq0vx3xnaxf9k8p1pwch5v5av0xj2ddq2av25aa76jd4z1d3zcx"))

(define rust-critical-section-1.2.0
  (crate-source "critical-section" "1.2.0"
                "02ylhcykxjc40xrfhk1lwc21jqgz4dbwv3jr49ymw733c51yl3kr"))

(define rust-csscolorparser-0.6.2
  (crate-source "csscolorparser" "0.6.2"
                "1gxh11hajx96mf5sd0az6mfsxdryfqvcfcphny3yfbfscqq7sapb"))

(define rust-dary-heap-0.3.9
  (crate-source "dary_heap" "0.3.9"
                "1ghfwvax6l79bfc2vgkh1qir49bwg81byyxpr2bg05f1bcr3l7lb"))

(define rust-deltae-0.3.2
  (crate-source "deltae" "0.3.2"
                "1d3hw9hpvicl9x0x34jr2ybjk5g5ym1lhbyz6zj31110gq8zaaap"))

(define rust-fancy-regex-0.11.0
  (crate-source "fancy-regex" "0.11.0"
                "18j0mmzfycibhxhhhfja00dxd1vf8x5c28lbry224574h037qpxr"))

(define rust-finl-unicode-1.5.1
  (crate-source "finl_unicode" "1.5.1"
                "0mh4cr7ihgiq5b7xl9b76rga9vh68ma9ax6b17w7557914qx7ph9"))

(define rust-fixedbitset-0.4.2
  (crate-source "fixedbitset" "0.4.2"
                "101v41amgv5n9h4hcghvrbfk5vrncx1jwm35rn5szv4rk55i7rqc"))

(define rust-flate2-1.1.11
  (crate-source "flate2" "1.1.11"
                "1i44w2j9sw5lqvkrw0d0d3dnn84zrz3nzlsyyrq6wr3b68l4jvb2"))

(define rust-getopts-0.2.24
  (crate-source "getopts" "0.2.24"
                "1pylvsmq7fillnxmd6g58r7igdrlby412q37ws41z39va2ngpr6g"))

(define rust-include-flate-0.3.5
  (crate-source "include-flate" "0.3.5"
                "1syriih5i64m3hii6wscjrajcsvg955zc5jr6xiami4sw6af8xzn"))

(define rust-include-flate-codegen-0.3.5
  (crate-source "include-flate-codegen" "0.3.5"
                "1psyqvgmyxypijv6r00k67q4h88a53xssx8yryj9w4mnfsb79lsi"))

(define rust-include-flate-compress-0.3.5
  (crate-source "include-flate-compress" "0.3.5"
                "0k80gynxx4972rf6k6rwkpjs30z22wsqjramm1ffh99kxd7pwsj7"))

(define rust-indoc-2.0.9
  (crate-source "indoc" "2.0.9"
                "0pdh70s8c2y67888lr10qqwlhcv4684v97sr5w7cs33321yj3rvn"))

(define rust-instability-0.3.14
  (crate-source "instability" "0.3.14"
                "085yvxd818iy7rad63ccg9gyv2pbs4rxm2538583gn9g3v65lfsc"))

(define rust-jieba-macros-0.12.1
  (crate-source "jieba-macros" "0.12.1"
                "0dli4iylbwzgkykpaggkh36a8bgyd9qx5lxxxdc11sfcgrax7pbv"))

(define rust-jieba-rs-0.12.1
  (crate-source "jieba-rs" "0.12.1"
                "0az23vcaia5c17wg1gdvn0rwpcq1mgx5ipjsj287kh6r554kwjir"))

(define rust-jobserver-0.1.36
  (crate-source "jobserver" "0.1.36"
                "1qhvlsb4gmdapmk9szfp4jqwq3xpa33rw7624nlyx7amgly2pkd1"))

(define rust-kasuari-0.4.13
  (crate-source "kasuari" "0.4.13"
                "02922abh5sglwxb7yi0b0xb4ydnpgqm590svh3s36q8awj84rwbj"))

(define rust-lab-0.11.0
  (crate-source "lab" "0.11.0"
                "13ymsn5cwl5i9pmp5mfmbap7q688dcp9a17q82crkvb784yifdmz"))

(define rust-libflate-2.3.3
  (crate-source "libflate" "2.3.3"
                "0y1kq3q4l4qni515qckfrghxll0vg8fms34md6n1l0dyihrn4aqd"))

(define rust-libflate-lz77-2.3.0
  (crate-source "libflate_lz77" "2.3.0"
                "1zcqw3h9a6lssfm163ykhhrzdzpbdmvq5516xxpfz2k94zj10ypz"))

(define rust-line-clipping-0.3.8
  (crate-source "line-clipping" "0.3.8"
                "0pjgrq705wmyyx9i5k015x05hrlj44lpdalc388ssi3w0cfijlp7"))

(define rust-lru-0.18.5
  (crate-source "lru" "0.18.5"
                "1dc9gxqi3rqv1zpphix7f62454zbsijnrdq26y766kj78y4c36pg"))

(define rust-mac-address-1.2.2
  (crate-source "mac_address" "1.2.2"
                "0aaakg5028x32qnsrdyda44p5ibdg93f9khgbvvd3qrl61blw16w"))

(define rust-memmem-0.1.1
  (crate-source "memmem" "0.1.1"
                "05ccifqgxdfxk6yls41ljabcccsz3jz6549l1h3cwi17kr494jm6"))

(define rust-nix-0.29.0
  (crate-source "nix" "0.29.0"
                "0ikvn7s9r2lrfdm3mx1h7nbfjvcc6s9vxdzw7j5xfkd2qdnp9qki"))

(define rust-nix-0.32.0
  (crate-source "nix" "0.32.0"
                "1p0vb0zv2aam7kw6qfd6p7xcdszc2p3zwrzan869kx019z9hwwvp"))

(define rust-onig-6.5.3
  (crate-source "onig" "6.5.3"
                "1qh9qyv59ca5py5x5bvmfpi9sjyhls80r20sq638jhzrk3vcphqc"))

(define rust-onig-sys-69.9.3
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "onig_sys" "69.9.3"
                "1mzd6l3vjb8iw7jwk7l99jvj279wh0d8wf4nb2w56zp70iv32s0y"))

(define rust-ordered-float-4.6.0
  (crate-source "ordered-float" "4.6.0"
                "0ldrcgilsiijd141vw51fbkziqmh5fpllil3ydhirjm67wdixdvv"))

(define rust-palette-0.7.7
  (crate-source "palette" "0.7.7"
                "0r7wf2529m3whivv49l56dc040nwngqaa1ng7nzjlz9l1mcdivnx"))

(define rust-palette-derive-0.7.7
  (crate-source "palette_derive" "0.7.7"
                "1gjn5sh46pz4wcpyb7pnw9vz9429pwdwyk4rps0rswcv50h70lw8"))

(define rust-palette-math-0.7.7
  (crate-source "palette_math" "0.7.7"
                "04mgvcld8krwgnfpwc4c8gyddv6jxawwaig3n1gk6r4djm1b2vkf"))

(define rust-pest-2.9.7
  (crate-source "pest" "2.9.7"
                "0z6xmb0pipk939afwgmcrl1fzr6ck8pkpblr1r4sny9zg55l7ks4"))

(define rust-pest-derive-2.9.7
  (crate-source "pest_derive" "2.9.7"
                "0lap3rwcp0ymkz68xn64dpnx07vpslwqm2p7kqms0c4jnhhmybq8"))

(define rust-pest-generator-2.9.7
  (crate-source "pest_generator" "2.9.7"
                "1h9sg88xj2ck9h7n778kd39p0jwga7714cwxf7mcanww2zdjaisy"))

(define rust-pest-meta-2.9.7
  (crate-source "pest_meta" "2.9.7"
                "14zj9hx0km9f2y3l5ix8cpa718y1pnh8l74bnqyzqq09izabaqw3"))

(define rust-pest-stack-guard-1.0.1
  (crate-source "pest_stack_guard" "1.0.1"
                "0f9lff1gsw9rrvl87j34kajrqgrhdz15jb2kh85qz2s1si7ibils"))

(define rust-phf-macros-0.11.3
  (crate-source "phf_macros" "0.11.3"
                "05kjfbyb439344rhmlzzw0f9bwk9fp95mmw56zs7yfn1552c0jpq"))

(define rust-plist-1.11.0
  (crate-source "plist" "1.11.0"
                "03hawq25nvqgv0inb0n4d24vvhsbva889jcp5lf2j30s33axidr4"))

(define rust-proc-macro-error-attr3-3.1.1
  (crate-source "proc-macro-error-attr3" "3.1.1"
                "1nlrfz115hhkay75nrk1faj5y6w84pdfbzcz2spf2q1k2ca4smly"))

(define rust-proc-macro-error3-3.1.1
  (crate-source "proc-macro-error3" "3.1.1"
                "0cr2am1lpa4asmayrdz9ia8mh5akv8fkp491dc824v23ndql83cg"))

(define rust-psm-0.1.32
  (crate-source "psm" "0.1.32"
                "08m67yndaikwq8kviipphi50lfb25ph7j3gp4w3rffz6k52h7kad"))

(define rust-pulldown-cmark-escape-0.11.0
  (crate-source "pulldown-cmark-escape" "0.11.0"
                "1bp13akkz52p43vh2ffpgv604l3xd9b67b4iykizidnsbpdqlz80"))

(define rust-quick-xml-0.42.0
  (crate-source "quick-xml" "0.42.0"
                "16syc42bb82hijgqg936mnwiz74x2m3zyipvschj77crvxzigca1"))

(define rust-ratatui-0.30.2
  (crate-source "ratatui" "0.30.2"
                "0zfmk50bl3ahjjq0z55h5rmx5njrvks20p80lb9cl6sy5h5blx1j"))

(define rust-ratatui-core-0.1.2
  (crate-source "ratatui-core" "0.1.2"
                "1727mqrvy80hmg5nbf0dwh68rrlnmsi76mqzkn08mqn86g27bcfb"))

(define rust-ratatui-crossterm-0.1.2
  (crate-source "ratatui-crossterm" "0.1.2"
                "1w59rh1xdvd133yxnqskxcjnf9lp2j3b8h6y4cy21a76n2iq8xan"))

(define rust-ratatui-macros-0.7.2
  (crate-source "ratatui-macros" "0.7.2"
                "056q80hzmwamv511xfygzcw0rq97hh3ypq389lza963lma6wczgd"))

(define rust-ratatui-termina-0.1.0
  (crate-source "ratatui-termina" "0.1.0"
                "1hj35knwflynqim7sxdbaarqda0f51m3hbnrb6kmgw36kqnr3gy0"))

(define rust-ratatui-termwiz-0.1.2
  (crate-source "ratatui-termwiz" "0.1.2"
                "0xz95i63n7nafpsk6jbm56h65w5dwd7j4x6bsra40x5ph01kxw7s"))

(define rust-ratatui-widgets-0.3.2
  (crate-source "ratatui-widgets" "0.3.2"
                "1l87cjanipc1bzwza1mywfn23wbzfrh3pnbpc8vwlc4irjdx3qv6"))

(define rust-rle-decode-fast-1.0.3
  (crate-source "rle-decode-fast" "1.0.3"
                "08kljzl29rpm12fiz0qj5pask49aiswdvcjigdcq73s224rgd0im"))

(define rust-signal-hook-registry-1.4.9
  (crate-source "signal-hook-registry" "1.4.9"
                "0d4ah2is73j02mc6n1p738i2r6mjlwx85wp040icv4fjln1qjs78"))

(define rust-siphasher-1.0.5
  (crate-source "siphasher" "1.0.5"
                "0kj5d26zx3f40r83h0p6zjsypiaqcmkcxnl3a1vy9dmjbnh6ifal"))

(define rust-syntect-5.3.0
  (crate-source "syntect" "5.3.0"
                "09f9j0hlsz5zmc0fkjdp64sjnyzcvp86pvxfk51p19cmbp04asv5"))

(define rust-terminfo-0.9.0
  (crate-source "terminfo" "0.9.0"
                "0qp6rrzkxcg08vjzsim2bw7mid3vi29mizrg70dzbycj0q7q3snl"))

(define rust-termios-0.3.3
  (crate-source "termios" "0.3.3"
                "0sxcs0g00538jqh5xbdqakkzijadr8nj7zmip0c7jz3k83vmn721"))

(define rust-termwiz-0.23.3
  (crate-source "termwiz" "0.23.3"
                "1xzq6l7rx285ax57dz8gdh44kp1790x0knvfynmimgfc89rb6xj6"))

(define rust-tokio-util-0.7.19
  (crate-source "tokio-util" "0.7.19"
                "0licqrhrawysjrsr0qw3cgzkkjph7090hlcqcm45aazmkg81aj29"))

(define rust-tracing-attributes-0.1.32
  (crate-source "tracing-attributes" "0.1.32"
                "0r7gkx80bwbc55hmmwxcz4wgj3s9ml22pbl4fp3rl563ngniigx1"))

(define rust-tui-input-0.15.6
  (crate-source "tui-input" "0.15.6"
                "1yn6i6zaip3harvhq37yr4y38glpdd2zh6fn1c6ci4crc9yh53fs"))

(define rust-tui-markdown-0.3.15
  (crate-source "tui-markdown" "0.3.15"
                "1zszgrx4qq47a1nbwiva3vsczjxmra690m7kx2n834inks32z40p"))

(define rust-ucd-trie-0.1.8
  (crate-source "ucd-trie" "0.1.8"
                "19lj832gpvlv5099zgzgbm87h9smnklbpdcgl7x8cmlir6zvs84g"))

(define rust-unicode-segmentation-1.14.0
  (crate-source "unicode-segmentation" "1.14.0"
                "1p4dvyvlrnr8fpsbzmbgw9vz3h29ijdzx2vj42rwkj58yz5rnc4d"))

(define rust-unicode-truncate-2.0.1
  (crate-source "unicode-truncate" "2.0.1"
                "19g9af5v0a8xaigqbs9hi9csxkg1fff07ycilvwfaqw64fhq1cqn"))

(define rust-vtparse-0.6.2
  (crate-source "vtparse" "0.6.2"
                "1l5yz9650zhkaffxn28cvfys7plcw2wd6drajyf41pshn37jm6vd"))

(define rust-wasm-streams-0.4.2
  (crate-source "wasm-streams" "0.4.2"
                "0rddn007hp6k2cm91mm9y33n79b0jxv0c3znzszcvv67hn6ks18m"))

(define rust-wezterm-bidi-0.2.3
  (crate-source "wezterm-bidi" "0.2.3"
                "1v7kwmnxfplv9kgdmamn6csbn2ag5xjr0y6gs797slk0alsnw2hc"))

(define rust-wezterm-blob-leases-0.1.1
  (crate-source "wezterm-blob-leases" "0.1.1"
                "1dwf8bm3cwdi37fandwbk7nsfhn9spv4wm0l86gf551xv7vaybb9"))

(define rust-wezterm-color-types-0.3.0
  (crate-source "wezterm-color-types" "0.3.0"
                "15j29f60p1dc0msx50x940niyv9d5zpynavpcc6jf44hbkrixs3x"))

(define rust-wezterm-dynamic-0.2.1
  (crate-source "wezterm-dynamic" "0.2.1"
                "1b6mrk09xxiz66dj3912kmiq8rl7dqig6rwminkfmmhg287bcajz"))

(define rust-wezterm-dynamic-derive-0.1.1
  (crate-source "wezterm-dynamic-derive" "0.1.1"
                "0nspip7gwzmfn66fbnbpa2yik2sb97nckzmgir25nr4wacnwzh26"))

(define rust-wezterm-input-types-0.1.0
  (crate-source "wezterm-input-types" "0.1.0"
                "0zp557014d458a69yqn9dxfy270b6kyfdiynr5p4algrb7aas4kh"))

(define rust-zlib-rs-0.6.10
  (crate-source "zlib-rs" "0.6.10"
                "057b5xl7fa58jc5h957ga8wbc85llykz9j52avprw09nfjzx0kky"))

(define rust-zstd-0.14.6
  (crate-source "zstd" "0.14.6"
                "0zwfh3bkkkl4kvnw7f5wcqb0hvjw260jai4shyn0mdq2f1w3cpyj"))

(define rust-zstd-safe-8.5.0
  (crate-source "zstd-safe" "8.5.0"
                "1k4gxk6np7l9minlrs3lrzv66z1hcfaspvhsz4sga7x758m7758g"))

(define rust-zstd-sys-2.2.1+zstd.1.6.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "zstd-sys" "2.2.1+zstd.1.6.0"
                "09q1ykjlw2nks2cwlya91vswhr7n0481w297hrq8k3kwwyyjm57j"))


(define rust-autocfg-1.5.2
  (crate-source "autocfg" "1.5.2"
                "030dfb4w31ca1b63il65p90ay6flh9dklp2dql7zy47jwxx7cz8h"))

(define rust-aws-lc-rs-1.20.0
  (crate-source "aws-lc-rs" "1.20.0"
                "1a3vnvhyqz2nhgizx5rwqfp1j5542lbri2l5f7dgdiyx4a3xrfrd"))

(define rust-aws-lc-sys-0.48.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "aws-lc-sys" "0.48.0"
                "0qr51r7lcqbbrqjvawyrj3gxa7l9ggb4yrlf0g6hdj7f2dg9bv42"))

(define rust-block-buffer-0.12.3
  (crate-source "block-buffer" "0.12.3"
                "122yigwlqbd76zf6qqcl92y77wq9cwy7p6zz4731inn4gfyymrs3"))

(define rust-cairo-rs-0.22.11
  (crate-source "cairo-rs" "0.22.11"
                "058qdrzrmvpnb1ra2a0l5y1nk7xnl8fyqf44jf4fczz1d817zgv2"))

(define rust-cairo-sys-rs-0.22.9
  (crate-source "cairo-sys-rs" "0.22.9"
                "08gfgd0rcx834shdcbcrcqxpnxcwgdj6jmkjqscgdn1s20qq2m7f"))

(define rust-cc-1.16.0
  (crate-source "cc" "1.16.0"
                "1r1v1f8344b1w93fhmdx8mlckyg0g8r46yxad8i8vfk4imrf8fbp"))

(define rust-cmake-0.1.58
  (crate-source "cmake" "0.1.58"
                "0y06zxw5sv1p5vvpp5rz1qwbrq7ccawrl09nqy5ahx1a5418mxy0"))

(define rust-field-offset-0.3.7
  (crate-source "field-offset" "0.3.7"
                "0sp2qw41vkgb9x0q1qzliinbqpm3fpv5lwzi7l8gz04nb3zmq2iv"))

(define rust-gdk-pixbuf-0.22.11
  (crate-source "gdk-pixbuf" "0.22.11"
                "0ybh9rk1nx9m4z5d3kz8iiyh11lki246wzvlyrxrzsqk36bl9fxa"))

(define rust-gdk-pixbuf-sys-0.22.9
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gdk-pixbuf-sys" "0.22.9"
                "1zsvliblj2nfyvib6a93kw434hxsvvx8pxqbcndmyxx39clhjllx"))

(define rust-gdk4-0.11.5
  (crate-source "gdk4" "0.11.5"
                "1sr8izg5x59f5kljy1k3q249kmm67m9mypb2q228pzwymjdmfz77"))

(define rust-gdk4-sys-0.11.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gdk4-sys" "0.11.5"
                "00g05aihqviffzq5l1yr24fj3bvzz92x9ly8nf7ij7qclcw65zry"))

(define rust-gdk4-wayland-sys-0.11.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gdk4-wayland-sys" "0.11.5"
                "0s3fv49xnlb75vcm7862l64173gqb9sv6ba1y7yk97ai4m9bqmdv"))

(define rust-gio-0.22.11
  (crate-source "gio" "0.22.11"
                "1cqk80pfpimyybnrdc4h888jlw39mv69ilkqibv8nfxb5dl90sak"))

(define rust-gio-sys-0.22.11
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gio-sys" "0.22.11"
                "0sg6d7kg924ihh0spgxphv8yj1y4d35nrgq9y53m0iws1x4m7hmr"))

(define rust-glib-0.22.11
  (crate-source "glib" "0.22.11"
                "1nh4yridkf1pn3w17iszfilzq3m9hajj76yfwld781rajzqwpi69"))

(define rust-glib-macros-0.22.11
  (crate-source "glib-macros" "0.22.11"
                "14shqf60k8nz4md4b6z00aa8947li57bcy7j7k4hi484w9a4w0fl"))

(define rust-glib-sys-0.22.11
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "glib-sys" "0.22.11"
                "0pblkq0kd4xa748mvqn1jmhvf0g0y63vhrgpk25nkhi98nwyh0cb"))

(define rust-gobject-sys-0.22.9
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gobject-sys" "0.22.9"
                "0d1q0p19512mvm9f13shg7b3v3q712gz73barccrigcnlsdmqn87"))

(define rust-graphene-rs-0.22.8
  (crate-source "graphene-rs" "0.22.8"
                "1zvx1l25phywms3y191jd420nwfs4s4kb4mn7bqw6wc9anf6p1gb"))

(define rust-graphene-sys-0.22.9
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "graphene-sys" "0.22.9"
                "0mw0cfxpnzqp89hmb30g5gx89ai8vby59al3anm9i3w28dsjr14p"))

(define rust-gsk4-0.11.5
  (crate-source "gsk4" "0.11.5"
                "0r74icvckng993991nb1b30ndb2a71lpn3zllb2iwa654ms3vqpf"))

(define rust-gsk4-sys-0.11.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gsk4-sys" "0.11.5"
                "176kvzyvmh21g9a8iys3v84k87h50j0q2l9vwjxi1x3xwj90r417"))

(define rust-gstreamer-0.25.4
  (crate-source "gstreamer" "0.25.4"
                "1ijpk2ngh3jnindpkfb50a91a1p315j0cv5yaizcnpm2cqh7w8zl"))

(define rust-gstreamer-app-0.25.2
  (crate-source "gstreamer-app" "0.25.2"
                "04604lzx4613nmhc3ika46prjw1zvwldx160vjc26df2729axy4p"))

(define rust-gstreamer-app-sys-0.25.4
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-app-sys" "0.25.4"
                "0hz7y9xvp8ygv12hz7wznnbbhyc9kxsxq7mq1ga42hv9yspbi607"))

(define rust-gstreamer-base-0.25.4
  (crate-source "gstreamer-base" "0.25.4"
                "0pi6k6m5yz4frp6h6mfgnf3r57ngc4x2y3ab1p26k8w6jpsxijqp"))

(define rust-gstreamer-base-sys-0.25.4
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-base-sys" "0.25.4"
                "0cjw73349ppk41sx3l7qbj5h3xga36p7vhi9dgpazdbnzmxzf19v"))

(define rust-gstreamer-sys-0.25.4
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gstreamer-sys" "0.25.4"
                "1f91ypkf0llv2nmw5zbpywc2mhb20xkw7f2pbllai2blhhr9ava3"))

(define rust-gtk4-0.11.5
  (crate-source "gtk4" "0.11.5"
                "1gxr4zl5h09acn74i9p5ys8fi06k0bs8zkcg5sx6a2yxjin25y70"))

(define rust-gtk4-layer-shell-0.9.0
  (crate-source "gtk4-layer-shell" "0.9.0"
                "1c4xgz7h2h68g1jll17rnjcwlnfpiiy8pimdnbm5vkz2wmr0w1yc"))

(define rust-gtk4-layer-shell-sys-0.7.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gtk4-layer-shell-sys" "0.7.0"
                "0f4yra9mlya85fk9c7kmszcnwshxr8zp2ysn6xx3zcxbsglqrwsq"))

(define rust-gtk4-macros-0.11.5
  (crate-source "gtk4-macros" "0.11.5"
                "0f7kqm3b1r9vy5175j92r9nsm4h4yj1pwcsfb4191k5ly2c6r47b"))

(define rust-gtk4-sys-0.11.5
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "gtk4-sys" "0.11.5"
                "1hql9a8qnfrx0b8qpmpp39jzjlm8s9bl2h3kxvnbssgj6w0sy55x"))

(define rust-hybrid-array-0.4.16
  (crate-source "hybrid-array" "0.4.16"
                "129a0wbr6pj1197zdc7m1j8ndwdk4nisaxn9np4c58mq515vbnmx"))

(define rust-hyper-rustls-0.27.11
  (crate-source "hyper-rustls" "0.27.11"
                "1896b3zq2c897w64zyna811sjn3b7lkfkhfgj36vmvxjrvm381cw"))

(define rust-javascriptcore6-0.6.0
  (crate-source "javascriptcore6" "0.6.0"
                "1nrd6rrygxr6r1vg6xdnar6rbkwahgvnwfvjd1hdriknv5j4z3cd"))

(define rust-javascriptcore6-sys-0.6.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "javascriptcore6-sys" "0.6.0"
                "1xlwwgdj1pwkfxn3qr75wl7lpbqz9ly5kf69c5q9m568h5spifgj"))

(define rust-jni-0.22.5
  (crate-source "jni" "0.22.5"
                "0d5gbgc308gfpmwp39sgvd7bbmada9jpfyf2f4jjvwk45nnycj22"))

(define rust-jni-macros-0.22.5
  (crate-source "jni-macros" "0.22.5"
                "1y9qzca1il0nhf6khg7nylnmk428sliagknjr3ar24rlj775h8k7"))

(define rust-js-sys-0.3.108
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "js-sys" "0.3.108"
                "0jd8nx49q1fsbnwy7qs4cmwssii4lni0b0j9m4l72b0k18gmz49k"))

(define rust-kasuari-0.4.14
  (crate-source "kasuari" "0.4.14"
                "0y42xnv1iyhm79xr00b536l116ip645x4y2g18q13mc37k3d58c2"))

(define rust-libc-0.2.192
  (crate-source "libc" "0.2.192"
                "0223jax4v8rxd5qkll78qsig4y9892z73h2ccgfrxq3pad8bxk4c"))

(define rust-line-clipping-0.3.9
  (crate-source "line-clipping" "0.3.9"
                "19c5b1shsvm13hlsgq6c0n0pp06islw61f48nvc1vjdz4j7i55pw"))

(define rust-pango-0.22.9
  (crate-source "pango" "0.22.9"
                "1yjf5rvzkjq3bqkyrrfw4pkrdiwqkggz39jhv4mw9qc2ppdj480b"))

(define rust-pango-sys-0.22.11
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "pango-sys" "0.22.11"
                "0pwmwkpwbw85ind1fmyf1m8cx0j3l4c1hp1i0fbw9r6dnsyyfsyx"))

(define rust-pastey-0.2.4
  (crate-source "pastey" "0.2.4"
                "0fq8nakkzdchzg6hv1vfgbr53577jdaihh3c1bbw9sj0l01x0a3s"))

(define rust-proc-macro-error-attr3-3.2.0
  (crate-source "proc-macro-error-attr3" "3.2.0"
                "1mmpzgz9h9ykk5rm1y2yixy91y5haafls0xl2p2is33f2kljna1g"))

(define rust-proc-macro-error3-3.2.0
  (crate-source "proc-macro-error3" "3.2.0"
                "041kwbzgf4qnac938xmjhbvqpiv70w6yjdm5nycsxbm732mshhnz"))

(define rust-reqwest-0.13.5
  (crate-source "reqwest" "0.13.5"
                "0ac0n0g7xaffc6q3dhn9rixr4h1f0h7533l1smrxv1n1bjkwz88n"))

(define rust-rustc-hash-2.1.5
  (crate-source "rustc-hash" "2.1.5"
                "1gzzk2dqja2fvpbpraf7mfv11hrb95ilw2r2iq6hr0xmckzlpwra"))

(define rust-rustix-1.1.7
  (crate-source "rustix" "1.1.7"
                "0l9g0w0gh6qsycbv2n86vq7bppzb1njjm7ay3fjxb2c9kihjiz3q"))

(define rust-rustls-native-certs-0.8.5
  (crate-source "rustls-native-certs" "0.8.5"
                "1i5f916arhb4gc5qipmn6d8p81q87fv549xda969i7s6qxfky1sa"))

(define rust-rustls-platform-verifier-0.7.1
  (crate-source "rustls-platform-verifier" "0.7.1"
                "164gb7kn9a8c0yrpqv879wf20z611qcfi4xjzf5qpcg2j5j5hrqi"))

(define rust-rustls-platform-verifier-android-0.2.0
  (crate-source "rustls-platform-verifier-android" "0.2.0"
                "0pqsbv8656sr3h9jmq0q9848g03irccncywplmc29zs0pk08kipf"))

(define rust-schannel-0.1.31
  (crate-source "schannel" "0.1.31"
                "0y30aam7anmk8ldhhnq7h921lxp06c0piz4mzdgmja8z27h5wslx"))

(define rust-simd-cesu8-1.2.1
  (crate-source "simd_cesu8" "1.2.1"
                "0wrqd06ikm48nf5f3yfamng18brz5k2asz650qp8ljfydj0immji"))

(define rust-siphasher-1.0.6
  (crate-source "siphasher" "1.0.6"
                "1dfg1b1hrxzrqxsa6rs4r29wjpbqmshwickk5r7w7k0i2rqnzi6f"))

(define rust-smallvec-1.16.7
  (crate-source "smallvec" "1.16.7"
                "0sxmdj8yx0p82jh2zyfdq3g4c37vj6pykghrdmyszqjkycvrnp54"))

(define rust-soup3-0.9.0
  (crate-source "soup3" "0.9.0"
                "0alnb9h78786wh5cc8y2ks85n76n0ify2dykxww2ac3dzxcqplwj"))

(define rust-soup3-sys-0.9.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "soup3-sys" "0.9.0"
                "1slvdxd7zmmvsbb6xbr1vpy4avdmfdcw737zg0xzh1mv4m9d5mbr"))

(define rust-system-deps-9.0.1
  (crate-source "system-deps" "9.0.1"
                "0zf60c6fww4mjljs1di39rf13qrv2sqfw3iy6khdaqdcib9ilmfv"))

(define rust-thiserror-2.0.24
  (crate-source "thiserror" "2.0.24"
                "1mnq2sqy2kn284drqy4ds25151cybsap6k1dih94aw435b5h04y2"))

(define rust-thiserror-impl-2.0.24
  (crate-source "thiserror-impl" "2.0.24"
                "18gjnfza1ghsbdhm820491fz159gacn970l65kd6hymlgbgfwkm3"))

(define rust-tokio-1.55.0
  (crate-source "tokio" "1.55.0"
                "07mgw9ywb5z2gpp2gw969lka32j58cvp6jmws5yygnvvis2imcpc"))

(define rust-tokio-tungstenite-0.30.0
  (crate-source "tokio-tungstenite" "0.30.0"
                "0wdx24sfglza6fcvz2p04aawv4wa80qq01ksd4va4gsnxnzp780p"))

(define rust-toml-edit-0.25.22+spec-1.1.0
  (crate-source "toml_edit" "0.25.22+spec-1.1.0"
                "0ycaf19fl7pasjx0bfjpin4bahjg96fmjd9khchy5a9h88bjz7kb"))

(define rust-tracing-0.1.45
  (crate-source "tracing" "0.1.45"
                "0xqysxc81vwqnfxmvj0bvdhn8qcbnjyfzvv78hnspc9j731w8qcj"))

(define rust-tungstenite-0.30.0
  (crate-source "tungstenite" "0.30.0"
                "08lxarf1fbb0zf9y04hf1ss9rb0m8ar2h8dba051375ifiqwg2p4"))

(define rust-uuid-1.30.0
  (crate-source "uuid" "1.30.0"
                "0jw4pmh807xvmk5f6dxynqv17xx31hknmh04fhcnp80rz8ia3yr2"))

(define rust-version-compare-0.2.2
  (crate-source "version-compare" "0.2.2"
                "1ja8dvcixaw8ixvs2zlxbfj45ifswjm1panwqcgcmi9fkqs1yjhd"))

(define rust-wasm-bindgen-0.2.131
  (crate-source "wasm-bindgen" "0.2.131"
                "0s2qhl995c6lx2xv1v3y8sjv8x2pa0zx2ilqs7fvhrbhj4agir8q"))

(define rust-wasm-bindgen-futures-0.4.81
  (crate-source "wasm-bindgen-futures" "0.4.81"
                "1330bqfj77kxn20ph62jsys961ap4r56nlzji9ml7nap957mf6r5"))

(define rust-wasm-bindgen-macro-0.2.131
  (crate-source "wasm-bindgen-macro" "0.2.131"
                "1a5ij6dz6r21qfzgsr9nk6jxkmwf399iwwhr0c1mdlv20lpalwnq"))

(define rust-wasm-bindgen-macro-support-0.2.131
  (crate-source "wasm-bindgen-macro-support" "0.2.131"
                "1qazp44cfqy81zz6p4bkcb890355k5m22l27c7c3in4hwr1j5q3y"))

(define rust-wasm-bindgen-shared-0.2.131
  (crate-source "wasm-bindgen-shared" "0.2.131"
                "1d47pikm2cgr8hnpimzy2g170mvl8jwfm5s7gbzf95lxvfpizpns"))

(define rust-wasm-streams-0.5.0
  (crate-source "wasm-streams" "0.5.0"
                "1fqbcx33w8ys5i5dv3p28a82g4yiclmhn80fcfp137kwa7vc87lx"))

(define rust-web-sys-0.3.108
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "web-sys" "0.3.108"
                "0dzrlajzdrc21ivq9hx86jn6b045v6m947q48qwcq8ydnbklp7cw"))

(define rust-webkit6-0.6.1
  (crate-source "webkit6" "0.6.1"
                "0w1blamii4hy2g6pjkwv33zvqc1hl12i7rrlw4m4ngc1j8mdsna9"))

(define rust-webkit6-sys-0.6.0
  ;; TODO REVIEW: Check bundled sources.
  (crate-source "webkit6-sys" "0.6.0"
                "1095y3falmhpkigw2rvjjl7rw3lvd9z2bj04g7w1n17z0g77hq13"))

(define rust-webpki-root-certs-1.0.12
  (crate-source "webpki-root-certs" "1.0.12"
                "11d5s7zs8rkfppris96pvl71izw2b95vjah9nmai30pvxgf9hc99"))

(define rust-windows-link-0.100.0
  (crate-source "windows-link" "0.100.0"
                "05blgwy6jw9q0nqqb6sygphkpaqb03yc6l2c2jq5i277gxydwfcv"))


(define rust-combine-4.6.9
  (crate-source "combine" "4.6.9"
                "14izj50knw6rgl6ky3903k43pnl6qjgyw4d30n6ljdb4jykfnmj3"))

(define rust-simd-cesu8-1.2.0
  (crate-source "simd_cesu8" "1.2.0"
                "0865mv3nmd35f1dccjcfj7dncjmmvvdij3j61z4131mz38jiw0qi"))


(define rust-proc-macro2-1.0.112
  (crate-source "proc-macro2" "1.0.112"
                "0qv2j6kv9dxacgshb5y2hzks4brgiqggf3282lwy8ndv0bmqyjcq"))


(define rust-unicode-names2-4.0.0
  (crate-source "unicode_names2" "4.0.0"
                "0zs44k20g1586l7h83dvgkqzpdhlhash8x2xqfg3rkna58qld9lb"))

(define rust-unicode-names2-generator-4.0.0
  (crate-source "unicode_names2_generator" "4.0.0"
                "03lfq2yi2ijk1xps8mf1wmj5g88mj9kmckmf86b8ah7zihmbgyrs"))

(define rust-x11rb-0.14.0
  (crate-source "x11rb" "0.14.0"
                "0i2gc7mv35xr709i60wrccrqypvwn50kxr81lf3xzgx8ajl8b22s"))

(define rust-x11rb-protocol-0.14.0
  (crate-source "x11rb-protocol" "0.14.0"
                "1a0wkbv90ldi22sr6azia6hvy1acrz1lwqxaik0ywima6ayd3x5c"))


(define rust-adler32furious-0.1.2
  (crate-source "adler32furious" "0.1.2"
                "1g4my52394lh7mhzh42wyv3lx20yvj6kn4an5cgc9gxcgssyczas"))

(define rust-flate2-1.2.0
  (crate-source "flate2" "1.2.0"
                "1iw675g9sm9g5awaalfzdgpkjbxgahp2n9kfd5b6n2ri6aw0lnlp"))

(define rust-image-webp-0.2.5
  (crate-source "image-webp" "0.2.5"
                "0zswxdh5s3f0qr9v6lrwg822rwc8l9clj5k2mkp0d5zbycqji3bw"))

(define rust-moxcms-0.8.2
  (crate-source "moxcms" "0.8.2"
                "148ily5j1qidv6z0rcamzb3mhlsx1bwjjgsjaj8cyk5gw8nwffy4"))

(define rust-pxfm-0.2.5
  (crate-source "pxfm" "0.2.5"
                "070ai89xn5lvl49r2wm79av4m1g1nsyv4ss77bx4kllr117mj3kl"))

(define rust-sirocco-0.4.3
  (crate-source "sirocco" "0.4.3"
                "1arzw3pxga435lmivr71d8zs6pirjnamwd03zrqb9wij9l5vc2zy"))

(define rust-zune-core-0.5.6
  (crate-source "zune-core" "0.5.6"
                "0njr1iw0lkzd1ds573km9h54wv4m83lawi4n55zn7pa8rcc9c33s"))

(define rust-zune-jpeg-0.5.19
  (crate-source "zune-jpeg" "0.5.19"
                "05fab6yy22f9nxx4yppdcxbi8i51yqnm7njk31cp70kpihw95473"))


(define ssss-separator 'end-of-crates)

;;;
;;; Cargo inputs.
;;;

(define-cargo-inputs lookup-cargo-inputs
                     (git-credential-keepassxc =>
                                               (list rust-aead-0.5.2
                                                rust-aes-0.7.5
                                                rust-aes-0.8.4
                                                rust-aes-gcm-0.10.3
                                                rust-android-system-properties-0.1.6
                                                rust-anstyle-1.0.14
                                                rust-anyhow-1.0.104
                                                rust-async-broadcast-0.7.2
                                                rust-async-channel-2.5.0
                                                rust-async-executor-1.14.0
                                                rust-async-io-2.6.0
                                                rust-async-lock-3.4.2
                                                rust-async-process-2.5.0
                                                rust-async-recursion-1.2.0
                                                rust-async-signal-0.2.14
                                                rust-async-task-4.7.1
                                                rust-async-trait-0.1.92
                                                rust-atomic-waker-1.1.2
                                                rust-atty-0.2.14
                                                rust-autocfg-1.5.1
                                                rust-base64-0.23.1
                                                rust-bitflags-1.3.2
                                                rust-bitflags-2.13.2
                                                rust-block-buffer-0.10.4
                                                rust-block-buffer-0.9.0
                                                rust-block-modes-0.8.1
                                                rust-block-padding-0.2.1
                                                rust-block2-0.6.2
                                                rust-blocking-1.7.0
                                                rust-bumpalo-3.20.3
                                                rust-byteorder-1.5.0
                                                rust-cc-1.8.0
                                                rust-cfg-aliases-0.2.2
                                                rust-cfg-if-1.0.5
                                                rust-chrono-0.4.45
                                                rust-cipher-0.3.0
                                                rust-cipher-0.4.4
                                                rust-clap-3.2.25
                                                rust-clap-derive-3.2.25
                                                rust-clap-lex-0.2.4
                                                rust-concurrent-queue-2.5.0
                                                rust-core-foundation-sys-0.8.7
                                                rust-cpufeatures-0.2.17
                                                rust-crossbeam-utils-0.8.23
                                                rust-crypto-box-0.9.1
                                                rust-crypto-common-0.1.7
                                                rust-crypto-mac-0.11.1
                                                rust-crypto-secretbox-0.1.1
                                                rust-ctr-0.9.2
                                                rust-curve25519-dalek-4.1.3
                                                rust-curve25519-dalek-derive-0.1.1
                                                rust-deranged-0.5.9
                                                rust-digest-0.10.7
                                                rust-digest-0.9.0
                                                rust-directories-next-2.0.0
                                                rust-dirs-sys-next-0.1.2
                                                rust-dispatch2-0.3.1
                                                rust-downcast-0.11.0
                                                rust-endi-1.1.1
                                                rust-enumflags2-0.7.12
                                                rust-enumflags2-derive-0.7.12
                                                rust-equivalent-1.0.3
                                                rust-erased-serde-0.3.31
                                                rust-errno-0.3.14
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-fastrand-2.5.0
                                                rust-fiat-crypto-0.2.9
                                                rust-find-msvc-tools-0.1.14
                                                rust-fragile-2.1.0
                                                rust-futures-core-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-lite-2.6.1
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-generic-array-0.14.7
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.4.3
                                                rust-ghash-0.5.1
                                                rust-hashbrown-0.12.3
                                                rust-hashbrown-0.17.1
                                                rust-heck-0.4.1
                                                rust-heck-0.5.0
                                                rust-hermit-abi-0.1.19
                                                rust-hermit-abi-0.5.3
                                                rust-hex-0.4.3
                                                rust-hmac-0.11.0
                                                rust-hmac-0.12.1
                                                rust-iana-time-zone-0.1.65
                                                rust-iana-time-zone-haiku-0.1.2
                                                rust-indexmap-1.9.3
                                                rust-indexmap-2.14.2
                                                rust-inout-0.1.4
                                                rust-is-terminal-0.4.17
                                                rust-itoa-1.0.18
                                                rust-js-sys-0.3.106
                                                rust-libc-0.2.190
                                                rust-libredox-0.1.25
                                                rust-libusb1-sys-0.5.0
                                                rust-linux-raw-sys-0.12.1
                                                rust-log-0.4.34
                                                rust-mac-notification-sys-0.6.15
                                                rust-memchr-2.8.3
                                                rust-memoffset-0.9.1
                                                rust-mockall-0.15.0
                                                rust-mockall-derive-0.15.0
                                                rust-named-pipe-0.4.1
                                                rust-nix-0.31.3
                                                rust-notify-rust-4.18.2
                                                rust-ntapi-0.4.3
                                                rust-num-conv-0.2.2
                                                rust-num-enum-0.7.6
                                                rust-num-enum-derive-0.7.6
                                                rust-num-traits-0.2.19
                                                rust-objc2-0.6.5
                                                rust-objc2-core-foundation-0.3.2
                                                rust-objc2-encode-4.1.0
                                                rust-objc2-foundation-0.3.2
                                                rust-objc2-io-kit-0.3.2
                                                rust-objc2-open-directory-0.3.2
                                                rust-once-cell-1.21.4
                                                rust-opaque-debug-0.3.1
                                                rust-ordered-stream-0.2.0
                                                rust-os-str-bytes-6.6.1
                                                rust-parking-2.2.1
                                                rust-pin-project-lite-0.2.17
                                                rust-piper-0.2.5
                                                rust-pkg-config-0.3.34
                                                rust-polling-3.11.0
                                                rust-poly1305-0.8.0
                                                rust-polyval-0.6.2
                                                rust-powerfmt-0.2.1
                                                rust-ppv-lite86-0.2.21
                                                rust-prctl-1.0.0
                                                rust-predicates-3.1.4
                                                rust-predicates-core-1.0.10
                                                rust-predicates-tree-1.0.13
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro-error-1.0.4
                                                rust-proc-macro-error-attr-1.0.4
                                                rust-proc-macro-hack-0.4.3
                                                rust-proc-macro-hack-impl-0.4.3
                                                rust-proc-macro2-1.0.107
                                                rust-quote-0.3.15
                                                rust-quote-1.0.47
                                                rust-r-efi-6.0.0
                                                rust-rand-0.8.8
                                                rust-rand-chacha-0.3.1
                                                rust-rand-core-0.6.4
                                                rust-redox-users-0.4.6
                                                rust-rusb-0.8.1
                                                rust-rustc-version-0.4.1
                                                rust-rustix-1.1.5
                                                rust-rustversion-1.0.23
                                                rust-salsa20-0.10.2
                                                rust-semver-1.0.28
                                                rust-serde-1.0.229
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-serde-json-1.0.154
                                                rust-serde-repr-0.1.21
                                                rust-sha-1-0.10.1
                                                rust-sha-1-0.9.8
                                                rust-shlex-2.0.1
                                                rust-signal-hook-registry-1.4.8
                                                rust-slab-0.4.12
                                                rust-slog-2.8.2
                                                rust-slog-term-2.9.2
                                                rust-strsim-0.10.0
                                                rust-structure-0.1.2
                                                rust-structure-macro-impl-0.1.2
                                                rust-strum-0.28.0
                                                rust-strum-macros-0.28.0
                                                rust-subtle-2.4.1
                                                rust-syn-1.0.109
                                                rust-syn-2.0.119
                                                rust-syn-3.0.9
                                                rust-sysinfo-0.39.6
                                                rust-tabwriter-1.4.1
                                                rust-tauri-winrt-notification-0.8.1
                                                rust-tempfile-3.27.0
                                                rust-term-1.2.1
                                                rust-termcolor-1.4.1
                                                rust-termtree-0.5.1
                                                rust-textwrap-0.16.4
                                                rust-thiserror-1.0.69
                                                rust-thiserror-2.0.21
                                                rust-thiserror-impl-1.0.69
                                                rust-thiserror-impl-2.0.21
                                                rust-thread-local-1.1.10
                                                rust-time-0.3.55
                                                rust-time-core-0.1.9
                                                rust-time-macros-0.2.32
                                                rust-toml-datetime-1.1.2+spec-1.1.0
                                                rust-toml-edit-0.25.17+spec-1.1.0
                                                rust-toml-parser-1.1.5+spec-1.1.0
                                                rust-tracing-0.1.44
                                                rust-tracing-attributes-0.1.31
                                                rust-tracing-core-0.1.36
                                                rust-typenum-1.20.1
                                                rust-uds-windows-1.2.1
                                                rust-unicode-ident-1.0.27
                                                rust-unicode-width-0.2.2
                                                rust-universal-hash-0.5.1
                                                rust-uuid-1.28.0
                                                rust-vcpkg-0.2.15
                                                rust-version-check-0.9.5
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasm-bindgen-0.2.129
                                                rust-wasm-bindgen-macro-0.2.129
                                                rust-wasm-bindgen-macro-support-0.2.129
                                                rust-wasm-bindgen-shared-0.2.129
                                                rust-which-8.0.6
                                                rust-winapi-0.3.9
                                                rust-winapi-i686-pc-windows-gnu-0.4.0
                                                rust-winapi-util-0.1.11
                                                rust-winapi-x86-64-pc-windows-gnu-0.4.0
                                                rust-windows-0.62.2
                                                rust-windows-collections-0.3.2
                                                rust-windows-core-0.62.2
                                                rust-windows-future-0.3.2
                                                rust-windows-implement-0.60.2
                                                rust-windows-interface-0.59.3
                                                rust-windows-link-0.2.1
                                                rust-windows-numerics-0.3.1
                                                rust-windows-result-0.4.1
                                                rust-windows-strings-0.5.1
                                                rust-windows-sys-0.61.2
                                                rust-windows-threading-0.2.1
                                                rust-windows-version-0.1.7
                                                rust-winnow-1.0.4
                                                rust-yubico-manager-0.9.0
                                                rust-zbus-5.19.0
                                                rust-zbus-macros-5.19.0
                                                rust-zbus-names-4.3.4
                                                rust-zcheapstr-1.1.0
                                                rust-zerocopy-0.8.63
                                                rust-zerocopy-derive-0.8.63
                                                rust-zeroize-1.9.1
                                                rust-zmij-1.0.23
                                                rust-zvariant-5.15.0
                                                rust-zvariant-derive-5.15.0
                                                rust-zvariant-utils-4.2.0))

                     (nix-ld =>
                              (list rust-byteorder-1.5.0
                               rust-cc-1.10.0
                               rust-embedded-io-0.7.1
                               rust-find-msvc-tools-0.1.15
                               rust-goblin-0.10.7
                               rust-hash32-0.3.1
                               rust-heapless-0.9.3
                               rust-linux-raw-sys-0.12.1
                               rust-log-0.4.34
                               rust-plain-0.2.3
                               rust-scroll-0.13.0
                               rust-shlex-2.0.1
                               rust-stable-deref-trait-1.2.0))

                     (helix-steel =>
                              (list rust-abi-stable-0.11.3
                               rust-abi-stable-derive-0.11.3
                               rust-abi-stable-shared-0.11.0
                               rust-ahash-0.8.15
                               rust-aho-corasick-1.1.5
                               rust-alloca-0.4.0
                               rust-allocator-api2-0.2.22
                               rust-android-system-properties-0.1.7
                               rust-anes-0.1.6
                               rust-anstyle-1.0.15
                               rust-anyhow-1.0.105
                               rust-anymap3-1.1.0
                               rust-arc-swap-1.9.5
                               rust-arrayvec-0.7.9
                               rust-as-derive-utils-0.11.0
                               rust-async-ffi-0.5.1
                               rust-autocfg-1.5.1
                               rust-bigdecimal-0.4.11
                               rust-bincode-1.3.3
                               rust-bitflags-1.3.2
                               rust-bitflags-2.13.2
                               rust-bitmaps-2.1.0
                               rust-bitmaps-3.2.1
                               rust-block-buffer-0.10.4
                               rust-block-buffer-0.12.1
                               rust-bstr-1.14.0
                               rust-bumpalo-3.20.4
                               rust-bytemuck-1.25.2
                               rust-byteorder-1.5.1
                               rust-bytes-1.12.2
                               rust-cassowary-0.3.0
                               rust-cast-0.3.0
                               rust-castaway-0.2.4
                               rust-cc-1.12.0
                               rust-cfg-if-1.0.5
                               rust-chardetng-1.0.0
                               rust-chrono-0.4.45
                               rust-ciborium-0.2.2
                               rust-ciborium-io-0.2.2
                               rust-ciborium-ll-0.2.2
                               rust-clap-4.6.10
                               rust-clap-builder-4.6.10
                               rust-clap-lex-1.1.2
                               rust-clipboard-win-5.4.3
                               rust-clru-0.6.3
                               rust-codegen-0.2.0
                               rust-codespan-reporting-0.11.1
                               rust-compact-str-0.8.2
                               rust-concurrent-queue-2.5.0
                               rust-const-oid-0.10.3
                               rust-const-panic-0.2.17
                               rust-convert-case-0.10.0
                               rust-coolor-1.1.0
                               rust-core-detect-1.0.0
                               rust-core-extensions-1.5.4
                               rust-core-extensions-proc-macros-1.5.4
                               rust-core-foundation-sys-0.8.7
                               rust-cpufeatures-0.2.17
                               rust-cpufeatures-0.3.1
                               rust-crc32fast-1.5.6
                               rust-criterion-0.8.2
                               rust-criterion-plot-0.8.2
                               rust-crokey-1.5.1
                               rust-crokey-proc-macros-1.5.1
                               rust-crossbeam-0.8.5
                               rust-crossbeam-channel-0.5.17
                               rust-crossbeam-deque-0.8.8
                               rust-crossbeam-epoch-0.9.21
                               rust-crossbeam-queue-0.3.14
                               rust-crossbeam-utils-0.8.23
                               rust-crossterm-0.28.1
                               rust-crossterm-0.29.0
                               rust-crossterm-winapi-0.9.1
                               rust-crunchy-0.2.4
                               rust-crypto-common-0.1.7
                               rust-crypto-common-0.2.2
                               rust-dashmap-6.2.1
                               rust-defmt-0.3.101
                               rust-defmt-1.2.0
                               rust-defmt-macros-1.2.0
                               rust-defmt-parser-1.1.0
                               rust-derive-more-2.1.1
                               rust-derive-more-impl-2.1.1
                               rust-digest-0.10.7
                               rust-digest-0.11.3
                               rust-displaydoc-0.2.7
                               rust-document-features-0.2.12
                               rust-dunce-1.0.5
                               rust-either-1.19.0
                               rust-encoding-rs-0.8.44
                               rust-encoding-rs-io-0.1.8
                               rust-env-home-0.1.0
                               rust-equivalent-1.0.3
                               rust-errno-0.3.15
                               rust-error-code-3.4.0
                               rust-etcetera-0.11.0
                               rust-faster-hex-0.10.1
                               rust-fastrand-2.5.0
                               rust-faststr-0.2.34
                               rust-filetime-0.2.30
                               rust-find-msvc-tools-0.1.16
                               rust-fnv-1.0.7
                               rust-foldhash-0.1.5
                               rust-foldhash-0.2.0
                               rust-futures-core-0.3.34
                               rust-futures-executor-0.3.34
                               rust-futures-macro-0.3.34
                               rust-futures-task-0.3.34
                               rust-futures-util-0.3.34
                               rust-generational-arena-0.2.9
                               rust-generic-array-0.14.7
                               rust-generic-singleton-0.5.3
                               rust-getrandom-0.3.4
                               rust-getrandom-0.4.3
                               rust-gix-0.85.0
                               rust-gix-actor-0.41.2
                               rust-gix-attributes-0.33.2
                               rust-gix-bitmap-0.3.3
                               rust-gix-chunk-0.7.3
                               rust-gix-command-0.9.2
                               rust-gix-commitgraph-0.37.1
                               rust-gix-config-0.58.0
                               rust-gix-config-value-0.18.1
                               rust-gix-date-0.15.6
                               rust-gix-diff-0.65.0
                               rust-gix-dir-0.27.0
                               rust-gix-discover-0.53.0
                               rust-gix-error-0.2.5
                               rust-gix-features-0.48.1
                               rust-gix-filter-0.32.0
                               rust-gix-fs-0.21.2
                               rust-gix-glob-0.26.1
                               rust-gix-hash-0.25.1
                               rust-gix-hashtable-0.15.2
                               rust-gix-ignore-0.21.1
                               rust-gix-imara-diff-0.2.5
                               rust-gix-index-0.53.0
                               rust-gix-lock-23.0.1
                               rust-gix-object-0.62.0
                               rust-gix-odb-0.82.0
                               rust-gix-pack-0.72.0
                               rust-gix-packetline-0.21.5
                               rust-gix-path-0.12.6
                               rust-gix-pathspec-0.18.1
                               rust-gix-protocol-0.63.0
                               rust-gix-quote-0.7.2
                               rust-gix-ref-0.65.0
                               rust-gix-refspec-0.43.0
                               rust-gix-revision-0.47.0
                               rust-gix-revwalk-0.33.0
                               rust-gix-sec-0.14.2
                               rust-gix-shallow-0.12.1
                               rust-gix-status-0.32.0
                               rust-gix-submodule-0.32.0
                               rust-gix-tempfile-23.0.2
                               rust-gix-trace-0.1.21
                               rust-gix-transport-0.57.2
                               rust-gix-traverse-0.59.0
                               rust-gix-url-0.36.2
                               rust-gix-utils-0.3.6
                               rust-gix-validate-0.11.4
                               rust-gix-worktree-0.54.0
                               rust-gix-worktree-stream-0.34.0
                               rust-glob-0.3.4
                               rust-globset-0.4.22
                               rust-grep-matcher-0.1.8
                               rust-grep-regex-0.1.14
                               rust-grep-searcher-0.1.16
                               rust-half-2.7.1
                               rust-hash32-0.3.1
                               rust-hashbrown-0.12.3
                               rust-hashbrown-0.14.5
                               rust-hashbrown-0.15.5
                               rust-hashbrown-0.16.1
                               rust-hashbrown-0.17.2
                               rust-heapless-0.8.0
                               rust-hermit-abi-0.5.3
                               rust-home-0.5.12
                               rust-httparse-1.10.1
                               rust-hybrid-array-0.4.15
                               rust-iana-time-zone-0.1.65
                               rust-iana-time-zone-haiku-0.1.2
                               rust-icu-casemap-2.4.0
                               rust-icu-casemap-data-2.4.0
                               rust-icu-collections-2.4.0
                               rust-icu-locale-core-2.4.0
                               rust-icu-locale-fallback-2.4.0
                               rust-icu-locale-fallback-data-2.4.0
                               rust-icu-properties-2.4.0
                               rust-icu-properties-data-2.4.0
                               rust-icu-provider-2.4.0
                               rust-icu-segmenter-2.4.0
                               rust-icu-segmenter-data-2.4.0
                               rust-ignore-0.4.35
                               rust-im-15.1.0
                               rust-im-lists-0.12.2
                               rust-im-rc-15.1.0
                               rust-imara-diff-0.2.0
                               rust-imbl-sized-chunks-0.1.3
                               rust-indexmap-1.9.3
                               rust-indexmap-2.14.2
                               rust-indoc-2.0.8
                               rust-is-docker-0.2.0
                               rust-is-wsl-0.4.0
                               rust-itertools-0.13.0
                               rust-itoa-1.0.19
                               rust-jiff-0.2.46
                               rust-jiff-core-0.1.8
                               rust-jiff-static-0.2.46
                               rust-jiff-tzdb-0.1.10
                               rust-jiff-tzdb-platform-0.1.3
                               rust-js-sys-0.3.107
                               rust-kstring-2.0.0
                               rust-lasso-0.7.3
                               rust-lazy-regex-3.6.2
                               rust-lazy-regex-proc-macros-3.6.2
                               rust-libc-0.2.191
                               rust-libloading-0.7.4
                               rust-libloading-0.8.9
                               rust-libm-0.2.16
                               rust-linux-raw-sys-0.12.1
                               rust-linux-raw-sys-0.4.15
                               rust-litemap-0.8.3
                               rust-litrs-1.1.0
                               rust-lock-api-0.4.14
                               rust-log-0.4.35
                               rust-maybe-async-0.2.11
                               rust-md-5-0.10.6
                               rust-memchr-2.8.3
                               rust-memmap2-0.9.12
                               rust-minimad-0.13.1
                               rust-mio-1.2.5
                               rust-multiversion-no-op-1.0.0
                               rust-munge-0.4.7
                               rust-munge-macro-0.4.7
                               rust-nonempty-0.12.0
                               rust-nucleo-0.5.0
                               rust-nucleo-matcher-0.3.1
                               rust-num-bigint-0.4.8
                               rust-num-cpus-1.17.0
                               rust-num-integer-0.1.47
                               rust-num-rational-0.4.2
                               rust-num-traits-0.2.19
                               rust-once-cell-1.21.4
                               rust-oorandom-11.1.5
                               rust-open-5.4.5
                               rust-ordered-float-5.5.1
                               rust-page-size-0.6.0
                               rust-parking-lot-0.12.5
                               rust-parking-lot-core-0.9.12
                               rust-paste-1.0.15
                               rust-percent-encoding-2.3.2
                               rust-pin-project-lite-0.2.19
                               rust-polling-3.11.0
                               rust-portable-atomic-1.15.0
                               rust-portable-atomic-util-0.2.8
                               rust-potential-utf-0.1.6
                               rust-ppv-lite86-0.2.21
                               rust-proc-macro2-1.0.107
                               rust-prodash-31.0.1
                               rust-ptr-meta-0.3.2
                               rust-ptr-meta-derive-0.3.2
                               rust-pulldown-cmark-0.13.6
                               rust-quickcheck-1.1.0
                               rust-quote-1.0.47
                               rust-r-efi-5.3.0
                               rust-r-efi-6.0.0
                               rust-rancor-0.1.3
                               rust-rand-0.10.4
                               rust-rand-0.8.8
                               rust-rand-0.9.5
                               rust-rand-chacha-0.9.0
                               rust-rand-core-0.10.1
                               rust-rand-core-0.6.4
                               rust-rand-core-0.9.5
                               rust-rand-xoshiro-0.6.0
                               rust-rand-xoshiro-0.7.0
                               rust-rayon-1.12.0
                               rust-rayon-core-1.13.0
                               rust-redox-syscall-0.5.18
                               rust-ref-cast-1.0.27
                               rust-ref-cast-impl-1.0.27
                               rust-regex-1.13.2
                               rust-regex-automata-0.4.19
                               rust-regex-cursor-0.1.5
                               rust-regex-syntax-0.8.12
                               rust-rend-0.5.4
                               rust-repr-offset-0.2.2
                               rust-rkyv-0.8.18
                               rust-rkyv-derive-0.8.18
                               rust-ropey-1.6.1
                               rust-rustc-hash-2.1.3
                               rust-rustc-version-0.4.1
                               rust-rustix-0.38.44
                               rust-rustix-1.1.6
                               rust-rustversion-1.0.23
                               rust-ryu-1.0.23
                               rust-safe-arch-0.7.4
                               rust-same-file-1.0.6
                               rust-scopeguard-1.2.0
                               rust-semver-1.0.28
                               rust-serde-1.0.229
                               rust-serde-core-1.0.229
                               rust-serde-derive-1.0.229
                               rust-serde-json-1.0.154
                               rust-serde-spanned-1.1.3
                               rust-sha1-0.10.7
                               rust-sha1-checked-0.10.0
                               rust-sha2-0.11.3
                               rust-shared-vector-0.4.5
                               rust-shell-words-1.1.1
                               rust-shlex-2.0.1
                               rust-signal-hook-0.3.18
                               rust-signal-hook-0.4.6
                               rust-signal-hook-mio-0.2.5
                               rust-signal-hook-registry-1.4.8
                               rust-signal-hook-tokio-0.4.0
                               rust-simdutf8-0.1.5
                               rust-sized-chunks-0.6.5
                               rust-slab-0.4.12
                               rust-slotmap-1.1.1
                               rust-smallvec-1.16.6
                               rust-smartstring-1.0.1
                               rust-smawk-0.3.3
                               rust-socket2-0.6.5
                               rust-sonic-number-0.1.3
                               rust-sonic-rs-0.5.12
                               rust-sonic-simd-0.1.4
                               rust-spin-0.9.9
                               rust-stable-deref-trait-1.2.1
                               rust-static-assertions-1.1.0
                               rust-steel-core-0.8.3.b4c8eb6
                               rust-steel-derive-0.8.3.b4c8eb6
                               rust-steel-doc-0.8.3.b4c8eb6
                               rust-steel-gen-0.8.3.b4c8eb6
                               rust-steel-imbl-7.1.0
                               rust-steel-parser-0.8.3.b4c8eb6
                               rust-steel-quickscope-0.3.3.b4c8eb6
                               rust-steel-rc-0.8.3.b4c8eb6
                               rust-str-indices-0.4.4
                               rust-strict-0.2.0
                               rust-strsim-0.11.1
                               rust-syn-1.0.109
                               rust-syn-2.0.119
                               rust-syn-3.0.10
                               rust-synstructure-0.14.0
                               rust-tempfile-3.27.0
                               rust-termcolor-1.4.1
                               rust-termimad-0.31.3
                               rust-termina-0.3.3
                               rust-termini-1.0.0
                               rust-textwrap-0.16.4
                               rust-thin-vec-0.2.21
                               rust-thiserror-2.0.21
                               rust-thiserror-impl-2.0.21
                               rust-threadpool-1.8.1
                               rust-tinystr-0.8.5
                               rust-tinytemplate-1.2.1
                               rust-tinyvec-1.13.3
                               rust-tokio-1.54.1
                               rust-tokio-macros-2.7.2
                               rust-tokio-stream-0.1.19
                               rust-toml-1.2.3+spec-1.1.0
                               rust-toml-datetime-1.1.3+spec-1.1.0
                               rust-toml-parser-1.1.7+spec-1.1.0
                               rust-toml-writer-1.2.0+spec-1.1.0
                               rust-tree-house-0.4.0
                               rust-tree-house-bindings-0.3.2
                               rust-tstr-0.2.4
                               rust-tstr-proc-macros-0.2.2
                               rust-typed-arena-2.0.2
                               rust-typenum-1.20.1
                               rust-typewit-1.15.2
                               rust-uluru-3.1.0
                               rust-unicase-2.10.0
                               rust-unicode-bom-2.0.3
                               rust-unicode-general-category-1.1.0
                               rust-unicode-ident-1.0.27
                               rust-unicode-normalization-0.1.26
                               rust-unicode-segmentation-1.13.3
                               rust-unicode-width-0.1.12
                               rust-unicode-width-0.2.3
                               rust-utf-types-1.0.0
                               rust-utf8-iter-1.1.0
                               rust-uuid-1.29.3
                               rust-version-check-0.9.5
                               rust-walkdir-2.5.1
                               rust-wasi-0.11.1+wasi-snapshot-preview1
                               rust-wasip2-1.0.4+wasi-0.2.12
                               rust-wasm-bindgen-0.2.130
                               rust-wasm-bindgen-macro-0.2.130
                               rust-wasm-bindgen-macro-support-0.2.130
                               rust-wasm-bindgen-shared-0.2.130
                               rust-weak-table-0.3.2
                               rust-which-8.0.6
                               rust-wide-0.7.33
                               rust-winapi-0.3.9
                               rust-winapi-i686-pc-windows-gnu-0.4.0
                               rust-winapi-util-0.1.11
                               rust-winapi-x86-64-pc-windows-gnu-0.4.0
                               rust-windows-aarch64-gnullvm-0.52.6
                               rust-windows-aarch64-msvc-0.52.6
                               rust-windows-core-0.62.2
                               rust-windows-i686-gnu-0.52.6
                               rust-windows-i686-gnullvm-0.52.6
                               rust-windows-i686-msvc-0.52.6
                               rust-windows-implement-0.60.2
                               rust-windows-interface-0.59.3
                               rust-windows-link-0.101.0
                               rust-windows-link-0.2.1
                               rust-windows-result-0.4.1
                               rust-windows-strings-0.5.1
                               rust-windows-sys-0.101.0
                               rust-windows-sys-0.59.0
                               rust-windows-sys-0.61.2
                               rust-windows-targets-0.52.6
                               rust-windows-x86-64-gnu-0.52.6
                               rust-windows-x86-64-gnullvm-0.52.6
                               rust-windows-x86-64-msvc-0.52.6
                               rust-winnow-1.0.5
                               rust-wit-bindgen-0.57.1
                               rust-writeable-0.6.4
                               rust-xdg-3.0.0
                               rust-yoke-0.8.4
                               rust-yoke-derive-0.8.4
                               rust-zerocopy-0.8.66
                               rust-zerocopy-derive-0.8.66
                               rust-zerofrom-0.1.8
                               rust-zerofrom-derive-0.1.8
                               rust-zerotrie-0.2.5
                               rust-zerovec-0.11.9
                               rust-zerovec-derive-0.11.7
                               rust-zlib-rs-0.6.9
                               rust-zmij-1.0.23))

                     (oo7 =>
                                               (list rust-aes-0.9.4
                                                rust-aho-corasick-1.1.5
                                                rust-anstream-1.0.0
                                                rust-anstyle-1.0.14
                                                rust-anstyle-parse-1.0.0
                                                rust-anstyle-query-1.1.5
                                                rust-anstyle-wincon-3.0.11
                                                rust-anyhow-1.0.104
                                                rust-ashpd-0.14.2
                                                rust-async-channel-2.5.0
                                                rust-async-fs-2.2.0
                                                rust-async-io-2.6.0
                                                rust-async-lock-3.5.0
                                                rust-async-task-4.7.1
                                                rust-async-trait-0.1.92
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.1
                                                rust-base64-0.23.1
                                                rust-bitflags-2.13.2
                                                rust-block-0.1.6
                                                rust-block-buffer-0.12.1
                                                rust-block-padding-0.4.2
                                                rust-blocking-1.7.0
                                                rust-blowfish-0.10.0
                                                rust-bumpalo-3.20.4
                                                rust-byteorder-1.5.0
                                                rust-bytes-1.12.2
                                                rust-cargo-credential-0.4.11
                                                rust-cbc-0.2.1
                                                rust-cc-1.11.2
                                                rust-cfg-if-1.0.5
                                                rust-cipher-0.5.2
                                                rust-clap-4.6.8
                                                rust-clap-builder-4.6.7
                                                rust-clap-derive-4.6.8
                                                rust-clap-lex-1.1.2
                                                rust-cmov-0.5.4
                                                rust-colorchoice-1.0.5
                                                rust-concurrent-queue-2.5.0
                                                rust-const-oid-0.10.3
                                                rust-cpubits-0.1.1
                                                rust-cpufeatures-0.3.1
                                                rust-crossbeam-utils-0.8.23
                                                rust-crypto-common-0.2.2
                                                rust-ctutils-0.4.8
                                                rust-deranged-0.5.9
                                                rust-digest-0.11.3
                                                rust-ecb-0.2.1
                                                rust-endi-1.1.1
                                                rust-errno-0.3.15
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-fastrand-2.5.0
                                                rust-find-msvc-tools-0.1.15
                                                rust-foreign-types-0.3.2
                                                rust-foreign-types-shared-0.1.1
                                                rust-formatx-0.4.2
                                                rust-futures-channel-0.3.34
                                                rust-futures-core-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-lite-2.6.1
                                                rust-futures-macro-0.3.34
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-getrandom-0.3.4
                                                rust-getrandom-0.4.3
                                                rust-gettext-rs-0.8.0
                                                rust-gettext-sys-0.27.0
                                                rust-heck-0.5.0
                                                rust-hermit-abi-0.5.3
                                                rust-hex-0.4.3
                                                rust-hkdf-0.13.0
                                                rust-hmac-0.13.0
                                                rust-hybrid-array-0.4.15
                                                rust-inout-0.2.6
                                                rust-is-terminal-polyfill-1.70.2
                                                rust-itoa-1.0.19
                                                rust-js-sys-0.3.107
                                                rust-lazy-static-1.5.1
                                                rust-libc-0.2.191
                                                rust-libm-0.2.16
                                                rust-linux-raw-sys-0.12.1
                                                rust-locale-config-0.3.0
                                                rust-lock-api-0.4.14
                                                rust-log-0.4.35
                                                rust-malloc-buf-0.0.6
                                                rust-matchers-0.2.0
                                                rust-md-5-0.11.0
                                                rust-memchr-2.8.3
                                                rust-memoffset-0.9.1
                                                rust-mio-1.2.5
                                                rust-nu-ansi-term-0.50.3
                                                rust-num-0.4.3
                                                rust-num-bigint-0.4.8
                                                rust-num-bigint-dig-0.9.1
                                                rust-num-complex-0.4.6
                                                rust-num-conv-0.2.2
                                                rust-num-integer-0.1.47
                                                rust-num-iter-0.1.46
                                                rust-num-rational-0.4.2
                                                rust-num-threads-0.1.8
                                                rust-num-traits-0.2.19
                                                rust-objc-0.2.7
                                                rust-objc-foundation-0.1.1
                                                rust-objc-id-0.1.1
                                                rust-once-cell-1.21.4
                                                rust-once-cell-polyfill-1.70.2
                                                rust-openssl-0.10.82
                                                rust-openssl-macros-0.1.1
                                                rust-openssl-sys-0.9.118
                                                rust-ordered-stream-0.2.0
                                                rust-parking-2.2.1
                                                rust-parking-lot-0.12.5
                                                rust-parking-lot-core-0.9.12
                                                rust-pbkdf2-0.13.0
                                                rust-pin-project-lite-0.2.17
                                                rust-piper-0.2.5
                                                rust-pkg-config-0.3.34
                                                rust-polling-3.11.0
                                                rust-portable-atomic-1.15.0
                                                rust-powerfmt-0.2.1
                                                rust-ppv-lite86-0.2.21
                                                rust-proc-macro2-1.0.107
                                                rust-pyo3-0.30.1
                                                rust-pyo3-async-runtimes-0.30.0
                                                rust-pyo3-build-config-0.30.1
                                                rust-pyo3-ffi-0.30.1
                                                rust-pyo3-macros-0.30.1
                                                rust-pyo3-macros-backend-0.30.1
                                                rust-quote-1.0.47
                                                rust-r-efi-5.3.0
                                                rust-r-efi-6.0.0
                                                rust-rand-0.9.5
                                                rust-rand-chacha-0.9.0
                                                rust-rand-core-0.9.5
                                                rust-redox-syscall-0.5.18
                                                rust-regex-1.13.2
                                                rust-regex-automata-0.4.19
                                                rust-regex-syntax-0.8.12
                                                rust-rpassword-7.5.5
                                                rust-rtoolbox-0.0.6
                                                rust-rustix-1.1.6
                                                rust-rustversion-1.0.23
                                                rust-scopeguard-1.2.0
                                                rust-serde-1.0.229
                                                rust-serde-bytes-0.11.19
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-serde-json-1.0.154
                                                rust-serde-repr-0.1.21
                                                rust-sha1-0.11.0
                                                rust-sha2-0.11.1
                                                rust-sharded-slab-0.1.7
                                                rust-shlex-2.0.1
                                                rust-signal-hook-registry-1.4.8
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.6
                                                rust-socket2-0.6.5
                                                rust-strsim-0.11.1
                                                rust-subtle-2.6.1
                                                rust-syn-2.0.119
                                                rust-syn-3.0.10
                                                rust-target-lexicon-0.13.6
                                                rust-temp-dir-0.1.16
                                                rust-tempfile-3.27.0
                                                rust-thiserror-2.0.21
                                                rust-thiserror-impl-2.0.21
                                                rust-thread-local-1.1.10
                                                rust-time-0.3.55
                                                rust-time-core-0.1.9
                                                rust-time-macros-0.2.32
                                                rust-tokio-1.54.1
                                                rust-tokio-macros-2.7.2
                                                rust-tokio-stream-0.1.19
                                                rust-tracing-0.1.44
                                                rust-tracing-attributes-0.1.31
                                                rust-tracing-core-0.1.36
                                                rust-tracing-journald-0.3.2
                                                rust-tracing-log-0.2.0
                                                rust-tracing-subscriber-0.3.23
                                                rust-typenum-1.20.1
                                                rust-uds-windows-1.2.1
                                                rust-unicode-ident-1.0.27
                                                rust-utf8parse-0.2.2
                                                rust-uuid-1.29.3
                                                rust-valuable-0.1.1
                                                rust-vcpkg-0.2.15
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasip2-1.0.4+wasi-0.2.12
                                                rust-wasm-bindgen-0.2.130
                                                rust-wasm-bindgen-macro-0.2.130
                                                rust-wasm-bindgen-macro-support-0.2.130
                                                rust-wasm-bindgen-shared-0.2.130
                                                rust-winapi-0.3.9
                                                rust-winapi-i686-pc-windows-gnu-0.4.0
                                                rust-winapi-x86-64-pc-windows-gnu-0.4.0
                                                rust-windows-link-0.2.1
                                                rust-windows-sys-0.61.2
                                                rust-winnow-1.0.5
                                                rust-wit-bindgen-0.57.1
                                                rust-zbus-6.3.0
                                                rust-zbus-macros-6.3.0
                                                rust-zbus-utils-6.1.0
                                                rust-zcheapstr-1.2.0
                                                rust-zerocopy-0.8.63
                                                rust-zerocopy-derive-0.8.63
                                                rust-zeroize-1.9.2
                                                rust-zeroize-derive-1.5.0
                                                rust-zgvariant-2.0.0
                                                rust-zgvariant-derive-2.0.0
                                                rust-zmij-1.0.23
                                                rust-zruntime-0.2.3))

                     (package-version-server =>
                                               (list rust-addr2line-0.22.0
                                                rust-adler-1.0.2
                                                rust-aho-corasick-1.1.3
                                                rust-android-system-properties-0.1.5
                                                rust-android-tzdata-0.1.1
                                                rust-anyhow-1.0.92
                                                rust-async-trait-0.1.80
                                                rust-auto-impl-1.2.0
                                                rust-autocfg-1.3.0
                                                rust-backtrace-0.3.73
                                                rust-base64-0.21.7
                                                rust-bitflags-1.3.2
                                                rust-bitflags-2.5.0
                                                rust-bumpalo-3.16.0
                                                rust-bytes-1.6.0
                                                rust-cc-1.0.99
                                                rust-cfg-if-1.0.0
                                                rust-chrono-0.4.38
                                                rust-chrono-humanize-0.2.3
                                                rust-core-foundation-0.9.4
                                                rust-core-foundation-sys-0.8.6
                                                rust-dashmap-5.5.3
                                                rust-deranged-0.3.11
                                                rust-either-1.13.0
                                                rust-encoding-rs-0.8.34
                                                rust-equivalent-1.0.1
                                                rust-errno-0.3.9
                                                rust-fastrand-2.1.0
                                                rust-fnv-1.0.7
                                                rust-foreign-types-0.3.2
                                                rust-foreign-types-shared-0.1.1
                                                rust-form-urlencoded-1.2.1
                                                rust-futures-0.3.30
                                                rust-futures-channel-0.3.30
                                                rust-futures-core-0.3.30
                                                rust-futures-io-0.3.30
                                                rust-futures-macro-0.3.30
                                                rust-futures-sink-0.3.30
                                                rust-futures-task-0.3.30
                                                rust-futures-util-0.3.30
                                                rust-gimli-0.29.0
                                                rust-h2-0.3.26
                                                rust-hashbrown-0.14.5
                                                rust-hermit-abi-0.3.9
                                                rust-http-0.2.12
                                                rust-http-body-0.4.6
                                                rust-httparse-1.9.4
                                                rust-httpdate-1.0.3
                                                rust-hyper-0.14.29
                                                rust-hyper-tls-0.5.0
                                                rust-iana-time-zone-0.1.60
                                                rust-iana-time-zone-haiku-0.1.2
                                                rust-idna-0.5.0
                                                rust-indexmap-2.2.6
                                                rust-ipnet-2.9.0
                                                rust-itertools-0.5.10
                                                rust-itoa-1.0.11
                                                rust-js-sys-0.3.69
                                                rust-lazy-static-1.5.0
                                                rust-libc-0.2.155
                                                rust-linux-raw-sys-0.4.14
                                                rust-lock-api-0.4.12
                                                rust-log-0.4.21
                                                rust-lsp-types-0.94.1
                                                rust-memchr-2.7.4
                                                rust-mime-0.3.17
                                                rust-miniz-oxide-0.7.4
                                                rust-mio-0.8.11
                                                rust-native-tls-0.2.12
                                                rust-num-conv-0.1.0
                                                rust-num-cpus-1.16.0
                                                rust-num-traits-0.2.19
                                                rust-object-0.36.0
                                                rust-once-cell-1.19.0
                                                rust-openssl-0.10.64
                                                rust-openssl-macros-0.1.1
                                                rust-openssl-probe-0.1.5
                                                rust-openssl-sys-0.9.102
                                                rust-parking-lot-0.12.3
                                                rust-parking-lot-core-0.9.10
                                                rust-percent-encoding-2.3.1
                                                rust-pin-project-1.1.5
                                                rust-pin-project-internal-1.1.5
                                                rust-pin-project-lite-0.2.14
                                                rust-pin-utils-0.1.0
                                                rust-pkg-config-0.3.30
                                                rust-powerfmt-0.2.0
                                                rust-proc-macro2-1.0.86
                                                rust-quote-1.0.36
                                                rust-redox-syscall-0.5.2
                                                rust-regex-1.10.5
                                                rust-regex-automata-0.4.7
                                                rust-regex-syntax-0.8.4
                                                rust-reqwest-0.11.27
                                                rust-rustc-demangle-0.1.24
                                                rust-rustix-0.38.34
                                                rust-rustls-pemfile-1.0.4
                                                rust-ryu-1.0.18
                                                rust-schannel-0.1.23
                                                rust-scopeguard-1.2.0
                                                rust-security-framework-2.11.0
                                                rust-security-framework-sys-2.11.0
                                                rust-semver-rs-0.2.0
                                                rust-serde-1.0.203
                                                rust-serde-derive-1.0.203
                                                rust-serde-json-1.0.117
                                                rust-serde-repr-0.1.19
                                                rust-serde-urlencoded-0.7.1
                                                rust-signal-hook-registry-1.4.2
                                                rust-slab-0.4.9
                                                rust-smallvec-1.13.2
                                                rust-socket2-0.5.7
                                                rust-syn-2.0.87
                                                rust-sync-wrapper-0.1.2
                                                rust-system-configuration-0.5.1
                                                rust-system-configuration-sys-0.5.0
                                                rust-tempfile-3.10.1
                                                rust-thiserror-1.0.68
                                                rust-thiserror-impl-1.0.68
                                                rust-time-0.3.36
                                                rust-time-core-0.1.2
                                                rust-time-macros-0.2.18
                                                rust-tinyvec-1.6.0
                                                rust-tinyvec-macros-0.1.1
                                                rust-tokio-1.38.0
                                                rust-tokio-macros-2.3.0
                                                rust-tokio-native-tls-0.3.1
                                                rust-tokio-util-0.7.11
                                                rust-tower-0.4.13
                                                rust-tower-layer-0.3.2
                                                rust-tower-lsp-0.20.0
                                                rust-tower-lsp-macros-0.9.0
                                                rust-tower-service-0.3.2
                                                rust-tracing-0.1.40
                                                rust-tracing-attributes-0.1.27
                                                rust-tracing-core-0.1.32
                                                rust-tree-sitter-0.22.6
                                                rust-tree-sitter-json-0.21.0
                                                rust-try-lock-0.2.5
                                                rust-unicase-2.8.0
                                                rust-unicode-bidi-0.3.15
                                                rust-unicode-ident-1.0.12
                                                rust-unicode-normalization-0.1.23
                                                rust-url-2.5.2
                                                rust-urlencoding-2.1.3
                                                rust-vcpkg-0.2.15
                                                rust-want-0.3.1
                                                rust-wasi-0.11.0+wasi-snapshot-preview1
                                                rust-wasm-bindgen-0.2.92
                                                rust-wasm-bindgen-backend-0.2.92
                                                rust-wasm-bindgen-futures-0.4.42
                                                rust-wasm-bindgen-macro-0.2.92
                                                rust-wasm-bindgen-macro-support-0.2.92
                                                rust-wasm-bindgen-shared-0.2.92
                                                rust-web-sys-0.3.69
                                                rust-windows-aarch64-gnullvm-0.48.5
                                                rust-windows-aarch64-gnullvm-0.52.5
                                                rust-windows-aarch64-msvc-0.48.5
                                                rust-windows-aarch64-msvc-0.52.5
                                                rust-windows-core-0.52.0
                                                rust-windows-i686-gnu-0.48.5
                                                rust-windows-i686-gnu-0.52.5
                                                rust-windows-i686-gnullvm-0.52.5
                                                rust-windows-i686-msvc-0.48.5
                                                rust-windows-i686-msvc-0.52.5
                                                rust-windows-sys-0.48.0
                                                rust-windows-sys-0.52.0
                                                rust-windows-targets-0.48.5
                                                rust-windows-targets-0.52.5
                                                rust-windows-x86-64-gnu-0.48.5
                                                rust-windows-x86-64-gnu-0.52.5
                                                rust-windows-x86-64-gnullvm-0.48.5
                                                rust-windows-x86-64-gnullvm-0.52.5
                                                rust-windows-x86-64-msvc-0.48.5
                                                rust-windows-x86-64-msvc-0.52.5
                                                rust-winreg-0.50.0))

                     (neomacs-next =>
                                               (list rust-ab-glyph-0.2.32
                                                rust-ab-glyph-rasterizer-0.1.10
                                                rust-addr2line-0.25.1
                                                rust-adler2-2.0.1
                                                rust-aes-0.9.1
                                                rust-ahash-0.8.12
                                                rust-aho-corasick-1.1.4
                                                rust-aliasable-0.1.3
                                                rust-aligned-0.4.3
                                                rust-aligned-vec-0.6.4
                                                rust-alloc-no-stdlib-2.0.4
                                                rust-alloc-stdlib-0.2.2
                                                rust-alloca-0.4.0
                                                rust-allocator-api2-0.2.21
                                                rust-allsorts-0.17.0
                                                rust-alsa-0.9.1
                                                rust-alsa-sys-0.3.1
                                                rust-android-activity-0.6.1
                                                rust-android-properties-0.2.2
                                                rust-android-system-properties-0.1.5
                                                rust-anes-0.1.6
                                                rust-anstream-1.0.0
                                                rust-anstyle-1.0.14
                                                rust-anstyle-parse-1.0.0
                                                rust-anstyle-query-1.1.5
                                                rust-anstyle-wincon-3.0.11
                                                rust-anyhow-1.0.104
                                                rust-ar-archive-writer-0.5.1
                                                rust-arbitrary-1.4.2
                                                rust-arg-enum-proc-macro-0.3.4
                                                rust-arrayref-0.3.9
                                                rust-arrayvec-0.7.6
                                                rust-as-raw-xcb-connection-1.0.1
                                                rust-as-slice-0.2.1
                                                rust-ash-0.38.0+1.3.281
                                                rust-asn1-rs-0.7.2
                                                rust-asn1-rs-derive-0.6.0
                                                rust-asn1-rs-impl-0.2.0
                                                rust-atomic-refcell-0.1.14
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.0
                                                rust-av-scenechange-0.14.1
                                                rust-av1-grain-0.2.5
                                                rust-avif-serialize-0.8.8
                                                rust-axum-0.8.9
                                                rust-axum-core-0.5.6
                                                rust-backtrace-0.3.76
                                                rust-base64-0.22.1
                                                rust-base64-0.23.1
                                                rust-bincode-2.0.1
                                                rust-bindgen-0.72.1
                                                rust-bit-field-0.10.3
                                                rust-bit-set-0.10.0
                                                rust-bit-set-0.8.0
                                                rust-bit-vec-0.8.0
                                                rust-bit-vec-0.9.1
                                                rust-bitflags-1.3.2
                                                rust-bitflags-2.13.1
                                                rust-bitreader-0.3.11
                                                rust-bitstream-io-4.10.0
                                                rust-block-buffer-0.12.0
                                                rust-block-padding-0.4.2
                                                rust-block2-0.6.2
                                                rust-bon-3.10.0
                                                rust-bon-macros-3.10.0
                                                rust-borsh-1.5.7
                                                rust-brotli-decompressor-5.0.0
                                                rust-built-0.8.0
                                                rust-bumpalo-3.20.2
                                                rust-bytemuck-1.25.2
                                                rust-bytemuck-derive-1.10.2
                                                rust-byteorder-1.5.0
                                                rust-byteorder-lite-0.1.0
                                                rust-bytes-1.11.1
                                                rust-calloop-0.14.4
                                                rust-calloop-wayland-source-0.4.1
                                                rust-cast-0.3.0
                                                rust-cbc-0.2.1
                                                rust-cc-1.4.5
                                                rust-cesu8-1.1.0
                                                rust-cexpr-0.6.0
                                                rust-cfg-aliases-0.1.1
                                                rust-cfg-aliases-0.2.2
                                                rust-cfg-expr-0.17.2
                                                rust-cfg-if-1.0.4
                                                rust-ciborium-0.2.2
                                                rust-ciborium-io-0.2.2
                                                rust-ciborium-ll-0.2.2
                                                rust-cipher-0.5.2
                                                rust-clang-sys-1.8.1
                                                rust-clap-4.6.1
                                                rust-clap-builder-4.6.0
                                                rust-clap-derive-4.6.1
                                                rust-clap-lex-1.1.0
                                                rust-claxon-0.4.3
                                                rust-clipboard-win-5.4.3
                                                rust-cmov-0.5.4
                                                rust-codespan-reporting-0.13.1
                                                rust-color-quant-1.1.0
                                                rust-colorchoice-1.0.5
                                                rust-colored-3.1.1
                                                rust-combine-4.6.7
                                                rust-command-group-5.0.1
                                                rust-concurrent-queue-2.5.0
                                                rust-const-oid-0.10.2
                                                rust-convert-case-0.10.0
                                                rust-convert-case-0.11.0
                                                rust-corcovado-0.5.29
                                                rust-core-foundation-0.10.1
                                                rust-core-foundation-sys-0.8.7
                                                rust-core-maths-0.1.1
                                                rust-coreaudio-rs-0.11.3
                                                rust-coreaudio-sys-0.2.17
                                                rust-cpal-0.15.3
                                                rust-cpubits-0.1.1
                                                rust-cpufeatures-0.3.0
                                                rust-cranelift-assembler-x64-0.134.3
                                                rust-cranelift-assembler-x64-meta-0.134.3
                                                rust-cranelift-bforest-0.134.3
                                                rust-cranelift-bitset-0.134.3
                                                rust-cranelift-codegen-0.134.3
                                                rust-cranelift-codegen-meta-0.134.3
                                                rust-cranelift-codegen-shared-0.134.3
                                                rust-cranelift-control-0.134.3
                                                rust-cranelift-entity-0.134.3
                                                rust-cranelift-frontend-0.134.3
                                                rust-cranelift-isle-0.134.3
                                                rust-cranelift-jit-0.134.3
                                                rust-cranelift-module-0.134.3
                                                rust-cranelift-native-0.134.3
                                                rust-cranelift-object-0.134.3
                                                rust-cranelift-srcgen-0.134.3
                                                rust-crc32fast-1.5.0
                                                rust-criterion-0.8.2
                                                rust-criterion-plot-0.8.2
                                                rust-crossbeam-channel-0.5.15
                                                rust-crossbeam-deque-0.8.7
                                                rust-crossbeam-epoch-0.9.20
                                                rust-crossbeam-utils-0.8.21
                                                rust-crossterm-0.29.0
                                                rust-crossterm-winapi-0.9.1
                                                rust-crunchy-0.2.4
                                                rust-crypto-common-0.2.2
                                                rust-ctutils-0.4.5
                                                rust-cty-0.2.2
                                                rust-cursor-icon-1.2.0
                                                rust-darling-0.21.3
                                                rust-darling-0.24.1
                                                rust-darling-core-0.21.3
                                                rust-darling-core-0.24.1
                                                rust-darling-macro-0.21.3
                                                rust-darling-macro-0.24.1
                                                rust-dasp-sample-0.11.0
                                                rust-data-encoding-2.11.0
                                                rust-data-url-0.3.2
                                                rust-dbus-0.9.11
                                                rust-debugid-0.8.0
                                                rust-der-parser-10.0.0
                                                rust-deranged-0.5.8
                                                rust-derive-more-2.1.1
                                                rust-derive-more-impl-2.1.1
                                                rust-digest-0.11.3
                                                rust-dirs-6.0.0
                                                rust-dirs-sys-0.5.0
                                                rust-dispatch2-0.3.1
                                                rust-displaydoc-0.2.6
                                                rust-dissimilar-1.0.11
                                                rust-dlib-0.5.3
                                                rust-dns-lookup-4.0.1
                                                rust-document-features-0.2.12
                                                rust-downcast-rs-1.2.1
                                                rust-dwrote-0.11.5
                                                rust-either-1.15.0
                                                rust-encoding-rs-0.8.35
                                                rust-enum-dispatch-0.3.13
                                                rust-enum-map-3.1.0
                                                rust-enum-map-derive-1.0.1
                                                rust-enumflags2-0.7.12
                                                rust-enumflags2-derive-0.7.12
                                                rust-enumset-1.1.14
                                                rust-enumset-derive-0.15.0
                                                rust-equator-0.4.2
                                                rust-equator-macro-0.4.2
                                                rust-equivalent-1.0.2
                                                rust-errno-0.3.14
                                                rust-error-code-3.3.2
                                                rust-euclid-0.22.14
                                                rust-expect-test-1.5.1
                                                rust-exr-1.74.0
                                                rust-fallible-iterator-0.3.0
                                                rust-fallible-streaming-iterator-0.1.9
                                                rust-fastrand-2.4.1
                                                rust-fax-0.2.7
                                                rust-fdeflate-0.3.7
                                                rust-filedescriptor-0.8.3
                                                rust-filetime-0.2.29
                                                rust-find-msvc-tools-0.1.12
                                                rust-findshlibs-0.10.2
                                                rust-flate2-1.1.10
                                                rust-float-cmp-0.9.0
                                                rust-fnv-1.0.7
                                                rust-foldhash-0.2.0
                                                rust-font-types-0.11.3
                                                rust-fontconfig-0.11.0
                                                rust-fontconfig-parser-0.5.8
                                                rust-fontdb-0.23.0
                                                rust-form-urlencoded-1.2.3
                                                rust-freetype-rs-0.38.0
                                                rust-fs4-1.1.0
                                                rust-futures-channel-0.3.32
                                                rust-futures-core-0.3.32
                                                rust-futures-executor-0.3.32
                                                rust-futures-io-0.3.34
                                                rust-futures-macro-0.3.32
                                                rust-futures-sink-0.3.32
                                                rust-futures-task-0.3.32
                                                rust-futures-util-0.3.32
                                                rust-gethostname-1.1.0
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.3.4
                                                rust-getrandom-0.4.3
                                                rust-gif-0.14.2
                                                rust-gimli-0.32.3
                                                rust-gimli-0.33.0
                                                rust-gio-0.22.8
                                                rust-gio-sys-0.22.8
                                                rust-gl-generator-0.14.0
                                                rust-glib-0.22.11
                                                rust-glib-macros-0.22.6
                                                rust-glib-sys-0.22.6
                                                rust-glob-0.3.3
                                                rust-glow-0.17.0
                                                rust-glutin-wgl-sys-0.6.1
                                                rust-glyph-names-0.2.0
                                                rust-gobject-sys-0.22.6
                                                rust-gpu-allocator-0.28.0
                                                rust-gstreamer-0.25.3
                                                rust-gstreamer-allocators-0.25.3
                                                rust-gstreamer-allocators-sys-0.25.0
                                                rust-gstreamer-app-0.25.0
                                                rust-gstreamer-app-sys-0.25.0
                                                rust-gstreamer-audio-0.25.3
                                                rust-gstreamer-audio-sys-0.25.3
                                                rust-gstreamer-base-0.25.0
                                                rust-gstreamer-base-sys-0.25.0
                                                rust-gstreamer-pbutils-0.25.2
                                                rust-gstreamer-pbutils-sys-0.25.2
                                                rust-gstreamer-sys-0.25.0
                                                rust-gstreamer-video-0.25.3
                                                rust-gstreamer-video-sys-0.25.0
                                                rust-half-2.7.1
                                                rust-harfrust-0.5.2
                                                rust-hashbrown-0.16.1
                                                rust-hashbrown-0.17.0
                                                rust-hashlink-0.12.1
                                                rust-heck-0.4.1
                                                rust-heck-0.5.0
                                                rust-hermit-abi-0.5.2
                                                rust-hmac-0.13.0
                                                rust-home-0.5.12
                                                rust-hostname-0.4.2
                                                rust-hound-3.5.1
                                                rust-htmlize-1.1.0
                                                rust-http-1.4.2
                                                rust-http-body-1.1.0
                                                rust-http-body-util-0.1.5
                                                rust-httparse-1.10.1
                                                rust-httpdate-1.0.3
                                                rust-hybrid-array-0.4.11
                                                rust-hyper-1.10.1
                                                rust-hyper-util-0.1.20
                                                rust-icu-collections-2.2.0
                                                rust-icu-locale-core-2.2.0
                                                rust-icu-normalizer-2.2.0
                                                rust-icu-normalizer-data-2.2.0
                                                rust-icu-properties-2.2.0
                                                rust-icu-properties-data-2.2.0
                                                rust-icu-provider-2.2.0
                                                rust-ident-case-1.0.1
                                                rust-idna-1.1.0
                                                rust-idna-adapter-1.2.2
                                                rust-image-0.25.10
                                                rust-image-extras-0.1.1
                                                rust-image-webp-0.2.4
                                                rust-imagesize-0.14.0
                                                rust-imagesize-0.15.0
                                                rust-imgref-1.12.1
                                                rust-indexmap-2.14.0
                                                rust-inferno-0.11.21
                                                rust-inferno-0.12.8
                                                rust-inotify-0.11.5
                                                rust-inotify-sys-0.1.8
                                                rust-inout-0.2.2
                                                rust-interpolate-name-0.2.4
                                                rust-is-terminal-0.4.17
                                                rust-is-terminal-polyfill-1.70.2
                                                rust-itertools-0.13.0
                                                rust-itertools-0.14.0
                                                rust-itertools-0.15.0
                                                rust-itoa-1.0.18
                                                rust-jni-0.21.1
                                                rust-jni-0.22.4
                                                rust-jni-macros-0.22.4
                                                rust-jni-sys-0.3.1
                                                rust-jni-sys-0.4.1
                                                rust-jni-sys-macros-0.4.1
                                                rust-jobserver-0.1.34
                                                rust-jpeg-encoder-0.7.1
                                                rust-js-sys-0.3.105
                                                rust-keccak-0.2.2
                                                rust-keyboard-types-0.8.3
                                                rust-khronos-api-3.1.0
                                                rust-khronos-egl-6.0.0
                                                rust-kinded-0.5.1
                                                rust-kinded-macros-0.5.1
                                                rust-kstring-2.0.2
                                                rust-kurbo-0.13.0
                                                rust-lazy-static-1.5.0
                                                rust-lebe-0.5.3
                                                rust-lewton-0.10.2
                                                rust-libc-0.2.189
                                                rust-libdbus-sys-0.2.7
                                                rust-libfuzzer-sys-0.4.12
                                                rust-libloading-0.8.9
                                                rust-libloading-0.9.0
                                                rust-libm-0.2.16
                                                rust-libmimalloc-sys-0.1.49
                                                rust-libredox-0.1.23
                                                rust-libsqlite3-sys-0.39.1
                                                rust-libz-sys-1.1.33
                                                rust-linear-map-1.2.0
                                                rust-linebender-resource-handle-0.1.1
                                                rust-linux-perf-data-0.13.0
                                                rust-linux-perf-event-reader-0.10.2
                                                rust-linux-raw-sys-0.12.1
                                                rust-linux-raw-sys-0.4.15
                                                rust-litemap-0.8.2
                                                rust-litrs-1.0.0
                                                rust-lock-api-0.4.14
                                                rust-log-0.4.29
                                                rust-loop9-0.1.5
                                                rust-mach2-0.4.3
                                                rust-malachite-0.9.1
                                                rust-malachite-base-0.9.1
                                                rust-malachite-float-0.9.1
                                                rust-malachite-nz-0.9.1
                                                rust-malachite-q-0.9.1
                                                rust-matchers-0.2.0
                                                rust-matchit-0.8.4
                                                rust-maybe-rayon-0.1.1
                                                rust-md-5-0.11.0
                                                rust-memchr-2.8.3
                                                rust-memmap2-0.9.11
                                                rust-mimalloc-0.1.52
                                                rust-mime-0.3.17
                                                rust-minimal-lexical-0.2.1
                                                rust-miniz-oxide-0.8.9
                                                rust-miniz-oxide-0.9.1
                                                rust-mio-1.2.0
                                                rust-miow-0.5.0
                                                rust-miow-0.6.1
                                                rust-moxcms-0.8.1
                                                rust-muldiv-1.0.1
                                                rust-naga-30.0.1
                                                rust-naga-types-30.0.0
                                                rust-ndk-0.8.0
                                                rust-ndk-0.9.0
                                                rust-ndk-context-0.1.1
                                                rust-ndk-sys-0.5.0+25.2.9519653
                                                rust-ndk-sys-0.6.0+11769913
                                                rust-network-interface-2.0.5
                                                rust-new-debug-unreachable-1.0.6
                                                rust-nix-0.26.4
                                                rust-nix-0.27.1
                                                rust-nix-0.28.0
                                                rust-nix-0.31.3
                                                rust-no-std-io2-0.9.4
                                                rust-nom-7.1.3
                                                rust-nom-8.0.0
                                                rust-noop-proc-macro-0.3.0
                                                rust-ntapi-0.4.3
                                                rust-nu-ansi-term-0.50.3
                                                rust-num-bigint-0.4.6
                                                rust-num-conv-0.2.2
                                                rust-num-derive-0.4.2
                                                rust-num-enum-0.7.6
                                                rust-num-enum-derive-0.7.6
                                                rust-num-format-0.4.4
                                                rust-num-integer-0.1.46
                                                rust-num-rational-0.4.2
                                                rust-num-threads-0.1.7
                                                rust-num-traits-0.2.19
                                                rust-nutype-0.8.0
                                                rust-nutype-macros-0.8.0
                                                rust-objc2-0.6.4
                                                rust-objc2-app-kit-0.3.2
                                                rust-objc2-av-foundation-0.3.2
                                                rust-objc2-avf-audio-0.3.2
                                                rust-objc2-cloud-kit-0.3.2
                                                rust-objc2-core-audio-0.3.2
                                                rust-objc2-core-audio-types-0.3.2
                                                rust-objc2-core-data-0.3.2
                                                rust-objc2-core-foundation-0.3.2
                                                rust-objc2-core-graphics-0.3.2
                                                rust-objc2-core-image-0.3.2
                                                rust-objc2-core-media-0.3.2
                                                rust-objc2-core-text-0.3.2
                                                rust-objc2-core-video-0.3.2
                                                rust-objc2-encode-4.1.0
                                                rust-objc2-foundation-0.3.2
                                                rust-objc2-image-io-0.3.2
                                                rust-objc2-io-kit-0.3.2
                                                rust-objc2-io-surface-0.3.2
                                                rust-objc2-javascript-core-0.3.2
                                                rust-objc2-media-toolbox-0.3.2
                                                rust-objc2-metal-0.3.2
                                                rust-objc2-open-directory-0.3.2
                                                rust-objc2-quartz-core-0.3.2
                                                rust-objc2-security-0.3.2
                                                rust-objc2-system-configuration-0.3.2
                                                rust-objc2-ui-kit-0.3.2
                                                rust-objc2-web-kit-0.3.2
                                                rust-object-0.37.3
                                                rust-object-0.39.1
                                                rust-oboe-0.6.1
                                                rust-oboe-sys-0.6.1
                                                rust-ogg-0.8.0
                                                rust-oid-registry-0.8.1
                                                rust-once-cell-1.21.4
                                                rust-once-cell-polyfill-1.70.2
                                                rust-oorandom-11.1.5
                                                rust-option-ext-0.2.0
                                                rust-option-operations-0.6.1
                                                rust-orbclient-0.4.6
                                                rust-ordered-float-5.3.0
                                                rust-os-pipe-1.2.3
                                                rust-ouroboros-0.18.5
                                                rust-ouroboros-macro-0.18.5
                                                rust-owned-ttf-parser-0.25.1
                                                rust-page-size-0.6.0
                                                rust-parking-lot-0.12.5
                                                rust-parking-lot-core-0.9.12
                                                rust-paste-1.0.15
                                                rust-pastey-0.1.1
                                                rust-pastey-0.2.2
                                                rust-pathfinder-geometry-0.5.1
                                                rust-pathfinder-simd-0.5.6
                                                rust-percent-encoding-2.3.2
                                                rust-phf-0.11.3
                                                rust-phf-0.13.1
                                                rust-phf-codegen-0.11.3
                                                rust-phf-codegen-0.13.1
                                                rust-phf-generator-0.11.3
                                                rust-phf-generator-0.13.1
                                                rust-phf-shared-0.11.3
                                                rust-phf-shared-0.13.1
                                                rust-pico-args-0.5.0
                                                rust-pin-project-1.1.11
                                                rust-pin-project-internal-1.1.11
                                                rust-pin-project-lite-0.2.17
                                                rust-pkg-config-0.3.34
                                                rust-plain-0.2.3
                                                rust-plotters-0.3.7
                                                rust-plotters-backend-0.3.7
                                                rust-plotters-svg-0.3.7
                                                rust-png-0.18.1
                                                rust-polling-3.11.0
                                                rust-pollster-1.0.1
                                                rust-portable-atomic-1.13.1
                                                rust-portable-atomic-util-0.2.7
                                                rust-portable-pty-0.9.0
                                                rust-potential-utf-0.1.5
                                                rust-powerfmt-0.2.0
                                                rust-pp-rs-0.2.1
                                                rust-pprof-0.15.0
                                                rust-ppv-lite86-0.2.21
                                                rust-presser-0.3.1
                                                rust-prettyplease-0.3.0
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro2-1.0.107
                                                rust-proc-macro2-diagnostics-0.10.1
                                                rust-profiling-1.0.17
                                                rust-profiling-procmacros-1.0.18
                                                rust-proptest-1.11.0
                                                rust-prost-0.14.4
                                                rust-prost-derive-0.14.4
                                                rust-protobuf-3.7.2
                                                rust-protobuf-codegen-3.7.2
                                                rust-protobuf-parse-3.7.2
                                                rust-protobuf-support-3.7.2
                                                rust-psm-0.1.31
                                                rust-pty-process-0.5.3
                                                rust-pxfm-0.1.29
                                                rust-qoi-0.4.1
                                                rust-quick-error-1.2.3
                                                rust-quick-error-2.0.1
                                                rust-quick-xml-0.26.0
                                                rust-quick-xml-0.39.2
                                                rust-quick-xml-0.41.0
                                                rust-quote-1.0.47
                                                rust-r-efi-5.3.0
                                                rust-r-efi-6.0.0
                                                rust-rand-0.8.6
                                                rust-rand-0.9.4
                                                rust-rand-chacha-0.3.1
                                                rust-rand-chacha-0.9.0
                                                rust-rand-core-0.6.4
                                                rust-rand-core-0.9.5
                                                rust-rand-xorshift-0.4.0
                                                rust-range-alloc-0.1.5
                                                rust-rangemap-1.7.1
                                                rust-rav1e-0.8.1
                                                rust-ravif-0.13.0
                                                rust-raw-window-handle-0.6.2
                                                rust-raw-window-metal-1.1.0
                                                rust-rayon-1.12.0
                                                rust-rayon-core-1.13.0
                                                rust-read-fonts-0.37.0
                                                rust-redox-event-0.4.8
                                                rust-redox-syscall-0.5.18
                                                rust-redox-syscall-0.9.4
                                                rust-redox-users-0.5.2
                                                rust-regalloc2-0.15.1
                                                rust-regex-1.12.3
                                                rust-regex-automata-0.4.18
                                                rust-regex-syntax-0.8.10
                                                rust-region-3.0.2
                                                rust-renderdoc-sys-1.1.0
                                                rust-resvg-0.47.0
                                                rust-rgb-0.8.53
                                                rust-ring-0.17.14
                                                rust-rio-grapheme-width-0.5.29
                                                rust-rio-graphics-0.5.29
                                                rust-rio-unicode-0.5.29
                                                rust-rio-vt-0.5.29
                                                rust-rodio-0.20.1
                                                rust-roxmltree-0.20.0
                                                rust-roxmltree-0.21.1
                                                rust-rsqlite-vfs-0.1.1
                                                rust-rusqlite-0.41.1
                                                rust-rustc-demangle-0.1.28
                                                rust-rustc-hash-1.1.0
                                                rust-rustc-hash-2.1.3
                                                rust-rustc-version-0.4.1
                                                rust-rusticata-macros-4.1.0
                                                rust-rustix-0.38.44
                                                rust-rustix-1.1.6
                                                rust-rustls-0.23.49
                                                rust-rustls-pki-types-1.15.1
                                                rust-rustls-webpki-0.103.16
                                                rust-rustversion-1.0.23
                                                rust-rusty-fork-0.3.1
                                                rust-rustybuzz-0.20.1
                                                rust-ryu-1.0.23
                                                rust-safe-arch-1.0.0
                                                rust-same-file-1.0.6
                                                rust-scoped-tls-1.0.1
                                                rust-scopeguard-1.2.0
                                                rust-self-cell-1.2.2
                                                rust-semver-1.0.28
                                                rust-serde-1.0.229
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-serde-json-1.0.157
                                                rust-serde-path-to-error-0.1.20
                                                rust-serde-spanned-1.1.1
                                                rust-serde-urlencoded-0.7.1
                                                rust-serial2-0.2.36
                                                rust-sha1-0.11.0
                                                rust-sha2-0.11.0
                                                rust-sha3-0.11.0
                                                rust-sharded-slab-0.1.7
                                                rust-shared-library-0.1.9
                                                rust-shell-words-1.1.1
                                                rust-shlex-1.3.0
                                                rust-shlex-2.0.1
                                                rust-signal-hook-0.3.18
                                                rust-signal-hook-0.4.4
                                                rust-signal-hook-mio-0.2.5
                                                rust-signal-hook-registry-1.4.8
                                                rust-simd-adler32-0.3.9
                                                rust-simd-cesu8-1.1.1
                                                rust-simd-helpers-0.1.0
                                                rust-simdutf-0.7.0
                                                rust-simdutf8-0.1.5
                                                rust-simplecss-0.2.2
                                                rust-siphasher-1.0.2
                                                rust-skrifa-0.40.0
                                                rust-slab-0.4.12
                                                rust-slotmap-1.1.1
                                                rust-smallvec-1.16.6
                                                rust-smithay-client-toolkit-0.21.1
                                                rust-smol-str-0.3.6
                                                rust-socket2-0.6.5
                                                rust-spin-0.10.1
                                                rust-spirv-0.4.0+sdk-1.4.341.0
                                                rust-sqlite-wasm-rs-0.5.5
                                                rust-stable-deref-trait-1.2.1
                                                rust-stacker-0.1.25
                                                rust-static-assertions-1.1.0
                                                rust-str-stack-0.1.1
                                                rust-streaming-iterator-0.1.9
                                                rust-strict-num-0.1.1
                                                rust-strsim-0.11.1
                                                rust-strum-0.28.0
                                                rust-strum-macros-0.28.0
                                                rust-subtle-2.6.1
                                                rust-svgtypes-0.16.1
                                                rust-swash-0.2.10
                                                rust-symbolic-common-12.18.3
                                                rust-symbolic-demangle-12.18.3
                                                rust-symlink-0.1.0
                                                rust-symphonia-0.5.5
                                                rust-symphonia-bundle-mp3-0.5.5
                                                rust-symphonia-core-0.5.5
                                                rust-symphonia-metadata-0.5.5
                                                rust-syn-2.0.119
                                                rust-syn-3.0.9
                                                rust-sync-wrapper-1.0.2
                                                rust-synstructure-0.13.2
                                                rust-sys-locale-0.3.2
                                                rust-sysinfo-0.39.6
                                                rust-system-deps-7.0.8
                                                rust-tar-0.4.46
                                                rust-target-lexicon-0.12.16
                                                rust-target-lexicon-0.13.5
                                                rust-target-tuple-1.0.2
                                                rust-teletypewriter-0.5.29
                                                rust-tempfile-3.27.0
                                                rust-termcolor-1.4.1
                                                rust-thiserror-1.0.69
                                                rust-thiserror-2.0.20
                                                rust-thiserror-impl-1.0.69
                                                rust-thiserror-impl-2.0.20
                                                rust-thread-local-1.1.9
                                                rust-tiff-0.11.3
                                                rust-tikv-jemalloc-sys-0.7.1+5.3.1-0-g81034ce1f1373e37dc865038e1bc8eeecf559ce8
                                                rust-tikv-jemallocator-0.7.0
                                                rust-time-0.3.55
                                                rust-time-core-0.1.9
                                                rust-time-macros-0.2.32
                                                rust-tiny-skia-0.12.0
                                                rust-tiny-skia-path-0.12.0
                                                rust-tinystr-0.8.3
                                                rust-tinytemplate-1.2.1
                                                rust-tinyvec-1.11.0
                                                rust-tinyvec-macros-0.1.1
                                                rust-tl-0.7.8
                                                rust-tokio-1.54.1
                                                rust-tokio-macros-2.7.0
                                                rust-tokio-stream-0.1.19
                                                rust-toml-1.1.2+spec-1.1.0
                                                rust-toml-datetime-1.1.1+spec-1.1.0
                                                rust-toml-edit-0.25.11+spec-1.1.0
                                                rust-toml-parser-1.1.2+spec-1.1.0
                                                rust-toml-writer-1.1.1+spec-1.1.0
                                                rust-tower-0.5.3
                                                rust-tower-layer-0.3.3
                                                rust-tower-service-0.3.3
                                                rust-tracing-0.1.44
                                                rust-tracing-appender-0.2.5
                                                rust-tracing-attributes-0.1.31
                                                rust-tracing-core-0.1.36
                                                rust-tracing-log-0.2.0
                                                rust-tracing-subscriber-0.3.23
                                                rust-tracing-test-0.2.6
                                                rust-tracing-test-macro-0.2.6
                                                rust-tree-sitter-0.27.0
                                                rust-tree-sitter-json-0.24.8
                                                rust-tree-sitter-language-0.1.8
                                                rust-trybuild-1.0.121
                                                rust-ttf-parser-0.25.1
                                                rust-typed-index-collections-3.5.0
                                                rust-typed-path-0.13.0
                                                rust-typenum-1.20.0
                                                rust-ucd-trie-0.1.7
                                                rust-unarray-0.1.4
                                                rust-unicode-bidi-0.3.18
                                                rust-unicode-bidi-mirroring-0.4.0
                                                rust-unicode-canonical-combining-class-1.0.0
                                                rust-unicode-ccc-0.4.0
                                                rust-unicode-general-category-1.1.0
                                                rust-unicode-ident-1.0.24
                                                rust-unicode-joining-type-1.0.0
                                                rust-unicode-linebreak-0.1.5
                                                rust-unicode-names2-4.0.0
                                                rust-unicode-names2-generator-4.0.0
                                                rust-unicode-properties-0.1.4
                                                rust-unicode-script-0.5.8
                                                rust-unicode-segmentation-1.13.2
                                                rust-unicode-vo-0.1.0
                                                rust-unicode-width-0.2.2
                                                rust-unicode-xid-0.2.6
                                                rust-untrusted-0.9.0
                                                rust-unty-0.0.4
                                                rust-ureq-3.4.0
                                                rust-ureq-proto-0.6.1
                                                rust-url-2.5.9
                                                rust-urlencoding-2.1.3
                                                rust-usvg-0.47.0
                                                rust-utf8-iter-1.0.4
                                                rust-utf8-zero-0.8.1
                                                rust-utf8parse-0.2.2
                                                rust-uuid-1.23.5
                                                rust-v-frame-0.3.9
                                                rust-valuable-0.1.1
                                                rust-vcpkg-0.2.15
                                                rust-vergen-10.0.3
                                                rust-vergen-gitcl-10.0.3
                                                rust-vergen-lib-10.0.3
                                                rust-version-check-0.9.5
                                                rust-version-compare-0.2.1
                                                rust-visibility-0.1.1
                                                rust-vt100-0.16.2
                                                rust-vte-0.15.0
                                                rust-wait-timeout-0.2.1
                                                rust-walkdir-2.5.0
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasi-0.14.7+wasi-0.2.4
                                                rust-wasip2-1.0.3+wasi-0.2.9
                                                rust-wasite-1.0.2
                                                rust-wasm-bindgen-0.2.128
                                                rust-wasm-bindgen-futures-0.4.78
                                                rust-wasm-bindgen-macro-0.2.128
                                                rust-wasm-bindgen-macro-support-0.2.128
                                                rust-wasm-bindgen-shared-0.2.128
                                                rust-wasmtime-internal-core-47.0.3
                                                rust-wasmtime-internal-jit-icache-coherence-47.0.3
                                                rust-wayland-backend-0.3.17
                                                rust-wayland-client-0.31.15
                                                rust-wayland-csd-frame-0.3.0
                                                rust-wayland-cursor-0.31.14
                                                rust-wayland-protocols-0.32.13
                                                rust-wayland-protocols-experimental-20251230.0.3
                                                rust-wayland-protocols-misc-0.3.12
                                                rust-wayland-protocols-plasma-0.3.12
                                                rust-wayland-protocols-wlr-0.3.12
                                                rust-wayland-scanner-0.31.10
                                                rust-wayland-sys-0.31.11
                                                rust-web-sys-0.3.105
                                                rust-web-time-1.1.0
                                                rust-webpki-roots-1.0.11
                                                rust-webview2-com-0.39.1
                                                rust-webview2-com-macros-0.8.1
                                                rust-webview2-com-sys-0.39.1
                                                rust-weezl-0.1.12
                                                rust-wgpu-30.0.1
                                                rust-wgpu-core-30.0.0
                                                rust-wgpu-core-deps-apple-30.0.0
                                                rust-wgpu-core-deps-emscripten-30.0.0
                                                rust-wgpu-core-deps-windows-linux-android-30.0.0
                                                rust-wgpu-naga-bridge-30.0.0
                                                rust-wgpu-types-30.0.0
                                                rust-which-4.4.2
                                                rust-whoami-2.1.3
                                                rust-wide-1.4.0
                                                rust-winapi-0.3.9
                                                rust-winapi-i686-pc-windows-gnu-0.4.0
                                                rust-winapi-util-0.1.11
                                                rust-winapi-x86-64-pc-windows-gnu-0.4.0
                                                rust-windows-0.54.0
                                                rust-windows-0.62.2
                                                rust-windows-aarch64-gnullvm-0.42.2
                                                rust-windows-aarch64-gnullvm-0.48.5
                                                rust-windows-aarch64-gnullvm-0.52.6
                                                rust-windows-aarch64-msvc-0.42.2
                                                rust-windows-aarch64-msvc-0.48.5
                                                rust-windows-aarch64-msvc-0.52.6
                                                rust-windows-collections-0.3.2
                                                rust-windows-core-0.54.0
                                                rust-windows-core-0.62.2
                                                rust-windows-future-0.3.2
                                                rust-windows-i686-gnu-0.42.2
                                                rust-windows-i686-gnu-0.48.5
                                                rust-windows-i686-gnu-0.52.6
                                                rust-windows-i686-gnullvm-0.52.6
                                                rust-windows-i686-msvc-0.42.2
                                                rust-windows-i686-msvc-0.48.5
                                                rust-windows-i686-msvc-0.52.6
                                                rust-windows-implement-0.60.2
                                                rust-windows-interface-0.59.3
                                                rust-windows-link-0.2.1
                                                rust-windows-numerics-0.3.1
                                                rust-windows-result-0.1.2
                                                rust-windows-result-0.4.1
                                                rust-windows-strings-0.5.1
                                                rust-windows-sys-0.42.0
                                                rust-windows-sys-0.45.0
                                                rust-windows-sys-0.48.0
                                                rust-windows-sys-0.52.0
                                                rust-windows-sys-0.59.0
                                                rust-windows-sys-0.61.2
                                                rust-windows-targets-0.42.2
                                                rust-windows-targets-0.48.5
                                                rust-windows-targets-0.52.6
                                                rust-windows-threading-0.2.1
                                                rust-windows-version-0.1.7
                                                rust-windows-x86-64-gnu-0.42.2
                                                rust-windows-x86-64-gnu-0.48.5
                                                rust-windows-x86-64-gnu-0.52.6
                                                rust-windows-x86-64-gnullvm-0.42.2
                                                rust-windows-x86-64-gnullvm-0.48.5
                                                rust-windows-x86-64-gnullvm-0.52.6
                                                rust-windows-x86-64-msvc-0.42.2
                                                rust-windows-x86-64-msvc-0.48.5
                                                rust-windows-x86-64-msvc-0.52.6
                                                rust-winnow-1.0.2
                                                rust-winreg-0.10.1
                                                rust-winreg-0.56.0
                                                rust-wio-0.2.2
                                                rust-wit-bindgen-0.57.1
                                                rust-writeable-0.6.3
                                                rust-x11-dl-2.21.0
                                                rust-x11rb-0.13.2
                                                rust-x11rb-0.14.0
                                                rust-x11rb-protocol-0.13.2
                                                rust-x11rb-protocol-0.14.0
                                                rust-x509-parser-0.18.1
                                                rust-xattr-1.6.1
                                                rust-xcursor-0.3.10
                                                rust-xkbcommon-dl-0.4.2
                                                rust-xkeysym-0.2.1
                                                rust-xml-rs-0.8.28
                                                rust-xmlwriter-0.1.0
                                                rust-y4m-0.8.0
                                                rust-yansi-1.0.1
                                                rust-yazi-0.2.1
                                                rust-yeslogic-fontconfig-sys-6.0.1
                                                rust-yoke-0.8.3
                                                rust-yoke-derive-0.8.2
                                                rust-zeno-0.3.3
                                                rust-zerocopy-0.8.48
                                                rust-zerocopy-derive-0.8.48
                                                rust-zerofrom-0.1.8
                                                rust-zerofrom-derive-0.1.7
                                                rust-zeroize-1.8.2
                                                rust-zerotrie-0.2.4
                                                rust-zerovec-0.11.6
                                                rust-zerovec-derive-0.11.3
                                                rust-zip-9.1.0
                                                rust-zlib-rs-0.6.7
                                                rust-zmij-1.0.21
                                                rust-zopfli-0.8.3
                                                rust-zune-inflate-0.2.54))

                     (nosd-blur =>
                                               (list rust-adler2-2.0.1
                                                rust-autocfg-1.5.1
                                                rust-bitflags-2.13.2
                                                rust-bytemuck-1.25.2
                                                rust-byteorder-lite-0.1.0
                                                rust-cfg-if-1.0.5
                                                rust-crc32fast-1.5.2
                                                rust-fdeflate-0.3.7
                                                rust-flate2-1.1.10
                                                rust-image-0.25.8
                                                rust-image-webp-0.2.4
                                                rust-miniz-oxide-0.8.9
                                                rust-miniz-oxide-0.9.1
                                                rust-moxcms-0.7.11
                                                rust-num-traits-0.2.19
                                                rust-png-0.18.1
                                                rust-pxfm-0.1.30
                                                rust-quick-error-2.0.1
                                                rust-simd-adler32-0.3.10
                                                rust-zlib-rs-0.6.8
                                                rust-zune-core-0.4.12
                                                rust-zune-jpeg-0.4.21))

                     (nosd-helpers =>
                                               (list rust-adler2-2.0.1
                                                rust-android-system-properties-0.1.6
                                                rust-anyhow-1.0.104
                                                rust-async-broadcast-0.7.2
                                                rust-async-channel-2.5.0
                                                rust-async-executor-1.14.0
                                                rust-async-io-2.6.0
                                                rust-async-lock-3.4.2
                                                rust-async-process-2.5.0
                                                rust-async-recursion-1.2.0
                                                rust-async-signal-0.2.14
                                                rust-async-task-4.7.1
                                                rust-async-trait-0.1.92
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.1
                                                rust-base64-0.23.1
                                                rust-bitflags-1.3.2
                                                rust-bitflags-2.13.2
                                                rust-blocking-1.7.0
                                                rust-bumpalo-3.20.3
                                                rust-bytes-1.12.1
                                                rust-cc-1.6.0
                                                rust-cfg-aliases-0.1.1
                                                rust-cfg-if-1.0.5
                                                rust-chrono-0.4.45
                                                rust-chrono-tz-0.10.4
                                                rust-concurrent-queue-2.5.0
                                                rust-core-foundation-sys-0.8.7
                                                rust-crc32fast-1.5.2
                                                rust-crossbeam-utils-0.8.23
                                                rust-downcast-rs-1.2.1
                                                rust-endi-1.1.1
                                                rust-enumflags2-0.7.12
                                                rust-enumflags2-derive-0.7.12
                                                rust-equivalent-1.0.2
                                                rust-errno-0.3.14
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-fastrand-2.5.0
                                                rust-filedescriptor-0.8.3
                                                rust-find-msvc-tools-0.1.14
                                                rust-flate2-1.1.10
                                                rust-futures-core-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-lite-2.6.1
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.4.3
                                                rust-hashbrown-0.17.1
                                                rust-hermit-abi-0.5.3
                                                rust-hex-0.4.3
                                                rust-http-1.5.0
                                                rust-httparse-1.10.1
                                                rust-iana-time-zone-0.1.65
                                                rust-iana-time-zone-haiku-0.1.2
                                                rust-indexmap-2.14.2
                                                rust-itoa-1.0.18
                                                rust-js-sys-0.3.106
                                                rust-lazy-static-1.5.1
                                                rust-libc-0.2.190
                                                rust-linux-raw-sys-0.12.1
                                                rust-log-0.4.34
                                                rust-memchr-2.8.3
                                                rust-memoffset-0.9.1
                                                rust-miniz-oxide-0.9.1
                                                rust-nix-0.28.0
                                                rust-num-traits-0.2.19
                                                rust-once-cell-1.21.4
                                                rust-ordered-stream-0.2.0
                                                rust-parking-2.2.1
                                                rust-percent-encoding-2.3.2
                                                rust-phf-0.12.1
                                                rust-phf-shared-0.12.1
                                                rust-pin-project-lite-0.2.17
                                                rust-piper-0.2.5
                                                rust-pkg-config-0.3.34
                                                rust-polling-3.11.0
                                                rust-portable-pty-0.9.0
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro2-1.0.107
                                                rust-quick-xml-0.41.0
                                                rust-quote-1.0.47
                                                rust-r-efi-6.0.0
                                                rust-ring-0.17.14
                                                rust-rustix-1.1.5
                                                rust-rustls-0.23.45
                                                rust-rustls-pki-types-1.15.1
                                                rust-rustls-webpki-0.103.15
                                                rust-rustversion-1.0.23
                                                rust-serde-1.0.229
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-serde-json-1.0.151
                                                rust-serde-repr-0.1.21
                                                rust-serial2-0.2.38
                                                rust-shared-library-0.1.9
                                                rust-shell-words-1.1.1
                                                rust-shlex-2.0.1
                                                rust-signal-hook-registry-1.4.8
                                                rust-simd-adler32-0.3.10
                                                rust-siphasher-1.0.4
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.2
                                                rust-subtle-2.6.1
                                                rust-syn-2.0.119
                                                rust-syn-3.0.6
                                                rust-tempfile-3.27.0
                                                rust-thiserror-1.0.69
                                                rust-thiserror-impl-1.0.69
                                                rust-tokio-1.53.2
                                                rust-tokio-macros-2.7.2
                                                rust-toml-datetime-1.1.1+spec-1.1.0
                                                rust-toml-edit-0.25.15+spec-1.1.0
                                                rust-toml-parser-1.1.3+spec-1.1.0
                                                rust-tracing-0.1.44
                                                rust-tracing-attributes-0.1.31
                                                rust-tracing-core-0.1.36
                                                rust-uds-windows-1.2.1
                                                rust-unicode-ident-1.0.26
                                                rust-untrusted-0.9.0
                                                rust-ureq-3.4.2
                                                rust-ureq-proto-0.6.4
                                                rust-utf8-zero-0.8.1
                                                rust-uuid-1.27.0
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasm-bindgen-0.2.129
                                                rust-wasm-bindgen-macro-0.2.129
                                                rust-wasm-bindgen-macro-support-0.2.129
                                                rust-wasm-bindgen-shared-0.2.129
                                                rust-wayland-backend-0.3.17
                                                rust-wayland-client-0.31.15
                                                rust-wayland-protocols-0.32.13
                                                rust-wayland-protocols-wlr-0.3.9
                                                rust-wayland-scanner-0.31.11
                                                rust-wayland-sys-0.31.11
                                                rust-webpki-roots-1.0.9
                                                rust-winapi-0.3.9
                                                rust-winapi-i686-pc-windows-gnu-0.4.0
                                                rust-winapi-x86-64-pc-windows-gnu-0.4.0
                                                rust-windows-aarch64-gnullvm-0.52.6
                                                rust-windows-aarch64-msvc-0.52.6
                                                rust-windows-core-0.62.2
                                                rust-windows-i686-gnu-0.52.6
                                                rust-windows-i686-gnullvm-0.52.6
                                                rust-windows-i686-msvc-0.52.6
                                                rust-windows-implement-0.60.2
                                                rust-windows-interface-0.59.3
                                                rust-windows-link-0.2.1
                                                rust-windows-result-0.4.1
                                                rust-windows-strings-0.5.1
                                                rust-windows-sys-0.52.0
                                                rust-windows-sys-0.61.2
                                                rust-windows-targets-0.52.6
                                                rust-windows-x86-64-gnu-0.52.6
                                                rust-windows-x86-64-gnullvm-0.52.6
                                                rust-windows-x86-64-msvc-0.52.6
                                                rust-winnow-1.0.4
                                                rust-winreg-0.10.1
                                                rust-zbus-5.19.0
                                                rust-zbus-macros-5.19.0
                                                rust-zbus-names-4.3.4
                                                rust-zcheapstr-1.1.0
                                                rust-zeroize-1.9.0
                                                rust-zlib-rs-0.6.8
                                                rust-zmij-1.0.23
                                                rust-zvariant-5.15.0
                                                rust-zvariant-derive-5.15.0
                                                rust-zvariant-utils-4.2.0))

                     (nosd-theme =>
                                               (list rust-adler2-2.0.1
                                                rust-cfg-if-1.0.5
                                                rust-crc32fast-1.5.2
                                                rust-equivalent-1.0.2
                                                rust-flate2-1.1.2
                                                rust-hashbrown-0.17.1
                                                rust-indexmap-2.14.2
                                                rust-itoa-1.0.18
                                                rust-memchr-2.8.3
                                                rust-miniz-oxide-0.8.9
                                                rust-proc-macro2-1.0.107
                                                rust-quote-1.0.47
                                                rust-serde-1.0.229
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-serde-json-1.0.151
                                                rust-serde-spanned-1.1.1
                                                rust-syn-3.0.6
                                                rust-toml-1.1.6+spec-1.1.0
                                                rust-toml-datetime-1.1.1+spec-1.1.0
                                                rust-toml-parser-1.1.3+spec-1.1.0
                                                rust-toml-writer-1.1.2+spec-1.1.0
                                                rust-unicode-ident-1.0.26
                                                rust-winnow-1.0.4
                                                rust-zmij-1.0.23))

                     (layerfs =>
                                               (list rust-aead-0.5.2
                                                rust-aes-0.8.4
                                                rust-aes-gcm-0.10.3
                                                rust-aho-corasick-1.1.5
                                                rust-arrayref-0.3.9
                                                rust-arrayvec-0.7.8
                                                rust-async-trait-0.1.92
                                                rust-autocfg-1.5.1
                                                rust-base64-0.22.1
                                                rust-bindgen-0.72.1
                                                rust-bitflags-2.13.1
                                                rust-blake2-0.10.6
                                                rust-blake3-1.8.5
                                                rust-block-buffer-0.10.4
                                                rust-block-buffer-0.12.1
                                                rust-bumpalo-3.20.3
                                                rust-byteorder-1.5.0
                                                rust-bytes-1.12.1
                                                rust-cc-1.4.5
                                                rust-cexpr-0.6.0
                                                rust-cfg-aliases-0.2.2
                                                rust-cfg-if-1.0.4
                                                rust-chacha20-0.10.2
                                                rust-chacha20-0.9.1
                                                rust-chacha20poly1305-0.10.1
                                                rust-cipher-0.4.4
                                                rust-clang-sys-1.9.1
                                                rust-cmov-0.5.4
                                                rust-const-oid-0.10.2
                                                rust-constant-time-eq-0.4.2
                                                rust-convert-case-0.6.0
                                                rust-core-foundation-0.10.1
                                                rust-core-foundation-sys-0.8.7
                                                rust-cpufeatures-0.2.17
                                                rust-cpufeatures-0.3.1
                                                rust-crypto-common-0.1.7
                                                rust-crypto-common-0.2.2
                                                rust-ctor-0.2.9
                                                rust-ctr-0.9.2
                                                rust-ctutils-0.4.2
                                                rust-curve25519-dalek-4.1.3
                                                rust-curve25519-dalek-derive-0.1.1
                                                rust-digest-0.10.7
                                                rust-digest-0.11.3
                                                rust-either-1.18.0
                                                rust-equivalent-1.0.2
                                                rust-errno-0.3.14
                                                rust-fallible-iterator-0.2.0
                                                rust-fallible-iterator-0.3.0
                                                rust-fallible-streaming-iterator-0.1.9
                                                rust-fastrand-2.5.0
                                                rust-fiat-crypto-0.2.9
                                                rust-find-msvc-tools-0.1.12
                                                rust-foldhash-0.2.0
                                                rust-foreign-types-0.3.2
                                                rust-foreign-types-shared-0.1.1
                                                rust-fuser-0.18.0.7393bca
                                                rust-futures-channel-0.3.34
                                                rust-futures-core-0.3.34
                                                rust-futures-sink-0.3.34
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-generic-array-0.14.7
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.4.3
                                                rust-ghash-0.5.1
                                                rust-glob-0.3.4
                                                rust-hashbrown-0.16.1
                                                rust-hashbrown-0.17.1
                                                rust-hashlink-0.12.2
                                                rust-hmac-0.13.0
                                                rust-hybrid-array-0.4.15
                                                rust-indexmap-2.14.2
                                                rust-inout-0.1.4
                                                rust-itertools-0.13.0
                                                rust-jobserver-0.1.35
                                                rust-js-sys-0.3.106
                                                rust-libc-0.2.189
                                                rust-libloading-0.8.9
                                                rust-libproc-0.14.11
                                                rust-libredox-0.1.25
                                                rust-libsqlite3-sys-0.38.2
                                                rust-linux-raw-sys-0.12.1
                                                rust-lock-api-0.4.14
                                                rust-log-0.4.34
                                                rust-md-5-0.11.0
                                                rust-memchr-2.8.3
                                                rust-memoffset-0.9.1
                                                rust-minimal-lexical-0.2.1
                                                rust-mio-1.2.4
                                                rust-napi-2.16.17
                                                rust-napi-build-2.1.6
                                                rust-napi-derive-2.16.13
                                                rust-napi-derive-backend-1.0.75
                                                rust-napi-sys-2.4.0
                                                rust-native-tls-0.2.18
                                                rust-nix-0.31.3
                                                rust-nom-7.1.3
                                                rust-num-enum-0.7.6
                                                rust-num-enum-derive-0.7.6
                                                rust-objc2-core-foundation-0.3.2
                                                rust-objc2-system-configuration-0.3.2
                                                rust-once-cell-1.21.4
                                                rust-opaque-debug-0.3.1
                                                rust-openssl-0.10.81
                                                rust-openssl-macros-0.1.1
                                                rust-openssl-probe-0.2.2
                                                rust-openssl-sys-0.9.117
                                                rust-page-size-0.6.0
                                                rust-parking-lot-0.12.5
                                                rust-parking-lot-core-0.9.12
                                                rust-percent-encoding-2.3.2
                                                rust-phf-0.13.1
                                                rust-phf-shared-0.13.1
                                                rust-pin-project-lite-0.2.17
                                                rust-pkg-config-0.3.34
                                                rust-poly1305-0.8.0
                                                rust-polyval-0.6.2
                                                rust-postgres-0.19.14
                                                rust-postgres-native-tls-0.5.3
                                                rust-postgres-protocol-0.6.12
                                                rust-postgres-types-0.2.14
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro2-1.0.107
                                                rust-quote-1.0.47
                                                rust-r-efi-6.0.0
                                                rust-rand-0.10.3
                                                rust-rand-core-0.10.1
                                                rust-rand-core-0.6.4
                                                rust-redox-syscall-0.5.18
                                                rust-ref-cast-1.0.27
                                                rust-ref-cast-impl-1.0.27
                                                rust-regex-1.13.1
                                                rust-regex-automata-0.4.18
                                                rust-regex-syntax-0.8.11
                                                rust-rsqlite-vfs-0.1.1
                                                rust-rusqlite-0.40.2
                                                rust-rustc-hash-2.1.3
                                                rust-rustc-version-0.4.1
                                                rust-rustix-1.1.5
                                                rust-rustversion-1.0.23
                                                rust-schannel-0.1.30
                                                rust-scopeguard-1.2.0
                                                rust-security-framework-3.7.0
                                                rust-security-framework-sys-2.17.0
                                                rust-semver-1.0.28
                                                rust-serde-1.0.229
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-sha2-0.10.9
                                                rust-sha2-0.11.0
                                                rust-shlex-1.3.0
                                                rust-shlex-2.0.1
                                                rust-siphasher-1.0.4
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.0
                                                rust-snow-0.9.6
                                                rust-socket2-0.6.5
                                                rust-sqlite-wasm-rs-0.5.5
                                                rust-stringprep-0.1.5
                                                rust-subtle-2.6.1
                                                rust-syn-2.0.119
                                                rust-syn-3.0.5
                                                rust-tempfile-3.27.0
                                                rust-thiserror-2.0.20
                                                rust-thiserror-impl-2.0.20
                                                rust-tinyvec-1.13.3
                                                rust-tokio-1.54.1
                                                rust-tokio-native-tls-0.3.1
                                                rust-tokio-postgres-0.7.18
                                                rust-tokio-util-0.7.20
                                                rust-toml-datetime-1.1.1+spec-1.1.0
                                                rust-toml-edit-0.25.15+spec-1.1.0
                                                rust-toml-parser-1.1.3+spec-1.1.0
                                                rust-typenum-1.20.1
                                                rust-unicode-bidi-0.3.18
                                                rust-unicode-ident-1.0.24
                                                rust-unicode-normalization-0.1.25
                                                rust-unicode-properties-0.1.4
                                                rust-unicode-segmentation-1.13.3
                                                rust-universal-hash-0.5.1
                                                rust-vcpkg-0.2.15
                                                rust-version-check-0.9.5
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasi-0.14.7+wasi-0.2.4
                                                rust-wasip2-1.0.4+wasi-0.2.12
                                                rust-wasite-1.0.2
                                                rust-wasm-bindgen-0.2.129
                                                rust-wasm-bindgen-macro-0.2.129
                                                rust-wasm-bindgen-macro-support-0.2.129
                                                rust-wasm-bindgen-shared-0.2.129
                                                rust-web-sys-0.3.106
                                                rust-whoami-2.1.3
                                                rust-winapi-0.3.9
                                                rust-winapi-i686-pc-windows-gnu-0.4.0
                                                rust-winapi-x86-64-pc-windows-gnu-0.4.0
                                                rust-windows-link-0.2.1
                                                rust-windows-sys-0.61.2
                                                rust-winnow-1.0.4
                                                rust-wit-bindgen-0.57.1
                                                rust-zerocopy-0.8.57
                                                rust-zerocopy-derive-0.8.57
                                                rust-zeroize-1.9.0
                                                rust-zstd-sys-2.0.16+zstd.1.5.7))

                     (bot-glance =>
                                               (list rust-adler2-2.0.1
                                                rust-adler32furious-0.1.2
                                                rust-android-system-properties-0.1.7
                                                rust-async-channel-2.5.0
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.2
                                                rust-aws-lc-rs-1.20.0
                                                rust-aws-lc-sys-0.48.0
                                                rust-base64-0.23.1
                                                rust-bitflags-2.13.2
                                                rust-block-buffer-0.12.3
                                                rust-bumpalo-3.20.4
                                                rust-bytemuck-1.25.2
                                                rust-byteorder-lite-0.1.0
                                                rust-bytes-1.12.2
                                                rust-cairo-rs-0.22.11
                                                rust-cairo-sys-rs-0.22.9
                                                rust-cc-1.16.0
                                                rust-cfg-aliases-0.2.2
                                                rust-cfg-expr-0.20.11
                                                rust-cfg-if-1.0.5
                                                rust-chacha20-0.10.2
                                                rust-cmake-0.1.58
                                                rust-concurrent-queue-2.5.0
                                                rust-const-oid-0.10.3
                                                rust-core-foundation-0.10.1
                                                rust-core-foundation-sys-0.8.7
                                                rust-cpufeatures-0.3.2
                                                rust-crc32fast-1.5.6
                                                rust-crossbeam-utils-0.8.23
                                                rust-crypto-common-0.2.2
                                                rust-data-encoding-2.11.1
                                                rust-digest-0.11.3
                                                rust-displaydoc-0.2.7
                                                rust-downcast-rs-1.2.1
                                                rust-dunce-1.0.5
                                                rust-equivalent-1.0.3
                                                rust-errno-0.3.15
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-fdeflate-0.3.7
                                                rust-field-offset-0.3.7
                                                rust-find-msvc-tools-0.1.18
                                                rust-flate2-1.2.0
                                                rust-form-urlencoded-1.2.3
                                                rust-futures-channel-0.3.34
                                                rust-futures-core-0.3.34
                                                rust-futures-executor-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-macro-0.3.34
                                                rust-futures-sink-0.3.34
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-gdk-pixbuf-0.22.11
                                                rust-gdk-pixbuf-sys-0.22.9
                                                rust-gdk4-0.11.5
                                                rust-gdk4-sys-0.11.5
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.4.4
                                                rust-gio-0.22.11
                                                rust-gio-sys-0.22.11
                                                rust-gl-0.14.0
                                                rust-gl-generator-0.14.0
                                                rust-glib-0.22.11
                                                rust-glib-macros-0.22.11
                                                rust-glib-sys-0.22.11
                                                rust-gobject-sys-0.22.9
                                                rust-graphene-rs-0.22.8
                                                rust-graphene-sys-0.22.9
                                                rust-gsk4-0.11.5
                                                rust-gsk4-sys-0.11.5
                                                rust-gtk4-0.11.5
                                                rust-gtk4-layer-shell-0.9.0
                                                rust-gtk4-layer-shell-sys-0.7.0
                                                rust-gtk4-macros-0.11.5
                                                rust-gtk4-sys-0.11.5
                                                rust-hashbrown-0.17.2
                                                rust-heck-0.5.0
                                                rust-http-1.6.0
                                                rust-http-body-1.1.0
                                                rust-http-body-util-0.1.5
                                                rust-httparse-1.10.1
                                                rust-hybrid-array-0.4.16
                                                rust-hyper-1.13.1
                                                rust-hyper-rustls-0.27.11
                                                rust-hyper-util-0.1.22
                                                rust-icu-collections-2.4.0
                                                rust-icu-locale-core-2.4.0
                                                rust-icu-normalizer-2.4.0
                                                rust-icu-normalizer-data-2.4.0
                                                rust-icu-properties-2.4.0
                                                rust-icu-properties-data-2.4.0
                                                rust-icu-provider-2.4.0
                                                rust-idna-1.1.0
                                                rust-idna-adapter-1.2.2
                                                rust-image-0.25.10
                                                rust-image-webp-0.2.5
                                                rust-indexmap-2.15.0
                                                rust-ipnet-2.12.3
                                                rust-itoa-1.0.19
                                                rust-jni-0.22.5
                                                rust-jni-macros-0.22.5
                                                rust-jni-sys-0.4.1
                                                rust-jni-sys-macros-0.4.1
                                                rust-jobserver-0.1.36
                                                rust-js-sys-0.3.108
                                                rust-khronos-api-3.1.0
                                                rust-libc-0.2.192
                                                rust-linux-raw-sys-0.12.1
                                                rust-litemap-0.8.3
                                                rust-log-0.4.35
                                                rust-lru-slab-0.1.3
                                                rust-memchr-2.8.4
                                                rust-memoffset-0.9.1
                                                rust-miniz-oxide-0.8.9
                                                rust-miniz-oxide-0.9.1
                                                rust-mio-1.2.6
                                                rust-moxcms-0.8.2
                                                rust-num-traits-0.2.19
                                                rust-once-cell-1.21.4
                                                rust-openssl-probe-0.2.2
                                                rust-pango-0.22.9
                                                rust-pango-sys-0.22.11
                                                rust-parking-2.2.1
                                                rust-percent-encoding-2.3.2
                                                rust-pin-project-lite-0.2.19
                                                rust-pkg-config-0.3.34
                                                rust-png-0.18.1
                                                rust-potential-utf-0.1.6
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro2-1.0.107
                                                rust-pxfm-0.2.5
                                                rust-quick-error-2.0.1
                                                rust-quick-xml-0.41.0
                                                rust-quinn-0.11.12
                                                rust-quinn-proto-0.11.19
                                                rust-quinn-udp-0.5.16
                                                rust-quote-1.0.47
                                                rust-r-efi-7.2.0
                                                rust-rand-0.10.5
                                                rust-rand-core-0.10.1
                                                rust-rand-pcg-0.10.3
                                                rust-reqwest-0.13.5
                                                rust-ring-0.17.14
                                                rust-rustc-hash-2.1.5
                                                rust-rustc-version-0.4.1
                                                rust-rustix-1.1.7
                                                rust-rustls-0.23.49
                                                rust-rustls-native-certs-0.8.5
                                                rust-rustls-pki-types-1.16.0
                                                rust-rustls-platform-verifier-0.7.1
                                                rust-rustls-platform-verifier-android-0.2.0
                                                rust-rustls-webpki-0.103.17
                                                rust-rustversion-1.0.23
                                                rust-ryu-1.0.23
                                                rust-schannel-0.1.31
                                                rust-security-framework-3.7.0
                                                rust-security-framework-sys-2.17.0
                                                rust-semver-1.0.28
                                                rust-serde-1.0.230
                                                rust-serde-core-1.0.230
                                                rust-serde-derive-1.0.230
                                                rust-serde-json-1.0.157
                                                rust-serde-spanned-1.1.3
                                                rust-serde-urlencoded-0.7.1
                                                rust-sha1-0.11.0
                                                rust-sha2-0.11.3
                                                rust-shlex-2.0.1
                                                rust-simd-adler32-0.3.10
                                                rust-simd-cesu8-1.2.1
                                                rust-simdutf8-0.1.5
                                                rust-sirocco-0.4.3
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.7
                                                rust-socket2-0.6.7
                                                rust-stable-deref-trait-1.2.1
                                                rust-subtle-2.6.1
                                                rust-syn-2.0.119
                                                rust-syn-3.0.10
                                                rust-sync-wrapper-1.0.3
                                                rust-synstructure-0.14.0
                                                rust-system-deps-9.0.1
                                                rust-target-lexicon-0.13.5
                                                rust-thiserror-2.0.24
                                                rust-thiserror-impl-2.0.24
                                                rust-tinystr-0.8.5
                                                rust-tinyvec-1.13.3
                                                rust-tokio-1.55.0
                                                rust-tokio-macros-2.7.2
                                                rust-tokio-rustls-0.26.6
                                                rust-tokio-tungstenite-0.30.0
                                                rust-tokio-util-0.7.20
                                                rust-toml-1.2.3+spec-1.1.0
                                                rust-toml-datetime-1.1.3+spec-1.1.0
                                                rust-toml-edit-0.25.22+spec-1.1.0
                                                rust-toml-parser-1.1.7+spec-1.1.0
                                                rust-toml-writer-1.2.0+spec-1.1.0
                                                rust-tower-0.5.3
                                                rust-tower-http-0.6.11
                                                rust-tower-layer-0.3.3
                                                rust-tower-service-0.3.3
                                                rust-tracing-0.1.45
                                                rust-tracing-core-0.1.37
                                                rust-try-lock-0.2.5
                                                rust-tungstenite-0.30.0
                                                rust-typenum-1.20.1
                                                rust-unicode-ident-1.0.27
                                                rust-untrusted-0.9.0
                                                rust-url-2.5.9
                                                rust-utf-types-1.0.0
                                                rust-utf8-iter-1.1.0
                                                rust-version-compare-0.2.2
                                                rust-want-0.3.2
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasm-bindgen-0.2.131
                                                rust-wasm-bindgen-futures-0.4.81
                                                rust-wasm-bindgen-macro-0.2.131
                                                rust-wasm-bindgen-macro-support-0.2.131
                                                rust-wasm-bindgen-shared-0.2.131
                                                rust-wasm-streams-0.5.0
                                                rust-wayland-backend-0.3.17
                                                rust-wayland-client-0.31.15
                                                rust-wayland-protocols-0.32.13
                                                rust-wayland-protocols-wlr-0.3.12
                                                rust-wayland-scanner-0.31.11
                                                rust-wayland-sys-0.31.11
                                                rust-web-sys-0.3.108
                                                rust-web-time-1.1.0
                                                rust-webpki-root-certs-1.0.12
                                                rust-webpki-roots-0.26.11
                                                rust-webpki-roots-1.0.12
                                                rust-windows-aarch64-gnullvm-0.52.6
                                                rust-windows-aarch64-msvc-0.52.6
                                                rust-windows-i686-gnu-0.52.6
                                                rust-windows-i686-gnullvm-0.52.6
                                                rust-windows-i686-msvc-0.52.6
                                                rust-windows-link-0.100.0
                                                rust-windows-link-0.101.0
                                                rust-windows-link-0.2.1
                                                rust-windows-sys-0.52.0
                                                rust-windows-sys-0.61.2
                                                rust-windows-targets-0.52.6
                                                rust-windows-x86-64-gnu-0.52.6
                                                rust-windows-x86-64-gnullvm-0.52.6
                                                rust-windows-x86-64-msvc-0.52.6
                                                rust-winnow-1.0.5
                                                rust-writeable-0.6.4
                                                rust-xml-rs-0.8.29
                                                rust-yoke-0.8.4
                                                rust-yoke-derive-0.8.4
                                                rust-zerofrom-0.1.8
                                                rust-zerofrom-derive-0.1.8
                                                rust-zeroize-1.9.2
                                                rust-zerotrie-0.2.5
                                                rust-zerovec-0.11.9
                                                rust-zerovec-derive-0.11.7
                                                rust-zlib-rs-0.6.10
                                                rust-zmij-1.0.23
                                                rust-zune-core-0.5.6
                                                rust-zune-jpeg-0.5.19))

                     (dsh-tui =>
                                               (list rust-adler2-2.0.1
                                                rust-aho-corasick-1.1.5
                                                rust-allocator-api2-0.2.22
                                                rust-ansi-to-tui-9.0.0
                                                rust-anyhow-1.0.105
                                                rust-approx-0.5.1
                                                rust-ar-archive-writer-0.5.5
                                                rust-async-channel-2.5.0
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.2
                                                rust-aws-lc-rs-1.20.0
                                                rust-aws-lc-sys-0.48.0
                                                rust-base64-0.22.1
                                                rust-base64-0.23.1
                                                rust-bincode-1.3.3
                                                rust-bit-set-0.5.3
                                                rust-bit-vec-0.6.3
                                                rust-bitflags-1.3.2
                                                rust-bitflags-2.13.2
                                                rust-block-buffer-0.10.4
                                                rust-block-buffer-0.12.3
                                                rust-bumpalo-3.20.4
                                                rust-by-address-1.2.1
                                                rust-bytes-1.12.2
                                                rust-castaway-0.2.4
                                                rust-cc-1.16.0
                                                rust-cfg-aliases-0.2.2
                                                rust-cfg-if-1.0.5
                                                rust-chacha20-0.10.2
                                                rust-cmake-0.1.58
                                                rust-combine-4.6.9
                                                rust-compact-str-0.9.1
                                                rust-concurrent-queue-2.5.0
                                                rust-const-oid-0.10.3
                                                rust-convert-case-0.10.0
                                                rust-core-foundation-0.10.1
                                                rust-core-foundation-sys-0.8.7
                                                rust-cpufeatures-0.2.17
                                                rust-cpufeatures-0.3.2
                                                rust-crc32fast-1.5.6
                                                rust-critical-section-1.2.0
                                                rust-crossbeam-utils-0.8.23
                                                rust-crossterm-0.29.0
                                                rust-crossterm-winapi-0.9.1
                                                rust-crypto-common-0.1.7
                                                rust-crypto-common-0.2.2
                                                rust-csscolorparser-0.6.2
                                                rust-darling-0.24.1
                                                rust-darling-core-0.24.1
                                                rust-darling-macro-0.24.1
                                                rust-data-encoding-2.11.1
                                                rust-deltae-0.3.2
                                                rust-deranged-0.5.9
                                                rust-derive-more-2.1.1
                                                rust-derive-more-impl-2.1.1
                                                rust-digest-0.10.7
                                                rust-digest-0.11.3
                                                rust-displaydoc-0.2.7
                                                rust-document-features-0.2.12
                                                rust-dunce-1.0.5
                                                rust-either-1.19.0
                                                rust-equivalent-1.0.3
                                                rust-errno-0.3.15
                                                rust-euclid-0.22.14
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-fancy-regex-0.11.0
                                                rust-filedescriptor-0.8.3
                                                rust-find-msvc-tools-0.1.18
                                                rust-finl-unicode-1.5.1
                                                rust-fixedbitset-0.4.2
                                                rust-flate2-1.1.11
                                                rust-fnv-1.0.7
                                                rust-foldhash-0.2.0
                                                rust-form-urlencoded-1.2.3
                                                rust-futures-channel-0.3.34
                                                rust-futures-core-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-macro-0.3.34
                                                rust-futures-sink-0.3.34
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-generic-array-0.14.7
                                                rust-getopts-0.2.24
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.3.4
                                                rust-getrandom-0.4.4
                                                rust-hashbrown-0.17.2
                                                rust-heck-0.5.0
                                                rust-hex-0.4.3
                                                rust-http-1.6.0
                                                rust-http-body-1.1.0
                                                rust-http-body-util-0.1.5
                                                rust-httparse-1.10.1
                                                rust-hybrid-array-0.4.16
                                                rust-hyper-1.13.1
                                                rust-hyper-rustls-0.27.11
                                                rust-hyper-util-0.1.22
                                                rust-icu-collections-2.4.0
                                                rust-icu-locale-core-2.4.0
                                                rust-icu-normalizer-2.4.0
                                                rust-icu-normalizer-data-2.4.0
                                                rust-icu-properties-2.4.0
                                                rust-icu-properties-data-2.4.0
                                                rust-icu-provider-2.4.0
                                                rust-ident-case-1.0.1
                                                rust-idna-1.1.0
                                                rust-idna-adapter-1.2.2
                                                rust-indexmap-2.15.0
                                                rust-indoc-2.0.9
                                                rust-instability-0.3.14
                                                rust-ipnet-2.12.3
                                                rust-itertools-0.14.0
                                                rust-itertools-0.15.0
                                                rust-itoa-1.0.19
                                                rust-jni-0.22.4
                                                rust-jni-macros-0.22.4
                                                rust-jni-sys-0.4.1
                                                rust-jni-sys-macros-0.4.1
                                                rust-jobserver-0.1.36
                                                rust-js-sys-0.3.107
                                                rust-kasuari-0.4.14
                                                rust-lab-0.11.0
                                                rust-lazy-static-1.5.1
                                                rust-libc-0.2.192
                                                rust-libm-0.2.16
                                                rust-line-clipping-0.3.9
                                                rust-linux-raw-sys-0.12.1
                                                rust-litemap-0.8.3
                                                rust-litrs-1.1.0
                                                rust-lock-api-0.4.14
                                                rust-log-0.4.35
                                                rust-lru-0.18.5
                                                rust-lru-slab-0.1.3
                                                rust-mac-address-1.2.2
                                                rust-memchr-2.8.4
                                                rust-memmem-0.1.1
                                                rust-memoffset-0.9.1
                                                rust-minimal-lexical-0.2.1
                                                rust-miniz-oxide-0.9.1
                                                rust-mio-1.2.6
                                                rust-nix-0.29.0
                                                rust-nix-0.32.0
                                                rust-nom-7.1.3
                                                rust-nom-8.0.0
                                                rust-num-conv-0.2.2
                                                rust-num-derive-0.4.2
                                                rust-num-threads-0.1.8
                                                rust-num-traits-0.2.19
                                                rust-object-0.39.1
                                                rust-once-cell-1.21.4
                                                rust-onig-6.5.3
                                                rust-onig-sys-69.9.3
                                                rust-openssl-probe-0.2.2
                                                rust-ordered-float-4.6.0
                                                rust-palette-0.7.7
                                                rust-palette-derive-0.7.7
                                                rust-palette-math-0.7.7
                                                rust-parking-2.2.1
                                                rust-parking-lot-0.12.5
                                                rust-parking-lot-core-0.9.12
                                                rust-percent-encoding-2.3.2
                                                rust-pest-2.9.7
                                                rust-pest-derive-2.9.7
                                                rust-pest-generator-2.9.7
                                                rust-pest-meta-2.9.7
                                                rust-pest-stack-guard-1.0.1
                                                rust-phf-0.11.3
                                                rust-phf-codegen-0.11.3
                                                rust-phf-generator-0.11.3
                                                rust-phf-macros-0.11.3
                                                rust-phf-shared-0.11.3
                                                rust-pin-project-lite-0.2.19
                                                rust-pkg-config-0.3.34
                                                rust-plist-1.11.0
                                                rust-portable-atomic-1.15.0
                                                rust-potential-utf-0.1.6
                                                rust-powerfmt-0.2.1
                                                rust-proc-macro2-1.0.107
                                                rust-psm-0.1.32
                                                rust-pulldown-cmark-0.13.6
                                                rust-pulldown-cmark-escape-0.11.0
                                                rust-quick-xml-0.42.0
                                                rust-quinn-0.11.12
                                                rust-quinn-proto-0.11.19
                                                rust-quinn-udp-0.5.16
                                                rust-quote-1.0.47
                                                rust-r-efi-5.3.0
                                                rust-r-efi-7.2.0
                                                rust-rand-0.10.5
                                                rust-rand-0.8.8
                                                rust-rand-core-0.10.1
                                                rust-rand-core-0.6.4
                                                rust-rand-pcg-0.10.3
                                                rust-ratatui-0.30.2
                                                rust-ratatui-core-0.1.2
                                                rust-ratatui-crossterm-0.1.2
                                                rust-ratatui-macros-0.7.2
                                                rust-ratatui-termina-0.1.0
                                                rust-ratatui-termwiz-0.1.2
                                                rust-ratatui-widgets-0.3.2
                                                rust-redox-syscall-0.5.18
                                                rust-regex-1.13.2
                                                rust-regex-automata-0.4.19
                                                rust-regex-syntax-0.8.12
                                                rust-reqwest-0.13.5
                                                rust-ring-0.17.14
                                                rust-rustc-hash-2.1.5
                                                rust-rustc-version-0.4.1
                                                rust-rustix-1.1.7
                                                rust-rustls-0.23.49
                                                rust-rustls-native-certs-0.8.5
                                                rust-rustls-pki-types-1.16.0
                                                rust-rustls-platform-verifier-0.7.1
                                                rust-rustls-platform-verifier-android-0.2.0
                                                rust-rustls-webpki-0.103.17
                                                rust-rustversion-1.0.23
                                                rust-ryu-1.0.23
                                                rust-same-file-1.0.6
                                                rust-schannel-0.1.31
                                                rust-scopeguard-1.2.0
                                                rust-security-framework-3.7.0
                                                rust-security-framework-sys-2.17.0
                                                rust-semver-1.0.28
                                                rust-serde-1.0.230
                                                rust-serde-core-1.0.230
                                                rust-serde-derive-1.0.230
                                                rust-serde-json-1.0.157
                                                rust-serde-spanned-1.1.3
                                                rust-serde-urlencoded-0.7.1
                                                rust-sha1-0.11.0
                                                rust-sha2-0.10.9
                                                rust-sha2-0.11.3
                                                rust-shlex-2.0.1
                                                rust-signal-hook-0.3.18
                                                rust-signal-hook-mio-0.2.5
                                                rust-signal-hook-registry-1.4.9
                                                rust-simd-adler32-0.3.10
                                                rust-simd-cesu8-1.2.0
                                                rust-simdutf8-0.1.5
                                                rust-siphasher-1.0.6
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.7
                                                rust-socket2-0.6.7
                                                rust-stable-deref-trait-1.2.1
                                                rust-stacker-0.1.25
                                                rust-static-assertions-1.1.0
                                                rust-strsim-0.11.1
                                                rust-strum-0.28.0
                                                rust-strum-macros-0.28.0
                                                rust-subtle-2.6.1
                                                rust-syn-1.0.109
                                                rust-syn-2.0.119
                                                rust-syn-3.0.10
                                                rust-sync-wrapper-1.0.3
                                                rust-synstructure-0.14.0
                                                rust-syntect-5.3.0
                                                rust-termina-0.3.3
                                                rust-terminfo-0.9.0
                                                rust-termios-0.3.3
                                                rust-termwiz-0.23.3
                                                rust-thiserror-1.0.69
                                                rust-thiserror-2.0.24
                                                rust-thiserror-impl-1.0.69
                                                rust-thiserror-impl-2.0.24
                                                rust-time-0.3.55
                                                rust-time-core-0.1.9
                                                rust-time-macros-0.2.32
                                                rust-tinystr-0.8.5
                                                rust-tinyvec-1.13.3
                                                rust-tokio-1.55.0
                                                rust-tokio-macros-2.7.2
                                                rust-tokio-rustls-0.26.6
                                                rust-tokio-tungstenite-0.30.0
                                                rust-tokio-util-0.7.20
                                                rust-toml-1.2.3+spec-1.1.0
                                                rust-toml-datetime-1.1.3+spec-1.1.0
                                                rust-toml-parser-1.1.7+spec-1.1.0
                                                rust-toml-writer-1.2.0+spec-1.1.0
                                                rust-tower-0.5.3
                                                rust-tower-http-0.6.11
                                                rust-tower-layer-0.3.3
                                                rust-tower-service-0.3.3
                                                rust-tracing-0.1.45
                                                rust-tracing-attributes-0.1.32
                                                rust-tracing-core-0.1.37
                                                rust-try-lock-0.2.5
                                                rust-tui-input-0.15.6
                                                rust-tui-markdown-0.3.15
                                                rust-tungstenite-0.30.0
                                                rust-typenum-1.20.1
                                                rust-ucd-trie-0.1.8
                                                rust-unicase-2.10.0
                                                rust-unicode-ident-1.0.27
                                                rust-unicode-segmentation-1.14.0
                                                rust-unicode-truncate-2.0.1
                                                rust-unicode-width-0.2.3
                                                rust-untrusted-0.9.0
                                                rust-url-2.5.9
                                                rust-utf-types-1.0.0
                                                rust-utf8-iter-1.1.0
                                                rust-utf8parse-0.2.2
                                                rust-uuid-1.30.0
                                                rust-version-check-0.9.5
                                                rust-vtparse-0.6.2
                                                rust-walkdir-2.5.1
                                                rust-want-0.3.2
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasip2-1.0.4+wasi-0.2.12
                                                rust-wasm-bindgen-0.2.130
                                                rust-wasm-bindgen-futures-0.4.80
                                                rust-wasm-bindgen-macro-0.2.130
                                                rust-wasm-bindgen-macro-support-0.2.130
                                                rust-wasm-bindgen-shared-0.2.130
                                                rust-wasm-streams-0.5.0
                                                rust-web-sys-0.3.107
                                                rust-web-time-1.1.0
                                                rust-webpki-root-certs-1.0.12
                                                rust-webpki-roots-0.26.11
                                                rust-webpki-roots-1.0.12
                                                rust-wezterm-bidi-0.2.3
                                                rust-wezterm-blob-leases-0.1.1
                                                rust-wezterm-color-types-0.3.0
                                                rust-wezterm-dynamic-0.2.1
                                                rust-wezterm-dynamic-derive-0.1.1
                                                rust-wezterm-input-types-0.1.0
                                                rust-winapi-0.3.9
                                                rust-winapi-i686-pc-windows-gnu-0.4.0
                                                rust-winapi-util-0.1.11
                                                rust-winapi-x86-64-pc-windows-gnu-0.4.0
                                                rust-windows-aarch64-gnullvm-0.52.6
                                                rust-windows-aarch64-msvc-0.52.6
                                                rust-windows-i686-gnu-0.52.6
                                                rust-windows-i686-gnullvm-0.52.6
                                                rust-windows-i686-msvc-0.52.6
                                                rust-windows-link-0.101.0
                                                rust-windows-link-0.2.1
                                                rust-windows-sys-0.52.0
                                                rust-windows-sys-0.61.2
                                                rust-windows-targets-0.52.6
                                                rust-windows-x86-64-gnu-0.52.6
                                                rust-windows-x86-64-gnullvm-0.52.6
                                                rust-windows-x86-64-msvc-0.52.6
                                                rust-winnow-1.0.5
                                                rust-wit-bindgen-0.57.1
                                                rust-writeable-0.6.4
                                                rust-yoke-0.8.4
                                                rust-yoke-derive-0.8.4
                                                rust-zerofrom-0.1.8
                                                rust-zerofrom-derive-0.1.8
                                                rust-zeroize-1.9.2
                                                rust-zerotrie-0.2.5
                                                rust-zerovec-0.11.9
                                                rust-zerovec-derive-0.11.7
                                                rust-zlib-rs-0.6.10
                                                rust-zmij-1.0.23))

                     (dsh-glance =>
                                               (list rust-android-system-properties-0.1.7
                                                rust-async-channel-2.5.0
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.2
                                                rust-aws-lc-rs-1.20.0
                                                rust-aws-lc-sys-0.48.0
                                                rust-base64-0.23.1
                                                rust-bitflags-2.13.2
                                                rust-block-buffer-0.12.3
                                                rust-bumpalo-3.20.4
                                                rust-bytes-1.12.2
                                                rust-cairo-rs-0.22.11
                                                rust-cairo-sys-rs-0.22.9
                                                rust-cc-1.16.0
                                                rust-cfg-aliases-0.2.2
                                                rust-cfg-expr-0.20.11
                                                rust-cfg-if-1.0.5
                                                rust-chacha20-0.10.2
                                                rust-cmake-0.1.58
                                                rust-concurrent-queue-2.5.0
                                                rust-const-oid-0.10.3
                                                rust-core-foundation-0.10.1
                                                rust-core-foundation-sys-0.8.7
                                                rust-cpufeatures-0.3.2
                                                rust-crossbeam-utils-0.8.23
                                                rust-crypto-common-0.2.2
                                                rust-digest-0.11.3
                                                rust-displaydoc-0.2.7
                                                rust-dunce-1.0.5
                                                rust-equivalent-1.0.3
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-field-offset-0.3.7
                                                rust-find-msvc-tools-0.1.18
                                                rust-form-urlencoded-1.2.3
                                                rust-futures-channel-0.3.34
                                                rust-futures-core-0.3.34
                                                rust-futures-executor-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-macro-0.3.34
                                                rust-futures-sink-0.3.34
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-gdk-pixbuf-0.22.11
                                                rust-gdk-pixbuf-sys-0.22.9
                                                rust-gdk4-0.11.5
                                                rust-gdk4-sys-0.11.5
                                                rust-gdk4-wayland-sys-0.11.5
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.4.4
                                                rust-gio-0.22.11
                                                rust-gio-sys-0.22.11
                                                rust-glib-0.22.11
                                                rust-glib-macros-0.22.11
                                                rust-glib-sys-0.22.11
                                                rust-gobject-sys-0.22.9
                                                rust-graphene-rs-0.22.8
                                                rust-graphene-sys-0.22.9
                                                rust-gsk4-0.11.5
                                                rust-gsk4-sys-0.11.5
                                                rust-gtk4-0.11.5
                                                rust-gtk4-macros-0.11.5
                                                rust-gtk4-sys-0.11.5
                                                rust-hashbrown-0.17.2
                                                rust-heck-0.5.0
                                                rust-http-1.6.0
                                                rust-http-body-1.1.0
                                                rust-http-body-util-0.1.5
                                                rust-httparse-1.10.1
                                                rust-hybrid-array-0.4.16
                                                rust-hyper-1.13.1
                                                rust-hyper-rustls-0.27.11
                                                rust-hyper-util-0.1.22
                                                rust-icu-collections-2.4.0
                                                rust-icu-locale-core-2.4.0
                                                rust-icu-normalizer-2.4.0
                                                rust-icu-normalizer-data-2.4.0
                                                rust-icu-properties-2.4.0
                                                rust-icu-properties-data-2.4.0
                                                rust-icu-provider-2.4.0
                                                rust-idna-1.1.0
                                                rust-idna-adapter-1.2.2
                                                rust-indexmap-2.15.0
                                                rust-ipnet-2.12.3
                                                rust-itoa-1.0.19
                                                rust-javascriptcore6-0.6.0
                                                rust-javascriptcore6-sys-0.6.0
                                                rust-jni-0.22.5
                                                rust-jni-macros-0.22.5
                                                rust-jni-sys-0.4.1
                                                rust-jni-sys-macros-0.4.1
                                                rust-jobserver-0.1.36
                                                rust-js-sys-0.3.108
                                                rust-libc-0.2.192
                                                rust-litemap-0.8.3
                                                rust-log-0.4.35
                                                rust-lru-slab-0.1.3
                                                rust-memchr-2.8.4
                                                rust-memoffset-0.9.1
                                                rust-mio-1.2.6
                                                rust-once-cell-1.21.4
                                                rust-openssl-probe-0.2.2
                                                rust-pango-0.22.9
                                                rust-pango-sys-0.22.11
                                                rust-parking-2.2.1
                                                rust-percent-encoding-2.3.2
                                                rust-pin-project-lite-0.2.19
                                                rust-pkg-config-0.3.34
                                                rust-potential-utf-0.1.6
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro2-1.0.112
                                                rust-quinn-0.11.12
                                                rust-quinn-proto-0.11.19
                                                rust-quinn-udp-0.5.16
                                                rust-quote-1.0.47
                                                rust-r-efi-7.2.0
                                                rust-rand-0.10.5
                                                rust-rand-core-0.10.1
                                                rust-rand-pcg-0.10.3
                                                rust-reqwest-0.13.5
                                                rust-ring-0.17.14
                                                rust-rustc-hash-2.1.5
                                                rust-rustc-version-0.4.1
                                                rust-rustls-0.23.49
                                                rust-rustls-native-certs-0.8.5
                                                rust-rustls-pki-types-1.16.0
                                                rust-rustls-platform-verifier-0.7.1
                                                rust-rustls-platform-verifier-android-0.2.0
                                                rust-rustls-webpki-0.103.17
                                                rust-rustversion-1.0.23
                                                rust-ryu-1.0.23
                                                rust-schannel-0.1.31
                                                rust-security-framework-3.7.0
                                                rust-security-framework-sys-2.17.0
                                                rust-semver-1.0.28
                                                rust-serde-1.0.230
                                                rust-serde-core-1.0.230
                                                rust-serde-derive-1.0.230
                                                rust-serde-json-1.0.157
                                                rust-serde-spanned-1.1.3
                                                rust-serde-urlencoded-0.7.1
                                                rust-sha2-0.11.3
                                                rust-shlex-2.0.1
                                                rust-simd-cesu8-1.2.1
                                                rust-simdutf8-0.1.5
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.7
                                                rust-socket2-0.6.7
                                                rust-soup3-0.9.0
                                                rust-soup3-sys-0.9.0
                                                rust-stable-deref-trait-1.2.1
                                                rust-subtle-2.6.1
                                                rust-syn-2.0.119
                                                rust-syn-3.0.10
                                                rust-sync-wrapper-1.0.3
                                                rust-synstructure-0.14.0
                                                rust-system-deps-7.0.8
                                                rust-system-deps-9.0.1
                                                rust-target-lexicon-0.13.5
                                                rust-thiserror-2.0.24
                                                rust-thiserror-impl-2.0.24
                                                rust-tinystr-0.8.5
                                                rust-tinyvec-1.13.3
                                                rust-tokio-1.55.0
                                                rust-tokio-macros-2.7.2
                                                rust-tokio-rustls-0.26.6
                                                rust-tokio-util-0.7.20
                                                rust-toml-1.2.3+spec-1.1.0
                                                rust-toml-datetime-1.1.3+spec-1.1.0
                                                rust-toml-edit-0.25.22+spec-1.1.0
                                                rust-toml-parser-1.1.7+spec-1.1.0
                                                rust-toml-writer-1.2.0+spec-1.1.0
                                                rust-tower-0.5.3
                                                rust-tower-http-0.6.11
                                                rust-tower-layer-0.3.3
                                                rust-tower-service-0.3.3
                                                rust-tracing-0.1.45
                                                rust-tracing-core-0.1.37
                                                rust-try-lock-0.2.5
                                                rust-typenum-1.20.1
                                                rust-unicode-ident-1.0.27
                                                rust-untrusted-0.9.0
                                                rust-url-2.5.9
                                                rust-utf-types-1.0.0
                                                rust-utf8-iter-1.1.0
                                                rust-version-compare-0.2.2
                                                rust-want-0.3.2
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasm-bindgen-0.2.131
                                                rust-wasm-bindgen-futures-0.4.81
                                                rust-wasm-bindgen-macro-0.2.131
                                                rust-wasm-bindgen-macro-support-0.2.131
                                                rust-wasm-bindgen-shared-0.2.131
                                                rust-wasm-streams-0.5.0
                                                rust-web-sys-0.3.108
                                                rust-web-time-1.1.0
                                                rust-webkit6-0.6.1
                                                rust-webkit6-sys-0.6.0
                                                rust-webpki-root-certs-1.0.12
                                                rust-windows-aarch64-gnullvm-0.52.6
                                                rust-windows-aarch64-msvc-0.52.6
                                                rust-windows-i686-gnu-0.52.6
                                                rust-windows-i686-gnullvm-0.52.6
                                                rust-windows-i686-msvc-0.52.6
                                                rust-windows-link-0.100.0
                                                rust-windows-link-0.101.0
                                                rust-windows-link-0.2.1
                                                rust-windows-sys-0.52.0
                                                rust-windows-sys-0.61.2
                                                rust-windows-targets-0.52.6
                                                rust-windows-x86-64-gnu-0.52.6
                                                rust-windows-x86-64-gnullvm-0.52.6
                                                rust-windows-x86-64-msvc-0.52.6
                                                rust-winnow-1.0.5
                                                rust-writeable-0.6.4
                                                rust-yoke-0.8.4
                                                rust-yoke-derive-0.8.4
                                                rust-zerofrom-0.1.8
                                                rust-zerofrom-derive-0.1.8
                                                rust-zeroize-1.9.2
                                                rust-zerotrie-0.2.5
                                                rust-zerovec-0.11.9
                                                rust-zerovec-derive-0.11.7
                                                rust-zmij-1.0.23))

                     (nosd-daemon =>
                                               (list rust-adler2-2.0.1
                                                rust-android-system-properties-0.1.6
                                                rust-async-broadcast-0.7.2
                                                rust-async-channel-2.5.0
                                                rust-async-executor-1.14.0
                                                rust-async-io-2.6.0
                                                rust-async-lock-3.4.2
                                                rust-async-process-2.5.0
                                                rust-async-recursion-1.2.0
                                                rust-async-signal-0.2.14
                                                rust-async-task-4.7.1
                                                rust-async-trait-0.1.92
                                                rust-atomic-waker-1.1.2
                                                rust-autocfg-1.5.1
                                                rust-base64-0.23.1
                                                rust-bitflags-2.13.2
                                                rust-blocking-1.7.0
                                                rust-bumpalo-3.20.3
                                                rust-bytemuck-1.25.2
                                                rust-byteorder-lite-0.1.0
                                                rust-bytes-1.12.1
                                                rust-cc-1.16.0
                                                rust-cfg-if-1.0.5
                                                rust-chrono-0.4.45
                                                rust-chrono-tz-0.10.4
                                                rust-concurrent-queue-2.5.0
                                                rust-core-foundation-sys-0.8.7
                                                rust-crc32fast-1.5.2
                                                rust-crossbeam-utils-0.8.23
                                                rust-downcast-rs-1.2.1
                                                rust-endi-1.1.1
                                                rust-enumflags2-0.7.12
                                                rust-enumflags2-derive-0.7.12
                                                rust-equivalent-1.0.2
                                                rust-errno-0.3.14
                                                rust-event-listener-5.4.2
                                                rust-event-listener-strategy-0.5.4
                                                rust-fastrand-2.5.0
                                                rust-fdeflate-0.3.7
                                                rust-find-msvc-tools-0.1.18
                                                rust-flate2-1.1.10
                                                rust-futures-core-0.3.34
                                                rust-futures-io-0.3.34
                                                rust-futures-lite-2.6.1
                                                rust-futures-task-0.3.34
                                                rust-futures-util-0.3.34
                                                rust-getrandom-0.2.17
                                                rust-getrandom-0.4.3
                                                rust-hashbrown-0.17.1
                                                rust-hermit-abi-0.5.3
                                                rust-hex-0.4.3
                                                rust-http-1.5.0
                                                rust-httparse-1.10.1
                                                rust-iana-time-zone-0.1.65
                                                rust-iana-time-zone-haiku-0.1.2
                                                rust-image-0.25.8
                                                rust-image-webp-0.2.4
                                                rust-indexmap-2.14.2
                                                rust-itoa-1.0.18
                                                rust-js-sys-0.3.106
                                                rust-libc-0.2.190
                                                rust-linux-raw-sys-0.12.1
                                                rust-log-0.4.34
                                                rust-memchr-2.8.3
                                                rust-memoffset-0.9.1
                                                rust-miniz-oxide-0.8.9
                                                rust-miniz-oxide-0.9.1
                                                rust-moxcms-0.7.11
                                                rust-num-traits-0.2.19
                                                rust-once-cell-1.21.4
                                                rust-ordered-stream-0.2.0
                                                rust-parking-2.2.1
                                                rust-percent-encoding-2.3.2
                                                rust-phf-0.12.1
                                                rust-phf-shared-0.12.1
                                                rust-pin-project-lite-0.2.17
                                                rust-piper-0.2.5
                                                rust-pkg-config-0.3.34
                                                rust-png-0.18.1
                                                rust-polling-3.11.0
                                                rust-proc-macro-crate-3.5.0
                                                rust-proc-macro2-1.0.107
                                                rust-pxfm-0.1.30
                                                rust-quick-error-2.0.1
                                                rust-quick-xml-0.41.0
                                                rust-quote-1.0.47
                                                rust-r-efi-6.0.0
                                                rust-ring-0.17.14
                                                rust-rustix-1.1.5
                                                rust-rustls-0.23.45
                                                rust-rustls-pki-types-1.15.1
                                                rust-rustls-webpki-0.103.15
                                                rust-rustversion-1.0.23
                                                rust-serde-1.0.229
                                                rust-serde-core-1.0.229
                                                rust-serde-derive-1.0.229
                                                rust-serde-json-1.0.151
                                                rust-serde-repr-0.1.21
                                                rust-serde-spanned-1.1.1
                                                rust-shlex-2.0.1
                                                rust-signal-hook-registry-1.4.8
                                                rust-simd-adler32-0.3.10
                                                rust-siphasher-1.0.4
                                                rust-slab-0.4.12
                                                rust-smallvec-1.16.7
                                                rust-subtle-2.6.1
                                                rust-syn-2.0.119
                                                rust-syn-3.0.6
                                                rust-tempfile-3.27.0
                                                rust-tokio-1.53.2
                                                rust-tokio-macros-2.7.2
                                                rust-toml-1.1.6+spec-1.1.0
                                                rust-toml-datetime-1.1.1+spec-1.1.0
                                                rust-toml-edit-0.25.15+spec-1.1.0
                                                rust-toml-parser-1.1.3+spec-1.1.0
                                                rust-toml-writer-1.1.2+spec-1.1.0
                                                rust-tracing-0.1.44
                                                rust-tracing-attributes-0.1.31
                                                rust-tracing-core-0.1.36
                                                rust-uds-windows-1.2.1
                                                rust-unicode-ident-1.0.26
                                                rust-untrusted-0.9.0
                                                rust-ureq-3.4.2
                                                rust-ureq-proto-0.6.4
                                                rust-utf8-zero-0.8.1
                                                rust-uuid-1.27.0
                                                rust-wasi-0.11.1+wasi-snapshot-preview1
                                                rust-wasm-bindgen-0.2.129
                                                rust-wasm-bindgen-macro-0.2.129
                                                rust-wasm-bindgen-macro-support-0.2.129
                                                rust-wasm-bindgen-shared-0.2.129
                                                rust-wayland-backend-0.3.17
                                                rust-wayland-client-0.31.15
                                                rust-wayland-protocols-0.32.13
                                                rust-wayland-protocols-wlr-0.3.9
                                                rust-wayland-scanner-0.31.11
                                                rust-wayland-sys-0.31.11
                                                rust-webpki-roots-1.0.9
                                                rust-windows-aarch64-gnullvm-0.52.6
                                                rust-windows-aarch64-msvc-0.52.6
                                                rust-windows-core-0.62.2
                                                rust-windows-i686-gnu-0.52.6
                                                rust-windows-i686-gnullvm-0.52.6
                                                rust-windows-i686-msvc-0.52.6
                                                rust-windows-implement-0.60.2
                                                rust-windows-interface-0.59.3
                                                rust-windows-link-0.2.1
                                                rust-windows-result-0.4.1
                                                rust-windows-strings-0.5.1
                                                rust-windows-sys-0.52.0
                                                rust-windows-sys-0.61.2
                                                rust-windows-targets-0.52.6
                                                rust-windows-x86-64-gnu-0.52.6
                                                rust-windows-x86-64-gnullvm-0.52.6
                                                rust-windows-x86-64-msvc-0.52.6
                                                rust-winnow-1.0.4
                                                rust-zbus-5.19.0
                                                rust-zbus-macros-5.19.0
                                                rust-zbus-names-4.3.4
                                                rust-zcheapstr-1.1.0
                                                rust-zeroize-1.9.0
                                                rust-zlib-rs-0.6.8
                                                rust-zmij-1.0.23
                                                rust-zune-core-0.4.12
                                                rust-zune-jpeg-0.4.21
                                                rust-zvariant-5.15.0
                                                rust-zvariant-derive-5.15.0
                                                rust-zvariant-utils-4.2.0))
)
