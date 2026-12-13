
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# DOTFILE INSTALLER
# ==========================================

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
LOCAL_BIN="$HOME/.local/bin"

BACKUP_DIR="$HOME/.config/dotfile-backups/$(date +%Y%m%d-%H%M%S)"

# ==========================================
# COLORS
# ==========================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

success() {
    echo -e "${GREEN}[SUCCESS]${RESET} $1"
}

info() {
    echo -e "${BLUE}[INFO]${RESET} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${RESET} $1"
}

error() {
    echo -e "${RED}[ERROR]${RESET} $1"
}

# ==========================================
# BACKUP
# ==========================================

backup_existing() {
    local target="$1"

    mkdir -p "$BACKUP_DIR"

    mv -- "$target" "$BACKUP_DIR/"
    success "Backed up: $target"
}

# ==========================================
# SYMLINK
# ==========================================

create_link() {
    local source="$1"
    local target="$2"

    if [[ ! -e "$source" ]]; then
        warning "Source not found: $source"
        return 0
    fi

    mkdir -p "$(dirname "$target")"

    # Already linked correctly
    if [[ -L "$target" ]] &&
       [[ "$(readlink -f "$target")" == "$(readlink -f "$source")" ]]; then
        success "Already linked: $target"
        return 0
    fi

    # Back up existing configuration
    if [[ -e "$target" || -L "$target" ]]; then
        backup_existing "$target"
    fi

    ln -s "$source" "$target"

    success "Linked: $target"
}

# ==========================================
# HEADER
# ==========================================

echo ""
echo "=========================================="
echo "          DOTFILE INSTALLER"
echo "=========================================="
echo ""
info "Repository: $REPO_DIR"

# ==========================================
# DIRECTORIES
# ==========================================

mkdir -p "$CONFIG_DIR"
mkdir -p "$LOCAL_BIN"

# ==========================================
# HYPRLAND
# ==========================================

info "Installing Hyprland configuration..."

create_link \
    "$REPO_DIR/hypr" \
    "$CONFIG_DIR/hypr"

# ==========================================
# QUICKSHELL
# ==========================================

info "Installing Quickshell configuration..."

create_link \
    "$REPO_DIR/quickshell" \
    "$CONFIG_DIR/quickshell"

# ==========================================
# LAUNCH SCRIPT
# ==========================================

info "Installing launch script..."

chmod +x "$REPO_DIR/launch.sh"

create_link \
    "$REPO_DIR/launch.sh" \
    "$LOCAL_BIN/dotfile-reload"

# ==========================================
# DEPENDENCY CHECK
# ==========================================

echo ""
info "Checking required commands..."

for cmd in hyprctl quickshell swaync-client pkill; do
    if command -v "$cmd" >/dev/null 2>&1; then
        success "$cmd is installed"
    else
        warning "$cmd is missing"
    fi
done

# ==========================================
# FINISH
# ==========================================

echo ""
echo "=========================================="
success "DOTFILES INSTALLATION COMPLETE"
echo "=========================================="

echo ""
info "Repository: $REPO_DIR"
info "Configuration: $CONFIG_DIR"
info "Backup location: $BACKUP_DIR"
info "Launch command: dotfile-reload"

echo ""
warning "Restart Hyprland or log out and back in to apply changes."
echo ""

