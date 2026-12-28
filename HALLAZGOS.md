# Hallazgos y dificultades

Aquí anoto lo que no salió a la primera durante el montaje de PTA, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Oracle Linux arrancó con el kernel `6.12.0-203.76.7.3.el9uek`. | Trae dos kernels y usa por omisión el suyo (UEK). La referencia que consulté da PTA como compatible con el de Red Hat (RHCK). | Dejé RHCK como predeterminado con `grubby --set-default` y reinicié. |
| 2 | Paso 1 | `sudo` respondió que `lab` no está en el archivo sudoers. | Al crear el usuario no marqué la opción de administrador. | En la instalación definitiva la marqué. En un sistema ya instalado se corrige desde root con `usermod -aG wheel lab`. |
| 3 | Paso 1 | La primera instalación quedó con el perfil Server, y `/` tenía 70 GB mientras `/home` tenía 420 GB. | El instalador no viene con Minimal seleccionado y el particionado automático separa `/home`. | Reinstalé con Minimal Install y particionado manual. CyberArk pide reinstalar en este caso, no basta con quitar paquetes. |
| 4 | Paso 1 | Al arrancar desde el ISO salió la consola `grub>` en lugar del menú. | GRUB no cargó su archivo de configuración. No encontré el motivo exacto. | Lo cargué a mano con `search --file --set=root /EFI/BOOT/grub.cfg` y `configfile /EFI/BOOT/grub.cfg`. |
| 5 | Paso 3 | `rpm -K` respondió `SIGNATURES NOT OK` al revisar la política de SELinux de PTA. | El servidor no tenía la llave pública de CyberArk (`NOKEY`). El archivo estaba bien. El instalador hace la misma comprobación y se habría detenido. | Importé `RPM-GPG-KEY-CyberArk` con `rpm --import` antes de instalar. La firma quedó en `OK`. |

## Capturas

Hallazgos #1 y #2. El kernel UEK y el usuario sin permisos:

![Kernel UEK y error de sudo](img/01-kernel-uek-y-sudo.png)

Hallazgo #3. La primera instalación, con el perfil Server y `/home` separado:

![Perfil Server y particiones](img/01-perfil-server-y-home.png)
