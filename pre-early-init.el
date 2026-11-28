;;; post-init.el --- package configuration -*- no-byte-compile: t; lexical-binding: t; -*-

;; Place this at the very beginning of pre-early-init.el
(let ((previous-minimal-emacs-user-directory (expand-file-name
                                              minimal-emacs-user-directory))
      (env-dir (getenv "MINIMAL_EMACS_USER_DIRECTORY")))
  (setq minimal-emacs-user-directory (if env-dir
                                         (expand-file-name env-dir)
                                       (expand-file-name user-emacs-directory)))
  (unless (string= minimal-emacs-user-directory
                   previous-minimal-emacs-user-directory)
    ;; Load pre-early-init.el from the new directory
    (minimal-emacs-load-user-init "pre-early-init.el")))


;;; Reducing clutter in ~/.emacs.d by redirecting files to ~/.emacs.d/var/
;; NOTE: This must be placed in 'pre-early-init.el'.
(setq minimal-emacs-user-directory "~/minimal-emacs.d/")
(setq user-emacs-directory (expand-file-name "var/" minimal-emacs-user-directory))
(setq package-user-dir (expand-file-name "elpa" user-emacs-directory))

(setq minimal-emacs-ui-features '(context-menu tool-bar menu-bar dialogs tooltips))

(setq debug-on-error t)

(setq site-run-file nil)

(setq inhibit-default-init t)

;; Turn off package refresh by package.el on startup. Let straight take over.
(setq minimal-emacs-package-initialize-and-refresh nil)

(setq minimal-emacs-gc-cons-threshold (* 64 1024 1024))