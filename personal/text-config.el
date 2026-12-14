;;; text-config.el --- Soft wrap for prose -*- lexical-binding: t; -*-

;; In Org, Markdown and plain text buffers, long lines wrap at the window
;; edge (`visual-line-mode') instead of being marked as too long by
;; `whitespace-mode'.  Wrapping is display only: the file keeps its lines.
;; Trailing spaces and tabs are still marked.
;;
;; M-q still breaks a paragraph into real lines, and M-x visual-line-mode
;; turns wrapping off in one buffer (e.g. for a wide Org table).  Code and
;; structured text (YAML, XML, commit messages) keep the 80-column mark
;; (see whitespace-config.el).

;;; Code:

(defun my-prose-setup ()
  "Soft-wrap long lines in a prose buffer instead of marking them."
  (when (or (eq major-mode 'text-mode)
            (derived-mode-p 'org-mode 'markdown-mode))
    (require 'whitespace)
    (dolist (style '(lines lines-tail lines-char))
      (setq-local whitespace-style (remq style whitespace-style)))
    (visual-line-mode +1)))

;; Depth -10: run before `prelude-enable-whitespace' (depth 0) turns on
;; `whitespace-mode', which reads `whitespace-style' when it starts.
(add-hook 'text-mode-hook #'my-prose-setup -10)

;;; text-config.el ends here
