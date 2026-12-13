#! /usr/bin/env bash

# see whats inside etc

cat /etc/os-release

echo $PS1

cat /etc/bashrc

ls /etc/profile.d

bash -ic 'declare -p PS1'
