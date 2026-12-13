pragma ComponentBehavior: Bound

import shell.barkit as Style
import QtQuick
import "../../../Singletons"
import "../../.."

/**
 * Ricelin's volume and brightness flash as the desktop OSD: the pill's own
 * level row (glyph, thread, percentage) on the pill body, at the top of the
 * screen where the pill lives. Ryoku's OSD feed drives it; nothing here reads
 * the audio or backlight devices.
 *
 * While Ricelin's bar runs its pill already morphs into this flash in place,
 * so the part then draws nothing.
 */
Item {
    id: root

    property string kind: ""
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property bool inPill: Runtime.barUsers > 0
    readonly property real s: root.us * Flags.uiScale
    readonly property real level: root.maxValue > 0 ? Math.max(0, Math.min(1, root.value / root.maxValue)) : 0
    readonly property bool quiet: root.muted && root.kind !== "brightness"
    readonly property string glyph: root.kind === "brightness" ? "sun"
        : root.kind === "mic" ? (root.muted ? "mic-off" : "mic")
        : (root.muted ? "speaker-off" : "speaker")

    readonly property string placement: "top"
    property real reveal: root.shown && !root.inPill ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: Motion.morph
            easing.type: Motion.easeMorph
            easing.bezierCurve: Motion.morphCurve
        }
    }

    // room for the pill's drop shadow around the body
    readonly property real halo: 10 * root.s

    // a layer surface never takes a zero size, so the in-pill case keeps one pixel
    implicitWidth: root.inPill ? 1 : Math.round(248 * root.s + 2 * root.halo)
    implicitHeight: root.inPill ? 1 : Math.round(44 * root.s + 2 * root.halo)

    PillCard {
        anchors.fill: parent
        anchors.margins: root.halo
        s: root.s
        visible: !root.inPill && root.reveal > 0.01
        opacity: root.reveal
        transform: Translate { y: (1 - root.reveal) * -10 * root.s }

        Item {
            anchors.fill: parent
            anchors.topMargin: 12 * root.s
            anchors.bottomMargin: 12 * root.s
            anchors.leftMargin: 18 * root.s
            anchors.rightMargin: 18 * root.s

            GlyphIcon {
                id: glyphIcon
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 17 * root.s
                height: 17 * root.s
                name: root.glyph
                color: root.quiet ? Theme.dim : Theme.iconDim
                stroke: 1.7
            }

            Text {
                id: pct
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 32 * root.s
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.level * 100) + "%"
                color: root.quiet ? Theme.dim : Theme.cream
                font.family: Theme.font
                font.pixelSize: 11 * root.s
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }

            Rectangle {
                anchors.left: glyphIcon.right
                anchors.leftMargin: 12 * root.s
                anchors.right: pct.left
                anchors.rightMargin: 12 * root.s
                anchors.verticalCenter: parent.verticalCenter
                height: 4 * root.s
                radius: 2 * root.s
                color: Theme.threadBg

                Style.StyleRect {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * root.level
                    radius: parent.radius
                    color: root.quiet ? Theme.vermDim : Theme.vermLit
                    Behavior on width { NumberAnimation { duration: Motion.fast } }
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                }
            }
        }
    }
}
