;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

;; Guix System service for Sunshine (see sunshine-bin in
;; jeans/packages/tools.scm).  Mirrors the NixOS sunshine module
;; (nixos/modules/services/networking/sunshine.nix):
;;
;; - udev rules come from the package itself (lib/udev/rules.d), like
;;   NixOS `services.udev.packages = [ cfg.package ]`.  They grant the
;;   logged-in user access to /dev/uinput, /dev/uhid and the libvirtualhid
;;   gamepad nodes.
;; - uhid (gamepad emulation) and uinput (keyboard/mouse) kernel modules are
;;   loaded, like the Arch modules-load.d/60-sunshine.conf plus NixOS
;;   `hardware.uinput.enable`.
;; - cap-sys-admin? maps to NixOS `capSysAdmin`: file capabilities for DRM/KMS
;;   capture.  The capability is set on the REAL binary
;;   (lib/sunshine/usr/bin/sunshine), never on the bin/sunshine shell wrapper
;;   (capabilities on scripts are ignored by the kernel).
;;
;; Deliberately NOT handled here (documented prerequisites instead):
;;
;; - The sunshine daemon itself runs as a per-user home shepherd service
;;   (home-sunshine-service-type), like NixOS's systemd user unit bound to
;;   graphical-session.target.  Running it as a root shepherd service would
;;   detach it from the user's GPU/render nodes and Wayland socket.
;; - mDNS discovery needs avahi-service-type with publish/user-services
;;   enabled (NixOS sets it via mkDefault); a Guix service cannot force-enable
;;   another service, so add it to your operating-system definition.
;; - Firewall: Guix System runs no firewall by default (NixOS default is
;;   closed too).  With the default base port 47989 Moonlight needs TCP
;;   47984, 47989, 47990, 48010 and UDP 47998, 47999, 48000, 48002, 48010.
;; - The streaming user should be in the `video' (and `render' if present)
;;   groups for GPU capture, and first-run configuration happens through the
;;   local web UI (https://localhost:47990).

(define-module (jeans services tools)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services linux)
  #:use-module (gnu services shepherd)
  #:use-module (gnu system privilege)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:autoload (jeans packages tools) (sunshine-bin scx-scheds-bin)
  #:export (sunshine-configuration
            sunshine-configuration?
            sunshine-service-type
            sunshine-service
            scx-configuration
            scx-configuration?
            scx-service-type
            scx-service))

(define-record-type* <sunshine-configuration>
  sunshine-configuration make-sunshine-configuration
  sunshine-configuration?
  (package sunshine-configuration-package
           (default sunshine-bin))
  (cap-sys-admin? sunshine-configuration-cap-sys-admin?
                  (default #f)))

(define (sunshine-privileged-programs config)
  "Return file capabilities for the Sunshine binary when requested."
  (if (sunshine-configuration-cap-sys-admin? config)
      (list (privileged-program
             (program (file-append (sunshine-configuration-package config)
                                   "/lib/sunshine/usr/bin/sunshine"))
             (capabilities "cap_sys_admin=ep")))
      '()))

(define sunshine-service-type
  (service-type
   (name 'sunshine)
   (description "Run the Sunshine game stream host prerequisites: udev rules
for virtual input devices, uhid/uinput kernel modules, and optionally file
capabilities for DRM/KMS capture.  The daemon itself is managed per-user via
@code{home-sunshine-service-type}.")
   (extensions
    (list (service-extension udev-service-type
                             (lambda (config)
                               (list (sunshine-configuration-package config))))
          (service-extension kernel-module-loader-service-type
                             (lambda (config)
                               '("uhid" "uinput")))
          (service-extension privileged-program-service-type
                             sunshine-privileged-programs)
          (service-extension profile-service-type
                             (lambda (config)
                               (list (sunshine-configuration-package config))))))
   (default-value (sunshine-configuration))))

(define* (sunshine-service #:key (package sunshine-bin) (cap-sys-admin? #f))
  "Return a service that sets up Sunshine with udev rules and kernel modules."
  (service sunshine-service-type
           (sunshine-configuration
            (package package)
            (cap-sys-admin? cap-sys-admin?))))

;;; Guix System service for sched_ext schedulers (scx-scheds-bin).
;;;
;;; 上游 Arch 包用 systemd unit（scx.service）配合 /etc/default/scx 启动
;;; 调度器；Guix System 没有 systemd，改由 root shepherd 服务直接运行
;;; $out/bin/<scheduler> <flags>。scx-service-type 同时把包装进系统 profile
;;; （供 scxtop 等日常工具使用）并把上游 catalog.json 放到
;;; /etc/scx/catalog.json。scxcli/scxtui 依赖 systemd 的 systemd-path 与
;;; systemctl，在 Guix System 无法使用，启停调度器用 `herd'。
;;;
;;; sched_ext 需要内核 CONFIG_SCHED_CLASS_EXT（本机 7.4.0 内核已内建启用，
;;; /sys/kernel/sched_ext 存在）；内核不支持时调度器启动失败并记录日志。

(define-record-type* <scx-configuration>
  scx-configuration make-scx-configuration
  scx-configuration?
  (package scx-configuration-package
           (default scx-scheds-bin))
  (scheduler scx-configuration-scheduler
             (default "scx_lavd"))
  (flags scx-configuration-flags
         (default '("--autopilot"))))

(define (scx-shepherd-services config)
  "Return the Shepherd service that runs the configured sched_ext scheduler."
  (let ((package (scx-configuration-package config))
        (scheduler (scx-configuration-scheduler config))
        (flags (scx-configuration-flags config)))
    (list
     (shepherd-service
      (provision '(scx))
      (requirement '(user-processes))
      (documentation
       (string-append "Run the sched_ext scheduler " scheduler
                      " as root; stopping the service unloads it."))
      (start #~(make-forkexec-constructor
                (list #$(file-append package
                                      (string-append "/bin/" scheduler))
                      #$@flags)
                #:log-file "/var/log/scx.log"))
      (stop #~(make-kill-destructor))))))

(define scx-service-type
  (service-type
   (name 'scx)
   (description "Run a sched_ext BPF scheduler from the scx-scheds suite as a
root Shepherd service, defaulting to @command{scx_lavd --autopilot}.  The
package is added to the system profile for @command{scxtop} and the other
tools, and the shipped scheduler catalog is provided at
@file{/etc/scx/catalog.json}.  Starting and stopping schedulers with
@command{scxcli} relies on systemd and is unavailable on Guix System; use
@command{herd start scx} and @command{herd stop scx} instead.")
   (extensions
    (list (service-extension shepherd-root-service-type
                             scx-shepherd-services)
          (service-extension profile-service-type
                             (lambda (config)
                               (list (scx-configuration-package config))))
          (service-extension etc-service-type
                             (lambda (config)
                               `(("scx/catalog.json"
                                  ,(file-append
                                    (scx-configuration-package config)
                                    "/share/scx/catalog.json")))))))
   (default-value (scx-configuration))))

(define* (scx-service #:key (package scx-scheds-bin)
                      (scheduler "scx_lavd")
                      (flags '("--autopilot")))
  "Return a service that runs the sched_ext scheduler SCHEDULER with FLAGS."
  (service scx-service-type
           (scx-configuration
            (package package)
            (scheduler scheduler)
            (flags flags))))
