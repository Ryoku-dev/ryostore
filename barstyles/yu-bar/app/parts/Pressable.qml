import QtQuick

// Anything that is clicked: pointer, Tab, Space and Enter, with a focus ring.
Item {
    id: root

    property var look
    property bool armed: true
    property real ringRadius: look.cardRadius
    property real ringCut: look.cardCut
    readonly property bool hovered: area.containsMouse && root.armed
    readonly property bool down: area.pressed && area.containsMouse && root.armed

    signal act()

    activeFocusOnTab: root.armed
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Space && event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
            return;
        event.accepted = true;
        if (root.armed && !event.isAutoRepeat)
            root.act();
    }

    Plate {
        anchors.fill: parent
        anchors.margins: -3
        z: 2
        visible: root.activeFocus
        look: root.look
        corner: root.ringRadius + 3
        facet: root.ringCut
        stroke: root.look.accentText
        line: 2
    }
    MouseArea {
        id: area
        anchors.fill: parent
        z: 1
        hoverEnabled: true
        enabled: root.armed
        cursorShape: Qt.PointingHandCursor
        onClicked: root.act()
    }
}
