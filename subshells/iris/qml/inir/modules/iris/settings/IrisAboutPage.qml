pragma ComponentBehavior: Bound

import QtQuick
import shell.barkit as PlatformShape
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

Flickable {
    IrisScrollFeel {}
    id: root

    readonly property real d: IrisStyle.settingsDensity
    // Two versions, two owners: the iNiR release Shima is based on (the payload's
    // VERSION, bumped with each upstream sync) and the Ryoku package that ships it.
    readonly property string upstreamVersion: upstreamVersionFile.text().trim()
    readonly property string ryokuVersion: versionProc.version
    readonly property string windowManager: {
        const name = CompositorService.provider
        return name.length > 0 ? name.charAt(0).toUpperCase() + name.slice(1) : ""
    }
    readonly property string irisVersion: irisVersionFile.text().trim()
    property string tab: "inir"
    clip: true
    contentHeight: pageColumn.implicitHeight + 40 * root.d
    ScrollBar.vertical: IrisScrollBar {}

    FileView {
        id: upstreamVersionFile
        path: Directories.payloadPath("VERSION")
        blockLoading: true
        printErrors: false
    }
    FileView {
        id: irisVersionFile
        path: FileUtils.trimFileProtocol(Qt.resolvedUrl("../VERSION"))
        blockLoading: true
        printErrors: false
    }
    Process {
        id: versionProc
        property string version: ""
        running: true
        command: ["ryoku", "version", "--pretty"]
        stdout: StdioCollector { onStreamFinished: versionProc.version = text.trim() }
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
            // A ColumnLayout caps its own width at its implicit width; uncapped it spans the page, so its centred rows centre on it.
            Layout.maximumWidth: Number.POSITIVE_INFINITY
            Layout.bottomMargin: 6 * root.d
            spacing: 6 * root.d
            IrisText {
                Layout.alignment: Qt.AlignHCenter
                text: "Shima"
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeTitleL
                font.weight: IrisStyle.weight(Font.Bold)
            }
            IrisText {
                Layout.alignment: Qt.AlignHCenter
                text: Translation.tr("Based on iNiR by snowarch (https://github.com/snowarch/inir)")
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeLabel
            }
            IrisText {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 6 * root.d
                Layout.maximumWidth: 520 * root.d
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: Translation.tr("Shima is a modified version of iNiR's island design, rebuilt by Ryoku. It runs through Ryoku's window-manager layer, so it works on every compositor Ryoku supports.")
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeMeta
            }
        }

        IrisSegmented {
            Layout.fillWidth: true
            accessibleName: Translation.tr("About")
            options: [
                { value: "inir", label: Translation.tr("iNiR · snowarch") },
                { value: "ryoku", label: Translation.tr("Ryoku maintainer - Neur0map") }
            ]
            current: root.tab
            onPicked: value => root.tab = value
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.tab === "inir"
            spacing: 18 * root.d

            InfoCard {
                rows: [
                    { label: Translation.tr("Based on"), value: root.upstreamVersion.length > 0 ? "iNiR " + root.upstreamVersion : "iNiR" },
                    { label: Translation.tr("Author"), value: "snowarch", highlight: true },
                    { label: Translation.tr("License"), value: Translation.tr("GPL-3.0, with the terms in NOTICE") },
                    { label: Translation.tr("Family"), value: Translation.tr("Shima · Island family") },
                    { label: "Shima", value: root.irisVersion },
                    { label: Translation.tr("Branch"), value: ShellUpdates.localCommit.length > 0 ? ShellUpdates.currentBranch : "", highlight: ShellUpdates.isNonMainBranch },
                    { label: Translation.tr("Commit"), value: ShellUpdates.localCommit }
                ].filter(row => String(row.value ?? "").length > 0 && row.value !== "Unknown")
            }

            Heading { text: Translation.tr("iNiR") }
            IrisLinkCard {
                tinted: true
                links: [
                    { label: Translation.tr("Documentation"), icon: "menu_book", tint: IrisStyle.identity.sky, action: () => Spawn.runApp(["xdg-open", "https://inir.space/docs/"], { label: "browser" }) },
                    { label: Translation.tr("Report an issue"), icon: "bug_report", tint: IrisStyle.identity.red, action: () => Spawn.runApp(["xdg-open", "https://github.com/snowarch/inir/issues"], { label: "browser" }) },
                    { label: Translation.tr("Source code"), value: "github.com/snowarch/inir", icon: "code", tint: IrisStyle.identity.lavender, action: () => Spawn.runApp(["xdg-open", "https://github.com/snowarch/inir"], { label: "browser" }) }
                ]
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.tab === "ryoku"
            spacing: 18 * root.d

            InfoCard {
                rows: [
                    { label: Translation.tr("Ryoku maintainer"), value: "Neur0map", highlight: true },
                    { label: Translation.tr("Ryoku"), value: root.ryokuVersion },
                    { label: Translation.tr("Window manager"), value: root.windowManager },
                    { label: Translation.tr("System"), value: SystemInfo.distroName },
                    { label: Translation.tr("Computer"), value: SystemInfo.hostname }
                ].filter(row => String(row.value ?? "").length > 0 && row.value !== "Unknown")
            }

            Heading { text: Translation.tr("Ryoku") }
            IrisLinkCard {
                tinted: true
                links: [
                    { label: Translation.tr("Maintainer"), value: "github.com/neur0map", icon: "person", tint: IrisStyle.identity.purple, action: () => Spawn.runApp(["xdg-open", "https://github.com/neur0map"], { label: "browser" }) },
                    { label: Translation.tr("Report an issue"), icon: "bug_report", tint: IrisStyle.identity.red, action: () => Spawn.runApp(["xdg-open", "https://github.com/Ryoku-dev/ryoku/issues"], { label: "browser" }) },
                    { label: Translation.tr("Source code"), value: "github.com/Ryoku-dev/ryoku", icon: "code", tint: IrisStyle.identity.blue, action: () => Spawn.runApp(["xdg-open", "https://github.com/Ryoku-dev/ryoku"], { label: "browser" }) },
                    { label: Translation.tr("Documentation"), icon: "auto_stories", tint: IrisStyle.identity.teal, action: () => Spawn.runApp(["xdg-open", "https://github.com/Ryoku-dev/ryoku/tree/main/docs"], { label: "browser" }) }
                ]
            }

            Heading {
                visible: distroLinks.links.length > 0
                text: SystemInfo.distroName
            }
            IrisLinkCard {
                id: distroLinks
                visible: links.length > 0
                tinted: true
                links: [
                    SystemInfo.homeUrl ? { label: Translation.tr("Website"), icon: "language", tint: IrisStyle.identity.blue, action: () => Spawn.runApp(["xdg-open", SystemInfo.homeUrl], { label: "browser" }) } : null,
                    SystemInfo.documentationUrl ? { label: Translation.tr("Documentation"), icon: "auto_stories", tint: IrisStyle.identity.teal, action: () => Spawn.runApp(["xdg-open", SystemInfo.documentationUrl], { label: "browser" }) } : null,
                    SystemInfo.supportUrl ? { label: Translation.tr("Help & Support"), icon: "support", tint: IrisStyle.identity.green, action: () => Spawn.runApp(["xdg-open", SystemInfo.supportUrl], { label: "browser" }) } : null,
                    SystemInfo.bugReportUrl ? { label: Translation.tr("Report a Bug"), icon: "bug_report", tint: IrisStyle.identity.orange, action: () => Spawn.runApp(["xdg-open", SystemInfo.bugReportUrl], { label: "browser" }) } : null
                ].filter(link => link !== null)
            }
        }
    }

    component Heading: IrisText {
        Layout.leftMargin: 16 * root.d
        Layout.bottomMargin: -10 * root.d
        color: IrisStyle.muted
        font.family: IrisStyle.fontTitle
        font.pixelSize: IrisStyle.typeMeta
        font.weight: IrisStyle.weight(Font.DemiBold)
    }

    component InfoCard: PlatformShape.StyleRect {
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
                        anchors.leftMargin: 16 * root.d
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr(infoRow.modelData.label)
                        font.pixelSize: IrisStyle.typeLabel
                    }
                    IrisText {
                        anchors.left: infoLabel.right
                        anchors.leftMargin: 16 * root.d
                        anchors.right: parent.right
                        anchors.rightMargin: 16 * root.d
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: infoRow.modelData.value
                        color: infoRow.modelData.highlight ? IrisStyle.secondaryAccent : IrisStyle.muted
                        font.pixelSize: IrisStyle.typeLabel
                        elide: Text.ElideMiddle
                    }
                    IrisHairline {
                        anchors.left: parent.left
                        anchors.leftMargin: 16 * root.d
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        visible: infoRow.index < card.rows.length - 1
                    }
                }
            }
        }
    }
}
