import QtQuick
import "../common"

// The tag files on this computer, unfolded under "Load": one click wears one.
// Any other is loaded by its path.
Item {
    id: root

    // Its section shows and hides its parts itself, so not `visible`.
    property bool open: false

    width: parent ? parent.width : 700
    height: root.open ? list.implicitHeight : 0

    Column {
        id: list
        // Kept under the pointer when pressed (SettingsPage.qml, rowAt).
        readonly property string key: ""
        visible: root.open
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        spacing: Theme.s2
        bottomPadding: Theme.s4

        Txt {
            visible: TagFiles.found.length === 0
            width: parent.width
            wrapMode: Text.WordWrap
            text: I18n.t("tagFileNone")
            font.pixelSize: Theme.fsSmall
            color: Theme.text3
        }
        Flow {
            width: parent.width
            spacing: Theme.s2
            Repeater {
                model: TagFiles.found
                Btn {
                    ends: false
                    required property var modelData
                    text: modelData.name
                    onClicked: TagFiles.take(modelData.path)
                }
            }
        }
        Row {
            spacing: Theme.s2
            Field {
                id: path
                width: 320
                placeholderText: "~/sparkfrost-tags-….json"
                onAccepted: go.clicked()
            }
            Btn {
                ends: false
                id: go
                text: I18n.t("tagFileLoad")
                enabledState: path.text.trim() !== ""
                onClicked: TagFiles.take(path.text)
            }
        }
    }
}
