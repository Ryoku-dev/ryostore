import QtQuick
import QtQuick.Effects
import Ryoku.Ui.Singletons
import "../kit"

// One agent on the wall: portrait on their colour, or grey until they have been fetched.
Item {
    id: root
    property var agent: Agents.none
    property bool chosen: false
    property bool current: false
    property int late: 0
    readonly property bool here: Agents.isReady(agent.id)
    readonly property bool shut: !root.here && !Agents.isOpen(agent.id)
    readonly property bool coming: Agents.busy === agent.id
    signal clicked()
    z: chosen ? 2 : 0
    scale: (chosen ? 1.05 : press.hot ? 1.02 : 1) - 0.03 * press.flash
    Behavior on scale { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
    Accessible.role: Accessible.Button; Accessible.name: root.shut ? I18n.tr("%1, coming later").arg(agent.name) : agent.name
    opacity: 0
    SequentialAnimation on opacity { PauseAnimation { duration: Look.ms(130 + Math.min(root.late, 14) * 22) } NumberAnimation { to: 1; duration: Look.ms(90) } }

    Rectangle { anchors.fill: parent; radius: Look.px(16); color: root.chosen ? Look.volt : Look.rim; antialiasing: true }
    Item {
        id: art
        anchors.fill: parent; anchors.margins: Look.px(root.chosen ? 6 : 4)
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: hole; maskThresholdMin: 0.5; maskSpreadAtMin: 1; saturation: root.here || root.coming || (root.chosen && !root.shut) ? 0 : -0.9; brightness: root.here || root.coming || root.chosen ? 0 : -0.18 }
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0; color: Qt.lighter(root.agent.accent, 1.15) } GradientStop { position: 1; color: Qt.darker(root.agent.accent, 1.9) } } }
        Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.10 }
        Element { kind: root.agent.element; size: 130; tone: Qt.darker(root.agent.accent, 1.35); x: parent.width * 0.35; y: -Look.px(8) }
        Image {
            id: face
            anchors { fill: parent }
            source: root.agent.id ? Qt.resolvedUrl("faces/" + root.agent.id + ".webp") : ""
            fillMode: Image.PreserveAspectCrop; verticalAlignment: Image.AlignTop; asynchronous: true; mipmap: true
        }
        Say { visible: face.status !== Image.Ready; anchors.centerIn: parent; voice: "anton"; size: 84; text: root.agent.name.slice(0, 1); color: "#ffffff" }
        Rectangle { width: parent.width; height: parent.height * 0.38; anchors.bottom: parent.bottom; gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 0.75; color: "#D0000000" } } }
        Rectangle { visible: root.coming; width: parent.width; height: parent.height * (1 - Agents.progress); color: "#B0000000" }
        Say { visible: root.coming; anchors.centerIn: parent; voice: "stamp"; size: 40; text: Math.round(Agents.progress * 100) + "%"; color: "#ffffff" }
    }
    Rectangle { id: hole; anchors.fill: art; radius: Look.px(12); visible: false; layer.enabled: true }
    Element { kind: root.agent.element; size: 22; anchors { left: parent.left; bottom: parent.bottom; leftMargin: Look.px(12); bottomMargin: Look.px(13) } }
    Say { voice: "act"; size: 17; text: root.agent.name; color: "#ffffff"; anchors { left: parent.left; bottom: parent.bottom; leftMargin: Look.px(39); bottomMargin: Look.px(11); right: parent.right; rightMargin: Look.px(8) } }
    Slab {
        visible: root.current
        width: Look.px(64); height: Look.px(25); radius: Look.px(5); lean: 0.3; color: Look.voltA
        x: parent.width - width + Look.px(8); y: -Look.px(7); rotation: 4
        Say { anchors.centerIn: parent; voice: "act"; size: 12; text: "ON AIR"; color: Look.onVolt }
    }
    Rectangle {
        visible: !root.here && !root.coming
        width: Look.px(28); height: width; radius: width / 2; color: "#D0000000"; anchors { right: parent.right; top: parent.top; margins: Look.px(11) }
        Icon { anchors.centerIn: parent; name: root.shut ? "lock" : "download"; size: 18; color: "#ffffff" }
    }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
}
