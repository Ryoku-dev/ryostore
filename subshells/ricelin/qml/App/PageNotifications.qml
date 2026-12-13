import QtQuick
import "../Singletons"

AppPage {
    id: page
    pageId: "notifications"

    function flashOn(k) {
        const keys = { volume: "flashVolume", brightness: "flashBrightness", workspace: "flashWorkspace", battery: "flashBattery", record: "flashRecord" };
        return Flags[keys[k]];
    }

    function setFlash(k, on) {
        const keys = { volume: "flashVolume", brightness: "flashBrightness", workspace: "flashWorkspace", battery: "flashBattery", record: "flashRecord" };
        Flags[keys[k]] = on;
    }

    function reset() {
        Flags.flashVolume = true;
        Flags.flashBrightness = true;
        Flags.flashWorkspace = true;
        Flags.flashBattery = true;
        Flags.flashRecord = true;
        Flags.osdTime = 1.0;
        Flags.notifSecs = 4;
    }

    component FlashRow: AppRow {
        id: fr
        property string kind: ""
        clickable: true
        onClicked: page.setFlash(fr.kind, !page.flashOn(fr.kind))
        AppToggle {
            checked: page.flashOn(fr.kind)
            onToggled: (on) => page.setFlash(fr.kind, on)
        }
    }


    AppGroup {
        title: "Pill flashes"
        hint: "Short pop-ups when something changes"

        FlashRow {
            label: "Volume"
            sub: "When you change the volume or mute"
            key: "notif.volume"
            kind: "volume"
        }
        FlashRow {
            label: "Brightness"
            sub: "When the screen gets brighter or darker"
            key: "notif.brightness"
            kind: "brightness"
        }
        FlashRow {
            label: "Workspace"
            sub: "The dots when you switch workspaces"
            key: "notif.workspace"
            kind: "workspace"
        }
        FlashRow {
            label: "Charging"
            sub: "When you plug in the charger"
            key: "notif.battery"
            kind: "battery"
        }
        FlashRow {
            label: "Screen recording"
            sub: "When a recording starts or stops"
            key: "notif.record"
            kind: "record"
        }
        AppRow {
            label: "How long they stay"
            sub: "Scales every flash, the song card included"
            key: "notif.osdtime"
            AppSeg {
                options: [0.5, 0.75, 1, 1.5, 2].map(v => ({ label: v + "×", value: v }))
                value: Flags.osdTime
                onPicked: (v) => Flags.osdTime = v
            }
        }
        AppRow {
            label: "Do not disturb"
            sub: "Also hides media, workspace, charging and recording. Volume and brightness still show."
            key: "notif.dnd"
            clickable: true
            onClicked: Flags.dnd = !Flags.dnd
            AppToggle {
                checked: Flags.dnd
                onToggled: (on) => Flags.dnd = on
            }
        }
    }

    AppGroup {
        title: "App notifications"
        hint: "Messages apps send, like chats and downloads"

        AppRow {
            label: "Show for"
            sub: "How long a new notification stays in the pill"
            key: "notif.secs"
            AppSeg {
                options: [3, 4, 6, 8, 12].concat([3, 4, 6, 8, 12].indexOf(Flags.notifSecs) < 0 ? [Flags.notifSecs] : [])
                    .sort((a, b) => a - b).map(v => ({ label: v + " s", value: v }))
                value: Flags.notifSecs
                onPicked: (v) => Flags.notifSecs = v
            }
        }
    }

}
