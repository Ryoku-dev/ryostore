import QtQuick
import "../common"
import "../services"

// A notification in the control center, as a row of the game's lists: the
// app in gold, the summary, the body. The selection follows the pointer
// (khaki frame, pale-yellow summary, the marker outside). New ones carry the
// red diamond. Dismissing slides the row away to the right first.
ListRow {
    id: root

    property var notification: null
    property bool fresh: false

    implicitHeight: col.implicitHeight + 20
    hoverSelects: true
    pressable: false

    function dismiss() {
        if (Theme.k <= 0) {
            Notifs.dismiss(root.notification);
            return;
        }
        away.restart();
    }

    SequentialAnimation {
        id: away

        ParallelAnimation {
            NumberAnimation {
                property: "x"
                target: root
                from: 0
                to: root.width * 0.6
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                property: "opacity"
                target: root
                from: 1
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.InCubic
            }
        }
        ScriptAction {
            script: Notifs.dismiss(root.notification)
        }
    }

    Column {
        id: col
        y: 10
        width: parent.width - 30
        spacing: 2

        Txt {
            width: parent.width
            text: root.notification?.appName || I18n.t("notification")
            font.pixelSize: 11
            weight: Font.Medium
            color: Theme.gold
        }
        Txt {
            width: parent.width
            text: Notifs.summaryOf(root.notification)
            font.pixelSize: 14
            weight: Font.DemiBold
            color: root.lit ? Theme.select : Theme.text1

            Behavior on color {
                ColorAnimation {
                    duration: Theme.t200
                }
            }
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: Notifs.bodyOf(root.notification)
            font.pixelSize: 12
            color: Theme.text2
            wrapMode: Text.Wrap
            maximumLineCount: 2
        }
    }

    Badge {
        anchors.right: parent.right
        anchors.rightMargin: -4
        y: 0
        size: 13
        visible: root.fresh
        opacity: root.hovered ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }

    Item {
        id: closeBox
        anchors.right: parent.right
        anchors.rightMargin: -6
        y: -2
        width: 26
        height: 26
        opacity: root.hovered || closeBox.activeFocus ? 1 : 0
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: I18n.t("dismiss")
        Keys.onReturnPressed: root.dismiss()
        Keys.onSpacePressed: root.dismiss()

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }

        Icon {
            anchors.centerIn: parent
            name: "x"
            size: 14
            color: xMouse.containsMouse ? Theme.select : Theme.text2
            rotation: xMouse.containsMouse ? 90 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
        }
        MouseArea {
            id: xMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismiss()
        }
    }
}
