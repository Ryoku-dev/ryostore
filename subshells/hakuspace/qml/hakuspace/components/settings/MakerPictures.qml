import QtQuick
import Quickshell
import Quickshell.Io
import "../../services"

// Ryoku file, not upstream code: the maker's wallpaper archive, one picture at a time and only on a
// click, from their own repository at a pinned commit (config/wallpapers.json). Each row names the
// artist, with their page, before anything is downloaded.
SettingsSectionCard {
    id: root

    property bool open: false
    property var list: ({ pictures: [] })
    property var have: []
    property string folder: ""
    property string busy: ""
    property string error: ""
    readonly property string helper: Qt.resolvedUrl("../../../community_parts.py").toString().replace("file://", "")

    function run(args: var, name: string): void {
        if (worker.running)
            return;
        busy = name;
        error = "";
        worker.command = ["python3", "-I", "-B", helper, "hakuspace", ...args];
        worker.running = true;
    }

    function get(row: var): void {
        const url = `https://raw.githubusercontent.com/${list.repo}/${list.commit}/Wallpapers/${row.set}/${encodeURIComponent(row.file)}`;
        run(["fetch", "wallpapers", `${row.set}/${row.file}`, url, row.sha256], row.file);
    }

    title: "Maker's wallpapers"
    onOpenChanged: if (open)
        run(["packs"], "")

    FileView {
        path: Qt.resolvedUrl("../../config/wallpapers.json")
        onLoaded: root.list = JSON.parse(text())
    }

    Process {
        id: worker

        stdout: StdioCollector {
            onStreamFinished: {
                let answer;
                try {
                    answer = JSON.parse(text);
                } catch (e) {
                    root.error = "That did not work.";
                    return;
                }
                if (!answer.ok) {
                    root.error = answer.error || "That did not work.";
                    return;
                }
                const pack = answer.pack ?? (answer.packs ?? []).find(p => p.name === "wallpapers");
                root.folder = pack?.path ?? "";
                root.have = pack?.files ?? [];
            }
        }
        onExited: root.busy = ""
    }

    Text {
        width: parent.width
        text: "These pictures belong to their artists. They come from the HakuSpace maker's own archive, only when you press Get."
        color: Theme.fgDescription
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 2
        wrapMode: Text.Wrap
    }

    SettingsActionButton {
        width: 260
        height: 36
        text: root.open ? "Hide the list" : `Show ${root.list.pictures.length} wallpapers`
        activeFocusOnTab: true
        focused: activeFocus
        onClicked: root.open = !root.open
        Keys.onReturnPressed: clicked()
        Keys.onSpacePressed: clicked()
    }

    Text {
        width: parent.width
        visible: root.error !== ""
        text: root.error
        color: Theme.fg
        font.family: Theme.fontFamily
        wrapMode: Text.Wrap
    }

    Repeater {
        model: root.open ? root.list.pictures : []

        delegate: Item {
            id: row

            required property var modelData
            readonly property bool got: root.have.includes(`${modelData.set}/${modelData.file}`)

            width: parent.width
            height: 56

            Image {
                id: thumb

                width: 80
                height: 50
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 160
                source: row.got ? `file://${encodeURI(root.folder)}/${row.modelData.set}/${encodeURIComponent(row.modelData.file)}` : ""
            }

            Column {
                anchors {
                    left: thumb.right
                    leftMargin: Theme.spaceSm
                    right: action.left
                    verticalCenter: parent.verticalCenter
                }

                Text {
                    width: parent.width
                    text: `${row.modelData.artist} · ${row.modelData.set} · ${(row.modelData.bytes / 1048576).toFixed(1)} MB`
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    color: Theme.fg
                    font.family: Theme.fontFamily
                }

                Text {
                    width: parent.width
                    text: row.modelData.link
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    color: Theme.fgMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2

                    TapHandler {
                        onTapped: Qt.openUrlExternally(row.modelData.link)
                    }
                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }

            SettingsActionButton {
                id: action

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 110
                height: 34
                text: root.busy === row.modelData.file ? "Getting…" : row.got ? "Set" : "Get"
                activeFocusOnTab: true
                focused: activeFocus
                onClicked: row.got ? Quickshell.execDetached(["ryogami", "wallpaper", "set", `${root.folder}/${row.modelData.set}/${row.modelData.file}`]) : root.get(row.modelData)
                Keys.onReturnPressed: clicked()
                Keys.onSpacePressed: clicked()
            }
        }
    }

    SettingsActionButton {
        visible: root.open && root.have.length > 0
        width: 260
        height: 36
        text: "Remove the downloaded ones"
        activeFocusOnTab: true
        focused: activeFocus
        onClicked: root.run(["remove-pack", "wallpapers"], "")
        Keys.onReturnPressed: clicked()
        Keys.onSpacePressed: clicked()
    }
}
