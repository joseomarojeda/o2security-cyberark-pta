#!/bin/bash
# Paso 3. Paquetes previos y revisión del instalador. Ejecutar línea por línea en O2SECURITYPTA01.

# Paquetes que pide CyberArk (instala solo los que faltan)
FALTAN=$(for p in glibc-common logrotate iproute sshpass tar unzip; do rpm -q $p >/dev/null || echo $p; done)
[ -n "$FALTAN" ] && sudo dnf install -y $FALTAN
rpm -q glibc-common logrotate iproute sshpass tar unzip

# Instalador
cd ~
sha256sum PTA-Installer-Rls-v15.2.2.zip
mkdir -p ~/pta
unzip PTA-Installer-Rls-v15.2.2.zip -d ~/pta

# Llave pública de CyberArk y firma del paquete
sudo rpm --import RPM-GPG-KEY-CyberArk
rpm -Kv ~/pta/pta-selinux-policy-15.2.2-2.el9.noarch.rpm
