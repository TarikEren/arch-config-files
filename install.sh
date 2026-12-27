#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# target (relative to $HOME) -> managed paths
TARGETS=(
    ".config/btop" ".config/hypr" ".config/kitty" ".config/nvim"
    ".config/quickshell" ".config/swaync" ".config/walker" ".config/waybar"
    ".config/themes" ".config/tinted-theming"
    ".bashrc" ".tmux.conf" ".vimrc"
)

info() { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }

backup_if_needed() {
    local rel="$1"
    local dest="$HOME/$rel"
    local src="$SCRIPT_DIR/$rel"

    # Nothing to stow for this target, or nothing in the way
    [ -e "$src" ] || return 0
    [ -e "$dest" ] || [ -L "$dest" ] || return 0

    if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(realpath -m "$src")" ]; then
        # Stow only recognises relative links as its own, so let it recreate absolute ones
        if [[ "$(readlink "$dest")" = /* ]]; then
            info "$rel is an absolute link. Relinking..."
            rm "$dest"
            return 0
        fi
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
# Without this, stow would link the whole ~/.config into the repo on a fresh system
mkdir -p "$HOME/.config"
for t in "${TARGETS[@]}"; do
    backup_if_needed "$t"
done

stow -d "$SCRIPT_DIR" -t "$HOME" .
info "Stowed configs"

# Tinty only looks for own themes in its data directory
TINTY_SCHEMES="$HOME/.local/share/tinted-theming/tinty/custom-schemes"
if [ ! -e "$TINTY_SCHEMES" ]; then
    mkdir -p "$(dirname "$TINTY_SCHEMES")"
    ln -sfn "$HOME/.config/themes" "$TINTY_SCHEMES"
    info "Linked own themes for tinty"
fi

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    info "Reloading Hyprland..."
    hyprctl reload &>/dev/null || warn "hyprctl reload failed"
fi

info "Installation done."
