;;; early-init.el --- Personal early settings -*- lexical-binding: t; -*-

;; Loaded by Prelude's early-init.el before the first frame is created,
;; so the frame starts at this size and font instead of being resized
;; once init.el runs.  `push' extends `default-frame-alist' rather than
;; replacing what Prelude already put there.

;;; Code:

(push '(width  . 140) default-frame-alist)
(push '(height . 40) default-frame-alist)
(push '(font   . "DejaVu Sans Mono-14") default-frame-alist)

;;; early-init.el ends here
