import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../port/core"
import "../port/i18n"
import "../port/services"
import "../port/state"
import "../components/misc"
import "../services"
import "../modules/nexus"

// Upstream's shortcut daemon. Its global shortcuts are CustomShortcuts, which
// Ryoku reaches through the surface bus (`openSurface '' 'caelestia#<name>'`,
// bound in Ryoku Settings > Keyboard shortcuts on every compositor). Its IPC
// targets stay as upstream has them: `drawers`, `nexus`, `toaster` and
// `idleInhibitor` (keep awake is Ryoku's Flags.keepAwake). Upstream's
// launcherInterrupt shortcut only cancels its Super-release launcher bind,
// which Ryoku's launcher route owns. The keyboard layout toast reads Ryoku's
// wm layout.
Scope {
    id: root

    readonly property bool hasFullscreen: (Hypr.focusedWorkspace?.toplevels?.values ?? []).some(t => t.lastIpcObject?.fullscreen > 1)
        || (Hypr.focusedWorkspace?.lastIpcObject?.fullscreen ?? false)

    function toggleDrawer(drawer: string): void {
        const screenState = ShellState.forActive();
        if (!screenState)
            return;
        if (root.hasFullscreen && ["launcher", "session", "dashboard"].includes(drawer))
            return;
        screenState[drawer] = !screenState[drawer];
    }

    CustomShortcut {
        name: "nexus"
        description: "Open nexus"
        onPressed: WindowFactory.create()
    }

    CustomShortcut {
        name: "showall"
        description: "Toggle launcher, dashboard and osd"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const v = ShellState.forActive();
            if (v)
                v.launcher = v.dashboard = v.osd = v.utilities = !(v.launcher || v.dashboard || v.osd || v.utilities);
        }
    }

    CustomShortcut {
        name: "dashboard"
        description: "Toggle dashboard"
        onPressed: root.toggleDrawer("dashboard")
    }

    CustomShortcut {
        name: "session"
        description: "Toggle session menu"
        onPressed: root.toggleDrawer("session")
    }

    CustomShortcut {
        name: "launcher"
        description: "Toggle launcher"
        onPressed: root.toggleDrawer("launcher")
    }

    CustomShortcut {
        name: "sidebar"
        description: "Toggle sidebar"
        onPressed: {
            if (GlobalConfig.sidebar.enabled)
                root.toggleDrawer("sidebar");
        }
    }

    CustomShortcut {
        name: "utilities"
        description: "Toggle utilities"
        onPressed: root.toggleDrawer("utilities")
    }

    // Upstream's lock shortcut, through Ryoku's session lock.
    CustomShortcut {
        name: "lock"
        description: "Lock the current session"
        onPressed: SessionManager.lock()
    }

    // Upstream's area picker (modules/areapicker): Ryoshot is Ryoku's region and
    // screen capture, with its own freeze and copy-only choices, so the picker's
    // shortcuts and its `picker` IPC open it (`ryoku-shell screenshot`).
    function openScreenshot(): void {
        Quickshell.execDetached(["ryoku-shell", "screenshot"]);
    }

    CustomShortcut {
        name: "screenshot"
        description: "Open screenshot tool"
        onPressed: root.openScreenshot()
    }

    CustomShortcut {
        name: "screenshotFreeze"
        description: "Open screenshot tool (freeze mode)"
        onPressed: root.openScreenshot()
    }

    CustomShortcut {
        name: "screenshotClip"
        description: "Open screenshot tool (clipboard)"
        onPressed: root.openScreenshot()
    }

    CustomShortcut {
        name: "screenshotFreezeClip"
        description: "Open screenshot tool (freeze mode, clipboard)"
        onPressed: root.openScreenshot()
    }

    IpcHandler {
        function open(): void {
            root.openScreenshot();
        }

        function openFreeze(): void {
            root.openScreenshot();
        }

        function openClip(): void {
            root.openScreenshot();
        }

        function openFreezeClip(): void {
            root.openScreenshot();
        }

        target: "picker"
    }

    IpcHandler {
        function toggle(drawer: string): void {
            if (list().split("\n").includes(drawer))
                root.toggleDrawer(drawer);
            else
                console.warn(`caelestia: drawer "${drawer}" does not exist`);
        }

        function list(): string {
            const screenState = ShellState.forActive();
            return screenState ? Object.keys(screenState).filter(k => typeof screenState[k] === "boolean").join("\n") : "";
        }

        function isOpen(drawer: string): string {
            const screenState = ShellState.forActive();
            if (!screenState || typeof screenState[drawer] !== "boolean")
                return "unknown";
            return screenState[drawer] ? "1" : "0";
        }

        target: "drawers"
    }

    IpcHandler {
        function open(): void {
            WindowFactory.create();
        }

        target: "nexus"
    }

    IpcHandler {
        function info(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Info);
        }

        function success(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Success);
        }

        function warn(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Warning);
        }

        function error(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Error);
        }

        target: "toaster"
    }

    IpcHandler {
        function isEnabled(): bool {
            return RuntimeState.inhibitIdle;
        }

        function toggle(): void {
            RuntimeState.inhibitIdle = !RuntimeState.inhibitIdle;
        }

        function enable(): void {
            RuntimeState.inhibitIdle = true;
        }

        function disable(): void {
            RuntimeState.inhibitIdle = false;
        }

        target: "idleInhibitor"
    }

    // Upstream's plugin toasts a keyboard layout change (utilities.toasts.kbLayoutChanged).
    Connections {
        property string last: Hypr.kbLayoutFull

        function onKbLayoutFullChanged(): void {
            const next = Hypr.kbLayoutFull;
            if (next !== last && last && GlobalConfig.utilities.toasts.kbLayoutChanged)
                Toaster.toast(Tr.tr("Keyboard layout changed"), Tr.tr("Layout changed to: %1").arg(next), "keyboard");
            last = next;
        }

        target: Hypr
    }
}
