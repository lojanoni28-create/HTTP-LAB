# Documentation: Secure Web Access (HTTPS) Configuration

This document details step-by-step the configuration process of the **Apache2** secure web server with **SSL/TLS** on the `mercurio.olimpo.test` (`192.168.57.11`) machine, along with the verification evidence for each phase.

---

## 1. Prerequisites and Firewall Configuration (UFW)

Starting from the fully functional infrastructure of the previous lab (DNS server `ns1.olimpo.test` and Apache web server on `mercurio.olimpo.test`), the **UFW** firewall is installed and enabled, allowing only incoming connections via **SSH** (`22/tcp`) and the **Apache Full** profile (ports `80/tcp` and `443/tcp`).

```
sudo apt install ufw
sudo ufw allow ssh
sudo ufw allow "Apache Full"
sudo ufw enable
sudo ufw status
```

<img width="1113" height="216" alt="Screenshot 2026-12-04 093343" src="https://github.com/user-attachments/assets/2c39c0c6-92ab-4537-9d05-6eb96fac4965" />

---

## 2. Creation of the Self-Signed SSL Certificate

### 2.1. Generation of a Basic SSL Certificate
First, a self-signed digital certificate under the X.509 standard with a 2048-bit RSA private key is generated using **OpenSSL**, interactively entering the identifying fields (*Distinguished Name*) with the wildcard *Common Name* `*.olimpo.test`:

```
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.key \
  -out /etc/ssl/certs/olimpo.test.crt
```

<img width="1119" height="632" alt="Screenshot 2026-12-04 095402" src="https://github.com/user-attachments/assets/dba54e61-d184-4fdc-b2a1-641cd74733f8" />

### 2.2. Generation of a Certificate with SAN Extension (`olimpo.cnf`)
Since modern browsers require the **Subject Alternative Name (SAN)** extension to validate domain names without additional errors, the `olimpo.cnf` configuration file (and its equivalent for `atenea.cnf`) is defined with the wildcard DNS entries, and the key/certificate pair is generated in a single step:

```
[req]
default_bits       = 2048
prompt             = no
default_md         = sha256
req_extensions     = req_ext
x509_extensions    = v3_ca
distinguished_name = dn

[dn]
C  = ES
ST = Andalucía
L  = Granada
O  = Olimpo SA
OU = OlimpoDev
CN = *.olimpo.test

[req_ext]
subjectAltName = @alt_names

[v3_ca]
subjectAltName = @alt_names

[alt_names]
DNS.1 = *.olimpo.test
DNS.2 = olimpo.test
```

Execution of the command using the configuration file:

```
sudo openssl req -x509 -nodes -days 825 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.test.key \
  -out /etc/ssl/certs/olimpo.test.crt \
  -config olimpo.cnf
```

<img width="1110" height="398" alt="Screenshot 2026-12-04 095948" src="https://github.com/user-attachments/assets/0d48502c-5dde-4ab9-a3c0-66a1eb549fea" />

### 2.3. Verification of the Subject Alternative Name (SAN)
Before associating the certificate with Apache, its contents are inspected to confirm that the SAN entries were recorded correctly:

```
openssl x509 -in /etc/ssl/certs/olimpo.test.crt -noout -text | grep -A 2 "Subject Alternative Name"
```

<img width="1107" height="102" alt="Screenshot 2026-12-04 100021" src="https://github.com/user-attachments/assets/e5dc1476-99c7-4434-8113-2bd5b72f2dbb" />

---

## 3. Securing Key Files

To protect the private key against unauthorized access, restrictive ownership and permissions are set for both the private key and the public certificate:

```
sudo chown root:ssl-cert /etc/ssl/private/olimpo.test.key
sudo chmod 640 /etc/ssl/private/olimpo.test.key
sudo chown root:root /etc/ssl/certs/olimpo.test.crt
sudo chmod 644 /etc/ssl/certs/olimpo.test.crt
```

---

## 4. Configuring Apache to Use SSL and HTTP → HTTPS Redirection

Secure configuration files are created for port `443` (`apolo.olimpo.test.ssl.conf` and `atenea.olimpo.test.ssl.conf`), enabling `SSLEngine on`, linking the `/etc/ssl/certs/olimpo.test.crt` and `/etc/ssl/private/olimpo.test.key` files, and enforcing `SSLRequireSSL` in their root directories.

Likewise, the port `80` VirtualHosts (`apolo.olimpo.test.conf` and `atenea.olimpo.test.conf`) are modified by adding the `Redirect / https://<domain>/` directive to automatically redirect all unencrypted HTTP traffic to HTTPS.

Next, the `ssl` module is enabled, the new secure sites are activated, the Apache syntax is verified, and the service is reloaded:

```
sudo a2enmod ssl
sudo a2ensite apolo.olimpo.test.ssl.conf
sudo a2ensite atenea.olimpo.test.ssl.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

<img width="1109" height="273" alt="Screenshot 2026-12-04 102150" src="https://github.com/user-attachments/assets/e08fa001-f200-4f33-b713-ed5ffb922051" />

---

## 5. Verification of Secure Access in the Browser

When accessing both websites via the browser (both by typing `https://` directly and by entering via `http://` and checking the automatic redirection), the expected warning (`NET::ERR_CERT_AUTHORITY_INVALID`) is displayed as it is a self-signed certificate not issued by a trusted public Certificate Authority, confirming that the server delivers the certificate correctly.

### 5.1. Access to `https://apolo.olimpo.test`

<img width="1919" height="1079" alt="Screenshot 2026-12-05 175415" src="https://github.com/user-attachments/assets/9711d08b-b311-41e9-9d5c-3f6b404c13a0" />

### 5.2. Access to `https://atenea.olimpo.test`

<img width="1919" height="1079" alt="Screenshot 2026-12-05 175410" src="https://github.com/user-attachments/assets/baef7d6f-40ac-4bd1-a56b-d749662dab81" />
