#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# myconf installer
# Sets up zsh, vim, and neovim with custom configurations.
# Works on any Unix-based system (Linux distros, macOS, FreeBSD).
# ─────────────────────────────────────────────────────────────────────────────

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.config-backup/$(date +%Y%m%d_%H%M%S)"

# ──── Colors ─────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()   { echo -e "${RED}[ERROR]${NC} $*"; }

# ──── Detect OS and package manager ──────────────────────────────────────────
detect_pkg_manager() {
    if command -v apt-get &>/dev/null; then
        PKG_MANAGER="apt"
        PKG_INSTALL="sudo apt-get install -y"
        PKG_UPDATE="sudo apt-get update"
    elif command -v dnf &>/dev/null; then
        PKG_MANAGER="dnf"
        PKG_INSTALL="sudo dnf install -y"
        PKG_UPDATE="sudo dnf check-update || true"
    elif command -v yum &>/dev/null; then
        PKG_MANAGER="yum"
        PKG_INSTALL="sudo yum install -y"
        PKG_UPDATE="sudo yum check-update || true"
    elif command -v pacman &>/dev/null; then
        PKG_MANAGER="pacman"
        PKG_INSTALL="sudo pacman -S --noconfirm"
        PKG_UPDATE="sudo pacman -Sy"
    elif command -v zypper &>/dev/null; then
        PKG_MANAGER="zypper"
        PKG_INSTALL="sudo zypper install -y"
        PKG_UPDATE="sudo zypper refresh"
    elif command -v apk &>/dev/null; then
        PKG_MANAGER="apk"
        PKG_INSTALL="sudo apk add"
        PKG_UPDATE="sudo apk update"
    elif command -v brew &>/dev/null; then
        PKG_MANAGER="brew"
        PKG_INSTALL="brew install"
        PKG_UPDATE="brew update"
    elif command -v pkg &>/dev/null; then
        PKG_MANAGER="pkg"
        PKG_INSTALL="sudo pkg install -y"
        PKG_UPDATE="sudo pkg update"
    else
        err "No supported package manager found."
        err "Please install zsh, neovim, vim, git, curl, and ripgrep manually."
        exit 1
    fi

    info "Detected package manager: $PKG_MANAGER"
}

# ──── Map package names per manager ──────────────────────────────────────────
get_pkg_name() {
    local generic="$1"
    case "$PKG_MANAGER" in
        apt)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "build-essential" ;;
                node)       echo "" ;; # installed via nvm
                *)          echo "$generic" ;;
            esac
            ;;
        dnf|yum)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "gcc gcc-c++ make" ;;
                node)       echo "" ;;
                *)          echo "$generic" ;;
            esac
            ;;
        pacman)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "base-devel" ;;
                node)       echo "" ;;
                *)          echo "$generic" ;;
            esac
            ;;
        zypper)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "gcc gcc-c++ make" ;;
                node)       echo "" ;;
                *)          echo "$generic" ;;
            esac
            ;;
        apk)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "build-base" ;;
                node)       echo "" ;;
                *)          echo "$generic" ;;
            esac
            ;;
        brew)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "" ;; # Xcode CLI tools handle this
                node)       echo "" ;;
                *)          echo "$generic" ;;
            esac
            ;;
        pkg)
            case "$generic" in
                neovim)     echo "neovim" ;;
                ripgrep)    echo "ripgrep" ;;
                build)      echo "gcc" ;;
                node)       echo "" ;;
                *)          echo "$generic" ;;
            esac
            ;;
    esac
}

# ──── Install system packages ────────────────────────────────────────────────
install_packages() {
    info "Updating package index..."
    $PKG_UPDATE

    local packages=("zsh" "neovim" "vim" "git" "curl" "ripgrep" "build" "unzip")

    for pkg in "${packages[@]}"; do
        local real_pkg
        real_pkg=$(get_pkg_name "$pkg")
        if [[ -n "$real_pkg" ]]; then
            info "Installing $real_pkg..."
            $PKG_INSTALL $real_pkg || warn "Failed to install $real_pkg (may already be installed)"
        fi
    done

    ok "System packages installed."
}

# ──── Backup existing configs ────────────────────────────────────────────────
backup_file() {
    local file="$1"
    if [[ -e "$file" || -L "$file" ]]; then
        mkdir -p "$BACKUP_DIR"
        local basename
        basename=$(basename "$file")
        cp -rL "$file" "$BACKUP_DIR/$basename" 2>/dev/null || true
        info "Backed up $file -> $BACKUP_DIR/$basename"
    fi
}

# ──── Install Oh My Zsh ──────────────────────────────────────────────────────
install_ohmyzsh() {
    if [[ -d "$HOME/.oh-my-zsh" ]]; then
        ok "Oh My Zsh already installed."
        return
    fi

    info "Installing Oh My Zsh..."
    RUNZSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ok "Oh My Zsh installed."
}

# ──── Install Powerlevel10k ──────────────────────────────────────────────────
install_p10k() {
    local p10k_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
    if [[ -d "$p10k_dir" ]]; then
        ok "Powerlevel10k already installed."
        return
    fi

    info "Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
    ok "Powerlevel10k installed."
}

# ──── Install zsh-autocomplete ───────────────────────────────────────────────
install_zsh_autocomplete() {
    local zsh_ac_dir="$HOME/.config/zsh/zsh-autocomplete"
    if [[ -d "$zsh_ac_dir" ]]; then
        ok "zsh-autocomplete already installed."
        return
    fi

    info "Installing zsh-autocomplete..."
    mkdir -p "$HOME/.config/zsh"
    git clone --depth=1 https://github.com/marlonrichert/zsh-autocomplete.git "$zsh_ac_dir"
    ok "zsh-autocomplete installed."
}

# ──── Set up Zsh config ──────────────────────────────────────────────────────
setup_zsh() {
    info "Setting up Zsh configuration..."

    backup_file "$HOME/.zshrc"
    backup_file "$HOME/.p10k.zsh"

    ln -sf "$DOTFILES_DIR/zsh/zshrc" "$HOME/.zshrc"
    ln -sf "$DOTFILES_DIR/zsh/p10k.zsh" "$HOME/.p10k.zsh"

    ok "Zsh configuration linked."
}

# ──── Set up Vim config ──────────────────────────────────────────────────────
setup_vim() {
    info "Setting up Vim configuration..."

    backup_file "$HOME/.vimrc"

    ln -sf "$DOTFILES_DIR/vim/vimrc" "$HOME/.vimrc"

    ok "Vim configuration linked."
}

# ──── Set up Neovim config ───────────────────────────────────────────────────
setup_nvim() {
    local nvim_config="$HOME/.config/nvim"

    info "Setting up Neovim (NvChad) configuration..."

    if [[ -d "$nvim_config" ]]; then
        backup_file "$nvim_config"
        rm -rf "$nvim_config"
    fi

    mkdir -p "$HOME/.config"

    # Symlink the entire nvim config directory
    ln -sf "$DOTFILES_DIR/nvim" "$nvim_config"

    ok "Neovim configuration linked."
    info "On first launch, Neovim will bootstrap lazy.nvim and install all plugins."
    info "Run :MasonInstallAll after first launch to install LSP servers."
}

# ──── Install NVM (for Node.js, needed by some LSP servers) ──────────────────
install_nvm() {
    if [[ -d "$HOME/.nvm" ]]; then
        ok "NVM already installed."
        return
    fi

    info "Installing NVM..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash

    # Source nvm for current session
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

    info "Installing latest LTS Node.js..."
    nvm install --lts
    ok "NVM and Node.js installed."
}

# ──── Change default shell to Zsh ────────────────────────────────────────────
set_default_shell() {
    local current_shell
    current_shell=$(basename "$SHELL")

    if [[ "$current_shell" == "zsh" ]]; then
        ok "Default shell is already zsh."
        return
    fi

    local zsh_path
    zsh_path=$(command -v zsh)

    if [[ -z "$zsh_path" ]]; then
        warn "zsh not found in PATH. Cannot set as default shell."
        return
    fi

    # Ensure zsh is in /etc/shells
    if ! grep -qxF "$zsh_path" /etc/shells 2>/dev/null; then
        info "Adding $zsh_path to /etc/shells..."
        echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
    fi

    info "Changing default shell to zsh..."
    if chsh -s "$zsh_path"; then
        ok "Default shell changed to zsh. Log out and back in for it to take effect."
    else
        warn "Could not change default shell. Run manually: chsh -s $zsh_path"
    fi
}

# ──── Main ───────────────────────────────────────────────────────────────────
main() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║      myconf - Dotfiles Installer     ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"
    echo ""

    detect_pkg_manager
    install_packages
    install_ohmyzsh
    install_p10k
    install_zsh_autocomplete
    install_nvm
    setup_zsh
    setup_vim
    setup_nvim
    set_default_shell

    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║       Installation complete!         ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════╝${NC}"
    echo ""
    info "Backups saved to: $BACKUP_DIR"
    info "Next steps:"
    info "  1. Log out and back in (or run 'zsh') for shell changes"
    info "  2. Open nvim - plugins will auto-install on first launch"
    info "  3. Run :MasonInstallAll in nvim to install LSP servers"
    info "  4. Run 'p10k configure' if you want to reconfigure your prompt"
    echo ""
}

main "$@"
