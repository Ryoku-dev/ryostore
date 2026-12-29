import QtQuick
import "../common"

// A panel's header in the game's manner (see PanelTitle): the four-diamond
// glyph that turns into place, the title, an optional quiet note, any extra
// controls, and the close cross.
PanelTitle {
    id: root

    property string note: ""

    Txt {
        visible: root.note !== ""
        anchors.verticalCenter: parent.verticalCenter
        text: root.note
        mono: true
        color: Theme.text3
    }
}
