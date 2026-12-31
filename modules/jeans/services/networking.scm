;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans services networking)
  #:use-module (gnu packages nss)       ;nss-certs
  #:use-module (gnu services)
  #:use-module (gnu services linux)
  #:use-module (gnu services shepherd)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-26)
  #:use-module (ice-9 match)
  #:use-module (jeans packages desktop)   ;flclash-bin
  #:use-module (jeans packages tools)     ;easytier-bin
  #:export (easytier-configuration
            easytier-configuration?
            easytier-instance
            easytier-instance?
            easytier-service-type
            flclash-configuration
            flclash-configuration?
            flclash-service-type))

;; Guix System service for EasyTier (easytier-core from jeans/packages/tools.scm).
;;
;; Upstream mapping: `easytier-cli service install' writes one systemd unit
;; that runs `easytier-core <args>'.  NixOS
;; (nixos/modules/services/networking/easytier.nix) goes one step further and
;; runs one unit per network instance with its own state directory, config file
;; and WorkingDirectory.  This service follows the NixOS
;; shape: every <easytier-instance> becomes its own shepherd service named
;; `easytier-<name>', with its own state directory and log file, because one
;; easytier-core process carries exactly one network instance.
;;
;; The daemon runs as root: the default TUN mode needs CAP_NET_ADMIN, and the
;; systemd unit upstream installs runs as root too.  EasyTier's no-tun mode
;; (--no-tun, subnet proxies only) works unprivileged, but it is left to the
;; user to run easytier-core directly; this service does not drop privileges.
;;
;; Deliberately NOT handled here (documented prerequisites instead):
;;
;; - Firewall: listeners default to TCP 11010, UDP 11010 (wg: UDP 11011,
;;   quic: UDP 11012).  Guix System runs no firewall by default; open the
;;   matching ports for inbound P2P.
;; - Subnet proxies with `proxy_forward_by_system' need
;;   net.ipv4.ip_forward=1 (and net.ipv6.conf.all.forwarding=1 for IPv6) in
;;   the host's sysctl settings.  The in-process smoltcp NAT, which is the
;;   default, does not.
;; - The web console (easytier-web) is not wrapped in a service; run it as an
;;   ordinary command.

(define-record-type* <easytier-configuration>
  easytier-configuration make-easytier-configuration
  easytier-configuration?
  (package easytier-configuration-package
           (default easytier-bin))
  (instances easytier-configuration-instances
             (default '())))

;; One virtual network.  Either pass CONFIG-FILE (a TOML file written for
;; `easytier-core -c') and let it carry every setting, or leave it #f and use
;; the inline fields, which are translated into easytier-core command-line
;; arguments.  OPTIONS are appended verbatim in both cases.
(define-record-type* <easytier-instance>
  easytier-instance make-easytier-instance
  easytier-instance?
  (name easytier-instance-name
        (default "default"))
  (config-file easytier-instance-config-file
               (default #f))
  (network-name easytier-instance-network-name
                (default "default"))
  (network-secret easytier-instance-network-secret
                  (default ""))
  (hostname easytier-instance-hostname
            (default #f))
  (ipv4 easytier-instance-ipv4
        (default #f))
  (dhcp? easytier-instance-dhcp?
         (default #f))
  (peers easytier-instance-peers
         (default '()))
  ;; #f keeps easytier-core's own default listeners.
  (listeners easytier-instance-listeners
             (default #f))
  ;; #f means 127.0.0.1:15888 for the first instance, 15889 for the second,
  ;; and so on, matching the ports easytier-core itself assigns when several
  ;; instances share one process.
  (rpc-portal easytier-instance-rpc-portal
              (default #f))
  (no-tun? easytier-instance-no-tun?
           (default #f))
  (console-log-level easytier-instance-console-log-level
                     (default #f))
  (options easytier-instance-options
           (default '()))
  (environment easytier-instance-environment
               (default '()))
  (state-directory easytier-instance-state-directory
                   (default #f))
  (log-file easytier-instance-log-file
            (default #f)))

(define %easytier-base-rpc-port 15888)

(define %easytier-allowed-name-characters
  ;; Instance names end up in shepherd provision names, directory names and
  ;; log file names, so keep them to a shell- and path-safe set.
  (char-set-union char-set:letter+digit (char-set #\- #\_)))

(define (check-easytier-instance-name instance)
  "Reject INSTANCE names that cannot safely name a service, directory or log
file."
  (let ((name (easytier-instance-name instance)))
    (when (or (string-null? name)
              (string-any (char-set-complement %easytier-allowed-name-characters)
                          name))
      (error "easytier: instance name must consist of letters, digits, '-' or '_'"
             name))))

(define (easytier-state-directory instance)
  "Return the state directory of INSTANCE."
  (or (easytier-instance-state-directory instance)
      (string-append "/var/lib/easytier/" (easytier-instance-name instance))))

(define (easytier-log-file instance)
  "Return the log file of INSTANCE."
  (or (easytier-instance-log-file instance)
      (string-append "/var/log/easytier/" (easytier-instance-name instance)
                     ".log")))

(define (easytier-core-arguments instance rpc-portal)
  "Return the easytier-core command-line arguments for INSTANCE, as a list of
strings.  RPC-PORTAL is always passed on."
  (match-record instance <easytier-instance>
    (name config-file network-name network-secret hostname ipv4 dhcp? peers
          listeners no-tun? console-log-level options)
    ;; The RPC portal is pinned in both modes: easytier-core's config format
    ;; has no rpc_portal key (only the --rpc-portal flag), so without this
    ;; every instance after the first would fall back to a random port when
    ;; 15888 is already taken.
    (if config-file
        (append (list "-c" config-file "--rpc-portal" rpc-portal) options)
        (append (list "--instance-name" name
                      "--network-name" network-name
                      "--rpc-portal" rpc-portal)
                (if (string-null? network-secret)
                    '()
                    (list "--network-secret" network-secret))
                (if hostname (list "--hostname" hostname) '())
                (if ipv4 (list "--ipv4" ipv4) '())
                (if dhcp? (list "--dhcp" "true") '())
                (if no-tun? (list "--no-tun" "true") '())
                (if console-log-level
                    (list "--console-log-level" console-log-level)
                    '())
                (append-map (cut list "--peers" <>) peers)
                (if listeners
                    (append-map (cut list "--listeners" <>) listeners)
                    '())
                options))))

(define (easytier-shepherd-services config)
  "Return one shepherd service per instance in CONFIG."
  (match-record config <easytier-configuration>
    (package instances)
    (for-each check-easytier-instance-name instances)
    (let ((names (map easytier-instance-name instances)))
      (when (not (= (length names) (length (delete-duplicates names))))
        (error "easytier: duplicate instance names" names)))
    (map (lambda (instance index)
           (let* ((name (easytier-instance-name instance))
                  (state-directory (easytier-state-directory instance))
                  (log-file (easytier-log-file instance))
                  (rpc-portal
                   (or (easytier-instance-rpc-portal instance)
                       (string-append "127.0.0.1:"
                                      (number->string
                                       (+ %easytier-base-rpc-port index)))))
                  (arguments (easytier-core-arguments instance rpc-portal))
                  (core (file-append package "/bin/easytier-core"))
                  (environment
                   (cons (string-append "XDG_DATA_HOME=" state-directory)
                         (map (match-lambda
                                ((variable . value)
                                 (string-append variable "=" value)))
                              (easytier-instance-environment instance)))))
             (shepherd-service
              (provision
               (list (string->symbol (string-append "easytier-" name))))
              ;; Like Guix's WireGuard service, start once user processes and
              ;; the network stack are up.  The kernel-module-loader
              ;; requirement guarantees the tun module (and, through its own
              ;; udev requirement, /dev/net/tun) is in place first.
              (requirement '(user-processes networking kernel-module-loader))
              (documentation
               (string-append "Run the EasyTier network instance " name "."))
              (start #~(make-forkexec-constructor
                        (list #$core #$@arguments)
                        #:directory #$state-directory
                        #:log-file #$log-file
                        #:environment-variables (list #$@environment)))
              (stop #~(make-kill-destructor)))))
         instances
         (iota (length instances)))))

(define (easytier-activation config)
  "Return an activation gexp that creates the state and log directories of
every instance in CONFIG."
  (match-record config <easytier-configuration>
    (instances)
    (with-imported-modules '((guix build utils))
      #~(begin
          (use-modules (guix build utils))
          ;; EasyTier keeps its machine id under $XDG_DATA_HOME/easytier and
          ;; may write credentials next to it; the daemon itself is started
          ;; with this directory as its working directory.
          (for-each (lambda (directory)
                      (mkdir-p directory)
                      (chmod directory #o700))
                    '#$(map easytier-state-directory instances))
          (mkdir-p "/var/log/easytier")
          (chmod "/var/log/easytier" #o755)))))

(define easytier-service-type
  (service-type
   (name 'easytier)
   (description "Run EasyTier, a decentralized mesh VPN.  Each configured
network instance runs as its own Shepherd service named
@code{easytier-<name>}, started after @code{networking}; the daemon creates its
TUN device as root.  The package is added to the system profile so
@command{easytier-cli} can manage the local instances, and the @code{tun}
kernel module is loaded at boot.  Pass @code{config-file} to use a hand-written
@command{easytier-core} configuration (the RPC portal is still pinned per
instance), or fill in the inline network settings.")
   (extensions
    (list (service-extension shepherd-root-service-type
                             easytier-shepherd-services)
          (service-extension kernel-module-loader-service-type
                             (lambda (config) '("tun")))
          (service-extension profile-service-type
                             (lambda (config)
                               (list (easytier-configuration-package config))))
          (service-extension activation-service-type
                             easytier-activation)))
   (default-value (easytier-configuration))))

;;; FlClash Helper service (FlClashHelperService from jeans/packages/desktop.scm).
;;;
;;; Upstream Linux ships a privileged Helper that starts FlClashCore with
;;; euid 0 (real uid = installing user) so TUN can open /dev/net/tun and
;;; manage routes; its `install' command writes the systemd unit
;;; /etc/systemd/system/flclash-helper.service, enables it and runs
;;; `systemctl', which cannot work on Guix System.  This service runs the
;;; same Helper binary as a root Shepherd service instead:
;;;
;;; - service runs as uid 0 with group = owner's primary GID (Shepherd
;;;   #:group only; user stays root).  The Helper binds /run/flclash/helper.sock
;;;   mode 0660 root:<owner-gid> and rejects any connecting peer whose uid is
;;;   not the owner's; FLCLASH_HELPER_OWNER_UID/GID tell it the owner.
;;; - activation creates /run/flclash (runtime dir the upstream unit gets from
;;;   RuntimeDirectory=), /run/flclash/system and the empty unit marker
;;;   /run/flclash/system/flclash-helper.service.  The package's FlClashHost
;;;   patches the app's `/run/systemd/system' probe and helperServiceInstalled
;;;   unit path to those marker paths, so the app takes its Helper path instead
;;;   of the unworkable setuid Core fallback and treats the Helper as installed.
;;; - `kernel-module-loader-service-type' loads tun; the Helper runs root at
;;;   boot and tears its Core down on SIGTERM (Shepherd kill destructor).
;;; - single-owner by upstream design: the first account is the only one the
;;;   Helper serves, and the config's user field names it.  The package is
;;;   added to the system profile so the app, Helper and manifest all come
;;;   from the same store item; installing another version into a home profile
;;;   would fail Helper path matching (TUN falls back to direct Core).
;;; - upstream `FlClashHelperService install/uninstall' (pkexec/sudo +
;;;   systemctl) is not used and should not be run here; without this service
;;;   the app's legacy setuid-Core authorization cannot modify the read-only
;;;   store, so TUN stays unavailable while ordinary proxy mode works.
;;; - MITM CA system-trust installation is a separate upstream elevation path
;;;   that only knows Debian/Fedora trust layouts; Guix System has none of its
;;;   directories/tools, so it fails with an error (documented in the package
;;;   definition).
(define-record-type* <flclash-configuration>
  flclash-configuration make-flclash-configuration
  flclash-configuration?
  (package flclash-configuration-package
           (default flclash-bin))
  ;; Desktop account whose TUN/Core the Helper serves.  Required; the
  ;; upstream Helper grants its socket and managed Core to one uid only.
  (user flclash-configuration-user
        (default #f))
  ;; Group owning the Helper socket (default: USER's primary group).
  (group flclash-configuration-group
         (default #f)))

(define (flclash-shepherd-service config)
  "Return the Shepherd service running the FlClash Helper for CONFIG."
  (let ((package (flclash-configuration-package config))
        (user (flclash-configuration-user config))
        (group (or (flclash-configuration-group config) "")))
    (unless (and (string? user) (not (string-null? user)))
      (error "flclash-configuration: 'user' is required and must \
name the desktop account whose TUN the Helper serves" user))
    (let ((helper (file-append package "/lib/FlClash/FlClashHelperService"))
          (certs (file-append nss-certs "/etc/ssl/certs")))
      (list
       (shepherd-service
        (provision '(flclash))
        (requirement '(user-processes kernel-module-loader))
        (documentation
         "Run the FlClash privileged Helper service as root, starting the
Concord core with the owner's real uid and euid 0 for TUN mode.")
        (start
         #~(let ((pw (getpwnam #$user)))
             (unless pw
               (error "flclash: unknown user" #$user))
             (let* ((uid (passwd:uid pw))
                    (gid (if (string=? #$group "")
                             (passwd:gid pw)
                             (let ((gr (getgrnam #$group)))
                               (unless gr
                                 (error "flclash: unknown group" #$group))
                               (group:gid gr))))
                    (uid-string (number->string uid))
                    (gid-string (number->string gid)))
               ;; Only #:group is set: the Helper must keep euid 0 to spawn
               ;; the Core with euid 0, while its socket needs the owner's
               ;; primary group to be reachable (mode 0660 root:<gid>).
               (make-forkexec-constructor
                (list #$helper)
                #:group gid
                #:environment-variables
                (list (string-append "FLCLASH_HELPER_OWNER_UID=" uid-string)
                      (string-append "FLCLASH_HELPER_OWNER_GID=" gid-string)
                      (string-append "HOME=" (passwd:dir pw))
                      (string-append "SSL_CERT_DIR=" #$certs))))))
        (stop #~(make-kill-destructor)))))))

(define (flclash-activation config)
  "Create the Helper runtime directory and the app's Helper marker paths."
  (with-imported-modules '((guix build utils))
    #~(begin
        (use-modules (guix build utils))
        ;; FlClashHost probes /run/flclash/system instead of /run/systemd/system
        ;; and /run/flclash/system/flclash-helper.service instead of the
        ;; systemd unit path; both must exist before the first GUI session.
        (for-each (lambda (directory)
                    (mkdir-p directory)
                    (chmod directory #o755))
                  '("/run/flclash" "/run/flclash/system"))
        (let ((unit "/run/flclash/system/flclash-helper.service"))
          (unless (file-exists? unit)
            (call-with-output-file unit (lambda (port) #t)))))))

(define flclash-service-type
  (service-type
   (name 'flclash)
   (description "Run the FlClash privileged Helper (FlClashHelperService) as
a root Shepherd service for one desktop user, create @file{/run/flclash} and
the marker directory the packaged app probes in place of
@file{/run/systemd/system}, load the @code{tun} kernel module, and install
@code{flclash-bin} in the system profile.  Configure @code{user} (required)
and optionally @code{group}; TUN mode in the app requires this service, since
the upstream systemd installer cannot work on Guix System and the read-only
store cannot take the legacy setuid Core permission.")
   (extensions
    (list (service-extension shepherd-root-service-type
                             flclash-shepherd-service)
          (service-extension activation-service-type
                             flclash-activation)
          (service-extension kernel-module-loader-service-type
                             (lambda (_) '("tun")))
          (service-extension profile-service-type
                             (lambda (config)
                               (list (flclash-configuration-package
                                      config))))))
   (default-value (flclash-configuration))))
