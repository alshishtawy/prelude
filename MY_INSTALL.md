# Emacs 30.1 + Prelude Setup Guide (WSL/Ubuntu)

This guide covers how to compile Emacs 30.1 from source with recommended
features and set up the Prelude Emacs configuration optimized for web
development, Rust, C++, and Erlang.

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

Install tools used by Prelude for spell-checking, linting, and navigation:

```bash
sudo apt install -y \
  aspell aspell-en ripgrep shellcheck \
  tidy jq clang clangd cppcheck \
  python3 python3-venv

sudo apt install -y pipx
pipx ensurepath
source ~/.bashrc
pipx install flake8
pipx install black
pipx install isort
pipx install virtualenvwrapper
```

Install Rust:

```bash
curl https://sh.rustup.rs -sSf | sh
source $HOME/.cargo/env
rustup component add rust-analyzer
```

Install Node.js + JS tooling:

```bash
# Install fnm (Fast Node Manager) via cargo
cargo install fnm

# After adding fnm to ~/.bashrc (see below) and reloading your shell:
fnm install --lts
fnm default lts-latest

# Enable pnpm via Corepack (bundled with Node.js since v16.9)
corepack enable
corepack prepare pnpm@latest --activate

# Install JS tooling globally
pnpm add -g eslint prettier
```

Add virtualenvwrapper and vterm shell integration to `~/.bashrc`:

```bash
# fnm (Fast Node Manager)
eval "$(fnm env --use-on-cd)"

# Erlang/OTP via kerl (see section 6)
. ~/.kerl/installs/28.5/activate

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

## 6. Install Erlang/OTP Toolchain

Erlang and OTP ship as a single release: installing "Erlang" gives you the BEAM
virtual machine, the standard library, and the OTP behaviours (`gen_server`,
`supervisor`, `application`). There is no separate OTP to install.

Ubuntu 22.04's `erlang` package is OTP 24 (2021, end-of-life) and is too old for
the current tooling — ELP's binaries are built on OTP 27.3/28.5/29, and rebar3
3.25 supports OTP 26-28. Manage OTP per-user with kerl instead, the same way fnm
manages Node and rustup manages Rust.

If OTP was previously installed from apt, remove it first so that only one `erl`
ends up on `PATH` (Emacs derives `erlang-root-dir` from whichever it finds):

```bash
sudo apt remove --purge erlang erlang-base && sudo apt autoremove
```

Install the OTP build dependencies:

```bash
sudo apt install -y libssl-dev autoconf libncurses-dev
# optional, for the observer/debugger GUIs
sudo apt install -y libwxgtk3.0-gtk3-dev
```

Build and install OTP with kerl. This compiles from source and takes roughly
15 minutes:

```bash
curl -fsSL -o ~/.local/bin/kerl https://raw.githubusercontent.com/kerl/kerl/master/kerl
chmod a+x ~/.local/bin/kerl

kerl update releases
kerl build-install 28.5 28.5 ~/.kerl/installs/28.5
```

Install rebar3, the standard Erlang build tool:

```bash
curl -fsSL -o ~/.local/bin/rebar3 https://s3.amazonaws.com/rebar3/rebar3
chmod +x ~/.local/bin/rebar3
```

Install ELP (Erlang Language Platform), the language server. The older
`erlang_ls` was archived read-only in August 2025; ELP is its replacement:

```bash
ELP_URL=$(curl -fsSL https://api.github.com/repos/WhatsApp/erlang-language-platform/releases/latest \
  | grep -o '"browser_download_url": "[^"]*elp-linux-x86_64-unknown-linux-gnu-otp-28.5.tar.gz"' \
  | grep -o 'https://[^"]*')
curl -fsSL -o /tmp/elp.tar.gz "$ELP_URL"
tar xzf /tmp/elp.tar.gz -C ~/.local/bin/
chmod +x ~/.local/bin/elp
```

The `otp-28.5` in that filename must match the OTP release installed above. ELP
ships Erlang code compiled to BEAM bytecode, and bytecode runs on an equal or
newer OTP but never an older one — so pick the artifact built on your OTP
release, or the nearest older one. Do not use `M-x lsp-install-server` for this:
lsp-mode's download URL is hardcoded to an `otp-26` artifact that ELP no longer
publishes, so it 404s.

Add the OTP activation to `~/.bashrc` (see the combined block in section 5):

```bash
# Erlang/OTP via kerl
. ~/.kerl/installs/28.5/activate
```

Verify:

```bash
erl -noshell -eval 'io:format("OTP ~s~n",[erlang:system_info(otp_release)]), halt().'
rebar3 --version
elp --version
```

On the Emacs side, `personal/prelude-modules.el` enables `prelude-erlang` and
`personal/erlang-config.el` derives `erlang-root-dir` from the `erl` on `PATH`
(so it follows the active kerl install) and points Eglot at `elp`, overriding
Emacs 30's built-in entry for the retired `erlang_ls`. Prelude's
`prelude-lsp-client` defaults to Eglot, which is built into Emacs 30.1, so no
LSP packages are required.

---

## 7. Install Docker Engine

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

## 8. Optional: Tree-sitter Language Grammar Setup

Emacs 30.1 includes Tree-sitter support. To enable syntax trees for additional
languages:

```elisp
;; Example for Rust
(add-to-list 'treesit-language-source-alist
             '(rust "https://github.com/tree-sitter/tree-sitter-rust"))
```

You can manage grammars manually or use the `treesit-auto` package.

---

## 9. Notes

- The `--with-json` flag is no longer needed (JSON support is built-in in 30.1).
- `--with-x --with-x-toolkit=gtk3` requires a working X server. On WSL2 with Windows 11, WSLg provides this automatically. On Windows 10, install VcXsrv and set `DISPLAY=:0` in your `.bashrc`.
- Only use `sudo make install` if you're installing to system paths like
  `/usr/local`.
- The `--with-mailutils` flag is only needed if you want legacy
  `rmail`/`movemail` support — not required for development.
- Native compilation is enabled by default, but `--with-native-compilation=aot`
  forces ahead-of-time bytecode compilation.

---

## 10. Result

This setup provides:

- A GUI-capable, fast Emacs with native compilation and Tree-sitter
- Full Prelude configuration
- Ready-to-go environment for:

  - Web dev (HTML, CSS, JS, React, Django)
  - C++ (clangd, LSP, linting)
  - Rust (rust-analyzer, cargo)
  - Python (venv, flake8, black)
  - Erlang (OTP 28 via kerl, rebar3, ELP language server)
