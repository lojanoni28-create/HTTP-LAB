# Secure Web Access (HTTPS) in Apache

Practice on configuring a secure web server using **HTTPS** in Apache2 over an automated infrastructure with **Vagrant** and **VirtualBox**.

## Activity Description

The objective of this practice is to enable encrypted communications on the **Apache** web server using self-signed digital certificates generated with **OpenSSL** (including SAN extensions for *wildcard* support and specific domains). Additionally, the server is secured using the **UFW** firewall, private key permissions are protected, and an automatic redirection of all HTTP (`80/TCP`) traffic to HTTPS (`443/TCP`) is established.

## Network Scenario and Infrastructure

The lab deploys two virtual machines based on `debian/bookworm64` connected via a private network:

| Machine | Hostname | IP Address | Main Services |
| :--- | :--- | :--- | :--- |
| `dns` | `ns1.olimpo.test` | `192.168.57.10` | Authoritative DNS Server (**BIND9**) for the `olimpo.test` zone |
| `web` | `mercurio.olimpo.test` | `192.168.57.11` | Web Server (**Apache2 + mod_ssl**) and Firewall (**UFW**) |

### Configured Virtual Hosts

- **Apolo:** [`https://apolo.olimpo.test`](https://apolo.olimpo.test) — Automatic redirection from `http://apolo.olimpo.test`
- **Atenea:** [`https://atenea.olimpo.test`](https://atenea.olimpo.test) — Automatic redirection from `http://atenea.olimpo.test`

## Prerequisites

To deploy and test this environment locally, the following are required:

- **VirtualBox** (virtualization provider).
- **Vagrant** (orchestration and provisioning of virtual machines).
- **Git** (version control).
- **Hurl** *(optional)*, to run automated HTTP/HTTPS verification tests.

## Repository Structure

```
.
├── doc/                                    # Step-by-step detailed documentation and screenshots
│   └── README.md
├── files/                                  # Configuration files and websites
│   ├── apolo.olimpo.test/                  # DocumentRoot of the Apolo virtual host
│   │   ├── messages/
│   │   ├── privado/
│   │   ├── solo-dominio/
│   │   ├── solo-ip/
│   │   ├── apolo.html
│   │   ├── apolo1.txt
│   │   ├── apolo2.txt
│   │   └── index.html
│   ├── atenea.olimpo.test/                 # DocumentRoot of the Atenea virtual host
│   │   ├── messages/
│   │   ├── atenea.html
│   │   ├── atenea1.txt
│   │   └── atenea2.txt
│   ├── mercurio.olimpo.test/               # Apache configurations and OpenSSL templates
│   │   ├── apache2.conf
│   │   ├── apolo.olimpo.test.conf
│   │   ├── apolo.olimpo.test.ssl.conf
│   │   ├── atenea.cnf
│   │   ├── atenea.olimpo.test
│   │   ├── atenea.olimpo.test.conf
│   │   ├── atenea.olimpo.test.ssl.conf
│   │   ├── olimpo.cnf
│   │   └── resolv.conf
│   └── ns1.olimpo.test/                    # Zone files and DNS configuration (BIND9)
│       ├── 192.168.57.dns
│       ├── named
│       ├── named.conf.local
│       ├── named.conf.options
│       ├── olimpo.test.dns
│       └── resolv.conf
├── .gitignore
├── apache2-provision.sh                    # Automatic provisioning script for the web server
├── dns-provision.sh                        # Automatic provisioning script for the DNS server
├── Vagrantfile                             # Network definition, synced folders, and VMs
└── README.md                               # General repository documentation
```
