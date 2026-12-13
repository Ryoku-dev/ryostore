import QtQuick
import "../../../hakuspace/services"

// Ryoku OSD entry for HakuSpace's level OSD (upstream LevelOsdOverlay and
// osd/LevelOsdContent): the capsule under the top edge with the glyph, the
// level track and the percentage. Ryoku's OSD feed decides when it shows and
// hands the level in; upstream's content read Audio and Brightness itself and
// knew no microphone, so the row is drawn here from those properties with
// upstream's sizes, glyphs and motion (the capsule grows open over
// HAnimation.normal on the module curve, the row fades in past 40%).
Item {
    id: root

    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: "top"
    property real reveal: shown ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: HAnimation.normal; easing.bezierCurve: HAnimation.moduleCurve }
    }

    readonly property int visualLevel: Math.max(0, Math.min(100, Math.round(root.maxValue > 0 ? root.value * 100 / root.maxValue : root.value * 100)))
    readonly property string glyph: root.kind === "brightness" ? ""
        : root.kind === "mic" ? (root.muted ? "󰍭" : "󰍬")
        : root.muted ? "󰝟"
        : root.visualLevel > 60 ? "" : (root.visualLevel > 30 ? "" : "")
    readonly property real sideSlotWidth: Theme.fontSize * 3.7
    readonly property real plateWidth: Math.max(0, Theme.levelOsdWidth - Theme.gap * 2)
    readonly property real plateHeight: Math.max(0, Theme.levelOsdHeight - Theme.gap * 2)

    implicitWidth: Math.ceil(root.plateWidth * root.us)
    implicitHeight: Math.ceil(root.plateHeight * root.us)

    Rectangle {
        id: plate
        width: root.plateWidth
        height: root.plateHeight * root.reveal
        scale: root.us
        transformOrigin: Item.TopLeft
        radius: Math.min(Theme.largeRadius + 8, height / 2)
        color: Theme.surface
        clip: true
        visible: root.reveal > 0

        Item {
            id: contentGroup
            x: Theme.levelOsdPadding
            y: Theme.levelOsdPadding
            width: Math.max(0, root.plateWidth - Theme.levelOsdPadding * 2)
            height: Theme.fontSize * 2.4
            opacity: root.shown && root.reveal > 0.4 ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: HAnimation.fast } }

            Row {
                anchors.centerIn: parent
                // Upstream's optical correction for the icon/track/value group.
                anchors.horizontalCenterOffset: -4
                width: parent.width
                height: parent.height
                spacing: Theme.pad

                Item {
                    width: root.sideSlotWidth
                    height: parent.height
                    Text {
                        anchors.centerIn: parent
                        text: root.glyph
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize + 7
                        font.weight: Font.Bold
                        color: Theme.fg
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, contentGroup.width - root.sideSlotWidth * 2 - parent.spacing * 2)
                    height: Math.max(5, Theme.fontSize * 0.5)
                    radius: height / 2
                    color: Theme.fgMuted

                    Rectangle {
                        width: parent.width * root.visualLevel / 100
                        height: parent.height
                        radius: height / 2
                        color: Theme.accent
                        Behavior on width {
                            NumberAnimation { duration: HAnimation.fast; easing.bezierCurve: HAnimation.moduleCurve }
                        }
                    }
                }

                Item {
                    width: root.sideSlotWidth
                    height: parent.height
                    Text {
                        anchors.fill: parent
                        text: root.visualLevel + "%"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize + 3
                        font.weight: Font.Bold
                        color: Theme.fg
                    }
                }
            }
        }
    }
}
