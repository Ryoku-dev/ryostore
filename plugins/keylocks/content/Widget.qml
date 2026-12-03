pragma ComponentBehavior: Bound

import QtQuick
import Ryoku.PluginKit.Singletons

// The bar glyph: one small chip per active lock. With hideInactive off, an
// inactive lock stays visible but dimmed, so the widget reads as a panel.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "glyph"
    property real s: 1
    property real widthBudget: 0
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var cfg: pluginApi ? pluginApi.pluginSettings : null
    readonly property bool hideInactive: cfg ? (cfg.hideInactive ?? true) : true
    readonly property bool showScroll: cfg ? (cfg.showScroll ?? true) : true
    readonly property int poll: cfg ? Number(cfg.poll ?? 1000) : 1000

    readonly property var chips: {
        const out = [];
        if (!service)
            return out;
        if (service.caps || !hideInactive)
            out.push({ tag: "CAPS", on: service.caps });
        if (service.num || !hideInactive)
            out.push({ tag: "NUM", on: service.num });
        if (showScroll && (service.scroll || !hideInactive))
            out.push({ tag: "SCR", on: service.scroll });
        return out;
    }

    Component.onCompleted: console.log("[keylocks] widget mounted service=", !!service, "chips=", JSON.stringify(chips))

    visible: chips.length > 0
    implicitWidth: row.implicitWidth
    implicitHeight: Math.max(row.implicitHeight, 18 * root.s)

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5 * root.s

        Repeater {
            model: root.chips

            delegate: Rectangle {
                id: chip
                required property var modelData

                readonly property bool lit: modelData.on === true

                radius: 4 * root.s
                implicitWidth: label.implicitWidth + 9 * root.s
                implicitHeight: 16 * root.s
                color: "transparent"
                border.width: 1
                border.color: chip.lit ? Theme.accent : Qt.rgba(1, 1, 1, 0.18)

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: chip.modelData.tag
                    color: chip.lit ? Theme.accent : Theme.dim
                    font.family: Theme.mono
                    font.pixelSize: 9 * root.s
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (!root.pluginApi)
                return;
            if (root.open)
                root.requestClose();
            else if (root.pluginApi.togglePanel)
                root.pluginApi.togglePanel();
        }
    }
}
