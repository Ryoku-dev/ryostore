import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../config"
import "../../../port/i18n"
import "../common"

// Upstream lists "Plugins" in Nexus's System section with a placeholder page.
// On Ryoku, extensions are store add-ons and subshell parts: these rows open
// the Ryoku Settings pages that install and choose them.
PageBase {
    id: root

    title: Tr.tr("Plugins")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        NavRow {
            first: true
            icon: "extension"
            text: Tr.tr("Add-ons")
            subtext: Tr.tr("Browse and install store add-ons")
            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "add-ons"])
        }

        NavRow {
            last: true
            icon: "dashboard_customize"
            text: Tr.tr("Subshell parts")
            subtext: Tr.tr("Choose Caelestia's launcher, lock screen, widgets and recorder card")
            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "subshells"])
        }
    }
}
