import QtQuick
import inir.modules.nihil.style

// NiHiL's part `familyTransition`: what the family switch overlay (FamilyTransitionOverlay.qml) shows on the way in.
// A pane of glass rises over the veiled wallpaper; its mark lights, the name and the line under it follow in turn, and
// one light runs the full lower rim of the pane as the sheet lands. It leaves in reverse: the words first, then the
// light draws back to the mark, then the pane settles away.
Item {
    id: nihilRoot
    required property var overlay
    // The overlay already drew the blurred wallpaper; the pane is not blurred again.
    readonly property real blur: 0.9
    readonly property real tint: 0.12
    readonly property color plate: NihilStyle.background
    anchors.fill: parent

    property bool entered: false
    property bool showMark: false
    property bool showTitle: false
    property bool showLine: false
    readonly property bool lit: !overlay._phase && entered
    readonly property int emergeMs: overlay._phase ? NihilStyle.durationRecede : NihilStyle.durationEmerge

    Component.onCompleted: Qt.callLater(() => entered = true)

    // Stagger: the mark arrives first, the words and the rim light follow it.
    Timer { interval: NihilStyle.ms(70); running: nihilRoot.lit; onTriggered: nihilRoot.showMark = true }
    Timer { interval: NihilStyle.ms(130); running: nihilRoot.lit; onTriggered: nihilRoot.showTitle = true }
    Timer { interval: NihilStyle.ms(190); running: nihilRoot.lit; onTriggered: nihilRoot.showLine = true }

    NGlass {
        id: pane
        anchors.centerIn: parent
        width: NihilStyle.s(264)
        height: NihilStyle.s(188)
        radius: NihilStyle.radiusPanel
        blurred: false
        opacity: nihilRoot.lit ? 1 : 0
        scale: nihilRoot.lit ? 1 : (overlay._phase ? 0.97 : 0.93)
        // The glass rises from its lower edge, where the light is.
        transformOrigin: Item.Bottom

        Behavior on opacity {
            NumberAnimation {
                duration: nihilRoot.emergeMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: NihilStyle.curveFold
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: nihilRoot.emergeMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: NihilStyle.curveFold
            }
        }

        NLogo {
            id: mark
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: NihilStyle.s(36)
            size: NihilStyle.s(52)
            opacity: nihilRoot.showMark && !overlay._phase ? 1 : 0
            scale: nihilRoot.showMark && !overlay._phase ? 1 : 0.8
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
            Behavior on scale {
                NumberAnimation {
                    duration: nihilRoot.emergeMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: NihilStyle.curveFold
                }
            }
        }

        NText {
            id: title
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: mark.bottom
            anchors.topMargin: NihilStyle.s(16)
            text: "NiHiL"
            font.family: NihilStyle.titleFontFamily
            font.pixelSize: NihilStyle.textTitle
            font.weight: Font.Medium
            color: NihilStyle.text
            opacity: nihilRoot.showTitle && !overlay._phase ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        }

        NText {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: title.bottom
            anchors.topMargin: NihilStyle.s(4)
            text: "One sheet of glass"
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.textSecondary
            opacity: nihilRoot.showLine && !overlay._phase ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }
        }

        // One light along the lower rim: it runs the rim from the centre out, and draws back in on the way out.
        Rectangle {
            id: light
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: NihilStyle.s(1)
            width: nihilRoot.lit && !overlay._phase ? pane.width - pane.radius * 2 : 0
            height: NihilStyle.s(2)
            radius: height / 2
            color: NihilStyle.highlight

            Behavior on width {
                NumberAnimation {
                    duration: overlay._phase ? NihilStyle.durationRecede : NihilStyle.durationLong
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: NihilStyle.curveFold
                }
            }
        }
    }
}
