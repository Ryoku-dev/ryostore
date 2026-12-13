pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    required property var colors
    property bool preview: false
    property bool motion: true
    property string query: ""
    property var pinned: []
    property var recent: []
    signal closeRequested()
    signal pinRequested(string id)
    signal launchRequested(var app)
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    readonly property string term: query.trim().toLowerCase()
    readonly property var entries: term === "" ? [] : apps.filter(a =>
        (String(a.name)+" "+String(a.genericName || "")+" "+String(a.id)).toLowerCase().includes(term)
    ).sort((a,b) => {
        const score = app => String(app.name).toLowerCase() === term ? 0 : String(app.name).toLowerCase().startsWith(term) ? 1 : 2
        return score(a)-score(b) || String(a.name).localeCompare(String(b.name))
    })
    readonly property real resultsHeight: term === "" ? 0 : Math.min(Math.max(0,height-72), Math.max(54,Math.min(7,entries.length)*48+12))
    function focusSearch() { search.forceActiveFocus() }
    function launch(app) { if (app && !preview) launchRequested(app) }
    onEntriesChanged: if (list) list.currentIndex = entries.length ? 0 : -1

    Rectangle {
        x: 4; y: 5; width: parent.width-8; height: 66+results.height
        color: "#49000000"
        radius: 4
    }
    Rectangle {
        id: frame
        width: parent.width
        height: 66
        color: root.colors.paper
        border.color: root.colors.rule
        border.width: 1
        Rectangle { anchors.fill: parent; anchors.margins: 4; color: "transparent"; border.color: root.colors.rule; opacity: 0.6 }
        MouseArea { anchors.fill: parent }
        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12
            Text {
                text: "✷"
                color: root.colors.red
                font.pixelSize: 25
                font.family: root.colors.serif
            }
            TextField {
                id: search
                Layout.fillWidth: true
                Layout.fillHeight: true
                text: root.query
                placeholderText: "Seek an application…"
                placeholderTextColor: root.colors.muted
                color: root.colors.ink
                font.family: root.colors.serif
                font.pixelSize: 20
                selectByMouse: true
                leftPadding: 4
                background: Item {}
                onTextEdited: root.query = text
                Keys.onDownPressed: if (list.count) list.currentIndex = Math.min(list.count-1,list.currentIndex+1)
                Keys.onUpPressed: if (list.count) list.currentIndex = Math.max(0,list.currentIndex-1)
                Keys.onReturnPressed: root.launch(root.entries[list.currentIndex])
                Keys.onEscapePressed: root.closeRequested()
            }
            Text {
                text: "ESC"
                font.family: root.colors.serif
                font.pixelSize: 10
                color: root.colors.muted
                TapHandler { onTapped: root.closeRequested() }
            }
        }
    }
    Rectangle {
        id: results
        y: frame.height-1
        width: parent.width
        height: root.resultsHeight
        visible: height > 0
        clip: true
        color: root.colors.paper
        border.color: root.colors.rule
        Behavior on height { enabled: root.motion; NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }
        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 6
            model: root.entries
            clip: true
            spacing: 1
            onCurrentIndexChanged: if (currentIndex >= 0) positionViewAtIndex(currentIndex,ListView.Contain)
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                width: list.width-9
                height: 47
                color: list.currentIndex === index || hover.hovered ? root.colors.shadow : "transparent"
                border.color: list.currentIndex === index ? root.colors.rule : "transparent"
                Behavior on color { enabled: root.motion; ColorAnimation { duration: 140 } }
                RowLayout {
                    anchors.fill: parent; anchors.margins: 8
                    spacing: 12
                    Image {
                        Layout.preferredWidth: 29; Layout.preferredHeight: 29
                        source: Quickshell.iconPath(row.modelData.icon || "application-x-executable", true)
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        Layout.fillWidth: true
                        text: row.modelData.name
                        font.family: root.colors.serif
                        font.pixelSize: 15
                        elide: Text.ElideRight
                        color: root.colors.ink
                    }
                    Text { visible: list.currentIndex === row.index; text: "↵"; color: root.colors.muted; font.pixelSize: 15 }
                }
                HoverHandler { id: hover }
                TapHandler { onTapped: { list.currentIndex = row.index; root.launch(row.modelData) } }
            }
            Text {
                anchors.centerIn: parent
                visible: list.count === 0 && root.term !== ""
                text: "No matching applications"
                color: root.colors.muted
                font.family: root.colors.serif
            }
        }
    }
}
