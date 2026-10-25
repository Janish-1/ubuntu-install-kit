#!/bin/bash
set -euo pipefail

HDD_UUID="D86ABA0A6AB9E602"
MOUNT_POINT="/mnt/SharedPartition"
FSTAB="/etc/fstab"

echo "This will unmount $MOUNT_POINT (if mounted) and remove this kit's HDD entry from $FSTAB."
echo "It will not delete files, remove the mount-point directory, or uninstall ntfs-3g."
read -r -p "Continue? (y/N): " confirmation
if [[ ! "$confirmation" =~ ^[Yy]$ ]]; then
  echo "Aborted; no changes made."
  exit 0
fi

if mountpoint -q "$MOUNT_POINT"; then
  echo "Unmounting $MOUNT_POINT..."
  sudo umount "$MOUNT_POINT"
else
  echo "No mounted filesystem found at $MOUNT_POINT."
fi

if grep -Eq "^[[:space:]]*UUID=${HDD_UUID}[[:space:]]" "$FSTAB"; then
  backup="${FSTAB}.ubuntu-install-kit.bak.$(date +%Y%m%d%H%M%S)"
  sudo cp -a "$FSTAB" "$backup"
  sudo sed -i "\|^[[:space:]]*UUID=${HDD_UUID}[[:space:]]|d" "$FSTAB"
  echo "Removed the HDD entry from $FSTAB."
  echo "Backup saved to $backup."
else
  echo "No matching HDD entry found in $FSTAB."
fi

echo "Automatic HDD mounting has been reversed."
