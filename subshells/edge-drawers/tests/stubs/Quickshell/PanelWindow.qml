import QtQuick
import QtQuick.Window
// A plain window as big as the screen edge it holds to (1000 x 1000 screen).
Window {
    id: root
    component Sides: QtObject { property bool top; property bool bottom; property bool left; property bool right }
    property Sides anchors: Sides {}
    component Margins: QtObject { property int top; property int bottom; property int left; property int right }
    property Margins margins: Margins {}
    property var screen
    property real implicitWidth: 1
    property real implicitHeight: 1
    property int exclusionMode
    property real exclusiveZone
    property var mask
    width: root.anchors.left && root.anchors.right ? 1000 : root.implicitWidth
    height: root.anchors.top && root.anchors.bottom ? 1000 : root.implicitHeight
    visible: true
}
