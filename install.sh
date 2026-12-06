#!/usr/bin/env bash
set -euo pipefail

CONFIG_ROOT="$HOME/.config"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# target (relative to $HOME) -> managed paths
TARGETS=(
    ".config/btop" ".config/hypr" ".config/kitty" ".config/nvim"
    ".config/swaync" ".config/walker" ".config/waybar"
    ".config/tmux.conf" ".vimrc"
)

info() { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }

backup_if_needed() {
    local rel="$1"
    local dest="$HOME/$rel"
    local src="$SCRIPT_DIR/$rel"

    [ -e "$dest" ] || [ -L "$dest" ] || return 0

    if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(realpath -m "$src")" ]; then
        info "$rel already stowed. Skipping..."
        return 0
    fi

    warn "$dest exists. Backing up to $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$dest" "$BACKUP_DIR/$rel"
}

if ! command -v stow &>/dev/null; then
    warn "stow not installed. Installing..."
    sudo pacman -S --needed stow
fi

info "Started installation"
for t in "${TARGETS[@]}"; do
    backup_if_needed "$t"
done

stow -d "$SCRIPT_DIR" -t "$HOME" .
info "Stowed configs"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    info "Reloading Hyprland..."
    hyprctl reload &>/dev/null || warn "hyprctl reload failed"
fi

info "Installation done."
