import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// Right click: what can be done with this app.
Item {
    id: root
    property string appId: ""
    property string name: ""
    property int at: 0
    signal done()
    readonly property int count: appId ? Ryoku.Dock.countFor(appId) : 0
    readonly property bool pinned: appId !== "" && Ryoku.Dock.pinnedOrStarter().includes(appId)
    readonly property var rows: [
        { key: "open", icon: "play_arrow", label: count > 0 ? I18n.tr("New window") : I18n.tr("Open") },
        { key: "pin", icon: "keep", label: pinned ? I18n.tr("Unpin") : I18n.tr("Keep on the dock") }
    ].concat(count > 0 ? [{ key: "close", icon: "close", label: count > 1 ? I18n.tr("Close all") : I18n.tr("Close") }] : [])

    function act(key) {
        if (key === "open") Ryoku.Dock.launch(root.appId);
        else if (key === "pin") Ryoku.Dock.togglePin(root.appId);
        else Ryoku.Dock.closeAll(root.appId);
        root.done();
    }

    width: Look.px(250); height: body.height + Look.px(30)
    visible: opacity > 0.01
    opacity: appId ? 1 : 0
    scale: appId ? 1 : 0.85
    transformOrigin: Item.Bottom
    Behavior on opacity { NumberAnimation { duration: Look.snap } }
    Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
    onAppIdChanged: if (appId) { root.at = 0; keys.forceActiveFocus() }

    Item {
        id: keys
        Keys.onEscapePressed: root.done()
        Keys.onUpPressed: root.at = (root.at + root.rows.length - 1) % root.rows.length
        Keys.onDownPressed: root.at = (root.at + 1) % root.rows.length
        Keys.onTabPressed: root.at = (root.at + 1) % root.rows.length
        Keys.onReturnPressed: root.act(root.rows[root.at].key)
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    Housing { anchors.fill: parent; radius: Look.px(24); rim: Look.px(5) }
    Column {
        id: body
        x: Look.px(15); y: Look.px(15); width: parent.width - x * 2
        spacing: Look.px(5)
        Say { width: parent.width; leftPadding: Look.px(8); height: Look.px(26); voice: "title"; size: 15; text: root.name }
        Repeater {
            model: root.rows
            Item {
                id: line
                required property var modelData
                required property int index
                readonly property bool on: root.at === index
                readonly property bool danger: modelData.key === "close"
                width: body.width; height: Look.px(42)
                Accessible.role: Accessible.MenuItem; Accessible.name: modelData.label
                Rectangle { anchors.fill: parent; radius: height / 2; color: line.on ? Look.voltA : Look.void_ }
                Rectangle {
                    x: Look.px(7); anchors.verticalCenter: parent.verticalCenter
                    width: Look.px(28); height: width; radius: width / 2
                    color: line.danger ? Look.danger : line.on ? Look.onVolt : Look.shell
                    Icon { anchors.centerIn: parent; name: line.modelData.icon; size: 17; color: line.danger ? "#ffffff" : line.on ? Look.voltA : Look.paper }
                }
                Say { x: Look.px(46); width: parent.width - x - Look.px(12); anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 15; text: line.modelData.label; color: line.on ? Look.onVolt : Look.paper }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: root.at = line.index; onClicked: root.act(line.modelData.key) }
            }
        }
    }
}
