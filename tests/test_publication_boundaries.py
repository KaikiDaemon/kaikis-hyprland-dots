from pathlib import Path
import subprocess
import unittest


REPO = Path(__file__).resolve().parents[1]
FORBIDDEN_TRACKED_PATHS = {
    "WALLPAPERS.md",
    "config/hypr/hyprpaper.conf",
    "config/hypr/wallpaper-switcher.py",
    "tests/test_wallpaper_switcher.py",
}
FORBIDDEN_TRACKED_PREFIXES = (
    "config/hypr/wallpaper/",
    "config/systemd/user/wallpaper-switcher",
)
REQUIRED_IGNORE_RULES = {
    "config/hypr/hyprpaper.conf",
    "config/hypr/wallpaper-switcher.py",
    "config/hypr/wallpaper/",
    "config/systemd/user/wallpaper-switcher.service",
    "config/systemd/user/wallpaper-switcher-*.timer",
}


def tracked_paths() -> set[str]:
    result = subprocess.run(
        ["git", "ls-files"],
        cwd=REPO,
        check=True,
        text=True,
        stdout=subprocess.PIPE,
    )
    return set(result.stdout.splitlines())


class PublicationBoundaryTests(unittest.TestCase):
    def test_wallpaper_subsystem_is_not_tracked(self):
        tracked = tracked_paths()
        forbidden = sorted(
            path
            for path in tracked
            if path in FORBIDDEN_TRACKED_PATHS
            or path.startswith(FORBIDDEN_TRACKED_PREFIXES)
        )
        self.assertEqual(forbidden, [])

    def test_wallpaper_runtime_hooks_are_disabled(self):
        controls = (REPO / "config/hypr/Controls.lua").read_text(encoding="utf-8")
        session = (REPO / "config/hypr/Session.lua").read_text(encoding="utf-8")
        self.assertNotIn("wallpaper", controls.lower())
        self.assertNotIn("hyprpaper", session.lower())

    def test_hyprland_default_wallpaper_is_disabled(self):
        desktop = (REPO / "config/hypr/Desktop.lua").read_text(encoding="utf-8")
        self.assertRegex(desktop, r"force_default_wallpaper\s*=\s*0(?:\D|$)")

    def test_local_wallpaper_files_are_ignored(self):
        rules = {
            line.strip()
            for line in (REPO / ".gitignore").read_text(encoding="utf-8").splitlines()
            if line.strip() and not line.lstrip().startswith("#")
        }
        self.assertEqual(sorted(REQUIRED_IGNORE_RULES - rules), [])


if __name__ == "__main__":
    unittest.main()
