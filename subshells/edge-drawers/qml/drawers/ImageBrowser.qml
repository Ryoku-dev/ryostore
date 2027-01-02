import QtCore
import QtQuick
import Quickshell
import Quickshell.Wayland
import Lithic
import Ryoku.Ui as Ui

// Ryoku's own image browser, on a surface of its own above everything. A file
// dialog is an ordinary window, which a tiling desktop puts under the desktop
// editor; and the editor's pane takes no clicks beside itself, so it cannot be
// drawn in there.
PanelWindow {
    id: win
    signal picked(string path)
    signal canceled()

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: Lithic.scrim
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "edge-drawers-images"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function pathOf(url) { return decodeURIComponent(url.toString().replace(/^file:\/\//, "")); }

    Ui.PickFile {
        objectName: "picker"
        title: "Choose an image for the tile"
        home: win.pathOf(StandardPaths.writableLocation(StandardPaths.HomeLocation))
        startFolder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
        Component.onCompleted: open()
        onPicked: url => win.picked(win.pathOf(url))
        onCanceled: win.canceled()
    }
}
