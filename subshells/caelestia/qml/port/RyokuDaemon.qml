import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../components/misc"
import "../config"
import "../services"
import "core"
import "i18n"
import "state"

// What upstream's plugin and the daemons Ryoku replaces did besides their job: the toasts
// for the config file and the keyboard, and the IPC and shortcuts people may have bound.
Scope {
    id: root

    function screenshot(): void {
        Quickshell.execDetached(["ryoku-shell", "screenshot"]);
    }

    Connections {
        function onReloaded(): void {
            if (GlobalConfig.utilities.toasts.configLoaded)
                Toaster.toast(Tr.tr("Config loaded"), Tr.tr("Config loaded successfully!"), "rule_settings");
        }

        function onFailed(error: string): void {
            Toaster.toast(Tr.tr("Failed to parse config"), error, "settings_alert", Toast.Warning);
        }

        target: GlobalConfig
    }

    Connections {
        property string layout: Hypr.kbLayoutFull

        function onCapsLockChanged(): void {
            if (GlobalConfig.utilities.toasts.capsLockChanged)
                Toaster.toast(Hypr.capsLock ? Tr.tr("Caps lock enabled") : Tr.tr("Caps lock disabled"), Hypr.capsLock ? Tr.tr("Caps lock is currently enabled") : Tr.tr("Caps lock is currently disabled"), Hypr.capsLock ? "keyboard_capslock_badge" : "keyboard_capslock");
        }

        function onNumLockChanged(): void {
            if (GlobalConfig.utilities.toasts.numLockChanged)
                Toaster.toast(Hypr.numLock ? Tr.tr("Num lock enabled") : Tr.tr("Num lock disabled"), Hypr.numLock ? Tr.tr("Num lock is currently enabled") : Tr.tr("Num lock is currently disabled"), Hypr.numLock ? "looks_one" : "timer_1");
        }

        function onKbLayoutFullChanged(): void {
            if (layout && Hypr.kbLayoutFull && layout !== Hypr.kbLayoutFull && GlobalConfig.utilities.toasts.kbLayoutChanged)
                Toaster.toast(Tr.tr("Keyboard layout changed"), Tr.tr("Layout changed to: %1").arg(Hypr.kbLayoutFull), "keyboard");
            layout = Hypr.kbLayoutFull;
        }

        target: Hypr
    }

    CustomShortcut {
        name: "lock"
        description: "Lock the current session"
        onPressed: Ryoku.SessionActions.run("lock")
    }

    // Ryoshot has its own freeze and copy choices, so every variant opens it.
    Variants {
        model: ["screenshot", "screenshotFreeze", "screenshotClip", "screenshotFreezeClip"]

        Scope {
            id: shortcut

            required property string modelData

            CustomShortcut {
                name: shortcut.modelData
                description: "Open screenshot tool"
                onPressed: root.screenshot()
            }
        }
    }

    IpcHandler {
        function open(): void {
            root.screenshot();
        }

        function openFreeze(): void {
            root.screenshot();
        }

        function openClip(): void {
            root.screenshot();
        }

        function openFreezeClip(): void {
            root.screenshot();
        }

        target: "picker"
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
}
