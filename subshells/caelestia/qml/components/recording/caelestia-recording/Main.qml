pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../config"
import "../../../port/scheme"
import "../../../port/services"
import "../../../components"
import "../../../components/containers"
import "../../../modules/utilities/cards"
import "../../../services"

// Caelestia's screen recorder card (upstream modules/utilities/cards/Record.qml)
// as Ryoku's recording indicator. Upstream shows it in the utilities drawer at
// the bottom-right corner; here it stands in that corner on its own while a
// capture runs, with the REC pill, the elapsed time, pause and stop. The
// Recorder service forwards to Ryoku's Recorder.
Item {
    id: root

    property var screen: null

    // the drawer's per-screen state upstream keeps for the card
    readonly property QtObject props: QtObject {
        property bool recordingListExpanded: false
        property string recordingConfirmDelete
        property string recordingMode
    }

    LazyLoader {
        active: Recorder.running && !!root.screen

        StyledWindow {
            name: "recording"
            screen: root.screen
            focusable: false
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            implicitWidth: Tokens.sizes.utilities.width + Tokens.padding.large * 2
            implicitHeight: card.implicitHeight + Tokens.padding.large * 2

            anchors {
                bottom: true
                right: true
            }

            margins {
                bottom: Config.border.thickness
                right: Config.border.thickness
            }

            StyledRect {
                anchors.fill: parent
                radius: Tokens.rounding.large + Tokens.padding.large
                color: Colours.tPalette.surface

                Record {
                    id: card

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.large
                    props: root.props
                    screenState: null
                }
            }
        }
    }
}
