import QtQuick
import Quickshell
import "../../common"
import "../../common/widgets"

// The sort menu: a small white card in the shell's outline + hard-shadow
// style that drops down under the header's Sort chip — six orders, with a
// check beside the active one. Purely a display and a signal: `sortMode` in is
// what's actually active, selected(mode) out is a request; the picker
// decides whether/how to apply it (see WallpaperFace.qml's
// resortWallpapers() for why re-sorting never touches the folder or the
// Refresh dot).
Item {
    id: root

    // This monitor's theme: Theme.of() gives the shell's own unless the monitor has one.
    readonly property var mt: Theme.of(QsWindow.window)

    property string sortMode: "date_desc"
    property var options: []     // [{ mode, label, short }]
    property bool shown: false

    signal selected(string mode)

    readonly property real rowH: 36
    readonly property real headH: 30

    width: 250
    height: headH + options.length * rowH + 12

    visible: opacity > 0.01
    opacity: root.shown ? 1 : 0
    scale: root.shown ? 1 : 0.94
    transformOrigin: Item.Top

    Behavior on opacity { NumberAnimation { duration: 120 } }
    Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

    Rectangle {
        x: mt.shadowOffset
        y: mt.shadowOffset
        width: parent.width
        height: parent.height
        radius: mt.radiusOuter
        color: mt.lineShadow
    }

    Rectangle {
        anchors.fill: parent
        radius: mt.radiusOuter
        color: "#ffffff"
        border.width: mt.borderWidth
        border.color: mt.line
        antialiasing: true

        // eats clicks on the card's own padding
        MouseArea { anchors.fill: parent }

        Text {
            x: 16
            y: 9
            text: "SORT BY"
            color: ScrapbookTheme.inkSoft
            font.family: mt.fontFamily
            font.styleName: mt.fontStyleBold
            font.weight: Font.ExtraBold
            font.pixelSize: 11
            font.letterSpacing: 1.2
        }

        Column {
            x: 6
            y: root.headH
            width: parent.width - 12

            Repeater {
                model: root.options
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool active: modelData.mode === root.sortMode

                    width: parent.width
                    height: root.rowH
                    radius: 8
                    color: rowArea.containsMouse ? mt.colHoverTint : "transparent"

                    MaterialIcon {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        name: "check"
                        size: 20
                        weight: 600
                        color: mt.colBorder
                        visible: row.active
                    }

                    Text {
                        x: 36
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        color: mt.colBorder
                        font.family: mt.fontFamily
                        font.styleName: row.active ? mt.fontStyleBold : ""
                        font.weight: row.active ? Font.ExtraBold : Font.Medium
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected(row.modelData.mode)
                    }
                }
            }
        }
    }
}
