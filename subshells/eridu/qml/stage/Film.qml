import QtQuick
import "../kit"

// The leaning film strip behind the agent, in the agent's colour. One frame per workspace: at slides between them.
Item {
    id: root
    property color tone: Agents.accent
    property string element: "physical"
    property real at: 0
    property var names: ["1"]
    property real pitch: height * 0.62
    readonly property color deep: Qt.darker(tone, 1.75)
    readonly property int base: Math.floor(at)
    Behavior on tone { ColorAnimation { duration: Look.ms(260) } }

    Item {
        id: strip
        width: root.width; height: root.height * 1.5
        anchors.centerIn: parent
        rotation: 11
        antialiasing: true
        Rectangle { anchors.fill: parent; color: root.deep; antialiasing: true }
        Rectangle { width: parent.width; height: parent.height; opacity: 0.5; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#00000000" } GradientStop { position: 0.12; color: "#30ffffff" } GradientStop { position: 0.2; color: "#00000000" } GradientStop { position: 1; color: "#60000000" } } }
        Repeater {
            model: 2
            Item {
                id: edge
                required property int index
                readonly property real step: Look.px(44)
                x: index ? strip.width - width - Look.px(9) : Look.px(9)
                width: Look.px(20); height: strip.height
                Repeater {
                    model: Math.ceil(strip.height / edge.step) + 2
                    Rectangle {
                        required property int index
                        y: (index - 1) * edge.step + ((-root.at * root.pitch) % edge.step + edge.step) % edge.step
                        width: edge.width; height: Look.px(26); radius: Look.px(6)
                        color: Look.void_; antialiasing: true
                    }
                }
            }
        }
        Repeater {
            model: 4
            Item {
                id: frame
                required property int index
                readonly property int n: root.base + index - 1
                readonly property string name: n >= 0 && n < root.names.length ? root.names[n] : ""
                x: Look.px(42); width: strip.width - Look.px(84)
                height: root.pitch - Look.px(18)
                y: strip.height / 2 - height / 2 + (n - root.at) * root.pitch
                Rectangle {
                    anchors.fill: parent; radius: Look.px(16); antialiasing: true
                    gradient: Gradient { GradientStop { position: 0; color: Qt.lighter(root.tone, 1.12) } GradientStop { position: 1; color: Qt.darker(root.tone, 1.22) } }
                }
                Item {
                    anchors.fill: parent; anchors.margins: Look.px(6); clip: true
                    Pattern { kind: "hatch"; anchors.fill: parent; strength: 0.07 }
                    Element { kind: root.element; size: 300; tone: Qt.darker(root.tone, 1.28); x: parent.width * 0.42; y: -Look.px(30); opacity: 0.55 }
                    Text {
                        text: frame.name.length === 1 ? "0" + frame.name : frame.name
                        font.family: "Anton"; font.pixelSize: Look.px(300)
                        color: Qt.darker(root.tone, 1.5)
                        x: -Look.px(8); y: parent.height - height * 0.86
                    }
                }
            }
        }
    }
}
