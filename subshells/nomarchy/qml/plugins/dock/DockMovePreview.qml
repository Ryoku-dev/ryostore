import QtQuick 6.11
import Quickshell
import Quickshell.Wayland
import nomarchy.Commons
import nomarchy.Commons as Commons
import nomarchy.Ui
import "DockModel.js" as DockModel

// Where the dock would land while it is dragged by its apps button: an
// outline of it on the nearest edge, jumping between edges as the pointer
// does. The dock itself does not move until the drop, so without this the
// drag shows nothing until it is over. Mapped only for the drag, covering the
// screen and letting every click through.
//
// Ryoku: laid out in the space other surfaces such as the bar leave free,
// rather than over the whole screen less what Hyprland lists as reserved, so
// the outline keeps clear of that space by itself, as the dock does.
PanelWindow {
  id: preview

  property var dock: null
  // The screen this preview is for. Its own `screen` settles as the window
  // maps, so reading that to decide whether to map loops back on itself.
  property var showOn: null

  readonly property string edge: dock && dock.moveScreen === showOn ? dock.moveEdge : ""
  readonly property bool vertical: edge === "left" || edge === "right"

  visible: !!dock && (dock.moveScreen === showOn || dock.probeScreen === showOn)
  color: "transparent"
  WlrLayershell.namespace: "omarchy-dock-preview"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: 0
  mask: Region {}

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  CornerRectangle {
    readonly property real gap: Style.spacing.xs
    // As many slots as the dock has, as large as they fit along this edge.
    readonly property int slots: preview.dock ? preview.dock.itemModel.count + 1 : 1
    readonly property real room: (preview.vertical ? preview.height : preview.width) - gap * 2
    readonly property int thickness: DockModel.slotSize(preview.dock ? preview.dock.moveSlotSize : 0, room, slots)

    visible: preview.edge !== ""
    x: preview.edge === "left" ? gap
      : preview.edge === "right" ? preview.width - gap - width
      : Math.round((preview.width - width) / 2)
    y: preview.edge === "top" ? gap
      : preview.edge === "bottom" ? preview.height - gap - height
      : Math.round((preview.height - height) / 2)
    width: preview.vertical ? thickness : thickness * slots
    height: preview.vertical ? thickness * slots : thickness
    radius: Style.cornerRadius
    color: Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.18)
    border.color: Commons.Color.accent
    border.width: Style.normalBorderWidth
  }
}
