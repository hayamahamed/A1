%post --erroronfail --log=/tmp/anaconda_custom_logs/restore-selinux-labels.log
# Make sure SELinux is permissive so restorecon can work.
setenforce 0 || true

restorecon -Rv /etc/selinux /etc /var /root

systemctl enable seza.service
%end
