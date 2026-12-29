import QtQuick
import QtQuick.Shapes
import "../common"

// The inside of a new desktop on the page of windows: a dashed place for the
// first window. It opens from its middle.
Item {
    id: root

    property bool aimed: false
    property real born: 0
    opacity: root.born
    scale: 0.9 + 0.1 * root.born
    Component.onCompleted: grow.start()
    NumberAnimation {
        id: grow
        target: root
        property: "born"
        to: 1
        duration: Theme.menu
        easing.type: Easing.OutCubic
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.aimed ? Theme.accent : Theme.alpha(Theme.khaki, 0.5)
            strokeWidth: 1.2
            strokeStyle: ShapePath.DashLine
            dashPattern: [6, 5]
            fillColor: Theme.alpha(root.aimed ? Theme.accent : Theme.deepest, root.aimed ? 0.14 : 0.35)
            PathPolyline {
                path: [Qt.point(1, 1), Qt.point(root.width - 1, 1), Qt.point(root.width - 1, root.height - 1), Qt.point(1, root.height - 1), Qt.point(1, 1)]
            }
        }
    }
    Column {
        anchors.centerIn: parent
        width: parent.width - 16
        spacing: 20
        Sigil {
            anchors.horizontalCenter: parent.horizontalCenter
            star: true
            radius: Math.min(26, root.height / 7)
            icon: "plus"
            iconSize: 20
            hot: root.aimed
        }
        Txt {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: I18n.t("winFreshHint")
            font.pixelSize: 13
            color: root.aimed ? Theme.select : Theme.text2
        }
    }
}
