#!/usr/bin/env bash

set -euo pipefail

# ─── Config ───────────────────────────────────────────────────────────────────
REPO_URL="https://github.com/xup3rr/tmux-config.git"
TMUX_DIR="$HOME/.tmux"
TMUX_CONF="$HOME/.tmux.conf"
TPM_DIR="$TMUX_DIR/plugins/tpm"

# ─── Colors ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

info()  { printf "${CYAN}[info]${NC}  %s\n" "$*"; }
ok()    { printf "${GREEN}[ok]${NC}    %s\n" "$*"; }
warn()  { printf "${YELLOW}[warn]${NC}  %s\n" "$*"; }
err()   { printf "${RED}[error]${NC} %s\n" "$*" >&2; }

# ─── Pre-flight checks ───────────────────────────────────────────────────────
if ! command -v git &>/dev/null; then
    err "git is not installed. Please install git first."
    exit 1
fi

if ! command -v tmux &>/dev/null; then
    warn "tmux is not installed. The config will be cloned but you need tmux to use it."
    warn "  macOS:  brew install tmux"
    warn "  Ubuntu: sudo apt install tmux"
    warn "  Arch:   sudo pacman -S tmux"
fi

# ─── Backup existing config ──────────────────────────────────────────────────
backup_if_exists() {
    local target="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
        local backup="${target}.backup.$(date +%Y%m%d%H%M%S)"
        warn "Backing up existing $(basename "$target") → $backup"
        mv "$target" "$backup"
    fi
}

# ─── Main ─────────────────────────────────────────────────────────────────────
main() {
    echo ""
    info "Installing tmux configuration..."
    echo ""

    # 1. Back up any existing ~/.tmux and ~/.tmux.conf
    backup_if_exists "$TMUX_DIR"
    backup_if_exists "$TMUX_CONF"

    # 2. Clone the repo to ~/.tmux
    info "Cloning repository → $TMUX_DIR"
    git clone "$REPO_URL" "$TMUX_DIR"
    ok "Repository cloned."

    # 3. Symlink ~/.tmux.conf → ~/.tmux/tmux.conf
    info "Symlinking $TMUX_CONF → $TMUX_DIR/tmux.conf"
    ln -sf "$TMUX_DIR/tmux.conf" "$TMUX_CONF"
    ok "Symlinked $TMUX_CONF"

    # 4. Make helper scripts executable
    chmod +x "$TMUX_DIR/yank.sh" "$TMUX_DIR/renew_env.sh"
    ok "Made helper scripts executable."

    # 5. Install TPM (Tmux Plugin Manager)
    if [ ! -d "$TPM_DIR" ]; then
        info "Installing TPM (Tmux Plugin Manager)..."
        git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
        ok "TPM installed."
    else
        ok "TPM already present."
    fi

    # 6. Install plugins (only if tmux is available)
    if command -v tmux &>/dev/null; then
        info "Installing tmux plugins..."
        if "$TPM_DIR/bin/install_plugins" &>/dev/null; then
            ok "Plugins installed."
        else
            warn "Could not auto-install plugins."
            warn "Start tmux and press Ctrl+a Shift+I to install plugins manually."
        fi
    else
        warn "tmux not found — skipping plugin install."
        warn "After installing tmux, press Ctrl+a Shift+I inside a session to install plugins."
    fi

    # 7. Suggest optional dependencies based on OS
    echo ""
    ok "Installation complete! 🎉"
    echo ""
    info "Optional dependencies for full functionality:"
    echo ""

    case "$(uname -s)" in
        Darwin)
            info "macOS detected. Recommended extras:"
            echo "  brew install gawk coreutils"
            ;;
        Linux)
            info "Linux detected. Recommended extras:"
            missing_pkgs_apt=""
            missing_pkgs_pacman=""
            missing_pkgs_dnf=""

            if ! command -v xsel &>/dev/null && ! command -v xclip &>/dev/null; then
                warn "No clipboard tool found! Needed for copy/paste support."
                missing_pkgs_apt="$missing_pkgs_apt xsel"
                missing_pkgs_pacman="$missing_pkgs_pacman xsel"
                missing_pkgs_dnf="$missing_pkgs_dnf xsel"
            else
                ok "Clipboard tool found ($(command -v xsel || command -v xclip))."
            fi
            if ! command -v gawk &>/dev/null; then
                warn "gawk not found! Needed for network bandwidth and sysstat plugins."
                missing_pkgs_apt="$missing_pkgs_apt gawk"
                missing_pkgs_pacman="$missing_pkgs_pacman gawk"
                missing_pkgs_dnf="$missing_pkgs_dnf gawk"
            fi
            if ! command -v netstat &>/dev/null; then
                warn "netstat not found! Needed for network bandwidth plugin."
                missing_pkgs_apt="$missing_pkgs_apt net-tools"
                missing_pkgs_pacman="$missing_pkgs_pacman net-tools"
                missing_pkgs_dnf="$missing_pkgs_dnf net-tools"
            fi
            if ! command -v numfmt &>/dev/null; then
                warn "numfmt not found! Needed for network bandwidth plugin."
                missing_pkgs_apt="$missing_pkgs_apt coreutils"
                missing_pkgs_pacman="$missing_pkgs_pacman coreutils"
                missing_pkgs_dnf="$missing_pkgs_dnf coreutils"
            fi

            if [ -n "$missing_pkgs_apt" ]; then
                echo ""
                info "Install missing dependencies:"
                echo "  sudo apt install$missing_pkgs_apt        # (Debian/Ubuntu)"
                echo "  sudo pacman -S$missing_pkgs_pacman          # (Arch)"
                echo "  sudo dnf install$missing_pkgs_dnf        # (Fedora)"
            else
                ok "All optional dependencies are installed."
            fi
            ;;
        *)
            info "Optional: install gawk and a clipboard tool (xsel/xclip) for full support."
            ;;
    esac

    echo ""
    info "Start a new tmux session:"
    echo "  tmux new -s main"
    echo ""
}

main "$@"