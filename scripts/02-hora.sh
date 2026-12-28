#!/bin/bash
# Paso 2. Hora sincronizada con el DC. Ejecutar en O2SECURITYPTA01.
sudo cp /etc/chrony.conf /etc/chrony.conf.bak
sudo sed -i -E 's/^(pool|server) /#&/' /etc/chrony.conf
echo "server 192.168.100.30 iburst" | sudo tee -a /etc/chrony.conf
echo "maxdistance 16.0" | sudo tee -a /etc/chrony.conf
sudo systemctl restart chronyd
sleep 30

# Verificación
chronyc sources
timedatectl
getent hosts 192.168.100.36
getent hosts o2securityv01.o2security.com
getent hosts o2securityp01.o2security.com
