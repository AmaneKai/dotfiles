;;; org-mode-rc.el --- Org settings -*- lexical-binding: t; -*-

(global-set-key (kbd "C-x a") 'org-agenda)
(global-set-key (kbd "C-c C-x j") #'org-clock-jump-to-current-clock)

(setq org-agenda-files (list "~/Documents/Agenda/"))

(setq org-export-backends '(md))

(defun rc/org-increment-move-counter ()
  "Add one to the MOVE_COUNTER property of the heading at point."
  (interactive)
  (let* ((name "MOVE_COUNTER")
         (count (string-to-number (or (org-entry-get (point) name) "0"))))
    (org-entry-put (point) name (number-to-string (1+ count)))))

(defun rc/org-get-heading-name ()
  (nth 4 (org-heading-components)))

(defun rc/org-kill-heading-name-save ()
  (interactive)
  (let ((heading-name (rc/org-get-heading-name)))
    (unless heading-name (user-error "Not on a heading"))
    (kill-new heading-name)
    (message "Kill \"%s\"" heading-name)))

(global-set-key (kbd "C-x p w") 'rc/org-kill-heading-name-save)

(setq org-agenda-custom-commands
      '(("u" "Unscheduled" tags "+personal-SCHEDULED={.+}-DEADLINE={.+}/!+TODO"
         ((org-agenda-sorting-strategy '(priority-down))))
        ("p" "Personal" ((agenda "" ((org-agenda-tag-filter-preset (list "+personal"))))))
        ("w" "Work" ((agenda "" ((org-agenda-tag-filter-preset (list "+work"))))))
        ))

;;; org-cliplink

(rc/require 'org-cliplink)

(global-set-key (kbd "C-x p i") 'org-cliplink)

(defun rc/cliplink-task ()
  (interactive)
  (org-cliplink-retrieve-title
   (substring-no-properties (current-kill 0))
   (lambda (url title)
      (insert (if title
                  (concat "* TODO " title
                          "\n  [[" url "][" title "]]")
                (concat "* TODO " url
                        "\n  [[" url "]]"))))))
(global-set-key (kbd "C-x p t") 'rc/cliplink-task)

;;; org-capture

(setq org-capture-templates
      '(("p" "Capture task" entry (file "~/Documents/Agenda/Tasks.org")
         "* TODO %?\n  SCHEDULED: %t\n")
        ("K" "Cliplink capture task" entry (file "~/Documents/Agenda/Tasks.org")
         "* TODO %(org-cliplink-capture) \n  SCHEDULED: %t\n" :empty-lines 1)))
(global-set-key (kbd "C-c c") 'org-capture)

;;; org-roam: linked notes

(rc/require 'org-roam 'org-roam-ui)

(setq org-roam-directory (expand-file-name "~/Documents/Notes/"))

;; Runs when a note command is first used, so it does not slow down startup.
(with-eval-after-load 'org-roam
  (make-directory org-roam-directory t)
  (org-roam-db-autosync-mode 1))

;; Ido uses Space to complete, which would drop the spaces from a new note's title.
(defun rc/allow-spaces-in-note-titles ()
  (when (memq this-command '(org-roam-node-find org-roam-node-insert))
    (define-key ido-completion-map (kbd "SPC") #'self-insert-command)))
(add-hook 'ido-setup-hook #'rc/allow-spaces-in-note-titles)

(global-set-key (kbd "C-c n n") 'org-roam-node-find)     ; open a note, or make it
(global-set-key (kbd "C-c n i") 'org-roam-node-insert)   ; link to a note
(global-set-key (kbd "C-c n b") 'org-roam-buffer-toggle) ; what links here
(global-set-key (kbd "C-c n g") 'org-roam-ui-open)       ; graph in the browser
