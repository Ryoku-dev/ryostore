import QtQuick
Rectangle {
    id: root
    objectName: "ryoku-shape"
    property string part: "card"
    property string design
    property color fill
    property color strokeColor
    property real strokeWidth
    property real cut: { if (Lithic.corners.indexOf(root.part) < 0) throw new Error("no corner " + root.part); return 4; }
    property real cutTopLeft: root.cut
    property real cutTopRight: root.cut
    property real cutBottomLeft: root.cut
    property real cutBottomRight: root.cut
    color: root.fill
}
