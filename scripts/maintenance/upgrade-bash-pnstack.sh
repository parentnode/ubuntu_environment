#!/bin/bash -e


source /srv/tools/scripts/functions.sh
enableSuperCow


outputHandler "comment" "Upgrade Bash configuration"

if [ ! -e "/home/$install_user/.bash_profile" ]; then
	cat /srv/tools/conf-server/dot_bash_profile > /home/$install_user/.bash_profile
fi
# INSERT PNSTACK INCLUDE
bash_pnstack_include=$(grep "^source /srv/tools/conf-server/dot_pnstack_profile" /home/$install_user/.bash_profile || echo "")
if test -z "$bash_pnstack_include"; then

	echo "" >> /home/$install_user/.bash_profile
	echo "source /srv/tools/conf-server/dot_pnstack_profile" >> /home/$install_user/.bash_profile
	echo "" >> /home/$install_user/.bash_profile

fi

# Get latest profile
source /srv/tools/conf-server/dot_pnstack_profile


outputHandler "comment" "You should clean up your .bash_profile now. Make sure .bash_aliases is included and move your aliases there."

