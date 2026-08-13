#!/usr/bin/env bash
# Kaiki's Rofi power menu.
# File: powermenu.sh ~/.config/rofi/scripts/powermenu.sh
# Purpose: Presents explicit choices and confirms session-ending power actions.
set -u

rofi_command=${POWER_MENU_ROFI_COMMAND:-rofi}
theme=${POWER_MENU_THEME:-${HOME}/.config/rofi/powermenu/powermenu.rasi}
power_helper=${POWER_MENU_HELPER:-${HOME}/.config/rofi/scripts/power.sh}

choose() {
    "$rofi_command" -dmenu -p "$1" -theme "$theme" "${@:2}"
}

chosen=$(printf '%s\n' '' '' '' '' | choose 'Power' -theme-str 'element-text { font: "Font Awesome 7 Free Solid 32"; }') || exit 0
case "$chosen" in
    '')
        "$power_helper" suspend
        ;;
    ''|''|'')
        case "$chosen" in
            '') action=Shutdown ;;
            '') action=Reboot ;;
            '') action=Logout ;;
        esac
        confirmed=$(printf '%s\n' "No" "Yes" | choose "Confirm ${action}?") || exit 0
        [[ "$confirmed" == "Yes" ]] || exit 0
        "$power_helper" "${action,,}" --confirmed
        ;;
    ''|*)
        # Blank, cancellation, and unknown input never trigger an action.
        exit 0
        ;;
esac
