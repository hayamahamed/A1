#! /usr/bin/env bash
set -euxo pipefail

# Regen initramfs - Wont work if the image is UKI-based


kernel_count=0
for kernel_path in /usr/lib/modules/*/; do
  kernel_count=$(( kernel_count + 1 ))
done

if [ "${kernel_count}" -gt 1 ]; then
  echo "NOTE: Several versions of kernel's initramfs found."

fi

# Set dracut log levels using temporary configuration file.
# This avoids logging messages to the system journal, which
# impacts performance in the default configuration.
temp_conf_file="$(mktemp '/etc/dracut.conf.d/zzz-loglevels-XXXXXXXXXX.conf')"
cat >"${temp_conf_file}" <<'EOF'
stdloglvl=4
sysloglvl=0
kmsgloglvl=0
fileloglvl=0
EOF

for kernel_path in /usr/lib/modules/*/; do
  kernel_path="${kernel_path%/}"
  initramfs_image="${kernel_path}/initramfs.img"
  qual_kernel=${kernel_path##*/}
  echo "Starting initramfs regeneration for kernel version: ${qual_kernel}"
  dracut \
    --kver "${qual_kernel}" \
    --force \
    --add 'ostree bootc' \
    --no-hostonly \
    --reproducible \
    "${initramfs_image}"
  chmod 0600 "${initramfs_image}"
done

rm -- "${temp_conf_file}"
