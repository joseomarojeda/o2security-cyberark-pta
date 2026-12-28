<h1><img src="img/titulo.svg" width="100%" alt="PTA de CyberArk PAM 15.2, laboratorio O2SECURITY.COM"></h1>

En este repositorio documento cómo agrego PTA (Privileged Threat Analytics) a mi laboratorio de CyberArk PAM Self-Hosted 15.2. PTA revisa la actividad de las cuentas privilegiadas y avisa cuando algo se sale de lo normal, por ejemplo un acceso al Vault a una hora en la que ese usuario nunca entra.

Cada paso lleva la explicación, los comandos que usé y capturas del resultado. Los problemas que salgan van en [HALLAZGOS.md](HALLAZGOS.md), con su causa y su solución.

> En construcción. La tabla de pasos indica qué está terminado.

**Serie del laboratorio:** este repositorio es la cuarta parte.

| # | Repositorio | Contenido |
|---|---|---|
| 1 | [o2security-ad-dns](https://github.com/joseomarojeda/o2security-ad-dns) | Dominio, DNS, OU, grupos y cuentas para el PAM |
| 2 | [o2security-cyberark-pam](https://github.com/joseomarojeda/o2security-cyberark-pam) | Vault, PVWA, CPM y PSM |
| 3 | [o2security-cyberark-dr-vault](https://github.com/joseomarojeda/o2security-cyberark-dr-vault) | DR Vault, replicación, failover y failback |
| 4 | **o2security-cyberark-pta** (este) | PTA, detección de actividad inusual |

## Arquitectura

![Arquitectura de PTA: el Vault le envía eventos y las alertas se ven en el PVWA](img/arquitectura.svg)

El Vault le manda sus eventos a PTA por syslog. PTA los analiza y las alertas se consultan en el PVWA. Para leer la actividad guardada, PTA también entra al Vault con su propio usuario por el puerto 1858.

## Servidores

| Servidor | IP | Función | Sistema operativo |
|---|---|---|---|
| `O2SECURITYDC01` | 192.168.100.30 | Controlador de dominio, DNS, hora y CA | Windows Server 2025 |
| `O2SECURITYV01` | 192.168.100.31 | Vault principal | Windows Server 2025 |
| `O2SECURITYP01` | 192.168.100.32 | PVWA y CPM | Windows Server 2025 |
| `O2SECURITYPS01` | 192.168.100.33 | PSM | Windows Server 2025 |
| `O2SECURITYDR01` | 192.168.100.34 | DR Vault | Windows Server 2025 |
| `O2SECURITYPTA01` | 192.168.100.36 | PTA (nuevo) | Oracle Linux 9.8 |

Todos son máquinas virtuales de VMware. PTA es el único servidor Linux del laboratorio.

## Requisitos de PTA

- Linux de la familia Red Hat en instalación mínima, sin paquetes adicionales.
- 8 vCPU, 16 GB de RAM y 500 GB de disco.
- La hora sincronizada con el resto de los servidores.
- Comunicación con el Vault por el puerto 1858 y con el PVWA por el 443.
- Licencia de PTA.

## Licencia

La licencia de mi Vault no incluye PTA. La de PTA me la entregaron en un archivo aparte, y ese archivo se carga en el servidor de PTA después de instalarlo. El `License.xml` del Vault se queda como está.

## Pasos

| # | Paso | Estado |
|---|---|---|
| 1 | [Máquina virtual e instalación de Linux](docs/01-instalacion-linux.md) | Terminado |
| 2 | [Registro DNS y hora](docs/02-dns-y-hora.md) | Terminado |
| 3 | [Paquetes previos y revisión del instalador](docs/03-paquetes-e-instalador.md) | Terminado |
| 4 | [Instalación de PTA](docs/04-instalacion-pta.md) | Terminado |
| 5 | [Certificados de PTA y del PVWA](docs/05-certificados.md) | Terminado |
| 6 | Asistente de configuración: conexión con el Vault y el PVWA | Pendiente |
| 7 | Carga de la licencia de PTA | Pendiente |
| 8 | Envío de eventos del Vault a PTA | Pendiente |
| 9 | PTA en el PVWA | Pendiente |
| 10 | Prueba de detección | Pendiente |

## Estructura del repositorio

```
.
├── README.md
├── HALLAZGOS.md
├── docs/      un archivo por paso
├── scripts/   los comandos de cada paso
└── img/       capturas, nombradas por número de paso
```

## Lo que no está en el repositorio

No hay contraseñas, certificados con llave privada, archivos de licencia ni instaladores de CyberArk. El `.gitignore` los excluye por si alguno llega a caer en la carpeta. Las IPs son de mi red de laboratorio.
