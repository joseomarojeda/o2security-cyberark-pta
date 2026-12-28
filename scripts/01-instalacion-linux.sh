#!/bin/bash
# Paso 1. Kernel RHCK y verificación del sistema. Ejecutar línea por línea en O2SECURITYPTA01.

# Kernel compatible con Red Hat (RHCK) en lugar de UEK
uname -r
ls /boot/vmlinuz-*
sudo grubby --set-default /boot/vmlinuz-5.14.0-687.5.3.el9_8.x86_64
sudo grubby --default-kernel
# sudo reboot

# Verificación
uname -r
hostname
sudo whoami
lsblk
cat /etc/resolv.conf
ping -c 2 o2security.com
sudo sed -n '/^%packages/,/^%end/p' /root/anaconda-ks.cfg
