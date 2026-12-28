# Hallazgos y dificultades

Aquí anoto lo que no salió a la primera durante el montaje de PTA, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Oracle Linux arrancó con el kernel `6.12.0-203.76.7.3.el9uek`. | Trae dos kernels y usa por omisión el suyo (UEK). La referencia que consulté da PTA como compatible con el de Red Hat (RHCK). | Dejé RHCK como predeterminado con `grubby --set-default` y reinicié. |
| 2 | Paso 1 | `sudo` respondió que `lab` no está en el archivo sudoers. | Al crear el usuario no marqué la opción de administrador. | En la instalación definitiva la marqué. En un sistema ya instalado se corrige desde root con `usermod -aG wheel lab`. |
| 3 | Paso 1 | La primera instalación quedó con el perfil Server, y `/` tenía 70 GB mientras `/home` tenía 420 GB. | El instalador no viene con Minimal seleccionado y el particionado automático separa `/home`. | Reinstalé con Minimal Install y particionado manual. CyberArk pide reinstalar en este caso, no basta con quitar paquetes. |
| 4 | Paso 1 | Al arrancar desde el ISO salió la consola `grub>` en lugar del menú. | GRUB no cargó su archivo de configuración. No encontré el motivo exacto. | Lo cargué a mano con `search --file --set=root /EFI/BOOT/grub.cfg` y `configfile /EFI/BOOT/grub.cfg`. |
| 5 | Paso 3 | `rpm -K` respondió `SIGNATURES NOT OK` al revisar la política de SELinux de PTA. | El servidor no tenía la llave pública de CyberArk (`NOKEY`). El archivo estaba bien. El instalador hace la misma comprobación y se habría detenido. | Importé `RPM-GPG-KEY-CyberArk` con `rpm --import` antes de instalar. La firma quedó en `OK`. |
| 6 | Paso 5 | El certificado de fábrica de PTA solo incluía la IP `192.168.100.36`, sin el nombre del servidor. | Así lo generó el instalador. Al entrar por nombre, el certificado no coincide. | Pedí uno nuevo con el nombre y la IP, firmado por la CA del dominio. |
| 7 | Paso 5 | `curl` en PTA rechazó el certificado del PVWA (`self-signed certificate`), aunque ya lo había agregado a los de confianza de Linux. | Es autofirmado y no está marcado como CA, así que no lo aceptó como raíz. | PTA usa los almacenes de Java, y ahí sí quedó. Para probar con `curl` le indiqué el archivo con `--cacert`. |
| 8 | Paso 5 | La CA del dominio no apareció en el PVWA, ni con `gpupdate /force` ni con `certutil -pulse`. | No confirmé la causa. Sospecho del hardening del PVWA. | La importé a mano con `certutil -addstore Root`. |
| 9 | Paso 5 | Desde el PVWA, `curl` falló con `CRYPT_E_REVOCATION_OFFLINE`. | La lista de revocación se publica en Active Directory y yo estaba con la cuenta local del servidor. | Repetí la prueba con una cuenta del dominio y pasó sin errores. |

## Capturas

Hallazgos #1 y #2. El kernel UEK y el usuario sin permisos:

![Kernel UEK y error de sudo](img/01-kernel-uek-y-sudo.png)

Hallazgo #3. La primera instalación, con el perfil Server y `/home` separado:

![Perfil Server y particiones](img/01-perfil-server-y-home.png)

Hallazgo #8. La CA no llega al PVWA:

![La CA no aparece en el PVWA](img/05-pvwa-pulse.png)

Hallazgo #9. La CA ya importada y el error de revocación con la cuenta local:

![Error de revocación](img/05-pvwa-crl.png)
