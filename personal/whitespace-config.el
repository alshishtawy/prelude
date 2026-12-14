;;; whitespace-config.el --- whitespace-mode marks -*- lexical-binding: t; -*-

;; Mark a too-long line (past column 80) on its first extra character only
;; (`lines-char'), instead of coloring the whole tail (Prelude's
;; `lines-tail'), which hides the syntax colors there.  Trailing spaces,
;; tabs and blank lines at the start and end of a file are still marked.
;; Prose buffers drop the long-line mark altogether (see text-config.el).

;;; Code:

;; Prelude sets this in its core; personal files load after it.
(setq whitespace-style '(face tabs empty trailing lines-char))

;;; whitespace-config.el ends here
