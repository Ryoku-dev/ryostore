pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/ii/dynamicIsland/core"
import "../../../modules/ii/dynamicIsland/activities/recording"

// ii's recording card for any bar: the Dynamic Island's expanded recording face
// (upstream activities/recording/RecordingExpanded.qml: the dot, the clock,
// draw, pause and a wide Stop) on the island's own surface, hanging under the
// top edge of the screen while a capture runs. Ryoku's Recorder keeps the
// capture; PanelHost mirrors it into the screenRecord state the face reads, and
// the face's buttons run the item's record.sh, which calls `ryoku-shell record`.
// While ii's own bar is up, its record indicator draws the recording, so this
// card stays away instead of showing it twice.
Item {
    id: root

    property var screen: null

    // ii's singletons build on an event-loop turn of their own (see the notification card)
    readonly property bool ready: PanelHost.booted
    readonly property bool barDraws: PanelHost.held("bar") || PanelHost.held("verticalBar")
    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    LazyLoader {
        active: root.ready && !!root.screen && RyokuHost.recorder.active && !root.barDraws

        PanelWindow {
            id: window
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
                color: Config.options.bar.amoledBackground ? "#000000" : Appearance.colors.colLayer0
                opacity: 0
                scale: 0.94
                Component.onCompleted: {
                    card.opacity = 1;
                    card.scale = 1;
                }

                Behavior on opacity {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }
                Behavior on scale {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }

                RecordingExpanded {}
            }
        }
    }
}
