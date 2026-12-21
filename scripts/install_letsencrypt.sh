#!/bin/bash -e

outputHandler "comment" "Let's Encrypt"

if test "$install_letsencrypt" = "Y"; then

	# Install certbot?
	outputHandler "comment" "Install Certbot"
	command "sudo snap install --classic certbot"
	command "sudo ln -s /snap/bin/certbot /usr/bin/certbot"

else

	outputHandler "comment" "Skipping Let's Encrypt"

fi
