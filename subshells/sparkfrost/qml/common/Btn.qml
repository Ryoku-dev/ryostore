import QtQuick

// Text button: a capsule inside a second, thinner outline with a tick and a
// diamond at each end, as on the game's confirm buttons. Under the pointer
// the outline opens out and turns gold. Primary is off-white, dark text.
Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property bool primary: false
    property bool selected: false
    property bool enabledState: true
    property int size: 32
    // The widest it may be; a longer text ends in dots. 0 = as long as it is.
    property real most: 0
    readonly property real sides: root.size >= 40 ? 40 : 24
    // The diamonds at the two ends; off where buttons stand side by side.
    property bool ends: true

    signal clicked

    implicitHeight: root.size
    implicitWidth: row.implicitWidth + root.sides
    radius: height / 2
    opacity: root.enabledState ? 1 : 0.5
    color: {
        if (root.primary)
            return mouse.pressed ? (Theme.light ? "#39444d" : "#d9dce4") : (mouse.containsMouse ? (Theme.light ? "#000000" : "#ffffff") : Theme.text1);
        if (root.selected)
            return Theme.alpha(Theme.text1, 0.12);
        return mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.alpha(Theme.raised, 1) : Theme.alpha(Theme.raised, 0.85));
    }
    border.width: root.activeFocus ? 2 : 1
    border.color: root.activeFocus ? Theme.accent : (root.primary ? "transparent" : (root.selected ? Theme.khaki : (mouse.containsMouse ? Theme.gold : Theme.hairlineStrong)))
    scale: mouse.pressed ? 0.97 : 1

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Keys.onReturnPressed: if (root.enabledState)
        root.clicked()
    Keys.onSpacePressed: if (root.enabledState)
        root.clicked()

    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.fast
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
    }

    Rectangle {
        id: outline
        readonly property bool hot: mouse.containsMouse || root.activeFocus
        property real gap: outline.hot ? 4 : 2.5
        anchors.fill: parent
        anchors.margins: -outline.gap
        radius: height / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(outline.hot ? Theme.select : Theme.gold, outline.hot ? 0.75 : 0.28)
        Behavior on gap {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on border.color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
        Repeater {
            model: root.ends ? 2 : 0
            delegate: Rectangle {
                id: bead
                required property int index
                x: (bead.index === 0 ? 0 : outline.width) - 2.5
                y: outline.height / 2 - 2.5
                width: 5
                height: 5
                rotation: outline.hot ? 225 : 45
                antialiasing: true
                color: outline.hot ? Theme.select : Theme.gold
                Behavior on rotation {
                    NumberAnimation {
                        duration: Theme.t300
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.s2

        Icon {
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 16
            color: root.primary ? Theme.textOnAccent : Theme.text1
        }
        Txt {
            id: words
            anchors.verticalCenter: parent.verticalCenter
            width: root.most > 0 ? Math.min(words.implicitWidth, root.most - root.sides - (root.icon !== "" ? 16 + row.spacing : 0)) : words.implicitWidth
            text: root.text
            weight: root.primary ? Font.Medium : Font.Normal
            font.pixelSize: root.size >= 40 ? Theme.fsBody : Theme.fsMeta
            color: root.primary ? Theme.textOnAccent : (root.selected ? Theme.text1 : Theme.text1)
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabledState
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
