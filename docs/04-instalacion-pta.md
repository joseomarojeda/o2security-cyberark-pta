# Paso 4. Instalación de PTA

Con el sistema listo y el paquete verificado, saqué un snapshot de la máquina virtual y ejecuté el instalador.

## Instalación

```bash
cd ~/pta
chmod +x pta_installer.sh
sudo ./pta_installer.sh
```

El instalador pide confirmar con `Y` y muestra una nota: los paquetes del sistema operativo y el firewall quedan a cargo de quien administra el servidor. Después ejecuta cada tarea y muestra su resultado.

![Instalación completada](../img/04-instalacion-completa.png)

Antes de reiniciar busqué errores en el log. No salió ninguno:

```bash
sudo grep -iE 'fail|error|ended with code [^0]' /tmp/pta_upgrade.log | tail -30
cp /tmp/pta_upgrade.log ~/
sudo reboot
```

![Log sin errores](../img/04-log-sin-errores.png)

## Revisión después del reinicio

```bash
uname -r
getenforce
sudo semodule -lfull | grep pta
systemctl is-enabled appmgr
sudo ss -tlnup
```

El kernel sigue siendo RHCK, SELinux está en `Enforcing` y las políticas de PTA quedaron cargadas:

```
200 pta               pp
200 pta_drfilessync   pp
200 ptadb             pp
200 ptaproxy          pp
200 ptaq              pp
200 ptaq_port         cil
200 ptaweb            pp
```

El servicio `appmgr`, el que administra PTA, aparece como `disabled`. Es lo esperado en este punto, porque falta correr el asistente de configuración.

## Firewall

PTA escucha en varios puertos. Por fuera solo hace falta la web, así que abrí HTTP y HTTPS, y quité `cockpit` y `dhcpv6-client`, que no uso:

```bash
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --permanent --remove-service=cockpit
sudo firewall-cmd --permanent --remove-service=dhcpv6-client
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
```

![Reglas del firewall](../img/04-firewall.png)

## Verificación

Desde el navegador, el servidor ya contesta en el puerto 443. El 404 aparece porque la dirección llevaba la ruta del PVWA, que no existe en PTA. El aviso "Not secure" es por el certificado que trae de fábrica:

![Respuesta web de PTA](../img/04-prueba-web.png)

En System Health del PVWA, PTA todavía aparece como **Not installed**, porque falta registrarlo:

![System Health antes de configurar PTA](../img/04-system-health-antes.png)
