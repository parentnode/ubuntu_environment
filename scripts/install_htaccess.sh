#!/bin/bash -e

outputHandler "comment" "HTACCESS"

if test "$install_htpassword_for_user" = "Y"; then

	

	if [ ! -e "/srv/auth-file" ]; then

		sudo htpasswd -cB -C 12 /srv/auth-file $install_user $install_htaccess_password

	else

		sudo htpasswd -B -C 12 /srv/auth-file $install_user $install_htaccess_password

	fi

else
	outputHandler "comment" "Skipping HTACCESS"

fi
