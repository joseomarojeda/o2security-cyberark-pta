# Paso 3. Paquetes previos y revisión del instalador

Antes de instalar PTA completé los paquetes que pide CyberArk, copié el instalador al servidor y revisé qué hace y quién lo firmó.

## Paquetes previos

CyberArk pide `glibc-common`, `logrotate`, `iproute`, `sshpass`, `tar` y `unzip`. Instalé solo los que faltaban y no corrí `dnf update`, porque hay dependencias que no se deben actualizar:

```bash
FALTAN=$(for p in glibc-common logrotate iproute sshpass tar unzip; do rpm -q $p >/dev/null || echo $p; done)
echo $FALTAN
sudo dnf install -y $FALTAN
rpm -q glibc-common logrotate iproute sshpass tar unzip
```

![Paquetes instalados](../img/03-paquetes.png)

## Copia del instalador

Subí `PTA-Installer-Rls-v15.2.2.zip` con WinSCP a `/tmp` y de ahí lo moví a la carpeta de mi usuario:

![Instalador copiado con WinSCP](../img/03-copia-instalador.png)

```bash
mv /tmp/PTA-Installer-Rls-v15.2.2.zip ~/
cd ~
sha256sum PTA-Installer-Rls-v15.2.2.zip
mkdir -p ~/pta
unzip PTA-Installer-Rls-v15.2.2.zip -d ~/pta
```

| Archivo | Para qué sirve |
|---|---|
| `pta_installer.sh` | Inicia la instalación |
| `pta-15.2.2.tgz` | Programas de PTA |
| `pta-selinux-policy-15.2.2-2.el9.noarch.rpm` | Política de SELinux para la versión 9 |
| `pta-selinux-policy-15.2.2-2.el8.noarch.rpm` | La misma política para la versión 8, que aquí no se usa |

![Contenido del instalador](../img/03-contenido-instalador.png)

## Revisión del instalador

Leí los scripts antes de ejecutarlos:

```bash
cat ~/pta/pta_installer.sh
mkdir -p ~/revision
tar -xzf ~/pta/pta-15.2.2.tgz -C ~/revision --wildcards '*ptaUpgrade.sh' '*handleSELinux.sh' '*SELinuxFunctions.sh' '*config.sh'
```

De ahí salieron tres puntos:

- El instalador carga la política de SELinux por su cuenta, así que SELinux se queda en `Enforcing`.
- Si no puede comprobar la firma de esa política, se detiene.
- Desde la versión 15.0, PTA ya no administra el firewall del servidor. Los puertos se abren a mano.

## Firma del paquete

La primera comprobación salió con error porque el servidor no tenía la llave pública de CyberArk (hallazgo #5). Importé `RPM-GPG-KEY-CyberArk` y la repetí:

```bash
sudo rpm --import RPM-GPG-KEY-CyberArk
rpm -q gpg-pubkey --qf '%{NAME}-%{VERSION}  %{SUMMARY}\n'
rpm -Kv ~/pta/pta-selinux-policy-15.2.2-2.el9.noarch.rpm
```

La llave `08beaa44` es de Cyber-Ark Software Ltd. y todas las comprobaciones salen en `OK`:

![Firma verificada](../img/03-firma-verificada.png)
