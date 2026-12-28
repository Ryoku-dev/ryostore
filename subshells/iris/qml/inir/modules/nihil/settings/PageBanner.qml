pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.nihil.style

// The one head of a category: its name and real controls on the sheet, the wallpaper coming apart beside them.
Item {
    id: root

    required property var host
    property string glyph: "tune"
    property string title: ""
    property string summary: ""
    property string pageId: ""
    property real reserve: 0
    property var facts: []
    property string version: ""
    readonly property bool widgets: root.pageId === "widgets"
    readonly property bool about: root.pageId === "about"
    readonly property bool showFacts: root.facts.length > 0 && root.width >= NihilStyle.s(640)
    readonly property bool appearance: root.pageId === "appearance"

    NPicture {
        anchors.right: parent.right
        width: Math.round(parent.width * 0.46)
        height: parent.height
    }
    Column {
        anchors.left: parent.left
        anchors.leftMargin: NihilStyle.s(4)
        anchors.right: parent.right
        anchors.rightMargin: Math.max(root.widgets ? editButton.width + NihilStyle.s(40) : 0, Math.round(root.width * 0.47))
        anchors.bottom: parent.bottom
        anchors.bottomMargin: NihilStyle.s(8)
        spacing: NihilStyle.s(6)

        NIcon {
            visible: !root.about
            text: root.glyph
            size: NihilStyle.s(20)
            color: NihilStyle.accent
        }
        NLogo { visible: root.about; size: NihilStyle.s(24) }
        NDisplay {
            width: parent.width
            text: root.about ? "NiHiL" : root.title
            size: NihilStyle.s(38)
            wrapMode: Text.Wrap
            maximumLineCount: 2
            color: NihilStyle.text
            font.weight: Font.DemiBold
        }
        NText {
            width: parent.width
            text: root.about ? (root.version.length > 0 ? Translation.tr("Version %1").arg(root.version) + "  ·  " : "") + "GPL-3.0" : root.summary
            wrapMode: Text.Wrap
            maximumLineCount: 2
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.textSecondary
        }
        // What the page is set to now, in one line.
        Row {
            visible: root.showFacts
            spacing: NihilStyle.s(18)
            Repeater {
                model: root.showFacts ? root.facts.slice(0, 2) : []
                delegate: Row {
                    id: fact
                    required property var modelData
                    spacing: NihilStyle.s(6)
                    NText {
                        text: fact.modelData.label
                        color: NihilStyle.textTertiary
                        font.pixelSize: NihilStyle.textSmall
                    }
                    NText {
                        text: fact.modelData.value
                        font.pixelSize: NihilStyle.textSmall
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
        Loader {
            width: parent.width
            active: root.appearance
            visible: active
            sourceComponent: Column {
                spacing: NihilStyle.s(8)
                NText {
                    topPadding: NihilStyle.s(6)
                    text: Translation.tr("Accent")
                    color: NihilStyle.text
                    font.weight: Font.Medium
                }
                AccentSwatches { host: root.host; availableWidth: parent.parent.width }
            }
        }
    }
    NButton {
        id: editButton
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: NihilStyle.s(20)
        visible: root.widgets
        icon: "edit"
        label: Translation.tr("Edit desktop")
        highlighted: true
        onClicked: root.host.editWidgets()
    }
}
