;;; wsl-config.el --- Open links in the Windows browser under WSL -*- lexical-binding: t; -*-

;; Prelude's core/prelude-wsl.el already sends links to Windows, with
;; "cmd.exe /c start URL".  That works for web URLs, but cmd.exe gets
;; Linux paths unchanged (file:///tmp/...), and Windows has no /tmp, so
;; previews of local HTML files (Markdown, Org exports) can't open.
;; wslview, from the wslu package, opens URLs in the Windows default
;; browser and turns Linux paths and file:// URLs into \\wsl$ paths
;; that Windows can read.  Does nothing outside WSL or without wslview.

;;; Code:

(when (and (string-match-p "microsoft" operating-system-release)
           (executable-find "wslview"))
  (setq browse-url-browser-function #'browse-url-generic
        ;; also used by eww's "open in external browser" (&)
        browse-url-secondary-browser-function #'browse-url-generic
        browse-url-generic-program "wslview"
        ;; drop prelude-wsl's ("/c" "start"), which only cmd.exe understands
        browse-url-generic-args nil))

;;; wsl-config.el ends here
