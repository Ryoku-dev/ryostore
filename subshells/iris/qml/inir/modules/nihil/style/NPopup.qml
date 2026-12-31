pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services

// A NiHiL panel's window: the focused screen, clear, its glass set in it by the panel. A click on nothing or Escape
// emits `dismissed`. Put the glass's `region` in `blurPieces` so the compositor blurs behind it.
// It grows out of `origin` (the click that opened a menu; the middle for a sheet) on NFold's motion, and stays up
// while it folds away: its holder keeps it loaded while `fold.shown`.
PanelWindow {
    id: root

    required property bool open
    property string namespace: "nihil"
    property bool keyboardEnabled: true
    property list<Region> blurPieces
    property point origin: Qt.point(root.width / 2, root.height / 2)
    // The size it grows from.
    property real from: 0.94
    readonly property alias fold: fold
    readonly property real shown: fold.value
    default property alias content: stage.data
    signal dismissed()

    screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
    visible: fold.shown
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:" + root.namespace
    WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen ? WlrKeyboardFocus.None : root.open && root.keyboardEnabled ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }

    // A blur cannot fade: it comes once the glass mostly covers it and leaves before the glass is gone. The pieces follow
    // the glass as it grows (a Region follows the scale of every item above it).
    BackgroundEffect.blurRegion: CompositorService.blurRegions && NihilStyle.nativeBlurAvailable && fold.blurs ? zone : null
    Region { id: zone; regions: root.blurPieces }

    NFold { id: fold; open: root.open; from: root.from }

    MouseArea {
        anchors.fill: parent
        enabled: root.open
        onClicked: root.dismissed()
    }

    // Scaled about the origin: a pivot there, the stage laid back over the window inside it.
    Item {
        id: pivot
        x: root.origin.x
        y: root.origin.y
        transformOrigin: Item.TopLeft
        scale: fold.grow
        opacity: fold.fade

        Item {
            id: stage
            x: -root.origin.x
            y: -root.origin.y
            width: root.width
            height: root.height
            focus: root.open
            enabled: root.open
            Keys.onEscapePressed: root.dismissed()
        }
    }
}
