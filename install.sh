#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Configurable variables
# ==============================================================================
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config_backup/$(date +%Y%m%d_%H%M%S)"

# ==============================================================================
# ANSI Colors
# ==============================================================================
GREEN="[0;32m"
YELLOW="[1;33m"
RED="[0;31m"
NC="[0m"

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
    echo -e "${YELLOW}⚠️ DRY RUN MODE: No actions will be executed.${NC}"
fi

# ==============================================================================
# Logging functions
# ==============================================================================
log_step() { echo -e "${YELLOW}==>${NC} $1"; }
log_success() { echo -e "${GREEN}✅${NC} $1"; }
log_skip() { echo -e "${YELLOW}⚠️${NC} $1"; }
log_error() { echo -e "${RED}❌${NC} $1"; >&2; }
die() { log_error "$1"; exit 1; }

# ==============================================================================
# Packages Array (Alphabetized and deduplicated)
# ==============================================================================
PACKAGES=(
    # Wayland / System
    bluez bluez-utils blueberry brightnessctl
    grim slurp grimblast swappy wl-clipboard wlroots
    xdg-desktop-portal xdg-desktop-portal-wlr xdg-user-dirs

    # Audio
    alsa-utils pamixer pavucontrol

    # Shell / Dev
    fish starship neovim ranger fastfetch
    nodejs npm bun-bin python python-pip ts-node jdk-openjdk llvm

    # Fonts
    inter-font noto-fonts-emoji ttf-jetbrains-mono-nerd

    # UI / Hyprland
    hyprlock swaync swww waybar rofi wlogout wtype nwg-look

    # Media / utils
    mpv playerctl imagemagick unzip inotify-tools tumbler

    # Theming (your requirement)
    python-colorthief python-pillow python-pywal16-git 
    pywal-discord-git wal-telegram-git
    whitesur-gtk-theme-git whitesur-icon-theme-git whitesur-cursor-theme-git
)

# ==============================================================================
# Core Functions
# ==============================================================================

setup_paru() {
    log_step "Checking for paru..."
    if command -v paru &> /dev/null; then
        log_success "paru is already installed."
        return
    fi

    log_step "Installing paru from AUR..."
    if [[ $DRY_RUN -eq 1 ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} sudo pacman -S --needed base-devel git"
        echo -e "  ${YELLOW}[DRY-RUN]${NC} git clone https://aur.archlinux.org/paru.git && makepkg -si"
        return
    fi

    sudo pacman -S --needed --noconfirm base-devel git || die "Failed to install dependencies for paru."
    local tmp_dir
    tmp_dir=$(mktemp -d)
    git clone https://aur.archlinux.org/paru.git "$tmp_dir/paru"
    (cd "$tmp_dir/paru" && makepkg -si --noconfirm) || die "Failed to compile paru."
    rm -rf "$tmp_dir"
    log_success "paru installed successfully."
}

install_packages() {
    log_step "Installing repository packages..."
    if [[ ${#PACKAGES[@]} -eq 0 ]]; then
        log_skip "No packages to install."
        return
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} paru -S --needed --noconfirm <${#PACKAGES[@]} packages>"
        return
    fi
    
    paru -S --needed --noconfirm "${PACKAGES[@]}" || die "Package installation failed."
    log_success "All packages installed or already present."
}

create_symlink() {
    local source_path="$1"
    local target_path="$2"
    local use_sudo="${3:-0}"

    if [[ ! -e "$source_path" ]]; then
        log_skip "Source $source_path does not exist, skipping."
        return
    fi

    local target_dir
    target_dir="$(dirname "$target_path")"
    
    if [[ $DRY_RUN -eq 1 ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} link $source_path -> $target_path"
        return
    fi

    # Determine command prefix
    local cmd_prefix=""
    if [[ "$use_sudo" -eq 1 ]]; then
        cmd_prefix="sudo "
    fi

    $cmd_prefix mkdir -p "$target_dir"

    # Check if target is already correctly symlinked
    local current_link=""
    if $cmd_prefix test -L "$target_path"; then
        current_link="$($cmd_prefix readlink "$target_path" || true)"
    fi

    if [[ "$current_link" == "$source_path" ]]; then
        log_success "Symlink already correct: $target_path"
        return
    fi

    # Target exists but is wrong (file, dir, or wrong symlink) -> Backup
    if $cmd_prefix test -e "$target_path" || $cmd_prefix test -L "$target_path"; then
        local target_relative_dir="$target_dir"
        # strip leading slash to avoid absolute path issues when appending to backup dir
        target_relative_dir="${target_relative_dir#/}"
        local specific_backup_dir="$BACKUP_DIR/$target_relative_dir"
        
        mkdir -p "$specific_backup_dir"
        
        local backup_file="$specific_backup_dir/$(basename "$target_path")_$(date +%s)"
        $cmd_prefix mv "$target_path" "$backup_file"
        log_skip "Backed up existing $(basename "$target_path") to configuration backup directory."
    fi

    $cmd_prefix ln -sf "$source_path" "$target_path"
    log_success "Linked $source_path -> $target_path"
}

link_all() {
    log_step "Symlinking user configurations to $XDG_CONFIG_HOME..."
    if [[ -d "$DOTFILES_DIR/.config" ]]; then
        for item in "$DOTFILES_DIR/.config"/*; do
            if [[ -e "$item" ]]; then
                create_symlink "$item" "$XDG_CONFIG_HOME/$(basename "$item")"
            fi
        done
    fi

    log_step "Symlinking wallpapers..."
    if [[ -d "$DOTFILES_DIR/Wallpapers" ]]; then
        create_symlink "$DOTFILES_DIR/Wallpapers" "$HOME/Pictures/Wallpapers"
    elif [[ -d "$DOTFILES_DIR/wallpapers" ]]; then
        create_symlink "$DOTFILES_DIR/wallpapers" "$HOME/Pictures/Wallpapers"
    fi

    log_step "Symlinking user fonts..."
    if [[ -d "$DOTFILES_DIR/.fonts" ]]; then
        create_symlink "$DOTFILES_DIR/.fonts" "$HOME/.local/share/fonts"
    fi

    log_step "Symlinking system-level configurations (/etc, /usr)..."
    if [[ -d "$DOTFILES_DIR/etc" ]]; then
        for item in "$DOTFILES_DIR/etc"/*; do
            if [[ -e "$item" ]]; then
                create_symlink "$item" "/etc/$(basename "$item")" 1
            fi
        done
    fi

    if [[ -d "$DOTFILES_DIR/usr" ]]; then
        if [[ -d "$DOTFILES_DIR/usr/local/share/fonts" ]]; then
            for item in "$DOTFILES_DIR/usr/local/share/fonts"/*; do
                if [[ -e "$item" ]]; then
                    create_symlink "$item" "/usr/local/share/fonts/$(basename "$item")" 1
                fi
            done
        fi
        
        if [[ -d "$DOTFILES_DIR/usr/share/sddm/themes/sugar-candy" ]]; then
            create_symlink "$DOTFILES_DIR/usr/share/sddm/themes/sugar-candy" "/usr/share/sddm/themes/sugar-candy" 1
        fi
    fi
}

enable_services() {
    log_step "Enabling system services..."
    if [[ $DRY_RUN -eq 1 ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} sudo systemctl enable sddm.service"
        echo -e "  ${YELLOW}[DRY-RUN]${NC} sudo systemctl enable bluetooth.service"
        return
    fi

    sudo systemctl enable sddm.service || log_error "Failed to enable sddm.service."
    sudo systemctl enable bluetooth.service || log_error "Failed to enable bluetooth.service."
    log_success "System services enabled."
}

post_install() {
    log_step "Running post-install scripts..."
    
    local wp_script=""
    if [[ -f "$XDG_CONFIG_HOME/hypr/scripts/initWallpaper" ]]; then
        wp_script="$XDG_CONFIG_HOME/hypr/scripts/initWallpaper"
    elif [[ -f "$XDG_CONFIG_HOME/hypr/scripts/wallpaper.sh" ]]; then
        wp_script="$XDG_CONFIG_HOME/hypr/scripts/wallpaper.sh"
    fi

    if [[ -n "$wp_script" ]]; then
        if [[ $DRY_RUN -eq 1 ]]; then
            echo -e "  ${YELLOW}[DRY-RUN]${NC} chmod +x $wp_script && $wp_script"
            return
        fi
        chmod +x "$wp_script"
        "$wp_script" || log_skip "Wallpaper initialization exited with a non-zero status. It may require Hyprland to be running."
        log_success "Wallpaper initialization script triggered."
    else
        log_skip "No wallpaper initialization script found."
    fi
}

setup_spotify() {
    log_step "Checking Spotify and Spicetify installation..."
    if [[ $DRY_RUN -eq 1 ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Install spotify 1.2.79.427-2 and spicetify-cli"
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Update /etc/pacman.conf to IgnorePkg = spotify"
        return
    fi

    read -p "Do you want to install and lock Spotify (v1.2.79) for Spicetify? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        log_step "Installing Spotify 1.2.79.427-2 from AUR..."
        local tmp_dir
        tmp_dir=$(mktemp -d)
        git clone https://aur.archlinux.org/spotify.git "$tmp_dir/spotify"
        (cd "$tmp_dir/spotify" && git checkout 3884784 && makepkg -si --noconfirm) || log_error "Failed to install specific Spotify version."
        rm -rf "$tmp_dir"
        
        log_step "Locking spotify in /etc/pacman.conf..."
        if ! grep -q "^IgnorePkg.*spotify" /etc/pacman.conf; then
            if grep -q "^#IgnorePkg" /etc/pacman.conf; then
                sudo sed -i 's/^#IgnorePkg.*/&\nIgnorePkg = spotify/' /etc/pacman.conf
            elif grep -q "^IgnorePkg" /etc/pacman.conf; then
                sudo sed -i 's/^IgnorePkg.*/& spotify/' /etc/pacman.conf
            else
                echo "IgnorePkg = spotify" | sudo tee -a /etc/pacman.conf > /dev/null
            fi
            log_success "Added spotify to IgnorePkg in /etc/pacman.conf"
        else
            log_success "spotify is already in IgnorePkg."
        fi
        
        log_step "Installing spicetify-cli from AUR..."
        paru -S --needed --noconfirm spicetify-cli || log_error "Failed to install spicetify-cli"
        
        log_step "Setting permissions for Spicetify..."
        sudo chmod a+wr /opt/spotify
        sudo chmod a+wr /opt/spotify/Apps -R
        log_success "Spotify/Spicetify setup complete."
    fi
}

main() {
    log_step "Starting Dotfiles Installation"
    
    setup_paru
    install_packages
    setup_spotify
    link_all
    enable_services
    post_install
    
    log_step "Installation Complete!"
}

main "$@"
