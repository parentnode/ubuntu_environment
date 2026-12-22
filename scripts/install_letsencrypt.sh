#!/bin/bash -e

outputHandler "comment" "Let's Encrypt"

if test "$install_letsencrypt" = "Y"; then

	# Install certbot
	outputHandler "comment" "Install Certbot"

	sudo snap install --classic certbot

	# Remove existing symlink
	if [[ -L "/usr/bin/certbot" ]]; then
		sudo rm /usr/bin/certbot
	fi
	# Create new symlink
	sudo ln -s /snap/bin/certbot /usr/bin/certbot

else

	outputHandler "comment" "Skipping Let's Encrypt"

fi
