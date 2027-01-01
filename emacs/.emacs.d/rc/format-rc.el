;;; format-rc.el --- format code on save -*- lexical-binding: t; -*-

(defvar rc/format-on-save t
  "Whether saving a file formats it.")

(defconst rc/format-diff-seconds 1
  "How long Emacs may spend keeping the cursor in place after formatting.")

(defconst rc/default-rust-edition "2021")

;; Used when a project has no .clang-format of its own.  A function's { goes on its own line.
;; ColumnLimit 0 keeps the line breaks as they were typed.
(defconst rc/clang-format-style
  (concat "{BasedOnStyle: LLVM, IndentWidth: 4, ColumnLimit: 0, SortIncludes: Never, "
          "BreakBeforeBraces: Custom, BraceWrapping: {AfterFunction: true}, "
          "DerivePointerAlignment: true, PointerAlignment: Right, "
          "AllowShortFunctionsOnASingleLine: None, "
          "AllowShortIfStatementsOnASingleLine: WithoutElse, "
          "AllowShortLoopsOnASingleLine: true, AllowShortCaseLabelsOnASingleLine: true, "
          "AlignTrailingComments: {Kind: Leave}, AlignEscapedNewlines: DontAlign}"))

(defun rc/clang-format-program ()
  "Find clang-format; Apple's copy is not on PATH."
  (or (executable-find "clang-format")
      (executable-find "/Library/Developer/CommandLineTools/usr/bin/clang-format")))

(defun rc/clang-format-command ()
  (list (rc/clang-format-program)
        (concat "--assume-filename=" buffer-file-name)
        (concat "--style=" (if (locate-dominating-file buffer-file-name ".clang-format")
                               "file"
                             rc/clang-format-style))))

(defun rc/rust-edition ()
  "Read the edition from Cargo.toml, as rustfmt alone does not."
  (let ((root (locate-dominating-file buffer-file-name "Cargo.toml")))
    (or (when root
          (with-temp-buffer
            (insert-file-contents (expand-file-name "Cargo.toml" root))
            (when (re-search-forward "^edition *= *\"\\([0-9]+\\)\"" nil t)
              (match-string 1))))
        rc/default-rust-edition)))

(defun rc/format-command ()
  "The formatter for this file as (PROGRAM ARG...), or nil if there is none."
  (pcase (downcase (or (file-name-extension buffer-file-name) ""))
    ((or "c" "h" "cc" "cpp" "hpp") (rc/clang-format-command))
    ("rs" (list (executable-find "rustfmt") "--edition" (rc/rust-edition)))
    ("go" (list (executable-find "gofmt")))
    ("py" (list (executable-find "ruff") "format" "--stdin-filename" buffer-file-name "-"))))

(defun rc/format-with (command)
  "Replace the buffer with COMMAND's output.  On an error, leave it as it is."
  (let ((source (current-buffer))
        (program (car command)))
    (with-temp-buffer
      (let* ((output (current-buffer))
             (status (with-current-buffer source
                       (apply #'call-process-region nil nil program nil
                              (list output nil) nil (cdr command)))))
        (if (and (eql status 0) (> (buffer-size output) 0))
            (with-current-buffer source
              (replace-region-contents (point-min) (point-max) output rc/format-diff-seconds))
          (message "Not formatted: %s found a problem in the code"
                   (file-name-nondirectory program)))))))

(defun rc/format-buffer ()
  "Format this file, if there is a formatter for it."
  (interactive)
  (when (and buffer-file-name (not (file-remote-p buffer-file-name)) (> (buffer-size) 0))
    (let ((command (rc/format-command)))
      (when (car command)
        (save-restriction
          (widen)
          (rc/format-with command))))))

(defun rc/format-before-save ()
  ;; A broken formatter must never stop a file from being saved.
  (when rc/format-on-save
    (with-demoted-errors "Not formatted: %S" (rc/format-buffer))))

(defun rc/toggle-format-on-save ()
  "Turn formatting on save on or off until Emacs closes."
  (interactive)
  (setq rc/format-on-save (not rc/format-on-save))
  (message "Format on save is %s" (if rc/format-on-save "on" "off")))

(add-hook 'before-save-hook #'rc/format-before-save)
