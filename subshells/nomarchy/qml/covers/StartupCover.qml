import QtQuick 6.11
import Quickshell
import Quickshell.Wayland
import nomarchy.Commons
import nomarchy.Commons as Commons

// The startup cover: the boot splash's look (theme background, accent logo,
// progress bar) from the session's first frame of this desktop until it is
// ready, as the plugins and services take a second or more to load. The host
// says when the desktop is ready; this fills its bar and fades out then, and
// asks to be unloaded. It fades out after 10 seconds whatever the host does.
// Ryoku: loaded in-process by the host on its first start in a login session
// (Ryoku's own boot cover covers the compositor's start before it); there is
// no firmware-splash geometry to match, so the logo and bar take the
// splash's proportions at the screen's own scale.
Item {
  id: root

  property bool desktopReady: false
  signal finished()

  // Fake progress, as nothing reports how far startup has got: it picks up
  // within half a second, then slows as it nears 95%, which only the reveal
  // passes.
  readonly property real fakeProgress: {
    const t = clock.elapsedTime / 0.5
    return 0.95 * (1 - (1 + t) * Math.exp(-t))
  }
  property real finish: 0
  readonly property real progress: fakeProgress + (1 - fakeProgress) * finish
  property real coverOpacity: 1
  property int readyFrames: 0

  Socket {
    id: oweIntroPlaySocket
    path: (Quickshell.env("XDG_RUNTIME_DIR") || "") + "/owe/owed.sock"
    onConnectedChanged: {
      if (connected) {
        write("{\"cmd\":\"intro-play\"}\n")
        flush()
        connected = false
      }
    }
  }

  // Two frames after the desktop is ready, so the bar has painted under it.
  FrameAnimation {
    running: root.desktopReady && root.readyFrames < 2 && !reveal.running
    onTriggered: {
      root.readyFrames++
      if (root.readyFrames >= 2) reveal.start()
    }
  }

  SequentialAnimation {
    id: reveal

    NumberAnimation {
      target: root
      property: "finish"
      to: 1
      duration: Style.duration(200)
      easing.type: Easing.OutQuad
    }

    NumberAnimation {
      target: root
      property: "coverOpacity"
      to: 0
      duration: Style.duration(280)
      easing.type: Easing.OutCubic
    }

    ScriptAction {
      script: root.finished()
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: cover

      required property var modelData

      screen: modelData
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      WlrLayershell.namespace: "omarchy-background"

      // No pointer over the startup cover, as over the splash: the cover takes
      // the pointer, which also keeps clicks off the desktop it hides.
      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.BlankCursor
      }

      Rectangle {
        anchors.fill: parent
        color: Commons.Color.splashBackground
        opacity: root.coverOpacity

        CoverLogo {
          id: logo
          anchors.centerIn: parent
          width: Math.min(240, parent.width / 4)
          height: width
          color: Commons.Color.splashAccent
        }

        Rectangle {
          width: 300
          height: 10
          x: (parent.width - width) / 2
          y: logo.y + logo.height + 40 + (48 - 10) / 2
          color: Qt.tint(Commons.Color.splashBackground, Qt.alpha(Commons.Color.splashForeground, 0.1))

          Rectangle {
            width: Math.max(1, Math.round(300 * root.progress))
            height: parent.height
            color: Commons.Color.splashForeground
          }
        }
      }
    }
  }

  Timer {
    running: true
    interval: 10000
    onTriggered: if (!reveal.running) reveal.start()
  }
}
