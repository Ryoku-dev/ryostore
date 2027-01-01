pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../desktop"

// The frames for GitHub's card, each small and as it is: none, the edition's
// own, every style, and those you made in the frame workshop.
Flow {
    id: root

    property string key: "ghFrame"

    width: 6 * 90 + 5 * 8
    spacing: 8

    Repeater {
        model: ["auto", "none"].concat(Frames.styles).concat(Frames.saved.map(f => f.id))
        delegate: Item {
            id: card
            required property string modelData
            readonly property bool chosen: Settings.o[root.key] === card.modelData || card.modelData === "auto" && !root.known(Settings.o[root.key])
            readonly property string label: I18n.t(card.modelData === "auto" || card.modelData === "none" ? "ghFrame_" + card.modelData : Frames.styles.includes(card.modelData) ? "frame_" + card.modelData : "ghFrame_own")
            width: 90
            height: 92
            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton
            Accessible.checked: card.chosen
            Accessible.name: card.label
            Keys.onReturnPressed: card.take()
            Keys.onSpacePressed: card.take()
            function take() {
                Settings.o[root.key] = card.modelData;
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.deepest, 0.55)
                border.width: card.chosen || card.activeFocus ? 2 : 1
                border.color: card.chosen ? Theme.accent : mouse.containsMouse || card.activeFocus ? Theme.hoverEdge : Theme.hairline
            }
            OnPage {
                id: eye
            }
            // A corner of the thing itself would say little: a small one, whole.
            Item {
                id: small
                x: (card.width - width * scale) / 2
                y: 25
                width: 150
                height: 76
                scale: 0.44
                transformOrigin: Item.TopLeft
                Crystal {
                    anchors.fill: parent
                    cut: 14
                    sweep: false
                    frosted: false
                    tint: Theme.panel
                    tintTop: Theme.panelTop
                }
                CardPortrait {
                    x: parent.width / 2 - 24
                    y: -24
                    width: 48
                    height: 48
                    enabled: false
                    name: "G"
                    design: frame.design
                }
                CardFrame {
                    id: frame
                    x: -room
                    y: -room
                    card: Qt.size(small.width, small.height)
                    radius: 24
                    design: Frames.forCard(card.modelData)
                    want: eye.seen && mouse.containsMouse
                }
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 71
                width: Math.min(implicitWidth, parent.width - 8)
                text: card.label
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
    // The way to one of your own.
    Item {
        width: 90
        height: 92
        Btn {
            anchors.centerIn: parent
            ends: false
            most: 90
            icon: "plus"
            text: I18n.t("ghFrameMake")
            onClicked: ShellState.openSettings("identity", "secFrame")
        }
    }
    function known(key) {
        return key === "none" || Frames.styles.includes(key) || Frames.saved.some(f => f.id === key);
    }
}
