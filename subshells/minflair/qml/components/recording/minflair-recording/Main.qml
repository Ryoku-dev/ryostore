import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../Core"
import "../../../Core/Services"
import "../../../Modules/Bar/Components"
import "../../../Modules/Bar/Styles/Island" as IslandStyle

// Ryoku recording indicator in minflair's look: upstream's recording pill
// (blinking dot, elapsed time, click to stop) in an island pill at the top of
// the screen, for any bar. The window exists only while a recording runs.
Item {
    id: root

    property var screen: null

    LazyLoader {
        active: RecorderService.running

        PanelWindow {
            screen: root.screen
            color: "transparent"
            focusable: false
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: indicator.implicitWidth + Constants.sizeXs * 2
            implicitHeight: Constants.islandBarHeight
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "minflair-recording"

            anchors {
                top: true
            }

            margins {
                top: Constants.sizeXs
            }

            IslandStyle.IslandBackground {
                anchors.fill: parent

                RecordingIndicator {
                    id: indicator

                    anchors.centerIn: parent
                    customHeight: Constants.islandBarHeight - Constants.sizeXs
                }

            }

        }

    }

}
