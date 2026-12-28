pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style
import inir.modules.ansi.bar

// The status line turns into the windows for as long as the key is held, and tells the title of the one chosen.
Item {
    id: root
    required property var host
    property bool open: false
    property string output: ""
    readonly property bool low: !AnsiBars.on("top", root.output) && AnsiBars.on("bottom", root.output)
    readonly property int margin: AnsiBars.margin
    readonly property var regions: root.open ? [zone] : []
    Region { id: zone; item: strip }

    Item {
        id: strip
        visible: root.open
        x: root.margin
        y: root.low ? root.height - height - root.margin : root.margin
        width: root.width - root.margin * 2
        height: AnsiBars.thickness
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TBox { anchors.fill: parent; visible: AnsiBars.style !== "strip"; tight: true; paint: Tui.bg; tone: Tui.accent }
        Rectangle { anchors.fill: parent; visible: AnsiBars.style === "strip"; color: Tui.bg }
        Item {
            id: room
            x: Tui.cw * 2
            width: parent.width - Tui.cw * 4
            height: parent.height
            clip: true
            readonly property int titleCols: Math.min(Tui.cols(room.width * 0.4), title.said.length + 2)
            Item {
                id: tabs
                width: room.width - room.titleCols * Tui.cw
                height: parent.height
                clip: true
                Row {
                    id: run
                    readonly property Item here: each.count > 0 ? each.itemAt(root.host.at) : null
                    y: Math.round((parent.height - Tui.ch) / 2)
                    // The one chosen stays in sight, with the next one beside it.
                    x: run.width <= tabs.width || !run.here ? 0 : -Tui.snapW(Tui.clamp(run.here.x + run.here.width / 2 - tabs.width / 2, 0, run.width - tabs.width))
                    Behavior on x { NumberAnimation { duration: Tui.ms(120); easing.type: Easing.OutCubic } }
                    Repeater {
                        id: each
                        model: root.host.windows
                        THand {
                            id: tab
                            required property var modelData
                            required property int index
                            readonly property bool on: tab.index === root.host.at
                            width: (word.say.length + 2) * Tui.cw
                            height: Tui.ch
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            Accessible.role: Accessible.ListItem
                            Accessible.name: tab.modelData.title
                            onMoved: root.host.at = tab.index
                            onClicked: mouse => mouse.button === Qt.MiddleButton ? root.host.shut(tab.index) : root.host.take(tab.index)
                            Rectangle { anchors.fill: parent; color: tab.on ? Tui.accent : "transparent" }
                            TText { id: word; x: Tui.cw; elide: Text.ElideNone; say: (tab.index + 1) + ":" + AppSearch.appName(tab.modelData.appId); color: tab.on ? Tui.inkOnAccent : Tui.soft; font.bold: tab.on }
                        }
                    }
                }
            }
            TText {
                id: title
                readonly property string said: String(root.host.here?.title ?? "")
                anchors.right: parent.right
                y: Math.round((parent.height - Tui.ch) / 2)
                width: (room.titleCols - 2) * Tui.cw
                horizontalAlignment: Text.AlignRight
                say: title.said
                color: Tui.dim
            }
        }
    }
}
