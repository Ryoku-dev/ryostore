import QtQuick 6.11
import QtQuick.Layouts
import Quickshell
import Ryoku.Ui.Singletons
import nomarchy.Commons
import nomarchy.Commons as Commons
import nomarchy.Ui

BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  // Ryoku: workspaces come from the Wm facade. Each bar shows the workspaces
  // of its own output, and all of them when the compositor names no output.
  readonly property string outputName: {
    var window = root.QsWindow.window
    return window && window.screen ? window.screen.name : ""
  }

  readonly property var workspaceRows: {
    var live = Wm.workspaces || []
    var own = live.filter(function(workspace) { return workspace.output !== "" && workspace.output === root.outputName })
    if (own.length > 0) return own
    if (live.length > 0) return live
    var fallback = []
    for (var i = 1; i <= 5; i++)
      fallback.push({ id: String(i), name: String(i), active: false, occupied: false, canActivate: true })
    return fallback
  }

  function focusWorkspace(workspace) {
    if (workspace && workspace.canActivate !== false)
      Wm.focusWorkspace(workspace.id)
  }

  function activeIndex() {
    for (var i = 0; i < root.workspaceRows.length; i++) {
      if (root.workspaceRows[i].active === true) return i
    }
    return -1
  }

  // A wheel notch moves one entry along the row, and a touchpad adds up its
  // smaller deltas until they make a notch's worth.
  property real wheelAccumulator: 0

  function scrollWorkspaces(delta) {
    var wheel = Util.wheelSteps(root.wheelAccumulator, delta)
    root.wheelAccumulator = wheel.remainder
    if (wheel.steps === 0) return

    // Holds at either end rather than wrapping, so a touchpad swipe that runs
    // long stops on the last workspace.
    var rows = root.workspaceRows
    var index = root.activeIndex()
    if (index === -1) return
    var target = Util.clamp(index - wheel.steps, 0, rows.length - 1)
    if (target !== index) root.focusWorkspace(rows[target])
  }

  // The workspace each monitor shows carries its layout: a square tiles and a
  // circle scrolls. Clicking it cycles to the next one where the compositor
  // has tiled layouts.
  function modeGlyph(mode) {
    if (mode === "scrolling") return "󰝥"
    if (mode === "floating") return "󰔶"
    return "󱓻"
  }

  function cycleLayout(workspace) {
    if (Wm.caps.tiledLayout !== true) return
    Wm.setWorkspaceLayout(workspace.name, workspace.layout === "scrolling" ? "dwindle" : "scrolling")
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceRows.length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.workspaceRows

      WidgetButton {
        required property var modelData

        readonly property bool occupied: modelData.occupied === true
        readonly property bool shown: modelData.active === true

        // A theme's own picture for each workspace takes the number's place.
        readonly property string picture: String((shown ? root.setting("imageActive", "") : occupied ? "" : root.setting("imageEmpty", "")) || root.setting("image", ""))
        labelVisible: picture === ""

        Image {
          anchors.centerIn: parent
          visible: parent.picture !== ""
          source: visible ? "file://" + Commons.Color.currentThemePath + "/" + parent.picture : ""
          height: Style.space(root.setting("imageSize", 14))
          width: Style.space(20)
          fillMode: Image.PreserveAspectFit
          mipmap: true
          scale: parent.pressScale
        }

        bar: root.bar
        text: shown ? root.modeGlyph(modelData.layout) : String(modelData.name || modelData.id)
        opacity: occupied || shown || root.setting("imageEmpty", "") !== "" ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : Style.space(20)
        fixedHeight: root.barSize
        enabled: modelData.canActivate !== false
        onPressed: function() {
          if (shown) root.cycleLayout(modelData)
          else root.focusWorkspace(modelData)
        }
        onWheelMoved: function(delta) { root.scrollWorkspaces(delta) }
      }
    }
  }
}
