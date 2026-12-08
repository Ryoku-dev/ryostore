pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.PluginKit.Singletons

// The bar glyph: a quiet mono figure with the wallet left on the account, e.g.
// "¥1.67". It turns the themed accent verm tint when the balance drops below
// the warn level, and shows a dash until the first poll lands. Click opens the
// panel; nothing on the bar mutates anything.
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
    readonly property var primary: service ? service.primary : null
    readonly property bool ready: service ? (service.ok && primary !== null) : false
    readonly property real heat: (root.ready && root.service) ? root.service.heat : 0
    readonly property string label: {
        if (!service)
            return "\u2014";
        if (!service.ok)
            return service.refreshing ? "\u2014" : "\u26a0";
        if (primary === null)
            return "\u2014";
        return service.money(primary.total, primary.currency);
    }
    // Warm from the themed ink towards the fixed sun red as the wallet empties;
    // a placeholder or stale error stays dim.
    readonly property color tint: !root.ready
        ? Theme.dim
        : root.service.mix(Theme.bright, Theme.sun, root.heat)

    implicitWidth: row.implicitWidth
    implicitHeight: Math.max(row.implicitHeight, 18 * root.s)

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6 * root.s

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.service || root.service.showMark !== false
            text: "\u25c8"
            color: (root.active || root.open) ? Theme.accent
                : (root.ready ? root.service.mix(Theme.dim, Theme.sun, root.heat) : Theme.dim)
            font.family: Theme.mono
            font.pixelSize: 11 * root.s
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.tint
            font.family: Theme.mono
            font.pixelSize: 13 * root.s
            elide: Text.ElideRight
            width: root.widthBudget > 0 ? Math.min(implicitWidth, root.widthBudget) : implicitWidth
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
