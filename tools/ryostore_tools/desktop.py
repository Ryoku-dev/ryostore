"""Private native desktop sessions for item runtime and screenshot checks."""
from __future__ import annotations

import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time


class Desktop:
    def __init__(self, core: Path, item: Path, *, geometry: tuple[int, int] | None = None, compositor_config: str = ""):
        self.core = core.resolve()
        self.item = item.resolve()
        self.geometry = geometry
        self.compositor_config = compositor_config
        self.root = Path(tempfile.mkdtemp(prefix=f"{item.name}-desktop-"))
        self.runtime = self.root / "run"
        self.runtime.mkdir(mode=0o700)
        self._runtime_alias: Path | None = None
        # Linux Unix socket names are limited to 108 bytes, including Qt's suffix.
        if len(str(self.runtime).encode()) + len("/quickshell/by-id/xxxxxxxxxxxx/ipc.sock") >= 108:
            alias = Path(tempfile.mkdtemp(prefix="ryoqs-", dir="/tmp"))
            alias.rmdir()
            alias.symlink_to(self.runtime, target_is_directory=True)
            self._runtime_alias = alias
            self.runtime = alias
        self.processes: list[subprocess.Popen] = []
        self.logs = []
        inherited = os.environ.copy()
        host_runtime = inherited.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
        self.host_display = str(Path(host_runtime) / inherited.get("WAYLAND_DISPLAY", "wayland-0"))
        # A shell that finds the live compositor's socket or name drives the person's own screen from in here.
        self.env = {k: v for k, v in inherited.items() if not k.startswith(
            ("RYOKU_", "RYOSTORE_", "QS_", "__QUICKSHELL_", "NIRI_", "HYPRLAND_", "UMBRIEL_", "ZEN_", "SWAYSOCK",
             "XDG_SESSION_", "DESKTOP_SESSION", "PULSE_", "PIPEWIRE_"))}
        self.env["XDG_CURRENT_DESKTOP"] = "niri"
        modules = Path.home() / ".local/lib/qt6/qml"
        imports = self.root / "imports/qml"
        (imports / "Ryoku").mkdir(parents=True)
        (imports / "Ryoku/Ui").symlink_to(self.core / "ryoku/ui", target_is_directory=True)
        (imports / "Lithic").symlink_to(self.core / "docs/lithic/library/qml/Lithic", target_is_directory=True)
        (imports.parent / "go").symlink_to(self.core / "docs/lithic/library/go", target_is_directory=True)
        self.env.update(XDG_RUNTIME_DIR=str(self.runtime), DISPLAY="", WAYLAND_DISPLAY=self.host_display,
            DBUS_SESSION_BUS_ADDRESS="unix:path=" + str(self.runtime / "no-session-bus"),
            DBUS_SYSTEM_BUS_ADDRESS="unix:path=" + str(self.runtime / "no-system-bus"),
            QML_IMPORT_PATH=f"{imports}:{self.item / 'qml'}:{self.core / 'ryoku/shell/quickshell'}:{modules}",
            QT_QPA_PLATFORM="wayland", QML_XHR_ALLOW_FILE_READ="1", QT_QUICK_CONTROLS_STYLE="Basic", QT_QPA_PLATFORMTHEME="",
            QT_NO_XDG_DESKTOP_PORTAL="1", GTK_USE_PORTAL="0", GSETTINGS_BACKEND="keyfile")
        self.env["QML2_IMPORT_PATH"] = self.env["QML_IMPORT_PATH"]
        self.env.update(self.home("session"))

    def home(self, name: str) -> dict[str, str]:
        home = self.root / name / "home"
        home.mkdir(parents=True, exist_ok=True)
        return dict(self.env, HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"),
            XDG_CACHE_HOME=str(home / ".cache"), XDG_DATA_HOME=str(home / ".local/share"),
            XDG_STATE_HOME=str(home / ".local/state"))

    @staticmethod
    def wait(check, process, message: str, seconds: float = 30):
        deadline = time.monotonic() + seconds
        while time.monotonic() < deadline and process.poll() is None:
            result = check()
            if result:
                return result
            time.sleep(.1)
        raise RuntimeError(message)

    def start(self):
        if self.geometry:
            width, height = self.geometry
            x = self.spawn(["Xvfb", "-displayfd", "1", "-screen", "0", f"{width}x{height}x24", "-nolisten", "tcp"],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
            self.env.update(DISPLAY=":" + x.stdout.readline().strip(), WAYLAND_DISPLAY="", WINIT_UNIX_BACKEND="x11")
        config = self.root / "bus.conf"
        config.write_text('<busconfig><type>session</type><listen>unix:tmpdir=' + str(self.runtime) + '</listen><auth>EXTERNAL</auth><policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy></busconfig>')
        bus = self.spawn(["dbus-daemon", "--nofork", "--print-address=1", "--config-file=" + str(config)],
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        self.env["DBUS_SESSION_BUS_ADDRESS"] = bus.stdout.readline().strip()
        config = self.root / "niri.kdl"
        config.write_text('animations { off; }\nhotkey-overlay { skip-at-startup; }\n' + self.compositor_config)
        compositor = self.shell_process(["niri", "-c", str(config)], self.root / "compositor.log")
        self.wait(lambda: list(self.runtime.glob("niri.*.sock")), compositor,
            "Private compositor did not start; see " + str(self.root / "compositor.log"))
        if self.geometry:
            window = self.run(["xdotool", "search", "--name", "niri"]).stdout.splitlines()[0]
            self.run(["xdotool", "windowsize", window, str(self.geometry[0]), str(self.geometry[1])])
        self.env.update(WAYLAND_DISPLAY=next(p.name for p in self.runtime.glob("wayland-*") if not p.name.endswith(".lock")),
            NIRI_SOCKET=str(next(self.runtime.glob("niri.*.sock"))))
        self.wait(lambda: self.run(["niri", "msg", "-j", "outputs"]).stdout not in ("", "{}\n"), compositor, "No private output")
        return self

    def run(self, command, *, env=None, check=True, timeout=30):
        return subprocess.run(command, env=env or self.env, text=True, capture_output=True, check=check, timeout=timeout)

    def spawn(self, command, *, env=None, **kwargs):
        process = subprocess.Popen(command, env=env or self.env, start_new_session=True, **kwargs)
        self.processes.append(process)
        return process

    def shell_process(self, command, log: Path, *, env=None):
        stream = log.open("w")
        self.logs.append(stream)
        return self.spawn(command, env=env, stdout=stream, stderr=subprocess.STDOUT)

    def layers(self):
        return json.loads(self.run(["niri", "msg", "-j", "layers"]).stdout)

    def screenshot(self, path: Path, region: str | None = None):
        self.run(["grim", *( ["-g", region] if region else ["-o", "winit"] ), str(path)])

    @staticmethod
    def stop(process):
        if process.poll() is None:
            os.killpg(process.pid, signal.SIGTERM)
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()

    def close(self):
        for process in reversed(self.processes):
            self.stop(process)
        for stream in self.logs:
            stream.close()
        if self._runtime_alias is not None:
            self._runtime_alias.unlink(missing_ok=True)
            self._runtime_alias = None

    def __enter__(self):
        try:
            return self.start()
        except BaseException:
            self.close()
            raise

    def __exit__(self, *_):
        self.close()
