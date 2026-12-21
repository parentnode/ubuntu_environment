#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow

install_user="$(getUsername)"
export install_user


outputHandler "comment" "Upgrade Apache for PHP-FPM, HTTP2 and SSL stapling+session"

sudo apt-get update
sudo apt-get upgrade -y

sudo apt-get uninstall libapache2-mod-php

sudo apt-get install -y apache2 apache2-utils ssl-cert mod_fcgid php8.2-fpm



# Get existing ServerName
hostname=$(grep -e "^ServerName [A-Za-z0-9\-_]+" /etc/apache2/apache2.conf | sed "s/ServerName //;" || echo "")

# Remove ServerName
sed -i "s/# vim: syntax=apache ts=4 sw=4 sts=4 sr noet//" /etc/apache2/apache.conf
sed -i "s/ServerName  [A-Za-z0-9\-_]+//" /etc/apache2/apache.conf


cat /srv/tools/conf-server/apache-pnstack.conf > /etc/apache2/conf-available/apache-pnstack.conf
sed -i "s/###WEBMASTER###/$install_email/" /etc/apache2/conf-available/apache-pnstack.conf
sed -i "s/###SERVERNAME###/$hostname/" /etc/apache2/conf-available/apache-pnstack.conf

cat /srv/tools/conf-server/apache-ssl-extra.conf > /etc/apache2/conf-available/apache-ssl-extra.conf


# DISABLE CGI
sudo a2disconf serve-cgi-bin

# ENABLE PNSTACK
sudo a2enconf apache-pnstack
sudo a2enconf apache-ssl-extra



# ADD CATCH-ALL APACHE SITES
cat /srv/tools/conf-server/apache-catchall.conf > /etc/apache2/sites-available/apache-catchall.conf
cat /srv/tools/conf-server/apache-catchall-ssl.conf > /etc/apache2/sites-available/apache-catchall-ssl.conf



# DISABLE ORG DEFAULT SITE
a2dissite 000-default
a2dissite default

# ENABLE CATCH-ALL SITES
a2ensite apache-catchall
a2ensite apache-catchall-ssl



# CHANGE SIGNATURE SETTINGS
server_tokens=$(grep "^ServerTokens Prod$" /etc/apache2/conf-available/security.conf || echo "")
if test -z "$server_tokens"; then
	sed -i  "s/^ServerTokens [A-Za-z]\+$/ServerTokens Prod/;" /etc/apache2/conf-available/security.conf
fi

server_signature=$(grep "^ServerSignature Off$" /etc/apache2/conf-available/security.conf || echo "")
if test -z "$server_signature"; then
	sed -i  "s/^ServerSignature [A-Za-z]\+$/ServerSignature Off/;" /etc/apache2/conf-available/security.conf
fi


# DISABLE APACHE MODULES
a2dismod mpm_prefork

# ENABLE APACHE MODULES
a2enmod ssl rewrite headers http2 proxy proxy_fcgi mpm_event setenvif


cat /srv/tools/conf-server/php8.2-apache2.ini > /etc/php/8.2/apache2/php.ini
cat /srv/tools/conf-server/php8.2-cli.ini > /etc/php/8.2/cli/php.ini
cat /srv/tools/conf-server/php8.2-fpm.ini > /etc/php/8.2/fpm/php.ini

cat /srv/tools/conf-server/apache-php-fpm.conf > /etc/apache2/conf-available/apache-php-fpm.conf
sed -i  "s/php8.5-fpm/php8.2-fpm/;" /etc/apache2/conf-available/apache-php-fpm.conf

a2enconf apache-php-fpm

sudo systemctl reload php8.2-fpm

