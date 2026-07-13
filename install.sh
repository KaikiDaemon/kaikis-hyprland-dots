#!/usr/bin/env bash
set -Eeuo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE_CONFIG="$SCRIPT_DIR/config"
TARGET_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/kaikis-hyprland-dots"
BACKUP_ROOT="$STATE_ROOT/backups"
LAST_BACKUP_FILE="$STATE_ROOT/last-backup"
ASSUME_YES=0
CHECK_ONLY=0
NO_NOTIFY=0

usage() {
    printf '%s\n' \
        'Usage: ./install.sh [--check] [--yes] [--no-notify]' \
        '' \
        '  --check       Check dependencies only' \
        '  --yes         Install without an interactive prompt' \
        '  --no-notify   Disable desktop notifications' \
        '  -h, --help    Show help'
}

notify_user() {
    local urgency="$1" title="$2" message="$3"
    (( NO_NOTIFY == 0 )) || return 0
    command -v notify-send >/dev/null 2>&1 || return 0
    [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}${DBUS_SESSION_BUS_ADDRESS:-}" ]] ||
        return 0
    notify-send --urgency="$urgency" \
        --app-name="Kaiki's Hyprland Dots" \
        "$title" "$message" >/dev/null 2>&1 || true
}

fail() {
    printf 'ERROR: %s\n' "$1" >&2
    notify_user critical "Hyprland dots installation failed" "$1"
    exit 1
}

declare -A REQUIRED=(
    [brightnessctl]="brightnessctl"
    [dbus-update-activation-environment]="dbus"
    [hyprctl]="Hyprland"
    [hyprpaper]="Hyprpaper"
    [jq]="jq"
    [kitty]="Kitty"
    [mako]="Mako"
    [pactl]="libpulse or PulseAudio utilities"
    [pgrep]="procps"
    [playerctl]="Playerctl"
    [rofi]="Rofi"
    [systemctl]="systemd"
    [waybar]="Waybar"
    [wpctl]="WirePlumber"
    [xdg-settings]="xdg-utils"
)

declare -A OPTIONAL=(
    [ani-cli]="ani-cli"
    [discord]="Discord"
    [hyprshot]="Hyprshot"
    [librewolf]="LibreWolf"
    [nautilus]="Nautilus"
    [notify-send]="desktop notifications"
    [pavucontrol]="Pavucontrol"
    [protonvpn-app]="Proton VPN"
    [spotify-launcher]="Spotify Launcher"
)

check_dependencies() {
    local -a missing_required=()
    local -a missing_optional=()
    local command_name

    while IFS= read -r command_name; do
        command -v "$command_name" >/dev/null 2>&1 ||
            missing_required+=("$command_name — ${REQUIRED[$command_name]}")
    done < <(printf '%s\n' "${!REQUIRED[@]}" | sort)

    while IFS= read -r command_name; do
        command -v "$command_name" >/dev/null 2>&1 ||
            missing_optional+=("$command_name — ${OPTIONAL[$command_name]}")
    done < <(printf '%s\n' "${!OPTIONAL[@]}" | sort)

    if ((${#missing_required[@]})); then
        printf '%s\n' 'Missing required dependencies:'
        printf '  - %s\n' "${missing_required[@]}"
    else
        printf '%s\n' 'All required command dependencies are available.'
    fi

    if ((${#missing_optional[@]})); then
        printf '\n%s\n' 'Missing optional dependencies:'
        printf '  - %s\n' "${missing_optional[@]}"
    fi

    if ((${#missing_required[@]})); then
        notify_user critical "Hyprland dots: dependencies missing" \
            "${#missing_required[@]} required dependencies are missing."
        return 1
    fi

    if ((${#missing_optional[@]})); then
        notify_user normal "Hyprland dots: optional apps missing" \
            "${#missing_optional[@]} optional dependencies are unavailable."
    fi
    return 0
}

while (($#)); do
    case "$1" in
        --check) CHECK_ONLY=1 ;;
        --yes) ASSUME_YES=1 ;;
        --no-notify) NO_NOTIFY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; fail "Unknown option: $1" ;;
    esac
    shift
done

[[ -d "$SOURCE_CONFIG" ]] || fail "Repository config directory is missing."

dependencies_ok=1
check_dependencies || dependencies_ok=0

if (( CHECK_ONLY )); then
    (( dependencies_ok )) || exit 2
    exit 0
fi

(( dependencies_ok )) ||
    fail "Install the required dependencies listed above, then run again."

if (( ASSUME_YES == 0 )); then
    if [[ -t 0 && -t 1 ]]; then
        printf '\nInstall configuration into %s? [y/N] ' "$TARGET_CONFIG"
        read -r answer
        [[ "$answer" =~ ^[Yy]$ ]] || {
            printf '%s\n' 'Installation cancelled.'
            exit 0
        }
    else
        notify_user normal "Hyprland dots require confirmation" \
            "Run install.sh in a terminal or pass --yes."
        fail "No terminal attached. Re-run with --yes to confirm."
    fi
fi

timestamp="$(date +%Y%m%d-%H%M%S)"
backup="$BACKUP_ROOT/$timestamp"
mkdir -p "$backup" "$TARGET_CONFIG" "$STATE_ROOT"

is_preserved() {
    case "$1" in
        hypr/AutoStart.local.lua|hypr/wallpaper|hypr/wallpaper/*|\
        gtk-3.0/bookmarks|gtk-4.0/gtk.css|gtk-4.0/gtk-dark.css)
            return 0 ;;
        *) return 1 ;;
    esac
}

mapfile -d '' source_files < <(
    find "$SOURCE_CONFIG" \( -type f -o -type l \) -print0 | sort -z
)
((${#source_files[@]})) || fail "No configuration files were found."

copied=0
backed_up=0
for source in "${source_files[@]}"; do
    relative="${source#"$SOURCE_CONFIG/"}"
    is_preserved "$relative" && continue

    destination="$TARGET_CONFIG/$relative"
    backup_destination="$backup/$relative"

    if [[ -e "$destination" || -L "$destination" ]]; then
        mkdir -p "$(dirname -- "$backup_destination")"
        cp -a -- "$destination" "$backup_destination"
        ((backed_up += 1))
    fi

    mkdir -p "$(dirname -- "$destination")"
    cp -a -- "$source" "$destination"
    ((copied += 1))
done

printf '%s\n' "$backup" > "$LAST_BACKUP_FILE"

printf '\nInstallation completed.\n'
printf 'Installed files: %s\n' "$copied"
printf 'Backed-up existing files: %s\n' "$backed_up"
printf 'Backup: %s\n' "$backup"
printf 'Wallpapers expected under: %s/hypr/wallpaper/\n' "$TARGET_CONFIG"

notify_user normal "Hyprland dots installed" \
    "Installed $copied files. Backup: $backup"
