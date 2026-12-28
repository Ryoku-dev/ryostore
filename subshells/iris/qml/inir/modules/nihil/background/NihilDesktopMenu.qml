pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// The desktop's right-click menu under NiHiL, handed to the shared Background as its part `desktopMenu`: dense glass
// at the pointer. On the desktop it offers Settings, the wallpaper and arranging; while arranging, the grid and Done.
Item {
    id: root

    property Item anchorItem: null
    property string screenName: ""
    property string wallpaperPath: ""
    property bool open: false
    property point at: Qt.point(0, 0)

    readonly property int gridSize: Config.getNestedValue("background.widgets.editGrid.size", 32)
    readonly property bool gridSnap: Config.getNestedValue("background.widgets.editGrid.snap", true)
    readonly property var rows: GlobalStates.widgetEditMode ? [
        { icon: "grid", label: Translation.tr("Snap to grid"), on: root.gridSnap, keep: true,
            run: () => Config.setNestedValue("background.widgets.editGrid.snap", !root.gridSnap) },
        { icon: "apps", label: Translation.tr("Grid size"), detail: root.gridSize + " px", keep: true,
            run: () => {
                const sizes = [16, 32, 48, 64]
                Config.setNestedValue("background.widgets.editGrid.size", sizes[(sizes.indexOf(root.gridSize) + 1) % sizes.length])
            } },
        { icon: "tune", label: Translation.tr("Widget settings"),
            run: () => { GlobalStates.setWidgetEditMode(false); GlobalStates.openSettingsAt("widgets") } },
        { line: true },
        { icon: "check", label: Translation.tr("Done"), run: () => GlobalStates.setWidgetEditMode(false) }
    ] : [
        { icon: "image", label: Translation.tr("Change wallpaper"), run: () => { GlobalStates.wallpaperSelectorOpen = true } },
        { icon: "widgets", label: Translation.tr("Edit widgets"), run: () => GlobalStates.setWidgetEditMode(true) },
        { line: true },
        { icon: "tune", label: Translation.tr("Settings"), run: () => GlobalStates.openSettingsPage(0) }
    ]

    function requestOpen(): void {
        const p = root.anchorItem ? root.anchorItem.mapToItem(null, 0, 0) : Qt.point(0, 0)
        root.at = p
        root.open = true
    }

    // Loaded from its opening until it has folded away.
    property bool held: false
    onOpenChanged: {
        if (root.open) {
            release.stop()
            root.held = true
        } else {
            release.restart()
        }
    }
    Timer { id: release; interval: NihilStyle.durationRecede + 60; onTriggered: root.held = false }

    LazyLoader {
        active: root.open || root.held

        NPopup {
            id: popup
            open: root.open
            screen: Quickshell.screens.find(s => s.name === root.screenName) ?? Quickshell.screens[0]
            namespace: "nihil-desktop-menu"
            blurPieces: [card.region]
            onDismissed: root.open = false
            // It grows out of the click.
            origin: Qt.point(NihilStyle.clamp(root.at.x, card.x, card.x + card.width), NihilStyle.clamp(root.at.y, card.y, card.y + card.height))

            NGlass {
                id: card
                width: NihilStyle.s(232)
                height: column.implicitHeight + NihilStyle.s(12)
                radius: NihilStyle.radiusCard
                tint: NihilStyle.menuBackground
                followPointer: true
                x: NihilStyle.clamp(root.at.x, NihilStyle.screenMargin, popup.width - width - NihilStyle.screenMargin)
                y: root.at.y + height + NihilStyle.screenMargin <= popup.height ? root.at.y : Math.max(NihilStyle.screenMargin, root.at.y - height)
                MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

                Column {
                    id: column
                    x: NihilStyle.s(6)
                    y: NihilStyle.s(6)
                    width: parent.width - NihilStyle.s(12)
                    Repeater {
                        model: root.rows
                        delegate: Loader {
                            id: slot
                            required property var modelData
                            width: column.width
                            sourceComponent: slot.modelData.line ? lineRow : keyRow
                            Component {
                                id: lineRow
                                Item {
                                    height: NihilStyle.s(9)
                                    Rectangle { anchors.centerIn: parent; width: parent.width - NihilStyle.s(16); height: 1; color: NihilStyle.border }
                                }
                            }
                            Component {
                                id: keyRow
                                NButton {
                                    id: key
                                    height: NihilStyle.s(34)
                                    tone: "transparent"
                                    Accessible.name: slot.modelData.label
                                    onClicked: {
                                        slot.modelData.run()
                                        if (!slot.modelData.keep) root.open = false
                                    }
                                    NIcon {
                                        x: NihilStyle.s(10)
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: slot.modelData.icon
                                        size: NihilStyle.s(16)
                                    }
                                    NText {
                                        x: NihilStyle.s(36)
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - x - NihilStyle.s(40)
                                        elide: Text.ElideRight
                                        text: slot.modelData.label
                                    }
                                    NText {
                                        anchors.right: parent.right
                                        anchors.rightMargin: NihilStyle.s(10)
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: text.length > 0
                                        text: slot.modelData.detail ?? ""
                                        color: NihilStyle.textSecondary
                                        font.pixelSize: NihilStyle.textSmall
                                    }
                                    NIcon {
                                        anchors.right: parent.right
                                        anchors.rightMargin: NihilStyle.s(10)
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: slot.modelData.on === true
                                        text: "check"
                                        size: NihilStyle.s(15)
                                        color: NihilStyle.accent
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
