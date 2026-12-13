pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool wallpaperPlaying: raw.wallpaperPlaying ?? true
    property bool doNotDisturb: raw.doNotDisturb ?? false
    property bool loading: false
    property var raw: parse(file.text())
    property string pendingWallRequest
    property bool wallpaperControlActive: false

    function parse(text): var {
        try {
            return JSON.parse(text || "{}");
        } catch (error) {
            return {};
        }
    }

    function save(): void {
        if (!loading)
            file.setText(JSON.stringify({ wallpaperPlaying, doNotDisturb }, null, 2) + "\n");
    }

    // Upstream's "wallpaper playing" switch pauses its own video wallpaper.
    // Ryogami draws the wallpaper here: the switch holds or releases Ryogami's
    // manual pause (its `wall.pause` request) on every output.
    function syncWallpaperPlaying(playing: bool): void {
        root.pendingWallRequest = JSON.stringify({ id: 1, method: "wall.pause", params: { paused: !playing } });
        wallSocket.connected = false;
        wallSocket.connected = true;
    }

    onWallpaperPlayingChanged: {
        save();
        if (wallpaperControlActive)
            syncWallpaperPlaying(wallpaperPlaying);
    }
    onDoNotDisturbChanged: save()

    function setWallpaperControlActive(active: bool): void {
        if (wallpaperControlActive === active)
            return;
        wallpaperControlActive = active;
        if (!wallpaperPlaying)
            syncWallpaperPlaying(active ? wallpaperPlaying : true);
    }

    Socket {
        id: wallSocket

        path: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/ryogami.sock`
        onConnectedChanged: {
            if (connected && root.pendingWallRequest) {
                write(root.pendingWallRequest + "\n");
                flush();
                root.pendingWallRequest = "";
            }
        }
        parser: SplitParser {
            onRead: wallSocket.connected = false
        }
    }

    FileView {
        id: file
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/ryoku/caelestia-state.json`
        blockLoading: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            root.loading = true;
            root.raw = root.parse(text());
            root.wallpaperPlaying = root.raw.wallpaperPlaying ?? true;
            root.doNotDisturb = root.raw.doNotDisturb ?? false;
            root.loading = false;
        }
    }
}
