;;; markdown-config.el --- Markdown preview -*- lexical-binding: t; -*-

;; Previewing in markdown-mode:
;;   C-c C-c l  live preview in an Emacs window (eww), refreshed on save
;;   C-c C-c p  preview in the browser, from a temporary file (so images
;;              with relative paths don't show)
;;   C-c C-c v  export to FILE.html next to the source and open that in
;;              the browser (relative images work)
;;
;; pandoc reads GitHub-flavored Markdown, so tables, task lists and bare
;; URLs render as they do on GitHub.  In the browser the page uses
;; GitHub's stylesheet, which follows the system's light or dark mode.
;; The browser itself is set in wsl-config.el.

;;; Code:

(with-eval-after-load 'markdown-mode
  (setq markdown-command '("pandoc" "-f" "gfm" "-t" "html5")
        markdown-css-paths
        '("https://cdn.jsdelivr.net/npm/github-markdown-css@5/github-markdown.css")
        markdown-xhtml-header-content
        "<style>.markdown-body{box-sizing:border-box;max-width:980px;margin:0 auto;padding:45px}</style>"
        markdown-xhtml-body-preamble "<article class=\"markdown-body\">"
        markdown-xhtml-body-epilogue "</article>"))

;;; markdown-config.el ends here
