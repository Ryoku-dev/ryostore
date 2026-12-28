import QtQuick
import inir.modules.iris.style

// The one that plays, in a list of them: three bars at rest. In Edit Mode it is what is out on the desktop.
Row {
    id: root

    property color color: IrisTone.spark
    property real tall: Math.round(11 * IrisStyle.density)
    readonly property real bar: Math.max(2, Math.round(root.tall * 0.22))
    height: root.tall
    spacing: Math.max(1, Math.round(root.tall * 0.14))
    Repeater {
        model: [0.6, 1, 0.75]
        delegate: Rectangle {
            required property real modelData
            y: root.tall - height
            width: root.bar
            height: Math.round(root.tall * modelData)
            radius: width / 2
            color: root.color
        }
    }
}
