import QtQuick
import Qt.labs.folderlistmodel
import Quickshell

// Choose a picture, over the whole window.
FocusScope {
    id: root

    property var look
    property bool active: false
    property string home: Quickshell.env("HOME") || ""
    property url folder

    signal picked(string path)

    function go(sub) {
        root.folder = "file://" + root.home.split("/").map(encodeURIComponent).join("/") + sub;
    }
    function open() {
        root.go("/Pictures");
        root.active = true;
        root.forceActiveFocus();
        back.forceActiveFocus();
    }
    function close() { root.active = false; }

    visible: root.active
    Keys.onEscapePressed: root.close()

    FolderListModel {
        id: files
        folder: root.folder
        showDirs: true
        showDirsFirst: true
        showDotAndDotDot: false
        showHidden: false
        caseSensitive: false
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif"]
    }

    Rectangle { anchors.fill: parent; color: root.look.backdrop }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.close()
        onWheel: wheel => wheel.accepted = true
    }

    Plate {
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 840)
        height: Math.min(parent.height - 48, 620)
        look: root.look
        fill: root.look.surface
        stroke: root.look.lineStrong
        line: 1

        MouseArea { anchors.fill: parent }

        Heading { x: 24; y: 20; look: root.look; text: root.look.t("Decoration image") }
        Label {
            x: 24; y: 48
            width: parent.width - 48
            elide: Text.ElideLeft
            look: root.look
            color: root.look.muted
            font.pixelSize: 11
            text: {
                let path = String(root.folder).replace("file://", "");
                try {
                    path = decodeURIComponent(path);
                } catch (e) {}
                return path.indexOf(root.home) === 0 ? "~" + path.slice(root.home.length) : path;
            }
        }
        Row {
            x: 24; y: 74
            spacing: 8
            PushButton {
                id: back
                look: root.look
                text: root.look.t("Back")
                armed: String(files.parentFolder) !== ""
                onAct: root.folder = files.parentFolder
            }
            PushButton { look: root.look; text: root.look.t("Home"); onAct: root.go("") }
            PushButton { look: root.look; text: root.look.t("Pictures"); onAct: root.go("/Pictures") }
            PushButton { look: root.look; text: root.look.t("Downloads"); onAct: root.go("/Downloads") }
        }

        GridView {
            id: grid
            readonly property int columns: Math.max(2, Math.floor(width / 180))
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            anchors.topMargin: 124
            anchors.bottomMargin: 68
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cellWidth: Math.floor(width / columns)
            cellHeight: 132
            model: files

            delegate: Item {
                id: cell
                required property string fileName
                required property url fileUrl
                required property bool fileIsDir

                width: grid.cellWidth
                height: grid.cellHeight

                Pressable {
                    objectName: "file-" + cell.fileName
                    anchors.fill: parent
                    anchors.margins: 6
                    look: root.look
                    ringRadius: root.look.style.radiusSmall
                    ringCut: 8
                    onAct: {
                        if (cell.fileIsDir) {
                            root.folder = cell.fileUrl;
                        } else {
                            root.picked("" + cell.fileUrl);
                            root.close();
                        }
                    }
                    Plate {
                        anchors.fill: parent
                        look: root.look
                        corner: Math.min(12, root.look.cardRadius)
                        facet: 8
                        fill: root.look.card
                        stroke: root.look.line
                        line: 1
                    }
                    Image {
                        visible: !cell.fileIsDir
                        anchors.fill: parent
                        anchors.margins: 8
                        anchors.bottomMargin: 28
                        asynchronous: true
                        fillMode: Image.PreserveAspectCrop
                        clip: true
                        sourceSize: Qt.size(256, 160)
                        source: cell.fileIsDir ? "" : cell.fileUrl
                    }
                    Meta {
                        visible: cell.fileIsDir
                        anchors.centerIn: parent
                        look: root.look
                        text: root.look.t("Folder")
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 8
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        look: root.look
                        text: cell.fileName
                        font.pixelSize: 11
                    }
                }
            }
        }
        Label {
            anchors.centerIn: grid
            visible: files.status === FolderListModel.Ready && files.count === 0
            look: root.look
            color: root.look.muted
            text: root.look.t("No images or folders here")
        }
        PushButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 20
            look: root.look
            text: root.look.t("Cancel")
            onAct: root.close()
        }
    }
}
