#!/bin/bash -e

echo "---------------------------------------------"
echo 
echo "        Starting server installation"
echo 
echo


# GET INSTALL USER
#install_user=$(who am i | awk '{print $1}')
source /srv/tools/scripts/functions.sh
enableSuperCow
install_user="$(getUsername)"
export install_user

outputHandler "comment" "Installing system for $install_user"



# Asking for install options and info
. /srv/tools/scripts/pre_install_check_server.sh

# Checking directories
. /srv/tools/scripts/checking_directories_server.sh

## INSTALL SECURITY
. /srv/tools/scripts/install_security.sh
#
## INSTALL SOFTWARE
. /srv/tools/scripts/install_software.sh
#
# INSTALL HTACCESS PASSWORD
. /srv/tools/scripts/install_htaccess.sh

# INSTALL MAIL
. /srv/tools/scripts/install_mail.sh

# INSTALL LET'S ENCRYPT
. /srv/tools/scripts/install_letsencrypt.sh

# INSTALL DOCKER
. /srv/tools/scripts/install_docker.sh

# INSTALL NODE
. /srv/tools/scripts/install_node.sh

# INSTALL WEBSERVER CONFIGURATION
. /srv/tools/scripts/post_install_setup_server.sh





# GET CURRENT PORT NUMBER AND IP ADDRESS
port_number=$(grep -E "^Port\ ([0-9]+)$" /etc/ssh/sshd_config | sed "s/Port //;")
ip_address=$(hostname -I | cut -d ' ' -f1)



echo
echo
outputHandler "comment" "You are done!"

outputHandler "comment" "Reboot the server (sudo reboot)"\
"and log in again using:"\
"ssh -p $port_number $install_user@$ip_address"

outputHandler "section" "See you in a bit"
