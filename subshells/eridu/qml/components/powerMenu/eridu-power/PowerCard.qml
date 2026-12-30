import QtQuick
import "../../../kit"

// One leaning card: a colour head with its sign, a black foot with its name. The chosen one widens and lifts.
Item {
    id: root
    property var act: ({})
    property int number: 1
    property int late: 0
    property bool chosen: false
    property bool faded: false
    property bool shown: false
    readonly property real lean: 0.16
    signal hovered()
    signal clicked()
    width: Look.px(chosen ? 304 : 208); height: Look.px(420)
    z: chosen ? 1 : 0
    Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
    Accessible.role: Accessible.Button; Accessible.name: act.name ?? ""; Accessible.focused: chosen
    Accessible.onPressAction: root.clicked()
    onChosenChanged: { Look.beat(root, chosen); if (chosen && shown) wink.restart() }
    Component.onCompleted: Look.beat(root, chosen)
    Component.onDestruction: Look.beat(root, false)

    property real come: shown ? 1 : 0
    Behavior on come { SequentialAnimation { PauseAnimation { duration: root.shown ? Look.ms(60 + root.late * 25) : 0 } NumberAnimation { duration: Look.ms(root.shown ? 220 : 120); easing.type: Easing.BezierSpline; easing.bezierCurve: root.shown ? Look.enter : Look.leave } } }

    Item {
        id: body
        width: parent.width; height: parent.height
        y: (root.chosen ? -Look.px(12) : 0) + (1 - root.come) * Look.px(70)
        opacity: root.come * (root.faded ? 0.32 : 1)
        scale: 1 - 0.03 * press.flash
        Behavior on y { enabled: root.come >= 1; NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }

        Item {
            anchors.fill: parent
            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -root.lean, 0, root.lean * body.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
            Rectangle { anchors.fill: parent; radius: Look.px(26); color: root.chosen ? Look.volt : "#000000"; antialiasing: true }
            Rectangle { anchors.fill: parent; anchors.margins: Look.px(root.chosen ? 6 : 1.5); radius: Look.px(22); color: root.chosen ? "#000000" : Look.rim; antialiasing: true }
            Rectangle {
                id: face
                anchors.fill: parent; anchors.margins: Look.px(root.chosen ? 9 : 7)
                radius: Look.px(17); color: "#0B0B0B"; antialiasing: true
                Rectangle {
                    width: parent.width; height: parent.height - Look.px(112)
                    topLeftRadius: parent.radius; topRightRadius: parent.radius
                    gradient: Gradient {
                        GradientStop { position: 0; color: Qt.lighter(root.act.tone ?? "#444", root.chosen ? 1.18 : 0.8) }
                        GradientStop { position: 1; color: Qt.darker(root.act.tone ?? "#444", root.chosen ? 1.25 : 2.1) }
                    }
                    Pattern { anchors.fill: parent; anchors.margins: Look.px(8); kind: "hatch"; strength: 0.12 }
                }
                Rectangle { width: parent.width; height: Look.px(5); y: parent.height - Look.px(117); color: "#000000" }
            }
        }

        Say {
            voice: "anton"; size: 42; color: "#ffffff"; opacity: 0.45
            text: String(root.number).padStart(2, "0")
            x: Look.px(52); y: Look.px(14)
        }
        PowerArt {
            id: art
            kind: root.act.id ?? ""
            tone: root.act.tone ?? "#444"
            width: Look.px(176); height: width
            x: (parent.width - width) / 2 + Look.px(5); y: Look.px(64)
            scale: root.chosen ? 1.08 : 0.86
            Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
            SequentialAnimation {
                id: wink
                NumberAnimation { target: art; property: "rotation"; to: -9; duration: Look.ms(80); easing.type: Easing.OutQuad }
                NumberAnimation { target: art; property: "rotation"; to: 5; duration: Look.ms(110) }
                NumberAnimation { target: art; property: "rotation"; to: 0; duration: Look.ms(100) }
            }
        }
        Column {
            x: -Look.px(24); width: parent.width; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(24); spacing: Look.px(4)
            Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "act"; size: 26; text: root.act.name ?? ""; color: root.chosen ? Look.voltA : "#F4F4F4" }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: root.chosen ? Look.px(64) : Look.px(24); height: Look.px(20); radius: height / 2
                color: root.chosen ? Look.voltA : Look.shell
                Say { anchors.centerIn: parent; voice: "micro"; size: 13; text: root.chosen ? "Enter" : String(root.number); color: root.chosen ? Look.onVolt : Look.steel }
                Behavior on width { NumberAnimation { duration: Look.snap } }
            }
        }
    }
    MouseArea {
        id: press
        property real flash: pressed ? 1 : 0
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: if (!root.chosen) root.hovered()
        onClicked: root.clicked()
    }
}
