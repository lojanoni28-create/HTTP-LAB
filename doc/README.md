# Documentación: Configuración de Acceso Web Seguro (HTTPS)

En este documento se detalla paso a paso el proceso de configuración del servidor web seguro **Apache2** con **SSL/TLS** en la máquina `mercurio.olimpo.test` (`192.168.57.11`), junto con las evidencias de verificación de cada fase.

---

## 1. Pre-requisitos y configuración del cortafuegos (UFW)

Partiendo de la infraestructura del laboratorio anterior completamente funcional (servidor DNS `ns1.olimpo.test` y servidor web Apache en `mercurio.olimpo.test`), se instala y habilita el cortafuegos **UFW** permitiendo únicamente las conexiones entrantes por **SSH** (`22/tcp`) y el perfil **Apache Full** (puertos `80/tcp` y `443/tcp`).

```
sudo apt install ufw
sudo ufw allow ssh
sudo ufw allow "Apache Full"
sudo ufw enable
sudo ufw status
```

<img width="1113" height="216" alt="Screenshot 2026-12-04 093343" src="https://github.com/user-attachments/assets/2c39c0c6-92ab-4537-9d05-6eb96fac4965" />

---

## 2. Creación del certificado SSL autofirmado

### 2.1. Generación de certificado SSL básico
En primer lugar, se genera un certificado digital autofirmado bajo el estándar X.509 con una clave privada RSA de 2048 bits mediante **OpenSSL**, introduciendo de forma interactiva los campos identificativos (*Distinguished Name*) con el *Common Name* comodín `*.olimpo.test`:

```
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.key \
  -out /etc/ssl/certs/olimpo.test.crt
```

<img width="1119" height="632" alt="Screenshot 2026-12-04 095402" src="https://github.com/user-attachments/assets/dba54e61-d184-4fdc-b2a1-641cd74733f8" />

### 2.2. Generación de certificado con extensión SAN (`olimpo.cnf`)
Dado que los navegadores actuales exigen la extensión **Subject Alternative Name (SAN)** para validar los nombres de dominio sin errores adicionales, se define el archivo de configuración `olimpo.cnf` (y su equivalente para `atenea.cnf`) con las entradas DNS comodín y se genera el par clave/certificado en un único paso:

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

Ejecución del comando utilizando el archivo de configuración:

```
sudo openssl req -x509 -nodes -days 825 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.test.key \
  -out /etc/ssl/certs/olimpo.test.crt \
  -config olimpo.cnf
```

<img width="1110" height="398" alt="Screenshot 2026-12-04 095948" src="https://github.com/user-attachments/assets/0d48502c-5dde-4ab9-a3c0-66a1eb549fea" />

### 2.3. Verificación del Subject Alternative Name (SAN)
Antes de asociar el certificado a Apache, se inspecciona su contenido para confirmar que las entradas SAN quedaron grabadas correctamente:

```
openssl x509 -in /etc/ssl/certs/olimpo.test.crt -noout -text | grep -A 2 "Subject Alternative Name"
```

<img width="1107" height="102" alt="Screenshot 2026-12-04 100021" src="https://github.com/user-attachments/assets/e5dc1476-99c7-4434-8113-2bd5b72f2dbb" />

---

## 3. Asegurar los ficheros de claves

Para proteger la clave privada frente a accesos no autorizados, se ajustan los propietarios y permisos restrictivos tanto de la clave como del certificado público:

```
sudo chown root:ssl-cert /etc/ssl/private/olimpo.test.key
sudo chmod 640 /etc/ssl/private/olimpo.test.key
sudo chown root:root /etc/ssl/certs/olimpo.test.crt
sudo chmod 644 /etc/ssl/certs/olimpo.test.crt
```

---

## 4. Configuración de Apache para usar SSL y redirección HTTP → HTTPS

Se crean los ficheros de configuración seguros para el puerto `443` (`apolo.olimpo.test.ssl.conf` y `atenea.olimpo.test.ssl.conf`) activando `SSLEngine on`, enlazando los ficheros `/etc/ssl/certs/olimpo.test.crt` y `/etc/ssl/private/olimpo.test.key`, y forzando `SSLRequireSSL` en sus directorios raíz.

Asimismo, se modifican los VirtualHosts del puerto `80` (`apolo.olimpo.test.conf` y `atenea.olimpo.test.conf`) añadiendo la directiva `Redirect / https://<dominio>/` para redirigir automáticamente todo el tráfico HTTP sin cifrar hacia HTTPS.

A continuación, se habilita el módulo `ssl`, se activan los nuevos sitios seguros, se verifica la sintaxis de Apache y se recarga el servicio:

```
sudo a2enmod ssl
sudo a2ensite apolo.olimpo.test.ssl.conf
sudo a2ensite atenea.olimpo.test.ssl.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

<img width="1109" height="273" alt="Screenshot 2026-12-04 102150" src="https://github.com/user-attachments/assets/e08fa001-f200-4f33-b713-ed5ffb922051" />

---

## 5. Verificación de acceso seguro en el navegador

Al acceder a ambos sitios web mediante el navegador (tanto escribiendo `https://` directamente como entrando por `http://` y comprobando la redirección automática), se muestra la advertencia esperada (`NET::ERR_CERT_AUTHORITY_INVALID`) al tratarse de un certificado autofirmado no emitido por una Autoridad Certificadora pública de confianza, confirmando que el servidor entrega el certificado correctamente.

### 5.1. Acceso a `https://apolo.olimpo.test`

<img width="1919" height="1079" alt="Screenshot 2026-12-05 175415" src="https://github.com/user-attachments/assets/9711d08b-b311-41e9-9d5c-3f6b404c13a0" />

### 5.2. Acceso a `https://atenea.olimpo.test`

<img width="1919" height="1079" alt="Screenshot 2026-12-05 175410" src="https://github.com/user-attachments/assets/baef7d6f-40ac-4bd1-a56b-d749662dab81" />
