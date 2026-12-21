#!/bin/bash -e
outputHandler "section" "SOFTWARE"
if test "$install_software" = "Y"; then	

	#     outputHandler "comment" "Adding PPA:ondrej/apache2 for latest Apache updates"
	# command "sudo add-apt-repository ppa:ondrej/apache2 -y"
	# command "sudo apt-get update"
	#
	#     outputHandler "comment" "Adding PPA:ondrej/php for latest PHP updates"
	# command "sudo add-apt-repository ppa:ondrej/php -y"


	outputHandler "comment" "Update keyring"
	command "curl -sSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb"
	command "sudo dpkg -i /tmp/debsuryorg-archive-keyring.deb"


	outputHandler "comment" "Install Sury source"
	echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/php.list


	command "sudo apt-get update"


	outputHandler "comment" "Installing Software packages"
	outputHandler "comment" "Installing Apache and extra modules"
	outputHandler "comment" "Installing apache2"

	command "sudo apt-get install -y apache2 apache2-utils ssl-cert libapache2-mod-fcgid"


	outputHandler "comment" "Installing PHP8.5 and extra modules"

	# INSTALL PHP8.2
	# command "sudo apt-get install -y libapache2-mod-php php8.2 php8.2-cli php8.2-common php8.2-curl php8.2-dev php8.2-mbstring php8.2-zip php8.2-mysql php8.2-xmlrpc"
	# command "sudo apt-get install -y php8.2-redis php8.2-imagick php8.2-igbinary php8.2-msgpack php8.2-xml"

	# INSTALL PHP8.5
	command "sudo apt-get install -y php8.5 php8.5-fpm php8.5-cli php8.5-common php8.5-curl php8.5-dev php8.5-mbstring php8.5-zip php8.5-mysql php8.5-xmlrpc"
	command "sudo apt-get install -y php8.5-redis php8.5-imagick php8.5-igbinary php8.5-msgpack php8.5-xml" 

	outputHandler "comment" "Installing Redis"
	command "sudo apt-get install -y redis"
	
	outputHandler "comment" "Installing Zip"
	command "sudo apt-get install -y zip" 

	outputHandler "comment" "Installing Log Rotation"
	command "sudo apt-get install -y logrotate" 

	outputHandler "comment" "Installing Curl" 
	command "sudo apt-get install -y curl"

	outputHandler "comment" "Installing MariaDB Server"
	command "sudo -E apt-get install -q -y mariadb-server"


	# INSTALL FFMPEG
	. /srv/tools/scripts/install_ffmpeg.sh

	# INSTALL WKHTMLTO
	. /srv/tools/scripts/install_wkhtmlto.sh


	outputHandler "comment" "Making sure everything is upgraded to newest version"
	command "sudo apt-get upgrade -y"


else
	outputHandler "section" "Skipping software"
fi