import QtQuick

// Its parent's room at the interface's size (Settings → Appearance): the
// children lay themselves out in `width` × `height` and come out `zoom`
// times as large.
Item {
    id: root

    readonly property real zoom: Theme.zoom

    width: (root.parent?.width ?? 0) / root.zoom
    height: (root.parent?.height ?? 0) / root.zoom
    scale: root.zoom
    transformOrigin: Item.TopLeft
}
