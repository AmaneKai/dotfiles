;;; keys-rc.el --- Neovim-style keys and macOS clipboard -*- lexical-binding: t; -*-

;; C-c stands in for the Neovim <leader> (Space).  Only C-c <letter> keys are
;; added, so no standard Emacs key changes.

;;; macOS clipboard, like `clipboard=unnamedplus'
(defvar rc/last-clipboard nil)

(defun rc/pbcopy (text)
  (setq rc/last-clipboard text)
  (let ((coding-system-for-write 'utf-8))
    (with-temp-buffer
      (insert text)
      (call-process-region (point-min) (point-max) "pbcopy" nil 0))))

(defun rc/pbpaste ()
  (let* ((coding-system-for-read 'utf-8)
         (text (with-output-to-string
                 (call-process "pbpaste" nil standard-output))))
    ;; nil means "nothing new", so C-y uses the normal kill ring
    (unless (or (string-empty-p text) (equal text rc/last-clipboard))
      (setq rc/last-clipboard text))))

(when (and (eq system-type 'darwin) (not (display-graphic-p)))
  (setq interprogram-cut-function #'rc/pbcopy
        interprogram-paste-function #'rc/pbpaste))

;;; Keys
(defun rc/grep-word ()
  "Search the project for the word under the cursor."
  (interactive)
  (let ((word (thing-at-point 'symbol t)))
    (if word
        (project-find-regexp (regexp-quote word))
      (user-error "No word under the cursor"))))

(defun rc/replace-word ()
  "Replace the word under the cursor in the whole file, asking each time."
  (interactive)
  (let ((word (thing-at-point 'symbol t)))
    (unless word (user-error "No word under the cursor"))
    (let ((new (read-string (format "Replace %s with: " word) word)))
      (save-excursion
        (goto-char (point-min))
        (query-replace-regexp (concat "\\_<" (regexp-quote word) "\\_>")
                              new)))))

(global-set-key (kbd "C-c p f") 'project-find-file)   ; <leader>pf
(global-set-key (kbd "C-c p s") 'project-find-regexp) ; <leader>ps
(global-set-key (kbd "C-c p w") 'rc/grep-word)        ; <leader>pws
(global-set-key (kbd "C-c p b") 'ido-switch-buffer)   ; <leader>pb
(global-set-key (kbd "C-c p v") 'dired-jump)          ; <leader>pv
(global-set-key (kbd "C-c t")   'rc/toggle-terminal)  ; terminal split
(global-set-key (kbd "C-c g s") 'magit-status)        ; <leader>gs
(global-set-key (kbd "C-c s")   'rc/replace-word)     ; <leader>s
(global-set-key (kbd "C-c d")   'rc/duplicate-line)   ; terminal-safe C-,

;;; Tab
;; Tab always adds space, like in other editors.  C-M-\ lines up the selected code instead.
(defun rc/tab ()
  "Insert spaces up to the next tab stop, or shift the selected lines right."
  (interactive)
  (if (use-region-p)
      (rc/shift-lines tab-width)
    (tab-to-tab-stop)))

(defun rc/shift-tab ()
  "Shift the current line or the selected lines left."
  (interactive)
  (rc/shift-lines (- tab-width)))

(defun rc/shift-lines (columns)
  (let ((start (if (use-region-p) (region-beginning) (point)))
        (end (if (use-region-p) (region-end) (line-end-position))))
    (indent-rigidly (save-excursion (goto-char start) (line-beginning-position)) end columns)
    ;; Keeps the selection, so the key can be pressed again.
    (setq deactivate-mark nil)))

(global-set-key (kbd "TAB") #'rc/tab)
(global-set-key (kbd "<backtab>") #'rc/shift-tab)

(defun rc/align-closing-brace ()
  (when (and (eq last-command-event ?})
             (looking-back "^[ \t]*}" (line-beginning-position)))
    (indent-according-to-mode)))

(defun rc/keep-manual-indentation ()
  ;; RET must not re-indent the line being left, or it undoes what Tab did.
  (setq-local electric-indent-inhibit t)
  ;; That setting also stops a typed closing brace from moving, hence the hook.
  (add-hook 'post-self-insert-hook #'rc/align-closing-brace nil t))

(add-hook 'simpc-mode-hook #'rc/keep-manual-indentation)
