import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// One on/off row for the inspector, in its own section.
Column {
    id: root
    property string widget: ""
    property var config: null
    property string key: ""
    property string label: ""
    property bool fallback: true
    width: parent ? parent.width : 0
    readonly property var stored: {
        const raw = config ? config.get(widget + "Opts", config.writeMonitor) : undefined;
        if (raw && typeof raw === "object") return raw;
        try { return JSON.parse(String(raw)) || {} } catch (e) { return {} }
    }
    readonly property bool on: stored[key] === undefined ? fallback : stored[key] === true

    function flip() {
        if (!config) return;
        const o = Object.assign({}, stored);
        o[key] = !on;
        config.set(widget + "Opts", JSON.stringify(o));
    }

    Rectangle {
        width: parent.width; height: Tokens.ctlH; radius: Tokens.radius
        color: hover.containsMouse || activeFocus ? Qt.rgba(Ryoku.Theme.onSurface.r, Ryoku.Theme.onSurface.g, Ryoku.Theme.onSurface.b, 0.12) : "transparent"
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: root.label
        Accessible.checked: root.on
        Accessible.onToggleAction: root.flip()
        Keys.onSpacePressed: root.flip()
        Keys.onReturnPressed: root.flip()
        Text { x: Tokens.s2; anchors.verticalCenter: parent.verticalCenter; text: root.label; color: Ryoku.Theme.onSurface; font.pixelSize: Tokens.fSmall }
        Text { anchors { right: parent.right; rightMargin: Tokens.s2; verticalCenter: parent.verticalCenter } text: root.on ? I18n.tr("On") : I18n.tr("Off"); color: Ryoku.Theme.onSurface; opacity: root.on ? 1 : 0.55; font.pixelSize: Tokens.fSmall }
        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; onClicked: root.flip() }
    }
}
