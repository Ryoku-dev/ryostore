pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as R
Rectangle {
    id: root
    required property var colors
    property string output: ""
    signal closeRequested()
    property var categories: []
    property string query: ""
    property bool loaded: false
    property bool failed: false
    property bool essentials: false
    readonly property var rows: {
        const result=[]
        const term=query.trim().toLowerCase()
        for (const category of categories) {
            const matches=(category.binds || []).filter(b=>!b.disabled && (!root.essentials || /terminal|launcher|close window|full screen|float or tile|focus window|workspace|settings|screenshot|clipboard/i.test(b.desc || "")) && (category.name+" "+b.desc+" "+(b.keys || []).join(" ")).toLowerCase().includes(term))
            if(matches.length) {
                result.push({heading:true,title:category.name})
                for(const b of matches) result.push({heading:false,title:b.desc || "",keys:b.keys || [],hint:b.unhonored || b.hint || ""})
            }
        }
        return result
    }
    implicitWidth: 620; implicitHeight: 620
    radius: 9; color: colors.panel; border.color: colors.border
    MouseArea { anchors.fill: parent }
    Process {
        id: legend
        command: ["ryoku-hub","keybinds"]
        environment: Spawn.env
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.categories=JSON.parse(text).categories || []; root.loaded=true }
                catch(e) { root.failed=true }
            }
        }
        onExited: (code,status)=> { if(code!==0) root.failed=true }
    }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20; spacing: 12
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: "Keyboard shortcuts"; font.pixelSize: 22; font.weight: Font.DemiBold; color: root.colors.ink }
            Tile { colors: root.colors; glyph: "close"; hint: "Close"; onClicked: root.closeRequested() }
        }
        Text { Layout.fillWidth: true; text: "Learn your actual Ryoku shortcuts. Super is usually the Windows-logo key."; wrapMode: Text.WordWrap; font.pixelSize: 12; color: root.colors.muted }
        TextField {
            Layout.fillWidth: true; Layout.preferredHeight: 38
            placeholderText: "Find a shortcut"; placeholderTextColor: root.colors.muted; color: root.colors.ink
            background: Rectangle { radius: 5; color: root.colors.field; border.color: root.colors.border }
            onTextEdited: root.query=text
            Keys.onEscapePressed: root.closeRequested()
        }
        RowLayout {
            Layout.fillWidth: true
            Tile { colors: root.colors; text: "All shortcuts"; selected: !root.essentials; onClicked: root.essentials=false }
            Tile { colors: root.colors; text: "Essentials"; selected: root.essentials; onClicked: root.essentials=true }
            Item { Layout.fillWidth: true }
            Tile { colors: root.colors; glyph: "refresh"; hint: "Refresh shortcuts"; enabled: !legend.running; onClicked: { root.failed=false; legend.running=true } }
        }
        ListView {
            id: list
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 4
            model: root.rows
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Rectangle {
                id: line
                required property var modelData
                width: list.width-10; height: modelData.heading ? 33 : 48
                color: modelData.heading ? "transparent" : root.colors.field; radius: 5
                RowLayout {
                    anchors.fill: parent; anchors.margins: 8; spacing: 6
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 2
                        Text { Layout.fillWidth: true; text: line.modelData.title; elide: Text.ElideRight; color: root.colors.ink; font.pixelSize: line.modelData.heading ? 15 : 12; font.weight: line.modelData.heading ? Font.DemiBold : Font.Normal }
                        Text { Layout.fillWidth: true; visible: !!line.modelData.hint; text: line.modelData.hint || ""; elide: Text.ElideRight; color: root.colors.muted; font.pixelSize: 10 }
                    }
                    Repeater {
                        model: line.modelData.keys || []
                        delegate: Rectangle {
                            required property var modelData
                            implicitWidth: keyText.implicitWidth+12; implicitHeight: 25; radius: 4
                            color: root.colors.panel; border.color: root.colors.border
                            Text { id: keyText; anchors.centerIn: parent; text: String(modelData); font.pixelSize: 11; color: root.colors.ink }
                        }
                    }
                }
            }
            Text { anchors.centerIn: parent; visible: list.count===0; text: root.failed ? "Unable to load shortcuts. Open Ryoku's guide below." : root.loaded ? "No matching shortcuts" : "Reading shortcuts…"; color: root.colors.muted; font.pixelSize: 12 }
        }
        Tile { Layout.fillWidth: true; colors: root.colors; glyph: "open_in_new"; text: "Open Ryoku shortcut guide"; onClicked: { root.closeRequested(); R.ShellState.openKit(root.output,"keys","") } }
    }
}
