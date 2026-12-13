pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Shapes
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as Ui

Item {
    id: root
    required property var colors
    required property string output
    property bool preview: false
    property string selectedPath: ""
    property url selectedUrl: ""
    property string selectedName: ""
    property string directory: resolveDir("")
    property string statusText: ""
    readonly property var monitor: Quickshell.screens.find(s => s.name === output)
    readonly property real aspect: monitor && monitor.height > 0 ? monitor.width/monitor.height : 16/9
    readonly property int wallpaperCount: library.count
    readonly property int visibleThumbnails: grid.contentItem.children.length
    readonly property real galleryWidth: grid.width
    readonly property real previewAspect: previewFrame.width/Math.max(1,previewFrame.height)
    signal closeRequested()

    function resolveDir(value) {
        value = typeof value === "string" ? value : ""
        const home=Quickshell.env("HOME")
        return value.startsWith("~/") ? home+value.slice(1) : value.startsWith("/") ? value : Ui.Paths.picturesDir + "/Wallpapers"
    }
    function select(index) {
        if (index<0 || index>=library.count) return
        selectedPath=library.get(index,"filePath")
        selectedUrl=library.get(index,"fileUrl")
        selectedName=library.get(index,"fileName")
        grid.currentIndex=index
        statusText=""
    }
    Component.onCompleted: if (preview) directory=resolveDir(""); else locate.running=true

    Process {
        id: locate
        command: ["ryogami","settings","get","paths.wallpaper"]
        stdout: StdioCollector {}
        onExited: code => {
            try { root.selectedPath=""; root.selectedUrl=""; root.selectedName=""; root.directory=root.resolveDir(code===0 ? JSON.parse(stdout.text) : ""); if(library.status===FolderListModel.Ready && library.count>0) root.select(0) }
            catch (_) { root.directory=root.resolveDir("") }
        }
    }
    Process {
        id: apply
        command: ["ryogami","wallpaper","set"].concat(root.output ? ["--screen",root.output] : []).concat([root.selectedPath])
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: code => root.statusText=code===0 ? "Wallpaper applied" : "Ryogami could not apply wallpaper"
    }
    FolderListModel {
        id: library
        folder: root.directory ? "file://"+root.directory : ""
        nameFilters: ["*.png","*.jpg","*.jpeg","*.webp","*.avif"]
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name
        onStatusChanged: if (status===FolderListModel.Ready && count>0 && !root.selectedPath) root.select(0)
        onCountChanged: if (status===FolderListModel.Ready && count>0 && !root.selectedPath) root.select(0)
    }
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeWidth: 1.5
            strokeColor: root.colors.rule
            fillColor: root.colors.paper
            startX: 16; startY: 1
            PathLine { x: root.width-16; y: 1 }
            PathLine { x: root.width-1; y: 16 }
            PathLine { x: root.width-1; y: root.height-16 }
            PathLine { x: root.width-16; y: root.height-1 }
            PathLine { x: 16; y: root.height-1 }
            PathLine { x: 1; y: root.height-16 }
            PathLine { x: 1; y: 16 }
            PathLine { x: 16; y: 1 }
        }
    }
    Shape {
        anchors.fill: parent
        anchors.margins: 5
        ShapePath {
            strokeWidth: 0.8
            strokeColor: root.colors.rule
            fillColor: "transparent"
            startX: 12; startY: 1
            PathLine { x: root.width-22; y: 1 }
            PathLine { x: root.width-11; y: 12 }
            PathLine { x: root.width-11; y: root.height-22 }
            PathLine { x: root.width-22; y: root.height-11 }
            PathLine { x: 12; y: root.height-11 }
            PathLine { x: 1; y: root.height-22 }
            PathLine { x: 1; y: 12 }
            PathLine { x: 12; y: 1 }
        }
    }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 26
        spacing: 12
        RowLayout {
            Layout.fillWidth: true
            Text { text: "✧"; color: root.colors.rule; font.pixelSize: 31; font.family: root.colors.serif }
            Text {
                Layout.fillWidth: true
                text: "Arcane Wallpapers"
                font.family: root.colors.serif
                font.pixelSize: 27
                color: root.colors.ink
            }
            Text {
                text: "RYOGAMI   ·   "+library.count+" IMAGES"
                color: root.colors.muted
                font.family: root.colors.serif
                font.letterSpacing: 1
                font.pixelSize: 11
            }
            InkButton { colors: root.colors; text: "Ryogami"; enabled: !root.preview; onClicked: { Quickshell.execDetached(["ryogami","wallpaper","settings"]); root.closeRequested() } }
            InkButton { colors: root.colors; ornamental: true; text: "×"; Accessible.name: "Close wallpapers"; onClicked: root.closeRequested() }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 24
            Item {
                id: previewArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                Rectangle {
                    anchors.centerIn: previewFrame
                    width: previewFrame.width+18
                    height: previewFrame.height+18
                    color: root.colors.shadow
                    border.color: root.colors.rule
                    Rectangle { anchors.fill: parent; anchors.margins: 4; color: "transparent"; border.color: root.colors.rule }
                }
                Rectangle {
                    id: previewFrame
                    anchors.centerIn: parent
                    width: Math.max(0,Math.min(parent.width-24,(parent.height-24)*root.aspect))
                    height: width/root.aspect
                    color: root.colors.paper
                    border.color: root.colors.rule
                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        source: root.selectedUrl
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        sourceSize.width: 1280
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !root.selectedPath
                        text: library.count ? "Choose a wallpaper" : "No wallpapers found"
                        color: root.colors.ink
                        font.family: root.colors.serif
                    }
                }
            }
            ColumnLayout {
                Layout.preferredWidth: Math.min(245,root.width*0.26)
                Layout.maximumWidth: Math.min(245,root.width*0.26)
                Layout.fillHeight: true
                spacing: 12
                Item { Layout.fillHeight: true }
                Image {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 74
                    Layout.preferredHeight: 74
                    source: "art/gallery-star.svg"
                }
                Text {
                    Layout.fillWidth: true
                    text: root.selectedName ? root.selectedName.replace(/\.[^.]+$/,"").replace(/[-_]+/g," ").replace(/^./,c=>c.toUpperCase()) : "Select a wallpaper"
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    color: root.colors.ink
                    font.family: root.colors.serif
                    font.pixelSize: 19
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule; opacity: 0.5 }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.monitor ? root.monitor.width+" × "+root.monitor.height+"  ·  "+root.output : root.output
                    color: root.colors.muted
                    font.family: root.colors.serif
                    font.pixelSize: 12
                }
                InkButton { Layout.fillWidth: true; colors: root.colors; ornamental: true; marked: true; text: apply.running ? "Applying…" : "Apply wallpaper"; enabled: !root.preview && !!root.selectedPath && !apply.running; onClicked: apply.running=true }
                Text { Layout.fillWidth: true; visible: !!root.statusText; text: root.statusText; wrapMode: Text.WordWrap; color: root.colors.muted; font.family: root.colors.serif; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter }
                Item { Layout.fillHeight: true }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text { text: "◇"; color: root.colors.rule; font.pixelSize: 12 }
            Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
            Text { text: "THE COLLECTION"; color: root.colors.muted; font.family: root.colors.serif; font.pixelSize: 10; font.letterSpacing: 2 }
            Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
            Text { text: "◇"; color: root.colors.rule; font.pixelSize: 12 }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(140,root.height*0.22)
            Layout.minimumHeight: Math.min(140,root.height*0.22)
            Layout.maximumHeight: Math.min(140,root.height*0.22)
            spacing: 8
            InkButton {
                colors: root.colors; ornamental: true; text: "‹"
                enabled: grid.currentIndex>0
                Accessible.name: "Previous wallpaper"
                onClicked: root.select(grid.currentIndex-1)
            }
            ListView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: library
                orientation: ListView.Horizontal
                spacing: 9
                currentIndex: -1
                boundsBehavior: Flickable.StopAtBounds
                onCurrentIndexChanged: if (currentIndex>=0) positionViewAtIndex(currentIndex,ListView.Contain)
                WheelHandler {
                    target: null
                    onWheel: event => {
                        const delta = event.angleDelta.x || event.angleDelta.y
                        grid.contentX = Math.max(0,Math.min(grid.contentWidth-grid.width,grid.contentX-delta))
                        event.accepted=true
                    }
                }
                delegate: Item {
                    id: tile
                    required property int index
                    required property url fileUrl
                    required property string filePath
                    required property string fileName
                    readonly property bool chosen: root.selectedPath===filePath
                    width: Math.max(90,(grid.height-20)*16/9)
                    height: grid.height
                    Rectangle {
                        anchors.fill: parent
                        anchors.bottomMargin: 20
                        color: root.colors.shadow
                        border.color: tile.chosen ? root.colors.red : root.colors.rule
                        border.width: tile.chosen ? 2 : 1
                        Image { anchors.fill: parent; anchors.margins: 4; source: tile.fileUrl; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 420 }
                        Rectangle {
                            visible: tile.chosen
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 5
                            width: 20; height: 20
                            color: root.colors.paper
                            border.color: root.colors.rule
                            Text { anchors.centerIn: parent; text: "◆"; color: root.colors.red; font.pixelSize: 11 }
                        }
                    }
                    Text {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        text: tile.fileName.replace(/\.[^.]+$/,"").replace(/[-_]+/g," ")
                        elide: Text.ElideRight
                        color: tile.chosen ? root.colors.ink : root.colors.muted
                        font.family: root.colors.serif
                        font.pixelSize: 11
                    }
                    TapHandler { onTapped: root.select(tile.index) }
                }
            }
            InkButton {
                colors: root.colors; ornamental: true; text: "›"
                enabled: grid.currentIndex<library.count-1
                Accessible.name: "Next wallpaper"
                onClicked: root.select(grid.currentIndex+1)
            }
        }
    }
}
