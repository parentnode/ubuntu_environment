#!/bin/bash -e

outputHandler "section" "SET UP APACHE/PHP/MARIADB"

if test "$install_webserver_conf" = "Y"; then

	outputHandler "comment" "Configuring Apache and PHP"



	# SET STACK INCLUDE PATH FOR APACHE
	# remove path (slashes) from output to avoid problem with testing string
	install_parentnode_includes=$(grep "^IncludeOptional \/srv\/conf\/\*\.conf" /etc/apache2/apache2.conf | sed "s/\/srv\/conf\/\*\.conf//;" || echo "")
	if test -z "$install_parentnode_includes"; then

		# ADD GIT CONF SETUP
		echo "" >> /etc/apache2/apache2.conf
		echo "IncludeOptional /srv/conf/*.conf" >> /etc/apache2/apache2.conf
		echo "" >> /etc/apache2/apache2.conf

	fi



	# ADD PNSTACK APACHE CONF
	cat /srv/tools/conf-server/apache-pnstack.conf > /etc/apache2/conf-available/apache-pnstack.conf
	sed -i "s/###WEBMASTER###/$install_email/" /etc/apache2/conf-available/apache-pnstack.conf
	sed -i "s/###SERVERNAME###/$HOSTNAME/" /etc/apache2/conf-available/apache-pnstack.conf

	cat /srv/tools/conf-server/apache-ssl-extra.conf > /etc/apache2/conf-available/apache-ssl-extra.conf


	# DISABLE CGI
	sudo a2disconf serve-cgi-bin

	# ENABLE PNSTACK
	sudo a2enconf apache-pnstack
	sudo a2enconf apache-ssl-extra



	# ADD CATCH-ALL APACHE SITES
	cat /srv/tools/conf-server/apache-catchall.conf > /etc/apache2/sites-available/apache-catchall.conf
	cat /srv/tools/conf-server/apache-catchall-ssl.conf > /etc/apache2/sites-available/apache-catchall-ssl.conf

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
	a2dissite 000-default

	# ENABLE CATCH-ALL SITES
	a2ensite apache-catchall
	a2ensite apache-catchall-ssl



	# CHANGE SIGNATURE SETTINGS
	server_tokens=$(grep "^ServerTokens Prod$" /etc/apache2/conf-available/security.conf || echo "")
	if test -z "$server_tokens"; then
		sed -i  "s/^ServerTokens [A-Za-z]*$/ServerTokens Prod/;" /etc/apache2/conf-available/security.conf
	fi

	server_signature=$(grep "^ServerSignature Off$" /etc/apache2/conf-available/security.conf || echo "")
	if test -z "$server_signature"; then
		sed -i  "s/^ServerSignature [A-Za-z]*$/ServerSignature Off/;" /etc/apache2/conf-available/security.conf
	fi


	# DISABLE APACHE MODULES
	a2dismod mpm_prefork

	# ENABLE APACHE MODULES
	a2enmod ssl rewrite headers http2 proxy proxy_fcgi mpm_event setenvif socache_redis



 	# PHP 8.5
	mkdir -p /etc/php/8.5/apache2
	cp /srv/tools/conf-server/php8.5-apache2.ini /etc/php/8.5/apache2/php.ini
	mkdir -p /etc/php/8.5/cli
	cp /srv/tools/conf-server/php8.5-cli.ini /etc/php/8.5/cli/php.ini
	mkdir -p /etc/php/8.5/fpm
	cp /srv/tools/conf-server/php8.5-fpm.ini /etc/php/8.5/fpm/php.ini

	cp /srv/tools/conf-server/apache-php-fpm.conf /etc/apache2/conf-available/apache-php-fpm.conf

	a2enconf apache-php-fpm


	outputHandler "comment" "Restarting Apache"

	# RESTART APACHE
	systemctl restart php8.5-fpm
	systemctl restart apache2



	outputHandler "comment" "setting up MariaDB"
	# Do we have root password
	if [ "$(checkMariadbPassword)" = "false" ]; then

		# Checking mysql login - trying to log in without password (UBUNTU 16.04)
		dbstatus=$(sudo mysql --user=root -e exit 2>/dev/null || echo 1)

		# Login was successful - it means that DB was not set up yet
		if [ -z "$dbstatus" ]; then

			# FOR UBUNTU 16.04/MariaDB 10
			outputHandler "comment" "setting up password"

			# For Ubuntu 22.04
			echo "ALTER user 'root'@'localhost' IDENTIFIED BY '$db_root_password1'; FLUSH PRIVILEGES;" | sudo mysql -u root
			
			outputHandler "comment" "replacing maintenance password with your new password"
			# REPLACE PASSWORD FOR MAINTANENCE ACCOUNT
			sudo sed -i "s/password = .*/password = $db_root_password1/;" /etc/mysql/debian.cnf

			outputHandler "comment" "finished setting up DB Root access"

		fi

	else
		outputHandler "comment" "Mariadb password allready set up"
	fi



	# BASH CONFIG
	# CREATE .bash_profile if not exists
	if [ ! -e "/home/$install_user/.bash_profile" ]; then
		sudo cp /srv/tools/conf-server/dot_bash_profile /home/$install_user/.bash_profile
		sudo chown $install_user:$install_user /home/$install_user/.bash_profile
	fi

	# INSERT PNSTACK INCLUDE
	bash_pnstack_include=$(grep "^source /srv/tools/conf-server/dot_pnstack_profile" /home/$install_user/.bash_profile || echo "")
	if test -z "$bash_pnstack_include"; then

		echo "" >> /home/$install_user/.bash_profile
		echo "source /srv/tools/conf-server/dot_pnstack_profile" >> /home/$install_user/.bash_profile
		echo "" >> /home/$install_user/.bash_profile

	fi



	# SET JOURNAL LOGGING TO 90 DAYS
	journal_logging=$(grep -E "^MaxRetentionSec" /etc/systemd/journald.conf || echo "")
	if [ -z "$journal_logging" ]; then

		echo "" >> /etc/systemd/journald.conf
		echo "MaxRetentionSec=90d" >> /etc/systemd/journald.conf
		echo "" >> /etc/systemd/journald.conf

	fi



	# CERTBOT LOG ROTATION
	outputHandler "comment" "Setting up Certbot log rotation"
	cat /srv/tools/conf-server/certbot-logrotation > /etc/logrotate.d/certbot



	# RE-ACTIVATE needrestart after install is done
	sudo dpkg-divert --rename --remove /etc/apt/apt.conf.d/99needrestart
	sudo dpkg-divert --rename --remove /etc/apt/apt.conf.d/20auto-upgrades
	sudo dpkg-divert --rename --remove /etc/apt/apt.conf.d/50unattended-upgrades



	# Crontab

	outputHandler "comment" "Setting up Crontab cleanups"
	# Create default crontab output folder
	mkdir /srv/crons
	# Add crons
	sudo cp /srv/tools/conf/crontab-pnstack /etc/cron.d/pnstack
	sudo chmod 644 /etc/cron.d/pnstack


else

	outputHandler "section" "Skipping Webserver configuration"
fi
