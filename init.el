;;; init.el --- My Emacs init                        -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Ian Kollipara

;; Author: Ian Kollipara <ian@fedora>
;; Keywords: 

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; 

;;; Code:

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)

(defvar ik/work-laptop-p
  (eq system-type 'windows-nt)
  "Whether I am on my work laptop.")

(use-package no-littering
  :straight t
  :custom
  (version-control t)
  (kept-old-versions 6)
  (kept-new-versions 2)
  (delete-old-versions t)
  (backup-by-copying t)
  :config
  (setq backup-directory-alist `((".*" . ,(no-littering-expand-var-file-name "backup/")))
        auto-save-file-name-transforms `((".*" ,(no-littering-expand-var-file-name "auto-save/") t))
	lock-file-name-transforms `(("\\`/.*/\\([^/]+\\)\\'" "/var/tmp/\\1" t))))


(use-package emacs
  :straight nil
  :bind (("C-x k" . kill-current-buffer)
	 ("M-o" . other-window))
  :hook
  (prog-mode . hl-line-mode)
  (prog-mode . display-line-numbers-mode)
  (after-init . recentf-mode)
  (after-init . delete-selection-mode)
  (emacs-lisp-mode . electric-pair-local-mode)
  :custom
  (custom-file (concat user-emacs-directory "custom.el"))
  (use-package-enable-imenu-support t)
  (xref-search-program 'ripgrep)
  :init
  (defalias 'yes-or-no-p 'y-or-n-p)
  (when (file-exists-p custom-file)
    (load custom-file)))

(use-package nano
  :straight '(nano :type git :host github :repo "rougier/nano-emacs")
  :no-require
  :custom
  (nano-font-family-monospaced "Cascadia Code")
  (nano-font-family-proportional "Space Mono")
  :config
  (require 'nano-base-colors)
  (require 'nano-faces)
  (require 'nano-theme)
  (require 'nano-theme-light)
  (require 'nano-theme-dark)
  (require 'nano-modeline)
  (require 'nano-layout)
  (require 'nano-colors)
  (nano-theme-set-light)
  (nano-refresh-theme))

(use-package exec-path-from-shell
  :straight t
  :unless ik/work-laptop-p
  :init
  (exec-path-from-shell-initialize))

(use-package avy
  :straight t
  :bind (("C-'" . avy-goto-char)
	 ("M-'" . avy-goto-line)))

(use-package ctrlf
  :straight t
  :init
  (ctrlf-mode 1))

(use-package helm
  :straight t
  :hook
  (after-init . helm-mode)
  (helm-mode . helm-adaptive-mode)
  (helm-mode . helm-autoresize-mode)
  (helm-mode . nano-theme)
  :bind (("M-x" . helm-M-x)
	 ("C-x b" . helm-mini)
	 ("C-x C-f" . helm-find-files)
	 ("M-s o" . helm-occur)))

(use-package helm-descbinds
  :straight t
  :after helm
  :hook helm-mode)

(use-package helm-ls-git
  :straight t
  :after helm
  :bind (("C-x C-d" . helm-browse-project)))

(provide 'init)
;;; init.el ends here
