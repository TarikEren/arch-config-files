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
pkill -USR1 -u "$USER" -x kitty || true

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
