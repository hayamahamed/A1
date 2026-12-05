#! /usr/bin/env bash

mkdir -p /usr/etc/
printf "carbonwarp" > /etc/hostname
printf "carbonwarp" > /usr/etc/hostname
echo "127.0.0.1 carbonwarp" >> /usr/etc/hosts
cat /etc/hostname
cat /usr/etc/hostname
cat /usr/etc/hosts
