pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R
import "AppModel.js" as Apps
import "Learn.js" as Learn
Rectangle {
    id: root
    required property var colors
    required property var prefs
    signal closeRequested()
    signal settingsRequested()
    signal topicRequested(string id)
    readonly property var topics: query.trim() ? Learn.search(query,"","").slice(0,3) : []
    property string query: ""
    readonly property var results: Apps.search(prefs.apps,query).slice(0,60)
    readonly property bool settingsMatch: !query.trim() || "glasspane settings personalisation appearance dark light taskbar".includes(query.trim().toLowerCase())
    implicitWidth: 580; implicitHeight: 560
    radius: 9; color: colors.panel; border.color: colors.border; clip: true
    function focusSearch() { field.forceActiveFocus() }
    function launch(app) { if(app) { prefs.launch(app); closeRequested() } }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20; spacing: 12
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 42
            radius: 6; color: root.colors.field; border.color: root.colors.border
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 2; color: root.colors.accent; radius: 1 }
            Glyph { id: mag; anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: "search"; font.pixelSize: 20; color: root.colors.muted }
            TextField {
                id: field
                anchors.left: mag.right; anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom
                placeholderText: "Type here to search"; placeholderTextColor: root.colors.muted; color: root.colors.ink
                font.family: root.colors.font; font.pixelSize: 14; background: Item {}
                onTextEdited: { root.query=text; list.currentIndex=0 }
                Keys.onDownPressed: { list.forceActiveFocus(); list.currentIndex=0 }
                Keys.onReturnPressed: { if(root.results.length) root.launch(root.results[0]); else if(root.topics.length) root.topicRequested(root.topics[0].id); else if(root.settingsMatch) root.settingsRequested() }
                Keys.onEscapePressed: root.closeRequested()
            }
        }
        Text { text: root.query.trim() ? "Best match" : "Search your computer"; font.pixelSize: 16; font.weight: Font.DemiBold; color: root.colors.ink }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 76
            visible: root.query.trim() && root.results.length>0
            radius: 6; color: root.colors.field; border.color: root.colors.border
            RowLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 12
                Icon { appId: root.results[0]?.id || ""; Layout.preferredWidth: 40; Layout.preferredHeight: 40 }
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { Layout.fillWidth: true; text: root.results[0]?.name || ""; color: root.colors.ink; font.pixelSize: 15; elide: Text.ElideRight }
                    Text { text: "App"; color: root.colors.muted; font.pixelSize: 12 }
                }
                Tile { colors: root.colors; glyph: "open_in_new"; text: "Open"; onClicked: root.launch(root.results[0]) }
            }
        }
        Tile { Layout.fillWidth: true; visible: root.settingsMatch; colors: root.colors; glyph: "settings"; text: "Glasspane Settings"; onClicked: root.settingsRequested() }
        Repeater {
            model: root.topics
            delegate: Tile {
                required property var modelData
                Layout.fillWidth: true; colors: root.colors; glyph: "school"; text: modelData.title
                onClicked: root.topicRequested(modelData.id)
            }
        }
        Text { text: "Apps"; font.pixelSize: 14; font.weight: Font.DemiBold; color: root.colors.ink }
        ListView {
            id: list
            Layout.fillWidth: true; Layout.fillHeight: true
            clip: true; model: root.results; currentIndex: 0
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Button {
                id: row
                required property var modelData
                required property int index
                width: list.width-8; height: 44; hoverEnabled: true
                background: Rectangle { radius: 5; color: row.hovered || (list.activeFocus && list.currentIndex===row.index) ? root.colors.hover : "transparent" }
                contentItem: Row {
                    spacing: 10
                    Icon { appId: row.modelData.id; width: 27; height: 27; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: row.modelData.name; width: row.width-55; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 13; color: root.colors.ink }
                }
                onClicked: root.launch(modelData)
            }
            Keys.onReturnPressed: root.launch(root.results[currentIndex])
            Keys.onEscapePressed: root.closeRequested()
            Text { anchors.centerIn: parent; visible: list.count===0; text: "No matching apps"; color: root.colors.muted }
        }
    }
}
