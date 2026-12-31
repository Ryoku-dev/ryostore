pragma Singleton
import QtQuick 6.11
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "AudioNodesModel.js" as Model

// The output ports, which Quickshell's Pipewire service does not expose.
// Ryoku: the maker follows `pactl subscribe` all the time for them; here they
// are read when the audio panel opens and while it stays open.
Singleton {
  id: root

  readonly property var defaultSink: Pipewire.defaultAudioSink
  readonly property var defaultPort: portFor(defaultSink)
  property var ports: ({})
  property int panels: 0
  readonly property bool panelOpen: panels > 0

  function portFor(node) {
    return node ? ports[node.name] : undefined
  }

  // A port read last time may be unplugged by now.
  onPanelOpenChanged: if (!panelOpen) ports = {}

  Timer {
    interval: 2000
    running: root.panelOpen
    repeat: true
    triggeredOnStart: true
    onTriggered: snapshot.running = true
  }

  Process {
    id: snapshot
    command: ["pactl", "--format=json", "list", "sinks"]
    environment: ({ LC_ALL: "C" })
    stdout: StdioCollector { id: snapshotOutput }
    onExited: function(exitCode) {
      root.ports = exitCode === 0 && root.panelOpen ? Model.parseSinkPorts(snapshotOutput.text) : {}
    }
  }
}
