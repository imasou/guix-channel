;;; linux-cachyos and linux-hardened packages.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (imasou packages linux)
  #:use-module (gnu packages linux)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix utils))

;; Both kernels follow the long-term series that is linux-libre-lts in Guix,
;; which the ZFS module supports.  They start from the configuration of that
;; package, so that they have the modules that Guix System needs to boot, and
;; include the firmware loaders that linux-libre removes.
(define base-kernel linux-libre-6.18)

;; Drivers that Guix leaves out, because they need nonfree firmware.
(define firmware-driver-configs
  '("CONFIG_DRM_AMDGPU_CIK=y"
    "CONFIG_DRM_AMDGPU_SI=y"
    "CONFIG_MT76x2U=m"
    "CONFIG_MT7921E=m"))

(define* (customized-kernel name version source configs
                            #:key extra-version home-page synopsis description)
  (package
    (inherit (customize-linux #:name name
                              #:linux (package
                                        (inherit base-kernel)
                                        (version version))
                              #:source source
                              #:extra-version extra-version
                              #:configs (append firmware-driver-configs
                                                configs)))
    (supported-systems '("x86_64-linux"))
    (home-page home-page)
    (synopsis synopsis)
    (description description)))

(define-public linux-cachyos
  (let ((version "6.18.69")
        (revision "1"))
    (customized-kernel
     "linux-cachyos" version
     (origin
       (method url-fetch)
       (uri (string-append "https://github.com/CachyOS/linux/releases/download/"
                           "cachyos-" version "-" revision
                           "/cachyos-" version "-" revision ".tar.gz"))
       (sha256
        (base32 "1dfcnaby6rks5h4ml0r1zvrh2njvl0aw8k6gf9kpb6z6scfm63rw")))
     ;; The choices of linux-cachyos-lts, except for the processor: it
     ;; optimizes for the one it is compiled on.
     ;; https://github.com/CachyOS/linux-cachyos/blob/master/linux-cachyos-lts/PKGBUILD
     '("CONFIG_CACHY=y"
       "CONFIG_GENERIC_CPU=y"
       "CONFIG_X86_64_VERSION=1"
       "# CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE is not set"
       "CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE_O3=y"
       "# CONFIG_HZ_250 is not set"
       "CONFIG_HZ_1000=y"
       "# CONFIG_NO_HZ_IDLE is not set"
       "CONFIG_NO_HZ_FULL=y"
       "# CONFIG_PREEMPT_VOLUNTARY is not set"
       "CONFIG_PREEMPT=y"
       "CONFIG_PREEMPT_DYNAMIC=y"
       "CONFIG_TRANSPARENT_HUGEPAGE_ALWAYS=y"
       "CONFIG_MQ_IOSCHED_ADIOS=y"
       ;; Its haptic touchpad support does not link with a modular HID core.
       "# CONFIG_HID_HAPTIC is not set"
       "CONFIG_NTSYNC=m")
     #:extra-version "cachyos"
     #:home-page "https://github.com/CachyOS/linux-cachyos"
     #:synopsis "Linux kernel tuned for responsive desktops"
     #:description
     "This is the long-term support kernel of CachyOS: Linux with patches and
settings for speed and low latency, such as a 1000 Hz timer, full preemption and
the ADIOS I/O scheduler.  It runs on every x86-64 processor.  It includes
drivers that load nonfree firmware.")))

(define-public linux-hardened
  (let* ((version "6.18.69")
         (revision "hardened1")
         (tag (string-append "v" version "-" revision)))
    (customized-kernel
     "linux-hardened" version
     (origin
       (method url-fetch)
       (uri (string-append "mirror://kernel.org/linux/kernel/v"
                           (version-major version) ".x/linux-" version
                           ".tar.xz"))
       (sha256
        (base32 "011sr511z35865kgywn7hrigppyxkydh2ahb2n5ivd2yvapc96y6"))
       (patches
        (list (origin
                (method url-fetch)
                (uri (string-append
                      "https://github.com/anthraxx/linux-hardened/releases"
                      "/download/" tag "/linux-hardened-" tag ".patch"))
                (sha256
                 (base32
                  "1mqa724l76qsq6fi8x4wac40wrc761hdj2wfd9wmw8zhr0274lhh"))))))
     ;; The patch changes defaults, but the configuration of Guix has its own
     ;; values for these.
     '("# CONFIG_SLAB_MERGE_DEFAULT is not set"
       "CONFIG_SLAB_CANARY=y"
       "CONFIG_RANDOM_KMALLOC_CACHES=y"
       "CONFIG_INIT_ON_FREE_DEFAULT_ON=y"
       "CONFIG_PAGE_SANITIZE_VERIFY=y"
       "CONFIG_SLAB_SANITIZE_VERIFY=y"
       "CONFIG_BUG_ON_DATA_CORRUPTION=y"
       "CONFIG_LIST_HARDENED=y"
       "CONFIG_PANIC_ON_OOPS=y"
       "CONFIG_SECURITY_PERF_EVENTS_RESTRICT=y"
       "CONFIG_SECURITY_TIOCSTI_RESTRICT=y"
       "# CONFIG_USER_NS_UNPRIVILEGED is not set"
       "# CONFIG_DEBUG_FS_ALLOW_ALL is not set"
       "CONFIG_DEBUG_FS_ALLOW_NONE=y"
       ;; Not from the patch, but recommended by the Kernel Self-Protection
       ;; Project.
       "CONFIG_ARCH_MMAP_RND_BITS=32"
       "CONFIG_ARCH_MMAP_RND_COMPAT_BITS=16"
       "# CONFIG_IOMMU_DEFAULT_DMA_LAZY is not set"
       "CONFIG_IOMMU_DEFAULT_DMA_STRICT=y"
       "# CONFIG_LDISC_AUTOLOAD is not set"
       "# CONFIG_X86_X32_ABI is not set")
     #:extra-version revision
     #:home-page "https://github.com/anthraxx/linux-hardened"
     #:synopsis "Linux kernel with more protection against attacks"
     #:description
     "This is a long-term support kernel with the linux-hardened patch and
stricter settings, which make security flaws harder to exploit at some cost in
speed.  Only root can create user namespaces, which Steam, Flatpak and
@command{guix shell --container} need, unless the @code{sysctl}
@code{kernel.unprivileged_userns_clone} is 1.  It includes drivers that load
nonfree firmware.")))
