;;; macos-rc.el --- GUI Emacs fixes for macOS -*- lexical-binding: t; -*-

(defconst rc/macos-path-cache (locate-user-emacs-file "shell-path"))

(defun rc/macos-apply-cached-path ()
  "Set PATH from the cache.  Return nil if there is no usable cache."
  (when (file-readable-p rc/macos-path-cache)
    (let ((path (with-temp-buffer
                  (insert-file-contents rc/macos-path-cache)
                  (buffer-string))))
      (unless (string-empty-p path)
        (setenv "PATH" path)
        (setq exec-path (append (parse-colon-path path) (list exec-directory)))))))

(defun rc/macos-path-command ()
  ;; Written to a file: background jobs started by .zshrc would hold a pipe open.
  (let ((file (shell-quote-argument (expand-file-name rc/macos-path-cache))))
    (list "/bin/zsh" "-lic" (format "print -rn -- $PATH > %s" file))))

(defun rc/macos-refresh-path ()
  "Update the PATH cache from the shell without blocking Emacs."
  (make-process :name "shell-path"
                :command (rc/macos-path-command)
                :connection-type 'pipe
                :noquery t
                :sentinel (lambda (process _event)
                            (unless (process-live-p process)
                              (rc/macos-apply-cached-path)))))

(defun rc/macos-import-shell-path ()
  "Use the shell's PATH, since apps opened from the Dock do not inherit it.
Only the very first launch waits for zsh; later ones read the cache."
  (unless (rc/macos-apply-cached-path)
    (let ((command (rc/macos-path-command)))
      (apply #'call-process (car command) nil nil nil (cdr command)))
    (rc/macos-apply-cached-path))
  (run-with-idle-timer 2 nil #'rc/macos-refresh-path))

;; Left Option is Meta, in the same role as Alt on Linux.  rifo takes only M-RET first.  Command
;; is Meta too, for that one.  Right Option is Super (s-c, s-v, s-s).
(when (and (eq system-type 'darwin) (eq window-system 'ns))
  (setq ns-command-modifier 'meta
        ns-option-modifier 'meta
        ns-right-option-modifier 'super)
  (rc/macos-import-shell-path))
