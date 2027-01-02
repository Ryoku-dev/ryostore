import QtQuick
import QtQuick.Shapes
import "kit"

// How full something is, in the style in force.
Item {
    id: meter
    required property var cfg
    property real part: 0                // 0..1
    property bool high: meter.part > 0.9      // in the colour of a warning
    readonly property bool own: meter.cfg.stripStyle === "ryoku"

    height: meter.own ? meter.cfg.fontSize * 1.3 : 7
    // a solid bar with a slanted end, on a track of the same shape
    Shape {
        id: bar
        visible: !meter.own
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        readonly property real lean: height * 0.7
        readonly property real full: Math.max(0, Math.min(1, meter.part))
        function to(x) { return [Qt.point(0, 0), Qt.point(x, 0), Qt.point(x - bar.lean, bar.height), Qt.point(0, bar.height), Qt.point(0, 0)]; }
        ShapePath {
            fillColor: Theme.hair
            strokeColor: "transparent"
            PathPolyline { path: bar.to(bar.width) }
        }
        ShapePath {
            fillColor: bar.full === 0 ? "transparent" : meter.high ? Theme.danger : Theme.accent
            strokeColor: "transparent"
            PathPolyline { path: bar.to(bar.lean + (bar.width - bar.lean) * bar.full) }
        }
    }
    // by file name: it needs Ryoku's library
    Loader {
        id: picture
        anchors.fill: parent
        function show() { if (meter.own) picture.setSource("kit/RyokuMeter.qml", { meter: meter }); else picture.source = ""; }
        Component.onCompleted: picture.show()
    }
    onOwnChanged: picture.show()
}
