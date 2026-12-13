import QtQuick 6.11
import QtQuick.Effects
import Quickshell

// Ryoku: the covers' mark. Omarchy's covers draw its own logo, which is
// Omarchy's mark; Nomarchy draws Ryoku's in the theme's splash accent instead.
Item {
  id: root

  property color color: "white"
  readonly property var sources: [
    (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/ryoku/assets/brand/logo-mark.svg",
    "/usr/share/ryoku/brand/logo-mark.svg",
    "/usr/share/ryoku/reload-cover/assets/logo.png"
  ]
  property int sourceIndex: 0

  Image {
    id: mark
    anchors.fill: parent
    source: "file://" + root.sources[root.sourceIndex]
    sourceSize: Qt.size(width, height)
    fillMode: Image.PreserveAspectFit
    smooth: true
    visible: false
    onStatusChanged: if (status === Image.Error && root.sourceIndex < root.sources.length - 1) root.sourceIndex++
  }

  MultiEffect {
    anchors.fill: mark
    source: mark
    colorization: 1
    colorizationColor: root.color
    brightness: 1
  }
}
