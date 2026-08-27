#!/usr/bin/env bash
# ==============================================================================
#  Counter-Strike 2 (CS2) GRUB Theme - Safe Installer
# ==============================================================================
set -euo pipefail

# ANSI Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[38;5;214m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GRUB_DEFAULT="/etc/default/grub"
BACKUP_DIR="/etc/default"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/grub.bak.${TIMESTAMP}"

echo -e "${ORANGE}${BOLD}"
echo "  ╔═══════════════════════════════════════════════════════════════╗"
echo "  ║        COUNTER-STRIKE 2 // GRUB THEME INSTALLER               ║"
echo "  ╚═══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# 1. Check Root Privileges
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}[ERROR]${NC} This script requires root privileges to configure GRUB."
    echo -e "Please run with: ${CYAN}sudo $0${NC}"
    exit 1
fi

# 2. Detect GRUB directories
TARGET_THEME_DIR="/boot/grub/themes/cs2"
if [[ -d "/boot/grub2" ]] && [[ ! -d "/boot/grub" ]]; then
    TARGET_THEME_DIR="/boot/grub2/themes/cs2"
fi

echo -e "${CYAN}[1/5]${NC} Creating safety backup of ${BOLD}${GRUB_DEFAULT}${NC}..."
if [[ -f "$GRUB_DEFAULT" ]]; then
    cp "$GRUB_DEFAULT" "$BACKUP_FILE"
    echo -e "      ${GREEN}✓ Backup created at:${NC} ${BACKUP_FILE}"
else
    echo -e "${RED}[ERROR]${NC} ${GRUB_DEFAULT} not found. Is GRUB installed on this system?"
    exit 1
fi

# 3. Copy Theme Files
echo -e "${CYAN}[2/5]${NC} Installing theme assets to ${BOLD}${TARGET_THEME_DIR}${NC}..."
mkdir -p "$TARGET_THEME_DIR"
cp -r "${SCRIPT_DIR}/background.png" "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}/theme.txt" "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}"/select_*.png "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}"/progress_*.png "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}"/slider_*.png "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}"/frame_*.png "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}"/terminal_box_*.png "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}/icons" "$TARGET_THEME_DIR/"
cp -r "${SCRIPT_DIR}/fonts" "$TARGET_THEME_DIR/"

# Also copy high-res alternative if present
if [[ -f "${SCRIPT_DIR}/background_2560x1600.png" ]]; then
    cp "${SCRIPT_DIR}/background_2560x1600.png" "$TARGET_THEME_DIR/"
fi

# Set proper permissions
chmod -R 755 "$TARGET_THEME_DIR"
echo -e "      ${GREEN}✓ Files copied (including seamless terminal-box fix) and permissions configured.${NC}"

# 4. Update /etc/default/grub
echo -e "${CYAN}[3/5]${NC} Updating GRUB configuration settings..."

# Remove any existing GRUB_THEME setting
sed -i '/^[#[:space:]]*GRUB_THEME=/d' "$GRUB_DEFAULT"

# Add CS2 theme line
echo "GRUB_THEME=\"${TARGET_THEME_DIR}/theme.txt\"" >> "$GRUB_DEFAULT"

# Ensure GFXMODE is set for optimal resolution
if grep -q "^[#[:space:]]*GRUB_GFXMODE=" "$GRUB_DEFAULT"; then
    sed -i 's/^[#[:space:]]*GRUB_GFXMODE=.*/GRUB_GFXMODE="2560x1600,1920x1080,auto"/' "$GRUB_DEFAULT"
else
    echo 'GRUB_GFXMODE="2560x1600,1920x1080,auto"' >> "$GRUB_DEFAULT"
fi

# Set GFXPAYLOAD to keep (prevents video mode reset and blank squares on boot)
if grep -q "^[#[:space:]]*GRUB_GFXPAYLOAD_LINUX=" "$GRUB_DEFAULT"; then
    sed -i 's/^[#[:space:]]*GRUB_GFXPAYLOAD_LINUX=.*/GRUB_GFXPAYLOAD_LINUX="keep"/' "$GRUB_DEFAULT"
else
    echo 'GRUB_GFXPAYLOAD_LINUX="keep"' >> "$GRUB_DEFAULT"
fi

# Ensure terminal output allows graphical mode
if grep -q "^[#[:space:]]*GRUB_TERMINAL_OUTPUT=" "$GRUB_DEFAULT"; then
    sed -i 's/^[#[:space:]]*GRUB_TERMINAL_OUTPUT=.*/GRUB_TERMINAL_OUTPUT="gfxterm"/' "$GRUB_DEFAULT"
fi

echo -e "      ${GREEN}✓ Configured GRUB_THEME, GRUB_GFXMODE, and GRUB_GFXPAYLOAD_LINUX=keep.${NC}"

# 5. Rebuild GRUB config
echo -e "${CYAN}[4/5]${NC} Generating GRUB configuration..."

UPDATE_CMD=""
if command -v update-grub &>/dev/null; then
    UPDATE_CMD="update-grub"
elif command -v grub-mkconfig &>/dev/null; then
    if [[ -f "/boot/grub/grub.cfg" ]]; then
        UPDATE_CMD="grub-mkconfig -o /boot/grub/grub.cfg"
    elif [[ -f "/boot/grub2/grub.cfg" ]]; then
        UPDATE_CMD="grub-mkconfig -o /boot/grub2/grub.cfg"
    fi
elif command -v grub2-mkconfig &>/dev/null; then
    UPDATE_CMD="grub2-mkconfig -o /boot/grub2/grub.cfg"
fi

if [[ -z "$UPDATE_CMD" ]]; then
    echo -e "${RED}[ERROR]${NC} No GRUB config generator command found."
    echo "Restoring backup..."
    cp "$BACKUP_FILE" "$GRUB_DEFAULT"
    exit 1
fi

echo -e "      Executing: ${BOLD}${UPDATE_CMD}${NC}"
if eval "$UPDATE_CMD"; then
    echo -e "      ${GREEN}✓ GRUB config successfully generated.${NC}"
else
    echo -e "${RED}[ERROR]${NC} Failed to generate GRUB config. Rolling back..."
    cp "$BACKUP_FILE" "$GRUB_DEFAULT"
    exit 1
fi

echo -e "${CYAN}[5/5]${NC} Installation complete!"
echo -e "${ORANGE}${BOLD}"
echo "  ╔═══════════════════════════════════════════════════════════════╗"
echo "  ║      CS2 THEME INSTALLED SUCCESSFULLY!                        ║"
echo "  ║      Reboot your machine to enjoy your new bootloader.        ║"
echo "  ╚═══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo -e "Backup location: ${CYAN}${BACKUP_FILE}${NC}"
echo -e "To uninstall anytime, run: ${CYAN}sudo ${SCRIPT_DIR}/uninstall.sh${NC}"
