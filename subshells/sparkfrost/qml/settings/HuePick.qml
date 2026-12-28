import QtQuick
import "../common"

// Your accent colour: a strip of hues at the shell's soft accent saturation
// (click or drag on it) and a hex field for an exact colour.
Row {
    id: root

    property string value: "#9be7eb"
    signal picked(string hex)

    spacing: 10

    readonly property color current: /^#[0-9a-fA-F]{6}$/.test(root.value) ? root.value : "#9be7eb"

    function hexOf(c) {
        const h = v => Math.round(v * 255).toString(16).padStart(2, "0");
        return "#" + h(c.r) + h(c.g) + h(c.b);
    }
    function pick(x) {
        const hue = Math.max(0, Math.min(0.999, x / strip.width));
        root.picked(root.hexOf(Qt.hsla(hue, 0.62, 0.74, 1)));
    }

    Item {
        id: strip
        anchors.verticalCenter: parent.verticalCenter
        width: 220
        height: 16

        Rectangle {
            anchors.fill: parent
            radius: 3
            border.width: 1
            border.color: Theme.hairline
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: Qt.hsla(0, 0.62, 0.74, 1)
                }
                GradientStop {
                    position: 1 / 6
                    color: Qt.hsla(1 / 6, 0.62, 0.74, 1)
                }
                GradientStop {
                    position: 2 / 6
                    color: Qt.hsla(2 / 6, 0.62, 0.74, 1)
                }
                GradientStop {
                    position: 3 / 6
                    color: Qt.hsla(3 / 6, 0.62, 0.74, 1)
                }
                GradientStop {
                    position: 4 / 6
                    color: Qt.hsla(4 / 6, 0.62, 0.74, 1)
                }
                GradientStop {
                    position: 5 / 6
                    color: Qt.hsla(5 / 6, 0.62, 0.74, 1)
                }
                GradientStop {
                    position: 1
                    color: Qt.hsla(0.999, 0.62, 0.74, 1)
                }
            }
        }
        // Where the colour sits.
        Rectangle {
            x: Math.max(0, root.current.hslHue) * strip.width - width / 2
            y: -3
            width: 5
            height: strip.height + 6
            radius: 2
            color: "transparent"
            border.width: 1.5
            border.color: Theme.text1
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            onPressed: m => root.pick(m.x - 4)
            onPositionChanged: m => {
                if (pressed)
                    root.pick(m.x - 4);
            }
        }
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        radius: 8
        color: root.current
        border.width: 1
        border.color: Theme.hairline
    }
    Field {
        width: 100
        text: root.value
        placeholderText: "#9be7eb"
        onEditingFinished: {
            const t = text.trim();
            if (/^#?[0-9a-fA-F]{6}$/.test(t))
                root.picked((t.startsWith("#") ? t : "#" + t).toLowerCase());
        }
    }
}
