;;; SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
;;;
;;; SPDX-License-Identifier: GPL-3.0-only

(define-module (jeans services networking)
  #:use-module (gnu services)
  #:use-module (gnu services linux)
  #:use-module (gnu services shepherd)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-26)
  #:use-module (ice-9 match)
  #:use-module (jeans packages tools)     ;easytier-bin
  #:export (easytier-configuration
            easytier-configuration?
            easytier-instance
            easytier-instance?
            easytier-service-type))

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
