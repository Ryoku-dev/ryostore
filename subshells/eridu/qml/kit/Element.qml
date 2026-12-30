import QtQuick
import QtQuick.Shapes

// Eridu's own signs for the five elements.
Item {
    id: root
    property string kind: "physical"
    property real size: 24
    property color tone: Look.elements[kind] || Look.steel
    implicitWidth: Look.px(size); implicitHeight: Look.px(size)
    readonly property var paths: ({
        fire: "M12 1 C13 6 19 8 19 15 A7 7 0 0 1 5 15 C5 11 7.5 10 8 6 C10 7 11 9 11 11 C12.5 9 13 5 12 1 Z",
        electric: "M14 1 L4 13.5 L10.5 13.5 L8.5 23 L20 9.5 L13 9.5 Z",
        ice: "M12 1 L15 7 L21.5 6.5 L18 12 L21.5 17.5 L15 17 L12 23 L9 17 L2.5 17.5 L6 12 L2.5 6.5 L9 7 Z",
        physical: "M2 7 L10 3 L9 9 L22 8 L14 21 L13 15 L3 18 L7 11 Z",
        ether: "M12 1 C13 8 16 11 23 12 C16 13 13 16 12 23 C11 16 8 13 1 12 C8 11 11 8 12 1 Z"
    })
    Shape {
        width: 24; height: 24
        scale: root.width / 24; transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillColor: root.tone; PathSvg { path: root.paths[root.kind] || root.paths.physical } }
    }
}
