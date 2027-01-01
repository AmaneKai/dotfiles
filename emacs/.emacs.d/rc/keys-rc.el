;;; keys-rc.el --- Neovim-style keys and terminal clipboard -*- lexical-binding: t; -*-

;; C-c stands in for the Neovim <leader> (Space).  Only C-c <letter> keys are
;; added, so no standard Emacs key changes.

;;; Terminal clipboard, like `clipboard=unnamedplus'
(defvar rc/last-clipboard nil)

(defun rc/wayland-p ()
  (and (getenv "WAYLAND_DISPLAY") (executable-find "wl-copy") t))

(defun rc/terminal-copy (text)
  (setq rc/last-clipboard text)
  (let ((command (if (rc/wayland-p) '("wl-copy") '("xclip" "-selection" "clipboard")))
        (coding-system-for-write 'utf-8))
    (when (executable-find (car command))
      (with-temp-buffer
        (insert text)
        ;; 0: do not wait, because both tools stay running to serve the clipboard.
        (apply #'call-process-region (point-min) (point-max) (car command) nil 0 nil
               (cdr command))))))

(defun rc/terminal-paste ()
  (let* ((command (if (rc/wayland-p)
                      '("wl-paste" "--no-newline")
                    '("xclip" "-selection" "clipboard" "-o")))
         (coding-system-for-read 'utf-8)
         (text (when (executable-find (car command))
                 (with-output-to-string
                   ;; Error text is dropped so it is never pasted into a file.
                   (apply #'call-process (car command) nil (list standard-output nil) nil
                          (cdr command))))))
    ;; nil means "nothing new", so C-y uses the normal kill ring
    (unless (or (member text '(nil "")) (equal text rc/last-clipboard))
      (setq rc/last-clipboard text))))

;; Checked on every call: the daemon serves windows and terminals at the same time.
(defun rc/clipboard-copy (text)
  (if (display-graphic-p) (gui-select-text text) (rc/terminal-copy text)))

(defun rc/clipboard-paste ()
  (if (display-graphic-p) (gui-selection-value) (rc/terminal-paste)))

(setq interprogram-cut-function #'rc/clipboard-copy
      interprogram-paste-function #'rc/clipboard-paste)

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

;;; Free Tab in C files, like Neovim's insert mode
(defun rc/tab ()
  "Insert spaces up to the next tab stop, or shift the selected lines right."
  (interactive)
  (if (not (use-region-p))
      (tab-to-tab-stop)
    (rc/shift-lines tab-width)))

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

(defun rc/keep-manual-indentation ()
  ;; RET must not re-indent the line being left, or it undoes what Tab did.
  (setq-local electric-indent-inhibit t)
  ;; That setting also stops a typed closing brace from moving, hence the hook.
  (add-hook 'post-self-insert-hook #'rc/align-closing-brace nil t))

(defun rc/align-closing-brace ()
  (when (and (eq last-command-event ?})
             (looking-back "^[ \t]*}" (line-beginning-position)))
    (indent-according-to-mode)))

(with-eval-after-load 'simpc-mode
  (define-key simpc-mode-map (kbd "TAB") #'rc/tab)
  (define-key simpc-mode-map (kbd "<backtab>") #'rc/shift-tab)
  (add-hook 'simpc-mode-hook #'rc/keep-manual-indentation))
