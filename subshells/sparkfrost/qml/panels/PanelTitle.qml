import QtQuick
import "../common"

// A panel's title as the game sets a screen's: the four-diamond glyph,
// which turns into place when the panel opens, the title, any extra
// controls, and a bare close cross that turns a quarter under the pointer.
Item {
    id: root

    property string title: ""
    default property alias extra: extraRow.data

    implicitHeight: 28
    implicitWidth: 300

    function play() {
        if (Theme.k <= 0)
            return;
        mark.rotation = -90;
        mark.opacity = 0;
        intro.restart();
    }

    Component.onCompleted: root.play()

    Connections {
        target: ShellState
        function onPanelEpochChanged() {
            root.play();
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        // It turns a quarter by itself now and then.
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            rotation: 90 * AmbientClock.easeOut(Math.max(0, pulse.on ? AmbientClock.flashAt(pulse.t, 9, 1.4, 0.3) : 0))

            DiamondMark {
                id: mark
                size: 14
            }
            Pulse {
                id: pulse
                anchors.fill: parent
            }
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            // A long one is set smaller rather than run into the controls.
            width: root.width - x - (extraRow.width > 0 ? extraRow.width + 14 : 8) - close.width
            text: root.title
            font.pixelSize: 18
            minimumPixelSize: 11
            fontSizeMode: Text.HorizontalFit
            elide: Text.ElideRight
            weight: Font.DemiBold
        }
    }

    Row {
        id: extraRow
        anchors.right: close.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0
    }

    Item {
        id: close
        anchors.right: parent.right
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

    ParallelAnimation {
        id: intro

        NumberAnimation {
            property: "rotation"
            target: mark
            from: -90
            to: 0
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            property: "opacity"
            target: mark
            from: 0
            to: 1
            duration: Math.max(1, Theme.t300)
            easing.type: Easing.OutCubic
        }
    }
}
