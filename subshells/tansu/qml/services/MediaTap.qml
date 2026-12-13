import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku-only: the music's level bars from Ryoku's shared audio tap
// (Ryoku.AudioBars), claimed only while `wanted` and let go when this goes away,
// so nothing samples the audio while no visualizer is on screen.
Scope {
    id: root

    property bool wanted: false

    readonly property string consumer: "tansu-media-" + Math.random().toString(36).slice(2)
    readonly property var points: root.wanted ? Ryoku.AudioBars.levels : []

    onWantedChanged: Ryoku.AudioBars.setActive(root.consumer, root.wanted)
    Component.onCompleted: Ryoku.AudioBars.setActive(root.consumer, root.wanted)
    Component.onDestruction: Ryoku.AudioBars.setActive(root.consumer, false)
}
