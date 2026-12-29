#!/bin/bash
set -e

ARCH=$(uname -m)
INIT=$(ps --no-headers -o comm 1)

echo " "
if [[ "${ARCH}" != "x86_64" && "${ARCH}" != "i386" && "${ARCH}" != "i686" ]]; then
  echo -e "\e[1;95mThis script is only for PC/Laptop architectures (x86_64 or i386/i686)\e[0;39m"
  echo -e "\e[1;95mYour system architecture is ${ARCH}\e[0;39m"
  echo -e "\e[1;95mAborting....\e[0;39m"
  exit 0
fi

if [[ "${INIT}" != "init" ]]; then
  echo -e "\e[1;95mThis script is for OS running SysVinit (init)\e[0;39m"
  echo -e "\e[1;95mYour OS is running ${INIT}\e[0;39m"
  echo -e "\e[1;95mAborting....\e[0;39m"
  exit 0
else
  echo -e "\e[1;95mYour system is ${ARCH} running SysVinit (${INIT})\e[0;39m"
  echo -e "\e[1;95mProceeding with installation of fr24feed...\e[0;39m"
fi
sleep 3
echo " "

echo -e "\e[1;95mDownloading init file from GitHub...\e[0;39m"
echo " "
sleep 3
wget -O /etc/init.d/fr24feed https://github.com/abcd567a/temp/raw/master/fr24feed.init
chmod +x /etc/init.d/fr24feed
update-rc.d fr24feed defaults

echo " "
echo -e "\e[1;95mCreating systemctl wrapper for SysVinit compatibility...\e[0;39m"
echo " "
sleep 3
if [ ! -e /usr/local/bin/systemctl ]; then
  cat << 'EOF' > /usr/local/bin/systemctl
#!/bin/sh
case "$1" in
  start|stop|restart|reload|status)
    exec /usr/sbin/service "$2" "$1"
    ;;
  enable)
    exec /usr/sbin/update-rc.d "$2" defaults
    ;;
  disable)
    exec /usr/sbin/update-rc.d "$2" remove
    ;;
  *)
    exit 0
    ;;
esac
EOF
  chmod +x /usr/local/bin/systemctl
fi
if [ ! -e /usr/bin/systemctl ]; then
  ln -sf /usr/local/bin/systemctl /usr/bin/systemctl
fi

echo -e "\e[1;95mSetting up flightradar24 repository...\e[0;39m"
echo " "
sleep 3

REPO="repo-feed.flightradar24.com"
SYSTEM="linux"
CHANNEL=stable

apt-get update -y
apt-get install dirmngr -y

# Import GPG key for the APT repository
mkdir -p /etc/apt/keyrings
chmod 0755 /etc/apt/keyrings
wget -O- https://${REPO}/flightradar24.2026.pub | gpg --dearmor > /etc/apt/keyrings/flightradar24.gpg

# Add APT repository to the apt sources.list, removing older entries if exist
mv /etc/apt/sources.list /etc/apt/sources.list.bak || true
grep -v flightradar24 /etc/apt/sources.list.bak > /etc/apt/sources.list  || true
echo "deb [signed-by=/etc/apt/keyrings/flightradar24.gpg] https://${REPO} flightradar24 ${SYSTEM}-${CHANNEL}" > /etc/apt/sources.list.d/fr24feed.list
apt-get update -y

echo " "
echo -e "\e[1;95mInstalling fr24feed from flightradar24 repo...\e[0;39m"
echo " "
sleep 3
apt-get install -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" -y fr24feed


echo " "
echo -e "\e[1;95mFix fr24feed-status (from systemd to sysvinit)\e[0;39m"
echo " "
sleep 3
sed -i 's/systemctl status fr24feed/service fr24feed status/' /usr/bin/fr24feed-status

echo -e "\e[1;95mFix unnecessary folder /var/log/fr24feed\e[0;39m"
echo " "
sleep 3
sed -i 's/\/var\/log\/fr24feed//' /usr/lib/fr24/create_missing_directories.sh

echo " "
echo -e "\e[1;92mInstallation of fr24feed completed...\e[0;39m"
echo -e "\e[1;92mPlease run following command to signup...\e[0;39m"
echo -e "\e[1;39m   fr24feed --signup \e[0;39m"
echo " "
echo " "
