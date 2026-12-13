# Emacs 30.1 + Prelude Setup Guide (WSL/Ubuntu)

This guide covers how to compile Emacs 30.1 from source with recommended
features and set up the Prelude Emacs configuration optimized for web
development, Rust, and C++.

---

## 1. Install Build Dependencies

```bash
sudo apt update
sudo apt install -y \
  build-essential libgtk-3-dev libgnutls28-dev libtiff-dev \
  libgif-dev libjpeg-dev libpng-dev libxpm-dev libncurses-dev \
  libgccjit-$(gcc -dumpversion | cut -d. -f1)-dev libjansson-dev libharfbuzz-dev libtree-sitter-dev \
  libcairo2-dev libxml2-dev libmagickwand-dev libxft-dev \
  texinfo libacl1-dev libgpm-dev git curl
# for vterm
sudo apt install cmake libtool-bin libvterm-dev
```

---

## 2. Download and Build Emacs 30.1

```bash
cd $HOME
wget https://ftp.gnu.org/gnu/emacs/emacs-30.1.tar.xz
tar -xf emacs-30.1.tar.xz
cd emacs-30.1

./configure --prefix=$HOME/emacs \
  --with-x --with-x-toolkit=gtk3 \
  --with-modules \
  --with-cairo --with-harfbuzz \
  --with-tree-sitter \
  --with-native-compilation=aot \
  --with-imagemagick

make -j$(nproc)
make install
```

---

## 3. Add Emacs to Your PATH

Append to your `.bashrc`, `.zshrc`, or equivalent shell config:

```bash
export PATH="$HOME/emacs/bin:$PATH"
```

Then reload:

```bash
source ~/.bashrc  # or ~/.zshrc
```

---

## 4. Install Prelude

```bash
git clone git@github.com:alshishtawy/prelude.git ~/prelude
ln -s ~/prelude ~/.emacs.d
```

Start Emacs and let it install its packages.

---

## 5. Install Prelude Runtime Tools

Install tools used by Prelude for spell-checking, linting, and navigation, plus
pandoc and wslu for Markdown preview (`personal/markdown-config.el`) and for
opening links in the Windows browser (`personal/wsl-config.el`):

```bash
sudo apt install -y \
  aspell aspell-en ripgrep shellcheck \
  tidy jq clang clangd cppcheck \
  python3 python3-venv \
  pandoc wslu

sudo apt install -y pipx
pipx ensurepath
source ~/.bashrc
pipx install flake8
pipx install black
pipx install isort
pipx install virtualenvwrapper
```

Install uv, the Python package and project manager. It goes in `~/.local/bin`,
which is already on `PATH`, so `UV_NO_MODIFY_PATH=1` keeps the installer out of
your shell files. Update it with `uv self update`:

```bash
curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
```

pyright doesn't find a project's virtual environment by itself. For a uv
project (packages in `.venv`), add to its `pyproject.toml`:

```toml
[tool.pyright]
venvPath = "."
venv = ".venv"
```

Install Rust:

```bash
curl https://sh.rustup.rs -sSf | sh
source $HOME/.cargo/env
rustup component add rust-analyzer
```

Keep Rust, and with it rust-analyzer, current with `rustup update`. Use the
rust-analyzer that rustup provides (in `~/.cargo/bin`): a standalone
`rust-analyzer` binary in `~/.local/bin` comes first on `PATH` and goes stale.

Install Node.js with fnm (Fast Node Manager). Add the fnm line from the
`~/.bashrc` block below and reload your shell before installing Node:

```bash
cargo install --locked fnm

# after adding fnm to ~/.bashrc and reloading the shell:
fnm install --lts
fnm default lts-latest
```

Install pnpm, the package manager for projects. Node.js no longer bundles
Corepack (Node 26 has none), so use pnpm's standalone installer. It puts pnpm in
`~/.local/share/pnpm`, independent of the Node version, and appends a
`PNPM_HOME` block to `~/.bashrc`:

```bash
curl -fsSL https://get.pnpm.io/install.sh | sh -
source ~/.bashrc
```

Install the JS tooling and the language servers Prelude starts for JavaScript,
TypeScript, CSS, JSON, YAML, shell scripts and Python (pyright):

```bash
npm install -g eslint prettier \
  typescript@6 typescript-language-server \
  vscode-langservers-extracted yaml-language-server bash-language-server \
  pyright
```

Use `npm install -g` here, not `pnpm add -g`. `typescript-language-server`
finds TypeScript in the shared global `node_modules`, which pnpm's isolated
global installs don't provide. It needs TypeScript 6, because TypeScript 7 (the
native rewrite) has no `tsserver`. These packages belong to the active Node
version: after moving to a new Node release with fnm, run the command again.

Add fnm, virtualenvwrapper and vterm shell integration to `~/.bashrc`, after the
line that loads `~/.cargo/env` (fnm lives in `~/.cargo/bin`). GUI Emacs imports
its `PATH` by running `bash -l -i`, so what's set here reaches Emacs too:

```bash
# fnm (Fast Node Manager): Node.js versions, switching on cd via .nvmrc/.node-version
eval "$(fnm env --use-on-cd --shell bash)"

# virtualenvwrapper (installed via pipx)
export WORKON_HOME=$HOME/.virtualenvs
export VIRTUALENVWRAPPER_PYTHON=$HOME/.local/pipx/venvs/virtualenvwrapper/bin/python
source $HOME/.local/bin/virtualenvwrapper.sh

# vterm shell integration (directory tracking, clear, etc.)
if [[ "$INSIDE_EMACS" = 'vterm' ]]; then
    source ~/.emacs.d/elpa/vterm-*/etc/emacs-vterm-bash.sh
fi
```

Install fonts for vterm Unicode glyph support (symbols, icons, box-drawing):

```bash
sudo apt install -y fonts-symbola
```

Optional:

```bash
sudo apt install -y editorconfig
```

---

## 6. Install Docker Engine

Install Docker Engine directly in WSL2 (no Docker Desktop required):

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Allow running docker without sudo
sudo usermod -aG docker $USER
```

Enable systemd in WSL2 if not already enabled — add to `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

Then restart WSL2 from PowerShell and enable Docker:

```powershell
wsl --shutdown
```

```bash
sudo systemctl enable docker
sudo systemctl start docker
```

Verify the installation:

```bash
docker run hello-world
docker compose version
```

---

## 7. Install Tree-sitter Grammars and Check the Setup

With a grammar installed, Prelude opens a language in its tree-sitter major mode
(`c-ts-mode`, `js-ts-mode`, `bash-ts-mode`, ...). Install the grammars of all
enabled modules at once with `M-x prelude-treesit-install-grammars`, or let
Prelude offer each one the first time you open a file in that language. They
are built with the C compiler from section 1 and go in `~/.emacs.d/tree-sitter/`.

Then run `M-x prelude-doctor`. It lists missing programs, grammars and language
servers, and every enabled language should report `ok` for both.

---

## 8. Notes

- The `--with-json` flag is no longer needed (JSON support is built-in in 30.1).
- `--with-x --with-x-toolkit=gtk3` requires a working X server. On WSL2 with Windows 11, WSLg provides this automatically. On Windows 10, install VcXsrv and set `DISPLAY=:0` in your `.bashrc`.
- Only use `sudo make install` if you're installing to system paths like
  `/usr/local`.
- The `--with-mailutils` flag is only needed if you want legacy
  `rmail`/`movemail` support — not required for development.
- Native compilation is enabled by default, but `--with-native-compilation=aot`
  forces ahead-of-time bytecode compilation.

---

## 9. Result

This setup provides:

- A GUI-capable, fast Emacs with native compilation and Tree-sitter
- Full Prelude configuration
- Ready-to-go environment for:

  - Web dev (HTML, CSS, JS, TypeScript, React, Django)
  - C++ (clangd, LSP, linting)
  - Rust (rust-analyzer, cargo)
  - Python (pyright, venv, flake8, black)
