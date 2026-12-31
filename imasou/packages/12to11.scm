;;; 12to11 package.
;;;
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (imasou packages 12to11)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gawk)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xorg)
  #:use-module (guix build-system gnu)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils))

(define-public 12to11
  (let ((commit "e284c3d56f40720dbaa7cdde604e0e7414dfe6a8")
        (revision "0"))
    (package
      (name "12to11")
      (version (git-version "0.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/imasou/12to11")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "0bv22n54rna3a1pni1v764jncljshssb2kb2nisa6rkb7dd4xyra"))))
      (build-system gnu-build-system)
      (arguments
       (list
        #:tests? #f                       ;the tests need an X server
        #:make-flags
        #~(list (string-append "CC=" #$(cc-for-target))
                (string-append "PREFIX=" #$output)
                "ANALYZE=0"
                ;; The makefile looks in the first include directory only.
                (string-append "DRMFOURCCH="
                               #$(this-package-input "libdrm")
                               "/include/libdrm/drm_fourcc.h"))
        #:phases #~(modify-phases %standard-phases
                     (delete 'configure))))
      (native-inputs (list gawk pkg-config wayland))
      (inputs (list libdrm
                    libx11
                    libxcb
                    libxcursor
                    libxext
                    libxfixes
                    libxi
                    libxkbfile
                    libxpresent
                    libxrandr
                    libxrender
                    libxshmfence
                    mesa
                    pixman
                    wayland))
      (home-page "https://github.com/imasou/12to11")
      (synopsis "Run Wayland programs on an X server")
      (description
       "12to11 translates the Wayland protocol to X11.  Each window of a Wayland
program becomes an X window of its own, so the window manager handles it like
that of any other program.  It works best with a compositor.")
      (license license:gpl3+))))
