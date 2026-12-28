pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import inir
import inir.modules.common
import inir.modules.shared.background.edit
import inir.modules.waffle.looks
import inir.modules.waffle.widgets.fluent
import inir.services

Item {
    id: root

    required property var screenData
    required property real presentation
    property real topInset: 0
    required property var canvas
    property bool libraryOpen: width >= Lattice.s(720)
    readonly property bool compact: width < Lattice.s(760)
    readonly property bool searching: shelf.searching
        || (root.Window.window?.activeFocusItem?.cursorPosition !== undefined)
    Component.onCompleted: {
        DesktopEditStage.setHost(root.outputName, true)
        DesktopEditStage.setSheetHost(root.outputName, true)
    }
    function toggleGrid(): void {
        Config.setNestedValue("background.widgets.editGrid.snap", !(Config.options?.background?.widgets?.editGrid?.snap ?? true))
    }
    function focusSearch(): void { root.libraryOpen = true; shelf.focusSearch() }
    property real shelfProgress: libraryOpen ? 1 : 0
    Behavior on shelfProgress { NumberAnimation { duration: Lattice.calm; easing.type: Easing.OutCubic } }
    readonly property real reserveRight: (shelf.width + Lattice.space4) * shelfProgress
    onReserveRightChanged: DesktopEditStage.setAside(outputName, 0, reserveRight)
    Component.onDestruction: {
        DesktopEditStage.setAside(outputName, 0, 0)
        DesktopEditStage.setSheetHost(outputName, false)
        DesktopEditStage.setHost(outputName, false)
    }
    function handleEscape(): bool {
        if (shelf.inspected !== null) { shelf.inspected.closeQuickControls(); return true }
        if (shelf.searching) { shelf.escapeSearch(); return true }
        if (GlobalStates.selectedDesktopWidget.length) { GlobalStates.clearDesktopWidgetSelection(); return true }
        if (root.libraryOpen) { root.libraryOpen = false; return true }
        return false
    }
    Connections {
        target: DesktopEditStage
        function onInspectedChanged(): void {
            if (DesktopEditStage.inspected?.output === root.outputName) root.libraryOpen = true
        }
    }
    readonly property string outputName: root.screenData?.name ?? ""
    readonly property real reserveTop: root.topInset + Lattice.space4 + toolbar.height
        + (wallpapers.visible ? wallpapers.reserveTop : Lattice.space3)

    readonly property real reserveBottom: Lattice.barBottom ? Lattice.barReach + Lattice.space3 : Lattice.space5

    opacity: root.presentation

    readonly property var card: DesktopEditStage.cardFor(root.outputName, root.width, root.height)
    component Outfit: Loader {
        id: outfit
        property var entry: null
        readonly property Item widget: outfit.entry?.output === root.outputName ? outfit.entry.widget : null
        active: outfit.widget !== null && GlobalStates.widgetEditMode
        x: root.card.x + (outfit.widget?.x ?? 0) * root.card.s
        y: root.card.y + (outfit.widget?.y ?? 0) * root.card.s
        width: (outfit.widget?.width ?? 0) * root.card.s
        height: (outfit.widget?.height ?? 0) * root.card.s
        sourceComponent: WaffleWidgetOutfit {
            overlay: true
            widget: outfit.widget
            width: outfit.width
            height: outfit.height
            room: Qt.rect(0, root.reserveTop, Math.max(0, root.width - root.reserveRight),
                Math.max(0, root.height - root.reserveTop - root.reserveBottom))
        }
    }
    Outfit {
        entry: DesktopEditStage.pointed?.widget !== DesktopEditStage.chosen?.widget ? DesktopEditStage.pointed : null
    }
    Outfit {
        entry: DesktopEditStage.chosen
    }

    LSurface {
        id: toolbar
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.topInset + Lattice.space4 - (1 - root.presentation) * height
        width: Math.min(root.width - Lattice.space5 * 2, actions.implicitWidth + Lattice.space5)
        height: actions.implicitHeight + Lattice.space4
        level: "sheet"
        elevation: 16
        blurred: false
        radius: Lattice.radiusPanel

        RowLayout {
            id: actions
            anchors.centerIn: parent
            spacing: Lattice.space2

            LButton {
                text: root.compact ? "" : Translation.tr("Widgets")
                tip: Translation.tr("Widgets")
                icon: "board"
                checkable: true
                checked: root.libraryOpen
                onClicked: root.libraryOpen = !root.libraryOpen
            }
            LButton {
                kind: "subtle"
                icon: "arrow-undo"
                tip: Translation.tr("Undo")
                enabled: DesktopEditHistory.canUndo
                onClicked: DesktopEditHistory.undo()
            }
            LButton {
                kind: "subtle"
                icon: "arrow-redo"
                tip: Translation.tr("Redo")
                enabled: DesktopEditHistory.canRedo
                onClicked: DesktopEditHistory.redo()
            }
            LButton {
                kind: "subtle"
                icon: "grid"
                checkable: true
                checked: Config.options?.background?.widgets?.editGrid?.snap ?? true
                tip: Translation.tr("Snap to grid")
                onClicked: root.toggleGrid()
            }
            LButton {
                kind: "subtle"
                text: root.compact ? "" : Translation.tr("Cancel")
                icon: "dismiss"
                tip: Translation.tr("Cancel")
                onClicked: DesktopEditHistory.cancel()
            }
            LButton {
                text: root.compact ? "" : DesktopEditHistory.exitPending ? Translation.tr("Save") : Translation.tr("Done")
                tip: Translation.tr("Done")
                icon: "checkmark"
                kind: "accent"
                onClicked: DesktopEditHistory.finish()
            }
        }
    }

    EditWallpaperStrip {
        id: wallpapers
        anchors.fill: parent
        anchors.topMargin: root.topInset + Lattice.space4 + toolbar.height
        screenData: root.screenData
        presentation: root.presentation
        density: Lattice.scale
        thumbCorner: Lattice.radiusCard
        durationFor: value => Lattice.ms(value)
        palette: ({
            accent: Lattice.accent,
            inkOnAccent: Lattice.accentInk,
            onMedia: Lattice.text,
            onMediaFill: Lattice.strokeSurface,
            onMediaTertiary: Lattice.strong,
            veil: Lattice.sheet,
            veilStrong: Lattice.flyout
        })
    }

    Item { id: ghostLayer; anchors.fill: parent; z: 50 }

    WaffleWidgetLibrary {
        id: shelf
        anchors.top: toolbar.bottom
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: Lattice.space3
        anchors.rightMargin: Lattice.space4
        anchors.bottomMargin: root.reserveBottom
        width: Math.min(parent.width * 0.44, Lattice.s(366))
        visible: root.shelfProgress > 0
        opacity: root.shelfProgress
        enabled: root.libraryOpen
        canvas: root.canvas
        ghostLayer: ghostLayer
        outputName: root.outputName
        onCloseRequested: root.libraryOpen = false
    }
}
