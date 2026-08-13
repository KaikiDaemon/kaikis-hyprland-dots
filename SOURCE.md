# Source and maintenance policy

## Migration source

The configuration imported by the 2026 repository-layout migration came from:

`/home/kaiki/Projects/Sara/DesktopConfig/config/`

That handoff was authoritative for the migration. Configuration semantics
were preserved except for the wallpaper subsystem, which the owner directed
must remain local-only. Trailing whitespace was normalized and
authenticated/runtime state was not published.

## Current source of truth

The working repository at:

`/home/kaiki/Projects/Git/kaikis-hyprland-dots/`

becomes authoritative only after the migration commit is successfully pushed
to and verified on GitHub. Until then,
`/home/kaiki/Projects/Sara/DesktopConfig/config/` remains authoritative. After
that handoff, make future desktop-configuration changes in the repository
first, review them with Git, and then apply the selected files to a live
`~/.config` tree. Do not silently copy changes back from a live host.

## Deliberate exclusions

The migration excludes:

- `config/gh/`, including GitHub authentication/account state;
- `config/hypr/wallpaper/`, including all images and the local catalog;
- `config/hypr/hyprpaper.conf` and `config/hypr/wallpaper-switcher.py`;
- wallpaper-switcher service and timer units under `config/systemd/user/`;
- `config/systemd/user/graphical-session.target.wants/`, which represents
  machine-local service enablement rather than portable unit definitions.

Credentials, tokens, cookies, caches, browser profiles, editor sessions, and
other authenticated application state must never be added to this public
repository.
