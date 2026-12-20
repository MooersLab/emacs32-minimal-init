;;; post-init.el --- package configuration -*- no-byte-compile: t; lexical-binding: t; -*-

;; [port] added. Org saves its parse cache in ~/.cache/org-persist, which the old Emacs 30
;; configuration shares. A stale entry there stopped org-roam-db-sync at startup with
;; "org-element--cache: Emergency exit". This must be set before Org loads.
(setq org-element-cache-persistent nil)

;; Native compilation enhances Emacs performance by converting Elisp code into
;; native machine code, resulting in faster execution and improved
;; responsiveness.
;;
;; Ensure adding the following compile-angel code at the very beginning
;; of your `~/.emacs.d/post-init.el` file, before all other packages.
(use-package compile-angel
  :demand t
  :config
  ;; Set `compile-angel-verbose' to nil to disable compile-angel messages.
  ;; (When set to nil, compile-angel won't show which file is being compiled.)
  (setq compile-angel-verbose t)

  ;; The following directive prevents compile-angel from compiling your init
  ;; files. If you choose to remove this push to `compile-angel-excluded-files'
  ;; and compile your pre/post-init files, ensure you understand the
  ;; implications and thoroughly test your code. For example, if you're using
  ;; the `use-package' macro, you'll need to explicitly add:
  ;; (eval-when-compile (require 'use-package))
  ;; at the top of your init file.
  (push "/init.el" compile-angel-excluded-files)
  (push "/early-init.el" compile-angel-excluded-files)
  (push "/pre-init.el" compile-angel-excluded-files)
  (push "/post-init.el" compile-angel-excluded-files)
  (push "/pre-early-init.el" compile-angel-excluded-files)
  (push "/post-early-init.el" compile-angel-excluded-files)

  ;; A local mode that compiles .el files whenever the user saves them.
  ;; (add-hook 'emacs-lisp-mode-hook #'compile-angel-on-save-local-mode)

  ;; A global mode that compiles .el files prior to loading them via `load' or
  ;; `require'. Additionally, it compiles all packages that were loaded before
  ;; the mode `compile-angel-on-load-mode' was activated.
  (compile-angel-on-load-mode 1))

;; Ask for GnuPG passphrases in the minibuffer. This works in both
;; GUI and terminal frames.
(setq epg-pinentry-mode 'loopback)
  
  
(use-package exec-path-from-shell
  :if (and (or (display-graphic-p) (daemonp))
           (eq system-type 'darwin)) ; macOS only
  :demand t
  :functions exec-path-from-shell-initialize
  :config
  (dolist (var '("TMPDIR"
                 "SSH_AUTH_SOCK" "SSH_AGENT_PID"
                 "GPG_AGENT_INFO"
                 ;; "FZF_DEFAULT_COMMAND" "FZF_DEFAULT_OPTS" ; fzf
                 ;; "VIRTUAL_ENV" ; Python
                 ;; "GOPATH" "GOROOT" "GOBIN" ; Go
                 ;; "CARGO_HOME" "RUSTUP_HOME" ; Rust
                 ;; "NVM_DIR" "NODE_PATH" ; Node/JS
                 "LANG" "LC_CTYPE"))
    (add-to-list 'exec-path-from-shell-variables var))
  ;; Initialize
  (exec-path-from-shell-initialize))


;; Auto-revert in Emacs is a feature that automatically updates the
;; contents of a buffer to reflect changes made to the underlying file
;; on disk.
(use-package autorevert
  :straight nil
  :init
  ;; (setq auto-revert-verbose t)
  (setq auto-revert-interval 3)
  (setq auto-revert-remote-files nil)
  (setq auto-revert-use-notify t)
  (setq auto-revert-avoid-polling nil)
  (global-auto-revert-mode 1))

;; Recentf is an Emacs package that maintains a list of recently
;; accessed files, making it easier to reopen files you have worked on
;; recently.
(use-package recentf
  :straight nil
  :init
  (setq recentf-auto-cleanup (if (daemonp) 300 'never))
  (setq recentf-exclude
        (list "\\.tar$" "\\.tbz2$" "\\.tbz$" "\\.tgz$" "\\.bz2$"
              "\\.bz$" "\\.gz$" "\\.gzip$" "\\.xz$" "\\.zip$"
              "\\.7z$" "\\.rar$"
              "COMMIT_EDITMSG\\'"
              "\\.\\(?:gz\\|gif\\|svg\\|png\\|jpe?g\\|bmp\\|xpm\\)$"
              "-autoloads\\.el$" "autoload\\.el$"))
  ;; Enable `recentf-mode'
  (recentf-mode 1)

  :config
  ;; A cleanup depth of -90 straights that `recentf-cleanup' runs before
  ;; `recentf-save-list', allowing stale entries to be removed before the list
  ;; is saved by `recentf-save-list', which is automatically added to
  ;; `kill-emacs-hook' by `recentf-mode'.
  (add-hook 'kill-emacs-hook #'recentf-cleanup -90))

;; savehist is an Emacs feature that preserves the minibuffer history between
;; sessions. It saves the history of inputs in the minibuffer, such as commands,
;; search strings, and other prompts, to a file. This allows users to retain
;; their minibuffer history across Emacs restarts.
(use-package savehist
  :straight nil
  :init
  (setq history-length 300)
  (setq savehist-autosave-interval 600)
  (savehist-mode 1))

;; save-place-mode enables Emacs to remember the last location within a file
;; upon reopening. This feature is particularly beneficial for resuming work at
;; the precise point where you previously left off.
(use-package saveplace
  :straight nil
  :init
  (setq save-place-limit 400)
  (save-place-mode 1))

;; Enable `auto-save-mode' to prevent data loss. Use `recover-file' or
;; `recover-session' to restore unsaved changes.
(setq auto-save-default t)

;; Trigger an auto-save after 300 keystrokes
(setq auto-save-interval 300)

;; Trigger an auto-save 30 seconds of idle time.
(setq auto-save-timeout 30)



;; Corfu enhances in-buffer completion by displaying a compact popup with
;; current candidates, positioned either below or above the point. Candidates
;; can be selected by navigating up or down.
(use-package corfu
  :init
  ;; Disable Ispell completion function. As an alternative try `cape-dict'.
  (setq text-mode-ispell-word-completion nil)

  ;; Hide commands in M-x which do not apply to the current mode.
  (setq read-extended-command-predicate #'command-completion-default-include-p)

  ;; Enable completion by pressing TAB.
  (setq tab-always-indent 'complete)

  (global-corfu-mode 1))

;; Cape, or Completion At Point Extensions, extends the capabilities of
;; in-buffer completion. It integrates with Corfu or the default completion UI,
;; by providing additional backends through completion-at-point-functions.
(use-package cape
  :commands (cape-dabbrev cape-file cape-elisp-block)
  :bind ("C-c p" . cape-prefix-map)
  :init
  ;; Add to the global default value of `completion-at-point-functions' which is
  ;; used by `completion-at-point'.
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))
(with-eval-after-load 'lsp-completion
(advice-add #'lsp-completion-at-point :around #'cape-wrap-nonexclusive))

;; Vertico provides a vertical completion interface, making it easier to
;; navigate and select from completion candidates (e.g., when `M-x` is pressed).
(use-package vertico
  :init
  ;; (setq vertico-scroll-margin 0) ;; Different scroll margin
  ;; (setq vertico-count 20) ;; Show more candidates
  ;; (setq vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  ;; (setq vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  (vertico-mode 1))

;; Vertico leverages Orderless' flexible matching capabilities, allowing users
;; to input multiple patterns separated by spaces, which Orderless then
;; matches in any order against the candidates.
(use-package orderless
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles partial-completion))))
  ;; Emacs 31: partial-completion behaves like substring
  (setq completion-pcm-leading-wildcard t))

;; Marginalia allows Embark to offer you preconfigured actions in more contexts.
;; In addition to that, Marginalia also enhances Vertico by adding rich
;; annotations to the completion candidates displayed in Vertico's interface.
(use-package marginalia
  ;; Bind `marginalia-cycle' locally in the minibuffer.  To make the binding
  ;; available in the *Completions* buffer, add it to the
  ;; `completion-list-mode-map'.
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))

  ;; The :init section is always executed.
  :init

  ;; Marginalia must be activated in the :init section of use-package such that
  ;; the mode gets enabled right away. Note that this forces loading the
  ;; package.
  (marginalia-mode 1))

;; Embark integrates with Consult and Vertico to provide context-sensitive
;; actions and quick access to commands based on the current selection, further
;; improving user efficiency and workflow within Emacs. Together, they create a
;; cohesive environment for managing completions and interactions.
(use-package embark
  :bind
  (("C-." . embark-act)         ;; pick some comfortable binding
   ("C-;" . embark-dwim)        ;; good alternative: M-.
   ("C-h B" . embark-bindings)) ;; alternative for `describe-bindings'

  :init

  ;; Optionally replace the key help with a completing-read interface
  (setq prefix-help-command #'embark-prefix-help-command)

  ;; Show the Embark target at point via Eldoc. You may adjust the
  ;; Eldoc strategy, if you want to see the documentation from
  ;; multiple providers. Beware that using this can be a little
  ;; jarring since the message shown in the minibuffer can be more
  ;; than one line, causing the modeline to move up and down:

  ;; (add-hook 'eldoc-documentation-functions #'embark-eldoc-first-target)
  ;; (setq eldoc-documentation-strategy #'eldoc-documentation-compose-eagerly)

  ;; Add Embark to the mouse context menu. Also enable `context-menu-mode'.
  ;; (context-menu-mode 1)
  ;; (add-hook 'context-menu-functions #'embark-context-menu 100)

  :config
  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult)

;; Consult offers a suite of commands for efficient searching, previewing, and
;; interacting with buffers, file contents, and more, improving various tasks.

(use-package consult
  ;; Replace bindings. Lazily loaded by `use-package'.
  :bind (;; C-c bindings in `mode-specific-map'
         ("C-c M-x" . consult-mode-command)
         ("C-c h" . consult-history)
         ("C-c k" . consult-kmacro)
         ("C-c m" . consult-man)
         ("C-c i" . consult-info)
         ([remap Info-search] . consult-info)
         ;; C-x bindings in `ctl-x-map'
         ("C-x M-:" . consult-complex-command)     ;; orig. repeat-complex-command
         ("C-x b" . consult-buffer)                ;; orig. switch-to-buffer
         ("C-x 4 b" . consult-buffer-other-window) ;; orig. switch-to-buffer-other-window
         ("C-x 5 b" . consult-buffer-other-frame)  ;; orig. switch-to-buffer-other-frame
         ("C-x t b" . consult-buffer-other-tab)    ;; orig. switch-to-buffer-other-tab
         ("C-x r b" . consult-bookmark)            ;; orig. bookmark-jump
         ("C-x p b" . consult-project-buffer)      ;; orig. project-switch-to-buffer
         ;; Custom M-# bindings for fast register access
         ("M-#" . consult-register-load)
         ("M-'" . consult-register-store)          ;; orig. abbrev-prefix-mark (unrelated)
         ("C-M-#" . consult-register)
         ;; Other custom bindings
         ("M-y" . consult-yank-pop)                ;; orig. yank-pop
         ;; M-g bindings in `goto-map'
         ("M-g e" . consult-compile-error)
         ("M-g r" . consult-grep-match)
         ("M-g f" . consult-flymake)               ;; Alternative: consult-flycheck
         ("M-g g" . consult-goto-line)             ;; orig. goto-line
         ("M-g M-g" . consult-goto-line)           ;; orig. goto-line
         ("M-g o" . consult-outline)               ;; Alternative: consult-org-heading
         ("M-g m" . consult-mark)
         ("M-g k" . consult-global-mark)
         ("M-g i" . consult-imenu)
         ("M-g I" . consult-imenu-multi)
         ;; M-s bindings in `search-map'
         ("M-s d" . consult-find)                  ;; Alternative: consult-fd
         ("M-s c" . consult-locate)
         ("M-s g" . consult-grep)
         ("M-s G" . consult-git-grep)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         ("M-s k" . consult-keep-lines)
         ("M-s u" . consult-focus-lines)
         ;; Isearch integration
         ("M-s e" . consult-isearch-history)
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)         ;; orig. isearch-edit-string
         ("M-s e" . consult-isearch-history)       ;; orig. isearch-edit-string
         ("M-s l" . consult-line)                  ;; needed by consult-line to detect isearch
         ("M-s L" . consult-line-multi)            ;; needed by consult-line to detect isearch
         ;; Minibuffer history
         :map minibuffer-local-map
         ("M-s" . consult-history)                 ;; orig. next-matching-history-element
         ("M-r" . consult-history))                ;; orig. previous-matching-history-element

  ;; The :init configuration is always executed (Not lazy)
  :init

  ;; Tweak the register preview for `consult-register-load',
  ;; `consult-register-store' and the built-in commands.  This improves the
  ;; register formatting, adds thin separator lines, register sorting and hides
  ;; the window mode line.
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)

  ;; Use Consult to select xref locations with preview
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)

  ;; Configure other variables and modes in the :config section,
  ;; after lazily loading the package.
  :config

  ;; Optionally configure preview. The default value
  ;; is 'any, such that any key triggers the preview.
  ;; (setq consult-preview-key 'any)
  ;; (setq consult-preview-key "M-.")
  ;; (setq consult-preview-key '("S-<down>" "S-<up>"))
  ;; For some commands and buffer sources it is useful to configure the
  ;; :preview-key on a per-command basis using the `consult-customize' macro.
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   ;; :preview-key "M-."
   :preview-key '(:debounce 0.4 any))

  ;; Optionally configure the narrowing key.
  ;; Both < and C-+ work reasonably well.
  (setq consult-narrow-key "<") ;; "C-+"

  ;; Optionally make narrowing help available in the minibuffer.
  ;; You may want to use `embark-prefix-help-command' or which-key instead.
  ;; (keymap-set consult-narrow-map (concat consult-narrow-key " ?") #'consult-narrow-help)
  )


;; The undo-fu package is a lightweight wrapper around Emacs' built-in undo
;; system, providing more convenient undo/redo functionality.
(use-package undo-fu
  :commands (undo-fu-only-undo
             undo-fu-only-redo
             undo-fu-only-redo-all
             undo-fu-disable-checkpoint)
  :init
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z") 'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") 'undo-fu-only-redo))

;; The undo-fu-session package complements undo-fu by enabling the saving
;; and restoration of undo history across Emacs sessions, even after restarting.
(use-package undo-fu-session
  :init
  (undo-fu-session-global-mode 1))


(let ((inhibit-redisplay t))
  ;; Disable all active themes
  (mapc #'disable-theme custom-enabled-themes)
  ;; Load the built-in theme
  (load-theme 'modus-operandi t))


;; Give Emacs tab-bar a style similar to Vim's
(use-package vim-tab-bar
  :init
  (vim-tab-bar-mode 1))

  ;;; Recently opened files as side-by-side tabs (built-in tab-line)

  (defvar bhm/tab-line-max-files 12
  "Number of recently visited file buffers to show as tabs.")

  (defvar bhm/tab-line-sort-by-name t
  "When non-nil, show the tabs in alphabetical order so they stay put.
  When nil, show the most recently visited file first.")

  (defun bhm/tab-line-recent-file-buffers ()
  "Return the most recently visited file buffers for the tab line.
  `buffer-list' is ordered from most to least recently selected, so
  the first few file-visiting buffers are the recent ones."
  (let* ((files (seq-filter #'buffer-file-name (buffer-list)))
  (recent (seq-take files bhm/tab-line-max-files)))
  (if bhm/tab-line-sort-by-name
  (sort recent (lambda (a b)
  (string< (buffer-name a) (buffer-name b))))
  recent)))

  (use-package tab-line
  :straight nil
  :init
  (setq tab-line-tabs-function #'bhm/tab-line-recent-file-buffers)
  ;; The x on a tab kills the buffer, which removes the tab.
  (setq tab-line-close-tab-function #'kill-buffer)
  ;; Hide the + button. It is not needed for file tabs.
  (setq tab-line-new-button-show nil)
  :config
  ;; No tab line in these special buffers.
  (dolist (mode '(treemacs-mode dashboard-mode pdf-view-mode))
  (add-to-list 'tab-line-exclude-modes mode))
  (global-tab-line-mode 1)
  ;; C-x <left> and C-x <right> now step through the tabs.
  (global-set-key [remap previous-buffer] #'tab-line-switch-to-prev-tab)
  (global-set-key [remap next-buffer] #'tab-line-switch-to-next-tab))



;; perspective.el keeps live objects in frame parameters.  A session
;; file cannot hold them, so do not save or restore them.
(require 'frameset)
(dolist (param '(persp--hash persp--curr persp--last
                             persp--recursive persp--modestring))
  (setf (alist-get param frameset-filter-alist) :never))


;; The easysession Emacs package is a session manager for Emacs that can persist
;; and restore file editing buffers, indirect buffers/clones, Dired buffers,
;; windows/splits, the built-in tab-bar (including tabs, their buffers, and
;; windows), and Emacs frames. It offers a convenient and effortless way to
;; manage Emacs editing sessions and utilizes built-in Emacs functions to
;; persist and restore frames.

(use-package easysession
  ;; ':demand t' ensures the package is loaded immediately upon startup
  :demand t

  :config
  ;; Key mappings
  (global-set-key (kbd "C-c sl") #'easysession-switch-to) ; Load session
  (global-set-key (kbd "C-c ss") #'easysession-save) ; Save session
  (global-set-key (kbd "C-c sL") #'easysession-switch-to-and-restore-geometry)
  (global-set-key (kbd "C-c sr") #'easysession-rename)
  (global-set-key (kbd "C-c sR") #'easysession-reset)
  (global-set-key (kbd "C-c su") #'easysession-unload)
  (global-set-key (kbd "C-c sd") #'easysession-delete)

  ;; Save every 10 minutes
  (setq easysession-save-interval (* 10 60))

  ;; Save the current session when using `easysession-switch-to'
  (setq easysession-switch-to-save-session t)

  ;; Do not exclude the current session when switching sessions
  (setq easysession-switch-to-exclude-current nil)

  ;; Display the active session name in the mode-line lighter.
  ;; (setq easysession-save-mode-lighter-show-session-name t)

  ;; Optionally, the session name can be shown in the modeline info area:
  ;; (setq easysession-mode-line-misc-info t)
  ;; non-nil: Make `easysession-setup' load the session automatically.
  ;; (nil: session is not loaded automatically; the user can load it manually.)
  (setq easysession-setup-load-session t)

  ;; The `easysession-setup' function adds hooks:
  ;; - To enable automatic session loading during `emacs-startup-hook', or
  ;;   `server-after-make-frame-hook' when running in daemon mode.
  ;; - To save the session at regular intervals, and when Emacs exits.
  ;; [gui-guard 2026-11-29] Sessions are loaded and saved only in GUI Emacs.
  ;; A frame layout saved from a terminal session broke the next GUI start,
  ;; and a GUI layout does not fit in a terminal frame.
  (when (display-graphic-p)
    (easysession-setup)))

;; The markdown-mode package provides a major mode for Emacs for syntax
;; highlighting, editing commands, and preview support for Markdown documents.
;; It supports core Markdown syntax as well as extensions like GitHub Flavored
;; Markdown (GFM).
(use-package markdown-mode
  :commands (gfm-mode
             gfm-view-mode
             markdown-mode
             markdown-view-mode)
  :mode (("\\.markdown\\'" . markdown-mode)
         ("\\.md\\'" . markdown-mode)
         ("README\\.md\\'" . gfm-mode))
  :bind
  (:map markdown-mode-map
        ("C-c C-e" . markdown-do)))

;; Automatically generate a table of contents when editing Markdown files
(use-package markdown-toc
  :commands (markdown-toc-generate-toc
             markdown-toc-generate-or-refresh-toc
             markdown-toc-delete-toc
             markdown-toc--toc-already-present-p)
  :init
  (setq markdown-toc-header-toc-title "**Table of Contents**"))


(use-package kirigami
  :commands (kirigami-open-fold
             kirigami-open-fold-rec
             kirigami-close-fold
             kirigami-toggle-fold
             kirigami-open-folds
             kirigami-close-folds-except-current
             kirigami-close-folds)

  :bind
  (("C-c z o" . kirigami-open-fold)      ; Open fold at point
   ("C-c z O" . kirigami-open-fold-rec)  ; Open fold recursively
   ("C-c z r" . kirigami-open-folds)     ; Open all folds
   ("C-c z c" . kirigami-close-fold)     ; Close fold at point
   ("C-c z m" . kirigami-close-folds)    ; Close all folds
   ("C-c z a" . kirigami-toggle-fold))   ; Toggle fold at point

  :init
  (kirigami-global-mode 1))

;; Uncomment the following if you are an `evil-mode' user:
;; (with-eval-after-load 'evil
;;   (define-key evil-normal-state-map "zo" 'kirigami-open-fold)
;;   (define-key evil-normal-state-map "zO" 'kirigami-open-fold-rec)
;;   (define-key evil-normal-state-map "zc" 'kirigami-close-fold)
;;   (define-key evil-normal-state-map "za" 'kirigami-toggle-fold)
;;   (define-key evil-normal-state-map "zr" 'kirigami-open-folds)
;;   (define-key evil-normal-state-map "zm" 'kirigami-close-folds))


;; The built-in outline-minor-mode provides structured code folding in modes
;; such as Emacs Lisp and Python, allowing users to collapse and expand sections
;; based on headings or indentation levels. This feature enhances navigation and
;; improves the management of large files with hierarchical structures.
(use-package outline
  :straight nil
  :commands outline-minor-mode
  :hook
  (;; Use " ▼" instead of the default ellipsis "..." for folded text to make
   ;; folds more visually distinctive and readable.
   (outline-minor-mode
    .
    (lambda()
      (let* ((display-table (or buffer-display-table (make-display-table)))
             (face-offset (* (face-id 'shadow) (ash 1 22)))
             (value (vconcat (mapcar (lambda (c) (+ face-offset c)) " ▼"))))
        (set-display-table-slot display-table 'selective-display value)
        (setq buffer-display-table display-table))))))

;; Enable the mode
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)
(add-hook 'lisp-mode-hook #'outline-minor-mode)
(add-hook 'conf-mode-hook #'outline-minor-mode)
(add-hook 'markdown-mode-hook #'outline-minor-mode)
(add-hook 'diff-mode-hook #'outline-minor-mode)

(add-hook 'c-mode-hook #'hs-minor-mode)
(add-hook 'c++-mode-hook #'hs-minor-mode)
(add-hook 'java-mode-hook #'hs-minor-mode)
(add-hook 'sh-mode-hook #'hs-minor-mode)
(add-hook 'html-mode-hook #'hs-minor-mode)


;; The outline-indent Emacs package provides a minor mode that enables code
;; folding based on indentation levels.
;; In addition to code folding, outline-indent allows:
;; - Moving indented blocks up and down
;; - Indenting/unindenting to adjust indentation levels
;; - Inserting a new line with the same indentation level as the current line
;; - Move backward/forward to the indentation level of the current line
;; - and other features.
(use-package outline-indent
  :commands outline-indent-minor-mode
  :init
  (setq outline-indent-ellipsis " ▼"))

;; Python
(add-hook 'python-mode-hook #'outline-indent-minor-mode)
(add-hook 'python-ts-mode-hook #'outline-indent-minor-mode)

;; Yaml
(add-hook 'yaml-mode-hook #'outline-indent-minor-mode)
(add-hook 'yaml-ts-mode-hook #'outline-indent-minor-mode)

;; Haskell
(add-hook 'haskell-mode-hook #'outline-indent-minor-mode)


;; Intelligent code folding by using the structural understanding of the
;; built-in tree-sitter parser. Unlike traditional folding methods that rely on
;; regular expressions or indentation, treesit-fold uses the actual syntax tree
;; of the code to accurately identify foldable regions such as functions,
;; classes, comments, and documentation strings. This allows for faster and more
;; precise folding behavior that respects the grammar of the programming
;; language, ensuring that fold boundaries are always syntactically correct even
;; in complex or nested code structures.
(use-package treesit-fold
  :commands (treesit-fold-close
             treesit-fold-close-all
             treesit-fold-open
             treesit-fold-toggle
             treesit-fold-open-all
             treesit-fold-mode
             global-treesit-fold-mode
             treesit-fold-open-recursively
             treesit-fold-line-comment-mode)

  :init
  (setq treesit-fold-line-count-show t)
  (setq treesit-fold-line-count-format " ▼")

  :config
  (set-face-attribute 'treesit-fold-replacement-face nil
                      :foreground "#808080"
                      :box nil
                      :weight 'bold))

;; A few examples
(add-hook 'c-ts-mode-hook #'treesit-fold-mode)
(add-hook 'c++-ts-mode-hook #'treesit-fold-mode)
(add-hook 'php-ts-mode-hook #'treesit-fold-mode)
(add-hook 'css-ts-mode-hook #'treesit-fold-mode)
(add-hook 'html-ts-mode-hook #'treesit-fold-mode)
(add-hook 'bash-ts-mode-hook #'treesit-fold-mode)

;; Apheleia is an Emacs package designed to run code formatters (e.g., Shfmt,
;; Black and Prettier) asynchronously without disrupting the cursor position.
(use-package apheleia
  :commands (apheleia-mode
             apheleia-global-mode)
  :hook ((prog-mode . apheleia-mode)))


(use-package dumb-jump
  :commands dumb-jump-xref-activate
  :init
  ;; Register `dumb-jump' as an xref backend so it integrates with
  ;; `xref-find-definitions'. A priority of 80 ensures it is used only when no
  ;; more specific backend is available.
  (with-eval-after-load 'xref
    (add-hook 'xref-backend-functions #'dumb-jump-xref-activate 80))

  (setq dumb-jump-aggressive nil)
  ;; (setq dumb-jump-quiet t)

  ;; Number of seconds a rg/grep/find command can take before being warned to
  ;; use ag and config.
  (setq dumb-jump-max-find-time 3)

  ;; Use `completing-read' so that selection of jump targets integrates with the
  ;; active completion framework (e.g., Vertico, Ivy, Helm, Icomplete),
  ;; providing a consistent minibuffer-based interface whenever multiple
  ;; definitions are found.
  (setq dumb-jump-selector 'completing-read)

  :config
  ;; If ripgrep is available, force `dumb-jump' to use it because it is
  ;; significantly faster and more accurate than the default searchers (grep,
  ;; ag, etc.).
  (when (executable-find "rg")
    (setq dumb-jump-force-searcher 'rg)
    (setq dumb-jump-prefer-searcher 'rg)))


;; The official collection of snippets for yasnippet.
(use-package yasnippet-snippets)

;; YASnippet is a template system designed that enhances text editing by
;; enabling users to define and use snippets. When a user types a short
;; abbreviation, YASnippet automatically expands it into a full template, which
;; can include placeholders, fields, and dynamic content.
(use-package yasnippet
  :after yasnippet-snippets
  :init
  (setq yas-also-auto-indent-first-line t)  ; Indent first line of snippet
  (setq yas-also-indent-empty-lines t)
  (setq yas-snippet-revival nil)  ; Setting this to t causes issues with undo
  (setq yas-wrap-around-region nil) ; Do not wrap region when expanding snippets
  (setq yas-indent-line 'fixed) ; Do not auto-indent snippet content
  ;; (setq yas-triggers-in-field nil)  ; Disable nested snippet expansion
  ;; (setq yas-prompt-functions '(yas-no-prompt))  ; No prompt for snippet choices

  ;; Suppress verbose messages
  (setq yas-verbosity 0)

  (yas-global-mode 1))



;; The stripspace Emacs package provides stripspace-local-mode, a minor mode
;; that automatically removes trailing whitespace and blank lines at the end of
;; the buffer when saving.
(use-package stripspace
  :commands stripspace-local-mode

  ;; Enable for prog-mode-hook, text-mode-hook, conf-mode-hook
  :hook ((prog-mode . stripspace-local-mode)
         (text-mode . stripspace-local-mode)
         (conf-mode . stripspace-local-mode))

  :init
  ;; The `stripspace-only-if-initially-clean' option:
  ;; - nil to always delete trailing whitespace.
  ;; - Non-nil to only delete whitespace when the buffer is clean initially.
  ;; (The initial cleanliness check is performed when `stripspace-local-mode'
  ;; is enabled.)
  (setq stripspace-only-if-initially-clean nil)

  ;; Enabling `stripspace-restore-column' preserves the cursor's column position
  ;; even after stripping spaces. This is useful in scenarios where you add
  ;; extra spaces and then save the file. Although the spaces are removed in the
  ;; saved file, the cursor remains in the same position, ensuring a consistent
  ;; editing experience without affecting cursor placement.
  (setq stripspace-restore-column t))


(use-package diff-hl
  :commands (diff-hl-mode
             global-diff-hl-mode)
  :hook (prog-mode . diff-hl-mode)
  :init
  (setq diff-hl-flydiff-delay 0.4)  ; Faster
  (setq diff-hl-show-staged-changes nil)  ; Realtime feedback
  (setq diff-hl-update-async t)  ; Do not block Emacs
  (setq diff-hl-global-modes '(not pdf-view-mode image-mode)))



;; Configuration for jupyter.el (not ein)
(use-package jupyter
  :straight t
  :config
  ;; Set direct path to jupyter executable
  (setq jupyter-executable "/opt/local/bin/jupyter-3.12")

  ;; Set runtime directory if needed
  (setq jupyter-runtime-directory "~/.local/share/jupyter/runtime")

  ;; Make sure Emacs can find the MacPorts bin directory
  (setenv "PATH" (concat (getenv "PATH") ":/opt/local/bin"))
  (setq exec-path (append exec-path '("/opt/local/bin")))

  ;; Optional: Default kernel for new notebooks
  (setq jupyter-default-kernel 'mp312)

  ;; Optional: Configure default command line arguments
  (setq jupyter-server-args '("--no-browser"))
  )

;; If you're using org-mode with jupyter
(with-eval-after-load 'org
  (require 'jupyter)
  (add-to-list 'org-babel-load-languages '(jupyter . t))
  (org-babel-do-load-languages 'org-babel-load-languages org-babel-load-languages)

  ;; Use the correct Python kernel for org-babel
  (setq org-babel-default-header-args:jupyter-python
        '((:kernel . "mp312")
          (:async . "yes")))
  )



;; Org mode is a major mode designed for organizing notes, planning, task
;; management, and authoring documents using plain text with a simple and
;; expressive markup syntax. It supports hierarchical outlines, TODO lists,
;; scheduling, deadlines, time tracking, and exporting to multiple formats
;; including HTML, LaTeX, PDF, and Markdown.
(use-package org
  :commands (org-mode org-version)
  :mode
  ("\\.org\\'" . org-mode)
  :config
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((python . t)
     ;; Add any other languages you want to use
     (emacs-lisp . t)
     (julia . t)
     (latex . t)
     (R . t)
     ;; Use GraphViz for flow diagrams
     (dot . t)
     (shell . t)
     (jupyter . t)
     ))
  :init
  (setq org-hide-leading-stars t)
  (setq org-startup-indented t)
  (setq org-adapt-indentation nil)
  (setq org-edit-src-content-indentation 0)
  ;; (setq org-fontify-done-headline t)
  ;; (setq org-fontify-todo-headline t)
  ;; (setq org-fontify-whole-heading-line t)
  ;; (setq org-fontify-quote-and-verse-blocks t)
  (setq org-startup-truncated t))


;; --- Org pretty rendering: hide markers + org-modern ---
(setq
 org-hide-emphasis-markers t  ; *bold* shows as bold, no stars
 org-pretty-entities t        ; \alpha shows as α, etc.
 org-hide-leading-stars t     ; hide extra * in headlines
 org-startup-indented t       ; indent headlines
 org-startup-with-inline-images t)

;; org-modern: Notion-like headlines, checkboxes, lists
(use-package org-modern
  :ensure t
  :hook
  (org-mode . org-modern-mode)
  (org-agenda-finalize . org-modern-agenda)
  :custom
  (org-modern-hide-stars nil)      ; keep nil if you use org-hide-leading-stars
  (org-modern-checkbox nil)        ; pretty checkboxes - set to nil if you prefer plain [ ]
  (org-modern-table nil)           ; pretty tables
  :config
  ;; Add extra styling (optional but recommended)
  (setq org-modern-star '("◉" "○" "✸" "✿" "✤" "✜" "◆" "▶")
        org-modern-list '((?- . "•")
                          (?+ . "‣")
                          (?* . "⁃"))
        org-ellipsis " ▾ "))



(use-package org-appear
  :commands org-appear-mode
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autolinks t)
  (org-appear-autoemphasis t))

;; Set up the Language Server Protocol (LSP) servers using Eglot.
(use-package eglot
  :straight nil
  :commands (eglot-ensure
             eglot-format-buffer))

;; Configure Eglot to enable or disable certain options for the pylsp server
;; in Python development. (Note that a third-party tool,
;; https://github.com/python-lsp/python-lsp-server, must be installed),
(add-hook 'python-mode-hook #'eglot-ensure)
(add-hook 'python-ts-mode-hook #'eglot-ensure)
(setq-default eglot-workspace-configuration
              `(:pylsp (:plugins
                        (;; Fix imports and syntax using `eglot-format-buffer`
                         :isort (:enabled t)
                         :autopep8 (:enabled t)

                         ;; Syntax checkers (works with Flymake)
                         :pylint (:enabled t)
                         :pycodestyle (:enabled t)
                         :flake8 (:enabled t)
                         :pyflakes (:enabled t)
                         :pydocstyle (:enabled t)
                         :mccabe (:enabled t)

                         :yapf (:enabled :json-false)
                         :rope_autoimport (:enabled :json-false)))))





;; A file and project explorer for Emacs that displays a structured tree
;; layout, similar to file browsers in modern IDEs. It functions as a sidebar
;; in the left window, providing a persistent view of files, projects, and
;; other elements.
(use-package treemacs
  :straight nil
  :commands (treemacs
             treemacs-select-window
             treemacs-delete-other-windows
             treemacs-select-directory
             treemacs-bookmark
             treemacs-find-file
             treemacs-find-tag)

  :bind
  (:map global-map
        ("M-0"       . treemacs-select-window)
        ("C-x t 1"   . treemacs-delete-other-windows)
        ("C-x t t"   . treemacs)
        ("C-x t d"   . treemacs-select-directory)
        ("C-x t B"   . treemacs-bookmark)
        ("C-x t C-t" . treemacs-find-file)
        ("C-x t M-t" . treemacs-find-tag))

  :init
  (with-eval-after-load 'winum
    (define-key winum-keymap (kbd "M-0") #'treemacs-select-window))

  :config
  (setq treemacs-collapse-dirs                   (if treemacs-python-executable 3 0)
        treemacs-deferred-git-apply-delay        0.5
        treemacs-directory-name-transformer      #'identity
        treemacs-display-in-side-window          t
        treemacs-eldoc-display                   'simple
        treemacs-file-event-delay                2000
        treemacs-file-extension-regex            treemacs-last-period-regex-value
        treemacs-file-follow-delay               0.2
        treemacs-file-name-transformer           #'identity
        treemacs-follow-after-init               t
        treemacs-expand-after-init               t
        treemacs-find-workspace-method           'find-for-file-or-pick-first
        treemacs-git-command-pipe                ""
        treemacs-goto-tag-strategy               'refetch-index
        treemacs-header-scroll-indicators        '(nil . "^^^^^^")
        treemacs-hide-dot-git-directory          t
        treemacs-indentation                     2
        treemacs-indentation-string              " "
        treemacs-is-never-other-window           nil
        treemacs-max-git-entries                 5000
        treemacs-missing-project-action          'ask
        treemacs-move-files-by-mouse-dragging    t
        treemacs-move-forward-on-expand          nil
        treemacs-no-png-images                   nil
        treemacs-no-delete-other-windows         t
        treemacs-project-follow-cleanup          nil
        treemacs-persist-file                    (expand-file-name ".cache/treemacs-persist" user-emacs-directory)
        treemacs-position                        'left
        treemacs-read-string-input               'from-child-frame
        treemacs-recenter-distance               0.1
        treemacs-recenter-after-file-follow      nil
        treemacs-recenter-after-tag-follow       nil
        treemacs-recenter-after-project-jump     'always
        treemacs-recenter-after-project-expand   'on-distance
        treemacs-litter-directories              '("/node_modules" "/.venv" "/.cask")
        treemacs-project-follow-into-home        nil
        treemacs-show-cursor                     nil
        treemacs-show-hidden-files               t
        treemacs-silent-filewatch                nil
        treemacs-silent-refresh                  nil
        treemacs-sorting                         'alphabetic-asc
        treemacs-select-when-already-in-treemacs 'move-back
        treemacs-space-between-root-nodes        t
        treemacs-tag-follow-cleanup              t
        treemacs-tag-follow-delay                1.5
        treemacs-text-scale                      nil
        treemacs-user-mode-line-format           nil
        treemacs-user-header-line-format         nil
        treemacs-wide-toggle-width               70
        treemacs-width                           35
        treemacs-width-increment                 1
        treemacs-width-is-initially-locked       t
        treemacs-workspace-switch-cleanup        nil)

  ;; The default width and height of the icons is 22 pixels. If you are
  ;; using a Hi-DPI display, uncomment this to double the icon size.
  ;; (treemacs-resize-icons 44)

  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-fringe-indicator-mode 'always)

  ;;(when treemacs-python-executable
  ;;  (treemacs-git-commit-diff-mode t))

  (pcase (cons (not (null (executable-find "git")))
               (not (null treemacs-python-executable)))
    (`(t . t)
     (treemacs-git-mode 'deferred))
    (`(t . _)
     (treemacs-git-mode 'simple)))

  (treemacs-hide-gitignored-files-mode nil))

;; (use-package treemacs-evil
;;   :after (treemacs evil))
;;
;; (use-package treemacs-icons-dired
;;   :hook (dired-mode . treemacs-icons-dired-enable-once))
;;
;; (use-package treemacs-tab-bar  ; treemacs-tab-bar if you use tab-bar-mode
;;   :after (treemacs)
;;   :config (treemacs-set-scope-type 'Tabs))
;;
;; (treemacs-start-on-boot)


(use-package buffer-terminator
  :init
  ;; Enable/Disable verbose mode to log buffer cleanup events
  (setq buffer-terminator-verbose nil)

  ;; Set the inactivity timeout (in seconds) after which buffers are considered
  ;; inactive (default is 30 minutes):
  (setq buffer-terminator-inactivity-timeout (* 30 60)) ; 30 minutes

  ;; Define how frequently the cleanup process should run (default is every 10
  ;; minutes):
  (setq buffer-terminator-interval (* 10 60)) ; 10 minutes

  (buffer-terminator-mode 1))





;; Helpful is an alternative to the built-in Emacs help that provides much more
;; contextual information.
(use-package helpful
  :commands (helpful-callable
             helpful-variable
             helpful-key
             helpful-command
             helpful-at-point
             helpful-function)
  :bind
  ([remap describe-command] . helpful-command)
  ([remap describe-function] . helpful-callable)
  ([remap describe-key] . helpful-key)
  ([remap describe-symbol] . helpful-symbol)
  ([remap describe-variable] . helpful-variable)
  :init
  (setq helpful-max-buffers 7))



(use-package avy
  :commands (avy-goto-char
             avy-goto-char-2
             avy-next)
  :init
  (global-set-key (kbd "C-'") 'avy-goto-char-2))



(use-package bufferfile
  :commands (bufferfile-copy
             bufferfile-rename
             bufferfile-delete)
  :init
  ;; If non-nil, display messages during file renaming operations
  (setq bufferfile-verbose nil)

  ;; If non-nil, enable using version control (VC) when available
  (setq bufferfile-use-vc nil)

  ;; Specifies the action taken after deleting a file and killing its buffer.
  (setq bufferfile-delete-switch-to 'parent-directory))



;; Enables automatic indentation of code while typing
(use-package aggressive-indent
  :commands aggressive-indent-mode
  :hook
  (emacs-lisp-mode . aggressive-indent-mode))

;; Highlights function and variable definitions in Emacs Lisp mode
(use-package highlight-defined
  :commands highlight-defined-mode
  :hook
  (emacs-lisp-mode . highlight-defined-mode))



;; Prevent parenthesis imbalance
(use-package paredit
  :commands paredit-mode
  :hook
  (emacs-lisp-mode . paredit-mode)
  :config
  (define-key paredit-mode-map (kbd "RET") nil))

;; For paredit+Evil mode users: enhances paredit with Evil mode compatibility
;; --------------------------------------------------------------------------
;; (use-package enhanced-evil-paredit
;;   :commands enhanced-evil-paredit-mode
;;   :hook
;;   (paredit-mode . enhanced-evil-paredit-mode))

;; Displays visible indicators for page breaks
(use-package page-break-lines
  :commands (page-break-lines-mode
             global-page-break-lines-mode)
  :hook
  (emacs-lisp-mode . page-break-lines-mode))

;; Provides functions to find references to functions, macros, variables,
;; special forms, and symbols in Emacs Lisp
(use-package elisp-refs
  :commands (elisp-refs-function
             elisp-refs-macro
             elisp-refs-variable
             elisp-refs-special
             elisp-refs-symbol))


;; Set the default font to DejaVu Sans Mono with specific size and weight
                                        ; (set-face-attribute 'default nil
                                        ;                     :height 130 :weight 'normal :family "Arial")


;; This is safe at startup - fixed-pitch always exists
(set-face-attribute 'fixed-pitch nil :family "Consolas" :height 110)
(set-face-attribute 'variable-pitch nil :family "Arial" :height 110)

;; This must wait until org is loaded
(with-eval-after-load 'org-faces
  (set-face-attribute 'org-table nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-code nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-verbatim nil :inherit 'fixed-pitch))



(use-package persist-text-scale
  :init
  (setq text-scale-mode-step 1.07)
  (persist-text-scale-mode 1))




;;;; Spelling
;; Set the ispell program name to aspell
;; (switching to aspell will generally offer better performance than ispell.)
(setq ispell-program-name "aspell")

;; Set the global default dictionary for the Ispell process.
(setq ispell-dictionary "en_US")

;; Reduce unnecessary messages when checking individual words.
(setq ispell-quietly t)


;; Configure Aspell's suggestion mode to "ultra", which favors very close
;; spelling and phonetic matches when generating suggestions.
(setq ispell-extra-args '("--sug-mode=ultra"))


(defun my-flyspell-prog-mode (&rest _args)
  "Enable `flyspell-prog-mode' with buffer-local Aspell arguments."
  ;; The --run-together flag instructs Aspell to accept words formed by
  ;; combining two or more valid dictionary words without spaces, treating the
  ;; resulting string as valid.
  ;;
  ;; This is excellent for source code. Code is heavily populated with
  ;; compound variable names and technical terms (e.g., filepath, buffername,
  ;; checkbox).
  ;; URL: https://www.jamescherti.com/emacs-spell-checker-flyspell-ispell-aspell/
  (make-local-variable 'ispell-extra-args)
  (dolist (item '("--run-together"
                  ;; "--ignore=2"
                  ;; "--run-together-min=3"
                  ;; "--run-together-limit=4"
                  ;; "--camel-case"
                  ))
    (add-to-list 'ispell-extra-args item))
  (flyspell-prog-mode))



;; The flyspell package is a built-in Emacs minor mode that provides on-the-fly
;; spell checking. It highlights misspelled words as you type, offering
;; interactive corrections.
;; URL: https://www.jamescherti.com/emacs-spell-checker-flyspell-ispell-aspell/
(defun my-flyspell-enable-appropriate-mode ()
  "Enable the appropriate Flyspell mode based on the current major mode."
  (if (or (derived-mode-p 'conf-mode)
          (derived-mode-p 'yaml-mode)
          (derived-mode-p 'yaml-ts-mode)
          (derived-mode-p 'ansible-mode)
          (derived-mode-p 'nxml-mode)
          (derived-mode-p 'sgml-mode))
      (my-flyspell-prog-mode)
    (flyspell-mode 1)))

(add-hook 'prog-mode-hook #'my-flyspell-prog-mode)
(add-hook 'conf-mode-hook #'my-flyspell-enable-appropriate-mode)
(add-hook 'text-mode-hook #'my-flyspell-enable-appropriate-mode)


;;; Meta on Alt in terminal frames (emacs -nw, emacsclient -t)

;; kkp turns on the Kitty Keyboard Protocol in terminals that support it
;; (kitty, Ghostty, WezTerm, iTerm2, Alacritty, foot). The terminal then
;; reports Alt as a true modifier, so M-<key> chords arrive unambiguously.
(use-package kkp
:straight t
:config
(global-kkp-mode 1))

;; Fallback for terminals without the protocol. Emacs reads ESC <key> as
;; M-<key>. This hook only confirms that the terminal frame is set up and
;; gives you one place to add terminal-specific fixes later.
(defun bhm/tty-meta-setup ()
"Report whether the Kitty Keyboard Protocol is active in this terminal."
(unless (display-graphic-p)
(when (fboundp 'kkp-status)
(message "Terminal frame ready. Run M-x kkp-status to check Alt support."))))

(add-hook 'tty-setup-hook #'bhm/tty-meta-setup)





;;; Enable automatic insertion and management of matching pairs of characters
;;; (e.g., (), {}, "") globally using `electric-pair-mode'.
(use-package elec-pair
  :straight nil
  :init
  (electric-pair-mode 1))

;; Set the fringes to match the pixel height of a character. This ensures the
;; fringe is wide enough, scaling dynamically with the current font size.
(fringe-mode (frame-char-width))

;; When Delete Selection mode is enabled, typed text replaces the selection
;; if the selection is active.
(delete-selection-mode 1)

;; Display the current line and column numbers in the mode line
(setq line-number-mode t)
(setq column-number-mode t)
(setq mode-line-position-column-line-format '("%l:%C"))

;; Display of line numbers in the buffer:
;; Read: https://www.jamescherti.com/emacs-display-line-numbers-mode-performance/
(setq-default display-line-numbers-type 'relative)
(dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
  (add-hook hook #'display-line-numbers-mode))

;; Set the maximum level of syntax highlighting for Tree-sitter modes
(setq treesit-font-lock-level 4)

(use-package which-key
  :straight nil
  :init
  (setq which-key-idle-delay 1.5)
  (setq which-key-idle-secondary-delay 0.25)
  (setq which-key-add-column-padding 1)
  (setq which-key-max-description-length 40)
  (which-key-mode 1))

(unless (and (eq window-system 'mac)
             (bound-and-true-p mac-carbon-version-string))
  ;; Enables `pixel-scroll-precision-mode' on all operating systems and Emacs
  ;; versions, except for emacs-mac.
  ;;
  ;; Enabling `pixel-scroll-precision-mode' is unnecessary with emacs-mac, as
  ;; this version of Emacs natively supports smooth scrolling.
  ;; https://bitbucket.org/mituharu/emacs-mac/commits/65c6c96f27afa446df6f9d8eff63f9cc012cc738
  (setq pixel-scroll-precision-use-momentum nil) ; Precise/smoother scrolling
  (pixel-scroll-precision-mode 1))

;; Display the time in the modeline
(display-time-mode 1)

;; Paren match highlighting
(show-paren-mode 1)

;; Track changes in the window configuration, allowing undoing actions such as
;; closing windows.
(setq winner-boring-buffers '("*Completions*"
                              "*Minibuf-0*"
                              "*Minibuf-1*"
                              "*Minibuf-2*"
                              "*Minibuf-3*"
                              "*Minibuf-4*"
                              "*Compile-Log*"
                              "*inferior-lisp*"
                              "*Fuzzy Completions*"
                              "*Apropos*"
                              "*Help*"
                              "*cvs*"
                              "*Buffer List*"
                              "*Ibuffer*"
                              "*esh command on file*"))
(winner-mode 1)

(setq uniquify-buffer-name-style 'reverse)
(setq uniquify-separator "•")
(setq uniquify-after-kill-buffer-p t)

;; Window dividers separate windows visually. Window dividers are bars that can
;; be dragged with the mouse, thus allowing you to easily resize adjacent
;; windows.
;; https://www.gnu.org/software/emacs/manual/html_node/emacs/Window-Dividers.html
(window-divider-mode 1)

;; Constrain vertical cursor movement to lines within the buffer
(setq dired-movement-style 'bounded-files)

;; Dired buffers: Automatically hide file details (permissions, size,
;; modification date, etc.) and all the files in the `dired-omit-files' regular
;; expression for a cleaner display.
(add-hook 'dired-mode-hook #'dired-hide-details-mode)

;; Hide files from dired
(setq dired-omit-files (concat "\\`[.]\\'"
                               "\\|\\(?:\\.js\\)?\\.meta\\'"
                               "\\|\\.\\(?:elc\\|a\\|o\\|pyc\\|pyo\\|swp\\|class\\)\\'"
                               "\\|^\\.DS_Store\\'"
                               "\\|^\\.\\(?:svn\\|git\\)\\'"
                               "\\|^\\.ccls-cache\\'"
                               "\\|^__pycache__\\'"
                               "\\|^\\.project\\(?:ile\\)?\\'"
                               "\\|^flycheck_.*"
                               "\\|^flymake_.*"))
(add-hook 'dired-mode-hook #'dired-omit-mode)

;; dired: Group directories first
(with-eval-after-load 'dired
  (let ((args "--group-directories-first -ahlv"))
    (when (or (eq system-type 'darwin) (eq system-type 'berkeley-unix))
      (if-let* ((gls (executable-find "gls")))
          (setq insert-directory-program gls)
        (setq args nil)))
    (when args
      (setq dired-listing-switches args))))

;; Enables visual indication of minibuffer recursion depth after initialization.
(minibuffer-depth-indicate-mode 1)

;; Configure Emacs to ask for confirmation before exiting
(setq confirm-kill-emacs 'y-or-n-p)

;; Enabled backups save your changes to a file intermittently
(setq make-backup-files t)
(setq vc-make-backup-files t)
(setq kept-old-versions 10)
(setq kept-new-versions 10)

;; When tooltip-mode is enabled, certain UI elements (e.g., help text,
;; mouse-hover hints) will appear as native system tooltips (pop-up windows),
;; rather than as echo area messages. This is useful in graphical Emacs sessions
;; where tooltips can appear near the cursor.
(setq tooltip-hide-delay 20)    ; Time in seconds before a tooltip disappears (default: 10)
(setq tooltip-delay 0.4)        ; Delay before showing a tooltip after mouse hover (default: 0.7)
(setq tooltip-short-delay 0.08) ; Delay before showing a short tooltip (Default: 0.1)
(tooltip-mode 1)

;; Keep unmodified buffers A/B/C at session end
(setq ediff-keep-variants t)

;; Automatically apply verified, safe file-local variables. This eliminates
;; confirmation prompts when loading files, while ensuring that unauthorized or
;; risky configurations are silently ignored.
(setq enable-local-variables :safe)



;; Support for Git files (.gitconfig, .gitignore, .gitattributes...)
(use-package git-modes
  :commands (gitattributes-mode
             gitconfig-mode
             gitignore-mode)
  :mode (("/\\.gitignore\\'" . gitignore-mode)
         ("/info/exclude\\'" . gitignore-mode)
         ("/git/ignore\\'" . gitignore-mode)

         ("/\\.gitconfig\\'" . gitconfig-mode)
         ("/\\.git/config\\'" . gitconfig-mode)
         ("/modules/.*/config\\'" . gitconfig-mode)
         ("/git/config\\'" . gitconfig-mode)
         ("/\\.gitmodules\\'" . gitconfig-mode)
         ("/etc/gitconfig\\'" . gitconfig-mode)

         ("/\\.gitattributes\\'" . gitattributes-mode)
         ("/info/attributes\\'" . gitattributes-mode)
         ("/git/attributes\\'" . gitattributes-mode)))

;; Configure built-in sgml-mode to automatically enable
;; `sgml-electric-tag-pair-mode' in `html-mode' and `mhtml-mode', providing
;; automatic insertion of matching closing tags.
(use-package sgml-mode
  :straight nil
  :commands (sgml-mode sgml-electric-tag-pair-mode)
  :hook ((html-mode mhtml-mode) . sgml-electric-tag-pair-mode))

;; Support for YAML files.
;;
;; NOTE: Prefer the tree-sitter-based yaml-ts-mode over yaml-mode when
;; available, as it provides more accurate syntax parsing and enhanced editing
;; features.
(use-package yaml-mode
  :commands yaml-mode
  :mode (("\\.yaml\\'" . yaml-mode)
         ("\\.yml\\'" . yaml-mode)))

;; Support for Dockerfile files.
;;
;; NOTE: Prefer the tree-sitter-based dockerfile-ts-mode over dockerfile-mode
;; when available, as it provides more accurate syntax parsing and enhanced
;; editing features.
(use-package dockerfile-mode
  :commands dockerfile-mode
  :mode ("Dockerfile\\'" . dockerfile-mode))

;; Support for Gnuplot files
(use-package gnuplot
  :commands gnuplot-mode
  :mode ("\\.gp\\'" . gnuplot-mode))

;; Support for *.lua files.
;;
;; Prefer the tree-sitter-based lua-ts-mode over lua-mode when available, as it
;; provides more accurate syntax parsing and enhanced editing features.
(use-package lua-mode
  :commands lua-mode
  :mode ("\\.lua\\'" . lua-mode))

;; Jinja2 template support for files commonly used in configuration management
;; systems and web frameworks. This mode enables syntax highlighting and basic
;; editing facilities for templates written using the Jinja2 templating
;; language.
(use-package jinja2-mode
  :commands jinja2-mode
  :mode ("\\.j2\\'" . jinja2-mode))

;; CSV file support with automatic column alignment. This configuration enables
;; csv-align-mode whenever a CSV file is opened, improving readability by
;; keeping columns visually aligned according to a configurable maximum width
;; and a set of recognized field separators.
(use-package csv-mode
  :commands (csv-mode
             csv-align-mode
             csv-guess-set-separator)
  :mode ("\\.csv\\'" . csv-mode)
  :hook ((csv-mode . csv-align-mode)
         (csv-mode . csv-guess-set-separator))
  :init
  (setq csv-align-max-width 100)
  (setq csv-separators '("," ";" " " "|" "\t")))

;; Support for Go
;;
;; NOTE: Prefer the tree-sitter-based go-ts-mode over go-mode
;; when available, as it provides more accurate syntax parsing and enhanced
;; editing features.
(use-package go-mode
  :commands go-mode
  :mode ("\\.go\\'" . go-mode))

;; Support for Rust
(use-package rust-mode
  :commands rust-mode
  :mode ("\\.rs\\'" . rust-mode)
  :init
  (setq rust-indent-offset 2))

;; Major mode for editing crontab files
(use-package crontab-mode
  :commands crontab-mode
  :mode ("/crontab\\(\\.X*[[:alnum:]]+\\)?\\'"  . crontab-mode))

;; Major mode for editing Nginx configuration files
(use-package nginx-mode
  :commands nginx-mode
  :mode (("nginx\\.conf\\'" . nginx-mode)
         ("/nginx/.+\\.conf\\'" . nginx-mode)))

;; Major mode for HashiCorp Configuration Language (HCL) files
(use-package hcl-mode
  :commands hcl-mode
  :mode ("\\.hcl\\'" . hcl-mode))

;; Major mode for Nix expression language files
(use-package nix-mode
  :commands nix-mode
  :mode ("\\.nix\\'" . nix-mode))

;; Major mode for editing Fish shell scripts
(use-package fish-mode
  :commands fish-mode
  :mode ("\\.fish\\'" . fish-mode))

;; Vim configuration file support. This mode provides syntax highlighting and
;; editing support for various Vim configuration files, including vimrc, gvimrc,
;; local overrides, and project-specific configuration files.
(use-package vimrc-mode
  :commands vimrc-mode
  :mode ("\\.vim\\(rc\\)?\\'" . vimrc-mode))

;; Support for Jenkinsfile files
(use-package jenkinsfile-mode
  :commands jenkinsfile-mode
  :mode ("Jenkinsfile\\'" . jenkinsfile-mode))

;; Support for Haskell
;; (use-package haskell-mode
;;   :commands haskell-mode
;;   :mode ("\\.hs\\'" . haskell-mode))



(use-package buffer-guardian
  :init
  ;; When non-nil, include remote files in the auto-save process
  (setq buffer-guardian-inhibit-saving-remote-files t)

  ;; When non-nil, buffers visiting nonexistent files are not saved
  (setq buffer-guardian-inhibit-saving-nonexistent-files nil)

  ;; Save the buffer even if the window change results in the same buffer
  (setq buffer-guardian-save-on-same-buffer-window-change t)

  ;; Non-nil to enable verbose mode to log when a buffer is automatically saved
  (setq buffer-guardian-verbose nil)

  ;; Save all buffers after N seconds of user idle time. (Disabled by default)
  ;; (setq buffer-guardian-save-all-buffers-idle 30)

  ;; Save all buffers every N seconds. (Disabled by default)
  ;; (setq buffer-guardian-save-all-buffers-interval (* 60 30))

  (buffer-guardian-mode 1))

;; It is recommended to read: Configuring Emacs scrolling for better performance and usability
(setq scroll-conservatively 11)  ; Default minimal-emacs.d value

;;;; %%%%%%%%%%% Blaine Ported Configuration  %%%%%%%%%%%
(message "Start global configuration.")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 81 to 84.
;; [port] The source replaced the whole list with setq. Here the names are appended,
;; and org and seq are left out because this configuration already installs them with straight.
;; Without this, packages that depend on these libraries make straight clone
;; ELPA copies that shadow the versions built into Emacs.
(dolist (pkg '(project org-agenda org-capture flymake xref jsonrpc
                       external-completion eglot eldoc))
  (add-to-list 'straight-built-in-pseudo-packages pkg))
;; <<< End of block ported from source lines 81 to 84.

;; ... rest of your config ...
(setenv "PATH" (concat "/usr/local/bin:/usr/bin:/bin:" (getenv "PATH")))
(setq exec-path (append '("/usr/local/bin" "/usr/bin" "/bin") exec-path))

;;; Set the path to the new Node.js binary
                                        ;% The default Node.js is installed by macports in /opt/local/bin and is outdated.
                                        ;% The newer version is installed by home brew in /usr/local/bin.
                                        ;% Check version of Node found by running (shell-command-to-string "node -v")
                                        ; (let ((new-node-path "/opt/homebrew/bin/node"))
                                        ;   (setq exec-path (cons new-node-path exec-path))
                                        ;   (setenv "PATH" (concat new-node-path ":" (getenv "PATH"))))


;; >>> Ported from ~/e30fewpackages/init.el, source lines 138 to 141.
;; [frame-tabs 2026-11-25] Removed at Blaine's request. The tab strip is a
;; side window, and easysession saved it in the session file, which broke the
;; restore of the window layout at startup. vim-tab-bar provides the tabs now.
                                        ; (straight-use-package 'frame-tabs)
                                        ; (when (display-graphic-p)
                                        ;   (unless standard-display-table
                                        ;     (setq standard-display-table (make-display-table)))
                                        ;   (frame-tabs-mode))
;; <<< End of block ported from source lines 138 to 141.

;; Path to INFO files for local packages
                                        ; (add-to-list 'Info-directory-list
                                        ;              (expand-file-name "~/.local/share/info"))

                                        ;% Added July 26, 2025
(with-eval-after-load 'flycheck
  ;; Point to the NVM version of textlint
  (setq flycheck-textlint-executable (expand-file-name "~/.nvm/versions/node/v23.3.0/bin/textlint"))

  ;; Point to your config file
  (setq flycheck-textlint-config
        (expand-file-name "~/.textlintrc"))

  ;; Make sure the textlint checker is registered
  (add-to-list 'flycheck-checkers 'textlint))

;; [pdf-tools 2026-11-25] Removed the exec-path entry for epdfinfo. It pointed to
;; ~/minimal-emacs.d/straight/build/pdf-tools, but straight lives under var/.
;; pdf-tools-install locates or builds epdfinfo by itself.


(defun set-nvm-node-path ()
  "Set the NODE_PATH environment variable based on the active NVM version."
  (interactive)
  (let* ((nvm-path (expand-file-name "~/.nvm/versions/node/v23.3.0/lib/node_modules"))
         (current-path (getenv "NODE_PATH"))
         (new-path (if (and current-path (not (string-match-p (regexp-quote nvm-path) current-path)))
                       (concat nvm-path ":" current-path)
                     nvm-path)))
    (setenv "NODE_PATH" new-path)))

;; Call this function when Emacs starts
(set-nvm-node-path)

;; Display the updated NODE_PATH
(message "NODE_PATH set to: %s" (getenv "NODE_PATH"))


;; Can NODE-PATH find the rules.
(defun debug-textlint-rules ()
  "Debug textlint rule loading."
  (interactive)
  (let ((buffer (get-buffer-create "*Textlint Debug*")))
    (with-current-buffer buffer
      (erase-buffer)
      (insert "=== Textlint Version ===\n")
      (insert (shell-command-to-string "textlint --version"))
      (insert "\n=== NODE_PATH ===\n")
      (insert (or (getenv "NODE_PATH") "Not set"))
      (insert "\n\n=== Installed Textlint Rules ===\n")
      (insert (shell-command-to-string "ls -la ~/.nvm/versions/node/v23.3.0/lib/node_modules | grep textlint-rule"))
      (insert "\n\n=== Testing Rule Loading ===\n")
      (dolist (rule '("common-misspellings" "diacritics" "en-max-word-count"
                      "max-comma" "no-start-duplicated-conjunction" "no-todo"
                      "period-in-list-item" "rousseau" "spelling" "stop-words"
                      "terminology" "unexpanded-acronym" "write-good"))
        (insert (format "\nTesting rule: %s\n" rule))
        (insert (shell-command-to-string
                 (format "textlint --rule %s --no-textlintrc --format json test.txt 2>&1 || echo 'Failed to load rule'" rule)))))
    (switch-to-buffer buffer)))


(message "Start terminal configuration.")
                                        ;
                                        ; ;; Initialize display table first
                                        ; (unless standard-display-table
                                        ;   (setq standard-display-table (make-display-table)))
                                        ;
                                        ; ;; Load theme with error handling
                                        ; (condition-case err
                                        ;     (load-theme 'modus-vivendi-tinted t)
                                        ;   (error (message "Theme loading failed: %s" err)
                                        ;          (load-theme 'wombat t)))  ; Fallback theme
                                        ;
                                        ; (setopt mode-line-end-spaces nil)
                                        ; (xterm-mouse-mode +1)
                                        ;
                                        ; ;;;; Show Diff Highlighting with Margin
                                        ; (add-hook 'diff-hl-mode-on-hook
                                        ;           (lambda ()
                                        ;             (unless (display-graphic-p)
                                        ;               (diff-hl-margin-local-mode))))
                                        ;
                                        ; (message "Stop terminal configuration.")

;;;; Copy Text to Native Clipboard
(use-package clipetty
  :straight t
  :hook (after-init . global-clipetty-mode))


;;;; Paste into Emacs
;;;; When pasting from native clipboard
(define-advice xterm-paste
    (:before (&args) delete-active-region)
  "Delete the selected text first before pasting from xterm."
  (when (use-region-p) (delete-active-region)))

;;;; Open Link in Local Browse
(with-eval-after-load 'clipetty
  (define-advice browse-url
      (:around (orig-fun &rest args) copy-url-if-terminal)
    (if (display-graphic-p)
        (apply orig-fun args)
      (let ((url (nth 0 args)))
        (message "Clipetty link: %s" url)
        (clipetty--emit (clipetty--osc url t))))))


(message "End terminal configuration.")


;;; Set size of the starting Window
                                        ;%  I like a wider window. Setting it initially saves an operation.
(setq initial-frame-alist '((top . 1)
                            (left . 450)
                            (width . 101)
                            (height . 90)))

;;; Setting modifier keys
                                        ;%   ==> adjust here for operating system
                                        ;%  See this [[http://ergoemacs.org/emacs/emacs_hyper_super_keys.html][ for more information.]]
                                        ;%  set keys for Apple keyboard, for emacs in OS X
                                        ;%  Source http://xahlee.info/emacs/emacs/emacs_hyper_super_keys.html
                                        ;%  Seems to only work in the GUI mode.
(setq mac-command-modifier 'meta) ; make cmd key do Meta
(setq mac-option-modifier 'super) ; make option key do Super.
(setq mac-control-modifier 'control) ; make Control key do Control
(setq mac-function-modifier 'hyper)  ; make Fn key do Hyper. Only works on Apple produced keyboards.
(setq mac-right-command-modifier 'hyper)


;;; For terminal mode
(if (not (display-graphic-p))
    (progn
      (setq mac-command-modifier 'meta) ; make cmd key do Meta
      (setq mac-option-modifier 'super) ; make option key do Super.
      (setq mac-control-modifier 'control) ; make Control key do Control
      (setq mac-function-modifier 'hyper)  ; make Fn key do Hyper. Only works on Apple produced keyboards.
      (setq mac-right-command-modifier 'hyper)
      ))

(setq select-enable-clipboard t)
(setq select-enable-primary t)

;; Bridge the system clipboard to terminal Emacs. Active only in the terminal version of Emacs.
(unless (display-graphic-p)

                                        ; Map the raw terminal escape sequence to Meta-Shift-Return
  (define-key input-decode-map "\e[13;2~" [M-S-return])
  ;; Note: If ;13~ continues, try this specific mapping:
  (define-key input-decode-map "\e[1;3S" [M-S-return])

  (when (executable-find "pbcopy")
    ;; This handles copying (cutting) from Emacs to Mac Clipboard
    (setq interprogram-cut-function
          (lambda (text &optional push)
            (let ((process-connection-type nil))
              (let ((proc (start-process "pbcopy" nil "pbcopy")))
                (process-send-string proc text)
                (process-send-eof proc)))))
    ;; This handles pasting (yanking) from Mac Clipboard into Emacs
    (setq interprogram-paste-function
          (lambda ()
            (shell-command-to-string "pbpaste -o")))))


;;; Move cursor to place at last save
                                        ;%  Enable save-place-mode
(save-place-mode 1)
                                        ;%  Optionally specify the file to save cursor positions
(setq save-place-file "~/minimal-emacs.d/places")


(setq server-name "e30m")

;; Move customization variables to a separate file and load it
(setq custom-file (locate-user-emacs-file "custom-vars.el"))
(load custom-file 'noerror 'nomessage)

;; Revert buffers when the underlying file has changed on disk outside of Emacs
(global-auto-revert-mode 1)


(global-set-key (kbd "s-=") 'text-scale-increase)
(global-set-key (kbd "s--") 'text-scale-decrease)
(global-set-key (kbd "s-0") 'text-scale-adjust)

;;; Enable mouse in terminal Emacs (emacs -nw)
(unless (display-graphic-p)
  (xterm-mouse-mode 1)
  (setq xterm-extra-capabilities '(modifyOtherKeys)))
;;; Minibuffer history keybindings
                                        ;%  The calling up of a previously issued command in the minibuffer with ~M-p~ saves times.
(autoload 'edit-server-maybe-dehtmlize-buffer "edit-server-htmlize" "edit-server-htmlize" t)
(autoload 'edit-server-maybe-htmlize-buffer "edit-server-htmlize" "edit-server-htmlize" t)
(add-hook 'edit-server-start-hook 'edit-server-maybe-dehtmlize-buffer)
(add-hook 'edit-server-done-hook  'edit-server-maybe-htmlize-buffer)
(define-key minibuffer-local-map (kbd "M-p") 'previous-complete-history-element)
(define-key minibuffer-local-map (kbd "M-n") 'next-complete-history-element)
(define-key minibuffer-local-map (kbd "<up>") 'previous-complete-history-element)
(define-key minibuffer-local-map (kbd "<down>") 'next-complete-history-element)
;;; Bibtex configuration
(defconst blaine/bib-libraries (list (expand-file-name "~/globalbibtex/global.bib")))
;;; Custom key sequences.
                                        ;%  Delete trailing whitespaces on lines.
(global-set-key (kbd "C-c d") 'delete-trailing-whitespace)
;;; display line numbers. Need with s-l.
(global-display-line-numbers-mode)
;;; highlight current line
                                        ;%  This feature aids finding the cursor's current position.
                                        ; (global-hl-line-mode +1)
                                        ; (set-face-background hl-line-face "wheat1")
;;; Generic highlighting of current line for different background colors
;; Load hl-line mode
(require 'hl-line)
;; Set the hl-line face to a neutral color
(set-face-attribute 'hl-line nil :background "Gray70" :foreground nil)
;; Enable global hl-line mode
(global-hl-line-mode 1)
;; Set the region face to an intermediate color
(set-face-attribute 'region nil :background "SlateGray" :foreground "black")
;; Set the cursor color
(set-cursor-color "orange")
;;; Fatten up the mode-line for easeir viewing
(set-face-attribute 'mode-line nil  :height 180)

                                        ; Enable org-speed-commands: single letter commands that opperate in colmn zero of org-mode files.
(setq org-use-speed-commands t)
;;; Set the path to the new Node.js binary
                                        ;% The default Node.js is installed by macports in /opt/local/bin and is outdated.
                                        ;% The newer version is installed by home brew in /usr/local/bin.
                                        ;% Check version of Node found by runing (shell-command-to-string "node -v")
(let ((new-node-path "/opt/homebrew/bin/node"))
  (setq exec-path (cons new-node-path exec-path))
  (setenv "PATH" (concat new-node-path ":" (getenv "PATH"))))


(defun rc/markdown-mode-hook ()
  (define-key markdown-mode-map (kbd "C-v") 'markdown-next-visible-heading)
  (define-key markdown-mode-map (kbd "M-v") 'markdown-previous-visible-heading))
(add-hook 'markdown-mode-hook 'rc/markdown-mode-hook)

;; Go to org headings
(defun rc/org-mode-hook ()
  (define-key org-mode-map (kbd "C-v") 'org-next-visible-heading)
  (define-key org-mode-map (kbd "M-v") 'org-previous-visible-heading))
(add-hook 'org-mode-hook 'rc/org-mode-hook)

;; (server-start)
;;; Setting section is finished
(message "Finished settings configuration.")




(message "Start loading user-defined packages.")

(defun open-project-log (number)
  "Open the log file of the project whose directory name begins with NUMBER.
NUMBER is a four-digit project number entered at the prompt.  The project
directory matches ~/NUMBER* (for example ~/1234projectName), and the log file
inside it is named logNUMBER.org (for example log1234.org)."
  (interactive (list (read-string "Project number (four digits): ")))
  (unless (string-match-p "\\`[0-9]\\{4\\}\\'" number)
    (user-error "Project number must be exactly four digits: %s" number))
  (let* ((home (expand-file-name "~"))
         (matches (seq-filter #'file-directory-p
                              (directory-files home t
                                               (concat "\\`" number))))
         (dir (cond ((null matches)
                     (user-error "No project directory ~/%s* found" number))
                    ((cdr matches)
                     (completing-read "Several match, choose one: " matches nil t))
                    (t (car matches))))
         (log (expand-file-name (format "log%s.org" number) dir)))
    (find-file log)))

(defcustom my-writing-master-directory "~/2026words/"
  "Top-level directory that holds this year's daily writing.
Change it each year, for example to \"~/2027words/\".  Today's file lives under
Content/<MonthName>/ within it and is named DD<MonthName>YYYY.tex, for example
Content/October/6October2026.tex."
  :type 'directory
  :group 'files)

(defun words ()
  "Open today's writing .tex file under 'my-writing-master-directory'.
The path is Content/<MonthName>/DD<MonthName>YYYY.tex, where <MonthName> is the
capitalised English month name, DD is the day of the month without a leading
zero, and YYYY is the four-digit year."
  (interactive)
  (let* ((system-time-locale "C")        ; force English month names
         (now (current-time))
         (day (number-to-string (nth 3 (decode-time now))))
         (month (capitalize (format-time-string "%B" now)))
         (year (format-time-string "%Y" now))
         (dir (expand-file-name (concat "Content/" month "/")
                                my-writing-master-directory))
         (file (expand-file-name (format "%s%s%s.tex" day month year) dir)))
    (find-file file)))


(defun open-project-main (number)
  "Open the main TeX file of the project whose directory begins with NUMBER.
NUMBER is a four-digit project number entered at the prompt.  The project
directory matches ~/NUMBER* and the main file is named manNUMBER.tex,
mainNUMBER.tex, or plain main.tex.  When more than one such file exists, choose
from a list that shows each candidate and the date it was last opened, most
recent first."
  (interactive (list (read-string "Project number (four digits): ")))
  (unless (string-match-p "\\`[0-9]\\{4\\}\\'" number)
    (user-error "Project number must be exactly four digits: %s" number))
  (let* ((home (expand-file-name "~"))
         (dirs (seq-filter #'file-directory-p
                           (directory-files home t (concat "\\`" number))))
         (dir (cond ((null dirs)
                     (user-error "No project directory ~/%s* found" number))
                    ((cdr dirs)
                     (completing-read "Several project directories, choose one: "
                                      dirs nil t))
                    (t (car dirs))))
         (files (seq-filter
                 #'file-regular-p
                 (directory-files dir t
                                  (concat "\\`\\(?:mai?n" number "\\|main\\)\\.tex\\'")))))
    (cond
     ((null files)
      (user-error "No man%s.tex, main%s.tex, or main.tex in %s" number number dir))
     ((null (cdr files))
      (find-file (car files)))
     (t
      (let* ((sorted (sort files
                           (lambda (a b)
                             (time-less-p
                              (file-attribute-access-time (file-attributes b))
                              (file-attribute-access-time (file-attributes a))))))
             (choices
              (mapcar
               (lambda (f)
                 (cons (format "%-18s  last opened %s"
                               (file-name-nondirectory f)
                               (format-time-string
                                "%Y-%m-%d %H:%M"
                                (file-attribute-access-time (file-attributes f))))
                       f))
               sorted))
             (pick (completing-read "Choose a main file: " choices nil t)))
        (find-file (cdr (assoc pick choices))))))))


(defun open-globalbib ()
          "Open ~/globalbibtex/global.bib."
          (interactive)
          (find-file (expand-file-name "~/globalbibtex/global.bib")))
(global-set-key (kbd "C-c g") #'open-globalbib)


(defun open-e32m-post-init ()
          "Open ~/minimal-emacs.d/post-init.el."
          (interactive)
          (find-file (expand-file-name "~/minimal-emacs.d/post-init.el")))
(global-set-key (kbd "C-c i") #'open-e32m-post-init)


(defun open-tasks ()
  "Open ~/org/tasks.org."
  (interactive)
  (find-file (expand-file-name "~/org/tasks.org")))

(global-set-key (kbd "C-c t") #'open-tasks)



(message "Start loading user-made packages.")

;; [private 2026-11-29] Optional private configuration.
;; private-post-init.el holds settings that depend on files found only on
;; my computers, such as packages loaded from local working copies. The file
;; is not part of the public repository. When it is absent, this form does
;; nothing, so nobody has to comment out any lines.
;; To add your own private settings, create private-post-init.el beside this
;; file. Code in it runs at this point. To run code after the rest of this
;; file has loaded, add it to `after-init-hook' from inside that file.
(let ((private-init (expand-file-name "private-post-init.el"
                                      minimal-emacs-user-directory)))
  (if (file-readable-p private-init)
      (condition-case err
          (load private-init nil 'nomessage)
        (error
         (display-warning 'private-init
                          (format "Error while loading %s: %s"
                                  private-init (error-message-string err))
                          :error)))
    (message "No private-post-init.el found. Skipping private configuration.")))


;; [private 2026-11-29] transcript-processor moved to private-post-init.el.


; (use-package expand-contractions
;   :straight (expand-contractions :type git :host github
;                                  :repo "MooersLab/expand-contractions-el"
;                                  :files ("expand-contractions.el"))
;   :demand t)

  (use-package expand-contractions
    :straight (expand-contractions :type git :host github
                                                       :repo "MooersLab/expand-contractions-el"
                                                       :files (:defaults "contractions.csv"))
    :bind-keymap ("C-c e" . expand-contractions-command-map)
    :demand t)


(use-package restore-latex-backslashes
  :straight (restore-latex-backslashes :type git :host github
                                       :repo "MooersLab/restore-latex-backslashes-el"
                                       :files ("restore-latex-backslashes.el"))
  :demand t)

;; >>> Ported from ~/e30fewpackages/init.el, source lines 406 to 413.
(straight-use-package
 '(litdb :type git :host github :repo "jkitchin/litdb" :files ("litdb.el")))
;; litdb requires hydra, request, counsel, and openalex (part of org-ref).
;; straight.el puts a package on the load-path only after
;; straight-use-package runs for it, and the use-package forms for these
;; packages come much later in this file.  Activate them here first.
(dolist (pkg '(hydra request counsel org-ref))
  (straight-use-package pkg))
(require 'litdb)
;; <<< End of block ported from source lines 406 to 413.


(use-package latex-speed-commands
  :straight (latex-speed-commands :type git :host github
                                  :repo "MooersLab/latex-speed-commands-el"
                                  :files ("latex-speed-commands.el"))
  :demand t)
(latex-speed-commands-mode 1)

(use-package latex-tempo
  :straight (latex-tempo :type git :host github
                         :repo "MooersLab/latex-tempo"
                         :files ("latex-tempo.el"))
  :demand t)
(add-hook 'LaTeX-mode-hook #'latex-tempo-mode)   ; AUCTeX
(add-hook 'latex-mode-hook #'latex-tempo-mode)   ; built-in tex-mode



(use-package latex-structure
  :straight (latex-structure :type git :host github
                             :repo "MooersLab/latex-structure"
                             :files ("latex-structure.el"))
  :demand t)
(add-hook 'LaTeX-mode-hook #'latex-structure-mode) ; AUCTeX
(add-hook 'latex-mode-hook #'latex-structure-mode) ; built-in mode


;; [fold-switch 2026-11-29] The C-c f prefix is bound in the mode's own
;; keymap and not globally. list-manager, which loads later, binds C-c f
;; globally to `list-manager-carry-forward-todos', and that overwrote the
;; global prefix. A minor mode keymap outranks a global binding, so in LaTeX
;; buffers C-c f is now the fold prefix.
(use-package latex-fold-subsections
  :straight (latex-fold-subsections :type git :host github
                                    :repo "MooersLab/latex-fold-subsection-el")
  :hook (LaTeX-mode . latex-fold-subsections-mode)
  :config
  (define-key latex-fold-subsections-mode-map (kbd "C-c f")
              'latex-fold-subsections-command-map))


;; [private 2026-11-29] The Org table clearing commands moved to private-post-init.el.

;; [private 2026-11-29] mooerslab.el moved to private-post-init.el.

                                        ; (use-package mooerslab
                                        ;   :straight (mooerslab :type git :host github
                                        ;              :repo "MooersLab/mooerslab-functions-el"
                                        ;              :files ("mooerslab.el"))
                                        ;   :demand t)

;; [private 2026-11-29] private-homemade-functions moved to private-post-init.el.

(use-package bibexport
  :straight (bibexport :type git :host github
                       :repo "MooersLab/export-select-bibtex-entries-el"
                       :files ("bibexport.el"))
  :demand t)

(use-package beamer-slides
  :straight (beamer-slides :type git :host github
                           :repo "MooersLab/beamer-slides-el"
                           :files ("beamer-slides.el"))
  :demand t)

;; [private 2026-11-29] move-lines, insert-checked, and extract-keybindings moved to private-post-init.el.



(use-package list-manager
  :straight (list-manager :type git :host github
                          :repo "MooersLab/list-manager-el"
                          :files ("list-manager.el"))
  :demand t)


(use-package mooerslab
  :straight (list-manager :type git :host github
                          :repo "MooersLab/mooerslab-functions-el"
                          :files ("mooerslab.el"))
  :demand t)


  (with-eval-after-load 'org
    (load-file "~/6112MooersLabGitHubLabRepos/mooerslab-functions-el/mooerslab.el")
    (keymap-set org-mode-map "C-c C-x k" #'mooers/org-table-clear-row-right)
    (keymap-set org-mode-map "C-c C-x K" #'mooers/org-table-clear-except-first-column)
    (keymap-set org-mode-map "C-c C-x y" #'mooers/org-table-fill-row-right))

;; [private 2026-11-29] bibtex-add-pubmed-ids moved to private-post-init.el.


;; M-x doi-pdf-fetch, then give it a DOI or a doi.org URL. If the cursor is on a DOI, that DOI is offered as the default.



;; [private 2026-11-29] doi-pdf-labeled moved to private-post-init.el.
                                        ; It looks for an entry with the same DOI in =~/globalbibtex/global.bib= and =~/Documents/global.bib=. If it finds one, it reuses that citekey so the PDF name matches the entry's =file= field.
                                        ; If there is no entry, it builds =LastNameFirstAuthorYEARTitleInPascalCase= from the CrossRef record. Accents are removed, HTML tags are dropped from titles, and apostrophes are deleted. For example, García-Ruiz becomes =GarciaRuiz2016…=, and "Raoult's law" becomes =RaoultsLaw…=.
                                        ; It tries each open-access PDF link that Unpaywall lists, then any PDF links the publisher deposited with CrossRef. A download is kept only if the file really is a PDF, so a paywall login page is never saved under a PDF name.
                                        ; It saves the file as =~/0papersLabeled/CITEKEY.pdf=. An existing file is left alone unless you run the command with =C-u=.
                                        ; If no free PDF exists, it opens the article's DOI page in your browser and puts =CITEKEY.pdf= on the kill ring. You can then download the PDF through your library access and paste the name when you save it.

;; [private 2026-11-29] list-dois-missing-entries moved to private-post-init.el.

;; M-x list-dois-missing-entries asks for the source of the reference list. That can be an article web page URL, a PDF URL, or a PDF file on your computer. From Lisp, the call returns the list of DOIs whose entries were added.


;; The returned DOIs are also copied to the kill ring and stored in =ldme-last-dois=.
;; M-x ldme-fetch-pdfs passes the last run's DOIs to =doi-pdf-fetch= from =doi-pdf-labeled.el=, which downloads the PDFs into =~/0papersLabeled=.

                                        ; =C-u M-x list-dois-missing-entries= does a dry run that reports what is missing and writes nothing.
                                        ; The returned DOIs are also copied to the kill ring and stored in =ldme-last-dois=.
                                        ; =M-x ldme-fetch-pdfs= passes the last run's DOIs to =doi-pdf-fetch= from =doi-pdf-labeled.el=, which downloads the PDFs into =~/0papersLabeled=.
                                        ; PDFs are converted to text with =pdftotext=. Install it with =brew install poppler= if you do not have it.
                                        ; How it compares references
                                        ; It finds the last "References" heading on the page or in the PDF and splits the list into one reference per item. It handles both numbered and author-year styles and rejoins words split across lines.
                                        ; If a reference shows a DOI or links to one, it looks that DOI up on CrossRef and accepts it only when the first author, the year (give or take one) and the first page all agree with the reference. The Burley 2019 reference from the IUCr article is an example. Its link points to the wrong paper, and in my test the check rejected it and found the correct DOI.
                                        ; If a reference has no DOI, or its DOI fails the check, CrossRef searches with the reference text, and the result has to pass the same check.
                                        ; Each DOI must resolve at doi.org before an entry is written.
                                        ; A reference counts as already present if global.bib has its DOI. It is reported as a possible duplicate if global.bib has an entry with the same author, year and opening title words but no DOI field. That catches entries like Borek2007, which a DOI search alone missed earlier today.
                                        ; What it writes
                                        ; It saves a timestamped backup of global.bib before appending anything.
                                        ; New entries use your =LastNameFirstAuthorYEARTitleInPascalCase= citekeys, with =doi=, =url= and =file = {:Citekey.pdf:PDF}= fields. LaTeX special characters in titles and journal names are escaped.
                                        ; An org-mode report shows a booktabs summary table and the added DOIs as a checklist in an org source block. It also lists the possible duplicates and the references that need checking by hand, such as books, software, and references whose printed DOI belongs to a different paper.
                                        ; Settings
                                        ; The file defaults to =~/globalbibtex/global.bib=, and CrossRef requests carry =blaine-mooers@ou.edu=. You can change both with =M-x customize-group RET ldme=.
                                        ;
                                        ; Splitting a PDF's reference list is the weakest step, because two-column layouts can mix in running headers. References that did not split cleanly end up in the "Not matched" section of the report rather than being added wrongly.






;; >>> Ported from ~/e30fewpackages/init.el, source lines 490 to 1407.
;; [private 2026-11-29] org-sort-checklist moved to private-post-init.el.



;; (require 'websocket)
;; 
;; (use-package obs-websocket
;;   :straight (obs-websocket :type git :host github
;;                            :repo "obs-websocket-el/obs-websocket-el")
;;   :bind (("<f8>" . my/obs-websocket-tmenu))
;;   :config
;;   (require 'transient)
;;   (transient-define-prefix my/obs-websocket-tmenu ()
;;     "Transient menu for controlling OBS via websocket."
;;     :refresh-suffixes t
;;     ["OBS"
;;      ("c" (lambda () (propertize "Connect to OBS" 'face 'error))
;;       obs-websocket-connect :if-not obs-websocket-connected-p)
;;      ("c" (lambda () (propertize "Disconnect from OBS" 'face 'success))
;;       obs-websocket-disconnect :if obs-websocket-connected-p)]
;;     ["Output"
;;      :if obs-websocket-connected-p
;;      ("s" (lambda () (propertize "Stream - begin" 'face 'error)) obs-websocket-start-streaming
;;       :if-not obs-websocket-streaming-p)
;;      ("s" (lambda () (propertize "Stream - end" 'face 'success)) obs-websocket-stop-streaming
;;       :if obs-websocket-streaming-p)
;;      ("r" (lambda () (propertize "Record - begin" 'face 'error)) obs-websocket-start-recording :if-not obs-websocket-recording-p)
;;      ("r" (lambda () (propertize "Record - end" 'face 'success)) obs-websocket-stop-recording :if obs-websocket-recording-p)]
;;     ["Scenes"
;;      :if obs-websocket-connected-p
;;      ("d" "Desktop"
;;       (lambda () (interactive)
;;         (obs-websocket-send "SetCurrentProgramScene" :sceneName "Desktop")))
;;      ("e" "Emacs"
;;       (lambda () (interactive)
;;         (obs-websocket-send "SetCurrentProgramScene" :sceneName "Emacs")))
;;      ("i" "Intermission"
;;       (lambda () (interactive)
;;         (obs-websocket-send "SetCurrentProgramScene" :sceneName "Intermission")))
;;      ("P" "Preview current scene" obs-websocket-preview-current-scene)]
;;     ["Items"
;;      :if obs-websocket-connected-p
;;      ("w" "Toggle webcam" (lambda () (interactive) (obs-websocket-toggle-scene-item-enabled :sourceName "Webcam")))]))
;; 
;; ;; Fetch the OBS password only when obs-websocket is first loaded.
;; (with-eval-after-load 'obs-websocket
;; (setq obs-websocket-password
;; (auth-source-pick-first-password :host "obs-websocket")))




;; This second form loaded a manual copy from ~/e30fewpackages/manual-install. It is not
;; needed, because the form above installs obs-websocket from GitHub with straight.
                                        ; (use-package obs-websocket
                                        ;     :load-path "~/e30fewpackages/manual-install/obs-websocket-el"
                                        ;     :preface (load "~/e30fewpackages/manual-install/obs-websocket-el/obs-websocket-autoloads.el" t t)
                                        ;     :bind (("<f8>" . my/obs-websocket-tmenu)))

;; The password lives in ~/.authinfo.gpg as:
;;   machine obs-websocket password YOUR-PASSWORD
(with-eval-after-load 'obs-websocket
(setq obs-websocket-password
(auth-source-pick-first-password :host "obs-websocket")))


(use-package writing-schedule
  :straight (writing-schedule :type git :host github :repo "MooersLab/writing-schedule")
  :bind-keymap ("C-c w c" . writing-schedule-command-map)
  :init
  (setq writing-schedule-directory "~/org/writing-schedule/")
  (setq org-icalendar-timezone "America/Chicago"))




                                        ; (add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/writing-schedule")
                                        ; (require 'writing-schedule)
                                        ;
                                        ; ;; Where the weeks are archived.
                                        ; (setq writing-schedule-directory "~/org/writing-schedule/")
                                        ;
                                        ; ;; A timezone string keeps exported events anchored correctly.
                                        ; (setq org-icalendar-timezone "America/Chicago")
                                        ;
                                        ;
                                        ; (setq org-agenda-files
                                        ;       '("~/org/tasks.org"
                                        ;         "~/org/writing-schedule/"   ; the archive directory picks up every dated week
                                        ;         "~/org/logs/"))
                                        ;
                                        ;
                                        ;
;; [private 2026-11-29] The tenKprojects load path moved to private-post-init.el.
                                        ;



                                        ; (use-package writing-schedule
                                        ; :straight nil                          ; local package, not managed by straight
                                        ; :load-path "~/6112MooersLabGitHubLabRepos/writing-schedule"
                                        ; :bind-keymap ("C-c w c" . writing-schedule-command-map)
                                        ; :init
                                        ; ;; Set in :init so they apply even before the first C-c w c press,
                                        ; ;; because :bind-keymap defers loading until you use the prefix.
                                        ; (setq writing-schedule-directory "~/org/writing-schedule/")
                                        ; (setq org-icalendar-timezone "America/Chicago")
                                        ; (when (fboundp 'which-key-add-key-based-replacements)
                                        ; (which-key-add-key-based-replacements
                                        ; "C-c w c"   "writing-schedule"
                                        ; "C-c w c g" "generate week"
                                        ; "C-c w c t" "insert template"
                                        ; "C-c w c o" "open week"
                                        ; "C-c w c r" "open recent"
                                        ; "C-c w c e" "export ics"
                                        ; "C-c w c a" "add to agenda")))






;; [private 2026-11-29] sync-journals-bib moved to private-post-init.el.


;; [private 2026-11-29] mab-org and its C-c o keys moved to private-post-init.el.

;; First, define the prefix key map if it doesn't exist
(unless (keymapp (lookup-key global-map (kbd "C-c o")))
  (define-prefix-command 'my-open-map)
  (global-set-key (kbd "C-c o") 'my-open-map))



;; Now bind the function to C-c o p
(define-key (lookup-key global-map (kbd "C-c o")) (kbd "p") 'paper-pdf)

                                        ; ;; Now bind the function to C-c o  to m for mooerslab-mab-wrap-citar-citekey-and-create-abibnotes
                                        ; ;; The region could be in a scratch buffer so no org on the end.
                                        ; ;; Search for matching search terms in global.bib.




                                        ;
                                        ; (define-key org-mode-map (kbd "C-c o w")
                                        ;   #'mab-wrap-citar-citekey-and-create-abibnote-org)
                                        ; (define-key org-mode-map (kbd "C-c o W")
                                        ;   #'mab-wrap-citar-citekeys-in-region)
                                        ; (define-key org-mode-map (kbd "C-c o s")
                                        ;   #'mab-return-matching-citar-citekeys-org)
                                        ; (define-key org-mode-map (kbd "C-c o n")
                                        ;   #'mab-create-project-org)
                                        ;

;; [private 2026-11-29] suggest-keybinding moved to private-post-init.el.

;; [private 2026-11-29] code-smells moved to private-post-init.el.

(use-package rename-chapter
  :straight (rename-chapter :type git :host github
                            :repo "MooersLab/read-chapter"
                            :files ("rename-chapter.el"))
  :demand t)

;; [private 2026-11-29] beamer-section-fold moved to private-post-init.el.

                                        ; (add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/org-transient-generator")
                                        ; (require 'org-transient-generator)
                                        ; (setq org-transient-generator-menu-file "~/org/menus.org")


;; [private 2026-11-29] effort-summary moved to private-post-init.el.


;; [private 2026-11-29] align-latex-items moved to private-post-init.el.


                                        ; (add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/org-roam-folgezettel")
                                        ; (require 'org-roam-folgezettel)


;; [private 2026-11-29] wallpaper-generator moved to private-post-init.el.
(message "Stop loading user-made packages.")


(defun open-file (filename)
  "Open FILENAME in a buffer.
Run with the C-c o f keybinding, then type the path at the prompt."
  (interactive "FFind file: ")
  (find-file filename))

(global-set-key (kbd "C-c o f") #'open-file)

(defun ors-get-link()
  "Get org-roam-canvas link to org-roam node containing point. After invoking this, Ctrl-V on the Obsidian Canvas."
  (interactive)
  (let ((node (org-roam-node-at-point)))
    (if node
        (progn
          (message "Placed org-roam-canvas link on clipboard for node: %s" (org-roam-node-title node))
          (kill-new (url-encode-url (format "http://localhost:3813/node/?id=%s" (org-roam-node-id node)))))
      (message "No org-roam node found."))))


(message "Load external packages.")
;; [private 2026-11-29] ews.el moved to private-post-init.el.


;;;; Candidates for mooerslab.el


(defvar paper-pdf-last-file nil
  "The last PDF file opened with Apple's Preview.")

(defvar paper-pdf-directory "~/0papersLabeled"
  "Directory containing PDF files to open with Preview.")

                                        ; (defun paper-pdf ()
                                        ;   "Open a PDF file from `paper-pdf-directory` with Apple's Preview.
                                        ; Suggest the last opened PDF as default in the minibuffer.
                                        ; List all PDF files from the directory as alternatives."
                                        ;   (interactive)
                                        ;   ;; Ensure the directory exists
                                        ;   (unless (file-directory-p paper-pdf-directory)
                                        ;     (error "Directory %s does not exist" paper-pdf-directory))
                                        ;
                                        ;   ;; Get all PDF files from the directory
                                        ;   (let* ((default-directory paper-pdf-directory)
                                        ;          (pdf-files (directory-files-and-attributes
                                        ;                      paper-pdf-directory t "\\.pdf$" nil t))
                                        ;          ;; Sort by modification time (newest first)
                                        ;          (sorted-pdfs (sort pdf-files
                                        ;                             (lambda (a b)
                                        ;                               (time-less-p (nth 6 b) (nth 6 a)))))
                                        ;          ;; Extract just the filenames
                                        ;          (pdf-names (mapcar (lambda (item)
                                        ;                               (file-name-nondirectory (car item)))
                                        ;                             sorted-pdfs))
                                        ;          ;; Set the default suggestion
                                        ;          (default-pdf (or paper-pdf-last-file
                                        ;                           (and (car pdf-names)
                                        ;                                (file-name-nondirectory (car (car sorted-pdfs))))))
                                        ;          ;; Prompt for selection
                                        ;          (selected-pdf (completing-read
                                        ;                         (if default-pdf
                                        ;                             (format "PDF to open (default %s): " default-pdf)
                                        ;                           "PDF to open: ")
                                        ;                         pdf-names
                                        ;                         nil t nil nil default-pdf))
                                        ;          ;; Get the full path
                                        ;          (pdf-path (expand-file-name selected-pdf paper-pdf-directory)))
                                        ;
                                        ;     ;; Check if the selected file exists
                                        ;     (unless (file-exists-p pdf-path)
                                        ;       (error "File %s does not exist" pdf-path))
                                        ;
                                        ;     ;; Open the PDF with Preview.app
                                        ;     (start-process "preview" nil "open" "-a" "Preview.app" pdf-path)
                                        ;
                                        ;     ;; Save the selected PDF as the last one used
                                        ;     (setq paper-pdf-last-file selected-pdf)
                                        ;
                                        ;     ;; Message feedback
                                        ;     (message "Opening %s with Preview" selected-pdf)))


(defvar book-pdf-last-file nil
  "The last book PDF file opened with Apple's Preview.")

(defvar book-pdf-directory "~/0booksLabeled"
  "Directory containing book PDF files to open with Preview.")

                                        ; (defun book-pdf ()
                                        ;   "Open a book PDF file from `book-pdf-directory` with Apple's Preview.
                                        ; Suggest the last opened book PDF as default in the minibuffer.
                                        ; List all PDF files from the directory as alternatives."
                                        ;   (interactive)
                                        ;   ;; Ensure the directory exists
                                        ;   (unless (file-directory-p book-pdf-directory)
                                        ;     (error "Directory %s does not exist" book-pdf-directory))
                                        ;
                                        ;   ;; Get all PDF files from the directory
                                        ;   (let* ((default-directory book-pdf-directory)
                                        ;          (pdf-files (directory-files-and-attributes
                                        ;                      book-pdf-directory t "\\.pdf$" nil t))
                                        ;          ;; Sort by modification time (newest first)
                                        ;          (sorted-pdfs (sort pdf-files
                                        ;                             (lambda (a b)
                                        ;                               (time-less-p (nth 6 b) (nth 6 a)))))
                                        ;          ;; Extract just the filenames
                                        ;          (pdf-names (mapcar (lambda (item)
                                        ;                               (file-name-nondirectory (car item)))
                                        ;                             sorted-pdfs))
                                        ;          ;; Set the default suggestion
                                        ;          (default-pdf (or book-pdf-last-file
                                        ;                           (and (car pdf-names)
                                        ;                                (file-name-nondirectory (car (car sorted-pdfs))))))
                                        ;          ;; Prompt for selection
                                        ;          (selected-pdf (completing-read
                                        ;                         (if default-pdf
                                        ;                             (format "Book PDF to open (default %s): " default-pdf)
                                        ;                           "Book PDF to open: ")
                                        ;                         pdf-names
                                        ;                         nil t nil nil default-pdf))
                                        ;          ;; Get the full path
                                        ;          (pdf-path (expand-file-name selected-pdf book-pdf-directory)))
                                        ;
                                        ;     ;; Check if the selected file exists
                                        ;     (unless (file-exists-p pdf-path)
                                        ;       (error "File %s does not exist" pdf-path))
                                        ;
                                        ;     ;; Open the PDF with Preview.app
                                        ;     (start-process "preview" nil "open" "-a" "Preview.app" pdf-path)
                                        ;
                                        ;     ;; Save the selected PDF as the last one used
                                        ;     (setq book-pdf-last-file selected-pdf)
                                        ;
                                        ;     ;; Message feedback
                                        ;     (message "Opening book %s with Preview" selected-pdf)))

;; First, ensure the prefix key map exists
(unless (keymapp (lookup-key global-map (kbd "C-c o")))
  (define-prefix-command 'my-open-map)
  (global-set-key (kbd "C-c o") 'my-open-map))

;; Now bind the function to C-c o b (b for book)
(define-key (lookup-key global-map (kbd "C-c o")) (kbd "b") 'book-pdf)


;; Enable zooming with Ctrl + Mouse Scroll
(global-set-key (kbd "<C-mouse-4>") 'text-scale-increase) ;; Ctrl + Scroll Up
(global-set-key (kbd "<C-mouse-5>") 'text-scale-decrease) ;; Ctrl + Scroll Down

;;;## user-functions-load
;; Inspried https://sachachua.com/dotemacs/index.html#org4dd39d0
(defun mooerslab-functions-load ()
  "Open user-defined-function."
  (interactive)
  ;; Reload the copy that straight cloned from GitHub.
  (load (locate-library "mooerslab")))

;;;## user-functions-open
;; Inspried https://sachachua.com/dotemacs/index.html#org4dd39d0
(defun mooerslab-functions-open ()
  "Open user-defined-function."
  (interactive)
  ;; Open the copy that straight cloned from GitHub.
  (find-library "mooerslab"))


;; 3. Restart Emacs or evaluate the init file:
                                        ; M-x eval-buffer RET  ; while in init.el
                                        ; ;; Or
                                        ; M-x load-file RET ~/.emacs.d/init.el RET

(use-package mooerslab-paper-auto-tagger
  :straight (mooerslab-paper-auto-tagger :type git :host github
                                         :repo "MooersLab/mooerslab-paper-auto-tagger-el"
                                         :files ("mooerslab-paper-auto-tagger.el"))
  :demand t)
(setq mooerslab-paper-tagger-default-pdf-path "~/0papersLabeled/mooerslab-paper-auto-tagger-el")


                                        ;%  ***************************** User-defined functions section ***********************************************
;; Start user-defined functions section
(message "User defined functions in alphabetical order.")


;; Revert Dired and other buffers
(setq global-auto-revert-non-file-buffers t)

;; Sort checkbox list with checked items at the top of the list.
;; Lowercase x after the ? places the checked boxes at the bottom of the list.
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c l x")
              (lambda () (interactive) (org-sort-list nil ?X))))

;; Current line /total lines in buffer in mode line
;; https://stackoverflow.com/questions/8190277/how-do-i-display-the-total-number-of-lines-in-the-emacs-modeline
;; [mode-line 2026-11-29] Declare the variable so the mode line does not
;; signal void-variable before the first file is opened. It is buffer-local,
;; so each buffer keeps its own line count.
(defvar-local my-mode-line-buffer-line-count nil
  "Total number of lines in the current buffer, as a string, or nil.")

(setq-default mode-line-format
              '("  " mode-line-modified
                (list 'line-number-mode "  ")
                (:eval (when line-number-mode
                         (let ((str "L%l"))
                           (when (and (not (buffer-modified-p)) my-mode-line-buffer-line-count)
                             (setq str (concat str "/" my-mode-line-buffer-line-count)))
                           str)))
                "  %p"
                (list 'column-number-mode "  C%c")
                "  " mode-line-buffer-identification
                "  " mode-line-modes))

(defun my-mode-line-count-lines ()
  (setq my-mode-line-buffer-line-count (int-to-string (count-lines (point-min) (point-max)))))

(add-hook 'find-file-hook 'my-mode-line-count-lines)
(add-hook 'after-save-hook 'my-mode-line-count-lines)
(add-hook 'after-revert-hook 'my-mode-line-count-lines)
(add-hook 'dired-after-readin-hook 'my-mode-line-count-lines)

;; [file path 2026-11-25] Show the full path of the visited file in the frame
;; title bar. Dired buffers show their directory. Other buffers show their name.
(setq frame-title-format
      '((:eval (cond (buffer-file-name
                      (abbreviate-file-name buffer-file-name))
                     ((derived-mode-p 'dired-mode)
                      (abbreviate-file-name default-directory))
                     (t "%b")))
        " - Emacs"))
(setq icon-title-format frame-title-format)


                                        ;%  This idea could be harnessed for other purposes.
                                        ;%  You will need to map the
(defun prot-window-delete-popup-frame (&rest _)
  "Kill selected selected frame if it has parameter `prot-window-popup-frame'.
Use this function via a hook."
  (when (frame-parameter nil 'prot-window-popup-frame)
    (delete-frame)))

(defmacro prot-window-define-with-popup-frame (command)
  "Define interactive function which calls COMMAND in a new frame.
Make the new frame have the `prot-window-popup-frame' parameter."
  `(defun ,(intern (format "prot-window-popup-%s" command)) ()
     ,(format "Run `%s' in a popup frame with `prot-window-popup-frame' parameter.
Also see `prot-window-delete-popup-frame'." command)
     (interactive)
     (let ((frame (make-frame '((prot-window-popup-frame . t)))))
       (select-frame frame)
       (switch-to-buffer " prot-window-hidden-buffer-for-popup-frame")
       (condition-case nil
           (call-interactively ',command)
         ((quit error user-error)
          (delete-frame frame))))))

(declare-function org-capture "org-capture" (&optional goto keys))
(defvar org-capture-after-finalize-hook)
(prot-window-define-with-popup-frame org-capture)
(add-hook 'org-capture-after-finalize-hook #'prot-window-delete-popup-frame)


;; set to 3.10 to avoid numpy 2.0 issues
(setq python-shell-interpreter "/opt/local/bin/python3.10")


(defun bm/org-headline-to-latex-section ()
  "Convert the org-mode headline at point to a LaTeX section command on the next line.
A level-1 headline (* Foo) becomes \\section{Foo}, a level-2
headline (** Foo) becomes \\subsection{Foo}, and a level-3
headline (*** Foo) becomes \\subsubsection{Foo}.  The cond
branches are ordered from most asterisks to fewest, like checking
for the most specific case first in a cascade of if-else blocks."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (let ((line (buffer-substring-no-properties
                 (line-beginning-position)
                 (line-end-position))))
      (cond
       ((string-match "^\\*\\*\\*[[:space:]]+\\(.*\\)$" line)
        (let ((title (match-string 1 line)))
          (end-of-line)
          (newline)
          (insert (format "\\subsubsection{%s}" title))))
       ((string-match "^\\*\\*[[:space:]]+\\(.*\\)$" line)
        (let ((title (match-string 1 line)))
          (end-of-line)
          (newline)
          (insert (format "\\subsection{%s}" title))))
       ((string-match "^\\*[[:space:]]+\\(.*\\)$" line)
        (let ((title (match-string 1 line)))
          (end-of-line)
          (newline)
          (insert (format "\\section{%s}" title))))
       (t
        (message "No level 1-3 org headline found at point."))))))


(defun bm/latex-section-to-org-headline ()
  "Convert the LaTeX section command at point to an org-mode headline on the line above.
A \\section{Foo} becomes * Foo, a \\subsection{Foo} becomes ** Foo,
and a \\subsubsection{Foo} becomes *** Foo.  This is the mirror
image of `bm/org-headline-to-latex-section', like reversing the
direction of a translator."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (let ((line (buffer-substring-no-properties
                 (line-beginning-position)
                 (line-end-position))))
      (cond
       ((string-match "\\\\subsubsection{\\(.*\\)}" line)
        (let ((title (match-string 1 line)))
          (beginning-of-line)
          (open-line 1)
          (insert (format "*** %s" title))))
       ((string-match "\\\\subsection{\\(.*\\)}" line)
        (let ((title (match-string 1 line)))
          (beginning-of-line)
          (open-line 1)
          (insert (format "** %s" title))))
       ((string-match "\\\\section{\\(.*\\)}" line)
        (let ((title (match-string 1 line)))
          (beginning-of-line)
          (open-line 1)
          (insert (format "* %s" title))))
       (t
        (message "No \\section, \\subsection, or \\subsubsection found at point."))))))

(define-key global-map (kbd "C-c L o") #'bm/latex-section-to-org-headline)

(define-key global-map (kbd "C-c O l") #'bm/org-headline-to-latex-section)



(defun bm/org-new-chapter ()
  "Create an org chapter file for the #+INCLUDE: statement on the current line in main.org. See rename-chapter()."
  (interactive)
  (let* ((line (buffer-substring-no-properties
                (line-beginning-position)
                (line-end-position)))
         (include-re "^#\\+INCLUDE:\\s-*\"\\([^\"]+\\)\""))
    (if (string-match include-re line)
        (let* ((fname (match-string 1 line))
               (outpath (expand-file-name fname))
               (base (file-name-sans-extension
                      (file-name-nondirectory fname)))
               (chapter-title
                (capitalize
                 (replace-regexp-in-string "[-_]" " " base))))
          (unless (file-directory-p (file-name-directory outpath))
            (make-directory (file-name-directory outpath) t))
          (when (not (file-exists-p outpath))
            (with-temp-file outpath
              (insert
               (format
                "#+LaTeX_HEADER: \\usepackage[margin=0.5in]{geometry}\n\n#+LATEX: \\chapter{%s}\n\n"
                chapter-title)))
            (message "Wrote %s with \\chapter{%s}" outpath chapter-title)))
      (message "No #+INCLUDE: statement found on this line."))))

(message "End of user-defined functions.")





(defun bhm/wrap-urls-in-footnote-url ()
  "Wrap all bare URLs in the current buffer with \\footnote{\\url{URL}}.
Handles https://, http://, ftp://, and doi: prefixes.
Skips URLs already inside \\url{}, \\href{}, or \\footnote{} commands."
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (let ((url-regexp
           (concat
            ;; Match URLs with supported prefixes
            "\\(?:^\\|[^{]\\)"
            ;; Capture group: four supported prefix types
            "\\(\\(?:https?\\|ftp\\)://[^[:space:]\n,;\"')}\\\\]+"
            "\\|"
            "doi:[0-9]\\{2\\}/[^[:space:]\n,;\"')}\\\\]+"
            "\\)")))
      (while (re-search-forward url-regexp nil t)
        (let* ((url-start (match-beginning 1))
               (url-end   (match-end 1))
               (url       (match-string 1)))
          (unless (save-excursion
                    (goto-char url-start)
                    (looking-back
                     "\\\\url{\\|\\\\href{[^}]*}{\\|\\\\footnote{\\\\url{"
                     (line-beginning-position)))
            (goto-char url-end)
            (delete-region url-start url-end)
            (insert (format "\\footnote{\\url{%s}}" url))))))))

(with-eval-after-load 'latex
  (define-key LaTeX-mode-map (kbd "C-c C-u") #'bhm/wrap-urls-in-footnote-url))


(defun mooers/org-todo-region-to-latex-itemize (beg end)
  "Convert org-mode TODO headlines in region BEG to END to nested LaTeX itemize.

Headlines from one star (*) through five stars (*****) map to
nesting depths one through five respectively.  Non-TODO lines are
silently ignored.  The resulting LaTeX replaces the active region.

Usage: select the TODO headlines, then call this function
interactively with M-x or a bound key."
  (interactive "r")
  (unless (use-region-p)
    (user-error "No active region; please select TODO headlines first"))
  (let* ((raw       (buffer-substring-no-properties beg end))
         (lines     (split-string raw "\n"))
         (out       '())
         (depth     0))          ; number of currently open \begin{itemize}
    (dolist (line lines)
      ;; Match any TODO headline from * to ***** depth.
      (when (string-match
             "^\\(\\*\\{1,5\\}\\)[ \t]+TODO[ \t]+\\(.*\\)$"
             line)
        (let* ((new-depth (length (match-string 1 line)))
               (text      (string-trim (match-string 2 line))))
          ;; Open \begin{itemize} blocks until depth reaches new-depth.
          (while (< depth new-depth)
            (push (concat (make-string (* depth 2) ?\s)
                          "\\begin{itemize}")
                  out)
            (setq depth (1+ depth)))
          ;; Close \end{itemize} blocks if heading moved shallower.
          (while (> depth new-depth)
            (setq depth (1- depth))
            (push (concat (make-string (* depth 2) ?\s)
                          "\\end{itemize}")
                  out))
          ;; Emit the \item at the current indentation depth.
          (push (concat (make-string (* depth 2) ?\s)
                        "\\item " text)
                out))))
    ;; Close any environments still open after the last headline.
    (while (> depth 0)
      (setq depth (1- depth))
      (push (concat (make-string (* depth 2) ?\s)
                    "\\end{itemize}")
            out))
    ;; Replace region.
    (delete-region beg end)
    (insert (mapconcat #'identity (nreverse out) "\n"))))

;; Optional keybinding — adjust to taste.
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c C-x L")
              #'mooers/org-todo-region-to-latex-itemize))




;; First, define the prefix key
(define-prefix-command 'my-writing-prefix)
(keymap-global-set "C-c w" 'my-writing-prefix)


(define-prefix-command 'myb-writing-prefix)
(keymap-global-set "C-c n" 'myb-writing-prefix)


;; Package configuration section
(message "Start package configurations in alphabetical order by package name.")
(message "Start A package configurations")
;;; A


;; Source https://github.com/alphapapa/activities.el
(use-package activities
  :straight t
  :init
  (activities-mode)
  (activities-tabs-mode)
  ;; Prevent `edebug' default bindings from interfering.
  (setq edebug-inhibit-emacs-lisp-mode-bindings t)
  ;; Unbind C-x C-a so it can be used as a prefix
  (global-unset-key (kbd "C-x C-a"))
  :bind
  (("C-x C-a C-n" . activities-new)
   ("C-x C-a C-d" . activities-define)
   ("C-x C-a C-a" . activities-resume)
   ("C-x C-a C-s" . activities-suspend)
   ("C-x C-a C-k" . activities-kill)
   ("C-x C-a RET" . activities-switch)
   ("C-x C-a b" . activities-switch-buffer)
   ("C-x C-a g" . activities-revert)
   ("C-x C-a l" . activities-list)))


                                        ; ;; powerful grep
                                        ; (require 'ag)


(use-package agent-shell
  :straight t
  :ensure-system-package
  ((claude . "brew install claude-code")
   (claude-agent-acp . "npm install -g --include=optional @agentclientprotocol/claude-agent-acp"))
  :config
  (setq agent-shell-anthropic-authentication
        (agent-shell-anthropic-make-authentication :login t))
  ;; Direct path to the binary we found
  (setq agent-shell-claude-code-path (expand-file-name "~/.nvm/versions/node/v23.3.0/bin/claude"))
  )


;; agent recall
(use-package agent-recall
  :straight (:host github :repo "Marx-A00/agent-recall")
  :config
  (setq agent-recall-search-paths '("~/4576ElispCodeSmells")))


(use-package all-the-icons
  :straight t)

(use-package all-the-icons-completion
  :straight t
  :after (marginalia all-the-icons)
  :hook (marginalia-mode . all-the-icons-completion-marginalia-setup)
  :init
  (all-the-icons-completion-mode))


;;;; anju  
(use-package anju
  :ensure t
  :demand t
  :config
  (anju-init))
(require 'org-mouse)
(keymap-global-set "C-x 1" #'anju-toggle-one-window)


;;;; async
(use-package async
  :straight t)

;; Config enables completion preview to work in org-mode
(use-package completion-preview
    :straight nil
    :hook (after-init . global-completion-preview-mode)
    :config
        (dolist (cmd '(org-self-insert-command
            org-delete-backward-char
            paredit-backward-delete))
(add-to-list 'completion-preview-commands cmd)))




;;;; atomic-chrome.
(use-package atomic-chrome
  :straight t
  :config
  (atomic-chrome-start-server)
  (setq atomic-chrome-default-major-mode 'markdown-mode)
  (setq atomic-chrome-url-major-mode-alist
        '(("sider\\.ai" . markdown-mode))))
;; <<< End of block ported from source lines 490 to 1407.

                                        ; (add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
                                        ; (require 'org-sort-checklist)
                                        ; (with-eval-after-load 'org
                                        ; (define-key org-mode-map (kbd "C-c s c") #'org-sort-checklist))

(use-package anki-gen
  :straight (anki-gen :type git :host github :repo "agzam/anki-gen.el"))


;;;; AUCTeX
                                        ;%  This is the more advanced LaTeX.
                                        ;%  Emacs has native LaTeX support that AUCTeX is an alternative to.
(setq exec-path (append '("/usr/local/texlive/2025/bin/universal-darwin") exec-path))
(setenv "PATH" (concat "/usr/local/texlive/2025/bin/universal-darwin:" (getenv "PATH")))

;; minimal config for testing. Run describe-mode
                                        ; (use-package auctex
                                        ;   :straight t
                                        ;   :defer t)

(use-package auctex
  :straight t
  :defer t
  :custom
  (TeX-parse-self t)
  (TeX-source-correlate-mode t)
  (TeX-auto-save t)
  (TeX-clean-confirm nil)
  (TeX-PDF-mode t)
  (TeX-view-program-selection '((output-pdf "PDF Tools")))
  :config
  (setq-default TeX-master nil)

  ;; Define the setup function
  (defun my-latex-setup ()
    "Setup for LaTeX mode."
    (turn-on-reftex)
    (setq reftex-plug-into-AUCTeX t)
    (local-set-key (kbd "C-c C-g") 'doi-add-bibtex-entry))

  ;; Configure RefTeX
  (use-package reftex
    :straight t
    :after auctex
    :custom
    (reftex-plug-into-AUCTeX t)
    (reftex-default-bibliography '("~/globalbibtex/global.bib")))

                                        ; ;; Set up compilation command
                                        ;  (with-eval-after-load 'tex
                                        ;    (add-to-list 'TeX-command-list
                                        ;                 '("LaTeX with Bibliography"
                                        ;                   "xelatex -interaction=nonstopmode -shell-escape %s && bibtex %s && makeindex %s &&  xelatex -interaction=nonstopmode -shell-escape %s && xelatex -interaction=nonstopmode -shell-escape %s"
                                        ;                   TeX-run-command nil t :help "Run LaTeX with bibliography processing")))

  ;; Set up compilation command
  (with-eval-after-load 'tex
    (add-to-list 'TeX-command-list
                 '("XeLaTeX + Makeindex + BibTeX"
                   "xelatex -interaction=nonstopmode %s && bibtex %s && makeglossaries %s && makeindex %s && xelatex -interaction=nonstopmode %s && xelatex -interaction=nonstopmode %s"
                   TeX-run-command nil t :help "Run XeLaTeX, Makeindex, Make gloassaries and and BibTeX")))

  ;; Add the hook
  :hook
  (LaTeX-mode . my-latex-setup))

;;;; Define the svmono class in your Emacs configuration
(with-eval-after-load 'ox-latex
  (add-to-list 'org-latex-classes
               '("svmono"
                 "\\documentclass{svmono}
                  [NO-DEFAULT-PACKAGES]
                  [PACKAGES]
                  [EXTRA]"
                 ("\\chapter{%s}" . "\\chapter*{%s}")
                 ("\\section{%s}" . "\\section*{%s}")
                 ("\\subsection{%s}" . "\\subsection*{%s}")
                 ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
                 ("\\paragraph{%s}" . "\\paragraph*{%s}")
                 ("\\subparagraph{%s}" . "\\subparagraph*{%s}"))))


;; Enhanced section headline highlighting for LaTeX
(defun my/latex-section-highlighting ()
  "Add custom highlighting for LaTeX section commands."
  (font-lock-add-keywords nil
                          '(;; Main section commands
                            ("\\(\\\\part\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face))
                            ("\\(\\\\chapter\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face))
                            ("\\(\\\\section\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face))
                            ("\\(\\\\subsection\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face))
                            ("\\(\\\\subsubsection\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face))
                            ("\\(\\\\paragraph\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face))
                            ("\\(\\\\subparagraph\\*?{\\)\\([^}]+\\)\\(}\\)"
                             (1 'font-lock-keyword-face)
                             (2 'font-lock-function-name-face)
                             (3 'font-lock-keyword-face)))))

;; Custom faces for section headlines
(defface latex-section-title-face
  '((t :foreground "#4B0082"  ; Indigo
       :weight bold
       :height 1.2))
  "Face for section titles in LaTeX.")

(defface latex-subsection-title-face
  '((t :foreground "#00688B"  ; Deep Sky Blue 4
       :weight bold
       :height 1.1))
  "Face for subsection titles in LaTeX.")

;; Enhanced version with custom faces
(defun my/latex-section-highlighting-enhanced ()
  "Add enhanced custom highlighting for LaTeX section commands."
  (font-lock-add-keywords
   nil
   '(;; Part and Chapter
     ("\\\\part\\*?{\\([^}]+\\)}"
      1 '(:inherit latex-section-title-face :height 1.3) t)
     ("\\\\chapter\\*?{\\([^}]+\\)}"
      1 '(:inherit latex-section-title-face :height 1.25) t)
     ;; Sections
     ("\\\\section\\*?{\\([^}]+\\)}"
      1 'latex-section-title-face t)
     ("\\\\subsection\\*?{\\([^}]+\\)}"
      1 'latex-subsection-title-face t)
     ("\\\\subsubsection\\*?{\\([^}]+\\)}"
      1 '(:inherit latex-subsection-title-face :height 1.0) t)
     ;; Paragraphs
     ("\\\\paragraph\\*?{\\([^}]+\\)}"
      1 '(:inherit latex-subsection-title-face :weight semi-bold) t)
     ("\\\\subparagraph\\*?{\\([^}]+\\)}"
      1 '(:inherit latex-subsection-title-face :weight normal) t))))

;; Add hooks for both regular and AUCTeX LaTeX modes
(add-hook 'latex-mode-hook 'my/latex-section-highlighting-enhanced)
(add-hook 'LaTeX-mode-hook 'my/latex-section-highlighting-enhanced)

;; Optional: Add support for custom section commands
(defun my/latex-custom-section-highlighting ()
  "Add highlighting for custom section commands."
  (font-lock-add-keywords
   nil
   '(("\\(\\\\customsection{\\)\\([^}]+\\)\\(}\\)"
      (1 'font-lock-keyword-face)
      (2 'latex-section-title-face)
      (3 'font-lock-keyword-face))
     ;; Add more custom section commands here
     )))

                                        ;     ;; Optional: Add indentation support for sections
                                        ;     (with-eval-after-load 'latex
                                        ;       (setq LaTeX-section-hook
                                        ;             '(LaTeX-section-heading
                                        ;               LaTeX-section-title
                                        ;               LaTeX-section-section)))
                                        ;
                                        ;     ;; Optional: Add imenu support for better section navigation
                                        ;     (add-hook 'latex-mode-hook 'imenu-add-menubar-index)
                                        ;     (add-hook 'LaTeX-mode-hook 'imenu-add-menubar-index)
                                        ;
                                        ;     ;; Optional:
                                        ;     (add-hook 'latex-mode-hook 'outline-minor-mode)
                                        ;     (add-hook 'LaTeX-mode-hook 'outline-minor-mode)
                                        ; ; (add-hook 'LaTeX-mode-hook (lambda ()
                                        ; ;                              (beamer-section-fold-mode 1)))
                                        ; ; (add-hook 'latex-mode-hook (lambda ()
                                        ; ;                             (beamer-section-fold-mode 1))
                                        ;
                                        ;                                 )

;; Set outline-regexp for LaTeX mode
(setq outline-regexp "\\\\\\(part\\|chapter\\|section\\|subsection\\|subsubsection\\|paragraph\\|subparagraph\\)")


(add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/latex-index-pulldown-el")
(require 'latex-index-pulldown)
(add-hook 'LaTeX-mode-hook #'latex-index-pulldown-mode)
(add-hook 'TeX-mode-hook #'latex-index-pulldown-mode)



;; [autoslip 2026-11-28] Both packages are installed by straight from their
;; public GitHub repositories. The three autoslip-roam forms repeat one
;; identical recipe because the three libraries live in the same repository.
;; To return to a local working copy, replace the recipe with `:straight nil'
;; and `:load-path "~/6112MooersLabGitHubLabRepos/autoslip-roam"'.
(use-package autoslip-roam
  :straight (autoslip-roam :type git :host github
                           :repo "MooersLab/autoslip-roam"
                           :files ("autoslip-roam.el"
                                   "autoslip-roam-nav.el"
                                   "autoslip-roam-html.el"
                                   "autoslip-subtree-notes-generator.el"))
  :after org-roam
  :config (autoslip-roam-mode 1))

;; [autoslip 2026-11-25] Transient menu for walking the folgezettel hierarchy.
;; C-c n v starts at the note at point. C-u C-c n v starts at the roots.
(use-package autoslip-roam-nav
  :straight (autoslip-roam :type git :host github
                           :repo "MooersLab/autoslip-roam"
                           :files ("autoslip-roam.el"
                                   "autoslip-roam-nav.el"
                                   "autoslip-roam-html.el"
                                   "autoslip-subtree-notes-generator.el"))
  :commands autoslip-roam-nav
  :bind ("C-c n v" . autoslip-roam-nav))

;; [autoslip 2026-11-25] Browser dashboard of the folgezettel hierarchy.
;; C-c n h writes the page and opens it in the web browser.
(use-package autoslip-roam-html
  :straight (autoslip-roam :type git :host github
                           :repo "MooersLab/autoslip-roam"
                           :files ("autoslip-roam.el"
                                   "autoslip-roam-nav.el"
                                   "autoslip-roam-html.el"
                                   "autoslip-subtree-notes-generator.el"))
  :commands (autoslip-roam-html-open autoslip-roam-html-export)
  :bind ("C-c n h" . autoslip-roam-html-open))

(use-package autoslip-noter
  :straight (autoslip-noter :type git :host github
                            :repo "MooersLab/autoslip-noter"
                            :files ("autoslip-noter.el"))
  :after (autoslip-roam org-noter)
  :custom
  ;; The bridge uses its own capture template. The "l" template in
  ;; `org-roam-capture-templates' is written for citar and cannot be used here.
  (autoslip-noter-capture-template
   '("n" "autoslip-noter literature note" plain "%?"
     :target (file+head "literature/%<%Y%m%d%H%M%S>-${slug}.org"
                        "#+title: ${title}\n#+filetags: :literature:\n#+date: %U\n")
     :unnarrowed t))
  :config (autoslip-noter-mode 1))

(with-eval-after-load 'pdf-tools
  (define-key pdf-view-mode-map (kbd "C-c n") #'org-noter))

(message "End A package configurations")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 1593 to 1621.
(message "Start B package configurations")


;;; B
;;;; bibitem-generate
;; [private 2026-11-29] bibitem-generate moved to private-post-init.el.


;;;; bibtex
(use-package bibtex
  :straight t)


;;;; Bookmarks
(use-package bookmark
  :straight t
  :custom
  (bookmark-save-flag 1)
  :bind
  ("C-x r d" . bookmark-delete))

(message "End B package configurations")
;; <<< End of block ported from source lines 1593 to 1621.




(message "Start C package configurations")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 1716 to 1734.
                                        ; ;; Configure citar
                                        ; (use-package citar
                                        ;   :straight t
                                        ;   :after org all-the-icons  ;; Make sure all-the-icons is loaded first
                                        ;   :custom
                                        ;   ;; Set your specific library paths
                                        ;   (citar-library-paths '("~/0papersLabeled/"
                                        ;                         "~/0booksLabeled/"))
                                        ;   (citar-bibliography '("~/Documents/global.bib"))
                                        ;   (citar-notes-paths '("~/org-roam/literature/"))
                                        ;
                                        ;   ;; Basic configuration
                                        ;   (citar-file-parser #'citar-file-parser-default)
                                        ;
                                        ;   ;; Configure file name format to match exact names
                                        ;   (citar-file-name-format
                                        ;    '(("pdf" . "${=key=}.pdf")     ; Use exact citation key
                                        ;      ("org" . "${=key=}.org")))   ; Use exact citation key
                                        ;
                                        ;   ;; Additional useful settings
                                        ;   (citar-symbols
                                        ;    `((file ,(all-the-icons-faicon "file-o" :face 'all-the-icons-green :v-adjust -0.1) . " ")
                                        ;      (note ,(all-the-icons-material "speaker_notes" :face 'all-the-icons-blue :v-adjust -0.3) . " ")
                                        ;      (link ,(all-the-icons-octicon "link" :face 'all-the-icons-orange :v-adjust 0.01) . " ")))
                                        ;   (citar-symbol-separator "  ")
                                        ;
                                        ;   :bind
                                        ;   (:map global-map
                                        ;         ("C-c b" . citar-insert-citation)
                                        ;         ("C-c o o" . citar-open)
                                        ;         ("C-c n b" . citar-open-notes)
                                        ;         ("C-c n l" . ml/citar-open-org-roam-note))
                                        ;
                                        ;   :config
                                        ;   ;; Basic org-cite integration
                                        ;   (setq org-cite-global-bibliography citar-bibliography)
                                        ;   (setq org-cite-insert-processor 'citar)
                                        ;   (setq org-cite-follow-processor 'citar)
                                        ;   (setq org-cite-activate-processor 'citar)
                                        ;
                                        ;   ;; Configure side-by-side display for C-c o
                                        ;   (setq citar-display-window-action
                                        ;         '((display-buffer-reuse-window display-buffer-in-side-window)
                                        ;           (side . right)
                                        ;           (window-width . 0.5))))
                                        ;
                                        ; ;; Configure org-roam-bibtex
                                        ; (use-package org-roam-bibtex
                                        ;   :straight t
                                        ;   :after org-roam
                                        ;   :init
                                        ;   (setq orb-preformat-keywords
                                        ;         '("citekey" "title" "url" "author" "notes" "year" "journal" "volume" "pages" "doi" "type"))
                                        ;   :config
                                        ;   (org-roam-bibtex-mode 1))
                                        ;
                                        ; ;; Add a debug function
                                        ; (defun my/debug-citar-file ()
                                        ;   "Debug function to check file paths for the selected reference."
                                        ;   (interactive)
                                        ;   (let* ((key (citar-select-ref))
                                        ;          (entry (citar-get-entry key))
                                        ;          (paper-path (expand-file-name (concat key ".pdf") "~/0papersLabeled/"))
                                        ;          (book-path (expand-file-name (concat key ".pdf") "~/0booksLabeled/")))
                                        ;     (message "Entry type: %s" (citar-get-value "type" entry))
                                        ;     (message "Checking paper path: %s (exists: %s)"
                                        ;              paper-path (file-exists-p paper-path))
                                        ;     (message "Checking book path: %s (exists: %s)"
                                        ;              book-path (file-exists-p book-path))
                                        ;     (message "PDF paths being checked: %S"
                                        ;              (list paper-path book-path))))
                                        ;
                                        ;
                                        ; ;;; enter citar-extract-bibtex-to-file
                                        ; (add-to-list 'load-path "~/e30fewpackages/manual-install/citar-extract-bibtex")
                                        ; (require 'citar-extract-bibtex)
                                        ;
;;
                                        ;
                                        ; ;; Source: https://github.com/manzaltu/claude-code-ide.el
                                        ; ;; inovke the transient menu and take it from there.
                                        ; (use-package claude-code-ide
                                        ;   :straight (:type git :host github :repo "manzaltu/claude-code-ide.el")
                                        ;   :bind ("C-c C-'" . claude-code-ide-menu) ; Set your favorite keybinding
                                        ;   :config
                                        ;   (claude-code-ide-emacs-tools-setup)) ; Optionally enable Emacs MCP tools


;; install required inheritenv dependency:
(use-package inheritenv
  :straight (:type git :host github :repo "purcell/inheritenv"))

;; for eat terminal backend for claude code
                                        ; (use-package eat
                                        ;   :straight (:type git
                                        ;                    :host codeberg
                                        ;                    :repo "akib/emacs-eat"
                                        ;                    :files ("*.el" ("term" "term/*.el") "*.texi"
                                        ;                            "*.ti" ("terminfo/e" "terminfo/e/*")
                                        ;                            ("terminfo/65" "terminfo/65/*")
                                        ;                            ("integration" "integration/*")
                                        ;                            (:exclude ".dir-locals.el" "*-tests.el"))))

;; for vterm terminal backend:
;; (use-package vterm :straight t)

;; for eat terminal backend:
(use-package eat :straight t)
;; <<< End of block ported from source lines 1716 to 1734.

;; Consolidated citar configuration
;; Configure citar with org-roam integration
(use-package citar
  :straight t
  :after org all-the-icons  ;; Make sure all-the-icons is loaded first
  :custom
  ;; Set your specific library paths
  (citar-library-paths '("~/0papersLabeled/"
                         "~/0booksLabeled/"))
  (citar-bibliography '("~/globalbibtex/global.bib"))
  (citar-notes-paths '("~/org-roam/literature/"))
  ;; Basic configuration
  (citar-file-parser #'citar-file-parser-default)
  ;; Configure file name format to match exact names
  (citar-file-name-format
   '(("pdf" . "${=key=}.pdf")     ; Use exact citation key
     ("org" . "${=key=}.org")))   ; Use exact citation key
  ;; Configure open actions (from second config)
  (citar-open-actions
   '(("note" . citar-org-roam--create-capture-note)
     ("pdf" . my/pdf-open)))
  ;; [pdf-tools 2026-11-25] PDFs open in pdf-tools, or in Skim when
  ;; `my/pdf-use-skim' is non-nil.
  (citar-file-open-functions
   '(("html" . citar-file-open-external)
     ("pdf" . my/pdf-open)
     (t . find-file)))
  ;; Templates with added note template (from second config)
  (citar-templates
   '((main . "${author:30}     ${date year:4}     ${title:48}")
     (suffix . "          ${=key= id:15}    ${=type=:12}    ${tags keywords:*}")
     (preview . "${author:30}     ${date year:4}     ${title:48}")
     (note . "${title:*}")))
  ;; Citation tooltip settings (from second config)
  (citar-org-citation-tooltip t)
  (citar-org-show-citation-on-follow t)
  (citar-citation-info-template
   '(("author" . "${author}")
     ("year" . "${date year}")
     ("title" . "${title}")
     ("journal" . "${journal}")))
  ;; Symbol separator
  (citar-symbol-separator "  ")
  :bind
  (:map global-map
        ("C-c b" . citar-insert-citation)
        ("C-c o o" . citar-open)
        ("C-c n b" . citar-open-notes)
        ("C-c n l" . mooerlab-citar-open-org-roam-note))
  :config
  ;; Set symbols with conditional loading based on all-the-icons availability
  (setq citar-symbols
        (if (and (display-graphic-p) (fboundp 'all-the-icons-faicon))
            ;; If all-the-icons is available and we're in a graphical display
            `((file ,(all-the-icons-faicon "file-o" :face 'all-the-icons-green :v-adjust -0.1) . " ")
              (note ,(all-the-icons-material "speaker_notes" :face 'all-the-icons-blue :v-adjust -0.3) . " ")
              (link ,(all-the-icons-octicon "link" :face 'all-the-icons-orange :v-adjust 0.01) . " "))
          ;; Otherwise use simple text symbols as fallback (from second config)
          '((file . "📄")
            (note . "📝")
            (link . "🔗"))))
  ;; Basic org-cite integration
  (setq org-cite-global-bibliography citar-bibliography)
  (setq org-cite-insert-processor 'citar)
  (setq org-cite-follow-processor 'citar)
  (setq org-cite-activate-processor 'citar)
  ;; Configure side-by-side display for C-c o
  (setq citar-display-window-action
        '((display-buffer-reuse-window display-buffer-in-side-window)
          (side . right)
          (window-width . 0.5))))

;; Configure citar-org-roam (from second config)
(use-package citar-org-roam
  :straight t
  :after (citar org-roam)
  :custom
  (citar-org-roam-capture-template-key "l")
  (citar-org-roam-note-title-template "${author} (${year}) - ${title}")
  (citar-org-roam-subdir "literature")
  :config
  (citar-org-roam-mode 1))

;; Configure org-roam-bibtex (from first config)
(use-package org-roam-bibtex
  :straight t
  :after org-roam
  :init
  (setq orb-preformat-keywords
        '("citekey" "title" "url" "author" "notes" "year" "journal" "volume" "pages" "doi" "type"))
  :config
  (org-roam-bibtex-mode 1))

;; Citation appearance customization (from second config)
(custom-set-faces
 '(org-cite ((t (:foreground "RoyalBlue" :inherit org-link))))
 '(org-cite-key ((t (:foreground "RoyalBlue" :inherit org-link)))))

;; Add a debug function (from first config)
(defun my/debug-citar-file ()
  "Debug function to check file paths for the selected reference."
  (interactive)
  (let* ((key (citar-select-ref))
         (entry (citar-get-entry key))
         (paper-path (expand-file-name (concat key ".pdf") "~/0papersLabeled/"))
         (book-path (expand-file-name (concat key ".pdf") "~/0booksLabeled/")))
    (message "Entry type: %s" (citar-get-value "type" entry))
    (message "Checking paper path: %s (exists: %s)"
             paper-path (file-exists-p paper-path))
    (message "Checking book path: %s (exists: %s)"
             book-path (file-exists-p book-path))
    (message "PDF paths being checked: %S"
             (list paper-path book-path))))

;; Function to get BibTeX entry as string (from second config)
(defun dh/citar-get-bibtex (citekey)
  "Return the BibTeX entry for CITEKEY as a string."
  (let* ((bibtex-files (citar--bibliography-files))
         (entry
          (with-temp-buffer
            (bibtex-set-dialect)
            (dolist (bib-file bibtex-files)
              (insert-file-contents bib-file))
            (bibtex-search-entry citekey)
            (let ((beg (bibtex-beginning-of-entry))
                  (end (bibtex-end-of-entry)))
              (buffer-substring beg end)))))
    entry))

;; Load citar-extract-bibtex (from first config)
(use-package citar-extract-bibtex
  :straight (citar-extract-bibtex :type git :host github
                                  :repo "mlmbl/citar-extract-bibtex")
  :demand t)

(message "End C package configurations")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 1931 to 2784.
;; ;; codeium
;; (use-package codeium
;;    :straight '(:type git :host github :repo "Exafunction/codeium.el")
;;    :init
;;    ;; use globally
;;    (add-to-list 'completion-at-point-functions #'codeium-completion-at-point)
;;    :config
;;    (setq use-dialog-box nil) ;; do not use popup boxes
;;
;;    ;; if you don't want to use customize to save the api-key
;;    ;; (setq codeium/metadata/api_key "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx")
;;
;;    ;; get codeium status in the modeline
;;    (setq codeium-mode-line-enable
;;        (lambda (api) (not (memq api '(CancelRequest Heartbeat AcceptCompletion)))))
;;    (add-to-list 'mode-line-format '(:eval (car-safe codeium-mode-line)) t)
;;
;;    ;; use M-x codeium-diagnose to see apis/fields that would be sent to the local language server
;;    (setq codeium-api-enabled
;;        (lambda (api)
;;            (memq api '(GetCompletions Heartbeat CancelRequest GetAuthToken RegisterUser auth-redirect AcceptCompletion))))
;;
;;    (defun my-codeium/document/text ()
;;        (buffer-substring-no-properties (max (- (point) 3000) (point-min)) (min (+ (point) 1000) (point-max))))
;;    ;; if you change the text, you should also change the cursor_offset
;;    ;; warning: this is measured by UTF-8 encoded bytes
;;    (defun my-codeium/document/cursor_offset ()
;;        (codeium-utf8-byte-length
;;            (buffer-substring-no-properties (max (- (point) 3000) (point-min)) (point))))
;;    (setq codeium/document/text 'my-codeium/document/text)
;;    (setq codeium/document/cursor_offset 'my-codeium/document/cursor_offset)
;; )




(use-package combobulate
  :straight (combobulate :type git :host github
                         :repo "mickeynp/combobulate"
                         :nonrecursive t)
  :demand t)
(add-hook 'python-ts-mode-hook #'combobulate-mode)



                                        ; ;;;; company-box
                                        ; ;;;;; formats the options delivered by the company autocompletion system
                                        ; (use-package company-box
                                        ;     :straight t
                                        ;     :config
                                        ;     (setq company-box-max-candidates 50
                                        ;           company-frontends '(company-tng-frontend company-box-frontend)
                                        ;           company-box-icons-alist 'company-box-icons-all-the-icons))
                                        ; (with-eval-after-load 'company
                                        ;   (define-key company-active-map
                                        ;               (kbd "TAB")
                                        ;               #'company-complete-common-or-cycle)
                                        ;   (define-key company-active-map
                                        ;               (kbd "<backtab>")
                                        ;               (lambda ()
                                        ;                 (interactive)
                                        ;                 (company-complete-common-or-cycle -1))))
                                        ; (with-eval-after-load 'company
                                        ;   (define-key company-active-map (kbd "M-.") #'company-show-location)
                                        ;   (define-key company-active-map (kbd "RET") nil))


                                        ; ;;;; Company Configuration
                                        ; ;%  This is a popular autocompletion package.
                                        ; ;%  Source: https://github.com/Exafunction/codeium.el
                                        ; (use-package company
                                        ;     :straight t
                                        ;     :defer 0.1
                                        ;     :hook ((emacs-lisp-mode . (lambda ()
                                        ;                                 (setq-local company-backends '(company-elisp))))
                                        ;            (emacs-lisp-mode . company-mode))
                                        ;     :config
                                        ;     (global-company-mode t)
                                        ;     (company-tng-configure-default) ; restore old tab behavior
                                        ;     (setq-default
                                        ;      company-idle-delay 0.05
                                        ;      company-require-match nil
                                        ;      company-minimum-prefix-length 1
                                        ;      ;; get only preview
                                        ;      ;; company-frontends '(company-preview-frontend)
                                        ;      ;; also get a drop down
                                        ;      company-show-numbers t
                                        ;      company-dabbrev-ignore-case nil
                                        ;      company-dabbrev-code-ignore-case nil
                                        ;      company-frontends '(company-pseudo-tooltip-frontend company-preview-frontend)
                                        ;      ))

                                        ; ;; Use `company' everywhere.
                                        ; (add-hook 'after-init-hook 'global-company-mode)



;;;; counsel
(use-package counsel :straight t)


;;; source: https://gist.github.com/jthaman/c4eb411defc98f82cfd85c8c0d4c67e0
;;;###autoload
(defun consult-ripgrep-all (&optional dir initial)
  (interactive "P")
  (let ((consult-ripgrep-args "rga --null --line-buffered --color=never --max-columns=1000  --smart-case --no-heading --with-filename --line-number"))
    (consult-ripgrep dir initial)))


    ;;; cuckoo-search
;; Supports ripgrrp searches in elfeed.
;; Adds content-based search features to Elfeed.
;; https://github.com/rtrppl/cuckoo-search
(use-package cuckoo-search
  :straight t
  :after (elfeed) ;; necessary for use-package
  :config
  (cuckoo-search-global-mode t)  ;; necessary for smooth integration of cuckoo-search into Elfeed
  :bind
  (:map elfeed-search-mode-map
	    ("C" . cuckoo-search)
	    ("x" . cuckoo-search-saved-searches)))

(setq corfu-auto-prefix 3
      corfu-auto-delay 0.4)


;; [warnings 2026-11-29] Emacs 31 and later draw the corfu popup in terminal
;; frames without help, so corfu-terminal is installed only on older versions.
(use-package corfu-terminal
  :if (< emacs-major-version 31)
  :straight t
  :after corfu
  :config
  (unless (display-graphic-p)
    (corfu-terminal-mode 1)))




(message "Finished C package configurations")

(message "Started D package configurations")
;; You can also add other commands to the same prefix
(keymap-global-set "C-c w v" 'customize-variable)

;; Optional: Add mixed-pitch mode for better reading
(use-package mixed-pitch
  :straight t
  :hook (org-mode . mixed-pitch-mode)
  :config
  (setq mixed-pitch-fixed-pitch-faces
        '(org-table
          org-code
          org-block
          org-block-begin-line
          org-block-end-line
          org-meta-line
          org-document-info-keyword)))

;; Optional: Add org-modern for modern looking org buffers
                                        ; (use-package org-modern
                                        ;     :straight t
                                        ;     :after org
                                        ;     :hook (org-mode . org-modern-mode))
                                        ;     ; :config
                                        ;     ; (setq org-modern-star '("◉" "○" "●" "○" "●" "○" "●")
                                        ;     ;       org-modern-hide-stars nil
                                        ;     ;       org-modern-checkbox '((nil . "☐")
                                        ;     ;                           ("[-]" . "◑")
                                        ;     ;                           ("[X]" . "☑"))))
                                        ;
                                        ;     ;; Optional: Custom faces for specific elements
                                        ;     (custom-set-faces
                                        ;      ;; custom-set-faces was added by Custom.
                                        ;      ;; If you edit it by hand, you could mess it up, so be careful.
                                        ;      ;; Your init file should contain only one such instance.
                                        ;      ;; If there is more than one, they won't work right.
                                        ;      '(org-block ((t (:inherit fixed-pitch))))
                                        ;      '(org-checkbox ((t (:inherit fixed-pitch :weight bold))))
                                        ;      '(org-code ((t (:inherit fixed-pitch :background "#272822"))))
                                        ;      '(org-date ((t (:foreground "LightSteelBlue" :underline t))))
                                        ;      '(org-document-title ((t (:height 1.5 :weight bold))))
                                        ;      '(org-quote ((t (:slant italic))))
                                        ;      '(org-special-keyword ((t (:foreground "pale turquoise"))))
                                        ;      '(org-table ((t (:inherit fixed-pitch))))
                                        ;      '(org-verbatim ((t (:inherit fixed-pitch :foreground "sandy brown")))))
                                        ;
                                        ;     ;; Optional: Add variable pitch fonts for better reading
                                        ;     (add-hook 'org-mode-hook 'variable-pitch-mode)
                                        ;
                                        ;     ;; Keep some faces fixed-pitch
                                        ;     (set-face-attribute 'org-table nil :inherit 'fixed-pitch)
                                        ;     (set-face-attribute 'org-code nil :inherit 'fixed-pitch)
                                        ;     (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
                                        ;
                                        ;     (font-lock-mode 1)

;;; cursorfree
;;
;;(add-to-list 'load-path "~/e30fewpackages/manual-install/cursorfree/")
;;(require 'cursorfree)
;;
;;(define-talon-list my/colors color
;;  '(("yellow" . yellow)
;;    ("red" . red)
;;    ("blue" .  blue)
;;    ("pink" . pink)
;;    ("green" . green)))
;;
;;(define-talon-list my/shapes hat_shape
;;  '(("bolt" . bolt)
;;    ("curve" . curve)
;;    ("fox" . fox)
;;    ("frame" . frame)
;;    ("play" . play)
;;    ("wing" . wing)
;;    ("hole" . hole)
;;    ("ex" . ex)
;;    ("cross" . cross)
;;    ("eye" . eye)))
;;
;;(define-talon-list my/actions cursorfree_action
;;  cursorfree-actions)
;;
;;(define-talon-list my/modifiers cursorfree_modifier
;;  cursorfree-modifiers)


;;;; cursory
                                        ;% enhanced configuration of the cursor
                                        ;% https://protesilaos.com/emacs/cursory
                                        ;% Cursory lets users define preset configurations for the cursor.
                                        ;% Those cover the style of the cursor (e.g. box or bar), whether it is blinking or not,
                                        ;% and how fast, as well as the colour it uses.
                                        ;% Having distinct presets makes it easy to switch between, say,
                                        ;% a "reading mode" with an ambient cursor and a "presentation mode"
                                        ;% with a cursor that is more noticeable and thus easier to spot.
(use-package cursory
  :straight t
  :demand t
  :if (display-graphic-p)
  :config
  (setq cursory-presets
        '((box
           :cursor-color success ; will typically be green
           :blink-cursor-interval 1.2)
          (box-no-blink
           :inherit box
           :blink-cursor-mode -1)
          (bar
           :cursor-type (bar . 2)
           :cursor-color error ; will typically be red
           :blink-cursor-interval 0.8)
          (bar-no-other-window
           :inherit bar
           :cursor-in-non-selected-windows nil)
          (bar-no-blink
           :inherit bar
           :blink-cursor-mode -1)
          (underscore
           :cursor-color warning ; will typically be yellow
           :cursor-type (hbar . 3)
           :blink-cursor-interval 0.3
           :blink-cursor-blinks 50)
          (underscore-no-other-window
           :inherit underscore
           :cursor-in-non-selected-windows nil)
          (underscore-thick
           :inherit underscore
           :cursor-type (hbar . 8)
           :cursor-in-non-selected-windows (hbar . 3))
          (t ; the default values
           :cursor-color unspecified ; use the theme's original
           :cursor-type box
           :cursor-in-non-selected-windows hollow
           :blink-cursor-mode 1
           :blink-cursor-blinks 10
           :blink-cursor-interval 0.2
           :blink-cursor-delay 0.2)))

  ;; I am using the default value of `cursory-latest-state-file'.

  ;; Set last preset or fall back to desired style from
  ;; `cursory-presets'.  Alternatively, use the function
  ;; `cursory-set-last-or-fallback' (can be added to the
  ;; `after-init-hook'.
  (cursory-set-preset (or (cursory-restore-latest-preset) 'box))

  ;; Persist configurations between Emacs sessions.  Also apply the
  ;; :cursor-color again when swithcing to another theme.
  (cursory-mode 1)
  :bind
  ;; We have to use the "point" mnemonic, because C-c c is often the
  ;; suggested binding for `org-capture' and is the one I use as well.
  ("C-c p" . cursory-set-preset))

(message "Finished C packages configurations")


(message "Started D packages configurations")


(use-package dashboard
  :straight t
  :config
  (dashboard-setup-startup-hook)
  (setq initial-buffer-choice (lambda () (get-buffer-create dashboard-buffer-name)))
  ;; Set the title
  (setq dashboard-banner-logo-title "Welcome to Blaine's Emacs")
  ;; Set the banner
  (setq dashboard-startup-banner 'official)
  ;; Value can be:
  ;;  - 'official which displays the official emacs logo.
  ;;  - 'logo which displays an alternative emacs logo.
  ;;  - an integer which displays one of the text banners
  ;;    (see dashboard-banners-directory files).
  ;;  - a string that specifies a path for a custom banner
  ;;    currently supported types are gif/image/text/xbm.
  ;;  - a cons of 2 strings which specifies the path of an image to use
  ;;    and other path of a text file to use if image isn't supported.
  ;;    (cons "path/to/image/file/image.png" "path/to/text/file/text.txt").
  ;;  - a list that can display an random banner,
  ;;    supported values are: string (filepath), 'official, 'logo and integers.
  ;; Content is not centered by default. To center, set
  (setq dashboard-center-content t)
  ;; vertically center content
  (setq dashboard-vertically-center-content t)
  ;; To disable shortcut "jump" indicators for each section, set
  (setq dashboard-show-shortcuts nil)
  (setq dashboard-items '((recents   . 5)
                          (bookmarks . 5)
                          (projects  . 15)
                          (agenda    . 40)
                          (registers . 5)))
  (setq dashboard-startupify-list '(dashboard-insert-banner
                                    dashboard-insert-newline
                                    dashboard-insert-banner-title
                                    dashboard-insert-newline
                                    dashboard-insert-navigator
                                    dashboard-insert-newline
                                    dashboard-insert-init-info
                                    dashboard-insert-items
                                    dashboard-insert-newline
                                    dashboard-insert-footer))
  (setq dashboard-navigation-cycle t)
  (setq dashboard-heading-shorcut-format " [%s]")
  (setq dashboard-item-shortcuts '((recents   . "r")
                                   (bookmarks . "m")
                                   (projects  . "p")
                                   (agenda    . "a")
                                   (registers . "e")))
  (setq dashboard-item-names '(("Recent Files:"               . "Recently opened files:")
                               ("Agenda for today:"           . "Today's agenda:")
                               ("Agenda for the coming week:" . "Agenda:")))
  (dashboard-modify-heading-icons '((recents   . "file-text")
                                    (bookmarks . "book")))
  (setq dashboard-icon-file-height 1.75)
  (setq dashboard-icon-file-v-adjust -0.125)
  (setq dashboard-heading-icon-height 1.75)
  (setq dashboard-heading-icon-v-adjust -0.125)
  (setq dashboard-week-agenda t)
  (setq dashboard-filter-agenda-entry 'dashboard-no-filter-agenda))

(global-set-key (kbd "C-c D D") #'dashboard-refresh-buffer)


(setq-default citar-open-note-function 'my-citar-org-open-notes)


(use-package citar-denote
  :straight t
  :after (citar org denote)
  :custom
  (citar-open-always-create-notes t)
  :config
  (setq citar-denote-file-type 'org)
  (setq citar-denote-title-format "cite:%k - %t")
  :bind
  (:map my-writing-prefix
        ("b c" . citar-create-note)
        ("b n" . citar-denote-open-note)
        ("b x" . citar-denote-nocite))
  (:map org-mode-map
        ("C-c w b k" . citar-denote-add-citekey)
        ("C-c w b K" . citar-denote-remove-citekey)
        ("C-c w b d" . citar-denote-dwim)
        ("C-c w b e" . citar-denote-open-reference-entry))
  :init
  (citar-denote-mode))


(use-package consult-denote
  :straight t
  :bind (:map my-writing-prefix
              ("n s" . consult-denote)))

(use-package denote-explore
  :straight t
  :bind (:map my-writing-prefix
              ;; Statistics
              ("x c" . denote-explore-count-notes)
              ("x C" . denote-explore-count-keywords)
              ("x b" . denote-explore-barchart-keywords)
              ("x e" . denote-explore-barchart-filetypes)
              ;; Random walks
              ("x r" . denote-explore-random-note)
              ("x l" . denote-explore-random-link)
              ("x k" . denote-explore-random-keyword)
              ("x x" . denote-explore-random-regex)
              ;; Denote Janitor
              ("x d" . denote-explore-identify-duplicate-notes)
              ("x z" . denote-explore-zero-keywords)
              ("x s" . denote-explore-single-keywords)
              ("x o" . denote-explore-sort-keywords)
              ("x w" . denote-explore-rename-keyword)
              ;; Visualise denote
              ("x n" . denote-explore-network)
              ("x v" . denote-explore-network-regenerate)
              ("x D" . denote-explore-degree-barchart))
  :config
  ;; Optional: Add which-key descriptions for the prefix
  (when (boundp 'which-key-mode)
    (which-key-add-key-based-replacements
      "C-c w x" "denote-explore"
      "C-c w x c" "count notes"
      "C-c w x C" "count keywords"
      ;; Add more descriptions as needed
      )))


;; [port] added so that the next form finds its package under straight.
(straight-use-package 'denote)
(require 'denote)

;; Define a custom function to create reference notes
(defun create-denote-reference-note ()
  "Create a new reference note with a predefined template."
  (interactive)
  (let* ((title (read-string "Title: "))
         (citekey (read-string "Citekey: "))
         (template (format "* Summary

* Key Points

* Methods

* Results

* Notes

| Location | Notes | Keywords |
|----------+-------+----------|
|          |       |          |
|          |       |          |
|          |       |          |

* References

Bibliography: [[cite:%s]]" citekey)))
    (denote
     title
     '("reference")  ; keywords
     "org"          ; file type
     nil            ; subdirectory
     template)))    ; template content

;; Optional: Add a key binding
(global-set-key (kbd "C-c n r") #'create-denote-reference-note)

;; Add reference to known keywords
(add-to-list 'denote-known-keywords "reference")

;; Consult-Notes for easy access to notes

(use-package consult-notes
  :straight t
  :bind(:map my-writing-prefix
             ("C-c w d f" . consult-notes)
             ("C-c w d g" . consult-notes-search-in-all-notes))
  :init
  (consult-notes-denote-mode))

(message "Finished C packages configurations")



(message "Started D packages configurations")

;;;; Lookup words in the online dictionary
(use-package dictionary
  :straight t
  :custom
  (dictionary-server "dict.org")
  :bind
  (("C-c w s d" . dictionary-lookup-definition)))


(use-package powerthesaurus
  :straight t
  :bind
  (("C-c w s p" . powerthesaurus-transient)))


;;;; dslide for the assembling of slide shows in org-mode
;; Good for slapping together a rough draft before moving on to bemaer.
(use-package dslide
  :straight (dslide :type git :host github
                    :repo "positron-solutions/dslide"))


(use-package djvu
  :straight t)


(use-package dogears
  :straight t
  :bind (:map global-map
              ("M-g d" . dogears-go)
              ("M-g M-b" . dogears-back)
              ("M-g M-f" . dogears-forward)
              ("M-g M-d" . dogears-list)
              ("M-g M-D" . dogears-sidebar)))

(message "Finished D packages configurations")


;;; E
(message "Started E packages configurations")


;;; easy-find
;; [private 2026-11-29] easy-find moved to private-post-init.el.

;;; ebib
;; See https://github.com/Vidianos-Giannitsis/Dotfiles/blob/master/emacs/.emacs.d/libs/zettelkasten.org#ebib for more customization ideas.
(use-package ebib
  :straight t
  :config
  (setq ebib-file-search-dirs '("~/0papersLabeled" "~/0booksLabeled"))
  (setq ebib-file-associations
        '(("pdf" . find-file)))
  ;; (setq ebib-file-associations
  ;;     '(("pdf" . (lambda (file) (find-file file) (pdf-view-mode)))))
  (setq ebib-preload-bib-files (quote ("~/globalbibtex/global.bib")))
  ;; [private 2026-11-29] The setting of ebib-notes-directory moved to private-post-init.el.
  (setq ebib-notes-file-extension "org")  ; or "txt" if you prefer  No note include the period.
  (setq ebib-notes-template "* %T\n:PROPERTIES:\n:CREATED: %t\n:END:\n\n")
  (setq ebib-reading-list-file (expand-file-name "~/0papersLabeled/readingList.org"))
  (setq ebib-extra-fields
        '((keywords "Keywords" t)
          (projects "Projects" t)
          (readstatus "ReadStatus" t)
          (priority "Priority" t)
          (notes "Notes" t)))
  )
(global-set-key (kbd "C-c e") 'ebib)

(defun ebib-edit-annote ()
  "Edit annote field of entry."
  (interactive)
  (ebib-edit-field "annote"))


(defun ebib-list-recent (days)
  "List entries created in the last DAYS days."
  (interactive "nNumber of days: ")
  ;; Save the database's current filter, if there is one.
  (let ((filter (ebib-db-get-filter ebib--cur-db)))
    (when filter (setq ebib--filters-last-filter filter)))
  (let*
	  ;; Calculate the from-date in Emacs' time format.
	  ((date (time-subtract (current-time) (days-to-time days)))
	   ;; Create a Lisp expression that will function as the filter.
	   (filter `(ebib--newer-than (quote ,date))))
    ;; Install it as the current database's filter.
    (ebib-db-set-filter filter ebib--cur-db)
    ;; Update the current entry key.
    (ebib-db-set-current-entry-key (ebib--get-key-at-point) ebib--cur-db)
    ;; Update the display, so that only filtered entries are visible.
    (ebib--update-buffers)))

(defun ebib--newer-than (date)
  "Function for use in filters.
Return t if the entry being tested is newer than DATE.  DATE must
be a list of the format returned by `current-time' and is
compared to the timestamp of the entry being tested.  If the
entry has no timestamp, or a timestamp that cannot be converted
into a date representation, return nil."
  (let ((timestamp (cdr (assoc-string "urldate" ebib-entry))))
    (when (and timestamp
	           (setq timestamp (ignore-errors (date-to-time timestamp))))
      (time-less-p date timestamp))))


(use-package eca
  :straight (eca :type git
                 :host github
                 :repo "editor-code-assistant/eca-emacs"
                 :files ("*.el"))
  :commands (eca eca-restart eca-stop)
  :custom
  ;; Put the chat window on the right side of the frame.
  (eca-chat-window-side 'right)
  (eca-chat-window-width 0.40))
(setq eca-chat-custom-model "ollama/qwen4:latest")


;; Emacs startup error related to the xref feature conflict in your straight.el package management setup.
;; This is a common issue when Emacs's built-in packages conflict with straight.el's builds.
;; eldoc-mouse depends on xref.
;; I have xref installed via straight while it is also built-in.

(when (fboundp 'straight-use-package)
  (straight-use-package
   '(xref :type built-in)))

;;; eldoc-mouse
;; replace <f1> <f1> to a key you like, "C-h ." maybe. Displaying document on a popup when you press a key.
(use-package eldoc-mouse
  :straight t
  :bind (:map eldoc-mouse-mode-map
              ("C-h ." . eldoc-mouse-pop-doc-at-cursor)) ;; optional
  ;; enable mouse hover for eglot managed buffers, and emacs lisp buffers. ;; optional
  :hook (eglot-managed-mode emacs-lisp-mode))


;;;; ediff
;; [private 2026-11-29] my-ediff moved to private-post-init.el.


(use-package ef-themes
  :straight t
  :bind
  (("<f5>" . ef-themes-select)
   ("C-<f5>" . ef-themes-toggle)
   ("M-<f5>" . ef-themes-load-random))
  :config
  (setq ef-themes-mixed-fonts t)
  (setq ef-themes-italic-constructs t)
  (setq ef-themes-to-toggle '(ef-melissa-light ef-melissa-dark))
  (ef-themes-select 'ef-melissa-light))


;;;; eglot
(require 'eglot)
(add-hook 'python-mode-hook 'eglot-ensure)

;; Prevent eglot from claiming buffers that lsp-ltex-plus should manage.
;; harper-ls and ltex-ls-plus serve the same purpose (grammar checking),
;; but ltex-ls-plus is more capable for academic writing.
(with-eval-after-load 'eglot
  (setq eglot-server-programs
        (seq-remove (lambda (entry)
                      (and (listp entry)
                           (listp (car entry))
                           (seq-some (lambda (mode)
                                       (memq mode '(org-mode markdown-mode text-mode)))
                                     (car entry))))
                    eglot-server-programs)))

;; >>> Ported from ~/e30fewpackages/init.el, source lines 2880 to 2881.
                                        ; ;;;; eglot-ltex-plus
                                        ; (use-package eglot-ltex-plus
                                        ;     :straight (:host github :repo "emacs-languagetool/eglot-ltex-plus")
                                        ; ;; Start the checker automatically in the buffers where you write prose.
                                        ;     :hook ((LaTeX-mode latex-mode org-mode markdown-mode) . eglot-ensure)
                                        ;     :init
                                        ; ;; Point Emacs at the server folder that Homebrew installed.
                                        ; ;; First run  brew --prefix ltex-ls-plus  in a terminal, then confirm the
                                        ; ;; folder set below actually contains a bin/ltex-ls-plus launcher.
                                        ; ;; If it does not, set eglot-ltex-plus-server-path by hand to the folder
                                        ; ;; that does. This is the one brittle line, so verify it once.
                                        ; (setq eglot-ltex-plus-server-path
                                        ; (let ((prefix (ignore-errors
                                        ; (string-trim
                                        ; (shell-command-to-string
                                        ; "brew --prefix ltex-ls-plus")))))
                                        ; (when (and prefix (file-directory-p prefix))
                                        ; (expand-file-name "libexec" prefix)))
                                        ; eglot-ltex-plus-communication-channel 'stdio))

                                        ;
                                        ; (use-package lsp-mode
                                        ; :straight t
                                        ; :commands (lsp lsp-deferred)
                                        ; :hook ((LaTeX-mode latex-mode org-mode markdown-mode) . lsp-deferred)
                                        ; :custom
                                        ; ;; Keep the LTeX+ Java process warm between buffers so later files check
                                        ; ;; almost instantly rather than paying a cold start each time.
                                        ; (lsp-keep-workspace-alive t))
                                        ;
                                        ; (use-package lsp-ltex-plus
                                        ; :straight (lsp-ltex-plus :type git :host github
                                        ; :repo "ltex-plus/emacs-ltex-plus")
                                        ; :defer t
                                        ; :after lsp-mode
                                        ; :custom
                                        ; (lsp-ltex-plus-ltex-ls-path "~/.emacs.d/ltex-ls-plus-18.7.0")
                                        ; :init
                                        ; (lsp-ltex-plus-enable-for-modes
                                        ; :restrict-to '(latex-mode LaTeX-mode org-mode markdown-mode)))



                                        ; ;;;; ltex-plus transient menu invoked with C-c x g
                                        ; (require 'transient)
                                        ; (defvar blaine/ltex-language "en-US"
                                        ; "Current LanguageTool variety for LTeX+ in this buffer.")
                                        ; (defun blaine/ltex-set-language (lang)
                                        ; "Set the LTeX+ checking LANGUAGE for this buffer and reconnect."
                                        ; (interactive
                                        ; (list (completing-read "Language: "
                                        ; '("en-US" "en-GB" "de-DE" "fr" "es")
                                        ; nil t nil nil blaine/ltex-language)))
                                        ; (setq-local blaine/ltex-language lang)
                                        ; (setq-local eglot-workspace-configuration
                                        ; `(:ltex-ls-plus (:language ,lang)))
                                        ; (when (eglot-current-server)
                                        ; (eglot-reconnect (eglot-current-server))))
                                        ; (transient-define-prefix blaine/grammar-menu ()
                                        ; "Grammar and spelling actions backed by the LTeX+ language server."
                                        ; ["Navigate"
                                        ; ("n" "Next problem"      flymake-goto-next-error)
                                        ; ("p" "Previous problem"  flymake-goto-prev-error)
                                        ; ("l" "List all problems" flymake-show-buffer-diagnostics)]
                                        ; ["Fix at point"
                                        ; ("a" "Suggestion / add to dictionary / ignore" eglot-code-actions)]
                                        ; ["Server"
                                        ; ("L" "Change language"   blaine/ltex-set-language)
                                        ; ("r" "Restart checker"   eglot-reconnect)
                                        ; ("q" "Quit"              transient-quit-one)])
                                        ; (global-set-key (kbd "C-c x g") #'blaine/grammar-menu)
                                        ;


;;;; ekg
(use-package ekg
  :straight t)
;; <<< End of block ported from source lines 2880 to 2881.




;; elfeed debugging
(use-package elfeed
  :straight t
  :config
  ;; Your elfeed configuration here
  )

(use-package elfeed-org
  :after elfeed
  :custom
  (rmh-elfeed-org-files
   (list "~/minimal-emacs.d/elfeed.org"))
  )

(with-eval-after-load 'elfeed
  (elfeed-org))

;; Remove all elfeed-score hooks for debugging
(remove-hook 'elfeed-new-entry-hook #'elfeed-score-scoring-score-entry)
(remove-hook 'elfeed-search-mode-hook #'elfeed-score-load-score-file)


;; elisp-lint
(use-package elisp-lint
  :straight t)

;; emacs
(use-package emacs
  :straight t
  :init (setq use-short-answers t)
  )


;;;; emacsql
(use-package emacsql
  :straight t)

;; efrit.el adds its core, interfaces, support, dev, and tools subdirectories to the
;; load path relative to its own location, so :files keeps that layout in the build.
(use-package efrit
  :straight (efrit :type git :host github
                   :repo "steveyegge/efrit"
                   :files ("lisp/*.el"
                           ("core" "lisp/core/*.el")
                           ("interfaces" "lisp/interfaces/*.el")
                           ("support" "lisp/support/*.el")
                           ("dev" "lisp/dev/*.el")
                           ("tools" "lisp/tools/*.el")))
  :demand t)


(use-package index-extract
  :straight (index-extract :type git :host github
                           :repo "MooersLab/extract-index-el"
                           :files ("index-extract.el"))
  :demand t)

(setq index-extract-default-directory (expand-file-name "~/2026words/Content/")
      index-extract-root-directory    (expand-file-name "~/2026words/Content/")
      index-extract-default-days      7)

(use-package list-extract
  :straight (list-extract :type git :host github
                          :repo "MooersLab/extract-list-el"
                          :files ("list-extract.el"))
  :demand t)

(setq list-extract-default-directory "~/2026words/Content/"
      list-extract-root-directory    "~/2026words/Content/"
      list-extract-default-days      7)

(use-package word-extract
  :straight (word-extract :type git :host github
                          :repo "MooersLab/extract-word-el"
                          :files ("word-extract.el"))
  :demand t)

(setq word-extract-default-directory "~/2026words/Content/"
      word-extract-root-directory    "~/2026words/Content/"
      word-extract-default-days      7)

(message "End E packages configurations")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 3527 to 4840.
;;; F
(message "Start F packages configurations")
;;;; Check spelling with flyspell and hunspell


(defcustom ews-hunspell-dictionaries "en_US"
  "Comma-separated list of Hunspell dictionaries.")

;; Org-roam template section
(setq org-roam-capture-templates
      '(("n" "normal" plain
         "%?"
         :if-new (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :note:\n#+date: %U")
         :unnarrowed t)

        ("l" "literature note" plain
         (file "~/org-roam/templates/literature-template.org")
         :if-new (file+head "literature/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :literature:\n#+date: %U\n")
         :unnarrowed t)

        ("f" "fleeting note" plain
         (file "~/org-roam/templates/fleeting-template.org")
         :if-new (file+head "fleeting/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :fleeting:\n#+date: %U\n")
         :unnarrowed t)

        ("p" "permanent note" plain
         (file "~/org-roam/templates/permanent-template.org")
         :if-new (file+head "permanent/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :permanent:\n#+date: %U")
         :unnarrowed t)

        ("s" "structure/synthesis" plain
         (file "~/org-roam/templates/structure-template.org")
         :if-new (file+head "structure/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :structure:\n#+date: %U\n")
         :unnarrowed t)

        ("h" "ZK hub/index" plain
         (file "~/org-roam/templates/zhub-template.org")
         :if-new (file+head "zhubs/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :zhub:\n#+date: %U\n")
         :unnarrowed t)

        ("j" "PARA hub/index" plain
         (file "~/org-roam/templates/phub-template.org")
         :if-new (file+head "phubs/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :phub:\n#+date: %U\n")
         :unnarrowed t)

        ("k" "zk keywords" plain
         (file "~/org-roam/templates/zkeyword-template.org")
         :if-new (file+head "zkeywords/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :zkeyword:\n#+date: %U\n")
         :unnarrowed t)

        ("y" "PARA keywords" plain
         (file "~/org-roam/templates/pkeyword-template.org")
         :if-new (file+head "pkeywords/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :pkeyword:\n#+date: %U\n")
         :unnarrowed t)

        ("o" "Protocols" plain
         (file "~/org-roam/templates/protocols-template.org")
         :if-new (file+head "protocols/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :protocols:\n#+date: %U\n")
         :unnarrowed t)

        ("e" "Enhanced Annotated Bibliography" plain
         (file "~/org-roam/templates/eab-template.org")
         :if-new (file+head "eab/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :eab:\n#+date: %U\n")
         :unnarrowed t)

        ("p" "PARA Projects" plain
         (file "~/org-roam/templates/projects-template.org")
         :if-new (file+head "projects/%<%Y%m%d%H%M%S>-${slug}.org"
                            "#+title: ${title}\n#+filetags: :project:\n#+date: %U\n")
         :unnarrowed t)))

 (use-package ess
   :straight t
   :init (require 'ess-site))



;;; F
(message "Start F packages configurations")
;;;; Check spelling with flyspell and hunspell


(defcustom ews-hunspell-dictionaries "en_US"
  "Comma-separated list of Hunspell dictionaries."
  :group 'ews
  :type 'list)

;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (setq-default ispell-program-name "/opt/homebrew/bin/hunspell")
;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (setq ispell-really-hunspell t)

                                        ; (use-package flyspell
                                        ;     :straight t
                                        ;     :after ispell
                                        ;     :custom
                                        ;     (ispell-program-name "hunspell")
                                        ;     (ispell-dictionary ews-hunspell-dictionaries)
                                        ;     (flyspell-mark-duplications-flag nil) ;; Writegood mode does this
                                        ;     (org-fold-core-style 'overlays) ;; Fix Org mode bug
                                        ;     :config
                                        ;     (ispell-set-spellchecker-params)
                                        ;     (ispell-hunspell-add-multi-dic ews-hunspell-dictionaries)
                                        ;     :hook
                                        ;     (text-mode . flyspell-mode)
                                        ;     :bind
                                        ;     (("C-c w s s" . ispell)
                                        ;      ("C-;"       . flyspell-auto-correct-previous-word)))


;;;; frame-tabs
                                        ;% This package is fanstastic! I love the tiny tabs.
                                        ;% They ease navigating between buffers, especially when using emacsclient.
;; [frame-tabs 2026-11-25] Removed at Blaine's request. See the note near line 1471.
                                        ; (frame-tabs-mode)



                                        ; (global-flycheck-mode +1)
                                        ;
                                        ;
                                        ; ;; Ensure let-alist is available
                                        ; (unless (package-installed-p 'let-alist)
                                        ;   (package-refresh-contents)
                                        ;   (package-install 'let-alist))
                                        ;
                                        ; (require 'let-alist)
                                        ;
                                        ; ;; Define the missing textlint parser function
                                        ; (defun flycheck-parse-textlint (output checker buffer)
                                        ;   "Parse textlint errors from JSON OUTPUT.
                                        ; CHECKER and BUFFER denote the checker and buffer for the parsed OUTPUT."
                                        ;   (let ((json-array-type 'list))
                                        ;     (let ((errors (json-read-from-string output)))
                                        ;       (mapcar (lambda (err)
                                        ;                 (let-alist err
                                        ;                   (let-alist .message
                                        ;                     (flycheck-error-new-at
                                        ;                      (or .line 1)
                                        ;                      (or .column 1)
                                        ;                      (pcase .severity
                                        ;                        ("error" 'error)
                                        ;                        ("warning" 'warning)
                                        ;                        (_ 'warning))
                                        ;                      .message
                                        ;                      :id .ruleId
                                        ;                      :checker checker
                                        ;                      :buffer buffer
                                        ;                      :filename (buffer-file-name buffer)))))
                                        ;               errors))))
                                        ;
                                        ; ;; flyover
                                        ; ;% https://github.com/konrad1977/flyover
                                        ; (use-package flyover
                                        ;   :straight t
                                        ;   :after flycheck
                                        ;   :hook (flycheck-mode . flyover-mode))
                                        ;
                                        ;
                                        ;
                                        ; ;; Set up the NODE_PATH environment variable
                                        ; (defun set-nvm-node-path ()
                                        ;   "Set the NODE_PATH environment variable based on the active NVM version."
                                        ;   (interactive)
                                        ;   (let ((nvm-path "~/.nvm/versions/node/v23.3.0/lib/node_modules"))
                                        ;     (setenv "NODE_PATH" nvm-path)))
                                        ;
                                        ; ;; Call this function when Emacs starts
                                        ; (set-nvm-node-path)
                                        ;
                                        ; ;; Configure textlint for Flycheck
                                        ; (with-eval-after-load 'flycheck
                                        ;   ;; Point to the NVM version of textlint
                                        ;   (setq flycheck-textlint-executable "~/.nvm/versions/node/v23.3.0/bin/textlint")
                                        ;
                                        ;   ;; Point to your config file
                                        ;   (setq flycheck-textlint-config
                                        ;         (expand-file-name "~/.textlintrc"))
                                        ;
                                        ;   ;; Define the textlint checker
                                        ;   (flycheck-define-checker textlint
                                        ;     "A linter for textlint."
                                        ;     :command ("textlint"
                                        ;               "--format" "json"
                                        ;               (config-file "--config" flycheck-textlint-config)
                                        ;               source)
                                        ;     :error-parser flycheck-parse-textlint
                                        ;     :modes (text-mode org-mode markdown-mode)
                                        ;     :working-directory (lambda (_) default-directory))
                                        ;
                                        ;   ;; Add the checker to the list
                                        ;   (add-to-list 'flycheck-checkers 'textlint))
                                        ;
                                        ; ;; Enable flyover-mode globally
                                        ; (add-hook 'flycheck-mode-hook #'flyover-mode)
                                        ;
                                        ; ;; Configure which error levels to display
                                        ; ;; Possible values: error, warning, info
                                        ; (setq flyover-levels '(error warning info))  ; Show all levels
                                        ; ;; (setq flyover-levels '(error warning))    ; Show only errors and warnings
                                        ; ;; (setq flyover-levels '(error))            ; Show only errors
                                        ;
                                        ; ;; Use theme colors for error/warning/info faces
                                        ; (setq flyover-use-theme-colors t)
                                        ;
                                        ; ;; Adjust background lightness (lower values = darker)
                                        ; (setq flyover-background-lightness 45)
                                        ;
                                        ; ;; Make icon background darker than foreground
                                        ; (setq flyover-percent-darker 40)
                                        ;
                                        ; (setq flyover-text-tint 'lighter) ;; or 'darker or nil
                                        ;
                                        ; ;; "Percentage to lighten or darken the text when tinting is enabled."
                                        ; (setq flyover-text-tint-percent 50)
                                        ;
                                        ;
                                        ; ;; Once enabled, flyover will automatically display error messages as overlays below the corresponding line. The overlays will:
                                        ; ;;
                                        ; ;; - Show errors in red with appropriate background
                                        ; ;; - Display warnings in yellow/orange
                                        ; ;; - Show information messages in green
                                        ; ;; - Highlight code snippets and symbols in messages
                                        ; ;; - Update in real-time as you type
                                        ; ;; - Clear automatically when errors are fixed
                                        ;
                                        ;
                                        ; ;; Choose which checkers to use (flycheck, flymake, or both)
                                        ; (setq flyover-checkers '(flycheck flymake))
                                        ;
                                        ; ;; Enable debug messages
                                        ; (setq flyover-debug nil)
                                        ;
                                        ; ;; Time in seconds to wait before checking and displaying errors after a change
                                        ; (setq flyover-debounce-interval 0.2)
                                        ;
                                        ; ;; Number of lines below the error line to display the overlay
                                        ; ;; Default is 1 (next line), set to 0 for same line, 2 for two lines below, etc.
                                        ; (setq flyover-line-position-offset 1)
                                        ;
                                        ; ;; Enable wrapping of long error messages across multiple lines
                                        ; (setq flyover-wrap-messages t)
                                        ;
                                        ; ;; Maximum length of each line when wrapping messages
                                        ; (setq flyover-max-line-length 80)
                                        ;
                                        ; ;;; Icons
                                        ; (setq flyover-info-icon "i")
                                        ; (setq flyover-warning-icon "!")
                                        ; (setq flyover-error-icon "x")
                                        ;
                                        ; ;;; Icon padding
                                        ;
                                        ; ;;; You might want to adjust this setting if you icons are not centererd or if you more or less space.fs
                                        ; (setq flyover-icon-left-padding 0.9)
                                        ; (setq flyover-icon-right-padding 0.9)
                                        ;
                                        ;
                                        ; ;; Customizing Error Indicators
                                        ; ;% You can customize the appearance of the error indicators using various line and arrow styles through the flyover-virtual-line-type variable:
                                        ;
                                        ; (setq flyover-virtual-line-type 'curved-dotted-arrow)
                                        ;
                                        ; ;;; Overide virtual-line-type with your own
                                        ; (setq flyover-virtual-line-icon "L--") ;;; default its nil
                                        ;
                                        ;
                                        ; ;;; Hide checker name for a cleaner UI
                                        ; (setq flyover-hide-checker-name t)
                                        ;
                                        ; ;;; show at end of the line instead.
                                        ; (setq flyover-show-at-eol t)
                                        ;
                                        ; ;;; Hide overlay when cursor is at same line, good for show-at-eol.
                                        ; (setq flyover-hide-when-cursor-is-on-same-line t)
                                        ;
                                        ; ;;; Show an arrow (or icon of your choice) before the error to highlight the error a bit more.
                                        ; (setq flyover-show-virtual-line t)
                                        ;
                                        ; (use-package flycheck-checkbashisms
                                        ;   :straight t
                                        ;   :config
                                        ;   (flycheck-checkbashisms-setup))
                                        ;
                                        ; ;; Check 'echo -n' usage
                                        ; (setq flycheck-checkbashisms-newline t)
                                        ;
                                        ; ;; Check non-POSIX issues but required to be supported  by Debian Policy 10.4
                                        ; ;; Setting this variable to non nil made flycheck-checkbashisms-newline effects
                                        ; ;; regardless of its value
                                        ; (setq flycheck-checkbashisms-posix t)


(require 'flymake)

(defun my/flymake-toggle-diagnostics-buffer ()
  (interactive)
  ;; Check if we are in the diagnostics buffer.
  (if (string-search "*Flymake diagnostics" (buffer-name))
      (delete-window)
    (progn
      ;; Activate the Flymake diagnostics buffer.
      ;; and switch to it
      (flymake-show-buffer-diagnostics)
      (let ((name (flymake--diagnostics-buffer-name)))
        (if (get-buffer name)
            (switch-to-buffer-other-window name)
          (error "No Flymake diagnostics buffer found")
          )))))

(global-set-key [(f7)] #'my/flymake-toggle-diagnostics-buffer)

(message "Finished F packages configurations")


(message "Start G packages configurations")

(message "gptel config started")
                                        ; ;;;; gptel - local only (WORKING VERSION)
                                        ; (use-package gptel
                                        ;   :straight t
                                        ;   :config
                                        ;   ;; Disable all API key detection
                                        ;   (setq gptel--get-api-key (lambda (&rest args) nil))
                                        ;
                                        ;   ;; Force local-only configuration
                                        ;   (setq gptel-backend
                                        ;         (gptel-make-ollama "Local-Ollama"
                                        ;           :host "localhost:11434"
                                        ;           :stream t
                                        ;           :models '(mistral:latest)))
                                        ;
                                        ;   (setq gptel-model 'mistral:latest
                                        ;         gptel--known-backends nil))

                                        ; (use-package gptel
                                        ;     :straight t
                                        ;     :config
                                        ; ;; Define missing variable that gptel-agent needs
                                        ;     (defvar gptel--tool-preview-alist nil
                                        ;         "Alist of tool previews for gptel-agent.")
                                        ; ;; Disable all API key detection for local-only use
                                        ;         (setq gptel--get-api-key (lambda (&rest args) nil))
                                        ;         ;; Force local-only configuration with Ollama
                                        ;         (setq gptel-backend
                                        ;         (gptel-make-ollama "Local-Ollama"
                                        ;         :host "localhost:11434"
                                        ;         :stream t
                                        ;         :models '(mistral:latest)))
                                        ;         (setq gptel-model 'mistral:latest
                                        ;         gptel--known-backends nil))
(straight-use-package 'gptel)
(require 'gptel)

;; Set up the GPT-EL agent
                                        ; (setq gptel-agent-setup
                                        ;       '((:model "qwen3-coder:30b"
                                        ;          :endpoint "http://localhost:11434"
                                        ;          :tools '("web-search" "calculator" "code-executor")
                                        ;          :tool-calling t)))



                                        ; ;; Install gptel-agent without byte-compilation to avoid errors
                                        ; (use-package gptel-agent
                                        ;     :straight (gptel-agent
                                        ;         :type git
                                        ;         :host github
                                        ;         :repo "karthink/gptel-agent"
                                        ;         :files ("*.el")
                                        ;         :no-byte-compile t)
                                        ;         :after gptel
                                        ;         :demand t
                                        ;         :config
                                        ; (message "gptel-agent loaded successfully"))

;; qwen2.5:14b and llama3.1:latest also have tool support
;; Install and configure gptel-agent for qwen3-coder:30b with tool support
(straight-use-package 'gptel-agent)
(require 'gptel-agent)

;; Configure gptel-agent to use qwen3-coder:30b
(setq gptel-agent-model "qwen3-coder:30b")

;; Enable tool calling support
(setq gptel-agent-tools-enabled t)

;; Set up the tool calling configuration
(setq gptel-agent-tool-callers
      '(("web-search" . "web-search")
        ("calculator" . "calculator")
        ("code-executor" . "code-executor")))

;; Configure the endpoint for Ollama
(setq gptel-agent-endpoint "http://localhost:11434")

;; Set up tool calling with proper function definitions
(setq gptel-agent-tool-definitions
      '((web-search
         :name "web-search"
         :description "Search the web for information"
         :parameters
         (:type "object"
                :properties
                (:query
                 (:type "string"
                        :description "The search query"))
                :required '("query")))
        (calculator
         :name "calculator"
         :description "Perform mathematical calculations"
         :parameters
         (:type "object"
                :properties
                (:expression
                 (:type "string"
                        :description "Mathematical expression to evaluate"))
                :required '("expression")))
        (code-executor
         :name "code-executor"
         :description "Execute code in a sandboxed environment"
         :parameters
         (:type "object"
                :properties
                (:code
                 (:type "string"
                        :description "Code to execute"))
                :required '("code")))))

;; Enable tool calling in gptel-agent
(setq gptel-agent-enable-tool-calling t)

;; Configure gptel to use the agent
(setq gptel-agent-use-agent t)

;; Set up the agent with proper tool calling
                                        ; (gptel-agent-setup
                                        ;  :model "qwen3-coder:30b"
                                        ;  :endpoint "http://localhost:11434"
                                        ;  :tools '("web-search" "calculator" "code-executor")
                                        ;  :tool-calling t)

;; Optional: Set up key bindings for tool calling
(define-key gptel-mode-map (kbd "C-c t") 'gptel-agent-tool-call)

(use-package gptel-quick
  :straight
  (:repo "karthink/gptel-quick"
         :host github
         :type git
         :files ("*.el")))
;; [port] wrapped because embark is loaded lazily in this configuration.
(with-eval-after-load 'embark
  (keymap-set embark-general-map "?" #'gptel-quick))
;; Start grip when opening a markdown/org buffer
;; Depends on install of the Python program grip.
;; Depends on Emacs compiled with xwidgets.
(add-hook 'markdown-mode-hook #'grip-mode)
;; (add-hook 'org-mode-hook #'grip-mode)


;; [private 2026-11-29] gptel-inline moved to private-post-init.el.

(message "Finished gptel configuration")

(use-package grip-mode
  :straight t
  :after markdown-mode
  :custom (grip-command 'auto) ; auto, grip, go-grip or mdopen
  :bind (:map markdown-mode-command-map
              ("g" . grip-mode)))


(use-package general
  :demand t
  :straight t)

;; Grammar-card accepts suggestion with RET or TAB
(setq grammar-card-ret-accepts t
        grammar-card-quick-accept-keys '("TAB"))
(use-package posframe :straight t)
(use-package grammar-card
    :straight (grammar-card :type git :host github :repo "MooersLab/grammar-card-el")
    :hook ((org-mode markdown-mode LaTeX-mode text-mode) . grammar-card-mode)
    :custom
    (grammar-card-language "en-US"))
;;; Set LANGUAGETOOL_API_KEY in .zshenv
 (setq grammar-card-server-url "https://api.languagetoolplus.com"
          grammar-card-username "bmooers1@gmail.com"
          grammar-card-api-key (getenv "LANGUAGETOOL_API_KEY"))



;;; for local hosting (setq grammar-card-server-url "http://localhost:8081")

(message "Finished G packages configurations")


(message "Start H packages configurations")

;;; highlight-indent-guides
                                        ; (use-package highlight-indent-guides
                                        ;   :straight t)
                                        ; (add-hook 'org-mode-hook 'highlight-indent-guides-mode)
                                        ; (add-hook 'prog-mode-hook 'highlight-indent-guides-mode)

(use-package hintsight
    :straight (hintsight :type git :host github :repo "agzam/hintsight.el")
    :after completion-preview
    :config
    (hintsight-mode)
(add-hook 'completion-at-point-functions #'hintsight-completion-at-point)
(setopt completion-preview-sort-function #'hintsight-sort))

(use-package highlight-indent-guides
  :straight t
  :hook
  ((prog-mode . highlight-indent-guides-mode)
   (org-mode . highlight-indent-guides-mode)
   (latex-mode . highlight-indent-guides-mode)
   (markdown-mode . highlight-indent-guides-mode))
  :config
  (setq highlight-indent-guides-method 'character)
  (setq highlight-indent-guides-responsive 'top)
  (setq highlight-indent-guides-character ?\|))


;;; howm, note managment for the lazy

(use-package howm
  :straight t
  :init
  (setq howm-directory "~/Howm")
  (setq howm-home-directory howm-directory)
  (setq howm-file-name-format "%Y-%m-%d-%H%M%S.md")
  (setq howm-view-title-header "#")
  ;; This binding is only needed if you want to use Howm in Org files!
  (setq howm-prefix (kbd "C-c ;"))
  :bind*
  ;; Conveniently open the Howm menu with "C-c ; ;".
  ("C-c ; ;" . howm-menu))


(use-package howm-todo
  :straight (howm-todo :type git
                       :host github
                       :repo "MooersLab/howm-todo-el")
  :commands (howm-todo-prioritize-region
             howm-todo-strip-region
             howm-todo-sort-region
             howm-todo-add-project-tag
             howm-todo-tag-region)
  :custom
  (howm-todo-db-path (expand-file-name "~/6003TimeTracking/cb/tenKprojects.db")))

(define-key global-map (kbd "C-c y p") #'howm-todo-prioritize-region)
(define-key global-map (kbd "C-c y s") #'howm-todo-strip-region)
(define-key global-map (kbd "C-c y o") #'howm-todo-sort-region)
(define-key global-map (kbd "C-c y t") #'howm-todo-add-project-tag)
(define-key global-map (kbd "C-c y T") #'howm-todo-tag-region)



                                        ; ;;; hyperbole
                                        ; (use-package hyperbole
                                        ;     :straight t
                                        ;     :config
                                        ;     (require 'hyperbole)
                                        ;     :bind* ("<H-return>" . hkey-either))

(message "Finished H packages configurations")


(message "Started I packages configurations")
;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (use-package ispell
                                        ;   :custom
                                        ;   (ispell-program-name (executable-find "hunspell"))
                                        ;   :config
                                        ;   (when (eq system-type 'darwin)
                                        ;     ;; Check if hunspell is available
                                        ;     (when (executable-find "hunspell")
                                        ;       ;; Set up dictionary paths
                                        ;       (setq ispell-hunspell-dict-paths-alist
                                        ;             `(("en_US" ,(expand-file-name "/opt/homebrew/share/hunspell/en_US.aff"))))
                                        ;
                                        ;       ;; Define available dictionaries
                                        ;       (setq ews-hunspell-dictionaries "en_US")
                                        ;
                                        ;       ;; Set up dictionary configuration
                                        ;       (setq ispell-local-dictionary-alist
                                        ;             '(("en_US" "[[:alpha:]]" "[^[:alpha:]]" "[']" nil ("-d" "en_US") nil utf-8)))
                                        ;
                                        ;       ;; Set default dictionary
                                        ;       (setq ispell-dictionary "en_US")))
                                        ;
                                        ;   ;; Create personal dictionary directory if needed
                                        ;   (unless (file-exists-p "~/.hunspell")
                                        ;     (make-directory "~/.hunspell" t)))
(message "Finished I packages configurations")


(message "Started J packages configurations")
;;;; Jinx
                                        ;% The enhancted spell checker.
                                        ;% Uses fewer resources than flyspell and is faster.
                                        ;% https://github.com/minad/jinx/wiki
;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (use-package jinx
                                        ;   :straight (jinx :type git :host github :repo "minad/jinx")
                                        ;   :hook (emacs-startup . global-jinx-mode)
                                        ;   :bind (("M-$" . jinx-correct)
                                        ;          ("C-M-$" . jinx-languages)))
                                        ;
                                        ; ;% Enable Jinx globally
;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (add-hook 'emacs-startup-hook #'global-jinx-mode)

;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (keymap-global-set "M-$" #'jinx-correct)
;; [port] left commented out. It conflicts with the Aspell and Flyspell setup near the top of this file.
                                        ; (keymap-global-set "C-M-$" #'jinx-languages)
(message "Finished J packages configurations")


(message "Started K packages configurations")
;;; K
(use-package keycast
  :straight t
  :config
  ;; Choose ONE of these display methods:

  ;; Option A: Show in the mode line (most common)
  ;;(keycast-mode-line-mode 1)

  ;; Option B: Show in the header line instead
  (keycast-header-line-mode 1)

  ;; Option C: Show in the tab bar
  ;; (keycast-tab-bar-mode 1)

  ;; Option D: Dedicated log buffer (M-x keycast-log-mode)
  ;; (keycast-log-mode 1)

  :custom
  ;; Format: %k = key, %K = key with padding, %c = command, %r = repeat count
  (keycast-mode-line-format "%2s%k%2s%c%R")

  ;; How long (in seconds) the key stays visible after you press it
  (keycast-mode-line-remove-tail-elements nil)

  ;; Commands to suppress (self-insert-command is noisy)
  (keycast-substitute-alist
   '((self-insert-command "." "Typing…")
     (org-self-insert-command "." "Typing…")
     (mouse-event-p nil nil)       ;; Hide mouse events
     (mouse-set-point nil nil)
     (mwheel-scroll nil nil))))

(message "Finished K packages configurations")

(message "Started L packages configurations")
;;; L

;;; Latex-babel-el

(use-package latex-babel
  :straight (:type git :host github
             :repo "MooersLab/latex-babel-el"
             :files ("*.el" "latex-babel.sty"))
  :hook ((LaTeX-mode latex-mode) . latex-babel-mode)
  :config
  (org-babel-do-load-languages 'org-babel-load-languages
                               '((python . t) (R . t) (shell . t) (emacs-lisp . t))))


;;;; llm
(use-package llm
  :straight t)

;; [port] added. The language servers, including ltex-ls-plus and its bundled JDK, are still
;; installed under the old configuration. This must be set before lsp-mode loads.
(setq lsp-server-install-dir (expand-file-name "~/e30fewpackages/.cache/lsp/"))
(setq lsp-keymap-prefix "C-c l")

(use-package lsp-mode
  :straight t
  :commands (lsp lsp-deferred)
  :custom
  (lsp-keymap-prefix "C-c l")
  :hook
  (lsp-mode . lsp-enable-which-key-integration)
  :init
  ;; Increase read throughput from LSP processes.
  ;; The default 1 KB is too small; 1 MB is the widely
  ;; recommended value for lsp-mode.
  (setq read-process-output-max (* 1024 1024))

  ;; Raise the GC threshold during LSP operation to reduce
  ;; micro-pauses.  Think of it as giving Emacs a larger
  ;; workbench so it does not have to stop and clean up
  ;; as often.
  (setq gc-cons-threshold (* 100 1024 1024))

  ;; Name the session by project root for clarity.
  (setq lsp-session-file (expand-file-name
                          ".lsp-session-v1"
                          user-emacs-directory))
  :config
  ;; Breadcrumb header line: shows the current heading path.
  ;; Useful when editing deep inside a nested org document.
  (setq lsp-headerline-breadcrumb-enable t)

  ;; Keep the modeline indicator compact.
  (setq lsp-modeline-diagnostics-enable t)
  (setq lsp-modeline-diagnostics-scope :workspace))



; (use-package latex-fold-subsections
;   :straight (latex-fold-subsections :type git :host github
;                                     :repo "MooersLab/latex-fold-subsections")
;   :hook (LaTeX-mode . latex-fold-subsections-mode)
;   :bind-keymap ("C-c f" . latex-fold-subsections-command-map))




;;;; lsp-latex
(use-package lsp-latex
  :straight t
  :after lsp-mode
  :hook (latex-mode . lsp-latex-enable))
                                        ; ;;;; lsp-ltex (the languagetool lsp server)
                                        ; (use-package lsp-ltex
                                        ;   :straight t
                                        ;   :after lsp-mode
                                        ;   :hook ((text-mode . lsp)
                                        ;          (latex-mode . lsp)
                                        ;          (org-mode . lsp))
                                        ;   :config
                                        ;   (setq lsp-ltex-language "en-US")
                                        ;   :init
                                        ;   (setq lsp-ltex-version "16.0.0"))


(use-package lsp-ltex-plus
  :straight (lsp-ltex-plus :type git
                           :host github
                           :repo "emacs-languagetool/lsp-ltex-plus")
  :init
  (with-eval-after-load 'lsp-mode
    (require 'lsp-ltex-plus))          ; force the client to register
  :hook ((LaTeX-mode latex-mode org-mode markdown-mode) . lsp-deferred)
  :custom
  (lsp-keep-workspace-alive t)
  (lsp-diagnostics-provider :flymake)   ; keep the transient's navigation working
                                        ; :hook
                                        ; ;; Activate for org-mode and LaTeX buffers.
                                        ; ;; Using lsp-deferred so the server starts only when you visit
                                        ; ;; a buffer, not at Emacs startup---like a lamp that turns on
                                        ; ;; when you walk into the room.
                                        ; ((org-mode . (lambda ()
                                        ;                (require 'lsp-ltex-plus)
                                        ;                (lsp-deferred)))
                                        ;  (latex-mode . (lambda ()
                                        ;                  (require 'lsp-ltex-plus)
                                        ;                  (lsp-deferred)))
                                        ;  (LaTeX-mode . (lambda ()
                                        ;                  (require 'lsp-ltex-plus)
                                        ;                  (lsp-deferred))))
  :init
  ;; Point to the bundled JDK 21 so ltex-ls-plus does not fall back
  ;; to the system Java 8.  Required since ltex-ls-plus >= 18.0.0.
  (let ((bundled-jdk (expand-file-name
                      ".cache/lsp/ltex-ls-plus/latest/jdk-21.0.8+9"
                      "~/e30fewpackages/")))  ;; [port] was user-emacs-directory
    (when (file-directory-p bundled-jdk)
      (setenv "JAVA_HOME" bundled-jdk)))


  (setq lsp-ltex-plus-ls-path "ltex-ls-plus/latest/bin")
  ;; ----------------------------------------------------------
  ;; Server version: must match what you installed in Step 2.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-version "18.6.1")

  ;; ----------------------------------------------------------
  ;; Language: US English with spelling corrections.
  ;; Using a regional variant is important because the generic
  ;; "en" will not catch spelling errors.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-language "en-US")

  ;; ----------------------------------------------------------
  ;; File types to check.
  ;; org is critical for your workflow.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-enabled ["bibtex" "latex" "org" "restructuredtext" "markdown"])

  ;; ----------------------------------------------------------
  ;; Diagnostic severity: show grammar issues as warnings.
  ;; "information" is also a reasonable choice if you find
  ;; warning-level highlighting too aggressive.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-diagnostic-severity "warning")

  ;; ----------------------------------------------------------
  ;; Check frequency: check on every edit (real-time feedback).
  ;; Alternatives: "save" (check only on save) or
  ;;               "manual" (check only when explicitly requested).
  ;; If the server feels sluggish on large documents, switch
  ;; to "save".
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-check-frequency "edit")

  ;; ----------------------------------------------------------
  ;; Sentence cache: increase for large manuscripts.
  ;; The cache prevents re-checking unchanged sentences.
  ;; The default is 2000; 5000 helps with long papers.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-sentence-cache-size 5000)

  ;; ----------------------------------------------------------
  ;; Java heap size: accommodate the LanguageTool engine.
  ;; The default maximum is 2048 MB, which is usually sufficient.
  ;; If you load n-gram data, you might need more.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-java-initial-heap-size 256)
  (setq lsp-ltex-plus-java-maximum-heap-size 4096)

  ;; ----------------------------------------------------------
  ;; Picky rules: enable LanguageTool's stricter rule set.
  ;; This catches additional style issues such as:
  ;;   - Sentence length warnings
  ;;   - Filler words
  ;;   - Redundant phrasing
  ;; Think of this as switching from "friendly reviewer" mode
  ;; to "meticulous reviewer" mode.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-additional-rules-enable-picky-rules t)

  ;; ----------------------------------------------------------
  ;; Mother tongue: helps catch errors typical for native
  ;; English speakers (set to "en-US").
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-mother-tongue "en-US")

  ;; ----------------------------------------------------------
  ;; N-gram language model path (optional but recommended).
  ;; This is the PARENT directory that contains the en/
  ;; subdirectory from the n-gram download.
  ;; Comment out if you did not download n-gram data.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-additional-rules-language-model
        "~/languagetool-data/ngrams")

  ;; ----------------------------------------------------------
  ;; Enabled rules: activate rules that are off by default.
  ;; These are LanguageTool rule IDs especially useful for
  ;; scientific and academic writing.
  ;;
  ;; PASSIVE_VOICE: flags passive constructions.
  ;; CONSECUTIVE_SENTENCES: catches repetitive sentence starts.
  ;; TOO_LONG_SENTENCE: warns when sentences exceed ~40 words.
  ;; OXFORD_COMMA: enforces the serial comma.
  ;; WORDINESS: flags verbose constructions.
  ;; REDUNDANCY: catches redundant expressions like
  ;;             "past history" or "true fact."
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-enabled-rules
        '(:en-US ["PASSIVE_VOICE"
                  "CONSECUTIVE_SENTENCES"
                  "TOO_LONG_SENTENCE"
                  "OXFORD_COMMA"]))

  ;; ----------------------------------------------------------
  ;; Disabled rules: suppress rules that produce false
  ;; positives in scientific writing.
  ;;
  ;; WHITESPACE_RULE: avoid noise from org-mode formatting.
  ;; EN_QUOTES: org-mode uses straight quotes by default.
  ;; MORFOLOGIK_RULE_EN_US: disable if you prefer to handle
  ;;   spell-checking via jinx or flyspell (avoids duplicates).
  ;;   Remove this line if you want LTeX+ to handle spelling too.
  ;; ----------------------------------------------------------
                                        ; (setq lsp-ltex-plus-disabled-rules
                                        ;       '(:en-US ["WHITESPACE_RULE"
                                        ;                 "EN_QUOTES"]))

  ;; ----------------------------------------------------------
  ;; Custom dictionary: scientific terms that LanguageTool
  ;; does not recognize.  Add your domain-specific vocabulary
  ;; here.  This prevents false spelling errors on terms like
  ;; "crystallographic" or "SSRL."
  ;;
  ;; You can also point to an external file by prefixing
  ;; the path with a colon:
  ;;   ":/path/to/my-words.txt"
  ;; (one word per line in the text file).
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-dictionary
        `(:en-US [,(concat ":" (expand-file-name "~/e30fewpackages/my-scientific-words.txt"))
                  "crystallographic"
                  "crystallography"
                  "synchrotron"
                  "macromolecular"
                  "biomolecular"
                  "diffractometer"
                  "diffraction"
                  "cryocrystallography"
                  "cryoprotectant"
                  "angstrom"
                  "Bragg"
                  "lysozyme"
                  "ribozyme"
                  "nucleotide"
                  "ribonucleotide"
                  "PyMOL"
                  "SSRL"
                  "OUHSC"
                  "beamline"
                  "org-roam"
                  "org-mode"
                  "Emacs"
                  "BibTeX"
                  "LaTeX"
                  "XeLaTeX"
                  "xelatex"
                  "Bayesian"
                  "preprint"
                  "postdoc"
                  "subheading"
                  "definitive screening design"
                  "Ollama"]))

  ;; ----------------------------------------------------------
  ;; LaTeX commands: tell the parser to ignore arguments of
  ;; custom commands that do not contain natural language text.
  ;; Format: "\\commandname{}" means "ignore all arguments."
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-latex-commands
        '("\\label{}": "ignore",
          "\\documentclass[]{}": "ignore",
          "\\cite{}": "dummy",
          "\\cite[]{}": "dummy",
          "\\ref{}" :"ignore",
          "\\citep{}": "ignore",
          "\\citet{}": "ignore",
          "\\autocite{}": "ignore",
          "\\textcite{}": "ignore",
          "\\index{}": "ignore",
          "\\printbibliography{}": "ignore",
          "\\bibliographystyle{}": "ignore",
          "\\bibliography{}": "ignore",
          "\\includegraphics{}": "ignore",
          "\\usepackage{}": "ignore",
          "\\lstinputlisting{}": "ignore"))

  ;; ----------------------------------------------------------
  ;; Log level: set to "fine" for debugging, "warning" for
  ;; daily use to reduce noise in the *Messages* buffer.
  ;; ----------------------------------------------------------
  (setq lsp-ltex-plus-log-level "warning")

  :config
  ;; ----------------------------------------------------------
  ;; Performance: tweak lsp-mode for a smoother experience
  ;; with the LTeX+ server.
  ;; ----------------------------------------------------------

  ;; Increase the amount of data Emacs reads from the LSP
  ;; process in a single chunk (default is 1 MB).
  ;; A larger value reduces back-and-forth I/O overhead,
  ;; much like reading a book in chapters rather than
  ;; one sentence at a time.
  (setq read-process-output-max (* 1024 1024))   ; 1 MB reads, the real perf lever
  ;; and either remove the lsp-log-max line or bound it, e.g.
  (setq lsp-log-max 5000)

  ;; Clear diagnostics when closing the file.
  (setq lsp-ltex-plus-clear-diagnostics-when-closing-file t))
(message "Finished lsp-ltex-plus configurations")


(use-package lsp-ui
  :straight t
  :after lsp-mode
  :config
  ;; Show grammar explanations in a pop-up when you hover
  ;; over an underlined error (like a tooltip in a browser).
  (setq lsp-ui-doc-enable t)
  (setq lsp-ui-doc-show-with-cursor t)
  (setq lsp-ui-doc-delay 0.5)
  (setq lsp-ui-doc-position 'at-point)

  ;; Sideline: show the rule ID and suggestion in the margin.
  (setq lsp-ui-sideline-enable t)
  (setq lsp-ui-sideline-show-diagnostics t)
  (setq lsp-ui-sideline-show-code-actions t)

  ;; Peek: jump to the next/previous diagnostic.
  (setq lsp-ui-peek-enable t))


;; Navigate between grammar errors
(with-eval-after-load 'lsp-mode
  ;; Jump to next diagnostic (grammar error)
  (define-key lsp-mode-map (kbd "C-c l ]") #'flymake-goto-next-error)
  ;; Jump to previous diagnostic
  (define-key lsp-mode-map (kbd "C-c l [") #'flymake-goto-prev-error)
  ;; Show available code actions (fix suggestions)
  (define-key lsp-mode-map (kbd "C-c l a") #'lsp-execute-code-action)
  ;; List all diagnostics in the current buffer
  (define-key lsp-mode-map (kbd "C-c l d") #'flymake-show-buffer-diagnostics))
(defvar blaine/ltex-language "en-US"
  "Current LanguageTool variety for LTeX+ in this buffer.")
(defun blaine/lsp-restart-all ()
  "Restart every LSP workspace serving the current buffer.
This covers both texlab and LTeX+, so a config change reaches each one."
  (interactive)
  (dolist (w (lsp-workspaces))
    (lsp-workspace-restart w)))
(defun blaine/ltex-set-language (lang)
  "Set the LTeX+ checking LANGUAGE for this buffer and refresh the servers."
  (interactive
   (list (completing-read "Language: "
                          '("en-US" "en-GB" "de-DE" "fr" "es")
                          nil t nil nil blaine/ltex-language)))
  (setq-local blaine/ltex-language lang)
  (setq-local lsp-ltex-plus-language lang)
  (blaine/lsp-restart-all))
;; [port] added because transient is otherwise required only near the end of this file.
(require 'transient)
(transient-define-prefix blaine/grammar-menu ()
  "Grammar and spelling actions backed by the LTeX+ language server."
  ["Navigate"
   ("n" "Next problem"      flymake-goto-next-error)
   ("p" "Previous problem"  flymake-goto-prev-error)
   ("l" "List all problems" flymake-show-buffer-diagnostics)]
  ["Fix at point"
   ("a" "Suggestion / add to dictionary / ignore" lsp-execute-code-action)]
  ["Server"
   ("L" "Change language"   blaine/ltex-set-language)
   ("r" "Restart checkers"  blaine/lsp-restart-all)
   ("q" "Quit"              transient-quit-one)])
(global-set-key (kbd "C-c x g") #'blaine/grammar-menu)


;;; lsp-treemacs
(use-package lsp-treemacs
  :straight t
  :commands lsp-treemacs-errors-list)
(message "Finished L package configurations")




(message "Start M package configurations")
;;; M

;; [private 2026-11-29] quiz-manager moved to private-post-init.el.
                                        ; (add-to-list 'Info-directory-list
                                        ;                (file-name-directory (locate-library "quiz-manager")))





;; (setq quiz-manager-table-list '("DNPH1" "DUSP1" "HA" "N9" "P22L" "REH2" "RET" "T4L"))

(with-eval-after-load 'markdown-mode
  (define-key markdown-mode-map (kbd "M-<up>") 'markdown-move-item-up)
  (define-key markdown-mode-map (kbd "M-<down>") 'markdown-move-item-down))
                                        ;% Functions to move list items up and down
(defun markdown-move-item-up ()
  "Move the current markdown list item up."
  (interactive)
  (let ((col (current-column)))
    (markdown-beginning-of-item)
    (transpose-lines 1)
    (forward-line -2)
    (forward-char col)))
(defun markdown-move-item-down ()
  "Move the current markdown list item down."
  (interactive)
  (let ((col (current-column)))
    (markdown-beginning-of-item)
    (forward-line 1)
    (transpose-lines 1)
    (forward-line -1)
    (forward-char col)))


;;; markdown-to-org
(use-package markdown-to-org
  :straight (markdown-to-org :type git :host github
                             :repo "modeverv/markdown-to-org")
  :demand t)
(markdown-to-org-mode 1)
(setq markdown-to-org-convert-on-yank t)




;;;; Mixed-pich mode
(use-package mixed-pitch
  :straight t
  :hook
  (org-mode . mixed-pitch-mode))
(message "Finished M packages configurations")


(message "Start N package configurations")
;;; nice org html
                                        ;% Adds a Nice Html menu to the C-c C-e export buffer.
                                        ;% Prompts for optional header and footer files and css-sytle sheet.
                                        ;% Long overdue!
(use-package nice-org-html
  :straight (:type git :host github :repo "ewantown/nice-org-html")
  :hook (org-mode . nice-org-html-mode)
  :config
  (setq nice-org-html-theme-alist '((light . solo-jazz) (dark . tomorrow-night-eighties))
        nice-org-html-default-mode 'light))

(message "Started nov and nov-highlights package configurations")
;;;; nov
(use-package nov
  :straight t)
(setq nov-unzip-program (executable-find "bsdtar")
      nov-unzip-args '("-xC" directory "-f" filename))
(add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode))
(setq nov-text-width t)
(setq visual-fill-column-center-text t)
(add-hook 'nov-mode-hook 'visual-line-mode)
(add-hook 'nov-mode-hook 'visual-fill-column-mode)
                                        ;
                                        ;
                                        ; ;;; https://github.com/Fuco1/justify-kp.git
;; justify-kp.el requires dash and s but does not declare them.
(straight-use-package 'dash)
(straight-use-package 's)
(use-package justify-kp
  :straight (justify-kp :type git :host github
                        :repo "Fuco1/justify-kp"
                        :files ("justify-kp.el"))
  :demand t)
(setq nov-text-width t)
(message "Finished nov and nov-highlights package configurations")

(message "Finished N packages configurations")
;; <<< End of block ported from source lines 3527 to 4840.







(message "Start O package configurations")
;;; O

;;;; openwith
(use-package openwith
  :straight t
  :config
  (openwith-mode t)
  :custom
  (openwith-associations nil))


;;;; Distraction-free writing
(use-package olivetti
  :straight t
  :demand t
  :bind
  (("C-c w o" . ews-olivetti)))

;; >>> Ported from ~/e30fewpackages/init.el, source lines 4890 to 4905.
(message "Started orderless package configurations")
(message "Finished orderless package configurations")
;; <<< End of block ported from source lines 4890 to 4905.



(message "Started Org package configurations")
;; These are the defaults we want to change.  We do so in the
;; following `use-package' declaration.
(setq org-M-RET-may-split-line '((default . t)))
(setq org-insert-heading-respect-content nil)
(setq org-log-done nil)
(setq org-log-into-drawer nil)

(use-package org
  :straight (:type built-in)
  :config
  (setq org-M-RET-may-split-line '((default . nil)))
  (setq org-insert-heading-respect-content t)
  (setq org-log-done 'time)
  (setq org-export-coding-system 'utf-8-unix)
  (setq org-log-into-drawer t)
  ;; Learn about the ! and more by
  ;; reading the relevant section of the
  ;; Org manual.  Evaluate: (info "(org) Tracking TODO state changes")
  (setq org-todo-keywords
        '((sequence "TODO(t)" "STARTED(s)" "WAIT(w!)" "PROJECT(p)" "|" "CANCEL(c!)" "DONE(d!)")))
  :custom-face
  ;; Customize org-mode faces
  (org-level-1 ((t (:inherit outline-1 :height 1.0))))
  (org-level-2 ((t (:inherit outline-2 :height 1.0))))
  (org-level-3 ((t (:inherit outline-3 :height 1.0))))
  ;; Add more org-level-* faces as needed
  :custom
  ;; Customize org-mode variables
  (org-startup-folded t)
  (org-startup-indented t)
  ;; Keep all leading asterisks visible in headlines when org-indent-mode is on.
  ;; (org-indent-mode-turns-on-hiding-stars nil)
  (org-startup-with-inline-images t)
  (org-startup-with-latex-preview t)
  ;; Add more org-mode variables as needed
  )


(use-package org-todo-letter-number-priorities
  :straight (org-todo-letter-number-priorities
             :type git
             :host github
             :repo "MooersLab/org-todo-letter-number-priorities")
  :after org
  :commands (oltp-prioritize-region
             oltp-strip-region
             oltp-sort-region
             oltp-add-project-tag
             oltp-tag-region
             oltp-init-tasks-file
             oltp-schedule-tasks-file)
  :custom
  (oltp-tasks-file "~/org/tasks.org")
  (oltp-db-path "~/6003TimeTracking/cb/tenKprojects.db"))

(define-key org-mode-map (kbd "C-c u p") #'oltp-prioritize-region)
(define-key org-mode-map (kbd "C-c u s") #'oltp-strip-region)
(define-key org-mode-map (kbd "C-c u o") #'oltp-sort-region)
(define-key org-mode-map (kbd "C-c u t") #'oltp-add-project-tag)
(define-key org-mode-map (kbd "C-c u T") #'oltp-tag-region)
(define-key org-mode-map (kbd "C-c u i") #'oltp-init-tasks-file)
(define-key org-mode-map (kbd "C-c u d") #'oltp-schedule-tasks-file)

;; [port] added. The use-package form that installs org-download comes later in this file.
(straight-use-package 'org-download)
(require 'org-download)
(define-key (lookup-key global-map (kbd "C-c o")) (kbd "d") 'org-download-screenshot)


;;;;; Org-agenda key-bindings
(define-key global-map "\C-ca" 'org-agenda)
(setq org-log-done t)
(define-key global-map "\C-cc" 'org-capture)
(define-key global-map "\C-cl" 'org-store-link)
(global-set-key (kbd "C-c v") 'org-refile)
                                        ;%  Note that I have more capture commands below.

;; Prevent eglot from managing org-mode
(with-eval-after-load 'eglot
  (setq eglot-server-programs
        (assq-delete-all 'org-mode eglot-server-programs)))

;; Use flyspell for org-mode instead
;;(add-hook 'org-mode-hook #'flyspell-mode)

;; Stop prompting for executing code blocks
(setq org-confirm-babel-evaluate nil)

(message "Finished base Org package configurations")


(defun xah-new-empty-buffer ()
  "This function is used to create a new buffer. This is useful for creating a new org-mode file. Use the snippet tle to add the org-mode header."
  (interactive)
  (let ((xbuf (generate-new-buffer "untitled")))
    (switch-to-buffer xbuf)
    (org-mode) ;; Set the buffer's major mode to Org mode
    xbuf
    ))

(global-set-key (kbd "<f10>") 'xah-new-empty-buffer)


(defun org-title-to-filename ()
  "This function is used to extract the title of a org-mode file.
  The title is processed and then passed to the next function that uses the title in the name of the file."
  (let* ((title (save-excursion
                  (goto-char (point-min))
                  (if (re-search-forward "^#\\+TITLE:\\s-*\\(.*\\)" nil t)
                      (match-string 1)
                    nil))))
    (setq title (or title (read-string "Enter title for the new file: ")))
    (setq title (string-trim title)) ;; Trim spaces
    (setq title (replace-regexp-in-string "[^[:alnum:][:space:]-]" "" title)) ;; Remove special chars
    (setq title (replace-regexp-in-string "[[:space:]]+" "-" title)) ;; Replace spaces with dashes
    (setq title (replace-regexp-in-string "-+$" "" title)) ;; Remove trailing dashes
    (downcase title)))


(defun org-save-with-title ()
  ""
  (interactive)
  (let* ((filename (org-title-to-filename))
         (directory (expand-file-name "~/Documents/")) ;; Path to ~/Documents/
         (filepath (concat directory filename ".org")))
    (write-file filepath)))
(global-set-key (kbd "C-x C-a") 'org-save-with-title)


(defun org-save-with-title-in-workspace ()
  "Save the current org buffer to the current treemacs workspace with a filename derived from the org title."
  (interactive)
  (if (fboundp 'treemacs-current-workspace)
      (let* ((filename (org-title-to-filename))
             (workspace (treemacs-current-workspace))
             (project (treemacs-find-project-for-buffer))
             (directory (if project
                            (treemacs-project->path project)
                          (if (and workspace (not (treemacs-workspace->projects workspace)))
                              (read-directory-name "Project directory: ")
                            (user-error "No treemacs project found for current buffer"))))
             (filepath (expand-file-name (concat filename ".org") directory)))
        (write-file filepath)
        (message "Saved to %s" filepath))
    (user-error "Treemacs not available. Make sure it is installed and loaded")))

;; Remove the global keybinding if it exists
(global-unset-key (kbd "C-x C-w"))

;; Set the keybinding only in org-mode
(define-key org-mode-map (kbd "C-x C-w") 'org-save-with-title)


;; Copy a browser link to the clipboard and then
;; run org-clip to insert link into a org file.
(use-package org-cliplink
  :straight t)
(global-set-key (kbd "C-x p i") 'org-cliplink)


;;; org-download supports dragging and dropping image files into an org document.
(use-package org-download
  :straight t)
;; Drag-and-drop to `dired`
(add-hook 'dired-mode-hook 'org-download-enable)


;;; org-embed
;;; source https://github.com/yibie/org-embed
(use-package org-embed
  :straight (org-embed :type git :host github
                       :repo "yibie/org-embed")
  :demand t)



;;;; epub export
(use-package ox-epub
  :demand t
  :init
  (require 'ox-org))

;; >>> Ported from ~/e30fewpackages/init.el, source lines 5138 to 6556.
(message "Started org-capture package configurations")

                                        ; ;; Define the private-refile-targets variable
                                        ; (defvar private-refile-targets
                                        ;   '(("~/6026plan2026/tasks/private.org" :level . 1)))
                                        ;
                                        ; ;; Define the public-refile-target variable
                                        ; (defvar public-refile-target
                                        ;   '(("~/6026plan2026/tasks/public.org" :level . 1)))
                                        ;
                                        ; ;; Update the my-org-refile-targets definition
                                        ; (setq my-org-refile-targets (append private-refile-targets public-refile-target))
                                        ;

(require 'org-capture)

(setq org-capture-templates
      '(("f" "Fleeting Note" entry
         (file "~/org/fleeting-notes.org")
         "* %^{Title} %^g\n%U\n%?\n\nContext:\n%i\n\nSource: %a"
         :empty-lines 1)

        ("t" "Task" entry
         (file+headline "~/org/tasks.org" "Tasks")
         "** TODO %?\n  %i\n  %a"
         :prepend t)))

(setq org-refile-targets
      '((org-agenda-files :maxlevel . 3)
        ("~/org/writing-schedule/out/current-week.org" :maxlevel 2)
        ("~/org/notes.org" :level . 3)
        ("~/org/projects.org" :level . 2)))


;;;; EWS paperback configuration
(with-eval-after-load 'ox-latex
  (add-to-list
   'org-latex-classes
   '("ews"
     "\\documentclass[11pt, twoside, hidelinks]{memoir}
      \\setstocksize{9.25in}{7.5in}
      \\settrimmedsize{\\stockheight}{\\stockwidth}{*}
      \\setlrmarginsandblock{2cm}{1cm}{*}
      \\setulmarginsandblock{1.5cm}{2.25cm}{*}
      \\checkandfixthelayout
      \\setcounter{tocdepth}{0}
      \\OnehalfSpacing
      \\usepackage{ebgaramond}
      \\usepackage[htt]{hyphenat}
      \\chapterstyle{bianchi}
      \\setsecheadstyle{\\normalfont \\raggedright \\textbf}
      \\setsubsecheadstyle{\\normalfont \\raggedright \\textbf}
      \\setsubsubsecheadstyle{\\normalfont\\centering}
      \\renewcommand\\texttt[1]{{\\normalfont\\fontfamily{cmvtt}
        \\selectfont #1}}
      \\usepackage[font={small, it}]{caption}
      \\pagestyle{myheadings}
      \\usepackage{ccicons}
      \\usepackage[authoryear]{natbib}
      \\bibliographystyle{apalike}
      \\usepackage{svg}"
     ("\\chapter{%s}" . "\\chapter*{%s}")
     ("\\section{%s}" . "\\section*{%s}")
     ("\\subsection{%s}" . "\\subsection*{%s}")
     ("\\subsubsection{%s}" . "\\subsubsection*{%s}"))))
(message "Finished org-capture package configurations")


;; LaTeX Folding using selective-display and text properties
;; LaTeX Folding using overlays with improved display
(defvar-local latex-folding-overlays nil
  "List of overlays used for folding in LaTeX mode.")

(defun latex-fold-clear-all-folds ()
  "Clear all folds in the buffer."
  (interactive)
  (dolist (ov latex-folding-overlays)
    (when (overlay-buffer ov)
      (delete-overlay ov)))
  (setq latex-folding-overlays nil)
  (message "All folds cleared"))

(defun latex-fold-create-fold (beg end title)
  "Create a fold from BEG to END with TITLE."
  (let ((ov (make-overlay beg end)))
    ;; Find the end of the first line
    (save-excursion
      (goto-char beg)
      (let ((line-end (line-end-position))
            (fold-marker (propertize " v" 'face '(:foreground "green" :weight bold))))
        ;; Only hide text after the first line
        (if (> end line-end)
            (progn
              ;; Create an overlay for the first line to add the marker
              (let ((first-line-ov (make-overlay line-end line-end)))
                (overlay-put first-line-ov 'after-string fold-marker)
                (overlay-put first-line-ov 'evaporate t)
                (overlay-put first-line-ov 'latex-fold-marker t)
                (push first-line-ov latex-folding-overlays))

              ;; Hide everything after the first line
              (overlay-put ov 'invisible t)
              (overlay-put ov 'isearch-open-invisible #'latex-fold-isearch-show)
              (overlay-put ov 'latex-fold t)
              (overlay-put ov 'evaporate t)
              ;; Set the start of the invisibility to the beginning of the next line
              (overlay-put ov 'priority 100)
              (move-overlay ov (1+ line-end) end))

          ;; If fold is only one line, just add the marker
          (let ((marker-ov (make-overlay end end)))
            (overlay-put marker-ov 'after-string fold-marker)
            (overlay-put marker-ov 'evaporate t)
            (overlay-put marker-ov 'latex-fold-marker t)
            (push marker-ov latex-folding-overlays)))))

    ;; Add the main overlay to our list
    (push ov latex-folding-overlays)
    ov))

(defun latex-fold-isearch-show (ov)
  "Show the fold when isearch finds something inside it."
  (overlay-put ov 'invisible nil))

(defun latex-fold-section-at-point ()
  "Fold the LaTeX section at point."
  (interactive)
  (let ((section-regex "\\\\\\(part\\|chapter\\|section\\|subsection\\|subsubsection\\|paragraph\\)\\*?{\\([^}]*\\)}")
        (frame-regex "\\\\begin{frame}\\(?:\\[.*?\\]\\)?\\s-*\\(?:{\\([^}]*\\)}\\)?")
        (frametitle-regex "\\\\frametitle{\\([^}]*\\)}")
        (frame-end-regex "\\\\end{frame}")
        section-match frame-match frame-end title)

    ;; Check if we're at a section
    (save-excursion
      (beginning-of-line)
      (when (looking-at section-regex)
        (setq section-match t)
        (setq title (concat (match-string 1) ": " (match-string 2)))
        (let* ((section-type (match-string 1))
               (section-level (cond
                               ((string= section-type "part") 1)
                               ((string= section-type "chapter") 2)
                               ((string= section-type "section") 3)
                               ((string= section-type "subsection") 4)
                               ((string= section-type "subsubsection") 5)
                               ((string= section-type "paragraph") 6)
                               (t 7)))
               (section-end nil)
               (start-pos (point)))

          (forward-line 1)
          ;; [fold-fix 2026-11-29] A heading is closed by the next heading of
          ;; the same or a higher level. The earlier test was inverted, so a
          ;; section ended at its first subsection and seemed not to fold.
          (let* ((levels '(("part" . 1) ("chapter" . 2) ("section" . 3)
                           ("subsection" . 4) ("subsubsection" . 5)
                           ("paragraph" . 6)))
                 (closers (delq nil
                                (mapcar (lambda (entry)
                                          (when (<= (cdr entry) section-level)
                                            (car entry)))
                                        levels)))
                 (search-regex (concat "^[[:space:]]*\\\\\\("
                                       (mapconcat #'identity closers "\\|")
                                       "\\)\\*?[[{]")))
            (if (re-search-forward search-regex nil t)
                (setq section-end (match-beginning 0))
              (setq section-end (point-max))))

          (when section-end
            (latex-fold-create-fold start-pos section-end title)))))

    ;; Check if we're at a frame
    (unless section-match
      (save-excursion
        (beginning-of-line)
        (when (looking-at frame-regex)
          (setq frame-match t)
          (setq title "Frame")
          (when (match-string 1)
            (setq title (concat "Frame: " (match-string 1))))

          (let ((frame-start (point)))
            ;; Look for frametitle command within the frame
            (forward-line)
            (when (re-search-forward frametitle-regex (+ frame-start 500) t)
              (setq title (concat "Frame: " (match-string 1))))

            ;; Find the end of the frame
            (goto-char frame-start)
            (when (re-search-forward frame-end-regex nil t)
              (latex-fold-create-fold frame-start (point) title))))))))

;; [unfold-fix 2026-11-29] The earlier version looked for a fold only at the
;; cursor position. The hidden text starts on the line below the heading, so
;; with the cursor on the heading no fold was found, and a second fold was
;; stacked on the first. This version checks the whole heading line and the
;; start of the next line.
(defun latex-fold-toggle-at-point ()
  "Toggle the fold that belongs to the line at point."
  (interactive)
  (let* ((probe-start (line-beginning-position))
         (probe-end (min (point-max) (+ 2 (line-end-position))))
         (hits (delq nil
                     (mapcar (lambda (ov)
                               (when (or (overlay-get ov 'latex-fold)
                                         (overlay-get ov 'latex-fold-marker))
                                 ov))
                             (overlays-in probe-start probe-end)))))
    (if hits
        ;; Folded. Remove the fold and every fold nested inside it.
        (let ((start (apply #'min (mapcar #'overlay-start hits)))
              (end (apply #'max (mapcar #'overlay-end hits))))
          (dolist (ov (copy-sequence latex-folding-overlays))
            (when (and (overlay-buffer ov)
                       (<= start (overlay-end ov))
                       (>= end (overlay-start ov)))
              (delete-overlay ov)))
          (setq latex-folding-overlays
                (delq nil
                      (mapcar (lambda (ov) (when (overlay-buffer ov) ov))
                              latex-folding-overlays))))
      ;; Not folded. Try to create a fold.
      (latex-fold-section-at-point))))

(defun latex-fold-all-sections ()
  "Fold all sections in the buffer."
  (interactive)
  (latex-fold-clear-all-folds)
  (save-excursion
    (goto-char (point-min))
    (let ((section-regex "^[[:space:]]*\\\\\\(part\\|chapter\\|section\\|subsection\\|subsubsection\\|paragraph\\)\\*?{\\([^}]*\\)}")
          (frame-regex "^[[:space:]]*\\\\begin{frame}"))

      ;; Fold all sections
      (while (re-search-forward section-regex nil t)
        (beginning-of-line)
        (latex-fold-section-at-point)
        (forward-line 1))

      ;; Fold all frames
      (goto-char (point-min))
      (while (re-search-forward frame-regex nil t)
        (beginning-of-line)
        (latex-fold-section-at-point)
        (forward-line 1)))))

;; Define a minor mode for latex folding
(define-minor-mode latex-custom-fold-mode
  "Minor mode for folding LaTeX documents."
  :lighter " LtxFold"
  :keymap (let ((map (make-sparse-keymap)))
            (define-key map (kbd "C-c p") 'latex-fold-toggle-at-point)
            (define-key map (kbd "C-c F") 'latex-fold-all-sections)
            (define-key map (kbd "C-c C") 'latex-fold-clear-all-folds)
            map))

;; Enable for LaTeX modes
;; [fold-switch 2026-11-29] Not enabled by default any more. The
;; latex-fold-subsections package on C-c f handles section folding. This
;; older mode is still defined, and M-x latex-custom-fold-mode turns it on in
;; a buffer, for example to fold beamer frames.
;; (add-hook 'LaTeX-mode-hook 'latex-custom-fold-mode)
;; (add-hook 'latex-mode-hook 'latex-custom-fold-mode)

(add-hook 'LaTeX-mode-hook
          (lambda ()
            (outline-minor-mode)
            (define-key outline-minor-mode-map (kbd "TAB") 'outline-cycle)))



(use-package occult
 :straight t)



(setq org-columns-default-format "%50ITEM(Task) %10CLOCKSUM %16TIMESTAMP_IA")
                                        ;% Source of TODO keywords read into org-agenda
                                        ;% See function ml/append-log-to-org-agenda-files in mooerslab functions.
                                        ;% This function eases adding log files to the list of files for org-agenda to search for todos.
                                        ;% This functions easeshttps://www.youtube.com/watch?v=8UXD_C4ZeJw
                                        ;

                                        ; ;;;;; Order of TODO keywords
                                        ; ;%  Cycle through these keywords with shift-right or left arrows.
                                        ; ;%  @ means it will add a timestamp when the state changes
                                        ; ;% / separates different logging types
                                        ; ;% ! means it will prompt for a note when the state changes
                                        ; (setq org-todo-keywords
                                        ;         '((sequence "TODO(t)" "PLANNING(p)" "IN-PROGRESS(i@/!)" "WAITING(w!)" "CAL(a)"  "PROJ(j)" "SOMEDAY(s!)" "|" "CANCELLED(c!)"  "DONE(d!)" )))
                                        ;

                                        ; ;;;;; TODO keyword colors
                                        ; (setq custom-set-faces
                                        ;       '(
                                        ;         ("TODO" . (:foreground "Red" :weight bold))
                                        ;         ("PLANNING" . (:foreground "DeepPink" :weight bold))
                                        ;         ("IN-PROGRESS" . (:foreground "Cyan" :weight bold))
                                        ;         ("WAITING" . (:foreground "DarkOrange" :weight bold))
                                        ;         ("CAL" . (:foreground "GoldenOrange" :weight bold))
                                        ;         ("PROJ" . (:foreground "LimeGreen" :weight bold))
                                        ;         ("DONE" . (:foreground "LimeGreen" :weight bold))
                                        ;         ("SOMEDAY" . (:foreground "LimeGreen" :weight bold))
                                        ;         ("CANCELLED" . (:foreground "LightGray" :weight bold))
                                        ;         ))
                                        ;

                                        ; ;;;;; Prioritize by [#A-c] and tags :P1-?:
                                        ; (setq org-agenda-sorting-strategy
                                        ;       '((agenda priority-down tag-up)
                                        ;         (todo priority-down tag-up)
                                        ;         (tags priority-down tag-up)
                                        ;         (search priority-down tag-up)))
                                        ;

                                        ; ;;;;;; Include the writing project log files as refile targets
                                        ; ;% A list can be stored in a private file
                                        ; ;%  The TODOs are at the 3rd headline level.
                                        ; ;% Initialize private refile targets as an empty list.
                                        ; (setq private-refile-targets '())
                                        ; ;; Load private refile targets from an external file if it exists.
                                        ; (let ((private-file (expand-file-name "private-refile-targets.el" user-emacs-directory)))
                                        ;   (when (file-exists-p private-file)
                                        ;     (load private-file)))


                                        ; ;% Public refile target:
                                        ; (setq public-refile-target
                                        ;       '(( "~/1019NIHemofat/cb/log1019.org" :maxlevel . 3)))


                                        ;% Combine the private and public refile targets. The private version could be the above empty list.
                                        ;% Safe defaults so init.el does not abort if the populating blocks above remain commented out.
(defvar private-refile-targets '()
  "Private refile targets. Populated from a private file if present.")
(defvar public-refile-target '()
  "Public refile targets.")
(setq my-org-refile-targets (append private-refile-targets public-refile-target))
(defun my-select-org-refile-target ()
  "Prompt for an org refile target from a list of directories."
  (interactive)
  (let ((target (completing-read "Select refile target: " my-org-refile-targets)))
    (setq my-org-refile-targets `((,target :maxlevel . 3)))))
(setq org-refile-use-outline-path 'file)
(global-set-key (kbd "C-c r") 'my-select-org-refile-target)


;;;;;; Append TODO item at bottom of TODO list in writing project log file.
                                        ;%  I like to use project ID number and 'do' at the tag.
(defun my-append-todo-to-heading (tag todo-text)
  "Append TODO-TEXT to the bottom of a TODO list under a heading with TAG. Enter the tag without the flanking colons."
  (interactive "sTag: \nsTODO: ")
  (save-excursion
    (goto-char (point-min))
    (if (re-search-forward (format "^\*+ .* :%s:" tag) nil t)
        (progn
          (org-end-of-subtree t t)
          (insert (format "*** TODO %s \n" todo-text)))
      (message "Heading with tag %s not found" tag))))
;; Use C-c t t. See mooerslab-toggle-map below in section P.

(message "Finished refile target configuration.")
;;;;; Customized agenda views
                                        ;%
                                        ;% These are my customized agenda views by project.
                                        ;% The letter is the last parameter.
                                        ;% For example, enter ~C-c a b~ and then enter 402 at the prompt to list all active tasks related to 402 tasks.
                                        ;%
                                        ;% I learned about this approach [[https://tlestang.github.io/blog/keeping-track-of-tasks-and-projects-using-emacs-and-org-mode.html][here]].
                                        ;%
                                        ;% The CATEGORY keyword resides inside of a Properties drawer.
                                        ;% The drawers are usually closed.
                                        ;% I am having trouble opening my drawers in may org files.
                                        ;% In addition, I do not want to have to add a drawer to each TODO.
                                        ;%
                                        ;% I am loving Tags now.
                                        ;% I may switch to using Tags because they are visible in org files.
                                        ;% I tried and they are not leading to the expect list of TODOs in org-agenda.
                                        ;% I am stumped.
                                        ;%
                                        ;% In the meantime, enter ~C-c \~ inside JournalArticles.org to narrow the focus to the list of TODOs or enter ~C-c i b~ to get an indirect buffer.
                                        ; (setq org-agenda-custom-commands
                                        ;       '(
                                        ;     ("b"
                                        ;              "List of all active 1019 tasks."
                                        ;              tags-todo
                                        ;              "1019\"/TODO|INITIATED|WAITING")
                                        ;     ("c"
                                        ;              "List of all active 523 RNA-drug crystallization review paper tasks."
                                        ;              tags-todo
                                        ;              "CATEGORY=\"523\"/TODO|INITIATED|WAITING")
                                        ;     ("d"
                                        ;              "List of all active 0527CrystalDetectionByAI tasks."
                                        ;              tags-todo
                                        ;              "CATEGORY=\"527\"/TODO|INITIATED|WAITING")
                                        ;     ("e"
                                        ;             "List of all active 0032RNA32merEditingSite tasks."
                                        ;             tags-todo
                                        ;             "CATEGORY=\"32\"/TODO|INITIATED|WAITING")
                                        ;     ("n"
                                        ;            "List of all active 0393ReproducibleMolGraphicsInNotebooks tasks."
                                        ;             tags-todo
                                        ;             "CATEGORY=\"32\"/TODO|INITIATED|WAITING")
                                        ;
                                        ;
                                        ;     ("l"
                                        ;              "List of all active 0598tenRulesWritingProjectLog tasks."
                                        ;              tags-todo
                                        ;             "CATEGORY=\"598\"/TODO|INITIATED|WAITING")
                                        ;     ("m"
                                        ;             "List of all active 0495emofat4mx tasks."
                                        ;             tags-todo
                                        ;             "CATEGORY=\"495\"/TODO|INITIATED|WAITING")
                                        ;     ("r"
                                        ;             "List of all active 0466ReproDSD tasks."
                                        ;             tags-todo
                                        ;             "CATEGORY=\"515\"/TODO|INITIATED|WAITING")
                                        ;     ("s"
                                        ;             "List of all active 0515CrystallizationSupports tasks."
                                        ;             tags-todo
                                        ;             "CATEGORY=\"515\"/TODO|INITIATED|WAITING")
                                        ;     ("P"
                                        ;          "List of all projects"
                                        ;          tags
                                        ;          "LEVEL=2/PROJ")))
                                        ; ;;;; Remap the change priority keys to use the UP or DOWN key
                                        ; ;; (define-key org-mode-map (kbd "C-c <up>") 'org-priority-up)
                                        ; ;; (define-key org-mode-map (kbd "C-c <down>") 'org-priority-down)
                                        ; (message "Finished org-agenda custum command configuration.")
                                        ;
                                        ;
                                        ; ;;;; Show hidden emphasis markers
                                        ; (use-package org-appear
                                        ;     :straight t
                                        ;     :hook
                                        ;     (org-mode . org-appear-mode))
                                        ;

;;; org-timeblock
;;; this wonderful package provides a time block view of the current day and the next two days.
;;; this program requires that your E max binary was compiled with support for SVG files.
;;; this program utilizes information in or agenda to generate the time blocks so there's no extra overhead in utilizing this program.
;;; I like this program over the paper version because it's pretty easy to edit the time limit of the blocks quite quickly and you don't feel like you're wasting your time redrawing everything as is required by Calvin Newport's manual approach.
;;; I have configured the coloring of the blocks to match the three kinds of writing: generative, editing, and support.
;;; when an activities are writing activity I plan to tag the activity with the appropriate tag.


(defface org-timeblock-gen-face
  '((t (:background "lightgreen")))
  "Face for 'gen' org-timeblock tags.")

(defface org-timeblock-edit-face
  '((t (:background "lightblue")))
  "Face for 'edit' org-timeblock tags.")

(defface org-timeblock-support-face
  '((t (:background "lightyellow")))
  "Face for 'support' org-timeblock tags.")

(use-package org-timeblock
  :straight (org-timeblock :type git
                           :host github
                           :repo "ichernyshovvv/org-timeblock")
  :config
  (setq org-timeblock-tag-colors
        '(("gen" . org-timeblock-gen-face)
          ("edit" . org-timeblock-edit-face)
          ("support" . org-timeblock-support-face))))



;;;; LaTeX previews




(use-package org-fragtog
  :straight t
  :after org
  :hook
  (org-mode . org-fragtog-mode)
  :custom
  (org-startup-with-latex-preview nil)
  (org-format-latex-options
   (plist-put org-format-latex-options :scale 2)
   (plist-put org-format-latex-options :foreground 'auto)
   (plist-put org-format-latex-options :background 'auto)))
(message "Started org-node configuration.")
;; Source: https://github.com/meedstrom/org-node
(use-package org-mem
  :straight t
  :defer t
  :config
  (setq org-mem-do-sync-with-org-id t) ;; Optional
  (setq org-mem-watch-dirs
        (list "~/org-roam/")) ;; Your org-roam-directory here
  (org-mem-updater-mode))

(use-package org-node
  :straight t
  :init
  ;; Optional key bindings
  (keymap-set global-map "M-o n" org-node-global-prefix-map)
  (with-eval-after-load 'org
    (keymap-set org-mode-map "M-o n" org-node-org-prefix-map))
  :config
  (org-node-cache-mode)
  (org-node-roam-accelerator-mode)
  (setq org-node-creation-fn #'org-node-new-via-roam-capture)
  (setq org-node-file-slug-fn #'org-node-slugify-like-roam-default)
  (setq org-node-file-timestamp-format "%Y%m%d%H%M%S-"))
(message "Finished org-node configuration.")
(message "Start org-pomodoro configuration.")
;;;; org-pomodoro
(use-package org-pomodoro
  :straight (org-pomodoro :type git :host github :repo "marcinkoziej/org-pomodoro")
  :commands  (org-pomodoro)
  :config
  (setq alert-user-configuration (quote ((((:category . "org-pomodoro")) libnotify nil)))))
(use-package sound-wav)
(setq org-pomodoro-ticking-sound-p nil)
(setq org-pomodoro-ticking-sound-states '(:pomodoro :short-break :long-break))
(setq org-pomodoro-ticking-sound-states '(:pomodoro))
(setq org-pomodoro-ticking-frequency 1)
(setq org-pomodoro-audio-player "mplayer")
(setq org-pomodoro-finished-sound-args "-volume 0.9")
(setq org-pomodoro-long-break-sound-args "-volume 0.9")
(setq org-pomodoro-short-break-sound-args "-volume 0.9")
(setq org-pomodoro-ticking-sound-args "-volume 0.3")
(global-set-key (kbd "C-c o p") 'org-pomodoro)
(message "Finished org-pomodoros configuration.")


;;; org-preview
(use-package org-preview :straight (org-preview :type git :host github :repo "karthink/org-preview"))


;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (add-to-list 'org-emphasis-alist
               '("=" (:foreground "red")
                 )))

;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (add-to-list 'org-emphasis-alist
               '("/" (:foreground "blue")
                 )))

;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (add-to-list 'org-emphasis-alist
               '("*" (:foreground "black")
                 )))


;; Add these to org-emphasis-alist
;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (setq org-emphasis-alist
        (append org-emphasis-alist
                '(("=" org-ps-layer-2)
                  ("~" org-ps-layer-3)
                  ("/" org-ps-layer-4)))))

;; Convenient functions to apply highlighting
(defun org-ps-layer-2 ()
  "Apply Layer 2 (bold) highlighting to region."
  (interactive)
  (if (region-active-p)
      (let ((begin (region-beginning))
            (end (region-end)))
        (save-excursion
          (goto-char end)
          (insert "=")
          (goto-char begin)
          (insert "=")))))

(defun org-ps-layer-3 ()
  "Apply Layer 3  to region."
  (interactive)
  (if (region-active-p)
      (let ((begin (region-beginning))
            (end (region-end)))
        (save-excursion
          (goto-char end)
          (insert "/")
          (goto-char begin)
          (insert "/")))))

(defun org-ps-layer-4 ()
  "Apply Layer 4 (subtle red highlight) to region."
  (interactive)
  (if (region-active-p)
      (let ((begin (region-beginning))
            (end (region-end)))
        (save-excursion
          (goto-char end)
          (insert "*")
          (goto-char begin)
          (insert "*")))))

;; Bind to convenient keys
;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c p 2") 'org-ps-layer-2))
;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c p 3") 'org-ps-layer-3))
;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c p 4") 'org-ps-layer-4))


(message "Start configuration of org-ref.")
;; Use-package configuration for bibtex
(use-package bibtex
  :init
  (setq bibtex-autokey-year-length 4
        bibtex-autokey-name-year-separator ""
        bibtex-autokey-year-title-separator ""
        bibtex-autokey-titleword-separator ""
        bibtex-autokey-titlewords 6
        bibtex-autokey-titlewords-stretch 1
        bibtex-autokey-titleword-length 15)
  :config
  (define-key bibtex-mode-map (kbd "H-b") 'org-ref-bibtex-hydra/body))

;; Optional: Uncomment if you need these packages
;; (use-package org-ref-ivy)
;; (use-package org-ref-arxiv)
;; (use-package org-ref-pubmed)
;; (use-package org-ref-wos)
(message "Finished configuration of org-ref.")

(setq bibtex-completion-bibliography `(,(expand-file-name "~/globalbibtex/global.bib")))  ; location of .bib file containing bibliography entries
(setq bibtex-completion-find-additional-pdfs t)  ; support for multiple pdfs for one %citekey
(setq bibtex-completion-pdf-field "File")
(setq bibtex-completion-library-path '("~/0papersLabeled/" "~/0booksLabeled/"))



(message "Started configuration of org-remark.")
;;;; org-remark
                                        ;% https://nobiot.github.io/org-remark/
(use-package org-remark
  :straight t
  :bind (;; :bind keyword also implicitly defers org-remark itself.
         ;; Keybindings before :map is set for global-map.
         ("C-c n m" . org-remark-mark)
         ("C-c n l" . org-remark-mark-line)
         :map org-remark-mode-map
         ("C-c n o" . org-remark-open)
         ("C-c n ]" . org-remark-view-next)
         ("C-c n [" . org-remark-view-prev)
         ("C-c n r" . org-remark-remove)
         ("C-c n d" . org-remark-delete))
  :init
  ;; Enable `org-remark-global-tracking-mode` when Emacs initializes
  (org-remark-global-tracking-mode +1)
  :config
  ;; Load additional modules from org-remark
  (require 'org-remark-info) ;; For Info-mode integration
  (require 'org-remark-eww)  ;; For EWW integration
  (require 'org-remark-nov)  ;; For Nov.el integration
  ;; Enable the additional modules
  (org-remark-info-mode +1)
  (org-remark-eww-mode +1)
  (org-remark-nov-mode +1))
(message "Finished configuration of org-remark.")

(message "Start bibtex-completion-bibliography configuration.")
(setq bibtex-completion-bibliography `(,(expand-file-name "~/globalbibtex/global.bib"))
      bibtex-completion-library-path `(,(expand-file-name "~/0papersLabeled/") ,(expand-file-name "~/0booksLabeled/"))
      bibtex-completion-notes-path (expand-file-name "~/org-roam/references/notes/")
      bibtex-completion-notes-template-multiple-files "* ${author-or-editor}, ${title}, ${journal}, (${year}) :${=type=}: \n\nSee [[cite:&${=key=}]]\n"
      bibtex-completion-additional-search-fields '(keywords)
      bibtex-completion-display-formats
      '((article       . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${journal:40}")
        (inbook        . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} Chapter ${chapter:32}")
        (incollection  . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${booktitle:40}")
        (inproceedings . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${booktitle:40}")
        (t             . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*}"))
      bibtex-completion-pdf-open-function #'my/pdf-open) ; [pdf-tools 2026-11-25] was macOS open

(setq bibtex-autokey-year-length 4
      bibtex-autokey-name-year-separator ""
      bibtex-autokey-year-title-separator ""
      bibtex-autokey-titleword-separator ""
      bibtex-autokey-titlewords 6
      bibtex-autokey-titlewords-stretch 1
      bibtex-autokey-titleword-length 15)







;;; Org-ref integration with Zetero
(use-package zotxt
  :straight t
  :init
  (setq zotxt-default-bibliography-style "chicago-note-bibliography"))


(use-package org-ref
  :straight t
  :after (async zotxt)
  :init
  (setq doi-utils-open-pdf-after-download t
        org-ref-show-broken-links nil
        bibtex-autokey-year-length 4
        bibtex-autokey-name-year-separator ""
        bibtex-autokey-year-title-separator ""
        bibtex-autokey-titleword-separator ""
        bibtex-autokey-titlewords 6
        bibtex-autokey-titlewords-stretch 1
        bibtex-autokey-titleword-length 15
        bibtex-autokey-name-case-convert-function 'capitalize
        bibtex-autokey-titleword-case-convert-function 'capitalize
        bibtex-autokey-name-lowercase nil
        bibtex-autokey-titleword-lowercase nil
        org-ref-bibliography-notes "~/Documents/org-ref-notes/notes.org"
        org-ref-default-bibliography '("~/globalbibtex/global.bib")
        ;; Point to Zotero's storage directory
        org-ref-pdf-directory (expand-file-name "~/0papersLabeled/")
        ;; Use Zotero for PDF download
        org-ref-get-pdf-filename-function 'org-ref-get-pdf-filename-helm-bibtex)
  :hook
  (LaTeX-mode . my-latex-setup)
  :config
  (require 'doi-utils)
  (require 'org-ref-url-utils)
  (require 'org-ref-bibtex)
  ;; (require 'org-ref-pdf)
  (defun my-org-ref-generate-file-field (Entry)
    "Generate file field string using citation key from BibTeX ENTRY.
      Format: :citekey.pdf:PDF"
    (let* ((key (cdr (assoc "=key=" entry)))
           (safe-key (replace-regexp-in-string "[^a-zA-Z0-9]" "" key)))
      (if key
          (format ":%s.pdf:PDF" safe-key)
        "")))  ; Return empty string if no key found

  ;; Set the custom function for file field generation
  (setq org-ref-get-pdf-filename-function #'my-org-ref-generate-file-field)
  ;; Ensure directories exist
  (unless (file-exists-p (file-name-directory org-ref-bibliography-notes))
    (make-directory (file-name-directory org-ref-bibliography-notes) t)))

(message "Start second configuration of org-ref.")
(use-package org-ref
  :straight (org-ref :type git :host github :repo "jkitchin/org-ref")
  :after pdf-tools
  :init
  (use-package bibtex)
  (setq bibtex-autokey-year-length 4
        bibtex-autokey-name-year-separator ""
        bibtex-autokey-year-title-separator ""
        bibtex-autokey-titleword-separator ""
        bibtex-autokey-titlewords 9
        bibtex-autokey-titlewords-stretch 9
        bibtex-autokey-titleword-length 15)
                                        ;% H is the hyper key. I have bound H to Fn. For the MacAlly keyboard, it is bound to right-command.
  (define-key bibtex-mode-map (kbd "H-b") 'org-ref-bibtex-hydra/body)
                                        ;% (use-package org-ref-ivy)
  (setq org-ref-insert-link-function 'org-ref-insert-link-hydra/body
        org-ref-insert-cite-function 'org-ref-cite-insert-ivy
        org-ref-insert-label-function 'org-ref-insert-label-link
        org-ref-insert-ref-function 'org-ref-insert-ref-link
        org-ref-cite-onclick-function (lambda (_) (org-ref-citation-hydra/body)))
                                        ; (use-package org-ref-arxiv)
                                        ; (use-package org-ref-pubmed)
                                        ; (use-package org-ref-wos)
  )
(message "Finished second configuration of org-ref.")



                                        ; April 1, 2025 configuration
(use-package org-roam
  :straight (org-roam
             :type git
             :host github
             :repo "org-roam/org-roam")
  :init
  ;; Ensure SQLite support is available
  (require 'emacsql-sqlite)

  ;; Initialize variables before loading org-roam
  (setq org-roam-v2-ack t)
  (setq org-roam-database-connector 'sqlite-builtin)
  (setq org-roam-directory (file-truename "~/org-roam/"))
  (setq org-roam-db-location (expand-file-name "org-roam.db" org-roam-directory))

  ;; Create org-roam directory if it doesn't exist
  (make-directory org-roam-directory t)

  ;; Ensure database exists and is initialized
  (unless (file-exists-p org-roam-db-location)
    (org-roam-db-sync))

  ;; Disable file notifications which might be causing issues
  (setq org-roam-db-update-on-save nil)
  :custom
  (org-roam-completion-everywhere t)
  ;; Keybindings
  :bind (:map global-map
              ("C-c n l" . org-roam-buffer-toggle)
              ("C-c n f" . org-roam-node-find)
              ("C-c n g" . org-roam-graph)
              ("C-c n i" . org-roam-node-insert)
              ("C-c n c" . org-id-get-create)
              ("C-c n n" . org-roam-node-capture)
              ("C-c n j" . org-roam-dailies-capture-today)
              ("C-c n z" . (lambda () (interactive)
                             (let ((org-roam-capture-templates
                                    (list (assoc "z" org-roam-capture-templates))))
                               (org-roam-capture))))
              ("C-c n p" . (lambda () (interactive)
                             (let ((org-roam-capture-templates
                                    (list (assoc "p" org-roam-capture-templates))))
                               (org-roam-capture)))))
  :demand t
  :config
  ;; Primary: Enable autosync mode
  (org-roam-db-autosync-mode 1)
  ;; Backup: Ensure sync on save (with debouncing)
  (defvar my/org-roam-last-sync-time 0)

  (defun my/org-roam-sync-debounced ()
    "Sync org-roam database with debouncing."
    (when (and (buffer-file-name)
               (org-roam-file-p)
               (> (- (float-time) my/org-roam-last-sync-time) 5))
      (setq my/org-roam-last-sync-time (float-time))
      (run-with-timer 0.5 nil #'org-roam-db-sync)))
  (add-hook 'after-save-hook #'my/org-roam-sync-debounced)

  ;; Sync after captures
  (add-hook 'org-roam-capture-new-node-hook
            (lambda () (run-with-timer 1 nil #'org-roam-db-sync)))

  ;; Manual sync keybinding
  (define-key org-roam-mode-map (kbd "C-c n S") #'org-roam-db-sync)

  ;; Optional: Background sync every 2 minutes when idle
  (run-with-idle-timer 120 t
                       (lambda ()
                         (when (and org-roam-directory
                                    (file-directory-p org-roam-directory))
                           (org-roam-db-sync))))


  ;; Custom functions for better integration
  (defun ml/org-roam-node-from-cite (keys-entries)
    "Create an org-roam node from bibliography."
    (interactive (list (org-ref-cite-click-mouse (mouse-location))))
    (let* ((entry (car keys-entries))
           (title (cdr (assoc "title" entry)))
           (citekey (car (car keys-entries)))
           (template-contents (concat
                               "#+title: ${title}\n"
                               "#+filetags: :literature:\n"
                               "#+date: %U\n\n"
                               "#+begin_src bibtex\n"
                               "%(dh/citar-get-bibtex \"${citekey}\")\n"
                               "#+end_src\n\n"
                               "* Source\n"
                               "Author: ${author}\n"
                               "Year: ${year}\n"
                               "Title: ${title}\n"
                               "Journal: ${journal}\n"
                               "Volume: ${volume}\n"
                               "Pages: ${pages}\n"
                               "Cite key: [cite:@${citekey}]\n"
                               "URL: ${url}\n"
                               "DOI: ${doi}\n\n"
                               "* Summary\n"
                               "%?\n\n"
                               "* Table of Tibbits\n"
                               "|-------+-------------------------------------------------------------------------------------------------------+----------|\n"
                               "| Pages | Tibbits of knowledge, factoids, results, discussion points, or insights paraphrased in your own words | Keywords |\n"
                               "|-------+-------------------------------------------------------------------------------------------------------+----------|\n"
                               "|       |                                                                                                       |          |\n"
                               "|-------+-------------------------------------------------------------------------------------------------------+----------|\n\n"
                               "* Keywords\n\n"
                               "- \n- \n- \n- \n\n"
                               "* Potential Uses\n\n"
                               "- \n- \n- \n- \n\n"
                               "* Where cited\n\n"
                               "- \n- \n- \n- \n\n"
                               "* Related Bibtex entries\n\n"
                               "- \n- \n- \n- \n")))
      (org-roam-capture-
       :templates
       `(("l" "literature" plain nil
          :if-new
          (file+head
           ,(concat "literature/${citekey}.org")
           ,template-contents)
          :unnarrowed t))
       :info (list :citekey citekey)
       :node (org-roam-node-create :title title)
       :props '(:finalize find-file))))

  ;; Custom functions for filtering nodes by system
  (defun ml/org-roam-filter-by-tag (tag-name)
    (lambda (node)
      (member tag-name (org-roam-node-tags node))))

  (defun ml/org-roam-list-notes-by-tag (tag-name)
    (mapcar #'org-roam-node-file
            (seq-filter
             (ml/org-roam-filter-by-tag tag-name)
             (org-roam-node-list))))

  ;; Load org-roam
  (require 'org-roam)

  ;; Create directories if they don't exist
  (make-directory (concat org-roam-directory "main") t)
  (make-directory (concat org-roam-directory "literature") t)
  (make-directory (concat org-roam-directory "structure") t)
  (make-directory (concat org-roam-directory "hub") t)
  (make-directory (concat org-roam-directory "keyword") t)
  (make-directory (concat org-roam-directory "projects") t)
  (make-directory (concat org-roam-directory "areas") t)
  (make-directory (concat org-roam-directory "resources") t)
  (make-directory (concat org-roam-directory "archives") t)

  ;; Initialize the database
  (unless (file-exists-p org-roam-db-location)
    (org-roam-db-sync))
  ;; Enable manual sync mode instead of automatic
  (org-roam-db-autosync-enable)
  ;; Configure node display template
  (setq org-roam-node-display-template
        (concat "${title:*} " (propertize "${tags:10}" 'face 'org-tag)))
  ;; Set capture templates
  (setq org-roam-capture-templates
        '(("l" "literature: Do not use! Use mooerlabl-citar-open-org-roam-note C-c n l" plain
           (file "~/org-roam/templates/literature-template.org")
           :if-new (file+head "literature/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}
                             #+filetags: :literature:
                             #+date: %U
                             #+begin_src bibtex
                             %(dh/citar-get-bibtex citekey)
                             #+end_src

                            * Source
                     Author: ${author}
                     Year: ${year}
                     Title: ${title}
                     Journal: ${journal}
                     Volume: ${volume}
                     Pages: ${pages}
                     Cite key: [cite:@${citekey}]
                     URL: ${url}
                     DOI: ${doi}

                     * Summary
                     %?

                     * Table of Tibbits
                     |-------+-------------------------------------------------------------------------------------------------------+----------|
                     | Pages | Tibbits of knowledge, factoids, results, discussion points, or insights paraphrased in your own words | Keywords |
                     |-------+-------------------------------------------------------------------------------------------------------+----------|
                     |       |                                                                                                       |          |
                     |       |                                                                                                       |          |
                     |       |                                                                                                       |          |
                     |       |                                                                                                       |          |
                     |-------+-------------------------------------------------------------------------------------------------------+----------|

                     * Keywords
                     -
                     -
                     -
                     -
                     -
                     -
                     -
                     -

                     * Potential Uses
                     -
                     -
                     -
                     -

                     * Where cited
                     -
                     -
                     -
                     -

                     * Related Bibtex entries"
                              :if-new (file+head "%<%Y%m%d%H%M%S>-${citekey}.org"
                                                 "#+title: ${title}\n#+filetags: :literature:citation:\n#+ROAM_REFS: [cite:@${citekey}]")
                              :unnarrowed t))

          ("m" "main/permanent/atomic" plain
           (file "~/org-roam/templates/main-template.org")
           :if-new (file+head "main/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+date: %U\n#+filetags: :permanent:\n#+lastmod: %U\n#+hugo_custom_front_matter: :skip_feed true\n\n")
           :immediate-finish nil
           :unnarrowed t
           :jump-to-captured t
           :empty-lines-before 1
           :empty-lines-after 1
           :properties (("CREATED" . "%U"))
           :unnarrowed t)

          ("s" "structure/synthesis" plain
           (file "~/org-roam/templates/structure-template.org")
           :if-new (file+head "structure/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :structure:\n#+date: %U\n")
           :unnarrowed t)

          ("h" "ZK hub/index" plain
           (file "~/org-roam/templates/zhub-template.org")
           :if-new (file+head "zhubs/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :zhub:\n#+date: %U\n")
           :unnarrowed t)

          ("j" "PARA hub/index" plain
           (file "~/org-roam/templates/phub-template.org")
           :if-new (file+head "phubs/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :phub:\n#+date: %U\n")
           :unnarrowed t)

          ("k" "zk keywords" plain
           (file "~/org-roam/templates/zkeyword-template.org")
           :if-new (file+head "zkeywords/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :zkeyword:\n#+date: %U\n")
           :unnarrowed t)

          ("y" "PARA keywords" plain
           (file "~/org-roam/templates/pkeyword-template.org")
           :if-new (file+head "pkeywords/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :pkeyword:\n#+date: %U\n")
           :unnarrowed t)

          ("o" "Protocols" plain
           (file "~/org-roam/templates/protocols-template.org")
           :if-new (file+head "protocols/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :protocols:\n#+date: %U\n")
           :unnarrowed t)

          ("e" "Enhanced Annotated Bibliography" plain
           (file "~/org-roam/templates/eab-template.org")
           :if-new (file+head "eab/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :eab:\n#+date: %U\n")
           :unnarrowed t)

          ("p" "PARA Projects" plain
           (file "~/org-roam/templates/projects-template.org")
           :if-new (file+head "projects/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :projects:\n#+date: %U\n")
           :unnarrowed t)

          ("a" "PARA Areas" plain
           (file "~/org-roam/templates/areas-template.org")
           :if-new (file+head "areas/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :areas:\n#+date: %U\n")
           :unnarrowed t)

          ("r" "PARA Resources" plain
           (file "~/org-roam/templates/resources-template.org")
           :if-new (file+head "resources/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :resources:\n#+date: %U\n")
           :unnarrowed t)

          ("v" "PARA Archive" plain
           (file "~/org-roam/templates/archive-template.org")
           :if-new (file+head "archives/%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+filetags: :archive:\n#+date: %U\n")
           :unnarrowed t)))
  ;; Enable org-roam-mode
  (org-roam-db-autosync-mode))


;; Custom functions for managing both systems
(defun ml/create-zettel-note ()
  "Create a new Zettelkasten note of a specific tytp."
  (interactive (list (completing-read "Type: " '("literature" "main" "hub" "structure" "keyword"))))
  (let ((org-roam-capture-templates
         (list (assoc (substring type 0 1) org-roam-capture-templates))))
    (org-roam-capture)))

(defun ml/create-para-note (type)
  "Create a new PARA note of specified TYPE."
  (interactive (list (completing-read "Type: " '("eab" "protocols" "projects" "areas" "resources" "archives"))))
  (let ((org-roam-capture-templates
         (list (assoc (substring type 0 1) org-roam-capture-templates))))
    (org-roam-capture)))

;; Function to show backlinks for current note
(defun ml/org-roam-show-backlinks ()
  "Show backlinks for the current note."
  (interactive)
  (org-roam-buffer-toggle)
  (org-roam-buffer-refresh))

;; Function to toggle between graph views
(defun ml/org-roam-toggle-graph-type ()
  "Toggle between Zettelkasten and PARA graph views in org-roam-ui."
  (interactive)
  (org-roam-ui-mode)
  (browse-url "http://localhost:35901"))


                                        ;% If using org-roam-protocol
                                        ;% (use-package org-roam-protocol
                                        ;%      :straight t))
                                        ;% Following https://jethrokuan.github.io/org-roam-guide/
;;;; org-roam-ui
(use-package org-roam-ui
  :straight (:host github :repo "org-roam/org-roam-ui" :files ("*.el" "out"))
  :after org-roam
  :init (when (featurep 'xwidget-internal)
          (setq org-roam-ui-browser-function #'xwidget-webkit-browse-url))
  :config
  ;; Set up org-roam-ui-mode
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t
        org-roam-ui-open-on-start t))
(message "Finished org-roam configurations")

;; Package the highlights potential crosslinks
(use-package org-roam-latte
  :straight (:host github :repo "yad-tahir/org-roam-latte")
  :hook ((text-mode . org-roam-latte-mode)
         (prog-mode . org-roam-latte-mode)))

;; Open obsidian by using the default browser
                                        ; (with-eval-after-load 'org
                                        ; (org-link-set-parameters
                                        ; "obsidian"
                                        ; :follow (lambda (link)
                                        ; (browse-url (concat "obsidian:" link)))
                                        ; :help-echo "Open Obsidian link"))



(with-eval-after-load 'org
  (org-link-set-parameters
   "obsidian"
   :follow (lambda (link)
             (start-process "obsidian" nil "open" (concat "obsidian:" link)))
   :help-echo "Open Obsidian link"))

(with-eval-after-load 'org
  (org-link-set-parameters
   "ithoughtsx"
   :follow (lambda (link)
             (start-process "ithoughtsx" nil "open" (concat "ithoughtsx:" link)))
   :help-echo "Open iThoughtsX link"))

(with-eval-after-load 'org
  (org-link-set-parameters
   "preview"
   :follow (lambda (link)
             (start-process "preview" nil "open" (concat "preview:" link)))
   :help-echo "Open Previewlink"))

(message "Start org-roam-bibtex or orb.")
;;; Known as "orb". Org-ref with BibTeX has a similar functionality.


;; First, ensure org-roam is loaded
(use-package org-roam
  :straight t
  :custom
  (org-roam-directory (file-truename "~/org-roam"))
  :config
  (org-roam-db-autosync-mode))

;; Load org-ref and bibtex-completion
(use-package org-ref
  :straight t)

(use-package bibtex-completion
  :straight t)

(use-package org-transclusion
  :straight t
  :after org
  :bind (("C-c n t" . org-transclusion-mode)))
(org-transclusion-mode)

;; Enable and configure org-cite
(use-package oc
  :straight (:type built-in)
  :config
  (require 'oc-basic)
  (require 'oc-csl)

  (setq org-cite-global-bibliography '("~/globalbibtex/global.bib")
        org-cite-insert-processor 'basic
        org-cite-follow-processor 'basic
        org-cite-activate-processor 'basic
        org-cite-basic-author-year-separator ""
        org-cite-basic-max-key-length 100))

;; Add citation key parsing function
(defun my/get-cite-key-at-point ()
  "Extract citation key at point."
  (interactive)
  (when-let* ((element (org-element-context))
              (type (org-element-type element))
              (is-cite (eq type 'citation-reference)))
    (org-element-property :key element)))

(message "Finished org-roam-bibtex.")




;; org-projects
(straight-use-package
 '(org-projects :type git :host github
                :repo "MooersLab/org-projects"
                :files ("org-projects.el")))
(require 'org-projects)
(org-projects-setup)


;;;; Configuration for numbered citations for org-cite
(setq org-cite-csl-styles-dir "~/Library/texmf/bibtex/csl/")
(setq org-cite-export-processors '((t csl)))


;; Enable numbered citations
(setq org-cite-style 'numeric)

;; Configure citation appearance
(setq org-cite-format '((t "%n")))  ; %n gives you the citation number

;; For colored numbers instead of boxes
(custom-set-faces
 '(org-cite ((t (:foreground "royal blue"))))  ; Change color as needed
 '(org-cite-number ((t (:foreground "royal blue")))))

;; Source: Karthink, Austin Emacs Meetup, January 8, 2026.
;; Enables completion list after entering [[]] with point in the center.
;; Allows skipping of the use of C-c n f and C-c n i.
(add-hook 'org-roam-find-file-hook
          (lambda ()
            (add-hook 'completion-at-point-functions
                      #'org-roam-complete-link-at-point nil t)))

(message "Start orgrr conifguration")
(use-package orgrr
  :straight (orgrr :type git :host github :repo "rtrppl/orgrr" :branch "main")
  :bind
  (:map global-map
        ("C-o" . nil)
        ("C-o f" . orgrr-find)
        ("C-o l" . orgrr-show-backlinks)
        ("C-o i" . orgrr-insert)
        ("C-o I" . orgrr-insert-project)
        ("C-o A" . orgrr-add-to-project)
        ("C-o P" . orgrr-open-project)
        ("C-o r" . orgrr-show-related-notes)
        ("C-o o" . orgrr-change-container)
        ("C-o a" . orgrr-add-zettel)
        ("C-o z" . orgrr-find-zettel)
        ("C-o s" . orgrr-show-sequence)
        ("C-o p" . orgrr-open-previous-zettel)
        ("C-o n" . orgrr-open-next-zettel)
        ("C-o N" . orgrr-no-find-zettel)
        ("C-o O" . orgrr-open-ref-url)
        ("C-o c" . orgrr-compile-sequence)))

;; Avoid fonfification glitch with underscores uses for emphasis in note names.
;; [port] wrapped because org is loaded lazily in this configuration.
(with-eval-after-load 'org
  (add-to-list 'org-emphasis-alist '("_" nil)))
(message "End orrgr configuration")



(use-package ob-rx
  :straight (ob-rx :type git
                   :host sourcehut
                   :repo "lepisma/ob-rx")
  :after (org all-the-icons))


(message "Start toggle-state-at-point for use with images and equations.")
                                        ;% Place point on link to image. Left-click to display image in another buffer. Enter C-c t to display the code of the link for easy editing.
                                        ;% Place point on equation. Enter C-c t to render it with MathJax. Left click on the rendered equation to switch back to the code.
                                        ;% Put multiline code from mathpix between double dollar signs and treat as being on one line.
                                        ;% This trick does not work with the equation environment compressed to one line. You have to use M-x math-preview-region.
                                        ;% I modified this from https://emacs.stackexchange.com/questions/59151/how-can-i-switch-a-preview-image-in-an-org-mode-buffer-to-its-source-block
                                        ;%
                                        ;% I ran out of time to determine how to render an active region. I need to find the analog of the latex-fragment:
                                        ;% ('latex-???? (math-preview-region))
                                        ;% ???? has to be some kind of an org-element-type. org-latex-section does not work.
                                        ;% This would enable using this application of the math-preview-region to render equation environments.
(defun bhmm/toggle-state-at-point ()
  (interactive)
  (let ((ctx (org-element-context)))
    (pcase (org-element-type ctx)
      ('link           (org-toggle-link-display))
      ('latex-fragment (math-preview-at-point)))))

                                        ;% (define-key org-mode-map (kbd "C-c t") #'bhmm/toggle-state-at-point)
(message "End toggle-state-at-point for use with images and equations.")

(message "Start ox-typst.")
(use-package ox-typst
  :straight (ox-typst :type git :host github :repo "jmpunkt/ox-typst")
  :after org)
(message "Finished ox-typst.")




(setq org-babel-python-command "/opt/local/bin/python3.12")  ;; Or path to your preferred Python executable

;; Enable org-babel for Python
(use-package ob-python
  :straight nil  ;; ob-python is part of org-mode, no need to install separately
  :ensure nil  ;; [port] added. Without it, package.el tries to install this from an archive.
  :after org)

;; Set this in your config to handle broken links more gracefully
(setq org-export-with-broken-links 'mark)

;; ADVANCED UNDOCUMENTED EXPORT SETTINGS FOR EWS


;; requires GraphViz software
                                        ; (org-babel-do-load-languages
                                        ;     'org-babel-load-languages
                                        ;     '((dot . t))) ; this line activates GraophViz dot


;; [port] added so that the next form finds its package under straight.
(straight-use-package 'org-projectile)
(straight-use-package 'org-project-capture)
(require 'org-projectile)

(require 'org-project-capture)
(global-set-key (kbd "C-c n p") 'org-project-capture-project-todo-completing-read)
(setq org-project-capture-default-backend
      (make-instance 'org-project-capture-projectile-backend))
(setq org-project-capture-projects-file "~/org/projects.org")
;; Use TODO.org file in individual project.
(setq org-project-capture-strategy
	  (make-instance 'org-project-capture-combine-strategies
					 :strategies (list (make-instance 'org-project-capture-single-file-strategy)
									   (make-instance 'org-project-capture-per-project-strategy))))
;; <<< End of block ported from source lines 5138 to 6556.








;;; org-tempo
;;; re-enanble the use of <q tab to generate quote blocks. <s for src blocks. <C for comment blocks.
(require 'org-tempo)

;; >>> Ported from ~/e30fewpackages/init.el, source lines 6566 to 6801.
;;; org-similarity
;;(straight-use-package '(org-similarity :type git :host github :repo "brunoarine/org-similarity" :branch "main"))

;; org-similarity.el requires f but does not declare it.
(straight-use-package 'f)
(use-package org-similarity
  :straight (org-similarity :type git :host github
                            :repo "brunoarine/org-similarity"
                            :files ("org-similarity.el"))
  :demand t)

                                        ; Directory to scan for possibly similar documents.
;; org-roam users might want to change it to `org-roam-directory'.
(setq org-similarity-directory org-roam-directory)

;; Filename extension to scan for similar text. By default, it will
;; only scan Org-mode files, but you can change it to scan other
;; kind of files as well.
(setq org-similarity-file-extension-pattern "*.org")

;; Changing this value will impact stopwords filtering and word stemmer.
;; The following languages are supported: Arabic, Danish, Dutch, English, Finnish,
;; French, German, Hungarian, Italian, Norwegian, Portuguese, Romanian, Russian,
;; Spanish and Swedish.
(setq org-similarity-language "english")

;; Algorithm to use when generating the scores list. The possible choices are
;; `tfidf' or `bm25'. Default is `tfidf' and it generally works better in
;; most cases. However, `bm25' may be a bit more robust in rare cases, depending
;; on the size of your notes.
(setq org-similarity-algorithm "tfidf")

;; How many similar entries to list at the end of the buffer.
(setq org-similarity-number-of-documents 10)

;; Minimum document size (in number of characters) to be included in the corpus.
;; It includes every character, including the file properties drawer.
;; Default is 0 (include all documents, even empty ones).
(setq org-similarity-min-chars 0)

;; Whether to prepend the list entries with similarity scores.
(setq org-similarity-show-scores nil)

;; Similarity score threshold. All results with a similarity score below this
;; value will be omitted from the final list.
;; Default is 0.05.
(setq org-similarity-threshold 0.05)

;; Whether the resulting list of similar documents will point to ID property or
;; filename. Default is nil.
;; However, I recommend setting it to `t' if you use `org-roam' v2.
(setq org-similarity-use-id-links nil)

;; Scan for files inside `org-similarity-directory' recursively.
(setq org-similarity-recursive-search nil)

;; Filepath to a custom Python interpreter (e.g. '/path/to/venv/bin/python'
;; If the package's requirements aren't met, `org-similarity' will try to
;; install or upgrade them automatically. If `nil', the package will create
;; and use a virtual environment in the same directory where `org-similarity'
;; is located (usually `~/.emacs.d/.local' if you installed via a package
;; manager, or in the path where you cloned this repo and loaded the package
;; manually).
(setq org-similarity-custom-python-interpreter nil)

;; Remove first result from the scores list. Useful if the current buffer is
;; saved in the searched directory, and you don't want to see it included
;; in the list. Default is nil."
(setq org-similarity-remove-first nil)

;; Text to show in the list heading. You can set it to "" if you
;; wish to hide the heading altogether.
(setq org-similarity-heading "** Related notes")

;; String to prepend the list items. You can set it to "* " to turn each
;; item into org headings, or "- " to turn them into an unordered org list.
;; Set the variable to "" to hide prefixes.
(setq org-similarity-prefix "- ")


;;; org-supertag
                                        ; (straight-use-package 'ht)
                                        ; (straight-use-package '(org-supertag :host github :repo "yibie/org-supertag"))
                                        ; (setq org-supertag-sync-directories '("~/org-roam/" "~/abibNotes/"))
                                        ; (eval-after-load 'gptel
                                        ;   '(require 'org-supertag))
                                        ; ;; Control whether to enable AI services
                                        ; ;; Set to nil to disable AI services, t by default
                                        ; (setq org-supertag-bridge-enable-ai nil)

;; Org-workbench manual installation
(straight-use-package
 '(org-workbench :type git :host github :repo "yibie/org-workbench"))
(with-eval-after-load 'org-roam
  ;; Require the package
  (require 'org-workbench)
  ;; Ensure the data structure is properly initialized
  (unless (and (boundp 'org-workbench-workbenches)
               (hash-table-p org-workbench-workbenches))
    (setq org-workbench-workbenches (make-hash-table :test 'equal)))
  ;; Now run setup
  (org-workbench-setup))

;; Suggested key bindings for org-mode
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c w a") 'org-workbench-add-subtree)
  (define-key org-mode-map (kbd "C-c w h") 'org-workbench-add-heading)
  (define-key org-mode-map (kbd "C-c w f") 'org-workbench-add-file)
  (define-key org-mode-map (kbd "C-c w m") 'org-workbench-manage)
  (define-key org-mode-map (kbd "C-c w s") 'org-workbench-show))

  ; (use-package org-workbench
  ;   :straight (:host github :repo "yibie/org-workbench")
  ;   :after org-roam ; or org-roam, org-brain, etc.
  ;   :config
  ;   (org-workbench-setup))


;;;; OUTLINE MAGIC Enables the folding of a LaTeX file
(add-hook 'LaTeX-mode-hook 'outline-minor-mode)
(use-package outline-magic
  :straight t
  :config
  (define-key outline-minor-mode-map (kbd "<C-tab>") 'outline-cycle)
  (define-key outline-minor-mode-map (kbd "<M-up>") 'outline-previous-visible-heading)
  (define-key outline-minor-mode-map (kbd "<M-down>") 'outline-next-visible-heading)
  (define-key outline-minor-mode-map (kbd "<M-S-up>") 'outline-backward-same-level)
  (define-key outline-minor-mode-map (kbd "<M-S-down>") 'outline-forward-same-level)
  )

;; ---------------------------------------------------------------------
;; Add this to your init.el after org-roam and org-noter are loaded
;; ---------------------------------------------------------------------

(defun my/org-noter-create-skeleton ()
  "Create a skeleton for org-noter in the current entry."
  (interactive)
  (let ((pdf-file (read-file-name "PDF file: ")))
    (org-entry-put nil "NOTER_DOCUMENT" (expand-file-name pdf-file))
    (org-noter)))

(defun my/org-roam-noter-from-pdf ()
  "Open the current PDF in Org-roam and start Org-noter.
   This function:
   1. Takes the current PDF file path.
   2. Prompts you to create/find an Org-roam node.
   3. Inserts the :NOTER_DOCUMENT: property pointing to this PDF.
   4. Starts the org-noter session."
  (interactive)
  (let ((pdf-file (buffer-file-name)))
    (if (not (and pdf-file (string-suffix-p ".pdf" pdf-file)))
        (message "Buffer is not a PDF file.")
      ;; Capture the file path
      (let ((pdf-path (expand-file-name pdf-file)))
        ;; Create or Find the Node
        (org-roam-node-find)
        ;; Once inside the node, we check if the property exists
        (unless (org-entry-get nil "NOTER_DOCUMENT")
          (org-entry-put nil "NOTER_DOCUMENT" pdf-path))
        ;; Start Noter
        (org-noter)))))

;; Keybinding Recommendation
;; Bind this to a key in pdf-view-mode-map
;; [autoslip 2026-11-25] Disabled. C-c n in a PDF buffer is now bound to
;; org-noter in the autoslip section, and this later binding would override it.
                                        ; (with-eval-after-load 'pdf-tools
                                        ;   (define-key pdf-view-mode-map (kbd "C-c n") 'my/org-roam-noter-from-pdf))


(defun org-advance-scheduled-dates-region ()
  "Advance every SCHEDULED timestamp in the active region by one day.
  Uses `org-timestamp-change' so repeaters, warnings, and bracket
  style are preserved automatically."
  (interactive)
  (unless (use-region-p)
    (user-error "No active region"))
  (save-excursion
    (let ((end (copy-marker (region-end)))
          (count 0))
      (goto-char (region-beginning))
      (while (re-search-forward org-scheduled-time-regexp end t)
        ;; Point sits just after the timestamp. Step back into it.
        (goto-char (match-beginning 1))
        (org-timestamp-change 1 'day)
        ;; Move past this timestamp so we do not loop on it.
        (goto-char (match-end 0))
        (setq count (1+ count)))
      (set-marker end nil)
      (if (zerop count)
          (message "No SCHEDULED dates found in the selected region.")
        (message "Advanced %d SCHEDULED date(s) in region." count)))))
                                        ;
                                        ; (use-package appt
                                        ;   :after org-agenda
                                        ;   :config
                                        ;   (setq appt-disp-window-function
                                        ;         (lambda (minutes-to now text)
                                        ;           (org-show-notification
                                        ;            (format "In %s minutes:\n%s"
                                        ;                    minutes-to text)))
                                        ;         appt-display-interval 15
                                        ;         appt-display-mode-line nil
                                        ;         appt-message-warning-time 60)
                                        ;
                                        ;   (define-advice appt-activate (:after (&optional _arg) hold-your-horses)
                                        ;     "`appt-activate' is too eager, rein it in."
                                        ;     (remove-hook 'write-file-functions #'appt-update-list)
                                        ;     (when (timerp appt-timer)
                                        ;       (timer-set-time appt-timer (current-time) 600)))
                                        ;
                                        ;   (define-advice appt-check (:before (&optional _force) read-from-org-agenda)
                                        ;     "Read events from Org agenda is possible."
                                        ;     (and (featurep 'org-agenda)
                                        ;          (ignore-errors
                                        ;            (let ((inhibit-message t))
                                        ;              (org-agenda-to-appt t))))))

(setq org-agenda-block-separator 8411)
(setq org-agenda-custom-commands
      '(("v" "A better agenda view"
         ((tags "PRIORITY={^A}"
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "High-priority unfinished tasks:")))
          (tags "PRIORITY={^B}"
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "Medium-priority unfinished tasks:")))
          (tags "PRIORITY={^C}"
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "Low-priority unfinished tasks:")))
          (agenda "")
          (alltodo "")))))
(setq org-agenda-sorting-strategy '((tags priority-down)))

(defun org-advance-scheduled-dates-region ()
  "Advance every SCHEDULED timestamp in the active region by one day.
Uses `org-timestamp-change' so repeaters, warnings, and bracket
style are preserved automatically."
  (interactive)
  (unless (use-region-p)
    (user-error "No active region"))
  (save-excursion
    (let ((end (copy-marker (region-end)))
          (count 0))
      (goto-char (region-beginning))
      (while (re-search-forward org-scheduled-time-regexp end t)
        ;; Point sits just after the timestamp. Step back into it.
        (goto-char (match-beginning 1))
        (org-timestamp-change 1 'day)
        ;; Move past this timestamp so we do not loop on it.
        (goto-char (match-end 0))
        (setq count (1+ count)))
      (set-marker end nil)
      (if (zerop count)
          (message "No SCHEDULED dates found in the selected region.")
        (message "Advanced %d SCHEDULED date(s) in region." count)))))



(message "Finished O package configurations")
;; <<< End of block ported from source lines 6566 to 6801.








;;;; Skim

(setq org-latex-pdf-process
      '("xelatex -interaction nonstopmode --shell-escape -synctex=1 -output-directory %o %f"
        "bibtex %b"
        "makeindex -s %b.ist -o %b.ind %b.idx"
        "makeindex -s %b.ist -o %b.and %b.ain"
        "makeglossaries %b"
        "xelatex -interaction nonstopmode --shell-escape -synctex=1 -output-directory %o %f"
        "xelatex -interaction nonstopmode --shell-escape -synctex=1 -output-directory %o %f"))

(defun skim-forward-search ()
  "Forward search from the current org/LaTeX source position to Skim."
  (interactive)
  (let* ((tex-file (buffer-file-name))
         (pdf-file (concat (file-name-sans-extension tex-file) ".pdf"))
         (line (line-number-at-pos)))
    (shell-command
     (format "/Applications/Skim.app/Contents/SharedSupport/displayline -b -g %d %s %s"
             line
             (shell-quote-argument pdf-file)
             (shell-quote-argument tex-file)))))

(global-set-key (kbd "C-c s") #'skim-forward-search)


(setq org-latex-default-packages-alist
      (append org-latex-default-packages-alist '()))

;; Keep the intermediate .tex file for SyncTeX to reference
(setq org-latex-remove-logfiles nil)


;; The Package: org-noter with Skim as the Viewer

(use-package org-noter
  :straight t
  :config
  (setq org-noter-notes-search-path '("~/org-roam/references/"))
  (setq org-noter-auto-save-last-location t)
  (setq org-noter-doc-split-fraction '(0.4 0.6))
  (setq org-noter-always-create-frame nil))

;;  Directing Org-noter to Open PDFs in Skim

(defun my/org-noter-open-in-skim (orig-fun &rest args)
  "Open PDF documents in Skim instead of pdf-tools or DocView."
  ;; [pdf-tools 2026-11-25] Skim is now the fallback. The advice only acts
  ;; when `my/pdf-use-skim' is non-nil. Toggle it with M-x my/pdf-toggle-skim.
  (let ((doc (car args)))
    (if (and (bound-and-true-p my/pdf-use-skim)
             doc (string-match-p "\\.pdf\\'" doc))
        (shell-command
         (format "open -a Skim %s" (shell-quote-argument doc)))
      (apply orig-fun args))))

(advice-add 'org-noter--open-document-maybe
            :around #'my/org-noter-open-in-skim)











;;; P
(message "Start P package configurations")

(message "Started pdb-mode package configurations.")
;;;; pdb-mode
(use-package pdb-mode
  :straight (pdb-mode :type git :host github :repo "sixpi/pdb-mode"))
(message "Finished pdb-mode package configurations.")

(message "Started pdf-tools package configurations.")
;;;; pdf-tools
                                        ; ** Safe to restore your PATH
                                        ; Your normal PATH with Homebrew is fine for everyday use. The binary will continue to use the MacPorts libraries it was linked against at compile time.
                                        ; ** One precaution for the future
                                        ; If you ever need to recompile pdf-tools (e.g., after an update), temporarily set the MacPorts-only PATH again:
                                        ; #+begin_src bash
                                        ; export PATH="/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin"
                                        ; export PKG_CONFIG_PATH="/opt/local/lib/pkgconfig"
                                        ; #+end_src
                                        ; Then rebuild. Or you could add a shell alias for this:
                                        ; #+begin_src bash
                                        ; Add to ~/.zshrc
                                        ; alias macports-env='export PATH="/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin" && export PKG_CONFIG_PATH="/opt/local/lib/pkgconfig"'
                                        ; #+end_src


                                        ;%  Emacs has a built-in DocView package that can display PDFs but it is not as versatile as pdf-tools.
                                        ;%  You will likely by prompted to run pdf-tools-install to compile it.
                                        ;%  It is needed to be able to annotate PDF from inside Emacs.
                                        ;%  I have not gotten that far.
;; (use-package pdf-tools
;; :straight t
;; ;; :pin manual ;; manually update
;; :config
;; ;; initialise
;; (pdf-tools-install)
;; ;; open pdfs scaled to fit width
;; (setq-default pdf-view-display-size 'fit-width)
;; ;; use normal isearch
;; (define-key pdf-view-mode-map (kbd "C-s") 'isearch-forward)
;; :custom
;; (pdf-annot-activate-created-annotations t "automatically annotate highlights"))

                                        ; (use-package pdf-tools
                                        ;   :straight t
                                        ;
                                        ;   :config
                                        ;   (pdf-tools-install)
                                        ;   ;; Open PDFs automatically with pdf-tools
                                        ;   (add-to-list 'auto-mode-alist '("\\.pdf\\'" . pdf-view-mode))
                                        ;   (add-hook 'pdf-view-mode-hook (lambda () (display-line-numbers-mode -1))))

                                        ; (use-package pdf-tools
                                        ; :straight t
                                        ; :init
                                        ; (setq pdf-info-epdfinfo-program
                                        ; (expand-file-name "epdfinfo"
                                        ; (file-name-directory (locate-library "pdf-tools"))))
                                        ; :config
                                        ; (pdf-tools-install :no-query)
                                        ; (setq pdf-view-use-scaling t)
                                        ; (setq-default pdf-view-display-size 'fit-page)
                                        ; :hook
                                        ; (pdf-view-mode . (lambda () (display-line-numbers-mode -1))))

(keymap-global-set "C-c C-g" #'doi-add-bibtex-entry)


                                        ; (use-package org-pdftools
                                        ; :straight t
                                        ; :hook (org-mode . org-pdftools-setup-link))

;; [pdf-tools 2026-11-25] Disabled. openwith intercepted every .pdf and sent it
;; to Skim, so pdf-tools never saw a PDF. Skim remains available through
;; M-x my/pdf-toggle-skim and M-x my/pdf-open-in-skim (see the pdf-tools section).
                                        ; (use-package openwith
                                        ;   :config
                                        ;   (openwith-mode t)
                                        ;   (setq openwith-associations '(("\\.pdf\\'" "open" (file)))))
                                        ;   (setq openwith-associations
                                        ;         '(("\\.pdf\\'" "/Applications/Skim.app/Contents/MacOS/Skim" (file))))



;; Fix polymode incompatibility with Emacs 30's define-keymap.
;; Polymode passes alist pairs like ("<" . func) as single args;
;; define-keymap expects them as two separate args: "<" func.
(when (>= emacs-major-version 30)
  (define-advice define-keymap (:filter-args (args) flatten-alist-pairs)
    "Flatten any cons-cell pairs in ARGS into flat key definition pairs."
    (let (result)
      (dolist (arg args (nreverse result))
        (if (and (consp arg) (not (keywordp (car arg))) (atom (cdr arg)))
            (progn (push (car arg) result)
                   (push (cdr arg) result))
          (push arg result))))))

                                        ; (straight-use-package
                                        ; '(pdf-tools
                                        ; :host github
                                        ; :repo "vedang/pdf-tools"
                                        ; :files ("lisp/*.el" "server/")
                                        ; :build (:not autoloads)))
                                        ;

                                        ; (use-package pdf-tools
                                        ; :straight t
                                        ; :mode ("\.pdf\'" . pdf-view-mode)
                                        ; :config
                                        ; (pdf-tools-install :no-query)
                                        ; ;; For retina displays on Macs
                                        ; (setq pdf-view-use-scaling t)
                                        ; ;; PDF default page width behavior
                                        ; (setq-default pdf-view-display-size 'fit-page)
                                        ; :hook
                                        ; (pdf-view-mode . (lambda () (display-line-numbers-mode -1))))

;; [pdf-tools 2026-11-25] Active configuration. pdf-tools is the default PDF
;; reader. Skim is the fallback.
(defvar my/pdf-use-skim nil
  "When non-nil, open PDFs in Skim instead of pdf-tools.
This affects citar, bibtex-completion, and org-noter.
Toggle it with \\[my/pdf-toggle-skim].")

(defun my/pdf-toggle-skim ()
  "Toggle between pdf-tools and Skim as the PDF reader."
  (interactive)
  (setq my/pdf-use-skim (not my/pdf-use-skim))
  (message "PDFs now open in %s" (if my/pdf-use-skim "Skim" "pdf-tools")))

(defun my/pdf-open-in-skim (&optional file)
  "Open FILE, or the PDF in the current buffer, in Skim."
  (interactive)
  (let ((file (or file (buffer-file-name))))
    (unless (and file (string-match-p "\\.pdf\\'" file))
      (user-error "No PDF file to open"))
    (start-process "skim" nil "open" "-a" "Skim" (expand-file-name file))))

(defun my/pdf-open (file)
  "Open FILE in pdf-tools, or in Skim when `my/pdf-use-skim' is non-nil."
  (if my/pdf-use-skim
      (my/pdf-open-in-skim file)
    (find-file file)))

(use-package pdf-tools
  :straight t
  :mode ("\\.pdf\\'" . pdf-view-mode)
  :magic ("%PDF" . pdf-view-mode)
  :init
  ;; Opening a PDF loads pdf-view, not pdf-tools, so finish the setup here.
  ;; The first run compiles epdfinfo, which needs poppler (see the PATH note above).
  (with-eval-after-load 'pdf-view
    (require 'pdf-tools)
    (pdf-tools-install :no-query))
  :config
  (setq-default pdf-view-display-size 'fit-width)
  (setq pdf-view-use-scaling t
        pdf-annot-activate-created-annotations t)
  (define-key pdf-view-mode-map (kbd "C-s") #'isearch-forward)
  (define-key pdf-view-mode-map (kbd "C-c s") #'my/pdf-open-in-skim)
  (add-hook 'pdf-view-mode-hook
            (lambda () (display-line-numbers-mode -1)))
  ;; Refresh the PDF buffer after AUCTeX recompiles the document.
  (add-hook 'TeX-after-compilation-finished-functions
            #'TeX-revert-document-buffer))

(message "Finished pdf-tools package configurations.")
                                        ; (message "Started pi-coding-agent configurations.")
                                        ; ;; https://github.com/VandeeFeng/pimacs
                                        ; (use-package pi-coding-agent
                                        ;   :straight t
                                        ;   :init (defalias 'pi 'pi-coding-agent))
                                        ; (message "Finished pi-coding-agent configurations.")


(straight-use-package '(pdf-text :host github :repo "agzam/pdf-text"))
(with-eval-after-load 'pdf-view
  (define-key pdf-view-mode-map (kbd "C-c x") #'pdf-view-as-text))

(with-eval-after-load 'emureader
  (define-key emureader-mode-map (kbd "C-c x") #'pdf-view-as-text))

(with-eval-after-load 'pdf-text
  (define-key pdf-text-mode-map (kbd "RET") #'pdf-text-show-in-pdf)
  (define-key pdf-text-mode-map (kbd "q") #'bury-buffer))




(message "Started popper configurations.")
(use-package popper
  :straight t)
(message "Finished popper package configurations.")


(require 'posframe)
(defvar my-posframe-buffer " *my-posframe-buffer*")

                                        ; (with-current-buffer (get-buffer-create my-posframe-buffer)
                                        ;   (erase-buffer)
                                        ;   (insert "Hello world"))

;; [posframe 2026-11-29] Disabled. This test form opened an empty child frame
;; during startup. Startup stopped at this point on 2026-11-29, and
;; perspective saved the child frame as a one-cell dedicated window.
;; (when (and (display-graphic-p) (posframe-workable-p))
;;   (posframe-show my-posframe-buffer :position (point)))

                                        ; (when (posframe-workable-p)
                                        ;   (posframe-show my-posframe-buffer
                                        ;                  :position (point)))

;; Homemade alternative to piper
;; (add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/mac-say-tts-el")
;; (require 'mac-say-tts)
;; (add-hook 'org-mode-hook 'mac-say-tts-mode)
;; (add-hook 'latex-hook 'mac-say-tts-mode)
;; (add-hook 'markdown-hook 'mac-say-tts-mode)

;; tests
;; run interactively with M-x ert-run-tests-interactively RET t RET
;; or in the terminal
                                        ;% /Applications/Emacs30.1.app/Contents/MacOS/Emacs -batch -l ert -l mac-say-tts.el -l mac-say-tts-tests.el -f ert-run-tests-batch-and-exit
;; (add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/mac-say-tts-el")
;; (require 'mac-say-tts-tests)



(message "Started hydra package configurations.")
;;;; hydra
;; hydra provides defhydra, which my-hydras.el uses for its menus.
(use-package hydra
  :straight t
  :demand t)

;;;; pretty-hydra
(use-package pretty-hydra
  :straight t
  :after hydra)

;; [private 2026-11-29] my-hydras and reload-hydras moved to private-post-init.el.

(unless (fboundp 'reload-init)
  (defun reload-init ()
    "Reload init.el."
    (interactive)
    (load-file user-init-file)
    (message "Reloaded %s" user-init-file)))
(message "Finished hydra package configurations.")


;; Do not treat home directory as a project
(with-eval-after-load 'project
  (defun my-project-try-local (dir)
    "Prevent home directory from being treated as a project."
    (let ((home (expand-file-name "~")))
      (unless (string= (expand-file-name dir) home)
        (project-try-vc dir))))

  ;; Replace the default VC project finder
  (setq project-find-functions
        (list #'my-project-try-local)))


;; ============================================================
;; tenKprojects Configuration (Advanced)
;; ============================================================

(use-package persp-projectile
  :straight t
  :after (perspective projectile))

;; Load dependencies first
(use-package projectile
  :straight t
  :config
  (projectile-mode +1)
  (define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)
  (define-key projectile-mode-map (kbd "C-c C-p") 'projectile-command-map)
  (define-key projectile-command-map (kbd "p") 'projectile-persp-switch-project)
  ;; Projectile performance settings
  (setq projectile-enable-caching t)
  (setq projectile-indexing-method 'alien)
  (setq projectile-sort-order 'recently-active)
  (setq -completion-system 'default))  ; or 'ivy, 'helm, 'vertico


(use-package perspective
  :straight t
  :demand t
  :bind (("C-x k" . persp-kill-buffer*)
         ("C-x C-b" . persp-list-buffers))
  :custom
  (persp-mode-prefix-key (kbd "C-c M-p"))
  (persp-show-modestring t)

  ;; Optional: Save perspective state between sessions
  (persp-state-default-file
   (expand-file-name "perspective-state" user-emacs-directory))

  :config
  ;; Auto-save perspective state on exit
  ;; [gui-guard 2026-11-29] Save only from GUI Emacs, so a terminal session
  ;; cannot overwrite the GUI window layout.
  (add-hook 'kill-emacs-hook
            (lambda ()
              (when (display-graphic-p)
                (persp-state-save))))

  :init
  (persp-mode))


(add-hook 'emacs-startup-hook
          (lambda ()
            ;; [port] changed. The old lines read ~/minimal-emacs.d/perspective-state, which is an empty
            ;; directory. The state file is saved to persp-state-default-file, under var/.
            ;; [gui-guard 2026-11-29] Load only in GUI Emacs. A failed restore
            ;; is reported as a message and does not stop startup.
            (when (and (display-graphic-p)
                       (file-regular-p persp-state-default-file))
              (condition-case err
                  (persp-state-load persp-state-default-file)
                (error
                 (message "Perspective state not restored: %s"
                          (error-message-string err)))))))


;; [private 2026-11-29] tenKprojects moved to private-post-init.el.


(use-package prisma
    :straight (prisma :type git :host github :repo "agzam/prisma.el")
    :commands (prisma-convert prisma-md-install-grammars)
    :config
    (prisma-yank-mode 1)
    )

(message "Finished P package configurations.")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7116 to 7129.
(message "Start Q package configurations.")
;;; Q

                                        ; ;; Workaround for poly-noweb keymap incompatibility with Emacs 30+
                                        ; (with-eval-after-load 'poly-noweb
                                        ;   (unless (keymapp poly-noweb-mode-map)
                                        ;     (setq poly-noweb-mode-map
                                        ;           (let ((map (make-sparse-keymap)))
                                        ;             (set-keymap-parent map polymode-minor-mode-map)
                                        ;             (define-key map "<" #'poly-noweb-electric-<)
                                        ;             map))))

;; (require 'quarto-mode)
(message "Finished Q package configurations.")
;; <<< End of block ported from source lines 7116 to 7129.



;;; R
(message "Start R package configurations.")



(use-package remoto)


                                        ; ;; source:  https://codeberg.ort/divyaranjan/emacs-reader
                                        ; (add-to-list 'load-path "~/minimal-emacs.d/var/manual-install/emacs-reader")
  
  
  
                                        ;    (require 'reader)

(use-package emureader
  :straight '(emureader :type git :host codeberg
                        :repo "monadicsheep/emureader"
                        :files ("*.el" "emureader-dyn.dylib")
                        :pre-build ("make" "all")))

(require 'emureader-saveplace)


(use-package recursive-narrow
  :straight t)
(require 'recursive-narrow)

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7166 to 7181.
;; [private 2026-11-29] relabel-paper-pdf moved to private-post-init.el.


(message "Finished R package configurations.")
;; <<< End of block ported from source lines 7166 to 7181.



;;; S
(message "Start S package configurations.")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7199 to 7203.
;;;; Server
(use-package server
  :defer 1
  :config
  (unless (server-running-p)
    (server-start)))
;; <<< End of block ported from source lines 7199 to 7203.


 ;;;; sh-script code to automate the formatting of bash hell scripts
(use-package sh-script
  :mode (("\\.sh\\'" . sh-mode)
         ("\\.bash\\'" . sh-mode))
  :hook ((sh-mode . (lambda ()
                      (setq indent-tabs-mode nil)  ; Use spaces instead of tabs
                      (setq tab-width 4)
                      (setq sh-basic-offset 4)
                      (setq sh-indentation 4)))
         (sh-mode . sh-electric-here-document-mode))
  :config
  (setq sh-indent-after-case 4)
  (setq sh-indent-for-case-label 0)
  (setq sh-indent-for-case-alt '+)

  ;; Auto-format function
  (defun sh-format-buffer ()
    "Format the shell script buffer."
    (interactive)
    (let ((point (point)))
      (save-excursion
        (goto-char (point-min))
        (while (not (eobp))
          (if (looking-at "^[ \t]*$")
              (delete-horizontal-space))
          (forward-line 1)))
      (indent-region (point-min) (point-max))
      (goto-char point)))

  ;; Bind format function to key
  (define-key sh-mode-map (kbd "C-c C-f") 'sh-format-buffer)

  ;; Optional: Format on save
  (add-hook 'sh-mode-hook
            (lambda ()
              (add-hook 'before-save-hook 'sh-format-buffer nil t))))

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7244 to 7248.
;;;; Spacious padding
(use-package spacious-padding
  :straight t
  :custom
  (line-spacing 3)
  (spacious-padding-mode 1))
;; <<< End of block ported from source lines 7244 to 7248.



;; Capturing Page-anchored Notes from Skim into Org-noter
(defun my/skim-current-page ()
  "Return the current page number displayed in Skim via AppleScript."
  (string-to-number
   (shell-command-to-string
    "osascript -e 'tell application \"Skim\" to get index of current page of front document'")))

(defun my/org-noter-insert-note-at-skim-page ()
  "Insert an org-noter note heading anchored to the current Skim page."
  (interactive)
  (let ((page (my/skim-current-page)))
    (org-noter-insert-note)
    ;; Update the NOTER_PAGE property to match Skim's current page
    (org-entry-put nil "NOTER_PAGE" (number-to-string page))))

(with-eval-after-load 'org-noter
  (define-key org-noter-notes-mode-map
              (kbd "C-c i") #'my/org-noter-insert-note-at-skim-page))

;; Importing Skim's Exported Notes into Org

(defun my/import-skim-notes (skim-txt-file org-file pdf-file)
  "Parse a Skim exported notes TXT-FILE and append org-noter headings to ORG-FILE."
  (interactive
   (list (read-file-name "Skim notes txt: ")
         (read-file-name "Target org file: ")
         (read-file-name "PDF file: ")))
  (with-temp-buffer
    (insert-file-contents skim-txt-file)
    (let ((notes '()))
      (while (re-search-forward
              "^Page \\([0-9]+\\)\\(?:[^\n]*\\)\n\\(\\(?:.*\n?\\)*?\\)\\(?:Page\\|\\'" nil t)
        (push (cons (match-string 1) (match-string 2)) notes))
      (with-current-buffer (find-file-noselect org-file)
        (goto-char (point-max))
        (insert (format "\n* Notes from %s\n"
                        (file-name-nondirectory pdf-file)))
        (insert (format ":PROPERTIES:\n:NOTER_DOCUMENT: %s\n:END:\n" pdf-file))
        (dolist (note (nreverse notes))
          (insert (format "** Note\n:PROPERTIES:\n:NOTER_PAGE: %s\n:END:\n%s\n"
                          (car note) (cdr note))))
        (save-buffer)))))



;;;; stripcase
(use-package stripspace
  :straight (stripspace
             :type git
             :host github
             :repo "jamescherti/stripspace.el")
  :commands stripspace-local-mode
  ;; Enable for prog-mode and text-mode
  :hook ((prog-mode . stripspace-local-mode)
         (text-mode . stripspace-local-mode)
         (conf-mode . stripspace-local-mode))
  :custom
  ;; The `stripspace-only-if-initially-clean' option:
  ;; - nil to always delete trailing whitespace.
  ;; - Non-nil to only delete whitespace when the buffer is clean initially.
  ;; (The initial cleanliness check is performed when `stripspace-local-mode'
  ;; is enabled.)
  (stripspace-only-if-initially-clean nil)

  ;; Enabling `stripspace-restore-column' preserves the cursor's column position
  ;; even after stripping spaces. This is useful in scenarios where you add
  ;; extra spaces and then save the file. Although the spaces are removed in the
  ;; saved file, the cursor remains in the same position, ensuring a consistent
  ;; editing experience without affecting cursor placement.
  (stripspace-restore-column t))


;;; swiper
(use-package swiper
  :straight t)


(message "Finished S package configurations.")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7413 to 7435.
(message "Start T package configurations.")


;; Direct loading of clean version
(let ((file-path (expand-file-name "~/e30fewpackages/time-tracker-clean.el")))
  (when (file-exists-p file-path)
    (load-file file-path)
    (message "Loaded time-tracker-clean.el directly")
    (global-set-key (kbd "C-c T") 'time-tracker-add-entry)))
;; <<< End of block ported from source lines 7413 to 7435.



(message "Started T package configurations.")
;;;; Titlecasing
(use-package titlecase
  :straight t
  :bind
  (("C-c w s t" . titlecase-dwim)
   ("C-c w s c" . ews-org-headings-titlecase)))

;;;; Abbreviations
(add-hook 'text-mode-hook 'abbrev-mode)


(message "Started custom transient menu configurations.")

(require 'transient)

;; [private 2026-11-29] The quiz-manager transient menu moved to private-post-init.el.


;; [private 2026-11-29] projects-transient moved to private-post-init.el.

                                        ; ;;; transient-reading-list
                                        ; ;; Note that the readling-list.org file is edited to customized the resulting menu.
                                        ; (add-to-list 'load-path "~/6112MooersLabGitHubLabRepos/transient-readling-list-el/")
                                        ; (require 'transient-reading-list)
                                        ; (global-set-key (kbd "C-c r" ) 'transient-reading-list)


(message "Finished custom transient menu configurations.")

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7572 to 7595.
;;;; treemacs-protjectile
(use-package treemacs-projectile
  :after (treemacs projectile)
  :straight t)
;;;; treemacs-icons-dired
(use-package treemacs-icons-dired
  :hook (dired-mode . treemacs-icons-dired-enable-once)
  :straight t)

;;;; treemacs-perspective
                                        ;%  treemacs-perspective if you use perspective.el vs. persp-mode
(use-package treemacs-persp
  :after (treemacs persp-mode) ;;or perspective vs. persp-mode
  :straight t
  :config (treemacs-set-scope-type 'Perspectives))

;;;; treemacs start on boot
(when (member "start-treemacs" command-line-args) (treemacs-start-on-boot))






(setq treesit-extra-load-path `(,(expand-file-name "~/e30fewpackages/tree-sitter/")))
;; <<< End of block ported from source lines 7572 to 7595.




(use-package tree-sitter
  :straight t
  :config
  (global-tree-sitter-mode)
  :hook
  (tree-sitter-after-on . tree-sitter-hl-mode))

(use-package tree-sitter-langs
  :straight t
  :after tree-sitter)

;; Enable for specific languages
;; (add-hook 'python-mode-hook #'tree-sitter-mode)
(add-hook 'latex-mode-hook #'tree-sitter-mode)
(add-hook 'org-mode-hook #'tree-sitter-mode)

(add-to-list 'major-mode-remap-alist '(python-mode . python-ts-mode))

(add-hook 'python-ts-mode-hook 'eglot-ensure
          (lambda ()
            (run-hooks 'python-mode-hook)))

(customize-set-variable 'treesit-font-lock-level 3)


;; [warnings 2026-11-29] Disabled. treesit-fold is already installed and
;; configured near the top of this file. This second form gave straight a
;; different recipe for the same package, which produced a warning.
;; (use-package treesit-fold
;;   :straight (treesit-fold :type git :host github :repo "emacs-tree-sitter/treesit-fold"))


(message "Finished T package configurations.")



;;; U
(message "Start U package configurations.")

(straight-use-package 'use-package)

(use-package unmount
  :straight (unmount :type git
                     :host github
                     :repo "MooersLab/unmount-el"
                     :files ("unmount.el"))
  :commands (unmount-list-drives unmount-eject unmount-unmount
             unmount-eject-all unmount-unmount-all)
  :bind (("C-c u l" . unmount-list-drives)
         ("C-c u e" . unmount-eject)
         ("C-c u E" . unmount-eject-all)
         ("C-c u u" . unmount-unmount)
         ("C-c u U" . unmount-unmount-all))
  :custom
  (unmount-confirm t)
  (unmount-include-disk-images t)
  (unmount-force nil))


;;;; undo-tree
(use-package undo-tree
  :straight t
  :init
  (setq undo-tree-auto-save-history nil))   ; stops the "File to load from:" prompt + the .~undo-tree~ litter
      
      
(message "End U package configurations.")


;;; V
(message "Start V package configurations.")

;;;; vdiff
(use-package vdiff
  :straight t
  :defer t
  :config
  (with-demoted-errors "vdiff error: %S"
    (define-key vdiff-mode-map (kbd "C-c v") vdiff-mode-prefix-map)))

;; >>> Ported from ~/e30fewpackages/init.el, source lines 7733 to 7779.
;; Toggle between form modes
(defun kb/vertico-multiform-flat-toggle ()
  "Toggle between flat and reverse."
  (interactive)
  (vertico-multiform--display-toggle 'vertico-flat-mode)
  (if vertico-flat-mode
      (vertico-multiform--temporary-mode 'vertico-reverse-mode -1)
    (vertico-multiform--temporary-mode 'vertico-reverse-mode 1)))

(defun kb/vertico-quick-embark (&optional arg)
  "Embark on candidate using quick keys."
  (interactive)
  (when (vertico-quick-jump)
    (embark-act arg)))


;; Prefix the current candidate with "» ". From
;; https://github.com/minad/vertico/wiki#prefix-current-candidate-with-arrow
(advice-add #'vertico--format-candidate :around
            (lambda (orig cand prefix suffix index _start)
              (setq cand (funcall orig cand prefix suffix index _start))
              (concat
               (if (= vertico--index index)
                   (propertize "» " 'face 'vertico-current)
                 "  ")
               cand)))


;; for vterm terminal backend:
;; (use-package vterm :straight t)


(use-package vulpea
  :straight t)
(setq vulpea-db-sync-directories '("~/org/" "~/org-roam"))
(vulpea-db-autosync-mode +1)

(use-package vui
  :straight t)

(use-package vulpea-ui
  :straight t)
;; (add-hook 'org-mode-hook #'vulpea-ui-sidebar-open)

(message "Finished V package configurations.")


(message "Start W package configurations")
;; <<< End of block ported from source lines 7733 to 7779.






;;;  W
(message "Begin W packages configurations")

;; wc-mode
(straight-use-package
 '(wc-mode :type git :host github :repo "bnbeckwith/wc-mode"))
(global-set-key "\C-cwc" 'wc-mode)
(wc-mode 1)

(defun my/whisper-expand-contractions ()
"Expand contractions in the whisper.el transcription buffer.
Runs from `whisper-after-transcription-hook', where the current
buffer holds only the freshly transcribed text."
(when (fboundp 'expand-contractions-dwim)
(save-excursion
(deactivate-mark) ; no region, so dwim acts on the whole buffer
(goto-char (point-min))
(call-interactively #'expand-contractions-dwim))))

(with-eval-after-load 'whisper
(add-hook 'whisper-after-transcription-hook
#'my/whisper-expand-contractions))


(use-package text-replacements
  :straight (text-replacements :type git :host github
                               :repo "MooersLab/text-replacements-el"
                               :files (:defaults "text-replacements.csv"))
  :bind-keymap ("C-c t" . text-replacements-command-map))
;; [private 2026-11-29] The setting of text-replacements-csv-file moved to private-post-init.el.

(defun my/whisper-text-replacements ()
  "Apply the text replacements table to the whisper.el transcription buffer.
Runs from `whisper-after-transcription-hook', where the current
buffer holds only the freshly transcribed text."
  (when (fboundp 'text-replacements-dwim)
    (save-excursion
      (deactivate-mark)                 ; no region, so dwim acts on the whole buffer
      (goto-char (point-min))
      (call-interactively #'text-replacements-dwim))))

; (with-eval-after-load 'whisper
;   (add-hook 'whisper-after-transcription-hook
;             #'my/whisper-text-replacements))



;; Installed with straight.el from natrys/whisper.el.  The earlier :vc form
;; installed it with package.el into var/elpa, while straight.el installed an
;; unrelated package that is also named whisper (emacsattic/whisper).
(use-package whisper
  :straight (whisper :type git :host github
                     :repo "natrys/whisper.el" :branch "master")
  :config
  (setq whisper-model "medium.en"
        whisper-language "en"
        whisper-translate nil
        whisper-use-threads (/ (num-processors) 4)
        whisper-install-directory (expand-file-name "~/minimal-emacs.d/var/.cache/")
        whisper--ffmpeg-input-device ":0")
  ;; Keybindings
  (global-set-key (kbd "C-c w r") #'whisper-run)
  (global-set-key (kbd "C-c w f") #'whisper-file)
  :hook (whisper-after-transcription . my/whisper-expand-contractions)
  :hook (whisper-after-transcription . my/whisper-text-replacements)
  )
  
  
;; These packages were installed only by package.el in var/elpa.  They are
;; declared here so that straight.el installs them.  Nothing else in this file
;; configures them, so they load on demand.  auto-complete-auctex brings in
;; auto-complete, which brings in popup.
(use-package popup :defer t)
(use-package auto-complete :defer t)
(use-package auto-complete-auctex :defer t)


(defun my/whisper-no-context (cmd)
  "Add --max-context 0 to the whisper.cpp command CMD."
  (cons (car cmd) (append '("--max-context" "0") (cdr cmd))))

(advice-add 'whisper-command :filter-return #'my/whisper-no-context)




;; Load whisper-dvr
(use-package whisper-dvr
  :straight (whisper-dvr :type git :host github
                         :repo "MooersLab/whisper-dvr"
                         :files ("whisper-dvr.el" "whisper-dvr-replacements.el" "whisper-dvr.info"))
  :demand t)
(setq whisper-dvr-directory "/Volumes/USBDISK/A")
;; (setq whisper-dvr-directory "/Volumes/IC RECORDER/REC_FILE/FOLDER01")
(setq whisper-dvr-auto-delete-audio 'after-processing)
(setq whisper-dvr-auto-delete-method 'trash)  ;; 'delete is the alternative
(global-set-key (kbd "C-c w d") #'whisper-dvr)
(global-set-key (kbd "C-c w e") #'whisper-dvr-eject)

(setq whisper-dvr-llm-postprocess t
      whisper-dvr-llm-keep-prose nil
      whisper-dvr-replacements-enabled nil
      whisper-dvr-llm-backend 'claude-code)
;; Emacs launched from the macOS Dock may not see your shell PATH.
(setq whisper-dvr-llm-claude-program (expand-file-name "~/.local/bin/claude"))
(setq whisper-dvr-llm-region-skill-name "transcript-parser"
      whisper-dvr-llm-region-verify nil)

(message "Finished whisper package configurations.")



;; Improve keyboard shortcut discoverability
(message "Started which-key package configurations.")
(use-package which-key
  :straight t
  :config
  (which-key-mode +1)
  :custom
  (which-key-max-description-length 40)
  (which-key-lighter nil)
  (which-key-sort-order 'which-key-description-order))

(when (display-graphic-p)
  (context-menu-mode))
(message "Finished which-key package configurations.")


(message "Started window package configurations.")
;; Window management
;; Split windows sensibly

(setq split-width-threshold 120
      split-height-threshold nil)

;; Keep window sizes balanced

(use-package balanced-windows
  :config
  (balanced-windows-mode))


;;;; Writegood-Mode for weasel words, passive writing and repeated word detection
(use-package writegood-mode
  :straight t
  :bind
  (("C-c w s r" . writegood-reading-ease)
   ("C-c w s l" . writegood-grade-level))
  :hook
  (text-mode . writegood-mode))


;; The straight recipe for writing-schedule is in the use-package form earlier in this file.
(require 'writing-schedule)


(use-package writing-habit
  :straight (writing-habit :type git :host github
                           :repo "MooersLab/writing-habit-el"
                           :files (:defaults "schema.sql" "coach_prompts.json"))
  :demand t)


(message "Ended window package configurations.")
(message "Finished W package configurations.")

;;; X
(message "Start X package configurations.")


;;; xah-wolfram-mode
;; source https://github.com/xahlee/xah-wolfram-mode.git
(use-package xah-wolfram-mode
  :straight (xah-wolfram-mode :type git :host github
                              :repo "xahlee/xah-wolfram-mode")
  :demand t)

;;;; Xenops
(use-package xenops
  :straight (xenops :type git :host github :repo "dandavison/xenops"))
                                        ; (add-hook 'latex-mode-hook #'xenops-mode)
                                        ; (add-hook 'LaTeX-mode-hook #'xenops-mode)
(message "Finished X package configurations.")


;;; Y
(message "Start package configurations Y")

(use-package yasnippet
  :straight t
  :config
  ;; Set your personal snippets directory
  (setq yas-snippet-dirs '("~/e30fewpackages/snippets"))
  ;; Activate YASnippet globally
  (yas-global-mode 1)
  )


(use-package yasnippet-capf
  :straight t
  :after (yasnippet cape)
  :config
  (add-to-list 'completion-at-point-functions #'yasnippet-capf))


(defun my/tab-dwim ()
  (interactive)
  (cond ((yas-expand))
        ((and (derived-mode-p 'org-mode) (org-cycle)))
        (t (indent-for-tab-command))))

(define-key yas-minor-mode-map (kbd "TAB") #'my/tab-dwim)
(define-key yas-minor-mode-map (kbd "<tab>") #'my/tab-dwim)

(message "Finished Y package configurations.")

(global-set-key "." 'self-insert-command)


;;; Z
(message "Start Z package configurations")

; (require 'zetteldesk)
; (zetteldesk-mode 1)
; (setq zetteldesk-kb-hydra-prefix (kbd "C-c z"))
; (require 'zetteldesk-kb-complete)
; (require 'zetteldesk-ref)
; (require 'zetteldesk-info)
; (require 'zetteldesk-remark)

(use-package zetteldesk
:straight (zetteldesk
:type git :host github
:repo "Vidianos-Giannitsis/zetteldesk.el"
:files ("zetteldesk.el"))
:after org-roam
:config
(zetteldesk-mode 1))

(use-package zetteldesk-kb
:straight (zetteldesk-kb
:type git :host github
:repo "Vidianos-Giannitsis/zetteldesk.el"
:files ("zetteldesk-kb.el"))
:after zetteldesk
:init
(setq zetteldesk-kb-hydra-prefix (kbd "C-c z")))

(message "Finished Z package configurations")

(put 'narrow-to-region 'disabled nil)
(put 'upcase-region 'disabled nil)
;; End the file with a message
(message "Emacs init.el configuration loaded successfully.")
(put 'LaTeX-narrow-to-environment 'disabled nil)
(put 'downcase-region 'disabled nil)
