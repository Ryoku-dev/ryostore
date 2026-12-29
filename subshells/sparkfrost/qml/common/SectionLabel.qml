import QtQuick

// A section's name, with an action at the right end of its line if it has
// one. It rises in with its panel, `order` steps late.
Item {
    id: root

    property string text: ""
    property string action: ""
    property int order: 0

    signal actionClicked

    implicitHeight: 24

    function play() {
        if (Theme.k <= 0)
            return;
        line.opacity = 0.002;
        line.y = 6;
        intro.restart();
    }

    Component.onCompleted: root.play()

    Connections {
        target: ShellState
        function onPanelEpochChanged() {
            root.play();
        }
    }

    Item {
        id: line
        width: root.width
        height: root.height

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - (act.visible ? act.width + 12 : 0)
            text: root.text
            font.pixelSize: 15
            weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Item {
            id: act
            visible: root.action !== ""
            anchors.right: parent.right
            width: word.implicitWidth
            height: parent.height
            activeFocusOnTab: visible
            Accessible.role: Accessible.Button
            Accessible.name: root.action
            Keys.onReturnPressed: root.actionClicked()
            Keys.onSpacePressed: root.actionClicked()

            Txt {
                id: word
                anchors.verticalCenter: parent.verticalCenter
                text: root.action
                color: actMouse.containsMouse || act.activeFocus ? Theme.select : Theme.gold
                weight: Font.Medium
                font.pixelSize: 13
            }
            MouseArea {
                id: actMouse
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.actionClicked()
            }
        }
    }

    SequentialAnimation {
        id: intro

        PauseAnimation {
            duration: Theme.entrance(root.order)
        }
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                target: line
                from: 0.002
                to: 1
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "y"
                target: line
                from: 6
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
        }
    }
}
