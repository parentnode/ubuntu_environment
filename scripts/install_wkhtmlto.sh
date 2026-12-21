#!/bin/bash -e
outputHandler "comment" "WKHTML"
outputHandler "comment" "http://wkhtmltopdf.org - LGPLv3"

if test "$install_wkhtml" = "Y"; then

	# WKHTML - FORCE PASSWORD RENEWAL
	outputHandler "comment" "Installing wkhtmltopdf into tools"
	sudo tar -xzvf /srv/tools/bin/wkhtml.tar.gz -C /srv/tools/bin/

	/srv/tools/bin/wkhtmltopdf --version

else
	outputHandler "comment" "skipping WKHTML"
fi

