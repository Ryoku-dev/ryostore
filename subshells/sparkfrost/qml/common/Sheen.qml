import QtQuick

// A band of light that crosses the parent once, on a slant: the gleam the
// game draws over a card when it is picked. play() runs it on the render
// thread; between plays nothing is drawn.
Item {
    id: root

    property color color: Qt.rgba(1, 0.98, 0.9, 0.11)
    property int duration: Math.round(780 * Theme.k)

    anchors.fill: parent
    clip: true

    function play() {
        if (Theme.k <= 0 || root.width <= 0)
            return;
        anim.restart();
    }

    Rectangle {
        id: band
        width: Math.max(28, root.height * 0.8)
        height: root.height * 2 + 40
        y: -(height - root.height) / 2
        x: -width * 2
        rotation: 18
        visible: anim.running
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 0.5
                color: root.color
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }

    NumberAnimation {
        property: "x"
        id: anim
        target: band
        from: -band.width * 1.6
        to: root.width + band.width * 0.6
        duration: Math.max(1, root.duration)
        easing.type: Easing.InOutSine
    }
}
