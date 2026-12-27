#!/usr/bin/bash

source $HOME/.config/waybar/scripts/utils.sh
source $HOME/.config/waybar/scripts/definitions.sh

CONNECTED=$(hyprctl monitors | grep 'Monitor' | awk '{print $2}')

# TODO: Add global parameters for the config
HYPRLAND_RATIO=1.5

if echo "$CONNECTED" | grep -q "HDMI-A-1"; then
    # External monitor is connected, disable laptop screen
    hyprctl eval 'hl.monitor({ output = "eDP-1", disabled = true })'

    # Ensure external monitor is on
    hyprctl eval "hl.monitor({ output = \"HDMI-A-1\", mode = \"preferred\", position = \"auto\", scale = $HYPRLAND_RATIO })"
else
    # External monitor disconnected, enable laptop screen
    hyprctl reload
fi
