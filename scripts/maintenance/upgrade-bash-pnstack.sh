#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow


outputHandler "comment" "Upgrade Bash configuration"

if [ ! -e "/home/$USER/.bash_profile" ]; then
	cat /srv/tools/conf-server/dot_bash_profile > /home/$USER/.bash_profile
	sudo chown $USER:$USER "/home/$USER/.bash_profile"
fi

# INSERT PNSTACK INCLUDE
bash_pnstack_include=$(grep "^source /srv/tools/conf-server/dot_pnstack_profile" /home/$USER/.bash_profile || echo "")
if test -z "$bash_pnstack_include"; then

	echo "" >> /home/$USER/.bash_profile
	echo "source /srv/tools/conf-server/dot_pnstack_profile" >> /home/$USER/.bash_profile
	echo "" >> /home/$USER/.bash_profile

	# On update bash_aliases typically only containts pnstack aliases.
	# Back up and create empty file
	if [ -e "/home/$USER/.bash_aliases" ]; then
		sudo mv "/home/$USER/.bash_aliases" "/home/$USER/.bash_aliases_backup"
		sudo chown $USER:$USER "/home/$USER/.bash_aliases_backup"

		sudo touch "/home/$USER/.bash_aliases"
		sudo chown $USER:$USER "/home/$USER/.bash_aliases"
	fi

fi


# Get latest profile
source /srv/tools/conf-server/dot_pnstack_profile


outputHandler "comment" "You should clean up your .bash_profile and .bash_aliases now. Move your aliases from .bash_profile to .bash_aliases. You can also delete anything that is now found in /srv/tools/conf-server/dot_pnstack_profile"

