#!/usr/bin/env python3
"""The compositor's own numbers, and the theme files Shima publishes for itself.

Reading the compositor config is fine; writing it is Ryoku's, so every write verb
here refuses with one line. Colouring other applications is Ryoku's too.
"""
from __future__ import annotations

import fcntl
import json
import os
from pathlib import Path
import re
import sys
import time

from . import core

NIRI_READS = {
    "outputs", "get-input", "get-hot-corners", "get-layout", "get-animations",
    "get-animation-presets", "get-window-rules", "get-blur", "list-cursor-themes",
    "validate", "detect-customizations", "get-binds", "get-alt-tab",
}


def niri_config(args):
    """niri-config <read>: the shipped reader; every write is Ryoku's."""
    if not args or args[0] not in NIRI_READS:
        return core.fail("shima niri-config: Ryoku writes the compositor config,"
                         " not this item", 1)
    reader = core.SCRIPTS / "niri-config.py"
    if not reader.is_file():
        return core.fail("shima niri-config: the config reader is not installed", 1)
    return core.follow([core.PYTHON, str(reader), *args])


CATEGORIES = [
    "System", "Shell", "Window Switcher", "Screenshots", "Applications", "Window Management",
    "Layout", "Resize", "Focus", "Move Windows", "Monitors", "Workspaces", "Media",
    "Brightness", "Other",
]
TERMINALS = ("foot", "kitty", "alacritty", "wezterm", "ghostty", "konsole", "gnome-terminal")
FILE_MANAGERS = ("dolphin", "nautilus", "thunar", "nemo", "pcmanfm", "ranger")
BROWSERS = ("firefox", "zen-browser", "chromium", "brave", "vivaldi")
ACTION_NAMES = dict(pair.split("=") for pair in """toggle-overview=Niri overview;quit=Quit Niri
toggle-keyboard-shortcuts-inhibit=Toggle shortcuts inhibit;power-off-monitors=Turn screens off
show-hotkey-overlay=Niri hotkey overlay;close-window=Close window;maximize-column=Maximize column
maximize-window-to-edges=Maximize to edges;fullscreen-window=Fullscreen
toggle-window-floating=Toggle floating;switch-focus-between-floating-and-tiling=Switch float/tile focus
center-column=Center column;center-visible-columns=Center visible columns
expand-column-to-available-width=Expand to available width
consume-or-expel-window-left=Consume/expel left;consume-or-expel-window-right=Consume/expel right
expel-window-from-column=Expel from column;consume-window-into-column=Consume into column
switch-preset-column-width=Cycle column width;switch-preset-window-height=Cycle window height
reset-window-height=Reset window height;toggle-column-tabbed-display=Toggle tabbed display
focus-column-left=Focus left;focus-column-right=Focus right;focus-window-up=Focus up
focus-window-down=Focus down;focus-column-first=Focus first column;focus-column-last=Focus last column
focus-monitor-left=Focus monitor left;focus-monitor-right=Focus monitor right
focus-monitor-up=Focus monitor up;focus-monitor-down=Focus monitor down;move-column-left=Move left
move-column-right=Move right;move-window-up=Move up;move-window-down=Move down
move-column-to-first=Move to first;move-column-to-last=Move to last
move-column-to-monitor-left=Move to monitor left;move-column-to-monitor-right=Move to monitor right
move-column-to-monitor-up=Move to monitor up;move-column-to-monitor-down=Move to monitor down
focus-workspace-up=Previous workspace;focus-workspace-down=Next workspace
move-column-to-workspace-up=Move to previous workspace
move-column-to-workspace-down=Move to next workspace;move-workspace-up=Move workspace up
move-workspace-down=Move workspace down;screenshot=Screenshot;screenshot-screen=Screenshot the screen
screenshot-window=Screenshot the window""".replace("\n", ";").split(";"))
IPC_NAMES = {tuple(call.split(" ")): name for call, name in (pair.split("=") for pair in """
altSwitcher next=Next window;altSwitcher previous=Previous window;overlay toggle=Shell overlay
overview toggle=Shell overview;clipboard toggle=Clipboard;lock activate=Lock screen
lock focus=Focus the lock screen;region menu=Region tools;region screen=Screenshot the screen
region window=Screenshot the window;region recordWithSound=Record a region with sound
region record=Record a region;region screenshot=Screenshot a region;region ocr=Read text in a region
region search=Search a region by image;wallpaperSelector toggle=Wallpaper selector
settings open=Settings;taskview toggle=Task view;search toggle=Search;equalizer toggle=Equalizer
cheatsheet toggle=Cheatsheet;panelFamily cycle=Next panel style;session toggle=Power menu
browser open=Browser;audio volumeUp=Volume up;audio volumeDown=Volume down;audio mute=Mute audio
audio micMute=Mute microphone;brightness increment=Brightness up;brightness decrement=Brightness down
mpris playPause=Play or pause;mpris next=Next track;mpris previous=Previous track
notifications clearAll=Clear notifications;gamemode toggle=Game mode;launcher terminal=Terminal
launcher close-window=Close window""".strip().replace("\n", ";").split(";"))}
SHELL = r'spawn\s+"(?:[^"]*/)?inir"\s+'


def niri_keybinds(args):
    """niri-keybinds [config.kdl]: the cheat sheet tree {children, configPath}."""
    if len(args) > 1:
        return core.fail("usage: shima-accel niri-keybinds [config.kdl]", 2)
    path = Path(args[0]) if args else Path(core.config_dir()) / "niri" / "config.kdl"
    if not path.is_file():
        core.dump({"error": f"Config not found: {path}", "children": []})
        return 0

    def include(match):
        other = path.parent / match.group(1)
        return other.read_text(errors="replace") if other.is_file() else ""

    content = re.sub(r'(?m)^include\s+"([^"]+)"\s*$', include, path.read_text(errors="replace"))
    normal, recent = _binds_blocks(content)
    if not normal and not recent:
        core.dump({"error": "No binds block found", "children": []})
        return 0
    # A later binds block wins on the same keys; recent-windows binds only fill gaps.
    merged = {}
    for blocks, later_wins in ((normal, True), (recent, False)):
        for bind in (b for block in blocks for b in _parse_block(block)):
            where = (tuple(bind["mods"]), bind["key"])
            if later_wins or where not in merged:
                merged[where] = bind
    grouped = {}
    for bind in merged.values():
        grouped.setdefault(_category(bind), []).append(
            {"mods": bind["mods"], "key": bind["key"], "comment": bind["comment"]})
    core.dump({"children": [{"name": name, "children": [{"keybinds": grouped[name]}]}
                            for name in CATEGORIES if name in grouped],
               "configPath": str(path)})
    return 0


def _binds_blocks(content: str):
    """Every top-level binds {} in file order, and the one inside recent-windows {}."""
    text = "\n".join("" if line.lstrip().startswith("//") else line for line in content.split("\n"))
    normal, recent, parents, index = [], [], [], 0
    while index < len(text):
        if text[index] == "}" and parents:
            parents.pop()
        elif text[index] == "{":
            header = re.search(r"([A-Za-z0-9_-]+)\s*$", text[max(index - 64, 0):index])
            name = header.group(1) if header else ""
            if name == "binds" and (not parents or parents == ["recent-windows"]):
                end, depth = index + 1, 1
                while end < len(text) and depth:
                    depth += {"{": 1, "}": -1}.get(text[end], 0)
                    end += 1
                (recent if parents else normal).append(text[index + 1:end - 1])
                index = end
                continue
            parents.append(name)
        index += 1
    return normal, recent


def _parse_block(block: str):
    lines = iter(block.split("\n"))
    for line in lines:
        match = re.match(r"^([A-Za-z0-9+_]+)\s*(.*?)(\{.*)$", line.strip())
        if not match:
            continue
        title = re.search(r'hotkey-overlay-title="([^"]+)"', match.group(2))
        rest = match.group(3)
        if re.search(r"\{[^}]+\}", rest):
            action = re.search(r"\{\s*([^}]+)\s*\}", rest).group(1).strip().rstrip(";")
        else:
            parts = []
            for inner in lines:
                inner = inner.strip()
                if inner == "}":
                    break
                if inner and not inner.startswith("//"):
                    parts.append(inner.rstrip(";"))
            action = " ".join(parts)
        *mods, key = match.group(1).split("+")
        yield {"mods": ["Super" if m in ("Mod", "Super") else m for m in mods], "key": _key_name(key),
               "action": action, "comment": title.group(1) if title else _label(action)}


def _key_name(key: str) -> str:
    if key.startswith("XF86Audio"):
        return key.replace("XF86Audio", "").replace("RaiseVolume", "Vol+").replace("LowerVolume", "Vol-")
    if key.startswith("XF86MonBrightness"):
        return key.replace("XF86MonBrightness", "Brightness").replace("Up", "+").replace("Down", "-")
    return key.replace("XF86", "", 1) if key.startswith("XF86") else key


def _shell_call(action: str):
    """(target, function) when the bind runs the shell."""
    found = re.search(SHELL + r'"ipc"\s+"call"\s+"([\w-]+)"\s+"([\w-]+)"', action)
    if found:
        return found.groups()
    for word, call in (("settings", ("settings", "open")), ("terminal", ("launcher", "terminal")),
                       ("close-window", ("launcher", "close-window")), ("browser", ("browser", "open"))):
        if re.search(SHELL + rf'"{word}"(?:\s|;|$)', action):
            return call
    found = re.search(SHELL + r'"([\w-]+)"\s+"([\w-]+)"', action)
    return found.groups() if found else None


def _label(action: str) -> str:
    """One short phrase for the bind, from its action."""
    action = action.strip()
    if action in ACTION_NAMES:
        return ACTION_NAMES[action]
    if found := re.match(r"^(next|previous)-window\b(.*)", action):
        way = "Next" if found.group(1) == "next" else "Previous"
        return f"{way} window" + (" of this app" if "app-id" in found.group(2) else "")
    if found := re.match(r"^(focus-workspace|move-column-to-workspace|move-window-to-workspace)\s+(\d+)", action):
        verb = "Focus" if "focus" in found.group(1) else \
            "Move window to" if "window" in found.group(1) else "Move to"
        return f"{verb} workspace {found.group(2)}"
    if found := re.match(r'^set-(column-width|window-height)\s+"([+-]?\d+%?)"', action):
        what, change = found.groups()
        noun = "column" if "column" in what else "window"
        words = {"-": f"Shrink {noun}", "+": f"Grow {noun}"}.get(
            change[0], "Column width" if noun == "column" else "Window height")
        amount = change.lstrip("+-")
        return f"{words} {amount}" + ("" if amount.endswith("%") else " px")
    if action.startswith("spawn"):
        call = _shell_call(action)
        if not call and (found := re.search(r'ipc.*call.*"(\w+)".*"(\w+)"', action)):
            call = found.groups()
        if call:
            return IPC_NAMES.get(tuple(call), " ".join(call))
        for name, words in (("Terminal", ("launch-terminal.sh", *TERMINALS)),
                            ("File manager", FILE_MANAGERS), ("Browser", BROWSERS)):
            if any(word in action for word in words):
                return name
        if "wpctl" in action and "set-volume" in action:
            return "Volume up" if "+" in action else "Volume down"
        if "wpctl" in action and "set-mute" in action:
            return "Mute audio"
        if "brightnessctl" in action or "light" in action:
            return "Brightness up" if "+" in action or "inc" in action else "Brightness down"
        if "close-window" in action:
            return "Close window"
        if found := re.search(r'spawn\s+"([^"]+)"', action):
            return found.group(1).rsplit("/", 1)[-1]
    return action[:30] + "..." if len(action) > 30 else action


def _category(bind) -> str:
    comment, action = bind["comment"].lower(), bind["action"].lower()

    def said(*words):
        return any(word in comment for word in words)

    def does(*words):
        return any(word in action for word in words)

    if said("niri overview", "quit niri", "inhibit", "screens off", "hotkey overlay"):
        return "System"
    if said("shell ", "clipboard", "lock screen", "wallpaper", "settings", "cheatsheet", "panel style"):
        return "Shell"
    call = _shell_call(bind["action"])
    if call:
        for name, targets in (("Shell", ("overlay", "overview", "clipboard", "lock", "wallpaperSelector",
                                         "settings", "cheatsheet", "panelFamily", "session", "taskview",
                                         "search")),
                              ("Window Switcher", ("altSwitcher",)),
                              ("Media", ("audio", "mpris", "equalizer")), ("Brightness", ("brightness",))):
            if call[0] in targets:
                return name
    if re.search(r"ipc.*call.*(overlay|overview|clipboard|lock|wallpaper|settings|cheatsheet|panelfamily)", action):
        return "Shell"
    if "window" in comment and said("next", "previous") or does("altswitcher"):
        return "Window Switcher"
    if said("screenshot", "region"):
        return "Screenshots"
    if said("terminal", "file manager", "browser") or does(*TERMINALS, *FILE_MANAGERS, *BROWSERS):
        return "Applications"
    if said("close", "maximize", "fullscreen", "floating", "consume", "expel", "float/tile") or does("close-window"):
        return "Window Management"
    if said("cycle column", "cycle window", "reset window", "center column", "center visible",
            "expand to available", "tabbed") or does("switch-preset-column", "switch-preset-window",
                                                     "reset-window-height", "center-column", "center-visible",
                                                     "expand-column", "toggle-column-tabbed"):
        return "Layout"
    if said("shrink column", "grow column", "shrink window", "grow window") \
            or does("set-column-width", "set-window-height"):
        return "Resize"
    if said("monitor") or does("focus-monitor", "move-column-to-monitor", "move-window-to-monitor",
                               "move-workspace-to-monitor"):
        return "Monitors"
    if said("focus") and not said("workspace"):
        return "Focus"
    if said("move") and not said("workspace", "track"):
        return "Move Windows"
    if said("workspace"):
        return "Workspaces"
    if said("volume", "mute", "play", "pause", "track", "audio", "microphone") or does("mpris", "audio"):
        return "Media"
    return "Brightness" if said("brightness") else "Other"


def preset_publish(args):
    """preset-publish CONFIG GENERATED REQUEST_JSON: published or superseded."""
    if len(args) != 3:
        return core.fail("usage: preset-publish CONFIG GENERATED REQUEST_JSON", 2)
    config, generated, request = args
    try:
        payload = json.loads(request)
        chosen = json.loads(Path(config).read_text())
    except (OSError, ValueError) as error:
        return core.fail(f"preset-publish: {error}", 1)
    if not isinstance(payload, dict) or not isinstance(chosen, dict):
        return core.fail("preset-publish: expected palette object", 1)
    meta = _meta(payload)
    if meta is None:
        return core.fail("preset-publish: invalid preset metadata", 1)
    appearance = chosen.get("appearance")
    appearance = appearance if isinstance(appearance, dict) else {}
    palette = appearance.get("palette")
    palette = palette if isinstance(palette, dict) else {}

    def still_current() -> bool:
        return (appearance.get("theme") == meta and str(palette.get("type") or "auto") == "auto")

    if not still_current():
        core.say("superseded")
        return 0
    target = Path(generated)
    lock = _generation_lock(target)
    if lock is None:
        return core.fail("preset-publish: palette generation lock", 1)
    files = _payload_files(payload)
    try:
        for name, body in files.items():
            core.write_private(target / f".{name}.staged", body)
        if not still_current():
            _drop(target, files)
            core.say("superseded")
            return 0
        for name in files:
            os.replace(str(target / f".{name}.staged"), str(target / name))
    except OSError as error:
        return core.fail(f"preset-publish: {error.strerror or error}", 1)
    finally:
        os.close(lock)
    core.say("published")
    return 0


def _meta(payload: dict):
    """The preset name, only when the payload really came from a chosen preset."""
    raw = payload.get("meta")
    try:
        meta = json.loads(raw) if isinstance(raw, str) else raw
    except (TypeError, ValueError):
        return None
    if not isinstance(meta, dict):
        return None
    name = str(meta.get("preset") or "")
    if not name or name == "auto":
        return None
    if meta.get("source") != "preset" or meta.get("mode") not in ("dark", "light"):
        return None
    return name


def _payload_files(payload: dict) -> dict:
    keys = {"palette": "palette.json", "apps": "app-palette.json", "terminal": "terminal.json",
            "scss": "material_colors.scss", "colors": "colors.json", "meta": "theme-meta.json",
            "chromium": "chromium.theme"}
    out = {}
    for field, name in keys.items():
        body = payload.get(field)
        if body is None or (field == "chromium" and not str(body)):
            continue
        out[name] = (json.dumps(body, indent=2, sort_keys=True) + "\n").encode() \
            if isinstance(body, (dict, list)) else str(body).encode()
    return out


def _generation_lock(directory: Path):
    core.private_dir(directory)
    handle = os.open(str(directory / "palette-generation.lock"),
                     os.O_RDWR | os.O_CREAT | os.O_CLOEXEC, 0o600)
    deadline = time.monotonic() + 30
    while True:
        try:
            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
            return handle
        except OSError:
            if time.monotonic() >= deadline:
                os.close(handle)
                return None


def _drop(directory: Path, names) -> None:
    for name in names:
        (directory / f".{name}.staged").unlink(missing_ok=True)


def cava_config(args):
    """cava-config OUTPUT FPS SENSITIVITY BARS STEREO DESKTOP BLOCKED_JSON."""
    if len(args) != 7:
        return core.fail("usage: shima-accel cava-config <config> <fps> <sensitivity>"
                         " <bars> <stereo> <desktop> <blocked-json>", 2)
    output, fps, sensitivity, bars, stereo, desktop, blocked = args
    try:
        rates, sense, count = int(fps), int(sensitivity), int(bars)
    except ValueError:
        return core.fail("cava-config: numbers expected", 2)
    if stereo not in ("true", "false") or min(rates, sense, count) <= 0:
        return core.fail("cava-config: positive numbers and true or false expected", 2)
    picked = _audio_source(desktop, _blocked_names(blocked))
    if picked is None:
        return 3
    pipewire, source = picked
    if not source or source == "auto":
        return 3
    method = "pipewire" if pipewire else "pulse"
    channels = "stereo" if stereo == "true" else "mono"
    config = (f"[general]\nframerate = {rates}\nsensitivity = {sense}\nautosens = 1\n"
              f"bars = {count}\n\n[input]\nmethod = {method}\nsource = {source}\n\n"
              "[output]\nmethod = raw\nraw_target = /dev/stdout\n"
              f"data_format = ascii\nchannels = {channels}\n"
              "mono_option = average\n\n[smoothing]\nnoise_reduction = 20\n")
    try:
        core.write_private(output, config.encode())
    except OSError as error:
        return core.fail(f"cava-config: {error.strerror or error}", 1)
    sys.stdout.write("CAVA_CONFIG\n" + config)
    return 0


def _blocked_names(text: str):
    try:
        value = json.loads(text)
    except ValueError:
        return []
    return [str(item).lower() for item in value if item] if isinstance(value, list) else []


def _audio_source(desktop: str, blocked):
    """The monitor the visualizer reads: the player's stream, else the default sink."""
    code, info, _ = core.text(["pactl", "info"])
    if code != 0:
        return None
    pipewire = "PipeWire" in info
    code, sinks, _ = core.text(["pactl", "list", "sinks"])
    if code != 0:
        return None
    monitors, current = {}, ""
    for line in sinks.splitlines():
        entry = line.strip()
        if entry.startswith("Sink #"):
            current = entry[len("Sink #"):]
        elif entry.startswith("Name:") and current:
            monitors[current] = entry.split(":", 1)[1].strip() + ".monitor"
    code, inputs, _ = core.text(["pactl", "list", "sink-inputs"])
    if code != 0:
        return None
    streams = [s for s in map(_sink_input, inputs.split("Sink Input #")) if s]
    hints = _desktop_hints(desktop)
    for wanted in [hints, set()] if blocked and hints else [hints]:
        ranked = sorted(streams, key=lambda s: (_score_stream(s, wanted, blocked), s["index"]),
                        reverse=True)
        for stream in ranked:
            if _score_stream(stream, wanted, blocked) <= 0 or not stream["sink"]:
                continue
            # A blocked app playing on the same sink would be in its monitor.
            shared = any(other is not stream and other["sink"] == stream["sink"]
                         and not other["corked"] and _blocked(other, blocked) for other in streams)
            if shared and pipewire and stream["serial"]:
                return pipewire, stream["serial"]
            if not shared and stream["sink"] in monitors:
                return pipewire, monitors[stream["sink"]]
    if blocked:
        return None
    code, sink, _ = core.text(["pactl", "get-default-sink"])
    monitor = f"{sink.strip()}.monitor"
    if code != 0 or monitor not in monitors.values():
        return None
    return pipewire, monitor


def _sink_input(block: str):
    head, _, body = block.partition("\n")
    if not head.strip().isdigit():
        return None
    fields = {key.lower(): value.strip().strip('"').lower() for key, value in
              re.findall(r'^\s*([A-Za-z0-9._ -]+?)\s*(?:=|:)\s*(.*)$', body, re.M)}
    return {"index": int(head), "sink": fields.get("sink", ""),
            "corked": fields.get("corked", fields.get("pulse.corked", "no")) in ("yes", "true", "1"),
            "role": fields.get("media.role", ""), "name": fields.get("media.name", ""),
            "app": fields.get("application.name", ""), "id": fields.get("application.id", ""),
            "binary": fields.get("application.process.binary", ""),
            "node": fields.get("node.name", ""), "serial": fields.get("object.serial", "")}


def _identity_of(stream: dict) -> str:
    return " ".join(stream[k] for k in ("node", "name", "app", "id", "binary"))


def _blocked(stream: dict, blocked) -> bool:
    return any(word in _identity_of(stream) for word in blocked)


def _desktop_hints(desktop: str):
    """Binary names that stand for this player, the way upstream picks the stream."""
    entry = desktop.strip().lower()
    if not entry or entry == "__inir_music_player__":
        return set()
    hints = {entry.rsplit(".", 1)[-1]} - {"desktop", "client", ""}
    for root in (Path(core.home()) / ".local/share/applications", Path("/usr/share/applications")):
        found = root / f"{desktop}.desktop"
        if not found.is_file() or found.is_symlink():
            continue
        for line in found.read_text(errors="replace").splitlines():
            if line.startswith("Exec="):
                for word in line.split("=", 1)[1].split():
                    if "/" in word or word.endswith(("python", "sh")):
                        hints.add(Path(word).name)
    if "chrom" in entry or "brave" in entry:
        hints |= {"chromium", "chrome", "google-chrome", "google-chrome-stable", "brave",
                  "electron"}
    if "firefox" in entry or "zen" in entry:
        hints |= {"firefox", "zen"}
    if "youtube" in entry or "ytmusic" in entry or "yt-music" in entry:
        hints |= {"youtube-music", "youtube_music", "ytmusic", "mpv", "electron"}
    return hints


EXCLUDED_APPS = ("quickshell", "discord", "vesktop", "webrtc", "teams", "zoom", "slack",
                 "telegram-desktop", "element", "speech-dispatcher", "sd_dummy", "steam voice")


def _score_stream(stream: dict, hints, blocked) -> int:
    identity = _identity_of(stream)
    if (any(word in stream["app"] for word in EXCLUDED_APPS) or stream["binary"] in EXCLUDED_APPS
            or stream["role"] in ("communication", "phone") or _blocked(stream, blocked)):
        return -10000
    if stream["corked"]:
        return -5000
    score = 180
    if stream["role"] == "music":
        score += 120
    elif stream["role"] in ("video", "multimedia"):
        score += 50
    elif stream["role"]:
        score -= 20
    if hints and not (set((stream["binary"], stream["node"], stream["id"])) & hints
                      or any(hint in identity for hint in hints)):
        return -1000
    if hints:
        if stream["binary"] in hints:
            score += 500
        if stream["node"] in hints or stream["id"] in hints:
            score += 420
        if any(hint in identity for hint in hints):
            score += 260
    return score


def app_colouring(args):
    """Colouring another application is Ryoku's, through matugen and its themes."""
    return core.fail("shima: Ryoku colours the other applications (Settings > Appearance,"
                     " ryoku-shell theme), so this item writes none of them", 1)


def system_fonts(args):
    """The system fonts belong to Ryoku's appearance settings."""
    return core.fail("shima: the system fonts are Ryoku's (Settings > Appearance > Fonts)", 1)


def icon_theme(args):
    """The icon theme is Ryoku's, written by its theme service."""
    return core.fail("shima: icon themes are Ryoku's (Settings > Appearance)", 1)


def ini_set(args):
    """Editing another application's config file is not this item's."""
    return core.fail("shima: Ryoku writes the other applications' settings, not this item", 2)
