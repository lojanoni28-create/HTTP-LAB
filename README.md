# Acceso Web Seguro (HTTPS) en Apache

Práctica de configuración de un servidor web seguro mediante **HTTPS** en Apache2 sobre una infraestructura automatizada con **Vagrant** y **VirtualBox**.

## Descripción de la actividad

El objetivo de esta práctica es habilitar comunicaciones cifradas en el servidor web **Apache** utilizando certificados digitales autofirmados generados con **OpenSSL** (incluyendo extensiones SAN para soporte *wildcard* y dominios específicos). Además, se asegura el servidor mediante el cortafuegos **UFW**, se protegen los permisos de las claves privadas y se establece una redirección automática de todo el tráfico HTTP (`80/TCP`) hacia HTTPS (`443/TCP`).

## Escenario de red e infraestructura

El laboratorio despliega dos máquinas virtuales basadas en `debian/bookworm64` conectadas a través de una red privada:

| Máquina | Hostname | Dirección IP | Servicios principales |
| :--- | :--- | :--- | :--- |
| `dns` | `ns1.olimpo.test` | `192.168.57.10` | Servidor DNS (**BIND9**) autoritativo para la zona `olimpo.test` |
| `web` | `mercurio.olimpo.test` | `192.168.57.11` | Servidor Web (**Apache2 + mod_ssl**) y Cortafuegos (**UFW**) |

### Sitios virtuales configurados

* **Apolo:** [`https://apolo.olimpo.test`](https://apolo.olimpo.test) — Redirección automática desde `http://apolo.olimpo.test`
* **Atenea:** [`https://atenea.olimpo.test`](https://atenea.olimpo.test) — Redirección automática desde `http://atenea.olimpo.test`

## Requisitos previos

Para desplegar y probar este entorno en local es necesario contar con:

* **VirtualBox** (proveedor de virtualización).
* **Vagrant** (orquestación y aprovisionamiento de las máquinas virtuales).
* **Git** (control de versiones).
* **Hurl** *(opcional)*, para ejecutar los tests automatizados de verificación HTTP/HTTPS.

## Estructura del repositorio

```
.
├── doc/                                    # Documentación detallada paso a paso y capturas
│   └── README.md
├── files/                                  # Archivos de configuración y sitios web
│   ├── apolo.olimpo.test/                  # DocumentRoot del sitio virtual Apolo
│   │   ├── messages/
│   │   ├── privado/
│   │   ├── solo-dominio/
│   │   ├── solo-ip/
│   │   ├── apolo.html
│   │   ├── apolo1.txt
│   │   ├── apolo2.txt
│   │   └── index.html
│   ├── atenea.olimpo.test/                 # DocumentRoot del sitio virtual Atenea
│   │   ├── messages/
│   │   ├── atenea.html
│   │   ├── atenea1.txt
│   │   └── atenea2.txt
│   ├── mercurio.olimpo.test/               # Configuraciones de Apache y plantillas OpenSSL
│   │   ├── apache2.conf
│   │   ├── apolo.olimpo.test.conf
│   │   ├── apolo.olimpo.test.ssl.conf
│   │   ├── atenea.cnf
│   │   ├── atenea.olimpo.test
│   │   ├── atenea.olimpo.test.conf
│   │   ├── atenea.olimpo.test.ssl.conf
│   │   ├── olimpo.cnf
│   │   └── resolv.conf
│   └── ns1.olimpo.test/                    # Archivos de zona y configuración DNS (BIND9)
│       ├── 192.168.57.dns
│       ├── named
│       ├── named.conf.local
│       ├── named.conf.options
│       ├── olimpo.test.dns
│       └── resolv.conf
├── .gitignore
├── apache2-provision.sh                    # Script de aprovisionamiento automático del servidor web
├── dns-provision.sh                        # Script de aprovisionamiento automático del servidor DNS
├── Vagrantfile                             # Definición de red, carpetas sincronizadas y VMs
└── README.md                               # Documentación general del repositorio
