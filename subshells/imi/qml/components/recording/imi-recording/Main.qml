pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as ShellServices
import "../../../shared"
import "../../../shared/common"
import "../../../bar/island/core"
import "../../../bar/island/activities/recording"

// Imi's recording card for any bar: the island's expanded recording face
// (bar/island/activities/recording/RecordingExpanded.qml: the dot, the clock,
// draw, pause and a wide Stop) on the island's own surface, hanging under the
// top edge of the screen while a capture runs. Ryoku's Recorder keeps the
// capture; Persistent mirrors it into the screenRecord state the face reads,
// and Stop runs scripts/videos/record.sh, which calls `ryoku-shell record`.
// While Imi's own bar is loaded it draws the recording itself
// (Runtime.barDraws), so this card stays away instead of showing it twice.
Item {
    id: root

    property var screen: null

    readonly property bool barDraws: Runtime.barDraws("recording")

    LazyLoader {
        active: !!root.screen && ShellServices.Recorder.active && !root.barDraws

        PanelWindow {
            screen: root.screen
            color: "transparent"
            focusable: false
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:recording"
            implicitWidth: IslandRegistry.widthFor("recording", "expanded") + 24
            implicitHeight: IslandRegistry.heightFor("recording", "expanded") + 24

            anchors {
                top: true
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: IslandRegistry.widthFor("recording", "expanded")
                height: IslandRegistry.heightFor("recording", "expanded")
                // the island's body and its bubble card (NotchIsland, AuxiliaryBubble)
                radius: Math.min(height / 2, Appearance.rounding.large)
                color: Appearance.colors.colLayer0
                opacity: 0
                scale: 0.94
                Component.onCompleted: {
                    card.opacity = 1;
                    card.scale = 1;
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: Appearance.animation.elementMoveFast.duration
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Appearance.animation.elementMoveFast.duration
                        easing.type: Easing.OutCubic
                    }
                }

                RecordingExpanded {}
            }
        }
    }
}
