#!/usr/bin/env bash
# Run by tinty after a theme is applied. Writes the colours for each app to
# ~/.local/state/themes and reloads the running ones.
set -euo pipefail

OUT="$HOME/.local/state/themes"

# base 0D -> 7fbbb3
base() {
    local name="TINTY_SCHEME_PALETTE_BASE$1_HEX"
    local r="${name}_R" g="${name}_G" b="${name}_B"
    printf '%s%s%s' "${!r}" "${!g}" "${!b}"
}

# reload <program> <signal>: asks the running ones to reload. A program that is still
# starting doesn't handle the signal yet and would be killed by it, so skip those.
# They read the new colours anyway.
reload() {
    local pid key value mask bit
    bit=$(($(kill -l "$2") - 1))
    for pid in $(pgrep -u "$USER" -x "$1"); do
        mask=0
        while read -r key value; do
            case "$key" in SigBlk: | SigCgt:) mask=$((mask | 16#$value)) ;; esac
        done 2>/dev/null <"/proc/$pid/status" || continue
        if ((mask >> bit & 1)); then
            kill -s "$2" "$pid" 2>/dev/null || true
        fi
    done
}

mkdir -p "$OUT"

# Quickshell. Watches the file by itself, so swap in the finished file
{
    # Not TINTY_SCHEME_ID, which is made from the theme's name instead of its file name
    printf '{\n    "scheme": "%s"' "$(tinty current)"
    for i in 00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F; do
        printf ',\n    "base%s": "#%s"' "$i" "$(base "$i")"
    done
    printf '\n}\n'
} >"$OUT/quickshell.json.tmp"
mv "$OUT/quickshell.json.tmp" "$OUT/quickshell.json"

# Kitty. Reloads its config on SIGUSR1
cat >"$OUT/kitty.conf" <<EOF
background #$(base 00)
foreground #$(base 05)
cursor #$(base 05)
cursor_text_color #$(base 00)
selection_background #$(base 02)
selection_foreground #$(base 05)
url_color #$(base 0D)
active_border_color #$(base 0D)
inactive_border_color #$(base 02)

color0 #$(base 01)
color1 #$(base 08)
color2 #$(base 0B)
color3 #$(base 0A)
color4 #$(base 0D)
color5 #$(base 0E)
color6 #$(base 0C)
color7 #$(base 05)
color8 #$(base 03)
color9 #$(base 08)
color10 #$(base 0B)
color11 #$(base 0A)
color12 #$(base 0D)
color13 #$(base 0E)
color14 #$(base 0C)
color15 #$(base 07)
EOF
reload kitty USR1

# Btop. Reloads its config and theme on SIGUSR2
{
    # theme <base> <name>...
    theme() {
        local color name
        color="$(base "$1")"
        shift
        for name in "$@"; do
            printf 'theme[%s]="#%s"\n' "$name" "$color"
        done
    }
    theme 00 main_bg
    theme 02 meter_bg selected_bg cpu_box mem_box net_box proc_box div_line
    theme 03 inactive_fg
    theme 05 main_fg title graph_text
    theme 08 hi_fg
    theme 0A selected_fg
    theme 0B proc_misc
    # Graphs, from good to bad
    theme 0B temp_start cpu_start used_start process_start free_end available_end
    theme 0A temp_mid cpu_mid used_mid process_mid free_mid available_mid
    theme 08 temp_end cpu_end used_end process_end free_start available_start
    # Graphs where a high value isn't bad
    theme 0D cached_start download_start
    theme 0C cached_mid download_mid
    theme 0B cached_end download_end
    theme 0E upload_start
    theme 09 upload_mid
    theme 0A upload_end
} >"$OUT/btop.theme"
reload btop USR2

# Neovim. lua/config/theme.lua reads it at startup and on SIGUSR1
{
    printf 'return {\n  scheme = "%s",\n  variant = "%s",\n  palette = {\n' "$(tinty current)" "$TINTY_SCHEME_VARIANT"
    for i in 00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F; do
        printf '    base%s = "#%s",\n' "$i" "$(base "$i")"
    done
    printf '  },\n}\n'
} >"$OUT/nvim.lua"
reload nvim USR1

# Swaync. Imported by its style.css
cat >"$OUT/swaync.css" <<EOF
:root {
    --cc-bg: #$(base 00);
    --noti-border-color: #$(base 02);
    --noti-bg: #$(base 01);
    --noti-bg-darker: #$(base 00);
    --noti-bg-hover: #$(base 02);
    --noti-bg-focus: #$(base 02);
    --noti-close-bg: #$(base 02);
    --noti-close-bg-hover: #$(base 03);
    --text-color: #$(base 05);
    --text-color-disabled: #$(base 03);
    --bg-selected: #$(base 02);
    --noti-critical: #$(base 08);
}
EOF
if pgrep -u "$USER" -x swaync >/dev/null; then
    timeout 5 swaync-client -rs >/dev/null || true
fi

# Hyprland. Only sets the borders, a full reload would also reset the monitors
cat >"$OUT/hyprland.lua" <<EOF
hl.config({
	general = {
		col = {
			active_border = "rgba($(base 0D)ee)",
			inactive_border = "rgba($(base 02)aa)",
		},
	},
})
EOF
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl eval "dofile(\"$OUT/hyprland.lua\")" >/dev/null || true
fi
