import QtQuick
import QtQuick.Shapes

// The point one segment of a line goes into the next with.
Shape {
    id: root
    property color tone: Tui.accent
    property bool back: false       // it points to the start of the line
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeWidth: -1
        fillColor: root.tone
        startX: root.back ? root.width : 0
        startY: 0
        PathLine { x: root.back ? 0 : root.width; y: root.height / 2 }
        PathLine { x: root.back ? root.width : 0; y: root.height }
    }
}
