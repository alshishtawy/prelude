;;; save-cleanup.el --- Whitespace cleanup on save -*- lexical-binding: t; -*-

;; On save, trim trailing whitespace only on the lines you edited
;; (ws-butler) instead of in the whole file, so saving someone else's file
;; doesn't turn into a whitespace-only diff.  This must be set before
;; Prelude's core loads, because the core installs ws-butler only when
;; this style is chosen.

;;; Code:

(setq prelude-whitespace-cleanup-style 'ws-butler)

;; Prelude's YAML module adds the whole-file cleanup itself, ignoring the
;; style above, so take it back out.  ws-butler is on in YAML buffers
;; anyway, since the YAML modes derive from `text-mode'.
(defun my-yaml-no-whole-file-cleanup ()
  "Remove the whole-file whitespace cleanup that Prelude's YAML module adds."
  (remove-hook 'before-save-hook 'prelude-cleanup-maybe t))

(add-hook 'yaml-mode-hook #'my-yaml-no-whole-file-cleanup)
(add-hook 'yaml-ts-mode-hook #'my-yaml-no-whole-file-cleanup)

;;; save-cleanup.el ends here
