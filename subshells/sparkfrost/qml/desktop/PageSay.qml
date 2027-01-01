import QtQuick
import "../common"
import "../services"

// What the notes have to say, for a moment, over the foot of a page.
Rectangle {
    readonly property bool said: Notes.told !== ""

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: Math.min(parent.width, line.implicitWidth + 32)
    height: line.height + 22
    z: 5
    visible: opacity > 0
    opacity: said ? 1 : 0
    color: Theme.deepest
    border.width: 1
    border.color: Theme.hairlineStrong
    Behavior on opacity {
        NumberAnimation {
            duration: Theme.t200
        }
    }
    Txt {
        id: line
        // Kept while it fades.
        property string last: ""
        anchors.centerIn: parent
        width: parent.parent.width - 32
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: line.last === "" ? "" : I18n.t(line.last)
        Connections {
            target: Notes
            function onToldChanged() {
                if (Notes.told !== "")
                    line.last = Notes.told;
            }
        }
        Component.onCompleted: line.last = Notes.told
    }
}
