import QtQuick 6.11
import shell.services as Ryoku
import nomarchy.Commons
import nomarchy.Ui

// The Omarchy mark, which opens the menu.
//   label    - a word beside the mark, such as "Start"
//   attached - opens the menu against this button, not in the middle of the screen
//   mark     - "theme" draws the mark from the theme's own bar icons, its longer side
//              `markSize` pixels
BarWidget {
  id: root
  moduleName: "omarchy.menu"

  readonly property string label: vertical ? "" : String(setting("label", ""))

  readonly property bool themeMark: setting("mark", "") === "theme" && Style.bar.iconFamily !== ""

  implicitWidth: label !== "" ? button.width + word.width + Style.space(4) : button.implicitWidth
  implicitHeight: button.implicitHeight

  function press(button) {
    if (!root.bar) return
    if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
    else Ryoku.ShellState.requestSurfaceActive("launcher", root.bar.screen?.name ?? "")
  }

  BarChip {
    anchors.fill: parent
    anchors.margins: Style.space(2)
    visible: root.label !== ""
    ink: button.foreground
    hovered: button.tooltipHovered || word.tooltipHovered
  }

  BarIconButton {
    id: button
    width: root.label !== "" ? implicitWidth : parent.width
    height: parent.height
    bar: root.bar
    // Ryoku: Omarchy's mark needs its own font, which Ryoku does not ship: a plain menu sign.
    text: root.themeMark ? "\ue900" : "\uf0c9"
    fontFamily: root.themeMark ? Style.bar.iconFamily : (root.bar ? root.bar.fontFamily : Style.font.family)
    visualIconSize: root.themeMark ? Number(root.setting("markSize", Style.bar.iconSize)) : Style.bar.iconSize
    slotSize: Style.bar.iconSlot + visualIconSize - Style.bar.iconSize
    onPressed: function(button) { root.press(button) }
  }

  WidgetButton {
    id: word
    anchors.left: button.right
    anchors.leftMargin: -Style.space(4)
    height: parent.height
    bar: root.bar
    text: root.label
    fixedWidth: Math.ceil(labelWidth + Style.space(10))
    onPressed: function(button) { root.press(button) }
  }
}
