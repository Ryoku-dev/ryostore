pragma ComponentBehavior: Bound

import QtQuick
import Ryoku.PluginKit.Singletons

// The panel: the same three locks as labelled rows, plus where the state comes
// from. Read-only; it changes nothing on click.
Item {
    id: root

    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 320
    property bool active: false

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var cfg: pluginApi ? pluginApi.pluginSettings : null
    readonly property int poll: cfg ? Number(cfg.poll ?? 1000) : 1000

    implicitWidth: root.widthBudget
    implicitHeight: col.implicitHeight + 24 * root.s

    Column {
        id: col
        x: 12 * root.s
        y: 12 * root.s
        width: root.width - 24 * root.s
        spacing: 8 * root.s

        Text {
            text: "Keyboard locks"
            color: Theme.bright
            font.family: Theme.display
            font.pixelSize: 16 * root.s
        }

        Repeater {
            model: [
                { label: "Caps Lock", value: root.service ? root.service.caps : false },
                { label: "Num Lock", value: root.service ? root.service.num : false },
                { label: "Scroll Lock", value: root.service ? root.service.scroll : false }
            ]

            delegate: Row {
                required property var modelData
                width: col.width
                spacing: 8 * root.s

                Text {
                    width: parent.width - state.implicitWidth - parent.spacing
                    text: modelData.label
                    color: Theme.bright
                    font.family: Theme.font
                    font.pixelSize: 12 * root.s
                    elide: Text.ElideRight
                }

                Text {
                    id: state
                    text: modelData.value ? "On" : "Off"
                    color: modelData.value ? Theme.accent : Theme.dim
                    font.family: Theme.mono
                    font.pixelSize: 11 * root.s
                }
            }
        }

        Text {
            width: col.width
            text: "Read from /sys/class/leds every " + root.poll + " ms."
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10 * root.s
            wrapMode: Text.WordWrap
        }
    }
}
