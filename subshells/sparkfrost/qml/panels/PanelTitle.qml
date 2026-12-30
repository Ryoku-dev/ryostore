import QtQuick
import "../common"

// A panel's title, any extra controls, and the close cross.
Item {
    id: root

    property string title: ""
    property real gap: 0
    default property alias extra: extraRow.data

    implicitHeight: 28
    implicitWidth: 300

    Txt {
        anchors.verticalCenter: parent.verticalCenter
        // A long one is set smaller rather than run into the controls.
        width: root.width - (extraRow.width > 0 ? extraRow.width + 14 : 8) - close.width
        text: root.title
        font.pixelSize: 22
        minimumPixelSize: 12
        fontSizeMode: Text.HorizontalFit
        elide: Text.ElideRight
        weight: Font.DemiBold
    }

    Row {
        id: extraRow
        anchors.right: close.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.gap
    }

    Item {
        id: close
        anchors.right: parent.right
        // The cross itself stands on the edge.
        anchors.rightMargin: -6
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        height: 30
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: I18n.t("close")
        Keys.onReturnPressed: ShellState.close()
        Keys.onSpacePressed: ShellState.close()

        Icon {
            anchors.centerIn: parent
            name: "x"
            size: 18
            color: closeMouse.containsMouse || close.activeFocus ? Theme.select : Theme.text2
            rotation: closeMouse.containsMouse ? 90 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
        }
        MouseArea {
            id: closeMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: ShellState.close()
        }
    }
}
