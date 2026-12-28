pragma Singleton
import QtQuick
import Quickshell
import inir.modules.common

// Where the M3 bar stands and which way its desktop lies: one answer for the bar, its modules and their popups.
Singleton {
    id: root

    readonly property bool vertical: Config.options?.material?.bar?.vertical ?? false
    readonly property bool far: Config.options?.material?.bar?.bottom ?? false
    readonly property string edge: root.vertical ? (root.far ? "right" : "left") : (root.far ? "bottom" : "top")
    // The side of a module its popups open on.
    readonly property int inward: root.vertical ? (root.far ? Edges.Left : Edges.Right) : (root.far ? Edges.Top : Edges.Bottom)
    readonly property int popupOrigin: root.vertical ? (root.far ? Item.Right : Item.Left) : (root.far ? Item.Bottom : Item.Top)

    readonly property int cornerStyle: Config.options?.material?.bar?.m3?.cornerStyle ?? 3
    readonly property real gapsOut: Config.options?.material?.bar?.m3?.gapsOut ?? 5
    readonly property real groupThickness: root.vertical
        ? Appearance.sizes.baseVerticalBarWidth - (root.cornerStyle === 3 ? 6 : 0) : Appearance.sizes.baseBarHeight
    readonly property real thickness: !root.vertical ? Appearance.sizes.barHeight
        : root.groupThickness + (root.cornerStyle === 1 ? root.gapsOut * 2 : 0)
    readonly property real exclusiveZone: root.groupThickness + (root.cornerStyle === 1 ? root.gapsOut : 0)
        + (root.cornerStyle === 2 ? -6 : 0)
}
