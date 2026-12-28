#!/bin/bash
# Paso 5. Certificados, parte de Linux. Ejecutar línea por línea en O2SECURITYPTA01.

# Certificado del PVWA (comparar la huella con la del servidor antes de importarlo)
cd ~
echo | openssl s_client -connect o2securityp01.o2security.com:443 2>/dev/null | openssl x509 -out pvwa.crt
openssl x509 -in pvwa.crt -noout -subject -issuer -dates -fingerprint -sha1 -ext subjectAltName

# Importarlo en los dos Java de PTA
for V in jre17 jre21; do
  J=/opt/pta/jvm/$V
  sudo cp -a $J/lib/security/cacerts $J/lib/security/cacerts.bak
  sudo $J/bin/keytool -importcert -noprompt -alias pvwa-o2security -file ~/pvwa.crt -keystore $J/lib/security/cacerts -storepass changeit
  sudo $J/bin/keytool -list -alias pvwa-o2security -keystore $J/lib/security/cacerts -storepass changeit
done

# Solicitud de certificado: opción 14
sudo /opt/pta/utility/run.sh

# Con pta.cer y root.cer ya copiados desde el DC
openssl x509 -in root.cer -out root.crt
openssl x509 -in pta.cer -out pta.crt
openssl verify -CAfile root.crt pta.crt
openssl x509 -in pta.crt -noout -subject -issuer -dates -ext subjectAltName,extendedKeyUsage

# Instalación del certificado: opción 15
sudo /opt/pta/utility/run.sh

# Verificación
echo | openssl s_client -connect o2securitypta01.o2security.com:443 -CAfile ~/root.crt 2>/dev/null | grep -E "subject=|issuer=|Verify return code"
curl -sS --cacert ~/pvwa.crt -o /dev/null -w '%{http_code}\n' https://o2securityp01.o2security.com/PasswordVault/
