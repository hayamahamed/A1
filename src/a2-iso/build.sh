#!/usr/bin/env bash
set -euxo pipefail

# Image to be installed by the live ISO's installer
IMAGE="https://ghcr.io/hayamahamed/a2:latest"

# EFI binary suffix for the current architecture (set by detect_arch)
efi=""

#######################################################################################
# detect_arch
# Map the machine architecture to the EFI binary suffix used by shim/grub/fallback.
#######################################################################################
detect_arch() {
    case "$(uname -m)" in
        x86_64)  efi=x64 ;;
        aarch64) efi=aa64 ;;
    esac
}

#######################################################################################
# prepare_root
# Create the directory that /root is symlinked to.
#######################################################################################
prepare_root() {
    mkdir -p "$(realpath /root)"
}

#######################################################################################
# install_flatpaks
# bwrap tries to write /proc/sys/user/max_user_namespaces, which is mounted read-only,
# so remount /proc/sys as rw before installing the flatpaks listed in /src/flatpaks.
#######################################################################################
install_flatpaks() {
    mount -o remount,rw /proc/sys
    xargs -r flatpak install -y --noninteractive <"/src/flatpaks"
}

#######################################################################################
# pull_image
# Pull the container image to be installed onto the target system.
#######################################################################################
pull_image() {
    podman pull $IMAGE
}

#######################################################################################
# configure_live_session
# Configure the live session to use GNOME and enable the livesys services.
#######################################################################################
configure_live_session() {
    sed -i "s/^livesys_session=.*/livesys_session=gnome/" /etc/sysconfig/livesys
    systemctl enable livesys.service livesys-late.service
}

#######################################################################################
# setup_efi
# image-builder expects the EFI directory to be in /boot/efi.
# Also provide the fallback bootloader (fb<arch>.efi) in EFI/BOOT.
#######################################################################################
setup_efi() {
    mkdir -p /boot/efi
    cp -av /usr/lib/efi/*/*/EFI /boot/efi/
    cp /boot/efi/EFI/fedora/grub$efi.efi /boot/efi/EFI/BOOT/fb$efi.efi
}

#######################################################################################
# set_timezone
# Set the timezone to UTC.
#######################################################################################
set_timezone() {
    rm -f /etc/localtime
    systemd-firstboot --timezone UTC
}

#######################################################################################
# setup_var_tmp_mount
# / in a booted live ISO is an overlayfs with upperdir pointed somewhere under /run.
# This means that /var/tmp is also technically under /run.
# /run is of course a tmpfs, but set with quite a small size.
# ostree needs quite a lot of space on /var/tmp for temporary files so /run is not
# enough. Mount a larger tmpfs to /var/tmp at boot time to avoid this issue.
#######################################################################################
setup_var_tmp_mount() {
    rm -rf /var/tmp
    mkdir /var/tmp
    cat >/etc/systemd/system/var-tmp.mount <<'EOF'
[Unit]
Description=Larger tmpfs for /var/tmp on live system

[Mount]
What=tmpfs
Where=/var/tmp
Type=tmpfs
Options=size=50%%,nr_inodes=1m,x-systemd.graceful-option=usrquota

[Install]
WantedBy=local-fs.target
EOF
    systemctl enable var-tmp.mount
}

#######################################################################################
# setup_flatpak_readonly_mount
# Mount /var/lib/flatpak as read-only.
# This ensures the files don't get tainted when installing them to disk.
#######################################################################################
setup_flatpak_readonly_mount() {
    cat >/etc/systemd/system/var-lib-flatpak.mount <<'EOF'
[Mount]
Type=none
What=/var/lib/flatpak
Where=/var/lib/flatpak
Options=bind,ro

[Install]
WantedBy=multi-user.target
EOF
    systemctl enable var-lib-flatpak.mount
}

#######################################################################################
# fix_mnt
# systemd-tmpfiles fails to label the install target when /mnt is a symlink,
# so replace it with a real directory.
#######################################################################################
fix_mnt() {
    rm /mnt
    mkdir /mnt
}

#######################################################################################
# cleanup
# Clean the dnf cache to keep the ISO small.
#######################################################################################
cleanup() {
    dnf clean all
}

#######################################################################################
# main
# Run all build steps in their original order.
#######################################################################################
main() {
    detect_arch
    prepare_root
    install_flatpaks
    pull_image
    configure_live_session
    setup_efi
    set_timezone
    setup_var_tmp_mount
    setup_flatpak_readonly_mount
    fix_mnt
    cleanup
}

main "$@"
