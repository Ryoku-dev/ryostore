import QtQuick

// A 1 px hairline that ends in small dots, horizontal or vertical.
Item {
    id: root

    property color color: Theme.alpha(Theme.text1, 0.34)
    property bool dotStart: true
    property bool dotEnd: true
    property bool vertical: false

    implicitWidth: root.vertical ? 5 : 40
    implicitHeight: root.vertical ? 40 : 5

    readonly property real length: root.vertical ? root.height : root.width

    Rectangle {
        x: root.vertical ? 2 : (root.dotStart ? 3 : 0)
        y: root.vertical ? (root.dotStart ? 3 : 0) : 2
        width: root.vertical ? 1 : Math.max(0, root.length - (root.dotStart ? 3 : 0) - (root.dotEnd ? 3 : 0))
        height: root.vertical ? Math.max(0, root.length - (root.dotStart ? 3 : 0) - (root.dotEnd ? 3 : 0)) : 1
        color: root.color
    }
    Rectangle {
        visible: root.dotStart
        x: root.vertical ? 0.5 : 0
        y: root.vertical ? 0 : 0.5
        width: 4
        height: 4
        radius: 2
        color: root.color
    }
    Rectangle {
        visible: root.dotEnd
        x: root.vertical ? 0.5 : root.length - 4
        y: root.vertical ? root.length - 4 : 0.5
        width: 4
        height: 4
        radius: 2
        color: root.color
    }
}
