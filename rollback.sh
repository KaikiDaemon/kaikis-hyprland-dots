#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'

TARGET_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/kaikis-hyprland-dots"
LAST_BACKUP_FILE="$STATE_ROOT/last-backup"
ASSUME_YES=0

notify_user() {
    command -v notify-send >/dev/null 2>&1 || return 0
    [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}${DBUS_SESSION_BUS_ADDRESS:-}" ]] ||
        return 0
    notify-send --urgency="$1" --app-name="Kaiki's Hyprland Dots" \
        "$2" "$3" >/dev/null 2>&1 || true
}

case "${1:-}" in
    "") ;;
    --yes) ASSUME_YES=1 ;;
    *) printf 'Usage: ./rollback.sh [--yes]\n' >&2; exit 2 ;;
esac

[[ -f "$LAST_BACKUP_FILE" ]] || {
    printf 'No recorded backup exists.\n' >&2
    exit 1
}

backup="$(cat -- "$LAST_BACKUP_FILE")"
[[ -d "$backup" ]] || {
    printf 'Recorded backup is missing: %s\n' "$backup" >&2
    exit 1
}

if (( ASSUME_YES == 0 )); then
    if [[ -t 0 && -t 1 ]]; then
        printf 'Restore %s into %s? [y/N] ' "$backup" "$TARGET_CONFIG"
        read -r answer
        [[ "$answer" =~ ^[Yy]$ ]] || exit 0
    else
        notify_user normal "Hyprland dots rollback needs confirmation" \
            "Run rollback.sh in a terminal or pass --yes."
        printf 'No terminal attached; pass --yes to confirm.\n' >&2
        exit 1
    fi
fi

restored=0
while IFS= read -r -d '' source; do
    relative="${source#"$backup/"}"
    destination="$TARGET_CONFIG/$relative"
    mkdir -p "$(dirname -- "$destination")"
    cp -a -- "$source" "$destination"
    ((restored += 1))
done < <(find "$backup" \( -type f -o -type l \) -print0)

printf 'Rollback completed. Restored %s files from %s\n' "$restored" "$backup"
notify_user normal "Hyprland dots rollback completed" \
    "Restored $restored files from the latest backup."
