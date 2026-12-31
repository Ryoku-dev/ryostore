import QtQuick
import Quickshell
import "../../services"

// Ryoku adapter for upstream components/settings/DisplaySettingsPage.qml: outputs, scaling and
// screen sharing are Ryoku's, so this has the night light and the way to Ryoku's Displays page.
Item {
    id: root

    property string highlightedId: ""
    property Item shortcutTarget: null
    readonly property string activeSection: "Display"
    readonly property var sidebarSections: []
    readonly property var actionLabels: []
    readonly property string footerStatus: ""
    readonly property bool footerDirty: false
    readonly property bool footerError: false
    function canActivate(label) { return false }
    function activateAction(label) { }
    function reveal(id, section) { return null }
    function scrollToSection(name) { }

    Column {
        width: parent.width
        spacing: Theme.spaceLg

        Text {
            text: "Display"
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize + 5
            font.weight: Font.DemiBold
        }

        SettingsSectionCard {
            width: parent.width
            title: "Night light"

            SettingsActionButton {
                width: 220
                height: 36
                text: DisplayService.nightLightEnabled ? "Turn night light off" : "Turn night light on"
                activeFocusOnTab: true
                focused: activeFocus
                onClicked: DisplayService.toggleNightLight()
                Keys.onReturnPressed: clicked()
                Keys.onSpacePressed: clicked()
            }
        }

        SettingsSectionCard {
            width: parent.width
            title: "Monitors"

            Text {
                width: parent.width
                text: "Resolution, scale, arrangement and mirroring are set in Ryoku."
                color: Theme.fgDescription
                font.family: Theme.fontFamily
                wrapMode: Text.Wrap
            }

            SettingsActionButton {
                width: 220
                height: 36
                text: "Open Displays"
                activeFocusOnTab: true
                focused: activeFocus
                onClicked: {
                    UiState.closeSettings();
                    Quickshell.execDetached(["ryoku-shell", "hub", "open", "displays"]);
                }
                Keys.onReturnPressed: clicked()
                Keys.onSpacePressed: clicked()
            }
        }
    }
}
