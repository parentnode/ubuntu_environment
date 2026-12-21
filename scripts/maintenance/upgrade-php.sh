#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow



if (( $# > 0 )); then
	pkgs=("$@")
else
	pkgs=("8.2" "8.5")
fi


outputHandler "comment" "Installing PHP: ${pkgs[*]}"

sudo apt-get update


# local -a installed_php_pkgs
# mapfile -t installed_php_pkgs < <(dpkg-query -W -f='${db:Status-Abbrev} ${binary:Package}\n' 'php8.*' 2>/dev/null | awk '$1 == "ii" { print $2 }' | sort -u)


for p in "${pkgs[@]}"; do
	echo "Installing php $p"

	sudo apt-get install -y php$p php$p-fpm php$p-cli php$p-common php$p-curl php$p-dev php$p-mbstring php$p-zip php$p-mysql php$p-xmlrpc php$p-redis php$p-imagick php$p-igbinary php$p-msgpack php$p-xml

	sudo mkdir -p /etc/php/$p/apache2
	sudo cp /srv/tools/conf-server/php$p-apache2.ini /etc/php/$p/apache2/php.ini
	sudo mkdir -p /etc/php/$p/cli
	sudo cp /srv/tools/conf-server/php$p-cli.ini /etc/php/$p/cli/php.ini
	sudo mkdir -p /etc/php/$p/fpm
	sudo cp /srv/tools/conf-server/php$p-fpm.ini /etc/php/$p/fpm/php.ini

	sudo systemctl reload php$p-fpm

done

version="${pkgs[0]}"
sudo sed -i "s/php8.[0-9]-fpm/php$version-fpm/;" /etc/apache2/conf-available/apache-php-fpm.conf


sudo update-alternatives --set php /usr/bin/php$version

sudo systemctl restart apache2


php -v
