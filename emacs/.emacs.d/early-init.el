;;; early-init.el --- runs before packages and the first window -*- lexical-binding: t; -*-

(defconst rc/gc-threshold (* 64 1024 1024)
  "Bytes allocated between garbage collections.
The default, 800 KB, pauses Emacs often.  Much higher makes each pause noticeable.")

;; No collection while starting: it was a third of the startup time.
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold rc/gc-threshold)))

;; Set here so the first window opens without the bars, instead of being redrawn without them.
(dolist (parameter '((tool-bar-lines . 0)
                     (menu-bar-lines . 0)
                     (vertical-scroll-bars . nil)))
  (push parameter default-frame-alist))
(setq frame-inhibit-implied-resize t)

;; One combined autoload file instead of one per package.  package.el keeps it up to date.
(setq package-quickstart t)
