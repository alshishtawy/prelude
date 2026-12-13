;;; python-config.el --- Python tweaks -*- lexical-binding: t; -*-

;; Flycheck runs flake8 as "python3 -m flake8", which needs flake8 in the
;; system Python.  Here flake8 comes from pipx, in an environment of its
;; own, so point Flycheck at the flake8 command instead.
;;
;; While the language server (pyright) runs, Flycheck shows only its
;; diagnostics (`flycheck-eglot-exclusive').  flake8 then runs in Python
;; buffers without a server, or on demand: C-c ! s python-flake8 (and
;; C-u C-c ! s to go back to the server's diagnostics).

;;; Code:

(with-eval-after-load 'flycheck
  (setq flycheck-python-flake8-executable "flake8"))

;;; python-config.el ends here
