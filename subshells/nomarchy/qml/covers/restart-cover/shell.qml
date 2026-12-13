import QtQuick 6.11
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// The restart cover: a still of each screen, held over the desktop while
// omarchy-restart-shell swaps the shell underneath. Without it a restart shows
// the bar vanish, the wallpaper cut to black, and every window grow into the
// bar's space and shrink back. omarchy-restart-shell starts this small
// instance, waits for the socket below, which is there once every screen has
// its still, and the fresh shell's desktop writes to it once it is up; the
// still then fades into the new desktop and this quits. The windows take no
// input, so typing and clicks reach the desktop underneath all along.
// Ryoku: standalone, so it imports nothing of the item; the socket lives in the
// item's runtime folder rather than Hyprland's instance folder.
ShellRoot {
  id: root

  property real coverOpacity: 1

  NumberAnimation {
    id: reveal
    target: root
    property: "coverOpacity"
    to: 0
    // A full-screen transition, as the startup cover's fade-out.
    duration: 420
    easing.type: Easing.OutCubic
    onFinished: Qt.quit()
  }

  Variants {
    id: covers
    model: Quickshell.screens

    PanelWindow {
      required property var modelData
      readonly property bool captured: still.hasContent

      screen: modelData
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      WlrLayershell.namespace: "omarchy-restart-cover"

      ScreencopyView {
        id: still
        anchors.fill: parent
        captureSource: modelData
        // The compositor still draws the real pointer above the still.
        paintCursor: false
        opacity: root.coverOpacity
      }
    }
  }

  SocketServer {
    active: covers.instances.length > 0 && covers.instances.every(cover => cover.captured)
    path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/nomarchy/restart-cover.sock"
    handler: Socket {
      parser: SplitParser {
        onRead: reveal.start()
      }
    }
  }

  // A frozen screen reads as a hang, so a restart that drags on, or a caller
  // that died, loses the cover rather than keeping it.
  // Ryoku: Ryoku's shell reload takes longer than Omarchy's, so the limit is 10 s.
  Timer {
    running: true
    interval: 10000
    onTriggered: reveal.start()
  }
}
