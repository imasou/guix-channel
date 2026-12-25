;;; glasses package.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (imasou packages glasses)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages guile)
  #:use-module (gnu packages nim)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xorg)
  #:use-module (guix build-system gnu)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public glasses
  (let ((commit "a11c3844d1e8379922f96971b2137511a4c47446")
        (revision "1"))
    (package
      (name "glasses")
      (version (git-version "0.2.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/imasou/glasses")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "05qvjir0hw3h4dx01s9yjxwyjypr0aplp3szwrl6nfbgc8kkqqz4"))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:tests? #f                       ;'make check' needs the stream sources
        #:make-flags #~(list (string-append "PREFIX=" #$output))
        #:phases #~(modify-phases %standard-phases
                     (delete 'configure))))
      (native-inputs (list nim pkg-config))
      (inputs (list cairo
                    guile-3.0
                    libxcb
                    libxkbcommon
                    pango
                    xcb-util
                    xcb-util-cursor
                    xcb-util-keysyms))
      (home-page "https://github.com/imasou/glasses")
      (synopsis "Tiling window manager for X11 configured in Guile Scheme")
      (description
       "glasses is a dwm-like tiling window manager for X11.  Key bindings,
layouts, window rules and hooks are written in Guile Scheme, and the
configuration can be reloaded while it runs.  It has a built-in bar, supports
several monitors, and works together with the stream compositor to show each
layout change as a single frame.")
      (license license:gpl3+))))
