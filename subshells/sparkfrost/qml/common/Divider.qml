import QtQuick

// A hairline between two parts of a panel.
Item {
    property color color: Theme.text2

    implicitWidth: 100
    implicitHeight: 7

    Rectangle {
        y: 3
        width: parent.width
        height: 1
        color: Theme.alpha(parent.color, 0.22)
    }
}
