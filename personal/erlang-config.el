;;; erlang-config.el --- Personal Erlang tweaks -*- lexical-binding: t; -*-

;; Prelude's `prelude-erlang' module already installs erlang.el, wires up
;; the LSP client via `prelude-lsp-enable' and points `erlang-compile-function'
;; at Projectile.  This file only covers what that module leaves out.

;;; Code:

;; erlang.el needs `erlang-root-dir' to find OTP's man pages and the module
;; list used for completion.  Rather than hardcode a path that breaks every
;; time the active OTP changes (apt vs. kerl), derive it from whichever `erl'
;; is on PATH: the OTP root is the parent of the directory holding the real
;; `erl' binary, which matches what `code:root_dir()' reports.
(defun my-erlang-root-dir ()
  "Return the OTP root for the `erl' on `exec-path', or nil if not found."
  (when-let* ((erl (executable-find "erl"))
              (bin (file-name-directory (file-truename erl)))
              (root (directory-file-name
                     (file-name-directory (directory-file-name bin)))))
    (and (file-directory-p root) root)))

(with-eval-after-load 'erlang
  (setq erlang-root-dir (my-erlang-root-dir))
  ;; Where erlang.el looks for the man pages `M-x erlang-man-module' opens.
  (when erlang-root-dir
    (add-to-list 'exec-path (expand-file-name "bin" erlang-root-dir))))

;; Emacs 30's built-in Eglot entry for Erlang is
;;   (erlang-mode "erlang_ls" "--transport" "stdio")
;; but erlang_ls was archived read-only in August 2025 and its maintainers
;; now point users at ELP (WhatsApp's Erlang Language Platform).  Prepending
;; here takes precedence over the built-in entry.
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(erlang-mode . ("elp" "server"))))

;;; erlang-config.el ends here
