pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir.services
import inir.modules.common.functions
import inir.modules.waffle.looks

// Every family installed, each as it looks: press one to wear it. The number on its corner is its turn on the switch
// shortcut; pressed, the family leaves that round or joins it at the end. The arrows walk them, Enter wears, Space numbers.
ColumnLayout {
    id: row
    readonly property var families: Plugins.families
    readonly property int gap: Lattice.space2
    readonly property int fit: Math.max(1, Math.floor((row.width + row.gap) / (Lattice.s(100) + row.gap)))
    readonly property int across: Math.max(1, Math.ceil(row.families.length / Math.ceil(row.families.length / row.fit)))
    property int at: Math.max(0, row.families.indexOf(Plugins.active)) // Ryoku: the family the last line describes
    function wear(id: string): void { if (id !== Plugins.active) ShellExec.ipc("panelFamily", "set", [id]) }

    Layout.fillWidth: true
    spacing: Lattice.space3

    Grid {
        id: shelf
        Layout.fillWidth: true
        columns: row.across
        spacing: row.gap

        Repeater {
            id: tiles
            model: row.families
            delegate: Item {
                id: tile
                required property string modelData
                required property int index
                readonly property bool worn: Plugins.active === tile.modelData
                readonly property int turn: Plugins.cycle.indexOf(tile.modelData) + 1
                function walk(by: int): bool {
                    const next = tiles.itemAt(tile.index + by)
                    next?.forceActiveFocus(Qt.TabFocusReason)
                    return Boolean(next)
                }

                width: Math.floor((row.width - row.gap * (row.across - 1)) / row.across)
                height: stage.y + stage.height + name.implicitHeight + 2 * Lattice.space3
                activeFocusOnTab: activeFocus || tile.worn
                onActiveFocusChanged: if (activeFocus) row.at = tile.index // Ryoku
                Keys.onLeftPressed: tile.walk(-1)
                Keys.onRightPressed: tile.walk(1)
                Keys.onUpPressed: event => event.accepted = tile.walk(-row.across)
                Keys.onDownPressed: event => event.accepted = tile.walk(row.across)
                Keys.onReturnPressed: row.wear(tile.modelData)
                Keys.onEnterPressed: row.wear(tile.modelData)
                Keys.onSpacePressed: Plugins.toggleInCycle(tile.modelData)
                Accessible.role: Accessible.RadioButton
                Accessible.name: Plugins.nameOf(tile.modelData)
                Accessible.description: tile.turn > 0 ? String(tile.turn) : ""
                Accessible.checked: tile.worn
                Accessible.onPressAction: row.wear(tile.modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: Lattice.radiusCard
                    color: pointer.pressed ? Looks.settings.cardPressed : pointer.hovered ? Looks.settings.cardHover : Looks.settings.card
                    border.width: tile.worn ? 2 : 1
                    border.color: tile.worn ? Lattice.accent : Lattice.strokeCard
                    Behavior on color { animation: ColorAnimation { duration: Lattice.brisk } }
                }
                ClippingRectangle {
                    id: stage
                    x: Lattice.space2
                    y: x
                    width: tile.width - 2 * x
                    height: Math.round(width * 0.625)
                    radius: Lattice.radiusControl
                    color: Lattice.layer
                    Image {
                        anchors.fill: parent
                        source: Plugins.picture(tile.modelData)
                        sourceSize.width: 480
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        mipmap: true
                    }
                }
                LText {
                    id: name
                    x: Lattice.space4
                    y: stage.y + stage.height + Lattice.space3
                    width: tile.width - 2 * x
                    text: Plugins.nameOf(tile.modelData)
                    font.weight: tile.worn ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                }
                WFocusVisual { shown: tile.activeFocus; radius: Lattice.radiusCard; margin: 0 }
                LPointer {
                    id: pointer
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.wear(tile.modelData)
                    onHoveredChanged: if (hovered) row.at = tile.index // Ryoku
                }
                // Its turn; a plus while the shortcut passes it by.
                LPointer {
                    id: number
                    anchors.right: stage.right
                    y: stage.y
                    width: Lattice.s(32)
                    height: width
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Plugins.toggleInCycle(tile.modelData)
                    Rectangle {
                        anchors.centerIn: parent
                        width: Lattice.s(22)
                        height: width
                        radius: width / 2
                        color: tile.turn > 0 ? Lattice.accent : Looks.settings.card
                        border.width: tile.turn > 0 ? 0 : 1
                        border.color: Lattice.strokeCard
                        opacity: number.held ? 0.8 : 1
                        LText {
                            visible: tile.turn > 0
                            anchors.centerIn: parent
                            text: String(tile.turn)
                            kind: "caption"
                            font.weight: Font.DemiBold
                            color: Lattice.accentInk
                        }
                        LIcon {
                            visible: tile.turn === 0
                            anchors.centerIn: parent
                            name: "add"
                            size: Lattice.s(12)
                        }
                    }
                }
            }
        }
    }
    LText {
        Layout.fillWidth: true
        text: Translation.tr(Plugins.taglineOf(row.families[row.at])) + "\n" + Translation.tr("Press a family to wear it. The number is its turn on the switch shortcut: press it to take the family out or put it back.")
        kind: "caption"
        color: Lattice.textSecondary
        wrapMode: Text.WordWrap
    }
}
