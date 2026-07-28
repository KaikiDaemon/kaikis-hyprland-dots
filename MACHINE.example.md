# Local machine checklist

Before installation, create `hypr/Local.lua` from `hypr/Local.example.lua` and decide:

- output names, resolution/refresh, position, scale, and workspace affinity;
- GPU-specific environment variables (the example shows optional NVIDIA values);
- browser, file manager, terminal, launcher, and optional application commands;
- which applications, if any, should autostart;
- whether to enable the included KarasuNight wallpaper pair and cycling;
- whether controller output names require `hypr/wallpaper-switcher.env` overrides;
- whether optional ani-cli bindings or Discord/Spotify special workspaces are desired;
- whether the Dracula/Papirus/Noto/Font Awesome appearance dependencies are installed.

Do not commit the resulting local file, personal GTK bookmarks, machine IDs, credentials, runtime state, caches, generated files, or service-enablement links.
