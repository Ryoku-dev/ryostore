pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.nihil.style

// A page of options: each section's name over its rows, on the sheet itself. A section may be a whole group of the compositor's
// settings, as Niri or Umbriel can do them now; the screen's section also picks which screen it sets.
NScroller {
    id: root

    required property var sections
    required property var host
    // Appearance opens with the wallpaper and its lights, which stand in for the accent's row. Search still finds that row.
    property bool leadsWithLight: false


    spacing: NihilStyle.s(34)
    bottomPad: NihilStyle.s(32)

    property int selectedSection: -1

    Repeater {
        id: sections
        // Kept by its place: a search that finds more, or less, keeps the sections that stay.
        model: ScriptModel { values: root.selectedSection >= 0 ? [root.selectedSection] : root.sections.map((section, index) => index) }

        // A section: its name, then its rows.
        delegate: Column {
            id: section
            required property int modelData
            readonly property var definition: root.sections[section.modelData] ?? ({ rows: [] })
            readonly property bool screens: section.definition.screenPicker === true
            readonly property var rows: root.host.sectionRows(section.definition, section.modelData, root.sections, root.leadsWithLight)
            readonly property bool jayIntro: CompositorConfig.jayActive && (section.screens || section.definition.group === "Layout")
            visible: section.rows.length > 0 || section.jayIntro
            width: root.innerWidth
            spacing: NihilStyle.s(10)

            Row {
                x: NihilStyle.s(4)
                spacing: NihilStyle.s(10)
                NDisplay {
                    width: Math.max(0, section.width - NihilStyle.s(8))
                    text: Translation.tr(section.definition.title ?? "")
                    size: NihilStyle.s(20)
                    font.weight: Font.DemiBold
                    color: NihilStyle.text
                }
            }

            Column {
                visible: section.jayIntro
                width: section.width
                spacing: NihilStyle.s(8)
                NText {
                    width: parent.width
                    text: CompositorConfig.jayCompatibility
                    wrapMode: Text.WordWrap
                }
                NButton {
                    label: Translation.tr("Control Center")
                    onClicked: CompositorConfig.openJayControlCenter()
                }
            }

            // Which screen the rows below set, with more than one.
            Row {
                visible: section.screens && CompositorConfig.outputs.length > 1
                spacing: NihilStyle.s(6)
                Repeater {
                    model: section.screens ? CompositorConfig.outputs : []
                    delegate: NButton {
                        required property var modelData
                        label: CompositorConfig.screenName(modelData)
                        highlighted: CompositorConfig.output?.name === modelData.name
                        onClicked: CompositorConfig.applyDisplay("screen", modelData.name)
                    }
                }
            }

            NText {
                visible: section.screens && CompositorConfig.jayActive && CompositorConfig.error.length > 0
                width: section.width
                text: CompositorConfig.error
                wrapMode: Text.WordWrap
            }

            // A screen change that may have left nothing to see goes back by itself unless it is kept.
            NInset {
                visible: section.screens && CompositorConfig.pending !== null
                width: section.width
                height: NihilStyle.s(62)
                radius: NihilStyle.r(22)
                highlighted: 0.7
                NText {
                    x: NihilStyle.s(20)
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x - keep.width - revert.width - NihilStyle.s(40)
                    text: Translation.tr("Keep this display setting? It goes back in %1 s.").arg(CompositorConfig.secondsLeft)
                    elide: Text.ElideRight
                    font.weight: Font.Medium
                }
                NButton {
                    id: revert
                    anchors.right: keep.left
                    anchors.rightMargin: NihilStyle.s(6)
                    anchors.verticalCenter: parent.verticalCenter
                    label: Translation.tr("Revert")
                    onClicked: CompositorConfig.revertDisplay()
                }
                NButton {
                    id: keep
                    anchors.right: parent.right
                    anchors.rightMargin: NihilStyle.s(12)
                    anchors.verticalCenter: parent.verticalCenter
                    label: Translation.tr("Keep")
                    highlighted: true
                    onClicked: CompositorConfig.keepDisplay()
                }
            }

            RowSheet {
                rows: section.rows
                host: root.host
            }
        }
    }
}
