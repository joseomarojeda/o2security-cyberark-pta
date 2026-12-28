# Paso 2. Registro DNS y hora

PTA compara la hora de los eventos que recibe, así que su reloj tiene que coincidir con el del Vault y el PVWA. En este paso registré el servidor en el DNS del laboratorio y lo puse a tomar la hora del DC, igual que los demás.

## Registro DNS

En el DC, con PowerShell como administrador:

```powershell
Add-DnsServerResourceRecordA -Name "O2SECURITYPTA01" -ZoneName "o2security.com" -IPv4Address 192.168.100.36 -CreatePtr
```

Por interfaz gráfica es en DNS Manager > Forward Lookup Zones > o2security.com > New Host (A), con la casilla **Create associated pointer (PTR) record** marcada.

![Registro de PTA en el DNS](../img/02-registro-dns.png)

## Hora

Oracle Linux ya trae chrony, así que no instalé nada. El reloj todavía no estaba sincronizado (`System clock synchronized: no`):

```bash
rpm -q chrony
timedatectl
```

![Hora sin sincronizar](../img/02-hora-antes.png)

Guardé una copia de la configuración, desactivé los servidores de internet y agregué el DC:

```bash
sudo cp /etc/chrony.conf /etc/chrony.conf.bak
sudo sed -i -E 's/^(pool|server) /#&/' /etc/chrony.conf
echo "server 192.168.100.30 iburst" | sudo tee -a /etc/chrony.conf
echo "maxdistance 16.0" | sudo tee -a /etc/chrony.conf
sudo systemctl restart chronyd
```

El DC usa su propio reloj como referencia y anuncia un margen de error de unos 10 segundos. chrony descarta por omisión las fuentes con más de 3 segundos de margen, por eso agregué `maxdistance`.

## Verificación

```bash
chronyc sources
timedatectl
getent hosts 192.168.100.36
getent hosts o2securityv01.o2security.com
getent hosts o2securityp01.o2security.com
```

El `^*` indica que el DC es la fuente de hora en uso. PTA también resuelve al Vault y al PVWA:

![Hora sincronizada y nombres](../img/02-hora-y-nombres.png)
