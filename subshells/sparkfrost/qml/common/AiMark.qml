import QtQuick
import QtQuick.Shapes
import Quickshell
import "AiMarks.js" as Marks

// An AI program's own mark in one colour; without one, its icon from the icon
// theme; without that either, its initial in a diamond.
Item {
    id: root

    property string mark: ""
    property string icon: ""
    property string name: ""
    property real size: 24
    property color color: Theme.text1

    readonly property string drawn: Marks.path(root.mark)
    readonly property string picture: {
        if (root.drawn !== "" || root.icon === "")
            return "";
        if (root.icon.startsWith("/"))
            return "file://" + root.icon.split("/").map(encodeURIComponent).join("/");
        return String(Quickshell.iconPath(root.icon, true) || "");
    }

    implicitWidth: root.size
    implicitHeight: root.size

    Shape {
        visible: root.drawn !== ""
        width: 24
        height: 24
        anchors.centerIn: parent
        scale: Math.max(1, root.size) / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: root.color
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: root.drawn
            }
        }
    }
    Image {
        anchors.fill: parent
        visible: root.picture !== ""
        source: root.picture
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        mipmap: true
    }
    Item {
        anchors.fill: parent
        visible: root.drawn === "" && root.picture === ""
        Rectangle {
            anchors.centerIn: parent
            width: root.size * 0.72
            height: width
            rotation: 45
            antialiasing: true
            color: "transparent"
            border.width: 1
            border.color: root.color
        }
        Txt {
            anchors.centerIn: parent
            text: root.name.slice(0, 1).toUpperCase()
            font.pixelSize: Math.round(root.size * 0.44)
            weight: Font.DemiBold
            color: root.color
        }
    }
}
