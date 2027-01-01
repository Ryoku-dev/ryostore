pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "common"
import "services"
import "bar"
import "panels"
import "notifications"
import "settings"
import "desktop"
import "guide" as Guide

// SparkFrost as a Ryoku bar style. Ryoku's Frame loads this scene once per
// monitor and sets modelData to that monitor. Each scene draws the bar and
// the panels of its own screen; the primary screen's scene also hosts the
// notification popups and the settings window. Ryoku keeps owning
// everything else outside the bar; the dock is a part of its own (dock/Main.qml).
PanelWindow {
    id: win

    property var modelData: null
    readonly property bool primary: win.modelData !== null && Quickshell.screens.length > 0 && win.modelData.name === Quickshell.screens[0].name

    screen: win.modelData
    // Game mode can take the bar away (Settings → Game mode).
    visible: !(ShellState.quiet && Settings.o.gameHideBar)
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Math.round(Theme.barHeight * Theme.zoom)
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: win.implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-bar"
    WlrLayershell.layer: Compositor.barLayer(win.modelData?.name ?? "")
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Component.onCompleted: {
        ShellState.registerBar(win);
        Compositor.kind;
        Sys.cpu;
        Weather.ready;
        WallAccent.ready;
        GameMode.active;
        Hearing.on;
        BrowserLink.where;
        MiniPlayer.on;
        Health.ok;
        Load.heavy;
        Alarms.loaded;
        Alerts.active;
        ShareWatch.sharing;
        Backups.ready;
        Updates.able;
    }
    Component.onDestruction: ShellState.unregisterBar(win)

    Scaled {
        BarContent {
            anchors.fill: parent
            screen: win.modelData
        }
    }

    LazyLoader {
        active: win.modelData !== null

        PanelHost {
            targetScreen: win.modelData
        }
    }

    LazyLoader {
        active: win.primary

        Popups {}
    }

    // The volume plate, once.
    LazyLoader {
        active: win.primary

        Osd {}
    }

    // The moving wallpaper, once for every screen (it makes its own windows).
    LazyLoader {
        active: win.primary

        Wallpaper {}
    }

    // How the lock screen ends, on every screen.
    LazyLoader {
        active: win.primary

        Welcome {}
    }

    // The largest shader, built before it is asked for.
    LazyLoader {
        active: win.primary

        WarmUp {}
    }

    // A line of the song on the screen, once.
    LazyLoader {
        active: win.primary

        LyricsLine {}
    }

    // What stands on the desktop, once.
    LazyLoader {
        active: win.primary

        Widgets {}
    }

    // The player that comes over everything, once.
    LazyLoader {
        active: win.primary && Settings.o.mpOn

        PlayerOver {}
    }

    // The first-run guide, once.
    LazyLoader {
        active: win.primary

        Guide.Main {}
    }

    SettingsHost {
        primary: win.primary
    }

    // Keybinds, once for the whole desktop:
    //   qs -p ~/.config/quickshell/shell ipc call sparkfrost toggle cc
    // A new version put over this one is there before the old one has gone, and
    // two cannot answer to one name: the new one waits a little.
    property bool alone: false
    Timer {
        interval: 2000
        running: true
        onTriggered: win.alone = true
    }
    IpcHandler {
        target: "sparkfrost"
        enabled: win.primary && win.alone

        // What the sign-in screen is made with (greeter/pack.py).
        function look(): string {
            return Theme.look();
        }
        function toggle(panel: string): void {
            ShellState.toggle(panel, null, -1);
        }
        function settings(): void {
            if (ShellState.settingsOpen)
                ShellState.settingsOpen = false;
            else
                ShellState.openSettings("");
        }
        // Settings on a page, at a section: "identity" "secTags".
        function settingsAt(tab: string, section: string): void {
            ShellState.openSettings(tab, section);
        }
        // The version that runs, for tools/update.sh.
        function version(): string {
            return Updates.version;
        }
        // The first-run guide, again.
        function guide(): void {
            ShellState.guideOpen = !ShellState.guideOpen;
        }
        function close(): void {
            ShellState.guideOpen = false;
            ShellState.closeAll();
            ShellState.fronted(null);
        }
        function playPause(): void {
            Media.toggle();
        }
        // The player over everything: "toggle" (again puts it away), "play",
        // "next", "previous", "up", "down" (how loud), "player" (another one).
        function player(what: string): void {
            MiniPlayer.run(what, true);
        }
        // Streaming mode: "on", "off" or "toggle".
        function streaming(mode: string): void {
            Privacy.set(mode === "toggle" ? !Settings.o.streaming : mode === "on");
        }
        // The end of the lock screen, to look at.
        function welcome(): void {
            ShellState.welcomeShow++;
        }
        // Game mode: "on", "off" or "toggle".
        function game(mode: string): void {
            if (mode === "toggle")
                GameMode.toggle();
            else
                GameMode.set(mode === "on");
        }
        // The programs in the tray, as JSON: name, id, status (0 idle,
        // 1 active, 2 asks for attention), whether it has a menu, icon.
        function tray(): string {
            return JSON.stringify(Tray.items.map(i => ({
                        name: Tray.nameOf(i),
                        id: i.id,
                        status: i.status,
                        menu: i.hasMenu,
                        icon: Tray.iconOf(i).slice(0, 80)
                    })));
        }
        // Whether game mode is on now: "on" or "off".
        function gameState(): string {
            return GameMode.active ? "on" : "off";
        }
        // The sound panel on a page: "play", "mix" or "eq"; again closes it.
        function sound(tab: string): void {
            if (ShellState.openPanel === "media" && ShellState.soundTab === tab)
                ShellState.close();
            else
                ShellState.openSound(tab, ShellState.focusedScreen(), -1);
        }
    }
}
