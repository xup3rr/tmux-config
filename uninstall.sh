#!/usr/bin/env bash

set -euo pipefail

# ─── Config ───────────────────────────────────────────────────────────────────
TMUX_DIR="$HOME/.tmux"
TMUX_CONF="$HOME/.tmux.conf"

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

# ─── Confirmation ─────────────────────────────────────────────────────────────
confirm() {
    local prompt="$1"
    local response
    printf "${YELLOW}%s [y/N]: ${NC}" "$prompt"
    read -r response
    case "$response" in
        [yY][eE][sS]|[yY]) return 0 ;;
        *) return 1 ;;
    esac
}

# ─── Main ─────────────────────────────────────────────────────────────────────
main() {
    echo ""
    info "Tmux config uninstaller"
    echo ""

    if [ ! -d "$TMUX_DIR" ] && [ ! -e "$TMUX_CONF" ] && [ ! -L "$TMUX_CONF" ]; then
        warn "Nothing to uninstall — neither $TMUX_DIR nor $TMUX_CONF exist."
        exit 0
    fi

    info "This will remove the following:"
    [ -d "$TMUX_DIR" ] && echo "  • $TMUX_DIR (tmux config directory + plugins)"
    ([ -e "$TMUX_CONF" ] || [ -L "$TMUX_CONF" ]) && echo "  • $TMUX_CONF"
    echo ""

    if ! confirm "Are you sure you want to uninstall?"; then
        info "Aborted. Nothing was changed."
        exit 0
    fi

    echo ""

    # Kill running tmux server to avoid stale references
    if command -v tmux &>/dev/null && tmux list-sessions &>/dev/null 2>&1; then
        if confirm "A tmux server is running. Kill it before uninstalling?"; then
            tmux kill-server
            ok "Tmux server killed."
        else
            warn "Proceeding without killing tmux — you may see errors in active sessions."
        fi
    fi

    # Remove ~/.tmux.conf
    if [ -e "$TMUX_CONF" ] || [ -L "$TMUX_CONF" ]; then
        rm -f "$TMUX_CONF"
        ok "Removed $TMUX_CONF"
    fi

    # Remove ~/.tmux directory
    if [ -d "$TMUX_DIR" ]; then
        rm -rf "$TMUX_DIR"
        ok "Removed $TMUX_DIR"
    fi

    # Restore backups if any exist
    latest_conf_backup=$(ls -1t "${TMUX_CONF}.backup."* 2>/dev/null | head -n1 || true)
    latest_dir_backup=$(ls -1td "${TMUX_DIR}.backup."* 2>/dev/null | head -n1 || true)

    if [ -n "$latest_conf_backup" ] || [ -n "$latest_dir_backup" ]; then
        echo ""
        info "Found previous backups:"
        [ -n "$latest_dir_backup" ] && echo "  • $latest_dir_backup"
        [ -n "$latest_conf_backup" ] && echo "  • $latest_conf_backup"

        if confirm "Restore the most recent backup?"; then
            if [ -n "$latest_dir_backup" ]; then
                mv "$latest_dir_backup" "$TMUX_DIR"
                ok "Restored $TMUX_DIR from backup."
            fi
            if [ -n "$latest_conf_backup" ]; then
                mv "$latest_conf_backup" "$TMUX_CONF"
                ok "Restored $TMUX_CONF from backup."
            fi
        else
            info "Backups left in place. You can restore or delete them manually."
        fi
    fi

    echo ""
    ok "Uninstall complete! 🧹"
    echo ""
}

main "$@"