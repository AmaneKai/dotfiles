;;; terminal-rc.el --- a terminal inside Emacs -*- lexical-binding: t; -*-

(require 'project)

;; Without cmake the build fails, so skip it and let the rest of the config load.
(when (or (package-installed-p 'vterm) (executable-find "cmake"))
  (rc/require 'vterm))

;; Build the module without asking: a daemon has nowhere to show the question.
(setq vterm-always-compile-module t
      vterm-max-scrollback 50000)

(defun rc/set-up-terminal-buffer ()
  (display-line-numbers-mode -1))
(add-hook 'vterm-mode-hook #'rc/set-up-terminal-buffer)

(defun rc/project-root ()
  "Root of the current project, or the current folder outside a project."
  (let ((project (project-current)))
    (expand-file-name (if project (project-root project) default-directory))))

(defun rc/toggle-terminal ()
  "Show this project's terminal below, or hide it when the cursor is in it."
  (interactive)
  (unless (fboundp 'vterm)
    (user-error "vterm is not installed: install cmake, then restart Emacs"))
  (if (derived-mode-p 'vterm-mode)
      (quit-window)
    (let* ((default-directory (rc/project-root))
           (name (format "*terminal: %s*" (abbreviate-file-name default-directory)))
           (display-buffer-overriding-action
            '((display-buffer-reuse-window display-buffer-at-bottom)
              (window-height . 0.4))))
      (if (get-buffer name)
          (pop-to-buffer name)
        (vterm-other-window name)))))

(defun rc/close-finished-terminal (buffer _event)
  "Close the split of a terminal whose shell has exited."
  (when-let* ((window (and buffer (get-buffer-window buffer))))
    (unless (one-window-p t) (delete-window window))))
(add-hook 'vterm-exit-functions #'rc/close-finished-terminal)
