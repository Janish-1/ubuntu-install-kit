#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your regular user; it will ask sudo when mounting." >&2
    exit 1
fi

for command_name in lsblk findmnt mountpoint sudo; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "Required command not found: $command_name" >&2
        exit 1
    fi
done

mapfile -t partitions < <(lsblk -nrpo NAME,TYPE | awk '$2 == "part" {print $1}')
mountable_partitions=()

for partition in "${partitions[@]}"; do
    filesystem="$(lsblk -dnro FSTYPE "$partition" | tr '[:upper:]' '[:lower:]')"
    [[ "$filesystem" == "swap" ]] || mountable_partitions+=("$partition")
done

if [[ ${#mountable_partitions[@]} -eq 0 ]]; then
    echo "No mountable disk partitions were found."
    exit 1
fi

echo "Available partitions:"
for index in "${!mountable_partitions[@]}"; do
    partition="${mountable_partitions[$index]}"
    size="$(lsblk -dnro SIZE "$partition")"
    filesystem="$(lsblk -dnro FSTYPE "$partition")"
    label="$(lsblk -dnro LABEL "$partition")"
    mounted_at="$(findmnt -rn -S "$partition" -o TARGET | head -n 1 || true)"

    printf '  %d) %s  %s  %s  %s' \
        "$((index + 1))" "$partition" "$size" "${filesystem:-unknown}" "${label:-}"
    if [[ -n "$mounted_at" ]]; then
        printf '  [mounted at %s]' "$mounted_at"
    fi
    printf '\n'
done

while true; do
    read -r -p "Choose a partition number (or q to quit): " selection
    if [[ "$selection" == "q" || "$selection" == "Q" ]]; then
        exit 0
    fi
    if [[ "$selection" =~ ^[0-9]+$ ]] &&
        (( selection >= 1 && selection <= ${#mountable_partitions[@]} )); then
        break
    fi
    echo "Choose one of the listed numbers, or q to quit."
done

device="${mountable_partitions[$((selection - 1))]}"
mounted_at="$(findmnt -rn -S "$device" -o TARGET | head -n 1 || true)"
if [[ -n "$mounted_at" ]]; then
    printf '%s is already mounted at %s\n' "$device" "$mounted_at"
    exit 0
fi

default_mount_point="$HOME/Mounts/$(basename "$device")"
read -r -p "Mount folder [$default_mount_point]: " mount_point
mount_point="${mount_point:-$default_mount_point}"

if [[ "$mount_point" != /* ]]; then
    mount_point="$PWD/$mount_point"
fi
if [[ -e "$mount_point" && ! -d "$mount_point" ]]; then
    echo "Mount location exists and is not a directory: $mount_point" >&2
    exit 1
fi
if mountpoint -q "$mount_point"; then
    echo "Mount location is already in use: $mount_point" >&2
    exit 1
fi
if [[ -d "$mount_point" ]] &&
    [[ -n "$(find "$mount_point" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    echo "Mount location is not empty: $mount_point" >&2
    exit 1
fi

mkdir -p "$mount_point"
sudo -v

filesystem="$(lsblk -dnro FSTYPE "$device" | tr '[:upper:]' '[:lower:]')"
if [[ "$filesystem" == "ntfs" || "$filesystem" == "ntfs3" ]]; then
    ntfs_options="uid=$(id -u),gid=$(id -g),umask=022"
    echo "Mounting NTFS partition..."
    if sudo mount -t ntfs3 -o "$ntfs_options" "$device" "$mount_point"; then
        :
    elif command -v ntfs-3g >/dev/null 2>&1; then
        echo "ntfs3 mount failed; trying NTFS-3G..."
        sudo ntfs-3g "$device" "$mount_point" -o "$ntfs_options"
    else
        echo "Could not mount with ntfs3. To enable the fallback, install ntfs-3g:" >&2
        echo "  sudo apt install ntfs-3g" >&2
        exit 1
    fi
else
    echo "Mounting partition..."
    sudo mount "$device" "$mount_point"
fi

printf 'Mounted %s at %s\n' "$device" "$mount_point"
echo "This mount is temporary and will not be restored automatically after reboot."
echo "Contents:"
ls -la -- "$mount_point"
