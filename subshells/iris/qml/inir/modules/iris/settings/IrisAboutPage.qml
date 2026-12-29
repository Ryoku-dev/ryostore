pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style
import inir.host

Flickable {
    IrisScrollFeel {}
    id: root

    readonly property real d: IrisStyle.settingsDensity
    readonly property string version: versionFile.text().trim()
    clip: true
    contentHeight: pageColumn.implicitHeight + 40 * root.d
    ScrollBar.vertical: IrisScrollBar {}

    // The family's own version, the one its plugin.json carries and the hub updates by.
    readonly property string irisVersion: String(Plugins.manifests?.iris?.version ?? "")
    // A host that draws its marks in ink (Prism) sets it: the links open on their glyph alone, without a colour.
    property bool plainMarks: false
    // A host that boxes nothing (Prism) sets it: the facts and the links stand on its page, ruled by hairlines alone.
    property bool bare: false
    readonly property real edge: root.bare ? 0 : 16 * root.d
    // How wide the column reads; a host with its own measure (Prism) sets it, so the page runs under its head.
    property Component pageHeading: null
    property real measure: 640 * root.d

    FileView {
        id: versionFile
        path: Host.shellPath("VERSION")
    }

    ColumnLayout {
        id: pageColumn
        width: Math.min(root.width - 32 * root.d, root.measure)
        x: Math.round((root.width - width) / 2)
        y: Math.round(18 * root.d)
        spacing: 18 * root.d
        Loader {
            Layout.fillWidth: true
            active: root.pageHeading !== null
            visible: active
            sourceComponent: root.pageHeading
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.maximumWidth: Number.POSITIVE_INFINITY
            Layout.bottomMargin: 6 * root.d
            spacing: 6 * root.d
            InirMark {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 10 * root.d
                implicitSize: Math.round(64 * root.d)
                ink: IrisStyle.text
                accent: IrisStyle.accent
            }
            IrisText {
                Layout.alignment: Qt.AlignHCenter
                text: "Shima"
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeTitleL
                font.weight: IrisStyle.weight(Font.Bold)
            }
            IrisText {
                Layout.alignment: Qt.AlignHCenter
                text: root.version.length > 0 ? "Based on iNiR " + root.version : ""
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeLabel
            }
        }

        InfoCard {
            rows: [
                { label: Translation.tr("Family"), value: Translation.tr("Shima · Island family") },
                { label: "Shima", value: root.irisVersion },
                { label: Translation.tr("Branch"), value: ShellUpdates.localCommit.length > 0 ? ShellUpdates.currentBranch : "", highlight: ShellUpdates.isNonMainBranch },
                { label: "Ryoku", value: ShellUpdates.localVersion },
                { label: Translation.tr("System"), value: SystemInfo.distroName },
                { label: Translation.tr("Compositor"), value: CompositorService.isUmbriel ? "Umbriel" : CompositorService.niriNative ? "Niri" : SystemInfo.desktopEnvironment },
                { label: Translation.tr("Computer"), value: SystemInfo.hostname }
            ].filter(row => String(row.value ?? "").length > 0 && row.value !== "Unknown")
        }

        Heading { text: Translation.tr("Based on iNiR by snowarch (https://github.com/snowarch/inir)") }
        IrisLinkCard {
            tinted: !root.plainMarks
            boxed: !root.bare
            links: [
                { label: Translation.tr("Support iNiR"), value: "GitHub Sponsors", icon: "favorite", tint: IrisStyle.identity.pink, action: () => Qt.openUrlExternally("https://github.com/sponsors/snowarch") },
                { label: Translation.tr("Documentation"), icon: "menu_book", tint: IrisStyle.identity.sky, action: () => Qt.openUrlExternally("https://inir.space/docs/") },
                { label: Translation.tr("Report an issue"), icon: "bug_report", tint: IrisStyle.identity.red, action: () => Qt.openUrlExternally("https://github.com/Ryoku-dev/ryostore/issues") }, // Ryoku: the port's own reports
                { label: Translation.tr("Source code"), value: "github.com/snowarch/inir", icon: "code", tint: IrisStyle.identity.lavender, action: () => Qt.openUrlExternally("https://github.com/snowarch/inir") }
            ]
        }

        IrisText {
            Layout.fillWidth: true
            Layout.leftMargin: root.edge
            Layout.rightMargin: root.edge
            Layout.topMargin: -10 * root.d
            text: Translation.tr("iNiR is free and open source. If it is part of your day, sponsoring it helps it keep improving.")
            color: IrisStyle.muted
            font.pixelSize: IrisStyle.typeMeta
            wrapMode: Text.WordWrap
        }

        Heading {
            visible: distroLinks.links.length > 0
            text: SystemInfo.distroName
        }
        IrisLinkCard {
            id: distroLinks
            visible: links.length > 0
            tinted: !root.plainMarks
            boxed: !root.bare
            links: [
                SystemInfo.homeUrl ? { label: Translation.tr("Website"), icon: "language", tint: IrisStyle.identity.blue, action: () => Qt.openUrlExternally(SystemInfo.homeUrl) } : null,
                SystemInfo.documentationUrl ? { label: Translation.tr("Documentation"), icon: "auto_stories", tint: IrisStyle.identity.teal, action: () => Qt.openUrlExternally(SystemInfo.documentationUrl) } : null,
                SystemInfo.supportUrl ? { label: Translation.tr("Help & Support"), icon: "support", tint: IrisStyle.identity.green, action: () => Qt.openUrlExternally(SystemInfo.supportUrl) } : null,
                SystemInfo.bugReportUrl ? { label: Translation.tr("Report a Bug"), icon: "bug_report", tint: IrisStyle.identity.orange, action: () => Qt.openUrlExternally(SystemInfo.bugReportUrl) } : null
            ].filter(link => link !== null)
        }
    }

    component Heading: IrisText {
        Layout.leftMargin: root.edge
        Layout.bottomMargin: -10 * root.d
        color: IrisStyle.muted
        font.family: IrisStyle.fontTitle
        font.pixelSize: IrisStyle.typeMeta
        font.weight: IrisStyle.weight(Font.DemiBold)
    }

    component InfoCard: Rectangle {
        id: card
        property var rows: []
        Layout.fillWidth: true
        implicitHeight: infoColumn.implicitHeight
        radius: IrisStyle.radiusTile
        color: root.bare ? "transparent" : IrisStyle.readingCard
        Column {
            id: infoColumn
            width: parent.width
            Repeater {
                model: card.rows
                Item {
                    id: infoRow
                    required property var modelData
                    required property int index
                    width: parent.width
                    height: Math.round(40 * root.d)
                    IrisText {
                        id: infoLabel
                        anchors.left: parent.left
                        anchors.leftMargin: root.edge
                        anchors.verticalCenter: parent.verticalCenter
                        text: infoRow.modelData.label
                        font.pixelSize: IrisStyle.typeLabel
                    }
                    IrisText {
                        anchors.left: infoLabel.right
                        anchors.leftMargin: 16 * root.d
                        anchors.right: parent.right
                        anchors.rightMargin: root.edge
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: infoRow.modelData.value
                        color: infoRow.modelData.highlight ? IrisStyle.secondaryAccent : IrisStyle.muted
                        font.pixelSize: IrisStyle.typeLabel
                        elide: Text.ElideMiddle
                    }
                    IrisHairline {
                        anchors.left: parent.left
                        anchors.leftMargin: root.edge
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        visible: infoRow.index < card.rows.length - 1
                    }
                }
            }
        }
    }
}
