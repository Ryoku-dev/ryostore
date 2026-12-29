import QtQuick

// A quick toggle: the icon in a medallion (Sigil) over its label, no tile.
// On, the medallion's ring fills with flowing gold light, its scale turns
// and the label goes pale yellow over a short thread of light. Turning on
// also throws sparks and pops the icon; every press leaves a ripple.
Item {
    id: root

    property string icon: ""
    property string text: ""
    property bool on: false
    property bool usable: true

    signal clicked

    implicitWidth: 112
    implicitHeight: 78
    opacity: root.usable ? 1 : 0.45
    scale: mouse.pressed ? 0.96 : 1
    activeFocusOnTab: root.usable
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.text
    Accessible.checked: root.on
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Behavior on scale {
        NumberAnimation {
            duration: Theme.t100
            easing.type: Easing.OutCubic
        }
    }

    onOnChanged: {
        if (!root.on || Theme.k <= 0)
            return;
        sparks.burst();
        pop.restart();
    }

    Rectangle {
        visible: root.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        color: "transparent"
        border.width: 1
        border.color: Theme.khaki
    }

    Sigil {
        id: glyph
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8
        radius: 19
        icon: root.icon
        iconSize: 19
        lit: root.on
        hot: mouse.containsMouse || root.activeFocus
    }

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 56
        width: Math.min(implicitWidth, root.width - 8)
        horizontalAlignment: Text.AlignHCenter
        text: root.text
        font.pixelSize: 12
        weight: Font.Medium
        color: root.on || mouse.containsMouse ? Theme.select : Theme.text1

        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    // The thread of light under a lit label.
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - 3
        width: root.on ? Math.min(54, root.width * 0.5) : 0
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 0.5
                color: Theme.select
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
        }
    }

    Sparks {
        id: sparks
        x: root.width / 2
        y: 27
        spread: 30
        spark: 6
        flareSize: 18
    }

    Ripple {
        id: ripple
        size: 70
        color: Theme.khaki
    }

    SequentialAnimation {
        id: pop

        NumberAnimation {
            property: "scale"
            target: glyph
            from: 0.82
            to: 1.12
            duration: Math.max(1, Theme.t200)
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            property: "scale"
            target: glyph
            from: 1.12
            to: 1
            duration: Math.max(1, Theme.t200)
            easing.type: Easing.InOutQuad
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.usable
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            ripple.burst(mouse.x, mouse.y);
            root.clicked();
        }
    }
}
