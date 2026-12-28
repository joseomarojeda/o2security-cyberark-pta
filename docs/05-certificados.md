# Paso 5. Certificados de PTA y del PVWA

PTA y el PVWA se comunican por HTTPS en los dos sentidos, así que cada uno debe confiar en el certificado del otro. El PVWA usa uno autofirmado, y el de fábrica de PTA solo incluía la IP. En el laboratorio no había una autoridad certificadora (CA), así que instalé una en el dominio y con ella firmé el certificado de PTA.

## PTA confía en el PVWA

Descargué el certificado del PVWA desde PTA:

```bash
cd ~
echo | openssl s_client -connect o2securityp01.o2security.com:443 2>/dev/null | openssl x509 -out pvwa.crt
openssl x509 -in pvwa.crt -noout -subject -issuer -dates -fingerprint -sha1 -ext subjectAltName
```

Antes de confiar en él comparé la huella con la que muestra el propio PVWA. Es la misma en los dos lados:

```powershell
Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject, Thumbprint, NotAfter
```

![Huella del certificado en el PVWA](../img/05-huella-pvwa.png)

PTA 15.2.2 trae dos versiones de Java, cada una con su almacén de certificados. Lo importé en las dos, con un respaldo antes. `changeit` es la contraseña de fábrica de esos almacenes:

```bash
for V in jre17 jre21; do
  J=/opt/pta/jvm/$V
  sudo cp -a $J/lib/security/cacerts $J/lib/security/cacerts.bak
  sudo $J/bin/keytool -importcert -noprompt -alias pvwa-o2security -file ~/pvwa.crt -keystore $J/lib/security/cacerts -storepass changeit
  sudo $J/bin/keytool -list -alias pvwa-o2security -keystore $J/lib/security/cacerts -storepass changeit
done
```

![Certificado del PVWA importado en los dos almacenes](../img/05-importar-pvwa.png)

El error de `curl` al final de la captura está explicado en [HALLAZGOS.md](../HALLAZGOS.md).

## Solicitud de certificado de PTA

PTA tiene un menú de utilerías. La opción 14 genera la solicitud (CSR) y la 15 instala el certificado ya firmado:

```bash
sudo /opt/pta/utility/run.sh
```

![Menú de utilerías de PTA](../img/05-menu-utilerias.png)

En la opción 14 el código de país va en dos letras (`MX`). El nombre compartido para DR lo dejé vacío, porque solo tengo un PTA. En los nombres alternativos puse el nombre completo y la IP:

```
dns:o2securitypta01.o2security.com,ip:192.168.100.36
```

![Solicitud creada](../img/05-csr-creado.png)

La solicitud sale en pantalla. La copié al controlador de dominio como `C:\Temp\pta\pta.csr` y revisé que hubiera llegado completa:

```powershell
certutil -dump C:\Temp\pta\pta.csr | Select-String "CN=","DNS Name","IP Address","Public Key Length","Signature matches"
```

![Solicitud verificada en el DC](../img/05-csr-verificado.png)

En esa captura `CertSvc` todavía no existe, porque aún no instalaba la CA.

## Autoridad certificadora en el dominio

En `O2SECURITYDC01`, desde Server Manager:

1. En **Manage > Add Roles and Features** marqué **Active Directory Certificate Services**, solo con el servicio **Certification Authority**.
2. Al terminar abrí **Configure Active Directory Certificate Services** con la cuenta de administrador del dominio.
3. Elegí **Enterprise CA**, **Root CA** y una llave privada nueva.
4. Usé RSA de 4096 bits con SHA256, el nombre `O2SECURITY-ROOT-CA` y 10 años de vigencia.

![Configuración de la CA](../img/05-adcs-confirmacion.png)

El equivalente en PowerShell:

```powershell
Install-WindowsFeature ADCS-Cert-Authority -IncludeManagementTools
Install-AdcsCertificationAuthority -CAType EnterpriseRootCa -CACommonName "O2SECURITY-ROOT-CA" -KeyLength 4096 -HashAlgorithmName SHA256 -CryptoProviderName "RSA#Microsoft Software Key Storage Provider" -ValidityPeriod Years -ValidityPeriodUnits 10
```

La CA responde y tiene la plantilla `WebServer`. El `Access is denied` de esa línea se refiere a la inscripción automática, que aquí no se usa:

![CA en servicio](../img/05-adcs-verificado.png)

## Firma del certificado

```powershell
cd C:\Temp\pta
certreq -submit -config "O2SECURITYDC01.o2security.com\O2SECURITY-ROOT-CA" -attrib "CertificateTemplate:WebServer" pta.csr pta.cer
certutil "-ca.cert" root-der.cer
certutil -f -encode root-der.cer root.cer
scp C:\Temp\pta\pta.cer C:\Temp\pta\root.cer lab@192.168.100.36:/home/lab/
```

![Certificados emitidos](../img/05-certificado-emitido.png)

Ya en PTA revisé la cadena y los nombres antes de instalarlo:

```bash
cd ~
openssl x509 -in root.cer -out root.crt
openssl x509 -in pta.cer -out pta.crt
openssl verify -CAfile root.crt pta.crt
openssl x509 -in pta.crt -noout -subject -issuer -dates -ext subjectAltName,extendedKeyUsage
```

![Cadena válida](../img/05-cadena-ok.png)

![Nombre e IP en el certificado](../img/05-certificado-san.png)

Vence el 27 de diciembre de 2028. Para esa fecha hay que repetir la solicitud y la firma.

## Instalación en PTA

De nuevo en `sudo /opt/pta/utility/run.sh`, con la opción 15:

| Pregunta | Respuesta |
|---|---|
| PTA Server Certificate | `/home/lab/pta.crt` |
| Root Certificate | `y`, `/home/lab/root.crt` |
| Intermediate certificate(s) | `n`, porque la CA raíz firma directo |

La utilería avisa que necesita credenciales de administrador del Vault, pero en mi caso no las pidió. Todavía no había corrido el asistente de configuración.

![Cadena instalada](../img/05-cadena-instalada.png)

## El PVWA confía en PTA

La CA no llegó sola al PVWA, así que la importé a mano en una consola de administrador:

```powershell
scp lab@192.168.100.36:root.crt C:\Users\Public\
certutil -addstore Root C:\Users\Public\root.crt
certutil -store Root O2SECURITY-ROOT-CA
```

## Verificación

Desde PTA, su propio certificado y la conexión al PVWA:

```bash
echo | openssl s_client -connect o2securitypta01.o2security.com:443 -CAfile ~/root.crt 2>/dev/null | grep -E "subject=|issuer=|Verify return code"
curl -sS --cacert ~/pvwa.crt -o /dev/null -w '%{http_code}\n' https://o2securityp01.o2security.com/PasswordVault/
```

![Verificación desde PTA](../img/05-verificacion-pta.png)

Desde el PVWA, con una cuenta del dominio:

```powershell
curl.exe https://o2securitypta01.o2security.com/
```

![El PVWA acepta el certificado de PTA](../img/05-pvwa-confia.png)

El 404 lo contesta PTA porque la raíz del sitio no tiene página. La conexión se estableció sin errores de certificado, que es lo que quería comprobar.
