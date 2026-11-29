;;; post-early-init.el --- package configuration -*- no-byte-compile: t; lexical-binding: t; -*-


;; Straight bootstrap
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(setq straight-use-package-by-default t)

;; Limit Git clone depth to a single commit when using straight.el. This
;; performs shallow clones, reducing download size the cost of full
;; repository history.
;; (setq straight-vc-git-default-clone-depth 1)

;; [warnings 2026-11-29] Silence the "Overwriting value of
;; eglot-code-action-indications by aliasing" warning. The upstream init.el
;; sets that variable before eglot loads, and the Emacs 32 development build
;; has renamed it. The upstream early-init.el already lists defvaralias in
;; `warning-suppress-types', which stops the pop-up but still writes the
;; entry to the *Warnings* buffer. This form stops the logging as well.
;; Remove it to see alias warnings again.
(require 'warnings)
(add-to-list 'warning-suppress-log-types '(defvaralias))

;; [native-comp 2026-11-29] Do not native-compile the style files that AUCTeX
;; writes into the auto/ folder beside each LaTeX document. They are small,
;; they change often, and compiling them produced the warning "the function
;; TeX-add-style-hook is not known to be defined".
(setq native-comp-jit-compilation-deny-list
      (cons "/auto/[^/]+\\.el\\'"
            (bound-and-true-p native-comp-jit-compilation-deny-list)))
