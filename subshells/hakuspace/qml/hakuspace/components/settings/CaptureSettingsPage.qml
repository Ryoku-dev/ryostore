import QtQuick
import Quickshell
import "../../services"

// Ryoku adapter for upstream components/settings/CaptureSettingsPage.qml: its folders and recorder
// command belong to upstream's scripts. Screenshots and recording are Ryoku's, set on one page.
SettingsCategoryPage {
    id: root
    category: "Capture"
    excludedGroups: ["Folders", "Recorder"]
    trailingContent: Component {
        SettingsSectionCard {
            width: parent.width; title: "Screenshots and recording"

            Text {
                width: parent.width
                text: "The folders, frame rate and sound of screenshots and recordings are set in Ryoku."
                color: Theme.fgDescription
                font.family: Theme.fontFamily
                wrapMode: Text.Wrap
            }

            SettingsActionButton {
                width: 220
                height: 36
                text: "Open Screen capture"
                activeFocusOnTab: true
                focused: activeFocus
                onClicked: {
                    UiState.closeSettings();
                    Quickshell.execDetached(["ryoku-shell", "hub", "open", "screen-capture"]);
                }
                Keys.onReturnPressed: clicked()
                Keys.onSpacePressed: clicked()
            }
        }
    }
}
