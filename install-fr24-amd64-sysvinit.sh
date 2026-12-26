#!/bin/bash
set -e

echo -e "\e[1;95mGet init file from GitHub\e[0;39m"
echo " "
sleep 3
wget -O /etc/init.d/fr24feed https://github.com/abcd567a/temp/raw/master/fr24feed.init 
chmod +x /etc/init.d/fr24feed
update-rc.d fr24feed defaults

echo -e "\e[1;95mGet fr24feed.deb from fr24 repo\e[0;39m"
echo " "
sleep 3
mkdir -p /usr/local/adsb
wget -O /usr/local/adsb/fr24feed_1.0.57-1_amd64.deb https://repo-feed.flightradar24.com/pool/linux-stable/f/fr24feed/fr24feed_1.0.57-1_amd64.deb
echo -e "\e[1;95mInstall downloaded fr24feed.deb \e[0;39m"
sleep 3
apt install /usr/local/adsb/fr24feed_1.0.57-1_amd64.deb

echo " "
echo -e "\e[1;95mFix fr24feed-status (from systemd to sysvinit)\e[0;39m"
echo " "
sleep 3
sed -i 's/systemctl status fr24feed/service fr24feed status/' /usr/bin/fr24feed-status

echo " "
echo -e "\e[1;95mFix unnecessary folder /var/log/fr24feed\e[0;39m"
echo " "
sleep 3
sudo sed -i 's/\/var\/log\/fr24feed//' /usr/lib/fr24/create_missing_directories.sh

echo -e "\e[1;95mSignup...\e[0;39m"
echo " "
sleep 3
fr24feed --signup
echo " "
