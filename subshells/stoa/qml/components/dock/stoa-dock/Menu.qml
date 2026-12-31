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
    readonly property var rows: [{ key: "open", label: count > 0 ? I18n.tr("New window") : I18n.tr("Open") }, { key: "pin", label: pinned ? I18n.tr("Unpin") : I18n.tr("Keep on the dock") }].concat(count > 0 ? [{ key: "close", label: count > 1 ? I18n.tr("Close all") : I18n.tr("Close") }] : [])
    function act(key) { if (key === "open") Ryoku.Dock.launch(root.appId); else if (key === "pin") Ryoku.Dock.togglePin(root.appId); else Ryoku.Dock.closeAll(root.appId); root.done() }
    width: Look.px(216); height: body.height + Look.px(20)
    property real k: appId ? 1 : 0
    visible: k > 0.01
    Behavior on k { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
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
    Item {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * root.k; clip: true
        Slip {
            marks: false; width: root.width; height: root.height; anchors.bottom: parent.bottom
            Column {
                id: body
                x: Look.px(10); y: Look.px(10); width: parent.width - x * 2
                Say { width: parent.width; height: Look.px(32); voice: "gothic"; size: 25; text: root.name }
                Repeater {
                    model: root.rows
                    Rectangle {
                        id: line
                        required property var modelData
                        required property int index
                        readonly property bool on: root.at === index
                        width: body.width; height: Look.px(32); color: on ? modelData.key === "close" ? Look.red : Look.paper : "transparent"
                        Accessible.role: Accessible.MenuItem; Accessible.name: modelData.label
                        Say { x: Look.px(8); width: parent.width - 2 * x; anchors.verticalCenter: parent.verticalCenter; weight: 600; text: line.modelData.label; color: line.on ? line.modelData.key === "close" ? "#FFFFFF" : Look.ground : Look.paper }
                        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: root.at = line.index; onClicked: root.act(line.modelData.key) }
                    }
                }
            }
        }
    }
}
