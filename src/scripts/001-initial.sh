#! /usr/bin/env bash

mkdir -p /usr/etc/
printf "carbonwarp" > /etc/hostname
printf "carbonwarp" > /usr/etc/hostname
echo "127.0.0.1 carbonwarp" >> /usr/etc/hosts

cat /etc/hostname
cat /usr/etc/hostname
cat /usr/etc/hosts

PS1='\033[0;31m\]┌──\[\033[1;34m\]\u!\h\[\033[0;31m\]^\l\[\033[1;34m\] \w\n\[\033[0;31m\]#\[\033[0;03m\] ' >> /etc/bashrc


