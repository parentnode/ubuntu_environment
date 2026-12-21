#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow

ports=("8.2" "8.5")

outputHandler "comment" "Installing PHP: ${ports[*]}"

sudo apt-get update

for p in "${ports[@]}"; do
	echo "Installing php $p"

	sudo apt-get install -y php$p php$p-fpm php$p-cli php$p-common php$p-curl php$p-dev php$p-mbstring php$p-zip php$p-mysql php$p-xmlrpc php$p-redis php$p-imagick php$p-igbinary php$p-msgpack php$p-xml

	sudo cp /srv/tools/conf-server/php-$p-apache2.ini /etc/php/$p/apache2/php.ini
	sudo cp /srv/tools/conf-server/php-$p-cli.ini /etc/php/$p/cli/php.ini

done



# INSTALL PHP8.2
# command "sudo add-apt-repository ppa:ondrej/php -y"
#
# command "sudo apt-get install -y libapache2-mod-php php8.2 php8.2-cli php8.2-common php8.2-curl php8.2-dev php8.2-mbstring php8.2-zip php8.2-mysql php8.2-xmlrpc php8.2-redis php8.2-imagick php8.2-igbinary php8.2-msgpack php8.2-xml"
#
# outputHandler "comment" "setting up php.ini"
# command "sudo cp /srv/tools/conf-server/php-8.2-apache2.ini /etc/php/8.2/apache2/php.ini"
# command "sudo cp /srv/tools/conf-server/php-8.2-cli.ini /etc/php/8.2/cli/php.ini"
#
#
# command "sudo a2dismod php7.4"
# command "sudo a2enmod php8.2"

command "sudo php -v"
