#!/usr/bin/env python3
"""Safe two-monitor wallpaper switching for desktop Hyprland session."""

from __future__ import annotations

import argparse
import contextlib
import datetime as dt
import fcntl
import json
import os
from pathlib import Path
import re
import secrets
import stat
import subprocess
import sys
import tempfile
import time
from typing import Any, Iterator, Sequence

SCHEMA = 1
LEFT_OUTPUT = os.environ.get("WALLPAPER_SWITCHER_LEFT_OUTPUT", "MONITOR-1")
RIGHT_OUTPUT = os.environ.get("WALLPAPER_SWITCHER_RIGHT_OUTPUT", "MONITOR-2")
WALLPAPER_DIR = Path(os.environ.get("WALLPAPER_SWITCHER_WALLPAPER_DIR", str(Path.home() / ".config/hypr/wallpaper")))
STATE_HOME = Path(os.environ.get("WALLPAPER_SWITCHER_STATE_HOME", os.environ.get("XDG_STATE_HOME", str(Path.home() / ".local/state"))))
RUNTIME_HOME = Path(os.environ.get("WALLPAPER_SWITCHER_RUNTIME_HOME", os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")))
STATE_DIR = STATE_HOME / "wallpaper-switcher"
RUNTIME_DIR = RUNTIME_HOME / "wallpaper-switcher"
STATE_FILE = STATE_DIR / "state.json"
SESSION_FILE = RUNTIME_DIR / "session.json"
LOCK_FILE = RUNTIME_DIR / "controller.lock"
HYPRCTL = os.environ.get("WALLPAPER_SWITCHER_HYPRCTL", "hyprctl")
SYSTEMCTL = os.environ.get("WALLPAPER_SWITCHER_SYSTEMCTL", "systemctl")
NOTIFY = os.environ.get("WALLPAPER_SWITCHER_NOTIFY", "1") != "0"
MODES = ("off", "hourly", "30min", "15min", "5min")
MODE_LABELS = {"off": "OFF", "hourly": "hourly", "30min": "30 minutes", "15min": "15 minutes", "5min": "5 minutes"}
MODE_MINUTES = {"hourly": 60, "30min": 30, "15min": 15, "5min": 5}
TIMERS = {"hourly": "wallpaper-switcher-hourly.timer", "30min": "wallpaper-switcher-30min.timer", "15min": "wallpaper-switcher-15min.timer", "5min": "wallpaper-switcher-5min.timer"}
ALL_TIMERS = tuple(TIMERS.values())
PAIR_LIST_FILE = Path(
    os.environ.get(
        "WALLPAPER_SWITCHER_PAIR_LIST",
        str(WALLPAPER_DIR / "wallpapers.txt"),
    )
)
PAIR_NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._ -]*$")

class ControllerError(RuntimeError):
    """A bounded user-facing controller failure."""

def run(
    argv: Sequence[str],
    *,
    check: bool = True,
    timeout: float = 10,
    env: dict[str, str] | None = None,
) -> subprocess.CompletedProcess[str]:
    try:
        return subprocess.run(list(argv), check=check, text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout, env=env)
    except FileNotFoundError as exc:
        raise ControllerError(f"required command not found: {argv[0]}") from exc
    except subprocess.TimeoutExpired as exc:
        raise ControllerError(f"command timed out: {argv[0]}") from exc
    except subprocess.CalledProcessError as exc:
        detail = (exc.stderr or exc.stdout or "unknown command failure").strip()
        raise ControllerError(f"{argv[0]} failed: {detail}") from exc

def report(message: str, *, error: bool = False) -> None:
    print(message, file=sys.stderr if error else sys.stdout)

def notify_mode(mode: str) -> None:
    message = f"Automatic wallpaper cycling: {MODE_LABELS[mode]}"
    report(message)
    if NOTIFY:
        with contextlib.suppress(Exception):
            subprocess.run(["notify-send", "-u", "normal", "Wallpaper switcher", message], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3)

def ensure_private_dir(path: Path) -> None:
    path.mkdir(mode=0o700, parents=True, exist_ok=True)
    path.chmod(0o700)

def read_json(path: Path) -> dict[str, Any] | None:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (FileNotFoundError, json.JSONDecodeError, OSError):
        return None
    return value if isinstance(value, dict) else None

def atomic_json(path: Path, value: dict[str, Any]) -> None:
    ensure_private_dir(path.parent)
    fd, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            json.dump(value, handle, sort_keys=True, separators=(",", ":"))
            handle.write("\n")
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, path)
    except Exception as exc:
        with contextlib.suppress(FileNotFoundError):
            os.unlink(temporary)
        raise ControllerError(f"cannot update state atomically: {path}") from exc

@contextlib.contextmanager
def locked() -> Iterator[None]:
    ensure_private_dir(RUNTIME_DIR)
    with LOCK_FILE.open("a+", encoding="utf-8") as handle:
        os.chmod(LOCK_FILE, 0o600)
        fcntl.flock(handle.fileno(), fcntl.LOCK_EX)
        yield

def instances() -> list[dict[str, Any]]:
    result = run([HYPRCTL, "instances", "-j"])
    try:
        value = json.loads(result.stdout)
    except json.JSONDecodeError as exc:
        raise ControllerError("hyprctl returned malformed instance data") from exc
    if not isinstance(value, list):
        raise ControllerError("hyprctl returned unexpected instance data")
    return [item for item in value if isinstance(item, dict)]

def current_instance() -> str:
    found = instances()
    if len(found) != 1:
        raise ControllerError(f"refusing to guess Hyprland session: expected 1 instance, found {len(found)}")
    signature = found[0].get("instance")
    if not isinstance(signature, str) or not signature:
        raise ControllerError("Hyprland instance has no usable signature")
    return signature

def hyprctl(signature: str, *arguments: str) -> str:
    environment = os.environ.copy()
    # hyprpaper 0.8.4 still reads the signature from its environment even with -i.
    environment["HYPRLAND_INSTANCE_SIGNATURE"] = signature
    return run([HYPRCTL, "-i", signature, *arguments], env=environment).stdout

def validate_outputs(signature: str) -> None:
    try:
        monitors = json.loads(hyprctl(signature, "monitors", "-j"))
    except json.JSONDecodeError as exc:
        raise ControllerError("hyprctl returned malformed monitor data") from exc
    names = {item.get("name") for item in monitors if isinstance(item, dict) and item.get("disabled") is not True} if isinstance(monitors, list) else set()
    missing = [name for name in (LEFT_OUTPUT, RIGHT_OUTPUT) if name not in names]
    if missing:
        raise ControllerError("required output unavailable: " + ", ".join(missing))

def active_wallpapers(signature: str) -> dict[str, Path]:
    active: dict[str, Path] = {}
    for line in hyprctl(signature, "hyprpaper", "listactive").splitlines():
        monitor, separator, path = line.partition(": ")
        if separator and monitor and path:
            active[monitor] = Path(path)
    if LEFT_OUTPUT not in active or RIGHT_OUTPUT not in active:
        raise ControllerError("Hyprpaper did not report both managed outputs")
    return active

def read_pair_names() -> list[str]:
    try:
        lines = PAIR_LIST_FILE.read_text(encoding="utf-8").splitlines()
    except FileNotFoundError as exc:
        raise ControllerError(
            f"wallpaper pair list is unavailable: {PAIR_LIST_FILE}"
        ) from exc
    except OSError as exc:
        raise ControllerError(
            f"cannot read wallpaper pair list: {PAIR_LIST_FILE}"
        ) from exc

    names: list[str] = []
    seen: set[str] = set()

    for line_number, raw_line in enumerate(lines, start=1):
        name = raw_line.strip()
        if not name or name.startswith("#"):
            continue
        if not PAIR_NAME_RE.fullmatch(name):
            raise ControllerError(
                f"invalid wallpaper base name on line {line_number}: {name!r}"
            )
        if name in seen:
            raise ControllerError(
                f"duplicate wallpaper base name on line {line_number}: {name!r}"
            )
        seen.add(name)
        names.append(name)

    if not names:
        raise ControllerError("wallpaper pair list contains no base names")

    return names


def discover_pairs() -> list[tuple[str, Path, Path]]:
    if not WALLPAPER_DIR.is_dir():
        raise ControllerError(f"wallpaper directory is unavailable: {WALLPAPER_DIR}")

    pairs: list[tuple[str, Path, Path]] = []

    for name in read_pair_names():
        left = WALLPAPER_DIR / f"{name}1.png"
        right = WALLPAPER_DIR / f"{name}2.png"

        for path in (left, right):
            try:
                mode = path.stat(follow_symlinks=False).st_mode
            except OSError as exc:
                raise ControllerError(
                    f"listed wallpaper is unavailable: {path}"
                ) from exc
            if not stat.S_ISREG(mode) or not os.access(path, os.R_OK):
                raise ControllerError(
                    f"listed wallpaper is not a readable regular file: {path}"
                )

        pairs.append((f"{name}.png", left.resolve(), right.resolve()))

    return pairs

def durable_state() -> dict[str, Any]:
    state = read_json(STATE_FILE)
    if not state or state.get("schema") != SCHEMA:
        return {"schema": SCHEMA, "current_pair": None}
    current = state.get("current_pair")
    return {"schema": SCHEMA, "current_pair": current if isinstance(current, str) else None}

def session_state() -> dict[str, Any] | None:
    state = read_json(SESSION_FILE)
    if not state or state.get("schema") != SCHEMA:
        return None
    if not isinstance(state.get("token"), str) or not isinstance(state.get("instance"), str) or state.get("mode") not in MODES:
        return None
    return state

def require_current_session() -> tuple[dict[str, Any], str]:
    state = session_state()
    if state is None:
        raise ControllerError("session is not initialized; automatic mode remains off")
    signature = current_instance()
    if state["instance"] != signature:
        raise ControllerError("stale session token rejected; automatic mode remains off")
    return state, signature

def set_wallpaper(signature: str, output: str, path: Path) -> None:
    # hyprpaper 0.8.x loads and assigns through the wallpaper request itself.
    hyprctl(signature, "hyprpaper", "wallpaper", f"{output}, {path}, cover")

def identify_active_pair(pairs: Sequence[tuple[str, Path, Path]], active: dict[str, Path]) -> str | None:
    left, right = active.get(LEFT_OUTPUT), active.get(RIGHT_OUTPUT)
    for key, pair_left, pair_right in pairs:
        if left == pair_left and right == pair_right:
            return key
    return None

def apply_pair(signature: str, pair: tuple[str, Path, Path]) -> None:
    validate_outputs(signature)
    previous = active_wallpapers(signature)
    key, left, right = pair
    set_wallpaper(signature, LEFT_OUTPUT, left)
    try:
        set_wallpaper(signature, RIGHT_OUTPUT, right)
    except ControllerError as exc:
        try:
            set_wallpaper(signature, LEFT_OUTPUT, previous[LEFT_OUTPUT])
        except ControllerError as restore_exc:
            raise ControllerError(f"right assignment failed ({exc}); left restore also failed ({restore_exc})") from exc
        raise ControllerError(f"right assignment failed; previous left wallpaper restored: {exc}") from exc
    atomic_json(STATE_FILE, {"schema": SCHEMA, "current_pair": key})

def select_next(pairs: Sequence[tuple[str, Path, Path]], signature: str) -> tuple[str, Path, Path]:
    keys = [pair[0] for pair in pairs]
    current = durable_state()["current_pair"]
    if current not in keys:
        with contextlib.suppress(ControllerError):
            current = identify_active_pair(pairs, active_wallpapers(signature))
    return pairs[(keys.index(current) + 1) % len(pairs) if current in keys else 0]

def next_pair() -> str:
    with locked():
        signature = current_instance()
        selected = select_next(discover_pairs(), signature)
        apply_pair(signature, selected)
    report(f"Wallpaper pair: {selected[0]}")
    return selected[0]

def systemctl(*arguments: str, check: bool = True) -> None:
    run([SYSTEMCTL, "--user", *arguments], check=check)

def stop_all_timers() -> None:
    systemctl("stop", *ALL_TIMERS)

def reset_failures() -> None:
    systemctl("reset-failed", *ALL_TIMERS, "wallpaper-switcher.service", check=False)

def fresh_session(signature: str) -> dict[str, Any]:
    return {"schema": SCHEMA, "token": secrets.token_hex(32), "instance": signature, "mode": "off", "last_boundary": None}

def interactive_session() -> tuple[dict[str, Any], str]:
    signature = current_instance()
    session = session_state()
    if session is None or session["instance"] != signature:
        session = fresh_session(signature)
        # Invalidate timers inherited from an old compositor before cycling.
        atomic_json(SESSION_FILE, session)
        stop_all_timers()
        reset_failures()
    return session, signature

def startup() -> None:
    with locked():
        signature = current_instance()
        # Invalidate the old mode first, so even a stop failure remains fail-closed.
        atomic_json(SESSION_FILE, fresh_session(signature))
        stop_all_timers()
        reset_failures()
        validate_outputs(signature)
        pairs = discover_pairs()
        selected = pairs[0]
        last_error: ControllerError | None = None
        for _ in range(20):
            try:
                apply_pair(signature, selected)
                last_error = None
                break
            except ControllerError as exc:
                last_error = exc
                time.sleep(0.25)
        if last_error is not None:
            report(
                f"Starting pair assignment skipped: {last_error}",
                error=True,
            )
    report("Automatic wallpaper cycling: OFF")

def cycle_mode() -> str:
    with locked():
        session, _signature = interactive_session()
        new_mode = MODES[(MODES.index(session["mode"]) + 1) % len(MODES)]
        # Publish off before stopping old timers; a stop failure cannot leave them trusted.
        session["mode"], session["last_boundary"] = "off", None
        atomic_json(SESSION_FILE, session)
        stop_all_timers()
        session["mode"] = new_mode
        atomic_json(SESSION_FILE, session)
        if new_mode != "off":
            try:
                systemctl("start", TIMERS[new_mode])
            except ControllerError:
                session["mode"] = "off"
                atomic_json(SESSION_FILE, session)
                stop_all_timers()
                raise
    notify_mode(new_mode)
    return new_mode

def now_local() -> dt.datetime:
    override = os.environ.get("WALLPAPER_SWITCHER_NOW")
    if override:
        try:
            value = dt.datetime.fromisoformat(override)
        except ValueError as exc:
            raise ControllerError("WALLPAPER_SWITCHER_NOW is not valid ISO time") from exc
        return value.astimezone() if value.tzinfo else value
    return dt.datetime.now().astimezone()

def boundary_key(mode: str, now: dt.datetime) -> str | None:
    if mode not in MODE_MINUTES:
        return None
    matches = now.minute == 0 if mode == "hourly" else now.minute % MODE_MINUTES[mode] == 0
    return now.replace(second=0, microsecond=0).isoformat(timespec="minutes") if matches else None

def scheduled() -> bool:
    with locked():
        session, signature = require_current_session()
        boundary = boundary_key(session["mode"], now_local())
        if boundary is None or session.get("last_boundary") == boundary:
            return False
        selected = select_next(discover_pairs(), signature)
        apply_pair(signature, selected)
        session["last_boundary"] = boundary
        atomic_json(SESSION_FILE, session)
    report(f"Wallpaper pair: {selected[0]}")
    return True

def status() -> None:
    durable, session = durable_state(), session_state()
    value = {"current_pair": durable["current_pair"], "mode": session["mode"] if session else "off", "initialized": session is not None, "instance": session["instance"] if session else None, "last_boundary": session.get("last_boundary") if session else None, "managed_outputs": [LEFT_OUTPUT, RIGHT_OUTPUT]}
    print(json.dumps(value, sort_keys=True))

def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("startup", "next", "mode-cycle", "scheduled", "status", "discover"))
    arguments = parser.parse_args(argv)
    try:
        {"startup": startup, "next": next_pair, "mode-cycle": cycle_mode, "scheduled": scheduled, "status": status, "discover": lambda: print(json.dumps([pair[0] for pair in discover_pairs()]))}[arguments.command]()
    except ControllerError as exc:
        report(str(exc), error=True)
        return 1
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
