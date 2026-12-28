import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import inir.modules.waffle.looks

// A Waffle window near its corner, for a choice of scheme, material or accent: the pane as that choice makes it, with a
// line of words, a key and the taskbar under it.
Item {
    id: root

    property bool light: !Lattice.dark
    property string material: Lattice.material
    property color accent: Lattice.accent
    /// The picture behind, asked for only by the panes that let it through.
    property Item behind: null

    readonly property bool mica: root.behind !== null && root.material === "mica"
    readonly property bool acrylic: root.behind !== null && root.material === "acrylic"
    readonly property color sheet: root.light ? Lattice.tone(Lattice.seed, 0.96) : Lattice.neutral(0.135, 1)
    readonly property color ink: root.light ? "#1A1A1A" : "#FFFFFF" // literal: the words of the scheme drawn, not of the one worn
    readonly property int edge: Math.round(root.width * 0.13)

    ClippingRectangle {
        id: pane
        x: root.edge
        y: Math.round(root.height * 0.2)
        width: root.width
        height: root.height
        radius: Lattice.s(8)
        color: root.sheet
        Loader {
            x: -pane.x
            y: -pane.y
            width: root.width
            height: root.height
            active: root.mica || root.acrylic
            sourceComponent: MultiEffect {
                source: root.behind
                blurEnabled: true
                blurMax: root.mica ? 64 : 32
                blur: 1
                blurMultiplier: root.mica ? 1.6 : 0.4
                autoPaddingEnabled: false
            }
        }
        // Mica lets the picture's colour through, acrylic its shapes as well.
        Rectangle {
            visible: root.mica || root.acrylic
            anchors.fill: parent
            color: Qt.alpha(root.sheet, root.mica ? 0.78 : 0.5)
        }
        Rectangle {
            x: Lattice.s(12)
            y: Lattice.s(12)
            width: Math.round(root.width * 0.34)
            height: Lattice.s(5)
            radius: height / 2
            color: Qt.alpha(root.ink, 0.86)
        }
        Rectangle {
            x: Lattice.s(12)
            y: Lattice.s(23)
            width: Math.round(root.width * 0.54)
            height: Lattice.s(3)
            radius: height / 2
            color: Qt.alpha(root.ink, 0.4)
        }
        Row {
            x: Lattice.s(12)
            y: Lattice.s(34)
            spacing: Lattice.s(6)
            Rectangle { width: Lattice.s(34); height: Lattice.s(13); radius: Lattice.s(3); color: root.accent }
            Rectangle {
                width: Lattice.s(26)
                height: Lattice.s(13)
                radius: height / 2
                color: root.accent
                Rectangle {
                    anchors { right: parent.right; rightMargin: Lattice.s(3); verticalCenter: parent.verticalCenter }
                    width: Lattice.s(7)
                    height: width
                    radius: width / 2
                    color: Lattice.on(root.accent)
                }
            }
        }
    }
    Rectangle {
        x: pane.x
        y: pane.y
        width: pane.width
        height: pane.height
        radius: pane.radius
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(root.ink, 0.16)
    }
}
