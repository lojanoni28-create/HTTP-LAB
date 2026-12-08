#
# Copiar ficheros de configuración de apache2 que incluyen:
#
# - apache2.conf,
# - apolo.olimpo.test.conf
# - atenea.olimpo.test.conf
#


# tu código aquí
cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/
#
# Habilitar los servidores virtuales
#


# tu código aquí
a2ensite apolo.olimpo.test.conf
a2ensite atenea.olimpo.test.conf
#
# Reiniciar el servicio
#


# tu código aquí
systemctl restart apache2
systemctl status apache2


htpasswd -cbB /etc/apache2/.htpasswd-apolo alumno usuario
chown root:www-data /etc/apache2/.htpasswd-apolo
chmod 640 /etc/apache2/.htpasswd-apolo

sudo apt install ufw
sudo ufw allow ssh
sudo ufw allow "WWW Full"
sudo ufw enable

sudo openssl req -x509 -nodes -days 360 -newkey rsa:2048 -keyout /etc/ssl/private/olimpo.key -out /etc/ssl/certs/olimpo.test.crt -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf
sudo openssl req -x509 -nodes -days 360 -newkey rsa:2048 -keyout /etc/ssl/private/atenea.key -out /etc/ssl/certs/atenea.test.crt -config /vagrant/files/mercurio.olimpo.test/atenea.cnf

sudo chown root:ssl-cert /etc/ssl/private/olimpo.key
sudo chmod 640 /etc/ssl/private/olimpo.key
sudo chown root:root /etc/ssl/certs/olimpo.test.crt
sudo chmod 644 /etc/ssl/certs/olimpo.test.crt

sudo chown root:ssl-cert /etc/ssl/private/atenea.key
sudo chmod 640 /etc/ssl/private/atenea.key
sudo chown root:root /etc/ssl/certs/atenea.test.crt
sudo chmod 644 /etc/ssl/certs/atenea.test.crt

sudo a2enmod ssl
sudo a2ensite apolo.olimpo.test.ssl.conf
sudo systemctl reload apache2

sudo a2enmod ssl
sudo a2ensite atenea.olimpo.test.ssl.conf
sudo systemctl reload apache2

sudo apt install apachetop

sudo apt install curl
