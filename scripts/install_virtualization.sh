#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your regular user; it uses sudo when needed." >&2
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/apt_helpers.sh"

apt_install_missing_packages \
    qemu-system-x86 libvirt-daemon-system libvirt-clients \
    virt-manager bridge-utils virtinst

if systemctl list-unit-files libvirtd.service --no-legend |
    grep -q '^libvirtd.service'; then
    sudo systemctl enable --now libvirtd.service
elif systemctl list-unit-files virtqemud.socket --no-legend |
    grep -q '^virtqemud.socket'; then
    sudo systemctl enable --now virtqemud.socket
    if systemctl list-unit-files virtnetworkd.socket --no-legend |
        grep -q '^virtnetworkd.socket'; then
        sudo systemctl enable --now virtnetworkd.socket
    fi
else
    echo "Could not find a libvirt systemd service or socket to start." >&2
    exit 1
fi

user_name="$(id -un)"
for group in kvm libvirt; do
    if getent group "$group" >/dev/null 2>&1; then
        if ! id -nG "$user_name" | tr ' ' '\n' | grep -Fxq "$group"; then
            sudo usermod -aG "$group" "$user_name"
            echo "Added $user_name to the $group group; log out and back in for it to take effect."
        fi
    else
        echo "Group $group was not created by the virtualization packages." >&2
    fi
done

if [[ ! -e /dev/kvm ]]; then
    echo "Warning: /dev/kvm is unavailable. Enable CPU virtualization in firmware or nested virtualization in the host." >&2
else
    echo "KVM device is available at /dev/kvm."
fi

echo "QEMU/KVM and virt-manager are ready. Launch the graphical manager with: virt-manager"
