#!/bin/bash

# Rofi teması
ROFI_CMD="rofi -dmenu -p Power -theme ~/.config/rofi/powermenu/powermenu.rasi"

shutdown='P'
reboot='R'
suspend='S'
logout='L'

# Menu select
options="$shutdown\n$reboot\n$suspend\n$logout"

chosen="$(echo -e "$options" | $ROFI_CMD)"

case "$chosen" in
    "$shutdown")
        ~/.config/rofi/scripts/power.sh shutdown
        ;;
    "$reboot")
        ~/.config/rofi/scripts/power.sh reboot
        ;;
    "$suspend")
        ~/.config/rofi/scripts/power.sh suspend
        ;;
    "$logout")
        ~/.config/rofi/scripts/power.sh exit
        ;;

esac
