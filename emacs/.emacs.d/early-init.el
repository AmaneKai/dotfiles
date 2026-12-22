;;; early-init.el --- runs before packages and the first frame -*- lexical-binding: t; -*-

(defconst rc/gc-threshold (* 64 1024 1024)
  "Bytes allocated between garbage collections.
The default, 800 KB, pauses Emacs often.  Much higher makes each pause noticeable.")

;; No collection while starting: it was a third of the startup time.
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold rc/gc-threshold)))

;; Paint the first frame in gruber-darker's colours so there is no white flash while
;; init.el loads.  Change these with the theme.
(dolist (parameter '((background-color . "#181818")
                     (foreground-color . "#e4e4ef")
                     (tool-bar-lines . 0)
                     (menu-bar-lines . 0)
                     (vertical-scroll-bars . nil)))
  (push parameter default-frame-alist))

;; init.el initializes packages itself, once custom-file and load-path are set.
(setq package-enable-at-startup nil
      frame-inhibit-implied-resize t)
