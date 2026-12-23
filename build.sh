#!/usr/bin/env bash
# Arcade X OS builder - Debian/Ubuntu PC par chalao:  sudo ./build.sh
set -e
[ "$EUID" -eq 0 ] || { echo "Aise chalao: sudo ./build.sh"; exit 1; }
apt-get update
apt-get install -y debian-archive-keyring live-build debootstrap squashfs-tools xorriso mtools dosfstools grub-pc-bin grub-efi-amd64-bin
cd "$(dirname "$(readlink -f "$0")")"
HERE=$PWD
rm -rf work && mkdir work && cd work

lb config --distribution bookworm --architectures amd64 \
  --binary-images iso-hybrid --bootloaders "syslinux,grub-efi" \
  --chroot-squashfs-compression-type zstd --debian-installer none --memtest none --apt-recommends false \
  --archive-areas "main contrib non-free non-free-firmware" \
  --iso-application "Arcade X" --iso-volume ARCADEX \
  --bootappend-live "boot=live components quiet splash i915.fastboot=1 nowatchdog vt.global_cursor_default=0 loglevel=3 nouser noautologin"

cat > config/package-lists/arcadex.list.chroot <<PKG
linux-image-amd64 live-boot live-config systemd-sysv libpam-systemd dbus-user-session
network-manager bluez cage xwayland chromium foot python3 fonts-dejavu-core fonts-noto-color-emoji
mesa-va-drivers i965-va-driver intel-media-va-driver vainfo libgl1-mesa-dri
pipewire pipewire-pulse wireplumber alsa-utils zram-tools intel-microcode
firmware-iwlwifi firmware-realtek firmware-atheros firmware-brcm80211 firmware-misc-nonfree
sudo curl ca-certificates gnupg apt-transport-https rsync parted dosfstools e2fsprogs
grub-efi-amd64 grub-pc efibootmgr
python3-pil python3-evdev plymouth brightnessctl rfkill systemd-timesyncd retroarch libretro-core-info udisks2 udiskie exfatprogs ntfs-3g
PKG

mkdir -p config/includes.chroot config/hooks/normal
cp -r "$HERE"/overlay/* config/includes.chroot/
cp "$HERE"/hooks/*.chroot config/hooks/normal/

lb build
cp -v live-image-amd64.hybrid.iso "$HERE/arcadex.iso"
echo "Done: $HERE/arcadex.iso  -> balenaEtcher se pendrive me likho"
