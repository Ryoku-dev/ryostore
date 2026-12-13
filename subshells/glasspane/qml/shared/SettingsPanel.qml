pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "Learn.js" as Learn
import shell.services as R

Rectangle {
    id: root
    required property var colors
    required property var prefs
    signal closeRequested()
    signal shortcutsRequested()
    readonly property bool compact: width < 760
    property int page: 0
    property string query: ""
    property string initialTopic: ""
    property string distro: ""
    property string confirmAction: ""
    readonly property var pages: [
        {id:"appearance",name:"Personalisation",icon:"palette",terms:"theme light dark system tint frost transparency accent animation"},
        {id:"taskbar",name:"Taskbar",icon:"dock_to_bottom",terms:"floating alignment icons workspace keyboard clock tray connectivity preview"},
        {id:"start",name:"Start menu",icon:"apps",terms:"pins pinned apps recommended reorder"},
        {id:"learn",name:"Learn Ryoku",icon:"school",terms:"tiling window manager workspaces shortcuts getting started"},
        {id:"terminal",name:"Terminal basics",icon:"terminal",terms:"commands navigation files sudo grep"},
        {id:"packages",name:"Installing applications",icon:"download",terms:"pacman nixos arch fedora dnf void xbps flatpak packages"},
        {id:"faq",name:"Frequently asked questions",icon:"quiz",terms:"FAQ questions help"},
        {id:"recovery",name:"Help and recovery",icon:"help_outline",terms:"reset restore restart logs terminal troubleshooting"}
    ]
    readonly property var matchingPages: pages.filter(p=>(p.name+" "+p.terms).toLowerCase().includes(query.trim().toLowerCase()))
    function navigate(id) {
        const index=pages.findIndex(p=>p.id===id)
        if(index<0) return
        page=index; query=""; searchField.text=""; compactSearch.text=""; scroll.contentY=0
    }
    function openTopic(id) {
        const topic=Learn.entries.find(t=>t.id===id)
        if(topic) { navigate(topic.page); query=topic.title; searchField.text=topic.title; compactSearch.text=topic.title }
        else if(id) navigate(id)
    }
    property bool ready: false
    onInitialTopicChanged: if(ready && initialTopic) openTopic(initialTopic)
    Component.onCompleted: { ready=true; if(initialTopic) openTopic(initialTopic) }
    FileView {
        id: osInfo
        path: "/etc/os-release"
        blockLoading: true
        printErrors: false
        onLoaded: root.distro=Learn.distroId(text())
        Component.onCompleted: root.distro=Learn.distroId(text())
    }
    implicitWidth: 1040; implicitHeight: 720
    color: colors.panel; radius: 9; border.color: colors.border; clip: true
    MouseArea { anchors.fill: parent }
    component Heading: Text {
        color: root.colors.ink
        font.family: root.colors.font
        font.pixelSize: 14
        font.weight: Font.DemiBold
        Layout.fillWidth: true
    }
    component SettingRow: Rectangle {
        id: card
        property string title: ""
        property string description: ""
        property string glyph: "settings"
        default property alias controls: controlSlot.data
        Layout.fillWidth: true
        implicitHeight: 70
        radius: 6; color: root.colors.field; border.color: root.colors.border
        RowLayout {
            anchors.fill: parent; anchors.margins: 14; spacing: 12
            Glyph { visible: !root.compact && !!card.glyph; text: card.glyph; font.pixelSize: 23; color: root.colors.ink }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 3
                Text { Layout.fillWidth: true; text: card.title; font.pixelSize: 13; color: root.colors.ink; elide: Text.ElideRight }
                Text { Layout.fillWidth: true; text: card.description; font.pixelSize: 11; color: root.colors.muted; elide: Text.ElideRight; visible: !!text }
            }
            RowLayout { id: controlSlot; spacing: 5 }
        }
    }
    component ToggleRow: SettingRow {
        id: toggle
        required property string setting
        Switch {
            id: sw
            checked: !!root.prefs.value[toggle.setting]
            onToggled: root.prefs.set(toggle.setting,checked)
            indicator: Rectangle {
                implicitWidth: 39; implicitHeight: 20
                x: sw.leftPadding; y: (sw.height-height)/2
                radius: 10; color: sw.checked ? root.colors.accent : root.colors.panel
                border.color: sw.checked ? root.colors.accent : root.colors.muted
                Rectangle { x: sw.checked ? parent.width-width-3 : 3; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13; radius: 7; color: sw.checked ? root.colors.accentText : root.colors.muted }
            }
        }
    }
    component Choice: Tile {
        colors: root.colors
        implicitHeight: 32
    }
    ColumnLayout {
        anchors.fill: parent; spacing: 0
        RowLayout {
            Layout.fillWidth: true; Layout.preferredHeight: 44; Layout.leftMargin: 16; Layout.rightMargin: 8
            Glyph { text: "settings"; font.pixelSize: 17; color: root.colors.muted }
            Text { Layout.fillWidth: true; text: "Glasspane Settings"; color: root.colors.ink; font.pixelSize: 12 }
            Tile { colors: root.colors; glyph: "close"; hint: "Close settings"; onClicked: root.closeRequested() }
        }
        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
            Rectangle {
                Layout.preferredWidth: root.compact ? 58 : Math.min(250,root.width*0.27); Layout.fillHeight: true; color: root.colors.panel
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: root.compact ? 6 : 12; spacing: 7
                    RowLayout {
                        Layout.fillWidth: true; Layout.bottomMargin: 8; visible: !root.compact
                        Rectangle { width: 42; height: 42; radius: 21; color: root.colors.hover; Glyph { anchors.centerIn: parent; text: "person"; font.pixelSize: 26; color: root.colors.muted } }
                        ColumnLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: R.Session.user; color: root.colors.ink; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight }
                            Text { text: "Local account"; color: root.colors.muted; font.pixelSize: 11 }
                        }
                    }
                    TextField {
                        id: searchField
                        visible: !root.compact
                        Layout.fillWidth: true; Layout.preferredHeight: 36; Layout.bottomMargin: 10
                        placeholderText: "Find a setting or topic"; placeholderTextColor: root.colors.muted
                        color: root.colors.ink; font.pixelSize: 12
                        background: Rectangle { radius: 5; color: root.colors.field; border.color: searchField.activeFocus ? root.colors.accent : root.colors.border }
                        onTextEdited: { root.query=text; compactSearch.text=text; scroll.contentY=0 }
                        Keys.onEscapePressed: { if(text) { text=""; compactSearch.text=""; root.query="" } else root.closeRequested() }
                    }
                    Repeater {
                        model: root.pages
                        delegate: Button {
                            id: nav
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true; Layout.preferredHeight: 38; hoverEnabled: true
                            Accessible.name: nav.modelData.name
                            ToolTip.visible: root.compact && nav.hovered
                            ToolTip.text: nav.modelData.name
                            background: Rectangle {
                                radius: 5; color: root.page===nav.index || nav.hovered ? root.colors.hover : "transparent"
                                Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; height: 19; width: 3; radius: 2; color: root.colors.accent; visible: root.page===nav.index }
                            }
                            contentItem: Row {
                                anchors.centerIn: root.compact ? parent : undefined
                                spacing: 10
                                Glyph { text: nav.modelData.icon; color: root.colors.ink; font.pixelSize: 19; anchors.verticalCenter: parent.verticalCenter }
                                Text { visible: !root.compact; text: nav.modelData.name; color: root.colors.ink; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
                            }
                            onClicked: root.navigate(modelData.id)
                        }
                    }
                    Item { Layout.fillHeight: true }
                    Text { visible: !root.compact; text: "Glasspane · Ryoku"; color: root.colors.muted; font.pixelSize: 11 }
                }
            }
            Flickable {
                id: scroll
                Layout.fillWidth: true; Layout.fillHeight: true
                contentWidth: width; contentHeight: body.implicitHeight+40; clip: true
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                ColumnLayout {
                    id: body
                    x: root.compact ? 10 : 18; y: 12; width: scroll.width-(root.compact ? 20 : 38); spacing: 9
                    TextField {
                        id: compactSearch
                        visible: root.compact
                        Layout.fillWidth: true; Layout.preferredHeight: 36
                        placeholderText: "Find a setting or topic"; placeholderTextColor: root.colors.muted
                        color: root.colors.ink; font.pixelSize: 12
                        background: Rectangle { radius: 5; color: root.colors.field; border.color: compactSearch.activeFocus ? root.colors.accent : root.colors.border }
                        onTextEdited: { root.query=text; searchField.text=text; scroll.contentY=0 }
                        Keys.onEscapePressed: { if(text) { text=""; searchField.text=""; root.query="" } else root.closeRequested() }
                    }
                    Text { Layout.fillWidth: true; text: root.query.trim() ? "Search results" : root.pages[root.page].name; font.pixelSize: root.compact ? 22 : 27; wrapMode: Text.WordWrap; font.weight: Font.Medium; color: root.colors.ink; Layout.bottomMargin: 12 }
                    Loader {
                        Layout.fillWidth: true
                        sourceComponent: root.query.trim() ? results : [appearance,taskbar,start,learn,terminal,packages,faq,help][root.page]
                    }
                }
            }
        }
    }
    Component {
        id: appearance
        ColumnLayout {
            spacing: 9
            Heading { text: "Choose your mode" }
            RowLayout {
                Layout.fillWidth: true; spacing: 12
                Repeater {
                    model: [{id:"light",name:"Light",bg:"#f2f5fa",ink:"#202020"},{id:"dark",name:"Dark",bg:"#242424",ink:"#f5f5f5"},{id:"system",name:"System",bg:"#7796b7",ink:"#ffffff"}]
                    delegate: Button {
                        id: preview
                        required property var modelData
                        Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.minimumWidth: 0; Layout.preferredHeight: 112; hoverEnabled: true
                        background: Rectangle { color: root.colors.field; radius: 6; border.color: root.prefs.value.appearance===preview.modelData.id ? root.colors.accent : root.colors.border; border.width: root.prefs.value.appearance===preview.modelData.id ? 2 : 1 }
                        contentItem: Column {
                            spacing: 8
                            Rectangle {
                                width: parent.width; height: 72; radius: 4; color: preview.modelData.bg
                                Rectangle { x: 8; y: 8; width: parent.width*0.62; height: 45; radius: 3; color: Qt.alpha(preview.modelData.ink,0.14); Rectangle { x: 6; y: 7; width: parent.width*0.6; height: 4; radius: 2; color: Qt.alpha(preview.modelData.ink,0.5) } }
                                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 13; color: Qt.alpha(preview.modelData.ink,0.18); Row { anchors.centerIn: parent; spacing: 3; Repeater { model: 4; delegate: Rectangle { width: 5; height: 5; radius: 1; color: "#398bd1" } } } }
                            }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: preview.modelData.name; font.pixelSize: 12; color: root.colors.ink }
                        }
                        onClicked: root.prefs.set("appearance",modelData.id)
                    }
                }
            }
            ToggleRow { title: "Frosted appearance"; description: "Subtle neutral tint (no compositor blur)"; glyph: "blur_on"; setting: "frosted" }
            SettingRow {
                title: "Tint intensity"; description: "Adjust the subtle cool undertone"; glyph: "water_drop"
                FluentSlider { id: tintSlider; objectName: "tintSlider"; colors: root.colors; Layout.preferredWidth: 140; from: 0; to: 1; stepSize: 0.05; value: root.prefs.value.tintStrength; onMoved: if(!pressed) root.prefs.set("tintStrength",value); onPressedChanged: if(!pressed) root.prefs.set("tintStrength",value) }
                Text { text: Math.round(tintSlider.value*100)+"%"; color: root.colors.muted; font.pixelSize: 11 }
            }
            ToggleRow { title: "Transparency effects"; description: "Let the desktop show through the taskbar"; glyph: "opacity"; setting: "translucent" }
            SettingRow {
                title: "Accent colour"; description: "Choose Glasspane blue or follow Ryoku"; glyph: "palette"
                Choice { text: "Blue"; selected: root.prefs.value.accentChoice==="blue"; onClicked: root.prefs.set("accentChoice","blue") }
                Choice { text: "System"; selected: root.prefs.value.accentChoice==="system"; onClicked: root.prefs.set("accentChoice","system") }
            }
            ToggleRow { title: "Animation effects"; description: "Animate panel opening and window indicators"; glyph: "animation"; setting: "animations" }
        }
    }
    Component {
        id: taskbar
        ColumnLayout {
            spacing: 9
            ToggleRow { title: "Floating taskbar"; description: "Leave a small gap around the taskbar"; glyph: "dock_to_bottom"; setting: "floating" }
            SettingRow {
                title: "Taskbar alignment"; glyph: "align_horizontal_center"
                Choice { text: "Left"; selected: !root.prefs.value.centered; onClicked: root.prefs.set("centered",false) }
                Choice { text: "Centre"; selected: root.prefs.value.centered; onClicked: root.prefs.set("centered",true) }
            }
            SettingRow {
                title: "Taskbar size"; glyph: "height"
                FluentSlider { id: heightSlider; objectName: "heightSlider"; colors: root.colors; Layout.preferredWidth: 140; from: 40; to: 64; stepSize: 2; value: root.prefs.value.taskbarHeight; onMoved: if(!pressed) root.prefs.set("taskbarHeight",Math.round(value)); onPressedChanged: if(!pressed) root.prefs.set("taskbarHeight",Math.round(value)) }
                Text { text: Math.round(heightSlider.value)+" px"; color: root.colors.muted; font.pixelSize: 11 }
            }
            SettingRow {
                title: "Application icon size"; glyph: "photo_size_select_small"
                FluentSlider { id: iconSlider; objectName: "iconSlider"; colors: root.colors; Layout.preferredWidth: 140; from: 20; to: 32; stepSize: 2; value: root.prefs.value.iconSize; onMoved: if(!pressed) root.prefs.set("iconSize",Math.round(value)); onPressedChanged: if(!pressed) root.prefs.set("iconSize",Math.round(value)) }
                Text { text: Math.round(iconSlider.value)+" px"; color: root.colors.muted; font.pixelSize: 11 }
            }
            ToggleRow { title: "Workspace counter"; description: "See occupied and active desktops"; glyph: "desktop_windows"; setting: "showCounter" }
            ToggleRow { title: "Search"; glyph: "search"; setting: "showSearch" }
            ToggleRow { title: "Task view"; glyph: "space_dashboard"; setting: "showWorkspaces" }
            ToggleRow { title: "Keyboard guide"; glyph: "keyboard"; setting: "showKeyboard" }
            ToggleRow { title: "Connectivity and sound"; glyph: "wifi"; setting: "showConnectivity" }
            ToggleRow { title: "Clock and date"; glyph: "schedule"; setting: "showClock" }
            ToggleRow { title: "Hidden tray icons"; glyph: "expand_less"; setting: "showTray" }
            ToggleRow { title: "Window hover previews"; glyph: "web_asset"; setting: "hoverPreviews" }
        }
    }
    Component {
        id: start
        ColumnLayout {
            spacing: 9
            ToggleRow { title: "Recommended apps"; description: "Show recently opened applications"; glyph: "history"; setting: "showRecommended" }
            Heading { text: "Pinned applications" }
            Repeater {
                model: root.prefs.apps
                delegate: SettingRow {
                    id: pin
                    required property var modelData
                    title: modelData.name; description: "Application"; glyph: ""
                    implicitHeight: 56
                    Icon { appId: pin.modelData.id; Layout.preferredWidth: 25; Layout.preferredHeight: 25 }
                    Choice { text: "Start"; selected: root.prefs.startPins.includes(R.Dock.canonicalId(pin.modelData.id)); onClicked: root.prefs.togglePin(pin.modelData.id,false) }
                    Choice { text: "Taskbar"; selected: root.prefs.taskPins.includes(R.Dock.canonicalId(pin.modelData.id)); onClicked: root.prefs.togglePin(pin.modelData.id,true) }
                    Choice { glyph: "arrow_back"; hint: "Move taskbar pin left"; visible: root.prefs.taskPins.includes(R.Dock.canonicalId(pin.modelData.id)); onClicked: root.prefs.movePin(R.Dock.canonicalId(pin.modelData.id),-1) }
                    Choice { glyph: "arrow_forward"; hint: "Move taskbar pin right"; visible: root.prefs.taskPins.includes(R.Dock.canonicalId(pin.modelData.id)); onClicked: root.prefs.movePin(R.Dock.canonicalId(pin.modelData.id),1) }
                }
            }
        }
    }
    Component {
        id: results
        ColumnLayout {
            spacing: 8
            Repeater {
                model: root.matchingPages
                delegate: SettingRow {
                    required property var modelData
                    title: modelData.name; description: "Settings page"; glyph: modelData.icon
                    Choice { text: "Open"; onClicked: root.navigate(modelData.id) }
                }
            }
            LearningPage { Layout.fillWidth: true; colors: root.colors; query: root.query; distro: root.distro; onNavigate: id=>root.navigate(id) }
        }
    }
    Component {
        id: learn
        ColumnLayout {
            spacing: 9
            SettingRow { title: "Your configured keyboard shortcuts"; description: "Search the live Ryoku shortcut inventory"; glyph: "keyboard"; Choice { text: "Open"; onClicked: root.shortcutsRequested() } }
            LearningPage { Layout.fillWidth: true; colors: root.colors; page: "learn" }
        }
    }
    Component { id: terminal; LearningPage { colors: root.colors; page: "terminal" } }
    Component { id: packages; PackagePage { colors: root.colors; distro: root.distro } }
    Component { id: faq; LearningPage { colors: root.colors; page: "faq"; onNavigate: id=>root.navigate(id) } }
    Component {
        id: help
        ColumnLayout {
            spacing: 9
            SettingRow { title: "Ryoku Settings"; description: "Configure the rest of your desktop"; glyph: "settings"; Choice { text: "Open"; onClicked: { root.closeRequested(); Quickshell.execDetached(["ryoku-shell","hub","open"]) } } }
            SettingRow {
                id: terminalRow
                title: "Open a terminal"; description: "Use an installed terminal application"; glyph: "terminal"
                readonly property var terminalApp: root.prefs.apps.find(a=>["kitty","foot","alacritty","ghostty","org.gnome.console","org.gnome.terminal","konsole","org.kde.konsole","xterm"].includes(String(a.id).toLowerCase().replace(/\.desktop$/,"")))
                Choice { text: "Open"; enabled: !!terminalRow.terminalApp; onClicked: { const app=root.prefs.apps.find(a=>["kitty","foot","alacritty","ghostty","org.gnome.console","org.gnome.terminal","konsole","org.kde.konsole","xterm"].includes(String(a.id).toLowerCase().replace(/\.desktop$/,""))); if(app) { root.prefs.launch(app); root.closeRequested() } } }
            }
            SettingRow { title: "Reload the Ryoku shell"; description: "Temporarily removes desktop controls"; glyph: "refresh"; Choice { text: "Reload"; onClicked: root.confirmAction="reload" } }
            SettingRow { title: "Reset Glasspane preferences"; description: "Only Glasspane is reset. A backup is kept."; glyph: "restart_alt"; Choice { text: "Reset"; onClicked: root.confirmAction="reset" } }
            SettingRow { title: "Restore previous preferences"; description: "Recover the last Glasspane reset backup"; glyph: "history"; Choice { text: "Restore"; enabled: Object.keys(root.prefs.value.resetBackup || {}).length>0; onClicked: root.confirmAction="restore" } }
            LearningPage { Layout.fillWidth: true; colors: root.colors; page: "recovery" }
            Heading { text: "About Glasspane" }
            Text { Layout.fillWidth: true; text: "Designed and maintained by aethctl. A familiar interface for Ryoku, not a replacement for your window manager."; wrapMode: Text.WordWrap; color: root.colors.muted; font.pixelSize: 12 }
        }
    }
    Rectangle {
        anchors.fill: parent; visible: !!root.confirmAction; color: "#66000000"; z: 100
        MouseArea { anchors.fill: parent }
        Rectangle {
            anchors.centerIn: parent; width: Math.min(parent.width-32,410); height: confirmation.implicitHeight+40
            color: root.colors.panel; border.color: root.colors.border; radius: 8
            ColumnLayout {
                id: confirmation
                x: 20; y: 20; width: parent.width-40; spacing: 14
                Text { Layout.fillWidth: true; text: root.confirmAction==="reload" ? "Reload Ryoku?" : root.confirmAction==="reset" ? "Reset Glasspane?" : "Restore preferences?"; color: root.colors.ink; font.pixelSize: 20; font.weight: Font.DemiBold }
                Text { Layout.fillWidth: true; text: root.confirmAction==="reload" ? "Save your work first. Desktop controls will briefly disappear." : root.confirmAction==="reset" ? "Your current Glasspane preferences, pins and recent apps will be backed up. Other Ryoku settings will not change." : "Replace current Glasspane preferences with the last reset backup."; wrapMode: Text.WordWrap; color: root.colors.muted; font.pixelSize: 13 }
                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.fillWidth: true }
                    Choice { text: "Cancel"; onClicked: root.confirmAction="" }
                    Choice { text: "Confirm"; selected: true; onClicked: { const action=root.confirmAction; root.confirmAction=""; if(action==="reset") root.prefs.reset(); else if(action==="restore") root.prefs.restore(); else { root.closeRequested(); Quickshell.execDetached(["ryoku-shell","reload"]) } } }
                }
            }
        }
    }
}
