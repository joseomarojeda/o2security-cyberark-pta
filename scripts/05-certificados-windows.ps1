# Paso 5. Certificados, parte de Windows. Ejecutar por bloques, como administrador.

# --- En O2SECURITYDC01: CA del dominio ---
Install-WindowsFeature ADCS-Cert-Authority -IncludeManagementTools
Install-AdcsCertificationAuthority -CAType EnterpriseRootCa -CACommonName "O2SECURITY-ROOT-CA" -KeyLength 4096 -HashAlgorithmName SHA256 -CryptoProviderName "RSA#Microsoft Software Key Storage Provider" -ValidityPeriod Years -ValidityPeriodUnits 10
Get-Service CertSvc
certutil -ping
certutil -CATemplates | Select-String WebServer

# --- En O2SECURITYDC01: firma de la solicitud de PTA (C:\Temp\pta\pta.csr) ---
cd C:\Temp\pta
certutil -dump pta.csr | Select-String "CN=","DNS Name","IP Address","Public Key Length","Signature matches"
certreq -submit -config "O2SECURITYDC01.o2security.com\O2SECURITY-ROOT-CA" -attrib "CertificateTemplate:WebServer" pta.csr pta.cer
certutil "-ca.cert" root-der.cer
certutil -f -encode root-der.cer root.cer
scp C:\Temp\pta\pta.cer C:\Temp\pta\root.cer lab@192.168.100.36:/home/lab/

# --- En O2SECURITYP01: confianza en la CA ---
scp lab@192.168.100.36:root.crt C:\Users\Public\
certutil -addstore Root C:\Users\Public\root.crt
certutil -store Root O2SECURITY-ROOT-CA

# --- En O2SECURITYP01, con una cuenta del dominio: prueba ---
curl.exe https://o2securitypta01.o2security.com/
