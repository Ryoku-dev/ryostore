import QtQuick
import QtQuick.Shapes

// 力, ryoku: "power". Cut with a flat graver in two parts, the body and the
// tip of its blade, drawn here so that it needs no font.
Item {
    id: root

    property real size: 24
    property color color: Theme.khaki
    property color tip: root.color

    implicitWidth: root.size
    implicitHeight: root.size

    Shape {
        width: 100
        height: 100
        scale: root.size / 100
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            PathSvg {
                path: "M49 4 L61 4 L56 27 L92 27 L78 86 Q75 96 64 96 L50 96 L45 85 L61 85 Q66 85 67 80 L77 38 L53 38 Q44 74 14 97 L4 91 Q32 68 41 38 L12 38 L15 27 L44 27 Z"
            }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.tip
            PathSvg {
                path: "M86 6 L98 6 L95 20 L83 20 Z"
            }
        }
    }
}
