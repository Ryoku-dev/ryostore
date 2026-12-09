import QtQuick
import QtQuick.Effects
import "../parts"
import "../lib/format.js" as Format

// The quick menu: brightness of each monitor, the desktop's switches, and the
// ways into the launcher and the settings.
PanelBody {
    id: root

    objectName: "panel-menu"
    title: root.look.tr("Menu")
    topics: ["uptime", "brightness"]
    width: 392
    spacing: 10
    readonly property var up: Format.uptime(root.backend.uptime)
    meta: [root.backend.user, root.backend.uptime > 0 ? root.look.tr(root.up.text, root.up.args) : ""]
        .filter(t => t).join(" · ")

    // 0 just opened, 1 everything in place
    property real arrive: root.look.lively ? 0 : 1
    NumberAnimation on arrive {
        running: root.look.lively
        from: 0
        to: 1
        duration: root.look.enterMs * 2
    }
    // Shizuka's menu comes out of a blur
    layer.enabled: root.look.ink && root.arrive < 1
    layer.effect: MultiEffect {
        blurEnabled: true
        blurMax: 24
        blur: Math.max(0, 1 - root.arrive * 1.7)
    }

    // closes the menu, then does what takes the screen
    function leaveFor(action) {
        const backend = root.backend;
        root.desk.controller.close();
        action(backend);
    }

    Meta {
        look: root.look
        label: root.look.tr("Brightness")
    }
    T {
        visible: root.backend.lights.length === 0
        width: parent.width
        height: 30
        verticalAlignment: Text.AlignVCenter
        look: root.look
        text: root.backend.lightsProbed ? root.look.tr("No monitor accepts brightness control")
            : root.look.tr("Reading the monitors…")
        color: root.look.muted
    }
    Repeater {
        // by count, so a new level moves the slider instead of rebuilding it
        model: root.backend.lights.length
        delegate: Fader {
            id: light
            required property int index
            readonly property var entry: root.backend.lights[light.index] || null
            readonly property real level: light.entry ? light.entry.value : -1
            width: root.width
            look: root.look
            sliderName: light.entry ? "light-" + light.entry.key : ""
            label: !light.entry ? "" : light.entry.key === "panel" ? root.look.tr("Built-in screen")
                : [light.entry.name, light.entry.connector].filter(t => t).join(" · ")
            readout: light.level >= 0 ? Math.round(light.level * 100) + "%"
                : light.entry && light.entry.failed ? root.look.tr("No answer") : "…"
            value: Math.max(0, light.level)
            usable: light.level >= 0
            onMoved: v => root.backend.setBrightness(light.entry.key, v)
        }
    }

    Divider { look: root.look; width: parent.width }

    Grid {
        columns: 3
        spacing: 10
        Repeater {
            model: 6
            delegate: QuickTile {
                id: tile
                required property int index
                readonly property var entry: [
                    { key: "night", icon: "moon", label: root.look.tr("Night light"), on: root.backend.nightOn,
                        state: root.backend.nightOn ? root.look.tr("Light on") : root.look.tr("Light off") },
                    { key: "dnd", icon: "bellOff", label: root.look.tr("Do not disturb"), on: root.backend.dnd },
                    { key: "awake", icon: "cup", label: root.look.tr("Keep awake"), on: root.backend.keepAwake },
                    { key: "game", icon: "gamepad", label: root.look.tr("Game mode"), on: root.backend.gameMode },
                    { key: "capture", icon: "capture", label: root.look.tr("Capture"), on: false,
                        state: root.look.tr("Screen area") },
                    { key: "apps", icon: "grid", label: root.look.tr("Applications"), on: false,
                        state: root.look.tr("Launcher") }
                ][tile.index]
                objectName: "tile-" + tile.entry.key
                width: (root.width - 20) / 3
                look: root.look
                icon: tile.entry.icon
                label: tile.entry.label
                state: tile.entry.state !== undefined ? tile.entry.state
                    : tile.entry.on ? root.look.tr("On") : root.look.tr("Off")
                on: tile.entry.on === true
                arrived: Math.max(0, Math.min(1, root.arrive * 2 - tile.index * 0.17))
                onClicked: {
                    const key = tile.entry.key;
                    if (key === "night")
                        root.backend.toggleNight();
                    else if (key === "dnd")
                        root.backend.setDnd(!root.backend.dnd);
                    else if (key === "awake")
                        root.backend.setKeepAwake(!root.backend.keepAwake);
                    else if (key === "game")
                        root.backend.setGameMode(!root.backend.gameMode);
                    else if (key === "capture")
                        root.leaveFor(b => b.captureArea());
                    else
                        root.leaveFor(b => b.openLauncher());
                }
            }
        }
    }

    // warmer to the right
    Fader {
        width: parent.width
        look: root.look
        sliderName: "nightWarmth"
        label: root.look.tr("Night light warmth")
        readout: root.backend.nightKelvin + " K"
        value: (6500 - root.backend.nightKelvin) / 4000
        onMoved: v => root.backend.setNightKelvin(6500 - Math.round(v * 40) * 100)
    }

    Divider { look: root.look; width: parent.width }

    Row {
        width: parent.width
        spacing: 12
        Button {
            objectName: "menuYuSettings"
            visible: root.backend.hasSettings
            width: (root.width - 12) / 2
            look: root.look
            label: "Yu Settings"
            onClicked: root.leaveFor(b => b.openSettings())
        }
        Button {
            objectName: "menuHub"
            width: root.backend.hasSettings ? (root.width - 12) / 2 : root.width
            look: root.look
            label: root.look.tr("Ryoku settings")
            onClicked: root.leaveFor(b => b.openHub())
        }
    }
    Meta {
        // opened by Super+Escape there is no button to roll over
        visible: root.desk.detached !== true
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        look: root.look
        label: root.look.tr("Wheel on the button: brightness")
    }
}
