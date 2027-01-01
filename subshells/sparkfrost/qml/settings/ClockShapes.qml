import QtQuick
import "../common"
import "../desktop"

// The desktop clock's three shapes, each as it is, in the colours it has now.
Row {
    id: root
    spacing: 8

    Repeater {
        model: ["day", "dial", "plate"]
        delegate: Item {
            id: card
            required property string modelData
            readonly property bool chosen: Settings.o.wgClockShape === card.modelData
            width: 132
            height: 112
            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton
            Accessible.checked: card.chosen
            Accessible.name: I18n.t("wgShape_" + card.modelData)
            Keys.onReturnPressed: card.take()
            Keys.onSpacePressed: card.take()
            function take() {
                Settings.o.wgClockShape = card.modelData;
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.deepest, 0.55)
                border.width: card.chosen || card.activeFocus ? 2 : 1
                border.color: card.chosen ? Theme.accent : mouse.containsMouse || card.activeFocus ? Theme.hoverEdge : Theme.hairline
            }
            ClockFace {
                id: face
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -10
                width: implicitWidth
                height: implicitHeight
                scale: Math.min(120 / implicitWidth, 78 / implicitHeight)
                fine: face.scale * Theme.zoom
                shape: card.modelData
                picture: true
                want: false
                enabled: false
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 88
                text: I18n.t("wgShape_" + card.modelData)
                font.pixelSize: 12
                weight: card.chosen ? Font.Medium : Font.Normal
                color: card.chosen ? Theme.select : Theme.text2
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.take()
            }
        }
    }
}
