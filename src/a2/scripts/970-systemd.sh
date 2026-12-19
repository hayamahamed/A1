#! /usr/bin/env bash

systemctl enable livesys.service livesys-late.service



SER=(
 # Live Media
 livesys
 livesys-late
 
 # Security
 seza
)


for S in ${SER[@]}; do
 systemcl enable $S.service
done

