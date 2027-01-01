;;; init.el -*- lexical-binding: t; -*-
;; Adapted from https://github.com/rexim/dotfiles

(setq custom-file (locate-user-emacs-file "custom.el"))

(add-to-list 'load-path (locate-user-emacs-file "local"))

(load (locate-user-emacs-file "rc/rc.el"))
(load (locate-user-emacs-file "rc/misc-rc.el"))
(load (locate-user-emacs-file "rc/org-mode-rc.el"))
(load (locate-user-emacs-file "rc/macos-rc.el"))

;; Load saved Customize settings early so they apply to everything below.
(load custom-file t)

;;; Appearance
;; First installed font wins.  Only graphical frames can look fonts up.
;; Keep the font and size the same as Ghostty's, so Emacs looks alike in both.
(defconst rc/font-size 18 "Points.  rc/zoom-reset in misc-rc.el returns to this.")
(when (display-graphic-p)
  (let ((family (seq-find (lambda (name) (find-font (font-spec :family name)))
                          '("JetBrainsMono Nerd Font" "JetBrains Mono" "Iosevka" "Menlo"))))
    (when family
      (add-to-list 'default-frame-alist `(font . ,(format "%s-%d" family rc/font-size)))
      ;; Code and tables in Markdown use this face, which is Courier by default on macOS.
      (set-face-attribute 'fixed-pitch nil :family family))))

(setq inhibit-startup-screen t)

(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'menu-bar-mode) (menu-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(column-number-mode 1)
(show-paren-mode 1)

(rc/require-theme 'gruber-darker)
;; The theme's selection color is hard to see in a terminal.
(set-face-attribute 'region nil :background "#2f5f9f")

;;; With nothing selected, M-w and C-w act on the whole line
(rc/require 'whole-line-or-region)
(whole-line-or-region-global-mode 1)

;;; ido
(rc/require 'smex 'ido-completing-read+)

(require 'ido-completing-read+)

(ido-mode 1)
(ido-everywhere 1)
(ido-ubiquitous-mode 1)

(global-set-key (kbd "M-x") 'smex)
(global-set-key (kbd "C-c C-c M-x") 'execute-extended-command)

;;; c-mode
(setq-default c-basic-offset 4
              c-default-style '((java-mode . "java")
                                (awk-mode . "awk")
                                (other . "bsd")))

(add-hook 'c-mode-hook (lambda ()
                         (interactive)
                         (c-toggle-comment-style -1)))

;;; Paredit
(rc/require 'paredit)

(defun rc/turn-on-paredit ()
  (interactive)
  (paredit-mode 1))

(add-hook 'emacs-lisp-mode-hook 'rc/turn-on-paredit)

;;; Emacs lisp
(add-hook 'emacs-lisp-mode-hook
          (lambda ()
             (local-set-key (kbd "C-c C-j")
                            (quote eval-print-last-sexp))))
(add-to-list 'auto-mode-alist '("Cask" . emacs-lisp-mode))

;;; simpc-mode, from local/, for C and C++
(autoload 'simpc-mode "simpc-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.[hc]\\(pp\\)?\\'" . simpc-mode))

;;; tatr, from local/
(dolist (command '(tatr-create-from-title tatr-create-from-todo-at-point tatr-find-by-huid
                   tatr-grep-referers tatr-copy-huid-to-clipboard))
  (autoload command "tatr" nil t))

;;; Whitespace mode
(defun rc/set-up-whitespace-handling ()
  (interactive)
  (whitespace-mode 1)
  (add-hook 'before-save-hook 'delete-trailing-whitespace nil t))

(dolist (hook '(c++-mode-hook c-mode-hook simpc-mode-hook emacs-lisp-mode-hook
                java-mode-hook lua-mode-hook rust-mode-hook markdown-mode-hook
                python-mode-hook go-mode-hook yaml-mode-hook))
  (add-hook hook 'rc/set-up-whitespace-handling))

;;; display-line-numbers-mode
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

;;; magit
(rc/require 'magit)

(setq magit-auto-revert-mode nil)

(global-set-key (kbd "C-c m s") 'magit-status)
(global-set-key (kbd "C-c m l") 'magit-log)

;;; multiple cursors
(rc/require 'multiple-cursors)

(global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)
(global-set-key (kbd "C->")         'mc/mark-next-like-this)
(global-set-key (kbd "C-<")         'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<")     'mc/mark-all-like-this)
(global-set-key (kbd "C-\"")        'mc/skip-to-next-like-this)
(global-set-key (kbd "C-:")         'mc/skip-to-previous-like-this)

;;; dired
(with-eval-after-load 'dired
  (require 'dired-x)
  (setq dired-omit-files (concat dired-omit-files "\\|^\\..+$")))
(setq-default dired-dwim-target t)
(setq dired-listing-switches "-alh")
(setq dired-mouse-drag-files t)

;;; helm
(rc/require 'helm 'helm-org)

(setq helm-ff-transformer-show-only-basename nil)

(global-set-key (kbd "C-c h g g") 'helm-grep-do-git-grep)
(global-set-key (kbd "C-c h f") 'helm-find)
(global-set-key (kbd "C-c h a") 'helm-org-agenda-files-headings)
(global-set-key (kbd "C-c h r") 'helm-recentf)

;;; yasnippet
(rc/require 'yasnippet)

(require 'yasnippet)

(setq yas-triggers-in-field nil)
(setq yas-snippet-dirs (list (locate-user-emacs-file "snippets")))

(yas-global-mode 1)

;;; word-wrap
(defun rc/enable-word-wrap ()
  (interactive)
  (toggle-word-wrap 1))

(add-hook 'markdown-mode-hook 'rc/enable-word-wrap)

;;; nxml
(add-to-list 'auto-mode-alist '("\\.html\\'" . nxml-mode))
(add-to-list 'auto-mode-alist '("\\.xsd\\'" . nxml-mode))
(add-to-list 'auto-mode-alist '("\\.ant\\'" . nxml-mode))

;;; tramp
;;; http://stackoverflow.com/questions/13794433/how-to-disable-autosave-for-tramp-buffers-in-emacs
(setq tramp-auto-save-directory "/tmp")

;;; eldoc mode
(defun rc/turn-on-eldoc-mode ()
  (interactive)
  (eldoc-mode 1))

(add-hook 'emacs-lisp-mode-hook 'rc/turn-on-eldoc-mode)

;;; Company
(rc/require 'company)
(require 'company)

(global-company-mode)

;;; Typescript
(rc/require 'typescript-mode)
(add-to-list 'auto-mode-alist '("\\.mts\\'" . typescript-mode))

;;; Tide
(rc/require 'tide)

(defun rc/turn-on-tide-and-flycheck ()  ;Flycheck is a dependency of tide
  (interactive)
  (tide-setup)
  (flycheck-mode 1))

(add-hook 'typescript-mode-hook 'rc/turn-on-tide-and-flycheck)

;;; Svelte
(rc/require 'svelte-mode)

;;; Typst
(require 'treesit)

;; Not on MELPA, so it comes from its repository.  Both versions are fixed: update them
;; together, because the mode only colours what its grammar understands.
(defun rc/install-typst ()
  (unless (package-installed-p 'typst-ts-mode)
    ;; early-init.el's quickstart leaves package.el itself uninitialized.
    (unless package--initialized (package-initialize))
    (package-vc-install '(typst-ts-mode :url "https://codeberg.org/meow_king/typst-ts-mode.git")
                        "5fc2e73e0391903272509452d5c12e3104face99"))
  (unless (treesit-language-available-p 'typst)
    (let ((treesit-language-source-alist
           '((typst "https://github.com/uben0/tree-sitter-typst"
                    :commit "46cf4ded12ee974a70bf8457263b67ad7ee0379d"))))
      (treesit-install-language-grammar 'typst))
    ;; A failed build only warns, so check that it worked.
    (unless (treesit-language-available-p 'typst)
      (error "The grammar did not build"))))

;; Without a network or a C compiler, the rest of the config must still load.
(condition-case err
    (rc/install-typst)
  (error (message "Typst colours not installed: %s" (error-message-string err))))

;;; LaTeX mode
(add-hook 'tex-mode-hook
          (lambda ()
            (interactive)
            (add-to-list 'tex-verbatim-environments "code")))

(setq font-latex-fontify-sectioning 'color)

;;; Move Text
(rc/require 'move-text)
(global-set-key (kbd "M-p") 'move-text-up)
(global-set-key (kbd "M-n") 'move-text-down)

;;; Packages that don't require configuration
(rc/require
 'go-mode
 'rust-mode
 'kotlin-mode
 'csharp-mode
 'swift-mode
 'lua-mode
 'cmake-mode
 'dockerfile-mode
 'nginx-mode
 'markdown-mode
 'toml-mode
 'yaml-mode
 'rfc-mode)

(defun astyle-buffer (&optional justify)
  (interactive)
  (let ((saved-line-number (line-number-at-pos)))
    (shell-command-on-region
     (point-min)
     (point-max)
     "astyle --style=kr"
     nil
     t)
    (goto-char (point-min))
    (forward-line (1- saved-line-number))))

;; Without this guard, M-q would replace the buffer with a shell error.
(when (executable-find "astyle")
  (add-hook 'simpc-mode-hook
            (lambda ()
              (setq-local fill-paragraph-function 'astyle-buffer))))

(defun rc/compile-or-recompile ()
  "Run the last compile command again, or ask for one the first time."
  (interactive)
  (if (get-buffer "*compilation*")
      (recompile)
    (call-interactively #'compile)))

(global-set-key (kbd "<f5>") #'rc/compile-or-recompile)
(global-set-key (kbd "<f6>") #'compile)

(load (locate-user-emacs-file "rc/format-rc.el"))

(load (locate-user-emacs-file "rc/terminal-rc.el"))

;; Loaded last so these keys win.
(load (locate-user-emacs-file "rc/keys-rc.el"))

;; pascalik.pas(24,44) Error: Can't evaluate constant expression

(with-eval-after-load 'compile
  (add-to-list 'compilation-error-regexp-alist
               '("\\([a-zA-Z0-9\\.]+\\)(\\([0-9]+\\)\\(,\\([0-9]+\\)\\)?) \\(Warning:\\)?"
                 1 2 (4) (5))))
