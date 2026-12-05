# Documentación de la Práctica: Seguridad en Apache2 y DNS

## 1. Despliegue del Entorno
Para levantar y aprovisionar automáticamente las máquinas virtuales (`ns1.olimpo.test` en `192.168.57.10` y `mercurio.olimpo.test` en `192.168.57.11`), se ejecuta desde la raíz del proyecto:

```
vagrant up --provision
```

---

## 2. Resolución DNS Directa e Inversa (`ns1.olimpo.test`)
Para que Apache pueda aplicar restricciones basadas en nombres de dominio mediante la directiva `Require host`, el servidor DNS (`192.168.57.10`) resuelve tanto las consultas directas (`A` y `CNAME` en `olimpo.test.dns`) como las inversas (`PTR` en `192.168.57.dns`).

* **Zona directa (`olimpo.test`):** Define `ns1` (`192.168.57.10`), `mercurio` (`192.168.57.11`) y los alias `CNAME` `apolo` y `atenea`.
* **Zona inversa (`57.168.192.in-addr.arpa`):** Incluye el registro `10 IN PTR ns1.olimpo.test.`.

### Verificación desde el servidor web (`mercurio`)
Se comprueba con `dig` que `mercurio` resuelve `ns1.olimpo.test` hacia `192.168.57.10` y que la consulta inversa (`dig -x 192.168.57.10`) devuelve `ns1.olimpo.test.`:

<img width="882" height="449" alt="Screenshot 2026-11-27 121350" src="https://github.com/user-attachments/assets/5de53b40-e998-4c80-ac78-5cdb966362f4" />

<img width="1919" height="1079" alt="Screenshot 2026-12-01 132445" src="https://github.com/user-attachments/assets/6e5a42ba-cfaf-4f50-8dac-642bbc407968" />

---

## 3. Actividad 5: Protección de Directorio con `.htaccess` (Autenticación Basic)

Se protege el directorio `/var/www/apolo.olimpo.test/privado` mediante autenticación básica delegada a un fichero `.htaccess`.

### Configuración aplicada
1. **VirtualHost (`apolo.olimpo.test.conf`):** Se habilita el uso de directivas de autenticación en `.htaccess` mediante `AllowOverride AuthConfig`:
   ```
   <Directory /var/www/apolo.olimpo.test/privado>
       AllowOverride AuthConfig
       Require all granted
   </Directory>
   ```
2. **Fichero de credenciales (`/etc/apache2/.htpasswd-apolo`):** Se genera fuera del `DocumentRoot` cifrando la contraseña con *bcrypt* (`-B`) y asignando permisos `640` para `root:www-data`:
   ```
   sudo htpasswd -cB /etc/apache2/.htpasswd-apolo alumno
   sudo chown root:www-data /etc/apache2/.htpasswd-apolo
   sudo chmod 640 /etc/apache2/.htpasswd-apolo
   ```
3. **Fichero `.htaccess` (`/var/www/apolo.olimpo.test/privado/.htaccess`):**
   ```
   AuthType Basic
   AuthName "Acceso privado de Apolo"
   AuthUserFile /etc/apache2/.htpasswd-apolo
   Require valid-user
   ```

### Validación de la autenticación básica
<img width="1099" height="272" alt="Screenshot 2026-11-27 111221" src="https://github.com/user-attachments/assets/6efa2f4b-e61b-4706-85d5-16a7787324b9" />

<img width="1110" height="623" alt="Screenshot 2026-11-27 111445" src="https://github.com/user-attachments/assets/459f89ff-ebda-4729-848f-67b40cd2e968" />

<img width="1108" height="464" alt="Screenshot 2026-11-27 120542" src="https://github.com/user-attachments/assets/d45f02c3-7438-4e7a-93a3-2e91f42703e5" />

---

## 4. Actividad 6: Restricción de Acceso por Dirección IP (`/solo-ip`)

Se restringe el acceso al directorio `/var/www/apolo.olimpo.test/solo-ip` para denegar peticiones procedentes de la máquina anfitriona (`192.168.57.1`), manteniendo el acceso permitido para el resto de equipos de la red (como `ns1.olimpo.test` en `192.168.57.10`).

### Configuración en `apolo.olimpo.test.conf`
```
<Directory /var/www/apolo.olimpo.test/solo-ip>
    <RequireAll>
        Require all granted
        Require not ip 192.168.57.1
    </RequireAll>
</Directory>
```

### Validación de acceso
* **Desde el Host Windows (`192.168.57.1`):** Apache identifica la IP origen en `apolo.olimpo.test.access.log` y devuelve `403 Forbidden`:

<img width="1919" height="1079" alt="Screenshot 2026-12-01 132120" src="https://github.com/user-attachments/assets/e180654e-1061-4eab-9ba4-00422cc67c95" />

* **Desde el Servidor DNS (`192.168.57.10`):** Al no coincidir con la IP denegada, Apache responde con `200 OK`:

<img width="1113" height="630" alt="Screenshot 2026-12-01 132239" src="https://github.com/user-attachments/assets/57075d47-2310-48cc-96b5-871e71fdce6c" />

---

## 5. Actividad 7: Restricción de Acceso por Dominio (`/solo-dominio`)

Se configura el directorio `/var/www/apolo.olimpo.test/solo-dominio` para rechazar peticiones procedentes de clientes pertenecientes al dominio `olimpo.test`.

### Configuración en `apolo.olimpo.test.conf`
```
<Directory /var/www/apolo.olimpo.test/solo-dominio>
    <RequireAll>
        Require all granted
        Require not host olimpo.test
    </RequireAll>
</Directory>
```

### Validación de acceso
* **Desde el Servidor DNS (`ns1.olimpo.test` - `192.168.57.10`):** Apache realiza la resolución inversa de `192.168.57.10`, comprueba que pertenece a `olimpo.test` y devuelve `403 Forbidden`:

<img width="1919" height="1079" alt="Screenshot 2026-12-01 132557" src="https://github.com/user-attachments/assets/aedae894-83f9-4389-9aad-0881911b613a" />

* **Desde el Host Windows (`192.168.57.1`):** Al no pertenecer al dominio `olimpo.test`, la petición recibe `200 OK` y muestra el contenido de `index.html`:

<img width="1109" height="238" alt="Screenshot 2026-12-01 132728" src="https://github.com/user-attachments/assets/4771ffef-f524-4b02-92a4-b70e8bcbe43a" />

---

## 6. Pruebas Automatizadas con HURL
Las validaciones desde el equipo anfitrión se automatizan en `test-apolo.en.hurl` ejecutando:

```
hurl --test test-apolo.en.hurl
```

Verificando los códigos de estado esperados (`401` sin credenciales y `200` con autenticación básica en `/privado/`, `403` en `/solo-ip/` y `200` en `/solo-dominio/`).
