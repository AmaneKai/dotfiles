;;; custom.el -*- lexical-binding: t; -*-
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(org-agenda-dim-blocked-tasks nil)
 '(org-agenda-exporter-settings '((org-agenda-tag-filter-preset (list "+personal"))))
 '(org-cliplink-transport-implementation 'url-el)
 '(org-enforce-todo-dependencies nil)
 '(org-modules '(org-habit))
 '(org-refile-use-outline-path 'file)
 '(package-selected-packages
   '(cmake-mode company csharp-mode dockerfile-mode go-mode
                gruber-darker-theme helm helm-org ido-completing-read+
                kotlin-mode lua-mode magit markdown-mode move-text
                multiple-cursors nginx-mode org-cliplink org-roam
                org-roam-ui paredit rfc-mode rust-mode smex
                svelte-mode swift-mode tide toml-mode typescript-mode
                typst-ts-mode vterm whole-line-or-region yaml-mode
                yasnippet))
 '(warning-minimum-level :error)
 '(whitespace-style
   '(face tabs spaces trailing space-before-tab newline indentation empty
          space-after-tab space-mark tab-mark)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
