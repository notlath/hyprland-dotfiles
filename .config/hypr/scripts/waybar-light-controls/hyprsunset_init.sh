#!/bin/bash
# Auto-starts hyprsunset with saved values
# Add to hyprland.conf: exec-once = ~/.config/hypr/scripts/waybar-light-controls/hyprsunset_init.sh

mkdir -p "$HOME/.config/hyprsunset"

# Load saved gamma (brightness) if exists
if [ -f "$HOME/.config/hyprsunset/gamma.conf" ]; then
    gamma=$(cat "$HOME/.config/hyprsunset/gamma.conf")
    hyprctl hyprsunset gamma "$gamma" 2>/dev/null
fi

# Load saved temperature if exists
if [ -f "$HOME/.config/hyprsunset/temperature.conf" ]; then
    temp=$(cat "$HOME/.config/hyprsunset/temperature.conf")
    hyprctl hyprsunset temperature "$temp" 2>/dev/null
fi
