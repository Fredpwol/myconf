# myconf

Personal dotfiles for zsh, vim, and neovim. One script to set up a fresh Unix machine with my full development environment.

## What's Included

### Zsh
- [Oh My Zsh](https://ohmyz.sh/) with git plugin
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k) theme (rainbow style, 2-line prompt, transient prompt)
- [zsh-autocomplete](https://github.com/marlonrichert/zsh-autocomplete) for real-time completions
- Conditional loading for nvm, deno, bun, gvm, and conda (only if installed)
- Auto-activate Python venv when entering a project directory

### Neovim
- Based on [NvChad v2.0](https://nvchad.com/) with custom configuration
- **Theme:** Gruvbox with transparency enabled
- **LSP servers:** Lua, HTML, CSS, TypeScript, C/C++ (clangd), Python (pylsp), Rust
- **Formatters:** stylua, prettier, shfmt, black (format-on-save via conform.nvim)
- **Treesitter:** Lua, Vim, HTML, CSS, JS, TS, TSX, C, C++, Python, Rust, Go, ASM, SQL, Markdown
- **Plugins:** Copilot, better-escape, conform.nvim, telescope, nvim-tree, gitsigns, which-key
- **Custom keybinds:** `;` for command mode, `Ctrl+Arrow` for window navigation, centered scroll (`C-u`/`C-d`)

### Vim
- Minimal config: line numbers, UTF-8, line wrapping, status bar

## Quick Start

```bash
git clone https://github.com/<your-username>/myconf.git ~/myconf
cd ~/myconf
./install.sh
```

## What the Installer Does

1. **Detects your package manager** — supports apt, dnf, yum, pacman, zypper, apk, brew, pkg
2. **Installs dependencies** — zsh, neovim, vim, git, curl, ripgrep, build tools, unzip
3. **Sets up zsh** — Oh My Zsh, Powerlevel10k, zsh-autocomplete
4. **Installs NVM** — with Node.js LTS (required by some LSP servers)
5. **Backs up existing configs** — saved to `~/.config-backup/<timestamp>/`
6. **Symlinks configs** — zshrc, p10k.zsh, vimrc, and the full nvim directory
7. **Sets zsh as default shell**

## Post-Install

1. Log out and back in (or run `zsh`) for the shell change to take effect
2. Open `nvim` — plugins will auto-install on first launch
3. Run `:MasonInstallAll` inside nvim to install all configured LSP servers and formatters
4. Run `p10k configure` if you want to reconfigure the prompt style

## Project Structure

```
myconf/
├── install.sh
├── nvim/
│   ├── init.lua
│   ├── lazy-lock.json
│   └── lua/
│       ├── core/           # NvChad core config
│       ├── custom/         # Personal customizations
│       │   ├── chadrc.lua          # Theme, UI settings
│       │   ├── configs/
│       │   │   ├── conform.lua     # Formatter config
│       │   │   ├── lspconfig.lua   # LSP server setup
│       │   │   └── overrides.lua   # Treesitter, Mason, nvim-tree overrides
│       │   ├── highlights.lua      # Italic comments, custom highlights
│       │   ├── init.lua            # Autocommands, keymaps
│       │   ├── mappings.lua        # Custom key mappings
│       │   └── plugins.lua         # Additional plugins
│       └── plugins/        # NvChad default plugin configs
├── vim/
│   └── vimrc
└── zsh/
    ├── zshrc
    └── p10k.zsh
```

## Supported Platforms

Tested and designed for any Unix-based system:

- Ubuntu / Debian (apt)
- Fedora / RHEL / CentOS (dnf/yum)
- Arch Linux (pacman)
- openSUSE (zypper)
- Alpine Linux (apk)
- macOS (Homebrew)
- FreeBSD (pkg)
