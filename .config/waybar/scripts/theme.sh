#!/bin/bash
# theme.sh - Toggle light/dark mode with Matugen theming

export PATH="${PATH}:${HOME}/.local/bin/"

# Get current wallpaper path
if [[ -f "${HOME}/.cache/current_wallpaper" ]]; then
    CURRENTIMG=$(cat "${HOME}/.cache/current_wallpaper")
else
    notify-send "Error" "No wallpaper set. Please set a wallpaper first."
    exit 1
fi

if [[ ! -f "$CURRENTIMG" ]]; then
    notify-send "Error" "Wallpaper file not found: $CURRENTIMG"
    exit 1
fi

MODE_FILE="${HOME}/.cache/matugen/theme_mode"

# Read current mode or default to dark
if [[ -f "$MODE_FILE" ]]; then
    CURRENT_MODE=$(cat "$MODE_FILE")
else
    mkdir -p "${HOME}/.cache/matugen"
    echo "dark" > "$MODE_FILE"
    CURRENT_MODE="dark"
fi

# Toggle mode
if [[ "$CURRENT_MODE" = "dark" ]]; then
    NEW_MODE="light"
    notify-send "Switching to Light Mode" "Applying light theme..."
else
    NEW_MODE="dark"
    notify-send "Switching to Dark Mode" "Applying dark theme..."
fi

# Save new mode
echo "$NEW_MODE" > "$MODE_FILE"

# Run matugen with the new mode
if command -v matugen &>/dev/null; then
    matugen -i "$CURRENTIMG" --theme "$NEW_MODE"
fi

# Reload swaync to apply new colors
swaync-client -rs >/dev/null 2>&1 || true

# Reload waybar to apply new colors
killall -SIGUSR2 waybar 2>/dev/null || true

# Note: App theming (Spotify, Discord, etc.) with matugen requires
# separate configuration. See: https://github.com/KAGEYAM4/matugen-themes

if [[ "$NEW_MODE" = "light" ]]; then
    notify-send "Light Mode Activated" "Theme changed successfully!"
else
    notify-send "Dark Mode Activated" "Theme changed successfully!"
fi