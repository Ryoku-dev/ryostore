pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The game journal: the most played, each with its time and its last day.
Column {
    id: root

    readonly property var leaders: Played.list.slice(0, 8)
    readonly property real most: root.leaders.length > 0 ? root.leaders[0].sec : 1

    topPadding: 10
    bottomPadding: 12
    spacing: 10

    Txt {
        x: 18
        text: root.leaders.length === 0 ? I18n.t("gameLogEmpty") : I18n.t("gameLogWeek").replace("%1", Played.say(Played.week))
        font.pixelSize: 13
        color: root.leaders.length === 0 ? Theme.text3 : Theme.gold
    }
    Repeater {
        model: root.leaders

        delegate: Item {
            id: line
            required property var modelData
            required property int index
            x: 18
            width: root.width - 36
            height: 34

            Txt {
                width: parent.width - time.width - 16
                text: line.modelData.name
                font.pixelSize: 14
                weight: Font.Medium
            }
            Txt {
                id: time
                anchors.right: parent.right
                text: Played.say(line.modelData.sec) + "  ·  " + I18n.shortDate(new Date(line.modelData.last * 1000))
                font.pixelSize: 12
                color: Theme.text2
            }
            Rectangle {
                y: 25
                width: parent.width
                height: 3
                color: Theme.alpha(Theme.text1, 0.08)

                Rectangle {
                    width: Math.max(3, parent.width * line.modelData.sec / root.most)
                    height: parent.height
                    color: line.index === 0 ? Theme.gold : Theme.alpha(Theme.accent, 0.8)

                    Star {
                        x: parent.width - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        size: 9
                        color: Theme.select
                        glow: 0.6
                    }
                }
            }
        }
    }
}
