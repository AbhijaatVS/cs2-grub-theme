#!/usr/bin/env bash
# ==============================================================================
#  Counter-Strike 2 (CS2) GRUB Theme - Safe Uninstaller / Rollback
# ==============================================================================
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[38;5;214m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

GRUB_DEFAULT="/etc/default/grub"

echo -e "${ORANGE}${BOLD}"
echo "  ╔═══════════════════════════════════════════════════════════════╗"
echo "  ║       COUNTER-STRIKE 2 // GRUB THEME UNINSTALLER              ║"
echo "  ╚═══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check root
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}[ERROR]${NC} Root privileges required. Run with: ${CYAN}sudo $0${NC}"
    exit 1
fi

# Find recent backup if available
LATEST_BACKUP=$(ls -t /etc/default/grub.bak.* 2>/dev/null | head -n 1 || true)

if [[ -n "$LATEST_BACKUP" ]] && [[ -f "$LATEST_BACKUP" ]]; then
    echo -e "${CYAN}[1/3]${NC} Found backup file: ${BOLD}${LATEST_BACKUP}${NC}"
    echo -e "      Restoring original GRUB defaults from backup..."
    cp "$LATEST_BACKUP" "$GRUB_DEFAULT"
    echo -e "      ${GREEN}✓ Backup restored successfully.${NC}"
else
    echo -e "${CYAN}[1/3]${NC} No specific backup found. Cleaning theme line from ${BOLD}${GRUB_DEFAULT}${NC}..."
    sed -i '/^[#[:space:]]*GRUB_THEME=.*cs2/d' "$GRUB_DEFAULT"
    echo -e "      ${GREEN}✓ Removed CS2 theme entry from ${GRUB_DEFAULT}.${NC}"
fi

# Remove theme directory
echo -e "${CYAN}[2/3]${NC} Removing installed theme files..."
rm -rf /boot/grub/themes/cs2 /boot/grub2/themes/cs2 2>/dev/null || true
echo -e "      ${GREEN}✓ Theme directory removed.${NC}"

# Re-generate GRUB config
echo -e "${CYAN}[3/3]${NC} Updating GRUB configuration..."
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

if [[ -n "$UPDATE_CMD" ]]; then
    eval "$UPDATE_CMD"
    echo -e "      ${GREEN}✓ GRUB config restored to default.${NC}"
fi

echo -e "\n${GREEN}${BOLD}✓ CS2 GRUB Theme uninstalled cleanly.${NC}\n"
