;;; stream package.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (imasou packages stream)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages vulkan)
  #:use-module (gnu packages xorg)
  #:use-module (guix build-system gnu)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public stream
  (let ((commit "90877c40549b5e525f3bb3606e90ce4d626da828")
        (revision "1"))
    (package
      (name "stream")
      (version (git-version "0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/imasou/stream")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "09jch0bic2gdp7h9l5szpgylgiifand75qiwpgxc4dqc12cycssc"))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:tests? #f                       ;the test suite is in glasses
        #:make-flags #~(list (string-append "CC=" #$(cc-for-target))
                             (string-append "PREFIX=" #$output))
        #:phases #~(modify-phases %standard-phases
                     (delete 'configure))))
      (native-inputs (list pkg-config))
      (inputs (list libxcb vulkan-headers vulkan-loader xcb-util-renderutil))
      (home-page "https://github.com/imasou/stream")
      (synopsis "Lightweight compositor for X11")
      (description
       "stream is a compositor for X11 that works with any window manager.  It
sleeps until something changes and repaints only the damaged region.  It
renders with Vulkan or XRender, synchronises to vertical blank by default, and
shows fullscreen windows without compositing them.")
      (license license:gpl3+))))
