pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// How windows or desktops are laid out to pick from, as the switcher and Task View place them: the same picture stands
// for each window, the one about to be taken wears the accent.
Item {
    id: root

    /// The switcher's "thumbnails", "cards", "compact", "list", "skew", "none"; Task View's "carousel", "centered".
    property string layout: "thumbnails"
    readonly property real u: root.width / 100
    readonly property bool desks: ["carousel", "centered"].includes(root.layout)

    component Plate: Rectangle {
        radius: Lattice.s(5)
        color: Qt.alpha(Lattice.panel, 0.94)
        border.width: 1
        border.color: Lattice.strokeSurface
    }
    component View: Rectangle {
        id: view
        property bool on: false
        property bool worded: false
        radius: Lattice.s(3)
        color: view.on ? Lattice.accent : Lattice.strong
        Image {
            anchors.fill: parent
            anchors.margins: view.on ? Lattice.s(2) : 0
            source: Wallpapers.effectiveWallpaperUrl
            sourceSize.width: 200
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
    component Words: Rectangle {
        height: Lattice.s(3)
        radius: height / 2
        color: Lattice.textSecondary
    }

    Rectangle {
        anchors.fill: parent
        color: Lattice.smoke
        opacity: root.layout === "none" ? 0 : 1
    }

    Plate {
        visible: root.layout === "thumbnails"
        anchors.centerIn: parent
        width: 84 * root.u
        height: 34 * root.u
        Row {
            anchors.centerIn: parent
            spacing: 3 * root.u
            Repeater {
                model: root.layout === "thumbnails" ? 3 : 0
                Column {
                    id: thumb
                    required property int index
                    spacing: 2 * root.u
                    Words { width: 14 * root.u }
                    View { width: 24 * root.u; height: 17 * root.u; on: thumb.index === 1 }
                }
            }
        }
    }
    Plate {
        visible: root.layout === "cards"
        anchors.centerIn: parent
        width: 78 * root.u
        height: 46 * root.u
        Grid {
            anchors.centerIn: parent
            columns: 3
            spacing: 3 * root.u
            Repeater {
                model: root.layout === "cards" ? 6 : 0
                Rectangle {
                    id: card
                    required property int index
                    width: 21 * root.u
                    height: 18 * root.u
                    radius: Lattice.s(3)
                    color: card.index === 1 ? Lattice.accentQuietHover : Lattice.layer
                    border.width: card.index === 1 ? 1 : 0
                    border.color: Lattice.accent
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 4 * root.u
                        width: 7 * root.u
                        height: width
                        radius: Lattice.s(2)
                        color: card.index === 1 ? Lattice.accent : Lattice.strong
                    }
                    Words { anchors.horizontalCenter: parent.horizontalCenter; y: 14 * root.u; width: 11 * root.u }
                }
            }
        }
    }
    Plate {
        visible: root.layout === "compact"
        anchors.centerIn: parent
        width: 62 * root.u
        height: 17 * root.u
        Row {
            anchors.centerIn: parent
            spacing: 4 * root.u
            Repeater {
                model: root.layout === "compact" ? 4 : 0
                Rectangle {
                    required property int index
                    width: 10 * root.u
                    height: width
                    radius: Lattice.s(3)
                    color: index === 1 ? Lattice.accent : Lattice.strong
                }
            }
        }
    }
    Plate {
        visible: root.layout === "list"
        anchors.centerIn: parent
        width: 52 * root.u
        height: 46 * root.u
        Column {
            anchors.centerIn: parent
            spacing: 2 * root.u
            Repeater {
                model: root.layout === "list" ? 4 : 0
                Rectangle {
                    id: line
                    required property int index
                    width: 46 * root.u
                    height: 9 * root.u
                    radius: Lattice.s(2)
                    color: line.index === 1 ? Lattice.accentQuietHover : "transparent"
                    Rectangle {
                        x: 2 * root.u
                        anchors.verticalCenter: parent.verticalCenter
                        width: 5 * root.u
                        height: width
                        radius: Lattice.s(1)
                        color: line.index === 1 ? Lattice.accent : Lattice.strong
                    }
                    Words { x: 10 * root.u; anchors.verticalCenter: parent.verticalCenter; width: (line.index % 2 ? 22 : 28) * root.u }
                }
            }
        }
    }
    Row {
        visible: root.layout === "skew"
        anchors.centerIn: parent
        spacing: 2 * root.u
        Repeater {
            model: root.layout === "skew" ? 5 : 0
            View {
                required property int index
                width: (index === 2 ? 34 : 9) * root.u
                height: 38 * root.u
                radius: 0
                on: index === 2
                antialiasing: true
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.18, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
            }
        }
    }
    // Task View: every desktop the same size, or the one in front larger than its neighbours.
    Row {
        visible: root.desks
        anchors.centerIn: parent
        spacing: 4 * root.u
        Repeater {
            model: root.desks ? 3 : 0
            View {
                required property int index
                readonly property bool front: index === 1
                anchors.verticalCenter: parent?.verticalCenter
                width: (root.layout === "centered" ? (front ? 46 : 22) : 32) * root.u
                height: width * 0.6
                on: front
            }
        }
    }
}
