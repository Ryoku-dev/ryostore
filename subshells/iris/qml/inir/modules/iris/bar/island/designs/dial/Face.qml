pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.widgets
import inir.modules.iris.bar.island

// Dial · Watch: a watch with real hands, the minute in the accent, stepping when it turns; the day beside it. The marks
// and what sits beside the dial are the person's (iris.bar.faces.dial).
IslandFace {
    id: root
    contentWidth: row.along
    readonly property var options: Config.options?.iris?.bar?.faces?.dial ?? ({})
    readonly property string marks: ["hours", "quarters", "none"].includes(String(root.options.marks)) ? String(root.options.marks) : "hours"
    readonly property string beside: ["day", "time", "none"].includes(String(root.options.beside)) ? String(root.options.beside) : "day"

    readonly property real size: Math.round(root.h - 10 * root.d)
    // Local minutes since the epoch: the hands only ever go forward, so a turn past midnight never unwinds.
    readonly property int localMinute: root.minute - root.now.getTimezoneOffset()

    IslandFaceLine {
        id: row
        face: root
        Item {
            id: dial
            width: root.size
            height: root.size
            readonly property real c: root.size / 2
            // The face thins out with the strip: all twelve, the quarters, then the hands alone.
            readonly property bool fine: root.size >= Math.round(28 * root.d)
            readonly property bool quarters: root.size >= Math.round(24 * root.d)
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: IrisStyle.fillQuiet
            }
            Repeater {
                model: 12
                Item {
                    id: tick
                    required property int index
                    readonly property bool quarter: tick.index % 3 === 0
                    visible: root.marks !== "none" && (tick.quarter ? dial.quarters : dial.fine && root.marks === "hours")
                    x: dial.c
                    y: dial.c
                    rotation: tick.index * 30
                    Rectangle {
                        x: -width / 2
                        y: -dial.c + Math.round(3 * root.d)
                        width: tick.quarter ? 2 : 1
                        height: tick.quarter ? Math.round(4 * root.d) : Math.round(2 * root.d)
                        antialiasing: true
                        color: tick.quarter ? IrisStyle.textSecondary : IrisStyle.textTertiary
                    }
                }
            }
            Rectangle {
                x: dial.c - width / 2
                y: dial.c - height
                width: Math.max(2.5, 3 * root.d)
                height: Math.round(dial.c * 0.5)
                radius: width / 2
                antialiasing: true
                color: IrisStyle.text
                transformOrigin: Item.Bottom
                rotation: root.localMinute * 0.5
                Behavior on rotation { enabled: IrisStyle.motionEnabled; SpringAnimation { spring: 5; damping: 0.5; modulus: 360; epsilon: 0.05 } }
            }
            Rectangle {
                x: dial.c - width / 2
                y: dial.c - height
                width: Math.max(2, 2 * root.d)
                height: Math.round(dial.c * 0.74)
                radius: width / 2
                antialiasing: true
                color: root.mark
                transformOrigin: Item.Bottom
                rotation: root.localMinute * 6
                Behavior on rotation { enabled: IrisStyle.motionEnabled; SpringAnimation { spring: 5; damping: 0.5; modulus: 360; epsilon: 0.05 } }
            }
            Rectangle {
                x: dial.c - width / 2
                y: dial.c - height / 2
                width: Math.round(5 * root.d)
                height: width
                radius: width / 2
                color: root.mark
            }
        }
        IslandFaceClock { visible: root.beside === "time"; face: root }
        IslandFaceStamp { visible: root.beside === "day"; face: root }
    }
}
