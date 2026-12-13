pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "Learn.js" as Learn

ColumnLayout {
    id: root
    required property var colors
    property string page: ""
    property string query: ""
    property string distro: ""
    property string ecosystem: ""
    property string expandedId: ""
    property string copiedId: ""
    signal navigate(string page)
    readonly property var topics: ecosystem ? Learn.packageTopics(ecosystem) : Learn.search(query,page,distro)
    spacing: 8
    Timer { id: copied; interval: 1400; onTriggered: root.copiedId="" }
    Text {
        Layout.fillWidth: true
        visible: root.page==="packages" && !root.ecosystem
        text: root.distro ? "Detected system: "+(root.distro==="nixos" ? "NixOS" : root.distro==="arch" ? "Arch Linux" : root.distro)+". Matching guidance appears first." : "Choose guidance for your own Linux distribution."
        color: root.colors.muted; font.pixelSize: 12; wrapMode: Text.WordWrap
    }
    Text { Layout.fillWidth: true; visible: root.topics.length===0; text: "No matching topics."; color: root.colors.muted; font.pixelSize: 13 }
    Repeater {
        model: root.topics
        delegate: Rectangle {
            id: card
            required property var modelData
            readonly property bool expanded: root.page!=="faq" || root.expandedId===modelData.id || !!root.query
            Layout.fillWidth: true
            implicitHeight: contents.implicitHeight+24
            color: root.colors.field; border.color: root.colors.border; radius: 6
            ColumnLayout {
                id: contents
                x: 14; y: 12; width: parent.width-28; spacing: 9
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: card.modelData.title
                        color: root.colors.ink; font.family: root.colors.font
                        font.pixelSize: 14; font.weight: Font.DemiBold; wrapMode: Text.WordWrap
                        TapHandler { enabled: root.page==="faq"; onTapped: root.expandedId=card.expanded ? "" : card.modelData.id }
                    }
                    Tile {
                        visible: root.page==="faq"
                        colors: root.colors; glyph: card.expanded ? "expand_less" : "expand_more"; hint: card.expanded ? "Collapse answer" : "Expand answer"
                        implicitWidth: 32; implicitHeight: 26
                        onClicked: root.expandedId=card.expanded ? "" : card.modelData.id
                    }
                }
                Text {
                    Layout.fillWidth: true; visible: card.expanded && !root.ecosystem && card.modelData.page==="packages" && !!card.modelData.ecosystem
                    text: "Guide: "+({nixos:"NixOS",arch:"Arch Linux",fedora:"Fedora",void:"Void Linux",flatpak:"Flatpak"})[card.modelData.ecosystem]+(root.distro && card.modelData.ecosystem!=="flatpak" && card.modelData.ecosystem!==root.distro ? " · Different distribution" : "")
                    color: root.colors.accent; font.pixelSize: 11
                }
                Text {
                    Layout.fillWidth: true; visible: card.expanded
                    text: card.modelData.body; textFormat: Text.PlainText
                    wrapMode: Text.WordWrap; lineHeight: 1.2; font.pixelSize: 13; color: root.colors.muted
                }
                Rectangle {
                    Layout.fillWidth: true
                    visible: card.expanded && !!card.modelData.command
                    implicitHeight: commandRow.implicitHeight+16
                    radius: 5; color: root.colors.panel; border.color: root.colors.border
                    RowLayout {
                        id: commandRow
                        x: 10; y: 8; width: parent.width-20
                        Text { Layout.fillWidth: true; text: card.modelData.command || ""; font.family: card.modelData.page==="learn" ? root.colors.font : "monospace"; font.pixelSize: 12; color: root.colors.ink; wrapMode: Text.WrapAnywhere; textFormat: Text.PlainText }
                        Tile {
                            visible: card.modelData.page!=="learn"; colors: root.colors; glyph: "content_copy"; text: root.copiedId===card.modelData.id ? "Copied" : "Copy"
                            onClicked: { Quickshell.clipboardText=card.modelData.command; root.copiedId=card.modelData.id; copied.restart() }
                        }
                    }
                }
                Tile {
                    visible: card.expanded && root.page==="faq" && ["install","admin","whykeys","recover"].includes(card.modelData.id)
                    colors: root.colors; text: "Read more"; glyph: "arrow_forward"
                    onClicked: root.navigate(({install:"packages",admin:"terminal",whykeys:"learn",recover:"recovery"})[card.modelData.id])
                }
            }
        }
    }
}
