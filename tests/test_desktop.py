import os
from pathlib import Path
import shutil
import unittest
from unittest.mock import patch

from ryostore_tools.desktop import Desktop


class PrivateDesktopEnvironment(unittest.TestCase):
    def test_session_cannot_inherit_host_control_or_audio_sockets(self):
        with patch.dict(os.environ, {"RYOKU_SHELL_SOCKET":"/host/shell", "NIRI_SOCKET":"/host/compositor", "PULSE_SERVER":"/host/audio", "PIPEWIRE_REMOTE":"host-audio", "DBUS_SESSION_BUS_ADDRESS":"unix:path=/host/bus"}):
            desktop = Desktop(Path("/source/core"), Path("/source/demo"))
        try:
            for key in ("RYOKU_SHELL_SOCKET", "NIRI_SOCKET", "PULSE_SERVER", "PIPEWIRE_REMOTE"):
                self.assertNotIn(key, desktop.env)
            self.assertTrue(desktop.env["DBUS_SESSION_BUS_ADDRESS"].startswith("unix:path=" + str(desktop.runtime)))
            a, b = desktop.home("a"), desktop.home("b")
            self.assertNotEqual(a["HOME"], b["HOME"])
            self.assertTrue(a["XDG_CONFIG_HOME"].startswith(str(desktop.root)))
            self.assertEqual(a["XDG_RUNTIME_DIR"], str(desktop.runtime))
        finally:
            desktop.close()
            shutil.rmtree(desktop.root)

    def test_session_does_not_take_the_live_compositor_for_its_own(self):
        live = {"UMBRIEL_SOCKET": "/host/umbriel", "ZEN_SOCKET": "/host/zen", "HYPRLAND_INSTANCE_SIGNATURE": "host", "SWAYSOCK": "/host/sway",
                "XDG_CURRENT_DESKTOP": "umbriel", "XDG_SESSION_DESKTOP": "umbriel", "DESKTOP_SESSION": "umbriel"}
        with patch.dict(os.environ, live):
            desktop = Desktop(Path("/source/core"), Path("/source/demo"))
        try:
            self.assertEqual([key for key in live if live[key] in desktop.env.get(key, "")], [])
            self.assertEqual(desktop.env["XDG_CURRENT_DESKTOP"], "niri")
        finally:
            desktop.close()
            shutil.rmtree(desktop.root)

    def test_long_scratch_path_uses_and_cleans_its_private_runtime_alias(self):
        import tempfile
        with tempfile.TemporaryDirectory(prefix="native-long-" + "x" * 65) as scratch:
            with patch("tempfile.tempdir", scratch):
                desktop = Desktop(Path("/source/core"), Path("/source/demo"))
            alias = desktop.runtime
            try:
                self.assertLess(len(str(alias / "quickshell/by-id/xxxxxxxxxxxx/ipc.sock").encode()), 108)
                self.assertEqual(alias.resolve(), (desktop.root / "run").resolve())
                imports = Path(desktop.env["QML_IMPORT_PATH"].split(":")[0])
                self.assertEqual((imports / "Ryoku/Ui").readlink(), Path("/source/core/ryoku/ui"))
                self.assertEqual((imports.parent / "go").readlink(), Path("/source/core/docs/lithic/library/go"))
            finally:
                desktop.close()
            self.assertFalse(alias.is_symlink())
