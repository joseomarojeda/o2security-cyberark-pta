#!/bin/bash
# Paso 4. Instalación de PTA y firewall. Ejecutar línea por línea en O2SECURITYPTA01.

# Instalación (pide confirmar con Y)
cd ~/pta
chmod +x pta_installer.sh
sudo ./pta_installer.sh
sudo grep -iE 'fail|error|ended with code [^0]' /tmp/pta_upgrade.log | tail -30
cp /tmp/pta_upgrade.log ~/
# sudo reboot

# Revisión después del reinicio
uname -r
getenforce
sudo semodule -lfull | grep pta
systemctl is-enabled appmgr
sudo ss -tlnup

# Firewall: solo SSH y web
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --permanent --remove-service=cockpit
sudo firewall-cmd --permanent --remove-service=dhcpv6-client
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
