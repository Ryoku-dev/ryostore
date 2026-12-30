import QtQuick
import "../common"

// A panel's title with a quiet note beside the controls.
PanelTitle {
    id: root

    property string note: ""
    gap: 6

    Txt {
        visible: root.note !== ""
        anchors.verticalCenter: parent.verticalCenter
        text: root.note
        font.pixelSize: 12
        color: Theme.text3
    }
}
