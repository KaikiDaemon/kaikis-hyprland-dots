#!/usr/bin/env bash
# Kaiki's Rofi power action helper.
# File: power.sh ~/.config/rofi/scripts/power.sh
# Purpose: Executes only explicit, pre-confirmed destructive or session actions.
set -u

action=${1-}
confirmation=${2-}
systemctl_command=${POWERCTL_SYSTEMCTL_COMMAND:-systemctl}
uwsm_command=${POWERCTL_UWSM_COMMAND:-uwsm}

run_command() {
    local command=$1
    shift
    if [[ "$command" == */* ]]; then
        [[ -x "$command" ]] || { printf 'power: command is not executable: %s\n' "$command" >&2; return 1; }
    elif ! command -v -- "$command" >/dev/null 2>&1; then
        printf 'power: command is unavailable: %s\n' "$command" >&2
        return 1
    fi
    "$command" "$@"
}

case "$action" in
    shutdown)
        [[ "$confirmation" == --confirmed && $# -eq 2 ]] || { printf 'power: shutdown requires --confirmed\n' >&2; exit 2; }
        run_command "$systemctl_command" poweroff
        ;;
    reboot)
        [[ "$confirmation" == --confirmed && $# -eq 2 ]] || { printf 'power: reboot requires --confirmed\n' >&2; exit 2; }
        run_command "$systemctl_command" reboot
        ;;
    logout)
        [[ "$confirmation" == --confirmed && $# -eq 2 ]] || { printf 'power: logout requires --confirmed\n' >&2; exit 2; }
        run_command "$uwsm_command" stop
        ;;
    suspend)
        [[ $# -eq 1 ]] || { printf 'power: suspend accepts no extra arguments\n' >&2; exit 2; }
        run_command "$systemctl_command" suspend
        ;;
    '')
        # Rofi cancellation and blank invocation are intentional no-ops.
        exit 0
        ;;
    *)
        printf 'Usage: %s {shutdown|reboot|logout} --confirmed | suspend\n' "$0" >&2
        exit 2
        ;;
esac
