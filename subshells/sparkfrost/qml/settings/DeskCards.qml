pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../desktop"

// The things for the desktop, each with a picture of it; a press puts it
// there or takes it away. The pictures are invented: nothing is asked for.
Row {
    id: root

    readonly property var kinds: [["wgClock", "wgClock"], ["wgGit", "wgGit"], ["wgNews", "wgNews"], ["wgMe", "wgMe"]]
    spacing: 10
    height: 178

    Repeater {
        model: root.kinds
        delegate: Item {
            id: card
            required property var modelData
            required property int index
            readonly property string key: card.modelData[0]
            readonly property bool on: Settings.o[card.key]
            width: (root.width - 30) / 4
            height: 164
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.checked: card.on
            Accessible.name: I18n.t(card.key)
            Keys.onReturnPressed: card.turn()
            Keys.onSpacePressed: card.turn()
            function turn() {
                Settings.o[card.key] = !card.on;
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.deepest, 0.55)
                border.width: card.on || card.activeFocus ? 2 : 1
                border.color: card.on ? Theme.accent : mouse.containsMouse || card.activeFocus ? Theme.hoverEdge : Theme.hairline
            }
            Item {
                id: pane
                x: 10
                y: 10
                width: parent.width - 20
                height: 96
                clip: true
                opacity: card.on || mouse.containsMouse ? 1 : 0.72
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.t200
                    }
                }
                Loader {
                    id: face
                    anchors.centerIn: parent
                    scale: Math.min(pane.width / (face.item?.implicitWidth ?? 520), pane.height / (face.item?.implicitHeight ?? 232))
                    sourceComponent: [clockPic, gitPic, newsPic, mePic][card.index]
                }
            }
            Txt {
                x: 14
                y: 112
                width: parent.width - 28 - 30
                text: I18n.t(card.key)
                weight: Font.Medium
                color: card.on ? Theme.select : Theme.text1
            }
            Txt {
                x: 14
                y: 132
                width: parent.width - 28
                text: I18n.t(card.key + "Desc")
                font.pixelSize: 12
                color: Theme.text2
            }
            Icon {
                visible: card.on
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 114
                name: "check"
                size: 16
                color: Theme.accent
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.turn()
            }
        }
    }
    Component {
        id: clockPic
        ClockFace {
            picture: true
            fine: 0.35 * Theme.zoom
            enabled: false
            want: false
        }
    }
    Component {
        id: gitPic
        Item {
            enabled: false
            implicitWidth: 560
            implicitHeight: 226
            Crystal {
                x: 20
                y: 60
                width: 520
                height: 146
                cut: 14
                sweep: false
                tint: Theme.panel
                tintTop: Theme.panelTop
            }
            CardPortrait {
                x: 280 - 44
                y: 60 - 44
                width: 88
                height: 88
                name: "G"
                design: gitFrame.design
            }
            CardFrame {
                id: gitFrame
                x: 20 - room
                y: 60 - room
                card: Qt.size(520, 146)
                radius: 44
                want: false
                design: Frames.forCard(Settings.o.ghFrame)
            }
            YearSquares {
                x: 40
                y: 102
                width: 480
                want: false
                days: {
                    const out = [], from = new Date();
                    from.setDate(from.getDate() - 364 - from.getDay());
                    for (let i = 0; i <= 364 + new Date().getDay(); i++) {
                        const d = new Date(from.getFullYear(), from.getMonth(), from.getDate() + i);
                        const n = Math.abs(Math.sin(i * 12.9898) * 43758.5453) % 1, wave = 0.5 + 0.5 * Math.sin(i / 34);
                        const level = n * wave > 0.55 ? 4 : n * wave > 0.38 ? 3 : n * wave > 0.22 ? 2 : n * wave > 0.10 ? 1 : 0;
                        out.push({
                            date: d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate(),
                            count: level,
                            level: level
                        });
                    }
                    return out;
                }
            }
        }
    }
    Component {
        id: newsPic
        Item {
            implicitWidth: 520
            implicitHeight: 196
            Crystal {
                anchors.fill: parent
                cut: 14
                sweep: false
                tint: Theme.panel
                tintTop: Theme.panelTop
            }
            Txt {
                x: 24
                y: 24
                width: 472
                text: I18n.t("nwTitle")
                font.pixelSize: 34
                weight: Font.DemiBold
            }
            Repeater {
                model: [440, 380, 250]
                delegate: Rectangle {
                    required property int modelData
                    required property int index
                    x: 24
                    y: 88 + index * 30
                    width: modelData
                    height: 12
                    color: index === 0 ? Theme.accent : Theme.alpha(Theme.text1, 0.30)
                }
            }
        }
    }
    Component {
        id: mePic
        Item {
            enabled: false
            implicitWidth: 600
            implicitHeight: 290
            ProfileBanner {
                x: 20
                y: 14
                width: 560
                height: 196
            }
            CardPortrait {
                x: 300 - 52
                y: 210 - 52
                width: 104
                height: 104
                name: Profile.name
                source: Profile.avatarUrl
                placed: Profile.avatarFrame
                design: meFrame.design
            }
            CardFrame {
                id: meFrame
                x: 20 - room
                y: 14 - room
                card: Qt.size(560, 196)
                at: Qt.point(280, 196)
                radius: 52
                want: false
                design: Frames.forCard(Settings.o.meFrame)
            }
        }
    }
}
