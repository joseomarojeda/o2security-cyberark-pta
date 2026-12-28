# Paso 2. Registro DNS de PTA. Ejecutar en O2SECURITYDC01 como administrador.
Add-DnsServerResourceRecordA -Name "O2SECURITYPTA01" -ZoneName "o2security.com" -IPv4Address 192.168.100.36 -CreatePtr

# Verificación
Resolve-DnsName O2SECURITYPTA01.o2security.com
Resolve-DnsName 192.168.100.36
