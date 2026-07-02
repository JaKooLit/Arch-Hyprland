#!/bin/bash
# ──────────────────────────────────────────────────────────────
# Hypr Settings Installer for Arch-Hyprland
# ──────────────────────────────────────────────────────────────

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
ASSETS_DIR="$ROOT_DIR/assets"

INSTALL_DIR="$HOME/.local/bin"
APPS_DIR="$HOME/.local/share/applications"
ICONS_DIR="$HOME/.local/share/icons/hicolor"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo
echo -e "${YELLOW}Installing Hypr Settings...${NC}"
echo

# ──────────────────────────────────────────────────────────────
# Check binary exists
# ──────────────────────────────────────────────────────────────
if [[ ! -f "$ASSETS_DIR/hypr-settings" ]]; then
    echo -e "${RED}✗ Binary not found:${NC}"
    echo "$ASSETS_DIR/hypr-settings"
    exit 1
fi

# ──────────────────────────────────────────────────────────────
# Install binary
# ──────────────────────────────────────────────────────────────
echo "  [1/3] Installing binary..."

mkdir -p "$INSTALL_DIR"

cp "$ASSETS_DIR/hypr-settings" \
   "$INSTALL_DIR/hypr-settings"

chmod +x "$INSTALL_DIR/hypr-settings"

# ──────────────────────────────────────────────────────────────
# Install desktop entry
# ──────────────────────────────────────────────────────────────
echo "  [2/3] Installing desktop entry..."

mkdir -p "$APPS_DIR"

if [[ -f "$ASSETS_DIR/hypr-settings.desktop" ]]; then
    sed "s|Exec=hypr-settings|Exec=$INSTALL_DIR/hypr-settings|" \
        "$ASSETS_DIR/hypr-settings.desktop" \
        > "$APPS_DIR/hypr-settings.desktop"
else
    echo -e "${YELLOW}⚠ hypr-settings.desktop not found, skipping.${NC}"
fi

# ──────────────────────────────────────────────────────────────
# Install icon
# ──────────────────────────────────────────────────────────────
echo "  [3/3] Installing icon..."

if [[ -f "$ASSETS_DIR/sddm.png" ]]; then
    mkdir -p "$ICONS_DIR/512x512/apps"

    cp "$ASSETS_DIR/sddm.png" \
       "$ICONS_DIR/512x512/apps/hypr-settings.png"
else
    echo -e "${YELLOW}⚠ Icon not found, skipping.${NC}"
fi

# Refresh caches
command -v gtk-update-icon-cache &>/dev/null && \
    gtk-update-icon-cache -f -t "$ICONS_DIR" 2>/dev/null || true

command -v update-desktop-database &>/dev/null && \
    update-desktop-database "$APPS_DIR" 2>/dev/null || true

echo
echo -e "${GREEN}╔══════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   ✓ Hypr Settings Installed!         ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════╝${NC}"
echo
echo "Launch:"
echo "  • App menu → Hypr Settings"
echo "  • Terminal → hypr-settings"
echo