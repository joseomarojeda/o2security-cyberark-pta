# Paso 1. Máquina virtual e instalación de Linux

PTA es el único componente del laboratorio que corre en Linux. Usé Oracle Linux 9.8, que es compatible con Red Hat, en una máquina virtual dedicada. CyberArk pide que el sistema se instale con el perfil mínimo y sin paquetes adicionales.

## Configuración aplicada

| Parámetro | Valor |
|---|---|
| Sistema operativo | Oracle Linux 9.8, Minimal Install |
| Kernel | RHCK `5.14.0-687.5.3.el9_8` |
| Nombre del equipo | `o2securitypta01.o2security.com` |
| Recursos | 8 vCPU, 16 GB de RAM, 500 GB de disco |
| IP | `192.168.100.36/24` |
| Puerta de enlace | `192.168.100.1` |
| DNS | `192.168.100.30` (el DC) |
| Zona horaria | America/Mexico_City |
| Usuario de administración | `lab`, con sudo |

## Máquina virtual

La creé en VMware con el ISO `OracleLinux-R9-U8-x86_64-dvd.iso`:

![Configuración de la máquina virtual](../img/01-config-vm.png)

## Instalación

En Software Selection elegí **Minimal Install**, sin nada adicional. En Installation Destination usé **Custom** para darle a `/` casi todo el disco, porque PTA se instala en `/opt`:

| Punto de montaje | Tamaño |
|---|---|
| `/boot/efi` | 600 MiB |
| `/boot` | 1 GiB |
| `swap` | 8 GiB |
| `/` | 490.41 GiB |

![Particionado](../img/01-particionado.png)

En Network & Host Name puse el nombre y la IP fija:

![Red](../img/01-red-instalador.png)

En Time & Date elegí la zona horaria de la Ciudad de México. Al crear el usuario `lab` marqué la opción de administrador. Así quedó el resumen antes de instalar:

![Resumen de la instalación](../img/01-resumen-instalacion.png)

## Cambio de kernel

Oracle Linux arranca con su propio kernel, UEK. Lo cambié por RHCK, el compatible con Red Hat (hallazgo #2):

```bash
uname -r
ls /boot/vmlinuz-*
sudo grubby --set-default /boot/vmlinuz-5.14.0-687.5.3.el9_8.x86_64
sudo grubby --default-kernel
sudo reboot
```

## Verificación

Antes del cambio de kernel revisé el perfil instalado, el disco y los permisos de `lab`:

```bash
hostname
sudo whoami
lsblk
sudo sed -n '/^%packages/,/^%end/p' /root/anaconda-ks.cfg
```

El último comando debe mostrar solo `@^minimal-environment`:

![Perfil, disco y permisos](../img/01-verificacion.png)

Después del reinicio, el servidor ya usa RHCK y resuelve el dominio por medio del DC:

```bash
uname -r
cat /etc/resolv.conf
ping -c 2 o2security.com
```

![Kernel y DNS](../img/01-kernel-dns.png)
