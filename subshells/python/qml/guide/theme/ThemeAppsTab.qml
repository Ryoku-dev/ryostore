import QtQuick
import QtQuick.Layouts
import Quickshell
import "../"
import "../../"
import "../../reusables"
import "../../reusables/guide"

GuideTab {
    id: appsTabRoot

    GuideScrollView {
        rootObj: appsTabRoot.rootObj

        SettingsBlob {
            Layout.fillWidth: true
            SettingsRow {
                rootObj: appsTabRoot.rootObj
                settingId: "app_theming"
                icon: "󰏗"
                title: I18n.t("guide.theme.apps.list.title", "App theming")
                description: qsTr("Manage application colours and palette integrations in Ryoku Settings.")
                searchKeywords: "app theming apps gtk qt terminal colors palette"
                ClickButton {
                    buttonText: qsTr("Open Appearance")
                    onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
                }
            }
        }
    }
}
