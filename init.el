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

(defmacro opt-use-package (pkg cond &rest body)
  "Make a package optional."
  (declare (indent defun))
  `(progn
     (when (not ,cond)
       (use-package ,pkg ,@body)
       (straight-register-package ',pkg))))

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
  (prog-mode . prettify-symbols-mode)
  (after-init . recentf-mode)
  (after-init . delete-selection-mode)
  (emacs-lisp-mode . electric-pair-local-mode)
  :custom
  (custom-file (concat user-emacs-directory "custom.el"))
  (use-package-enable-imenu-support t)
  (inhibit-startup-screen t)
  (xref-search-program 'ripgrep)
  (split-height-threshold nil)
  (split-width-threshold 0)
  (major-mode-remap-alist '((python-mode . python-ts-mode)
			    (js-mode . js-ts-mode)
			    (java-mode . java-ts-mode)
			    (csharp-mode . csharp-ts-mode)
			    (yaml-mode . yaml-ts-mode)))
  (treesit-language-source-alist '((python "https://github.com/tree-sitter/tree-sitter-python" "master")
				   (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master")
				   (java "https://github.com/tree-sitter/tree-sitter-java" "master")
				   (c-sharp "https://github.com/tree-sitter/tree-sitter-c-sharp" "master")
				   (haskell "https://github.com/tree-sitter/tree-sitter-haskell" "master")))
  :init
  (defalias 'yes-or-no-p 'y-or-n-p)
  (setq default-frame-alist
	(append (list
		 '(min-height . 1)
		 '(height     . 45)
		 '(min-width  . 1)
		 '(width      . 81)
		 '(vertical-scroll-bars . nil)
		 '(internal-border-width . 24)
		 '(left-fringe    . 1)
		 '(right-fringe   . 1)
		 '(tool-bar-lines . 0)
		 '(menu-bar-lines . 0)
		 '(alpha-background . 85)
		 '(undecorated . t))))
  ()
  (set-face-attribute 'default        nil :family "Cascadia Code" :height 120)
  (set-face-attribute 'variable-pitch nil :family "Space Mono"    :height 120)
  (when (file-exists-p custom-file)
    (load custom-file)))

(use-package catppuccin-theme
  :straight t
  :demand t
  :custom
  (catppuccin-italic-comments t)
  (catppuccin-highlight-matches t)
  (catppuccin-dark-line-numbers-background t)
  (catppuccin-italic-variables t)
  (catppuccin-flavor 'mocha)
  :config (load-theme 'catppuccin :no-confirm))

;; (use-package doom-themes
;;   :straight t
;;   :demand t
;;   :config
;;   (load-theme 'doom-palenight :no-confirm))

(use-package doom-modeline
  :straight t
  :init (doom-modeline-mode 1))

;; (use-package nano
;;   :straight '(nano :type git :host github :repo "rougier/nano-emacs")
;;   :no-require
;;   :custom
;;   (nano-font-family-monospaced "Cascadia Code")
;;   (nano-font-family-proportional "Space Mono")
;;   (nano-font-size 13)
;;   :config
;;   (require 'nano-base-colors)
;;   (require 'nano-faces)
;;   (require 'nano-theme)
;;   (require 'nano-theme-light)
;;   (require 'nano-theme-dark)
;;   ;;(require 'nano-modeline)
;;   ;;(require 'nano-layout)
;;   (require 'nano-colors)
;;   (nano-faces)
;;   (nano-theme))

(opt-use-package exec-path-from-shell ik/work-laptop-p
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
  :custom
  (helm-completion-style 'helm-fuzzy)
  (helm-split-window-inside-p t)
  :hook
  (after-init . helm-mode)
  (after-init . helm-adaptive-mode)
  (after-init . helm-autoresize-mode)
  :bind (("M-x" . helm-M-x)
	 ("C-x b" . helm-mini)
	 ("C-x C-f" . helm-find-files)
	 ("M-s o" . helm-occur)
	 ("M-g i" . helm-semantic-or-imenu)
	 ("M-y" . helm-show-kill-ring)))

(use-package helm-descbinds
  :straight t
  :after helm
  :hook helm-mode)

(use-package helm-ls-git
  :straight t
  :after helm
  :bind (("C-x C-d" . helm-browse-project)))

(use-package focus
  :straight t)

(use-package crux
  :straight t
  :bind (("C-k" . crux-smart-kill-line)
	 ("C-c n" . crux-cleanup-buffer-or-region)))

(use-package typo
  :straight t
  :hook text-mode)

(use-package rainbow-mode
  :straight t
  :unless ik/work-laptop-p
  :hook prog-mode)

(use-package surround
  :straight '(surround :type git :host github :repo "mkleehammer/surround")
  :bind-keymap ("C-c s" . surround-keymap))

(use-package expreg
  :straight t
  :bind (("M-SPC" . expreg-expand)))

(use-package rainbow-delimiters
  :straight t
  :hook prog-mode)

(use-package yasnippet
  :straight t
  :hook (after-init . yas-global-mode))

(use-package yasnippet-snippets :straight t)

(use-package helm-c-yasnippet
  :straight t
  :after (:all helm yasnippet)
  :bind (("M-/" . helm-yas-complete)))

(use-package apheleia
  :straight t
  :config
  (setf (alist-get 'python-ts-mode apheleia-mode-alist)
	'(ruff ruff-isort))
  (setf (alist-get 'python-mode apheleia-mode-alist)
	'(ruff ruff-isort))
  (setf (alist-get 'python-base-mode apheleia-mode-alist)
	'(ruff ruff-isort))
  (setf (alist-get 'js-mode apheleia-mode-alist)
	'(biome))
  (setf (alist-get 'js-ts-mode apheleia-mode-alist)
	'(biome))
  (setf (alist-get 'js-json-mode apheleia-mode-alist)
	'(biome))
  (setf (alist-get 'haskell-mode apheleia-mode-alist)
	'(ormolu))
  (push (cons 'djade (list (concat user-emacs-directory "scripts/djade.sh") 'file)) apheleia-formatters)
  (push
   '(fantomas . ("fantomas" inplace))
   apheleia-formatters)
  (setf (alist-get 'fsharp-ts-mode apheleia-mode-alist)
	'(fantomas))
  :hook
  (after-init . apheleia-global-mode))

(use-package lsp-mode
  :straight t
  :custom
  (lsp-headerline-breadcrumb-enable nil)
  (lsp-keymap-prefix "C-c l")
  :commands (lsp lsp-deferred)
  :config
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection
		     '("some-sass-language-server" "--stdio")
		     (lambda () (executable-find "some-sass-language-server")))
    :activation-fn (lsp-activate-on "scss")
    :add-on? t
    :server-id 'some-sass)))

(use-package lsp-ui :straight t)

(opt-use-package python ik/work-laptop-p
  :straight nil
  :hook
  (python-base-mode . python--setup-lsp-with-uv)
  (python-base-mode . lsp-deferred)
  (python-base-mode . electric-pair-local-mode)
  :init
  (defun python--setup-lsp-with-uv ()
    "Configure `lsp-mode' to recognize the current project's `.venv' file."
    (interactive)
    (when (project-current nil)
      (let* ((project-dir (project-root (project-current nil)))
	     (venv-dir-name (concat project-dir ".venv")))
	(when project-dir
	  (setq lsp-pylsp-plugins-jedi-environment venv-dir-name)))))
  (defun django-project-p ()
    "Check if the given project is a Django project."
    (and
     (project-current nil)
     (file-exists-p (concat (project-root (project-current nil)) "manage.py")))))

(use-package js2-mode
  :straight t
  :custom
  (js-indent-level 2)
  :hook
  (js-ts-mode . js2-minor-mode)
  (js-ts-mode . lsp-deferred)
  (js-ts-mode . electric-pair-local-mode)
  :mode ("\\.\\(c\\|m\\)?\\(t\\|j\\)s\\'" . js-ts-mode))

(opt-use-package web-mode ik/work-laptop-p
  :straight t
  :hook
  (web-mode . web-mode--activate-django-engine-if-django-project)
  :mode
  (("\\.tpl\\'" . web-mode)
   ("\\.[agj]sp\\'" . web-mode)
   ("\\.as[cp]x\\'" . web-mode)
   ("\\.cshtml\\'" . web-mode)
   ("\\.erb\\'" . web-mode)
   ("\\.mustache\\'" . web-mode)
   ("\\.djhtml\\'" . web-mode)
   ("\\.j2\\'" . web-mode)
   ("\\.njk\\'" . web-mode)
   ("\\.html\\'" . web-mode))
  :init
  (defun web-mode--activate-django-engine-if-django-project ()
    "Set the current engine as `django' if the project is a django project."
    (when (django-project-p)
      (setq-local web-mode-engine "django")
      (setq-local apheleia-formatter 'djade))))

(opt-use-package rjsx-mode ik/work-laptop-p
  :straight t
  :hook
  (rjsx-mode . lsp-deferred)
  (rjsx-mode . electric-pair-local-mode)
  :mode
  (("\\.[jt]sx\\'" . rjsx-mode)))

(use-package json-mode
  :straight t
  :mode (("\\.json\\'" . json-mode))
  :hook (json-mode . electric-pair-local-mode)
  :custom
  (js-indent-level 2))

(use-package fsharp-ts-mode
  :straight '(fsharp-ts-mode :host github :repo "bbatsov/fsharp-ts-mode")
  :hook
  (fsharp-ts-mode . lsp-deferred)
  (fsharp-ts-mode . electric-pair-local-mode)
  :config
  (setq-default fsharp-ts-indent-offset 4)
  (defun ad--fsharp-find-sln-only (dir-or-file)
    (fsharp-mode-search-upwards (rx (0+ nonl) ".sln" eol)
				(file-name-directory dir-or-file)))
  (advice-add 'fsharp-mode/find-sln-or-fsproj :override #'ad--fsharp-find-sln-only))

(use-package csharp-ts-mode
  :straight nil
  :hook
  (csharp-ts-mode . lsp-deferred)
  (csharp-ts-mode . electric-pair-local-mode))

(opt-use-package haskell-mode ik/work-laptop-p
  :straight t
  :hook
  (haskell-mode . lsp-deferred)
  (haskell-mode . electric-pair-local-mode)
  :commands haskell-mode)

(use-package flycheck
  :straight t
  :hook (prog-mode . flycheck-mode))

(opt-use-package mise ik/work-laptop-p
  :straight t
  :unless ik/work-laptop-p
  :hook (after-init . global-mise-mode))

(opt-use-package emmet-mode ik/work-laptop-p
  :straight t
  :hook ((web-mode css-mode scss-mode) . emmet-mode))

(opt-use-package jinx ik/work-laptop-p
  :straight t
  :bind (("M-$" . jinx-correct))
  :hook text-mode)

(opt-use-package org ik/work-laptop-p
  :straight t
  :bind (("C-c j" . org-capture))
  :hook
  (org-mode . variable-pitch-mode)
  (org-mode . visual-line-mode)
  :custom
  (org-image-actual-width nil)
  (org-list-allow-alphabetical t))

(opt-use-package helm-org ik/work-laptop-p
  :straight t
  :after (:all org helm)
  :config
  (add-to-list 'helm-completing-read-handlers-alist '(org-capture . helm-org-completing-read-tags))
  (add-to-list 'helm-completing-read-handlers-alist '(org-set-tags . helm-org-completing-read-tags)))

(opt-use-package denote ik/work-laptop-p
  :straight t
  :hook
  (dired-mode . denote-dired-mode)
  (org-mode . denote-rename-buffer-mode)
  (org-mode . org-indent-mode)
  (org-mode . setup-denote-org-bindings)
  :custom
  (denote-directory "~/Dropbox/Documents/Notes")
  :bind (("C-c C-n C-f" . denote-open-or-create)
	 ("C-c C-n C-d" . denote))

  :config
  (defun setup-denote-org-bindings ()
    "Register the keybinds for denote inside of org."
    (bind-key "C-c C-x C-d" 'denote-link 'org-mode-map)
    (bind-key "C-c C-x M-d" 'denote-backlinks 'org-mode-map))

  (defun denote-create-from-article-link ()
    "Create a new denote note with the name from the LINK."
    (interactive)
    (let* ((link (org-element-context))
	   (path (org-element-property :raw-link link))
	   (description (buffer-substring-no-properties
			 (org-element-property :contents-begin link)
			 (org-element-property :contents-end link)))
	   (new-note (find-file-noselect (denote description '("article" "online")))))
      (with-current-buffer new-note
	(goto-char (point-max))
	(insert "#+LINK: " path))
      (switch-to-buffer new-note))))

(opt-use-package org-present ik/work-laptop-p
  :straight t
  :commands org-present
  :hook
  (org-present-mode . org-present--start-up)
  (org-present-mode-quit . org-present--shut-down)
  :init
  (defun org-present--start-up ()
    (setq-local face-remapping-alist '((default (:height 1.5) variable-pitch)
                                       (header-line (:height 4.0) variable-pitch)
                                       (org-document-title (:height 1.75) org-document-title)
                                       (org-code (:height 1.55) org-code)
                                       (org-verbatim (:height 1.55) org-verbatim)
                                       (org-block (:height 1.25) org-block)
                                       (org-block-begin-line (:height 0.7) org-block)))
    (setq header-line-format " ")
    (org-display-inline-images)
    (hide-mode-line-mode 1)
    (jinx-mode -1)
    (set-frame-parameter (selected-frame) 'alpha '(97 . 100)))
  
  (defun org-present--shut-down ()
    (setq-local face-remapping-alist '((default variable-pitch default)))
    (setq header-line-format nil)
    (hide-mode-line-mode -1)
    (jinx-mode 1)
    (set-frame-parameter (selected-frame) 'alpha '(100 . 100))))


(use-package perspective
  :straight t
  :hook (after-init . persp-mode)
  :custom
  (persp-interactive-completion-function 'helm--completing-read-default)
  (persp-modestring-short t)
  (persp-suppress-no-prefix-key-warning t)
  (persp-mode-prefix-key (kbd "C-]"))
  :bind (("C-x k" . kill-buffer-dwim))
  :config
  (defun kill-buffer-dwim ()
    "Kill the buffer using `kill-current-buffer' unless prefixed, call `persp-kill-buffer*'."
    (interactive)
    (call-interactively (if current-prefix-arg #'persp-kill-buffer* #'kill-current-buffer)))
  (defun advice--create-new-persp-after (orig &rest args)
    "Create a new perspective, or switch to one, after running original function.
Used in the integration of project.el with perspective.el"
    (let ((d (apply orig args)))
      (persp-switch (project-name (project-current nil)))
      (persp-set-buffer d)
      (persp-switch-to-buffer d)))
  (advice-add 'project-find-dir :around #'advice--create-new-persp-after)
  (advice-add 'project-find-file :around #'advice--create-new-persp-after)
  (advice-add 'project-dired :around #'advice--create-new-persp-after)
  (advice-add 'project-shell :around #'advice--create-new-persp-after)
  (advice-add 'project-eshell :around #'advice--create-new-persp-after))

(use-package ultra-scroll
  :straight '(ultra-scroll :host github :repo "jdtsmith/ultra-scroll")
  :hook after-init
  :custom
  (scroll-margin 0)
  (scroll-conservatively 3))

(provide 'init)
;;; init.el ends here
