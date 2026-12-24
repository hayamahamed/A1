mkdir -p /tmp/anacoda_custom_logs

# Relabel the boot partition for the
%pre-install --erroronfail --log=/tmp/anacoda_custom_logs/repartitioning.log
set -x
xboot_dev=\$(findmnt -o SOURCE --nofsroot --noheadings -f --target /mnt/sysroot/boot)
if [[ -z \$xboot_dev ]]; then
  echo "ERROR: xboot_dev not found"
  exit 1
fi
e2label "\$xboot_dev" "bazzite_xboot"
%end

# Open a dialog with the installation logs
%onerror
run0 --user=liveuser yad \
    --timeout=0 \
    --text-info \
    --no-buttons \
    --width=600 \
    --height=400 \
    --text="An error occurred during installation. Please report this issue to the developers." \
    < /tmp/anaconda.log
%end

bootc --source-imgref=containers-storage:ghcr.io/hayamahamed/a2:latest --target-imgref=carbonwarp.com/x/x:x

# https://discussion.fedoraproject.org/t/root-mount-options-are-ignored-in-fedora-atomic-desktops-42-and-later/148562
# using bootc kargs.d might be a pain later because they are added to every
# existing installation as well which for whatever reason might not be BTRFS and blow up
# this can probably be removed with F46
# https://bugzilla.redhat.com/show_bug.cgi?id=2332319

bootloader --append "rootflags=compress=zstd:1"

%include /usr/share/anaconda/post-scripts/set-user-home.ks
%include /usr/share/anaconda/post/install-flatpak.ks
%include /usr/share/anaconda/post-scripts/restore-selinux-labels.ks

