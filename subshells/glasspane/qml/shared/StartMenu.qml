pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R
import "AppModel.js" as Apps

Rectangle {
    id: root
    required property var prefs
    required property var colors
    property string output: ""
    property bool preview: false
    property bool allApps: false
    property bool powerOpen: false
    property string selectedApp: ""
    property string query: ""
    signal closeRequested()
    signal settingsRequested()
    readonly property string term: query.trim().toLowerCase()
    readonly property var pins: prefs.startPins.map(id=>R.Dock.entryFor(id)).filter(a=>a && !a.noDisplay)
    readonly property var recents: Array.from(prefs.value.recent).map(id=>R.Dock.entryFor(id)).filter(a=>a && !a.noDisplay).slice(0,6)
    readonly property var results: Apps.search(prefs.apps,term)
    readonly property bool listing: allApps || term.length>0
    radius: 9
    color: colors.panel
    border.color: colors.border
    clip: true
    implicitWidth: 640
    implicitHeight: listing ? 650 : Math.max(300,Math.min(650,188+Math.ceil(pins.length/6)*82+(prefs.value.showRecommended ? 168 : 0)))
    function focusSearch() { search.forceActiveFocus() }
    function run(app) { if (app && !preview) { prefs.launch(app); closeRequested() } }
    function power(action) {
        if (preview) return
        closeRequested()
        if (action==="lock" || action==="suspend") R.SessionActions.run(action)
        else R.ShellState.askSessionAction(action,output)
    }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 76
            Rectangle {
                anchors.fill: parent
                anchors.margins: 32
                anchors.topMargin: 22
                anchors.bottomMargin: 16
                radius: 18
                color: root.colors.field
                border.color: root.colors.border
                Rectangle { anchors.bottom: parent.bottom; anchors.bottomMargin: 1; anchors.horizontalCenter: parent.horizontalCenter; width: parent.width-26; height: 2; radius: 1; color: search.activeFocus ? root.colors.accent : "transparent" }
                Glyph { id: searchIcon; text: "search"; color: root.colors.muted; font.pixelSize: 19; anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter }
                TextField {
                    id: search
                    anchors.left: searchIcon.right; anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom
                    leftPadding: 10
                    color: root.colors.ink
                    font.family: root.colors.font
                    font.pixelSize: 13
                    placeholderText: "Search for apps"
                    placeholderTextColor: root.colors.muted
                    background: Item {}
                    onTextEdited: root.query=text
                    Keys.onDownPressed: { if (root.listing && list.count) { list.forceActiveFocus(); list.currentIndex=0 } else grid.forceActiveFocus() }
                    Keys.onReturnPressed: if (root.term && root.results.length) root.run(root.results[0])
                    Keys.onEscapePressed: if (text.length) { text=""; root.query="" } else root.closeRequested()
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 34
            Layout.rightMargin: 34
            Layout.preferredHeight: 38
            Text { Layout.fillWidth: true; text: root.term ? "Search results" : root.allApps ? "All apps" : "Pinned"; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 15; font.weight: Font.DemiBold }
            Tile { colors: root.colors; text: root.allApps ? "Back" : "All apps"; glyph: root.allApps ? "chevron_left" : "chevron_right"; visible: !root.term; implicitWidth: 88; implicitHeight: 30; background: Rectangle { radius: 4; color: parent.hovered ? root.colors.hover : root.colors.field; border.color: root.colors.border } onClicked: root.allApps=!root.allApps }
        }
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 28
            visible: !root.listing
            model: root.pins
            cellWidth: width/6
            cellHeight: 82
            clip: true
            keyNavigationEnabled: true
            currentIndex: 0
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Button {
                id: app
                required property var modelData
                required property int index
                width: grid.cellWidth
                height: grid.cellHeight
                padding: 0
                hoverEnabled: true
                Accessible.name: modelData.name
                background: Item { Rectangle { anchors.fill: parent; anchors.margins: 4; radius: 5; color: app.hovered || app.visualFocus || (grid.activeFocus && grid.currentIndex===app.index) ? root.colors.hover : "transparent" } }
                contentItem: Item {
                    Column {
                        spacing: 7
                        anchors.centerIn: parent
                        width: parent.width-12
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; appId: app.modelData.id; width: 32; height: 32; ink: root.colors.muted }
                        Text { width: parent.width; text: app.modelData.name; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 11 }
                    }
                }
                onClicked: root.run(modelData)
                TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.selectedApp=app.modelData.id }
            }
            Keys.onReturnPressed: root.run(root.pins[currentIndex])
            Keys.onEscapePressed: root.closeRequested()
        }
        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 28
            Layout.rightMargin: 28
            visible: root.listing
            model: root.results
            clip: true
            currentIndex: 0
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Button {
                id: app
                required property var modelData
                required property int index
                width: list.width-8
                height: 45
                hoverEnabled: true
                background: Rectangle { radius: 4; color: app.hovered || (list.activeFocus && list.currentIndex===app.index) ? root.colors.hover : "transparent" }
                contentItem: Row {
                    spacing: 12
                    Icon { appId: app.modelData.id; width: 27; height: 27; ink: root.colors.muted; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: app.modelData.name; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                }
                onClicked: root.run(modelData)
                TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.selectedApp=app.modelData.id }
            }
            Keys.onReturnPressed: root.run(root.results[currentIndex])
            Keys.onEscapePressed: root.closeRequested()
        }
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 168
            visible: !root.listing && root.prefs.value.showRecommended
            ColumnLayout {
                anchors.fill: parent; anchors.leftMargin: 34; anchors.rightMargin: 34; anchors.topMargin: 4; anchors.bottomMargin: 8
                Text { text: "Recommended"; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 15; font.weight: Font.DemiBold }
                Text { visible: root.recents.length===0; Layout.fillWidth: true; Layout.fillHeight: true; text: "Your recently opened apps will appear here."; color: root.colors.muted; font.family: root.colors.font; font.pixelSize: 12; verticalAlignment: Text.AlignVCenter }
                GridLayout {
                    visible: root.recents.length>0
                    Layout.fillWidth: true; Layout.fillHeight: true; columns: 2; rowSpacing: 2; columnSpacing: 8
                    Repeater {
                        model: root.recents
                        delegate: Button {
                            id: recent
                            required property var modelData
                            Layout.fillWidth: true; Layout.preferredHeight: 33
                            background: Rectangle { radius: 4; color: recent.hovered ? root.colors.hover : "transparent" }
                            contentItem: Row {
                                spacing: 9
                                Icon { appId: recent.modelData.id; width: 26; height: 26; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: recent.modelData.name; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter; width: Math.max(0,recent.width-46); elide: Text.ElideRight }
                            }
                            onClicked: root.run(modelData)
                        }
                    }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            color: root.colors.footer
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 32; anchors.rightMargin: 32
                Rectangle { width: 30; height: 30; radius: 15; color: root.colors.hover; Glyph { anchors.centerIn: parent; text: "person"; font.pixelSize: 21; color: root.colors.muted } }
                Text { Layout.fillWidth: true; text: R.Session.user; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 13 }
                Tile { colors: root.colors; width: 36; height: 36; hint: "Glasspane Settings"; contentItem: Item { SystemIcon { anchors.centerIn: parent; name: "settings"; dark: root.colors.dark; width: 18; height: 18 } } onClicked: { if (!root.preview) root.settingsRequested() } }
                Tile { colors: root.colors; width: 36; height: 36; hint: "Power"; contentItem: Item { SystemIcon { anchors.centerIn: parent; name: "power"; dark: root.colors.dark; width: 18; height: 18 } } selected: root.powerOpen; onClicked: root.powerOpen=!root.powerOpen }
            }
        }
    }
    Rectangle {
        visible: root.powerOpen || !!root.selectedApp
        anchors.right: parent.right; anchors.rightMargin: 24; anchors.bottom: parent.bottom; anchors.bottomMargin: 64
        width: 196; height: choices.implicitHeight+12; color: root.colors.panel; radius: 7; border.color: root.colors.border
        Column {
            id: choices
            anchors.fill: parent; anchors.margins: 6
            Repeater {
                model: root.selectedApp ? [
                    {name: root.prefs.startPins.includes(R.Dock.canonicalId(root.selectedApp)) ? "Unpin from Start" : "Pin to Start",id:"start",icon:"push_pin"},
                    {name: root.prefs.taskPins.includes(R.Dock.canonicalId(root.selectedApp)) ? "Unpin from taskbar" : "Pin to taskbar",id:"task",icon:"push_pin"},
                    {name:"Close menu",id:"dismiss",icon:"close"}
                ] : [{name:"Lock",id:"lock",icon:"lock"},{name:"Sleep",id:"suspend",icon:"bedtime"},{name:"Sign out",id:"logout",icon:"logout"},{name:"Shut down",id:"shutdown",icon:"power_settings_new"},{name:"Restart",id:"reboot",icon:"restart_alt"}]
                delegate: Tile {
                    required property var modelData
                    colors: root.colors; width: choices.width; text: modelData.name; glyph: modelData.icon
                    onClicked: {
                        if(root.selectedApp) { if(modelData.id!=="dismiss") root.prefs.togglePin(root.selectedApp,modelData.id==="task"); root.selectedApp="" }
                        else root.power(modelData.id)
                    }
                }
            }
        }
    }
}
