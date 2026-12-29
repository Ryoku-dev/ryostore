import QtQuick
import "../common"

// The dressing at the lock screen's edges, the same on both sides: thin
// frames with stars at the corners, or in the Ryoku edition the date written
// down both sides in kanji, with a seal under it.
Item {
    id: root

    property var now: new Date()
    property real k: 1
    property real p: 1

    readonly property var digits: ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
    function kanji(n) {
        const tens = Math.floor(n / 10);
        return (tens > 1 ? root.digits[tens] : "") + (tens > 0 ? "十" : "") + root.digits[n % 10];
    }

    opacity: root.p

    // ── Ice: a frame at each corner, drawn from the corner out
    Repeater {
        model: Theme.ryoku ? 0 : 4
        delegate: Item {
            id: corner
            required property int index
            readonly property real m: 34 * root.k
            x: corner.index % 2 === 0 ? corner.m : root.width - corner.m
            y: corner.index < 2 ? corner.m : root.height - corner.m
            transform: Scale {
                xScale: corner.index % 2 === 0 ? root.k : -root.k
                yScale: corner.index < 2 ? root.k : -root.k
            }
            Rectangle {
                x: 20
                width: 300 * root.p
                height: 1
                color: Theme.alpha(Theme.gold, 0.55)
            }
            Rectangle {
                y: 20
                width: 1
                height: 150 * root.p
                color: Theme.alpha(Theme.gold, 0.55)
            }
            Rectangle {
                x: 34
                y: 9
                width: 190 * root.p
                height: 1
                color: Theme.alpha(Theme.accent, 0.4)
            }
            Rectangle {
                x: 9
                y: 34
                width: 1
                height: 84 * root.p
                color: Theme.alpha(Theme.accent, 0.4)
            }
            Repeater {
                model: 9
                delegate: Rectangle {
                    id: notch
                    required property int index
                    x: 238 + notch.index * 9
                    y: 6
                    width: 1
                    height: notch.index % 3 === 0 ? 7 : 4
                    color: Theme.alpha(Theme.khaki, 0.6)
                }
            }
            Star {
                x: -width / 2
                y: -height / 2
                size: 30
                color: Theme.gold
                glow: 0.7
            }
            Star {
                x: 320 * root.p - width / 2
                y: -height / 2
                size: 12
                color: Theme.accent
            }
            Star {
                x: -width / 2
                y: 170 * root.p - height / 2
                size: 12
                color: Theme.accent
            }
        }
    }

    // ── Ink: the date in kanji down both sides
    Repeater {
        model: Theme.ryoku ? 2 : 0
        delegate: Item {
            id: column
            required property int index
            // Without a Japanese font: the day's number and the month's.
            readonly property string words: !Theme.cjk ? String(column.index === 0 ? root.now.getDate() : root.now.getMonth() + 1).padStart(2, "0") : column.index === 0 ? root.kanji(root.now.getMonth() + 1) + "月" + root.kanji(root.now.getDate()) + "日" : ["日", "月", "火", "水", "木", "金", "土"][root.now.getDay()] + "曜日"
            x: column.index === 0 ? 118 * root.k : root.width - 118 * root.k
            y: root.height * 0.27
            scale: root.k
            transformOrigin: Item.Top
            width: 0
            height: 330

            // A dark hanging behind it, so that it reads before any picture.
            Rectangle {
                x: -34
                width: 68
                height: column.height * root.p
                color: Theme.alpha(Theme.deepest, 0.62)
            }
            Rectangle {
                x: -34
                width: 1
                height: column.height * root.p
                color: Theme.alpha(Theme.gold, 0.4)
            }
            Rectangle {
                x: 34
                width: 1
                height: column.height * root.p
                color: Theme.alpha(Theme.gold, 0.4)
            }
            Column {
                id: signs
                anchors.horizontalCenter: parent.horizontalCenter
                y: (column.height - signs.height) / 2
                Repeater {
                    model: column.words.split("")
                    delegate: Txt {
                        id: sign
                        required property string modelData
                        width: 44
                        horizontalAlignment: Text.AlignHCenter
                        text: sign.modelData
                        font.pixelSize: column.words.length > 6 ? 26 : 34
                        color: Theme.select
                    }
                }
            }
            // The seal.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: column.height + 10
                width: 46
                height: 46
                radius: 3
                color: Theme.accent
                RyokuMark {
                    anchors.centerIn: parent
                    size: 30
                    color: Theme.select
                    tip: Theme.select
                }
            }
        }
    }
}
