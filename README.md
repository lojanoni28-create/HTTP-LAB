# Apache Virtual Hosts, Security & DNS Infrastructure Lab

## Overview
This repository contains an automated multi-machine infrastructure configured with **Vagrant** and **VirtualBox**. The project deploys two interconnected Linux virtual machines (**Debian Bookworm**) to demonstrate authoritative DNS zone delegation (forward and reverse), domain name aliasing, Apache2 name-based virtual hosting, and directory-level access control mechanisms.

The primary objective is to configure an authoritative **BIND9** DNS service and serve multiple virtual hosts (`apolo.olimpo.test` and `atenea.olimpo.test`) from a single Apache web server (`mercurio.olimpo.test`), implementing custom HTTP error handling (`401`, `403`, `404`), `.htaccess` overrides, **HTTP Basic Authentication**, and **IP/Domain-based authorization policies**.

## Architecture and Network Design
The environment is deployed on an isolated private network (`192.168.57.0/24`), with the host machine acting as the gateway (`192.168.57.1`):

| Node | Hostname | IP Address | Service Roles |
| :--- | :--- | :--- | :--- |
| **dns** | `ns1.olimpo.test` | `192.168.57.10` | Authoritative BIND9 DNS (Forward & Reverse zones), Forwarder (`1.1.1.1`), DNSSEC |
| **web** | `mercurio.olimpo.test` | `192.168.57.11` | Apache2 Web Server, Virtual Hosts (`apolo`, `atenea`), Access Control & Auth |
| **host** | Windows Host | `192.168.57.1` | VirtualBox Host-Only Gateway, Client testing (`curl` / `hurl`) |

## Virtual Hosts & Security Specifications

* **`apolo.olimpo.test`**:
  * **DocumentRoot:** `/var/www/apolo.olimpo.test`
  * **Directory Indexing:** Enabled (`Options Indexes FollowSymLinks`).
  * **Custom Error Documents:** Text string `"You do not have permission to access apolo.olimpo.test"` for `403 Forbidden`, and `/messages/404.html` for `404 Not Found`.
  * **Logging:** Independent access (`apolo.olimpo.test.access.log`) and error (`apolo.olimpo.test.error.log`) logs.
  * **Security Policies:**
    * **`/privado` (Basic Authentication via `.htaccess`):** Protected with `AllowOverride AuthConfig`. Uses `AuthType Basic` against `/etc/apache2/.htpasswd-apolo` (bcrypt-encrypted credentials for user `alumno`).
    * **`/solo-ip` (IP-Based Restriction):** Configured with `<RequireAll>` and `Require not ip 192.168.57.1`, blocking the host machine (`403 Forbidden`) while allowing internal network nodes such as `ns1.olimpo.test` (`200 OK`).
    * **`/solo-dominio` (Domain-Based Restriction):** Configured with `<RequireAll>` and `Require not host olimpo.test`, relying on reverse DNS lookups (`PTR`) to block clients within `olimpo.test` (`403 Forbidden`) while granting access to external clients like the host (`200 OK`).

* **`atenea.olimpo.test`**:
  * **DocumentRoot:** `/var/www/atenea.olimpo.test`
  * **Directory Indexing:** Disabled (`Options -Indexes`), returning `403 Forbidden` when no index file is requested.
  * **Custom Error Documents:** Text string `"You do not have permission to access atenea.olimpo.test"` for `403 Forbidden`, and `/messages/404.html` for `404 Not Found`.
  * **Logging:** Independent access and error logs.

## Repository Structure

```
.
├── README.md
├── Vagrantfile
├── dns-provision.sh
├── apache2-provision.sh
├── test-apolo.en.hurl
├── test-atenea.en.hurl
├── doc/
│   ├── README.md
│   └── images/
└── files/
    ├── apolo.olimpo.test/
    │   ├── messages/
    │   │   └── 404.html
    │   ├── privado/
    │   │   ├── .htaccess
    │   │   └── index.html
    │   ├── solo-ip/
    │   │   └── index.html
    │   ├── solo-dominio/
    │   │   └── index.html
    │   ├── apolo.html
    │   ├── apolo1.txt
    │   └── apolo2.txt
    ├── atenea.olimpo.test/
    │   ├── messages/
    │   │   └── 404.html
    │   ├── atenea.html
    │   ├── atenea1.txt
    │   └── atenea2.txt
    ├── mercurio.olimpo.test/
    │   ├── apache2.conf
    │   ├── apolo.olimpo.test.conf
    │   ├── atenea.olimpo.test.conf
    │   └── resolv.conf
    └── ns1.olimpo.test/
        ├── 192.168.57.dns
        ├── named
        ├── named.conf.local
        ├── named.conf.options
        ├── olimpo.test.dns
        └── resolv.conf
