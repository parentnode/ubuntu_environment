#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow


sudo cp /srv/tools/conf-server/apache-catchall.conf /etc/apache2/sites-available/apache-catchall.conf
sudo cp /srv/tools/conf-server/apache-catchall-ssl.conf /etc/apache2/sites-available/apache-catchall-ssl.conf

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
