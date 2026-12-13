import QtQuick 6.11
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import nomarchy.Commons

// The shutdown cover: fades the desktop into the shutdown splash's first
// frame, so powering off or rebooting goes from the desktop straight to the
// splash with no flash of the bare compositor between them. The image sits
// where the splash draws its own, at the size it draws it.
// Ryoku: the splash is Ryoku's Plymouth theme, black with its logo centred at
// the theme's own pixels (Omarchy's themed shutdown.png is Omarchy's mark), and
// the output's size comes from the Wm facade instead of Hyprland's monitors.
Item {
  id: root

  readonly property string imageUrl: "file:///usr/share/plymouth/themes/ryoku/logo.png"

  property bool active: false
  property bool fadeStarted: false
  property real coverOpacity: 0

  // Plymouth's own choice of device scale (ply-utils.c), so the image lands at
  // the size the splash will draw it.
  function plymouthDeviceScale(width, height, mmWidth, mmHeight) {
    if (!(width > 0) || !(height > 0) || !(mmWidth > 0) || !(mmHeight > 0)) return 1
    if ((mmWidth === 160 && (mmHeight === 90 || mmHeight === 100)) ||
        (mmWidth === 16 && (mmHeight === 9 || mmHeight === 10))) {
      return 1
    }

    var dpiX = Math.floor((254 * width) / (10 * mmWidth + 10))
    var dpiY = Math.floor((254 * height) / (10 * mmHeight + 10))
    if (dpiX <= 96 || dpiY <= 96) {
      var big = Math.max(width, height)
      var small = Math.min(width, height)
      if (big / small === 1.5) return (big > 1799 && small > 1199) ? 2 : 1
      return (big > 2879 && small > 1619) ? 2 : 1
    }

    var diagInches = Math.sqrt(mmWidth * mmWidth + mmHeight * mmHeight) / 25.4
    var dpi = Math.sqrt(width * width + height * height) / diagInches
    return (dpi / (diagInches < 20.0 ? 135.0 : 110.0)) > 1.625 ? 2 : 1
  }

  function imageUnitFor(screen) {
    var dpr = screen && screen.devicePixelRatio > 0 ? screen.devicePixelRatio : 1
    var physW = Math.round((screen ? screen.width : 0) * dpr)
    var physH = Math.round((screen ? screen.height : 0) * dpr)
    var output = screen ? Wm.outputByName(screen.name) : null
    var mmWidth = output && output.physicalWidth > 0 ? output.physicalWidth : 0
    var mmHeight = mmWidth > 0 && physW > 0 ? Math.round(mmWidth * physH / physW) : 0
    return plymouthDeviceScale(physW, physH, mmWidth, mmHeight) / dpr
  }

  function show() {
    if (!active) {
      fadeIn.stop()
      coverOpacity = 0
      fadeStarted = false
      active = true
      safetyTimer.restart()
      Qt.callLater(startFadeIfReady)
    }
    return String(fadeIn.duration)
  }

  function hide() {
    safetyTimer.stop()
    fadeIn.stop()
    active = false
    fadeStarted = false
    coverOpacity = 0
  }

  function startFadeIfReady() {
    if (!active || fadeStarted) return
    if (Quickshell.screens.length > 0 && covers.instances.length < Quickshell.screens.length) return
    for (var i = 0; i < covers.instances.length; i++) {
      if (!covers.instances[i].imageReady) return
    }
    fadeStarted = true
    if (fadeIn.duration > 0) fadeIn.restart()
    else coverOpacity = 1
  }

  NumberAnimation {
    id: fadeIn
    target: root
    property: "coverOpacity"
    from: 0
    to: 1
    duration: Style.duration(400)
    easing.type: Easing.OutCubic
  }

  // A power action that never comes (cancelled by an inhibitor, refused by
  // polkit) must not leave the screen covered.
  Timer {
    id: safetyTimer
    interval: 15000
    onTriggered: root.hide()
  }

  Variants {
    id: covers
    model: root.active ? Quickshell.screens : []

    PanelWindow {
      id: panel
      required property var modelData
      readonly property real imageUnit: root.imageUnitFor(modelData)
      readonly property bool imageReady: shutdownImage.status === Image.Ready || shutdownImage.status === Image.Error

      screen: modelData
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
      WlrLayershell.namespace: "omarchy-shutdown"

      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.BlankCursor
      }

      Component.onCompleted: root.startFadeIfReady()
      onImageReadyChanged: root.startFadeIfReady()

      Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.coverOpacity
        clip: true

        Image {
          id: shutdownImage
          anchors.centerIn: parent
          width: implicitWidth * panel.imageUnit
          height: implicitHeight * panel.imageUnit
          source: root.imageUrl
          cache: false
          smooth: false
        }
      }
    }
  }
}
