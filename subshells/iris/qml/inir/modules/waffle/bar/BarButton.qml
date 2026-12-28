import QtQuick
import QtQuick.Layouts
import inir.modules.waffle.looks

Item {
    id: root

    property bool checked: false
    property string tip: ""
    property bool tipWhen: true
    property real contentWidth: 0
    property real padding: Lattice.space3
    property bool squeeze: false
    property color fill: root.held ? Lattice.subtlePressed : root.checked ? Lattice.selected : root.hovered ? Lattice.subtleHover : "transparent"
    readonly property bool hovered: pointer.hovered
    readonly property bool held: pointer.held
    readonly property alias pointer: pointer
    default property alias content: face.data
    signal clicked()
    signal contextRequested()
    signal middleClicked()

    Layout.fillHeight: true
    implicitWidth: Math.max(Lattice.s(44), root.contentWidth + root.padding * 2)
    implicitHeight: Lattice.barHeight
    Accessible.role: Accessible.Button
    Accessible.name: root.tip
    Accessible.onPressAction: root.clicked()

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Lattice.space2
        anchors.bottomMargin: Lattice.space2
        radius: Lattice.radiusControl
        color: root.fill
        Behavior on color { ColorAnimation { duration: Lattice.quick } }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.RightButton) root.contextRequested()
            else if (event.button === Qt.MiddleButton) root.middleClicked()
            else root.clicked()
        }
    }

    Item {
        id: face
        anchors.fill: parent
        opacity: root.held ? 0.72 : 1
        scale: root.squeeze && root.held && Lattice.motion ? 0.84 : 1
        Behavior on opacity { NumberAnimation { duration: Lattice.quick } }
        Behavior on scale { NumberAnimation { duration: Lattice.quick; easing.type: Easing.OutCubic } }
    }

    BarToolTip {
        text: root.tip
        when: root.tipWhen && !root.held
    }
}
