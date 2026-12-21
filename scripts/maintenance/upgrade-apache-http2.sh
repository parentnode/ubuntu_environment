#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow


outputHandler "comment" "Upgrade Apache for PHP-FPM, HTTP2 and SSL stapling+session"


# Get variables
server_admin_array=("[A-Za-z0-9\.\-]+@[A-Za-z0-9\.\-]+\.[a-z]{2,10}")
server_admin=$(ask "Enter ServerAdmin email" "${server_admin_array[@]}" "ServerAdmin email")



sudo apt-get update
sudo apt-get upgrade -y

sudo apt-get remove -y libapache2-mod-php

sudo apt-get install -y apache2 apache2-utils ssl-cert libapache2-mod-fcgid php8.2-fpm



# Remove ServerName
sudo sed -i "s/# vim: syntax=apache ts=4 sw=4 sts=4 sr noet//" /etc/apache2/apache2.conf
sudo sed -i "s/ServerName [A-Za-z0-9\-]*//;" /etc/apache2/apache2.conf


# Replace variables
sudo cp /srv/tools/conf-server/apache-pnstack.conf /etc/apache2/conf-available/apache-pnstack.conf
sudo sed -i "s/###WEBMASTER###/$server_admin/" /etc/apache2/conf-available/apache-pnstack.conf
sudo sed -i "s/###SERVERNAME###/$HOSTNAME/" /etc/apache2/conf-available/apache-pnstack.conf

sudo cp /srv/tools/conf-server/apache-ssl-extra.conf /etc/apache2/conf-available/apache-ssl-extra.conf


# DISABLE CGI
sudo a2disconf serve-cgi-bin

# ENABLE PNSTACK
sudo a2enconf apache-pnstack
sudo a2enconf apache-ssl-extra



# ADD CATCH-ALL APACHE SITES
sudo cp /srv/tools/conf-server/apache-catchall.conf /etc/apache2/sites-available/apache-catchall.conf
sudo cp /srv/tools/conf-server/apache-catchall-ssl.conf /etc/apache2/sites-available/apache-catchall-ssl.conf

# Get IPs for catch-all confs
ips_ssl=""
ips=""

for ip in $(hostname -I); do
	if [[ $ip == *:* ]]; then
		# Apache requires square brackets around IPv6 addresses
		ips+="[${ip}]:80 "
		ips_ssl+="[${ip}]:443 "
	else
		ips+="${ip}:80 "
		ips_ssl+="${ip}:443 "
	fi
done

# Trim the trailing space
ips="${ips% }"
ips_ssl="${ips_ssl% }"

sudo sed -i  "s/###IPS###/$ips/;" /etc/apache2/sites-available/apache-catchall.conf
sudo sed -i  "s/###IPS###/$ips_ssl/;" /etc/apache2/sites-available/apache-catchall-ssl.conf



# DISABLE ORG DEFAULT SITE
sudo a2dissite 000-default
sudo a2dissite default

# ENABLE CATCH-ALL SITES
sudo a2ensite apache-catchall
sudo a2ensite apache-catchall-ssl



# CHANGE SIGNATURE SETTINGS
server_tokens=$(grep "^ServerTokens Prod$" /etc/apache2/conf-available/security.conf || echo "")
if test -z "$server_tokens"; then
	sudo sed -i  "s/^ServerTokens [A-Za-z]*$/ServerTokens Prod/;" /etc/apache2/conf-available/security.conf
fi

server_signature=$(grep "^ServerSignature Off$" /etc/apache2/conf-available/security.conf || echo "")
if test -z "$server_signature"; then
	sudo sed -i  "s/^ServerSignature [A-Za-z]*$/ServerSignature Off/;" /etc/apache2/conf-available/security.conf
fi


# DISABLE APACHE MODULES
sudo a2dismod php8.2
sudo a2dismod mpm_prefork

# ENABLE APACHE MODULES
sudo a2enmod ssl rewrite headers http2 proxy proxy_fcgi mpm_event setenvif socache_redis


sudo cp /srv/tools/conf-server/php8.2-apache2.ini /etc/php/8.2/apache2/php.ini
sudo cp /srv/tools/conf-server/php8.2-cli.ini /etc/php/8.2/cli/php.ini
sudo cp /srv/tools/conf-server/php8.2-fpm.ini /etc/php/8.2/fpm/php.ini

sudo cp /srv/tools/conf-server/apache-php-fpm.conf /etc/apache2/conf-available/apache-php-fpm.conf
sudo sed -i  "s/php8.5-fpm/php8.2-fpm/;" /etc/apache2/conf-available/apache-php-fpm.conf

sudo a2enconf apache-php-fpm

sudo systemctl reload php8.2-fpm

sudo systemctl restart apache2
