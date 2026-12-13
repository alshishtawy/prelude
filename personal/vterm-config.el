(use-package vterm
  :ensure t
  :init
  ;; Must be set before vterm loads: vterm.el checks it at load time to
  ;; decide whether to compile a missing module without asking (e.g.
  ;; after a package upgrade).  Under :config it would come too late.
  (setq vterm-always-compile-module t))

;; Override Prelude's default C-c t (crux-visit-term-buffer) with vterm
(with-eval-after-load 'prelude-mode
  (define-key prelude-mode-map (kbd "C-c t") 'vterm))
