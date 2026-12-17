import QtQuick
import Quickshell
import Lithic
import shell.services as Ryoku
import shell.barkit as Style

// Ryoku places, drags and resizes this, and sets the properties in the first group.
// No colour, radius or font is written by hand here, so it follows all four styles.
Item {
    id: root

    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property real s: root.scaleCfg > 0 ? root.scaleCfg : 1
    readonly property real dayGone: (clock.hours * 60 + clock.minutes) / 1440

    implicitWidth: card.width * root.s
    implicitHeight: card.height * root.s

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        enabled: root.visible
    }

    Style.StyleRect {
        id: card
        width: 260
        height: column.implicitHeight + LithicTokens.space.s4 * 2
        scale: root.s
        transformOrigin: Item.TopLeft
        // "Ryoku" in the widget's menu means Ryoku draws the plate behind it
        color: root.ryokuStyle ? "transparent" : Ryoku.Theme.surface
        radius: root.radiusCfg >= 0 ? root.radiusCfg : Ryoku.Theme.designRadius(16, Ryoku.Theme.cuts.small)

        Column {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: LithicTokens.space.s4 }
            spacing: LithicTokens.space.s2

            Label {
                text: Qt.formatTime(clock.date, "HH:mm")
                typeRole: "sentence"
                numeric: true
            }
            Label {
                text: Qt.formatDate(clock.date, "dddd d MMMM")
                inkRole: "fg2"
            }
            BladeProgress {
                width: parent.width
                value: root.dayGone
            }
        }
    }
}
