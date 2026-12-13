import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../../config"
import "../../../port/i18n"
import "../common"

// Upstream lists "Updates" in Nexus's System section with a placeholder page.
// Ryoku owns system updates: the daemon's update state is shown here and the
// actions open Ryoku Settings > Updates, which runs them.
PageBase {
    id: root

    readonly property int pending: Ryoku.Updates.pending

    title: Tr.tr("Updates")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Ryoku")
        }

        InfoRow {
            first: true
            icon: "deployed_code"
            label: Tr.tr("Installed")
            value: [Ryoku.Updates.installed, Ryoku.Updates.installedName].filter(v => v).join(" ") || Tr.tr("Unknown")
        }

        InfoRow {
            icon: "new_releases"
            label: Tr.tr("Latest")
            value: [Ryoku.Updates.latest, Ryoku.Updates.latestName].filter(v => v).join(" ") || Tr.tr("Unknown")
        }

        InfoRow {
            icon: "alt_route"
            label: Tr.tr("Channel")
            value: Ryoku.Updates.channel || Tr.tr("Unknown")
        }

        InfoRow {
            last: true
            icon: root.pending > 0 ? "system_update" : "check_circle"
            label: Tr.tr("Pending updates")
            value: root.pending > 0 ? String(root.pending) : Tr.tr("Up to date")
        }

        SectionHeader {
            text: Tr.tr("Actions")
        }

        NavRow {
            first: true
            last: true
            icon: "update"
            text: root.pending > 0 ? Tr.tr("Review and install updates") : Tr.tr("Check for updates")
            subtext: Tr.tr("Opens Ryoku Settings > Updates")
            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"])
        }
    }
}
