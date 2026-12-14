# CLAUDE.md

A personal fork of [Prelude](https://github.com/bbatsov/prelude), the Emacs
configuration, used on more than one machine (Ubuntu on WSL2, Emacs 30.1 built
from source). `MY_INSTALL.md` is the setup guide for a new machine: keep it in
step with what the config expects.

This repository is public. Never commit personal data: no e-mail addresses,
hostnames, home-directory paths, tokens or machine-specific details.

## Where changes go

Every customization lives in `personal/` (plus `MY_INSTALL.md` and this file).
Outside those, the tree stays identical to upstream so syncing merges cleanly.
To check:

```bash
git diff upstream/master -- . ':!personal' ':!MY_INSTALL.md' ':!CLAUDE.md'
```

- `personal/prelude-modules.el`: which Prelude modules load. It is a pinned copy
  of `sample/prelude-modules.el`; turn a module off by commenting out its line.
- `personal/preload/*.el`: loaded before Prelude's core (e.g. `prelude-theme`).
- `personal/early-init.el`: loaded by Prelude's `early-init.el` before the first
  frame exists (frame size, font).
- other `personal/*.el`: loaded after Prelude.
- `personal/custom.el`: gitignored, written by Customize and `package.el`. Don't
  edit it while Emacs is running, since Emacs rewrites it from memory.
- `elpa/` and `tree-sitter/` are gitignored and per machine. Grammars come from
  `M-x prelude-treesit-install-grammars`, for the enabled modules.

## Syncing with upstream

`origin` is this fork, `upstream` is bbatsov/prelude.

1. `git branch sync-backup-YYYYMMDD master`
2. `git fetch upstream && git merge upstream/master`
3. Read the new `CHANGELOG.md` entries for changed defaults (theme, key
   bindings, modules) and keep the user's behaviour via `personal/`.
4. Test the merged config (below), then in Emacs run `M-x prelude-update-packages`
   and restart.

## Testing the config without touching the live one

Batch-load a copy, so the real `savefile/`, `elpa/` and history aren't written:

```bash
cp -a . /tmp/prelude-test && rm -rf /tmp/prelude-test/.git
emacs --batch --init-directory=/tmp/prelude-test/ \
  -l /tmp/prelude-test/early-init.el -l /tmp/prelude-test/init.el
```

- In that session, `(prelude-doctor--checks)` lists missing programs, tree-sitter
  grammars and language servers.
- To check that a language server really starts, open a file and call
  `(apply #'eglot--connect (eglot--guess-contact))`. To check its diagnostics,
  plant an error, wait until `(flymake-diagnostics)` is non-nil, then run
  `flycheck-buffer` and read `flycheck-current-errors`.
- To check what `browse-url` would launch without opening a browser on the
  user's screen, stub `start-process` and `call-process` with `cl-letf` and
  record their arguments.
- Batch mode forces `font-lock-mode` off and `whitespace-mode` refuses to start
  there, so test anything visual (vterm colors, whitespace marks) in a
  throwaway daemon instead: `emacs --daemon=probe --init-directory=...`, then
  `emacsclient -s probe --eval ...`, and end with `(kill-emacs)`.
- The daemon's own frame isn't a color display, so themes' color specs don't
  apply there. Read face colors on an invisible GUI frame:
  `(make-frame-on-display (getenv "DISPLAY") '((visibility . nil)))`, then
  `(face-attribute FACE :foreground FRAME)`, and delete the frame after.

## Lessons learned

- vterm: leave `prelude-mode` on in vterm buffers. A failing function in
  `vterm-mode-hook` (once `(prelude-off)`, which doesn't exist) aborts the hook
  and was the cause of "no colors in vterm". Colors need no font-lock hook and
  no `FORCE_COLOR`.
- vterm: set `vterm-always-compile-module` in use-package `:init`, because vterm
  reads it while loading; under `:config` it comes too late.
- Org Babel's C++ support is `(C . t)` (`ob-C`); there is no `ob-cpp`.
- In a buffer with a language server, Flycheck shows only the server's
  diagnostics (`flycheck-eglot-exclusive` is t), so command checkers such as
  flake8 or eslint don't run there. The switch is global: turning it off chains
  each mode's checker after the server everywhere, which duplicates clangd's and
  rust-analyzer's diagnostics.
- Flycheck runs flake8 as `python3 -m flake8`; pipx's flake8 isn't importable
  there, hence `flycheck-python-flake8-executable` in `personal/python-config.el`.
- GUI Emacs gets `PATH` from `exec-path-from-shell`, which runs `bash -l -i`, so
  tool setup (fnm, pnpm) belongs in `~/.bashrc`.
- Language servers and JS tools are `npm install -g` packages of the fnm-managed
  Node (see `MY_INSTALL.md`). Don't move them to `pnpm add -g`: pnpm's global
  packages are isolated from each other, so `typescript-language-server` can't
  find `typescript` ("Could not find a valid TypeScript installation"). It also
  needs TypeScript 6; TypeScript 7 has no `tsserver`.
- A stale copy of a tool earlier on `PATH` wins silently: an old standalone
  `rust-analyzer` in `~/.local/bin` once shadowed rustup's in `~/.cargo/bin`.
  Check with `which -a` when a server misbehaves.
- WSL: Prelude's `core/prelude-wsl.el` opens links with `cmd.exe /c start`,
  which can't open Linux files (HTML previews in `/tmp`).
  `personal/wsl-config.el` switches to `wslview`, and must also clear
  `browse-url-generic-args`, or `wslview` gets prelude-wsl's `/c start`.
- Known gap: pyright finds no virtual environment by itself, neither a uv
  project's `.venv` nor virtualenvwrapper's `~/.virtualenvs`, so imports of
  packages installed only there show as unresolved. A project sets `venvPath`
  and `venv` under `[tool.pyright]` in `pyproject.toml` (for uv: `"."` and
  `".venv"`) or in `pyrightconfig.json`. When testing this, use a package the
  system Python lacks: Ubuntu ships some (e.g. `requests`) system-wide.
- Prelude's YAML module adds the whole-file `prelude-cleanup-maybe` to
  `before-save-hook` itself, ignoring `prelude-whitespace-cleanup-style`;
  `personal/preload/save-cleanup.el` removes it again.
- `prelude-whitespace-cleanup-style` must be set in `personal/preload/`: the
  core installs ws-butler at load time only when that style is chosen.
- A stale package index makes MELPA installs fail with "Not found". Prelude
  refreshes and retries by itself; for a manual `package-install`, run
  `M-x package-refresh-contents` first.

## Commits

- No `Co-Authored-By` trailers in commit messages.
- One logical change per commit; ask before pushing.
