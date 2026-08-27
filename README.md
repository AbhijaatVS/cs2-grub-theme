# 🎯 Counter-Strike 2 (CS2) — GRUB Theme

<p align="center">
  <img src="preview.png" alt="CS2 GRUB Theme Preview" width="850">
</p>

<p align="center">
  <b>A sleek, tactical Counter-Strike 2 inspired GRUB2 bootloader theme featuring dark gunmetal panels, CS2 glowing amber accents, and custom OS iconography.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/GRUB-2.00+-blue.svg" alt="GRUB 2">
  <img src="https://img.shields.io/badge/Resolution-1080p%20%7C%201600p%20%7C%204K-brightgreen.svg" alt="Resolution">
  <img src="https://img.shields.io/badge/License-MIT-orange.svg" alt="License">
</p>

---

## ✨ Features

- 🎯 **Tactical CS2 Aesthetic**: Dark slate charcoal panels with CS2 glowing amber/orange accents (`#DE7316` / `#FFAE33`).
- ⚡ **9-Slice Tactical Selection**: Glowing amber left indicator bar with dark translucent highlight box.
- ⏱️ **Bomb Timer Progress Bar**: Styled after the CS2 round timer with live animated fill and remaining seconds countdown.
- 🛡️ **Tactical OS Icons**: Circular dark-bezel icons for Ubuntu, Arch Linux, Debian, Fedora, Linux Mint, Windows 10/11, UEFI Firmware Settings, Reboot, and Shutdown.
- 📺 **Full-Screen Clean Blackout**: Seamless 100% full-screen transition on OS selection with zero floating boxes.
- 🛡️ **Zero-Break Guarantee**: Installer automatically creates timestamped backups of `/etc/default/grub` before applying any changes.

---

## 🚀 Quick Install

```bash
git clone https://github.com/<your-username>/cs2-grub-theme.git
cd cs2-grub-theme
sudo ./install.sh
```

---

## 🔄 Uninstallation & Rollback

To cleanly restore your original default Linux GRUB bootloader:

```bash
sudo ./uninstall.sh
```

---

## 📁 Repository Structure

```
cs2-grub-theme/
├── background.png              # 1080p dark tactical background
├── background_2560x1600.png    # 2560x1600 native high-res background
├── theme.txt                   # GRUB2 theme configuration
├── select_*.png                # 9-slice glowing tactical selection box
├── progress_*.png              # 9-slice tactical timeout bar
├── slider_*.png / frame_*.png  # Scrollbar assets
├── icons/                      # Tactical OS and firmware icons
├── fonts/                      # GRUB PF2 typography
├── install.sh                  # Automated safe installer with backup
├── uninstall.sh                # Clean rollback script
├── preview.png                 # Theme preview screenshot
├── LICENSE                     # MIT License
└── README.md                   # Documentation
```

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
