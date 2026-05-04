# Arch Hyprland Dotfiles

Personal Arch Linux dotfiles for a Hyprland-based Wayland desktop. This setup focuses on a keyboard-driven workflow with Hyprland, Waybar, Rofi, pywal-based colors, bundled wallpapers, custom fonts, notification styling, and an SDDM login theme.

The repository is designed to be installed by symlinking its configuration directories into the expected user and system locations. Read the installation notes before running the script because it enables services and writes links under `/etc` and `/usr`.

## What Is Included

| Area | Components |
| --- | --- |
| Window manager | Hyprland, Hyprlock, Hypridle, XDG desktop portal setup |
| Bar and launcher | Waybar, Rofi app/search/wallpaper menus, power menu files |
| Wallpaper and colors | Wallpaper collection, `pywal16`, pywal templates, Waybar/GTK/Rofi/Kitty/Spicetify color outputs |
| Notifications | SwayNC configuration and Mako color update scripts |
| Terminal and shell | Kitty, Fish, Starship package, Ranger |
| Media and apps | CAVA, Spotify/Spicetify, playerctl controls |
| Login screen | SDDM `sugar-candy` theme and `/etc/sddm.conf` |
| Fonts | JetBrains Mono and Cartograph CF Nerd Font files |

## Repository Layout

| Path | Purpose |
| --- | --- |
| `install.sh` | Installs packages, creates symlinks, enables services, and triggers wallpaper initialization. |
| `.config/hypr/` | Hyprland, Hyprlock, Hypridle, generated colors, and session scripts. |
| `.config/waybar/` | Waybar configs, CSS, modules, and helper scripts. |
| `.config/rofi/` | Rofi global config, launcher theme, wallpaper picker, emoji picker, web search, and power menu files. |
| `.config/wal/` | pywal templates, post-run hook, and selection color helpers. |
| `.config/swaync/` | SwayNC notification center config and theme files. |
| `.config/mako/` | Mako notification config and color update scripts. |
| `.config/kitty/` | Kitty terminal theme/config. |
| `.config/fish/` | Fish shell startup files and variables. |
| `.config/ranger/` | Ranger file manager config, rifle rules, and preview scope script. |
| `.config/spicetify/` | Spotify theming and Lyrics Plus custom app files. |
| `Wallpapers/` | Wallpaper library used by the wallpaper scripts. |
| `.fonts/` | User font files symlinked to `~/.local/share/fonts`. |
| `usr/local/share/fonts/` | System font files symlinked into `/usr/local/share/fonts`. |
| `usr/share/sddm/themes/sugar-candy/` | Bundled Sugar Candy SDDM theme. |
| `etc/sddm.conf` | SDDM theme selection. |

## Requirements
n- **Spotify & Spicetify**: Spicetify is highly dependent on the Spotify client version. This dotfiles repo uses a locked version of Spotify (1.2.79.427-2) to ensure stability. The installer script will prompt to install and lock this version for you.

This setup targets an Arch-based Linux system.

You need:

- A user account with `sudo` access.
- Network access for `pacman`, AUR packages, and `paru` bootstrap if `paru` is not already installed.
- A Wayland-capable graphics stack.
- Hyprland-compatible hardware and drivers.
- Hyprland and SDDM available on the system. The current package list enables SDDM and installs Hyprland-adjacent tools, but it does not explicitly install the `hyprland` or `sddm` packages.
- Enough comfort with shell commands to inspect and adjust personal dotfiles.

The installer uses `paru` for both official repository packages and AUR packages. If `paru` is missing, `install.sh` installs `base-devel` and `git`, clones the AUR `paru` package, and builds it with `makepkg`.

Some configured commands are not installed by the current package list. Review the troubleshooting section if a binding or startup script fails after installation.

## Installation

Clone the repository:

```sh
git clone <repo-url> ~/arch_dotfiles
cd ~/arch_dotfiles
```

Inspect what the installer would do:

```sh
./install.sh --dry-run
```

Run the installer:

```sh
./install.sh
```

The installer performs these actions:

1. Checks for `paru` and installs it if needed.
2. Installs the package list declared in `install.sh`.
3. Symlinks every top-level directory in `.config/` into `~/.config/`.
4. Symlinks `Wallpapers/` to `~/Pictures/Wallpapers`.
5. Symlinks `.fonts/` to `~/.local/share/fonts`.
6. Symlinks files from `etc/` into `/etc/` using `sudo`.
7. Symlinks bundled system fonts into `/usr/local/share/fonts/` using `sudo`.
8. Symlinks the Sugar Candy SDDM theme into `/usr/share/sddm/themes/sugar-candy` using `sudo`.
9. Enables `sddm.service` and `bluetooth.service`.
10. Runs the wallpaper initialization script if it is available.

Existing files are not deleted directly. If a target path already exists and is not the expected symlink, the installer moves it into a timestamped backup directory under:

```text
~/.config_backup/YYYYMMDD_HHMMSS/
```

## After Installation

Refresh the font cache:

```sh
fc-cache -fv
```

Reboot or start SDDM:

```sh
sudo systemctl start sddm.service
```

Select a Hyprland session at the login screen. On login, Hyprland starts the wallpaper script, Waybar, XDG portal setup, startup script, KDE polkit authentication agent, clipboard watchers, and Firefox.

You can reload Hyprland after editing the config:

```sh
hyprctl reload
```

## Daily Usage

The main modifier is `SUPER`.

| Binding | Action |
| --- | --- |
| `SUPER + Return` | Open Kitty. |
| `SUPER + Shift + Return` | Open Kitty running Ranger. |
| `SUPER + Shift + Space` | Toggle floating mode. |
| `SUPER + Space` | Open the web search Rofi script. |
| `SUPER + .` | Open the emoji Rofi script. |
| `SUPER + D` | Open the Rofi launcher. |
| `SUPER + W` | Open the wallpaper picker. |
| `SUPER + X` | Open the power menu. |
| `SUPER + V` | Open clipboard history with `cliphist` and Rofi. |
| `SUPER + Q` or `SUPER + Shift + Q` | Kill the active window. |
| `SUPER + F` | Toggle fullscreen. |
| `SUPER + Shift + R` | Reload Hyprland. |
| `SUPER + U` | Open Pavucontrol. |
| `SUPER + Arrow` | Move focus. |
| `SUPER + 1..0` | Switch workspaces 1 through 10. |
| `SUPER + Ctrl + 1..0` | Move the active window to workspace 1 through 10. |
| `SUPER + Shift + 1..0` | Move the active window silently to workspace 1 through 10. |
| `SUPER + Mouse wheel` | Cycle existing workspaces. |
| `SUPER + Left mouse drag` | Move a window. |
| `SUPER + Right mouse drag` | Resize a window. |
| `Print` | Copy and save a selected screenshot area. |
| `SUPER + Print` | Copy and save the current output. |
| `SUPER + Shift + Print` | Copy and save the active window. |
| Brightness keys | Increase or decrease brightness through `.config/hypr/scripts/brightness`. |
| Volume keys | Increase or decrease volume through `.config/hypr/scripts/volume`. |

Screenshots are saved to:

```text
/home/notlath/Pictures/Screenshots/
```

Change this path in `.config/hypr/hyprland.conf` if you install these dotfiles for a different username.

## Workspace Rules

Hyprland assigns common applications to fixed workspaces:

| Workspace | Applications |
| --- | --- |
| 1 | Kitty |
| 2 | Code, Code Insiders, Antigravity |
| 3 | Brave Browser, CAVA windows |
| 4 | Notion |
| 5 | Thunar |
| 6 | Discord, Telegram |
| 7 | Spotify |

## Theming And Wallpapers

The wallpaper and color workflow is built around pywal templates.

On Hyprland startup, `.config/hypr/scripts/initWallpaper`:

1. Starts the wallpaper daemon.
2. Restores the last pywal wallpaper if one is cached.
3. Restores pywal colors in light or dark mode.
4. Updates Firefox pywal integration with `pywalfox`.
5. Updates Discord and Telegram pywal integrations.
6. Copies generated Hyprland colors into `.config/hypr/colors-hyprland.conf`.
7. Reloads Waybar and SwayNC.
8. Runs Mako and Spicetify color update scripts.

The wallpaper picker is `.config/rofi/scripts/wallpaper`. It lets you choose a file from `~/Wallpapers`, applies it, regenerates pywal colors, and updates related apps.

The pywal templates in `.config/wal/templates/` generate colors for:

- Hyprland
- Waybar
- Rofi
- GTK
- Kitty
- CAVA
- Spicetify
- VS Code
- shell color files

There is also a Waybar theme toggle script at `.config/waybar/scripts/theme.sh`. It expects `matugen` and a current wallpaper path at `~/.cache/current_wallpaper`. `matugen` is not installed by `install.sh`, so install it separately or keep using the pywal workflow.

## Component Reference

### Hyprland

Main files:

- `.config/hypr/hyprland.conf`
- `.config/hypr/hypridle.conf`
- `.config/hypr/hyprlock.conf`
- `.config/hypr/colors-hyprland.conf`
- `.config/hypr/scripts/`

Hyprland uses the `dwindle` layout, 3px inner gaps, 6px outer gaps, rounded windows, blur, active and inactive opacity, and pywal-sourced border colors.

Hypridle is configured to:

- Dim the screen after 2.5 minutes.
- Turn off keyboard backlight after 2.5 minutes.
- Lock after 5 minutes.
- Turn off the display after 5.5 minutes.
- Suspend after 30 minutes.

Hyprlock uses a centered time/date layout with an image and password field. Its background currently points to:

```text
/usr/share/wallpapers/garuda-wallpapers/Garuda-TilliDie-cube-105.png
```

Change this in `.config/hypr/hyprlock.conf` if that wallpaper does not exist on your system.

### Waybar

Main files:

- `.config/waybar/config.json`
- `.config/waybar/style.css`
- `.config/waybar/scripts/`
- `.config/waybar/colors-waybar.css`

The active startup script launches Waybar with `config.json` and `style.css`. It watches the config, stylesheet, and generated pywal color file with `inotifywait`, then restarts Waybar when they change.

Configured modules include launcher, CPU, memory, Spotify, battery, Hyprland workspaces, tray, SwayNC, theme toggle, wallpaper controls, Bluetooth, network, pulseaudio, backlight, clock, and power menu.

There is also a second Waybar config at `.config/waybar/config`. It appears to be an alternate layout and is not the one used by `.config/hypr/scripts/initWaybar`.

### Rofi

Main files:

- `.config/rofi/config.rasi`
- `.config/rofi/launchers/type-1/launcher.sh`
- `.config/rofi/scripts/websearch`
- `.config/rofi/scripts/emoji`
- `.config/rofi/scripts/wallpaper`
- `.config/rofi/powermenu/type-1/powermenu.sh`

The global Rofi config imports colors from:

```text
~/.cache/wal/colors-rofi-dark
```

That file is generated by pywal. If Rofi opens without expected colors, regenerate pywal colors by choosing a wallpaper or running pywal manually.

### Notifications

SwayNC is configured in `.config/swaync/` and is integrated with Waybar through `swaync-client`. Mako also has a config and color update scripts under `.config/mako/`.

The wallpaper scripts reload SwayNC and source the Mako color update script after pywal changes.

### Terminal, Shell, And File Manager

Kitty is configured under `.config/kitty/`.

Fish is configured under `.config/fish/`. The installer also installs `starship`, but review `config.fish` before assuming a specific prompt behavior.

Ranger is configured under `.config/ranger/`, including `rc.conf`, `rifle.conf`, and `scope.sh`.

### SDDM

`etc/sddm.conf` sets:

```ini
[Theme]
Current=sugar-candy
```

The bundled Sugar Candy theme is linked into:

```text
/usr/share/sddm/themes/sugar-candy
```

The theme uses `Backgrounds/astronaut_sitting.png`, a left-positioned login form, partial blur, the Cartograph CF Nerd Font, and a `Welcome!` header.

### Fonts

The repo includes JetBrains Mono and Cartograph CF Nerd Font files. User fonts are linked to `~/.local/share/fonts`; system font files are linked into `/usr/local/share/fonts`.

Run this after installation or after changing fonts:

```sh
fc-cache -fv
```

## Customization Guides

### Change Monitor Behavior

Edit the monitor line in `.config/hypr/hyprland.conf`:

```text
monitor = ,highres,auto,1
```

Set an explicit monitor name, resolution, refresh rate, position, and scale if your display needs a fixed setup.

### Change Default Applications

Edit these bindings and startup commands in `.config/hypr/hyprland.conf`:

- Terminal: `kitty`
- Browser startup: `firefox`
- Editor binding: `code-insiders`
- File manager bindings: `thunar` and `kitty ranger`
- Audio control: `pavucontrol`

Also review `.config/hypr/hyprstart`, which exports preferred terminal, browser, mail client, and editor values.

### Change Wallpapers

Add or remove files in `Wallpapers/`. The installer links this directory to:

```text
~/Pictures/Wallpapers
```

Some scripts use `~/Wallpapers` while the installer links to `~/Pictures/Wallpapers`. If the wallpaper picker cannot find your wallpapers, either update the scripts or create a compatibility symlink:

```sh
ln -s ~/Pictures/Wallpapers ~/Wallpapers
```

### Change Keybindings

Edit the `bind =` entries in `.config/hypr/hyprland.conf`, then reload Hyprland:

```sh
hyprctl reload
```

### Change Waybar Modules

Edit `.config/waybar/config.json` and `.config/waybar/style.css`. The `initWaybar` script should restart Waybar automatically when those files change.

### Change The SDDM Theme

Edit `etc/sddm.conf` before installation or `/etc/sddm.conf` after installation:

```ini
[Theme]
Current=sugar-candy
```

To customize the bundled Sugar Candy theme, edit:

```text
usr/share/sddm/themes/sugar-candy/theme.conf
```

If already installed, this path is symlinked to `/usr/share/sddm/themes/sugar-candy/theme.conf`.

## Troubleshooting

### Wallpaper Daemon Does Not Start

The package list installs `swww`, but the wallpaper scripts call `awww-daemon` and `awww`. If wallpapers do not apply, either install the wallpaper tool expected by the scripts or update the scripts to use `swww-daemon` and `swww img`.

Files to check:

- `.config/hypr/scripts/initWallpaper`
- `.config/rofi/scripts/wallpaper`

### Rofi Launcher Or Power Menu Does Not Open

Some bindings point to wrapper paths that are not present:

- `~/.config/rofi/scripts/launcher`
- `~/.config/rofi/scripts/powermenu`

The available files are:

- `~/.config/rofi/launchers/type-1/launcher.sh`
- `~/.config/rofi/powermenu/type-1/powermenu.sh`

Update the Hyprland and Waybar commands, or add wrapper scripts in `.config/rofi/scripts/`.

### Hard-Coded Username Paths

Several commands use `/home/notlath` directly, especially screenshot and Spicetify commands in `.config/hypr/hyprland.conf`. Replace those paths if the repo is installed under another username.

Search for hard-coded paths:

```sh
rg "/home/notlath" .
```

### A Command Is Missing

The configs reference some commands that are not installed by the current `PACKAGES` array in `install.sh`. Depending on which workflows you use, you may need to install or replace:

- `hyprland`
- `sddm`
- `awww` or update scripts to `swww`
- `cliphist`
- `pywalfox`
- `walogram`
- `matugen`
- `wofi`
- `nwg-drawer`
- `nwgbar`
- `nm-connection-editor`
- `foot`
- `thunar`
- `brave-browser`
- `code-insiders`
- `notion-app-enhanced`
- `discord`
- `telegram-desktop`
- `spotify`

Search the configs before a clean install:

```sh
rg "exec|command -v|pgrep|killall" .config
```

### Waybar Does Not Reload Colors

Check that pywal generated this file:

```text
~/.cache/wal/colors-waybar.css
```

Then restart Waybar:

```sh
killall waybar
~/.config/hypr/scripts/initWaybar
```

### Rofi Has Missing Or Broken Colors

Regenerate pywal colors from a wallpaper:

```sh
wal -i ~/Pictures/Wallpapers/<image>
```

Then reopen Rofi.

### SDDM Theme Does Not Load

Verify the symlink and config:

```sh
ls -l /usr/share/sddm/themes/sugar-candy
cat /etc/sddm.conf
```

The SDDM theme also expects its font and background assets to be readable by the system greeter.

### Package Installation Fails

Run the installer again after updating the system:

```sh
sudo pacman -Syu
./install.sh
```

If an AUR package fails, install or fix that package separately with `paru`, then rerun the installer.

## Maintenance

Update packages:

```sh
paru -Syu
```

Check what files are symlinked:

```sh
ls -l ~/.config
ls -l ~/Pictures/Wallpapers
ls -l ~/.local/share/fonts
```

Restore a previous config from an installer backup:

```sh
ls ~/.config_backup
```

Then copy the needed file or directory from the relevant timestamped backup.

Check script permissions if a helper does not run:

```sh
find .config -maxdepth 5 -type f -path "*/scripts/*" -print
```

Make executable scripts executable where needed:

```sh
chmod +x ~/.config/hypr/scripts/*
chmod +x ~/.config/waybar/scripts/*
chmod +x ~/.config/rofi/scripts/*
```

## Credits

This repository includes a bundled copy of the Sugar Candy SDDM theme under `usr/share/sddm/themes/sugar-candy/`. See that directory's `README.md`, `AUTHORS`, `CHANGELOG.md`, and `COPYING` files for upstream theme information.

All other configuration in this repository is personal dotfiles configuration for this Arch Hyprland setup.
