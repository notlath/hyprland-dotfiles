#!/bin/bash
# wallpaper.sh - Set random wallpaper with Matugen theming

export PATH="${PATH}:${HOME}/.local/bin/"

DIR=$HOME/Wallpapers
PICS=($(ls ${DIR}))
RANDOMPICS=${PICS[ $RANDOM % ${#PICS[@]} ]}

if [[ $(pidof swww) ]]; then
  pkill swww
fi

swww img ${DIR}/${RANDOMPICS} --transition-type grow --transition-fps 60 --transition-duration 0.5 --transition-bezier 0.65,0,0.35,1 --transition-pos 0.794,0.972 --transition-step 1

sleep 1.25

WALLPAPER_PATH="${DIR}/${RANDOMPICS}"

# Save current wallpaper path for matugen
echo "$WALLPAPER_PATH" > ~/.cache/current_wallpaper

# Run matugen to generate theme colors
if command -v matugen &>/dev/null; then
    matugen -i "$WALLPAPER_PATH" --theme auto
fi

# Reload swaync to apply new colors
swaync-client -rs >/dev/null 2>&1 || true

# Reload waybar to apply new colors
killall -SIGUSR2 waybar 2>/dev/null || true

# Note: Spicetify theming with matugen requires separate configuration
# See: https://github.com/KAGEYAM4/matugen-themes for Spicetify integration

notify-send "Wallpaper Changed" "Theme colors updated via Matugen"