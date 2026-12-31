import QtQuick
import Ryoku.Ui.Singletons
import "../../../kit"

// Workspaces as figures; the one you are on is circled by hand, and the circle is drawn anew each time.
Row {
    id: root
    property string output: ""
    readonly property var spaces: Stagehand.spacesOn(output)
    spacing: 0
    Roll { onRolled: by => Wm.cycleWorkspace(by) }
    Repeater {
        model: root.spaces
        Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool here: modelData.active === true
            width: Math.max(Look.px(32), n.implicitWidth + Look.px(16)); height: root.height
            Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Workspace %1").arg(modelData.index ?? modelData.name)
            Say {
                id: n
                anchors.centerIn: parent; voice: "gothic"; size: 21; elide: Text.ElideNone
                text: cell.modelData.index ?? cell.modelData.name
                color: cell.modelData.urgent ? "#E0302F" : cell.here || press.containsMouse ? Look.paper : cell.modelData.occupied ? Look.ash : Look.dim
            }
            Rectangle { visible: cell.modelData.occupied && !cell.here; width: Look.px(3); height: width; radius: width / 2; color: Look.ash; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(4) } }
            Scrawl { anchors.centerIn: parent; width: Look.px(32); height: Look.px(27); on: cell.here; hot: cell.here && press.containsMouse; thick: Look.px(2.2); seed: 2 + cell.index * 7; span: 300 }
            Press { id: press; anchors.fill: parent; onActed: Wm.focusWorkspace(cell.modelData.id) }
        }
    }
}
