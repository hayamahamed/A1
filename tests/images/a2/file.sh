#!/usr/bin/env bash

set -u

section() {
    printf '\n\033[1;34m━━━ %s ━━━\033[0m\n' "$1"
}

check_file() {
    if [[ -e "$1" ]]; then
        printf '\033[32m[OK]\033[0m %s\n' "$1"
    else
        printf '\033[31m[MISSING]\033[0m %s\n' "$1"
    fi
}

section "OS Release"
cat /etc/os-release

section "Shell"
printf 'PS1: %s\n' "${PS1-undefined}"
check_file /etc/bashrc
check_file /etc/profile
check_file /etc/profile.d
bash -ic 'declare -p PS1' 2>/dev/null
ls -la /etc/profile.d/

section "Plymouth"
rpm -q plymouth plymouth-system-theme 2>/dev/null
check_file /usr/share/plymouth/themes
check_file /usr/share/plymouth/themes/spinner
check_file /usr/share/plymouth/themes/spinner/spinner.plymouth
check_file /usr/share/plymouth/themes/spinner/watermark.png
plymouth-set-default-theme 2>/dev/null || true

section "Bootloader"
check_file /etc/default/grub
check_file /boot/loader/entries
ls -la /boot/loader/entries/ 2>/dev/null || true

section "System Branding"
check_file /usr/share/pixmaps
check_file /usr/share/icons/hicolor/scalable/apps
check_file /usr/share/backgrounds

section "GNOME"
rpm -q gnome-shell gnome-session gdm 2>/dev/null
check_file /usr/share/gnome-shell
check_file /usr/share/gnome-session

section "Services"
systemctl --failed --no-pager
systemctl list-unit-files --state=enabled --no-pager

section "Repositories"
ls -la /etc/yum.repos.d/

section "RPM Packages"
rpm -qa | sort

section "Flatpak"
flatpak remotes --show-details 2>/dev/null || true

section "Atomic Deployment"
rpm-ostree status

section "Kernel"
uname -a
cat /proc/cmdline
