pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import "../common"

// Pictures and GIFs from the computer, chosen right in the settings: no
// outside program that could open underneath them. Folders and pictures as
// thumbnails, the newest first; places to jump to (Pictures, Downloads,
// Videos, Desktop, home and the folders used lately); a path to type; GIFs
// move under the pointer. Click a picture to select it, double-click or
// "Choose" to take it. Videos are taken too, as moving pictures, and so are
// the wallpapers that Wallpaper Engine and apps like it have on this computer
// (Clips.qml). The system's own file window is still one button
// away, for anything else.
Item {
    id: root

    property bool shown: false
    property var callback: null
    // The folder on show, as a path.
    property string folder: ""
    property string selected: ""
    // "time": newest first; "name": A to Z.
    property string sort: "time"
    property var places: []
    // On the shelf of an app's wallpapers (Clips.apps) instead of a folder.
    property string app: ""
    readonly property bool engine: root.app !== ""
    property string find: ""
    readonly property var shelf: root.engine ? clips.walls.filter(w => w.app === root.app).filter(w => root.find === "" || w.title.toLowerCase().includes(root.find.toLowerCase())) : []

    Clips {
        id: clips
    }

    readonly property string home: Quickshell.env("HOME") || "/"

    // Which opening this is: what was still being prepared for an earlier
    // one is not handed to it.
    property int visit: 0
    function open(cb) {
        root.visit++;
        clips.forget();
        root.callback = cb ?? null;
        root.selected = "";
        if (root.folder === "")
            root.folder = root.places.length > 0 ? root.places[0].path : root.home;
        root.shown = true;
        clips.preparing = 0;
        clips.look();
        grid.forceActiveFocus();
        findPlaces.run(["sh", "-c", root.placesScript], out => root.readPlaces(String(out)));
    }
    function close() {
        root.shown = false;
        root.callback = null;
    }
    // For a scene: the picture inside it, or its author's cover, which moves.
    property bool cover: false
    readonly property var picked: root.engine ? (clips.walls.find(w => w.path === root.selected) ?? null) : null
    // A video becomes a moving picture first; a scene gives the picture it is
    // made of; a page, which only its own engine can draw, its preview.
    function take(path) {
        if (clips.preparing === 1)
            return;
        const wall = root.engine ? clips.walls.find(w => w.path === path) : null, visit = root.visit;
        if (wall && wall.pack && !root.cover) {
            clips.scene(wall.pack, found => {
                if (root.shown && visit === root.visit)
                    root.use(found || wall.preview);
            });
            return;
        }
        root.use(wall ? wall.file || wall.preview : path);
    }
    function use(path) {
        if (clips.isClip(path)) {
            const from = path, visit = root.visit;
            clips.ready(path, made => {
                if (root.shown && visit === root.visit)
                    root.give(made, from);
            });
            return;
        }
        root.give(path, path);
    }
    function give(path, from) {
        const cb = root.callback;
        if (!root.engine)
            root.remember(root.parentOf(from));
        root.close();
        if (cb)
            cb(path);
    }
    function go(path) {
        let p = String(path ?? "").trim();
        if (p === "")
            return;
        if (p.startsWith("~"))
            p = root.home + p.slice(1);
        if (p.length > 1 && p.endsWith("/"))
            p = p.slice(0, -1);
        root.app = "";
        root.folder = p;
        root.selected = "";
        grid.positionViewAtBeginning();
    }
    function parentOf(path) {
        const i = String(path).lastIndexOf("/");
        return i > 0 ? String(path).slice(0, i) : "/";
    }
    function urlOf(path) {
        return "file://" + String(path).split("/").map(encodeURIComponent).join("/");
    }
    function remember(dir) {
        if (!dir)
            return;
        const list = (Settings.o.recentPicDirs ?? []).filter(d => d !== dir);
        list.unshift(dir);
        Settings.o.recentPicDirs = list.slice(0, 5);
    }
    function shortPath(p) {
        return p.startsWith(root.home) ? "~" + p.slice(root.home.length) : p;
    }

    // The usual folders that exist here: the XDG ones first (they carry the
    // names of the system's language), then the English and Romanian names.
    readonly property string placesScript: 'for k in PICTURES DOWNLOAD VIDEOS DESKTOP; do d=$(xdg-user-dir $k 2>/dev/null); [ -n "$d" ] && [ "$d" != "$HOME" ] && [ -d "$d" ] && echo "$k $d"; done; ' + 'for p in "PICTURES $HOME/Pictures" "PICTURES $HOME/Imagini" "DOWNLOAD $HOME/Downloads" "DOWNLOAD $HOME/Descărcări" "VIDEOS $HOME/Videos" "VIDEOS $HOME/Videoclipuri" "DESKTOP $HOME/Desktop" "WALLS $HOME/Pictures/Wallpapers" "WALLS $HOME/Wallpapers" "SHOTS $HOME/Pictures/Screenshots"; do ' + 'd=${p#* }; [ -d "$d" ] && echo "$p"; done; ' + root.appPlaces
    // Wallpaper apps that keep plain files in a folder: Ryogami, Hidamari,
    // Waypaper (its list of folders) and Variety.
    readonly property string appPlaces: `
c="\${XDG_CONFIG_HOME:-$HOME/.config}"
say() { d=$(printf '%s' "$2" | sed "s|^~|$HOME|"); [ -n "$d" ] && [ -d "$d" ] && echo "$1 $d"; }
ryo() { [ -r "$c/ryoku/ryogami.json" ] && sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\\([^"]*\\)".*/\\1/p' "$c/ryoku/ryogami.json" | head -n1; }
if [ -d "$c/ryoku" ]; then say RYOGAMI "$(ryo wallpaper)"; say RYOGAMI "$(ryo videoWallpaper)"; say RYOGAMI "$HOME/Pictures/livewalls"; fi
v=$(xdg-user-dir VIDEOS 2>/dev/null)
say HIDAMARI "\${v:-$HOME/Videos}/Hidamari"
[ -r "$c/waypaper/config.ini" ] && awk '/^folder[ \\t]*=/{sub(/^[^=]*=[ \\t]*/,"");print;f=1;next} f&&/^[ \\t]+[^ \\t]/{sub(/^[ \\t]+/,"");print;next} {f=0}' "$c/waypaper/config.ini" | while IFS= read -r d; do say WAYPAPER "$d"; done
say VARIETY "$c/variety/Favorites"; say VARIETY "$c/variety/Downloaded"
true
`
    function readPlaces(text) {
        const names = {
            PICTURES: I18n.t("pbPictures"),
            DOWNLOAD: I18n.t("pbDownloads"),
            VIDEOS: I18n.t("pbVideos"),
            DESKTOP: I18n.t("pbDesktop"),
            WALLS: I18n.t("pbWallpapers"),
            SHOTS: I18n.t("pbScreenshots")
        };
        const apps = {
            RYOGAMI: "Ryogami",
            HIDAMARI: "Hidamari",
            WAYPAPER: "Waypaper",
            VARIETY: "Variety"
        };
        const seen = {};
        const kinds = {};
        const list = [];
        for (const line of text.split("\n")) {
            const i = line.indexOf(" ");
            if (i < 0)
                continue;
            const kind = line.slice(0, i), path = line.slice(i + 1);
            if (seen[path] || (kinds[kind] && kind !== "WALLS" && kind !== "SHOTS" && !apps[kind]))
                continue;
            const again = kinds[kind];
            seen[path] = true;
            kinds[kind] = true;
            list.push({
                label: apps[kind] ? apps[kind] + (again ? " · " + path.split("/").pop() : "") : (names[kind] ?? path),
                path: path,
                icon: kind === "VIDEOS" ? "camera" : (kind === "DOWNLOAD" ? "arrowDown" : (kind === "DESKTOP" ? "monitor" : "image"))
            });
        }
        list.push({
            label: I18n.t("pbHome"),
            path: root.home,
            icon: "folder"
        });
        root.places = list;
    }

    visible: opacity > 0.01
    opacity: root.shown ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }

    Cmd {
        id: findPlaces
    }
    Cmd {
        id: systemDialog
    }

    FolderListModel {
        id: files
        folder: root.shown && root.folder !== "" ? root.urlOf(root.folder) : ""
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.bmp", "*.avif", "*.mp4", "*.webm", "*.mkv", "*.mov", "*.m4v", "*.avi"]
        caseSensitive: false
        showDirs: true
        showDirsFirst: true
        showDotAndDotDot: false
        showHidden: false
        sortField: root.sort === "time" ? FolderListModel.Time : FolderListModel.Name
    }

    // Nothing behind it can be reached while it is open.
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.02, 0.03, 0.05, 0.8)

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onWheel: wheel => wheel.accepted = true
            onClicked: root.close()
        }
    }

    Rectangle {
        id: plate
        anchors.fill: parent
        anchors.margins: 28
        color: Qt.rgba(Theme.panelInk.r, Theme.panelInk.g, Theme.panelInk.b, 0.97)
        border.width: 1
        border.color: Theme.hairline

        // Swallow clicks so they do not close it.
        MouseArea {
            anchors.fill: parent
        }

        // ── Title, sort and close
        Item {
            id: head
            x: 20
            y: 16
            width: parent.width - 40
            height: 30

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "image"
                    size: 18
                    color: Theme.gold
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("pbTitle")
                    font.pixelSize: 15
                    weight: Font.DemiBold
                    color: Theme.text1
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Seg {
                    label: I18n.t("pbSort")
                    options: [
                        {
                            label: I18n.t("pbNewest"),
                            value: "time"
                        },
                        {
                            label: "A–Z",
                            value: "name"
                        }
                    ]
                    current: root.sort
                    onPicked: v => root.sort = v
                }
                Btn {
                    ends: false
                    text: I18n.t("pbSystem")
                    onClicked: {
                        const cb = root.callback;
                        root.close();
                        ShellState.settingsAside = true;
                        systemDialog.run(["sh", "-c", 'dir="$3"; [ -d "$dir" ] || dir="$HOME"; ' + 'if command -v zenity >/dev/null; then zenity --file-selection --title="$1" --filename="$dir/" --file-filter="$2 | *.png *.jpg *.jpeg *.webp *.gif *.PNG *.JPG *.JPEG *.WEBP *.GIF"; ' + 'elif command -v kdialog >/dev/null; then kdialog --title "$1" --getopenfilename "$dir" "image/png image/jpeg image/webp image/gif"; fi', "sh", I18n.t("chooseImage"), I18n.t("images"), root.folder], out => {
                            ShellState.settingsAside = false;
                            const path = String(out).trim();
                            if (path !== "" && cb) {
                                root.remember(root.parentOf(path));
                                cb(path);
                            }
                        });
                    }
                }
                GlyphBtn {
                    icon: "x"
                    iconSize: 16
                    label: I18n.t("close")
                    onClicked: root.close()
                }
            }
        }

        // ── Places, then the folders used lately
        Flow {
            id: placeRow
            x: 20
            y: head.y + head.height + 12
            width: parent.width - 40
            spacing: 6

            Repeater {
                model: root.places

                Btn {
                    ends: false
                    required property var modelData
                    text: modelData.label
                    icon: modelData.icon
                    selected: !root.engine && root.folder === modelData.path
                    onClicked: root.go(modelData.path)
                }
            }
            Repeater {
                model: clips.apps

                Btn {
                    ends: false
                    required property var modelData
                    text: modelData.name + " · " + modelData.count
                    icon: "layout"
                    selected: root.app === modelData.id
                    onClicked: {
                        root.app = modelData.id;
                        root.selected = "";
                        grid.positionViewAtBeginning();
                    }
                }
            }
            Repeater {
                model: (Settings.o.recentPicDirs ?? []).filter(d => !root.places.some(p => p.path === d))

                Btn {
                    ends: false
                    required property var modelData
                    text: Privacy.on ? "…/" + String(modelData).split("/").pop() : root.shortPath(modelData)
                    icon: "star"
                    selected: !root.engine && root.folder === modelData
                    onClicked: root.go(modelData)
                }
            }
        }

        // ── Up a folder and the path, which can be typed
        Row {
            id: pathRow
            x: 20
            y: placeRow.y + placeRow.height + 10
            spacing: 8

            GlyphBtn {
                visible: !root.engine
                anchors.verticalCenter: parent.verticalCenter
                icon: "arrowUp"
                iconSize: 16
                label: I18n.t("pbUp")
                onClicked: root.go(root.parentOf(root.folder))
            }
            Field {
                visible: root.engine
                anchors.verticalCenter: parent.verticalCenter
                width: plate.width - 40
                text: root.find
                placeholderText: I18n.t("pbFind")
                onTextChanged: root.find = text
            }
            Field {
                id: pathField
                secret: true
                visible: !root.engine
                anchors.verticalCenter: parent.verticalCenter
                width: plate.width - 40 - 44 - 8
                text: root.shortPath(root.folder)
                placeholderText: I18n.t("pbPath")
                // A picture is taken with Enter only, not by leaving the field.
                readonly property bool picture: /\.(png|jpe?g|webp|gif|bmp|avif|mp4|webm|mkv|mov|m4v|avi)$/i.test(pathField.text.trim())
                onAccepted: {
                    const t = pathField.text.trim();
                    if (pathField.picture)
                        root.take(t.startsWith("~") ? root.home + t.slice(1) : t);
                }
                onEditingFinished: {
                    const t = pathField.text.trim();
                    if (!pathField.picture && t !== root.shortPath(root.folder))
                        root.go(t);
                }
            }
        }

        // ── Folders and pictures
        GridView {
            id: grid
            x: 20
            y: pathRow.y + pathRow.height + 12
            width: plate.width - 40
            height: foot.y - y - 10
            clip: true
            cellWidth: Math.floor(grid.width / Math.max(1, Math.floor(grid.width / 136)))
            cellHeight: 146
            model: root.engine ? root.shelf : files
            boundsBehavior: Flickable.StopAtBounds
            Component.onCompleted: Theme.still(this)
            keyNavigationEnabled: true
            activeFocusOnTab: true
            currentIndex: -1

            Keys.onReturnPressed: {
                if (grid.currentItem)
                    grid.currentItem.activate();
            }
            Keys.onEscapePressed: root.close()
            Keys.onBackPressed: root.go(root.parentOf(root.folder))

            delegate: Item {
                id: tile
                required property int index
                // From the folder, or from the shelf (then `modelData`).
                required property var model
                readonly property var wall: root.engine ? (tile.model.modelData ?? null) : null
                readonly property string fileName: tile.wall ? tile.wall.title : (tile.model.fileName ?? "")
                readonly property string filePath: tile.wall ? tile.wall.path : (tile.model.filePath ?? "")
                readonly property bool fileIsDir: !tile.wall && (tile.model.fileIsDir ?? false)
                readonly property bool clip_: !tile.wall && clips.isClip(tile.fileName)
                readonly property url fileUrl: tile.wall ? root.urlOf(tile.wall.preview) : (tile.clip_ ? clips.thumb(tile.filePath) : root.urlOf(tile.filePath))
                readonly property bool gif: /\.gif$/i.test(String(tile.fileUrl))
                readonly property string kind: tile.wall ? (tile.wall.kind === "" ? "GIF" : tile.wall.kind.toUpperCase()) : (tile.clip_ ? "VIDEO" : (tile.gif ? "GIF" : ""))
                Component.onCompleted: {
                    if (tile.clip_)
                        clips.want(tile.filePath);
                }
                readonly property bool chosen: !tile.fileIsDir && root.selected === tile.filePath

                function activate() {
                    if (tile.fileIsDir)
                        root.go(tile.filePath);
                    else
                        root.take(tile.filePath);
                }

                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    color: tile.chosen ? Theme.alpha(Theme.accent, 0.16) : (hover.containsMouse ? Theme.hover : "transparent")
                    border.width: tile.chosen ? 2 : 1
                    border.color: tile.chosen ? Theme.khaki : (hover.containsMouse || grid.currentIndex === tile.index ? Theme.hoverEdge : "transparent")
                }

                Item {
                    id: thumb
                    x: 10
                    y: 10
                    width: tile.width - 20
                    height: tile.height - 42

                    // A folder.
                    Icon {
                        visible: tile.fileIsDir
                        anchors.centerIn: parent
                        name: "folder"
                        size: 44
                        color: Theme.gold
                    }
                    // A picture: the first frame, small.
                    Rectangle {
                        visible: !tile.fileIsDir
                        anchors.fill: parent
                        color: Theme.alpha(Theme.deepest, 0.6)
                    }
                    Image {
                        id: still
                        visible: !tile.fileIsDir && !moving.active
                        anchors.fill: parent
                        source: tile.fileIsDir ? "" : tile.fileUrl
                        sourceSize.width: 240
                        sourceSize.height: 240
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        smooth: true
                    }
                    // A GIF moves only under the pointer.
                    Loader {
                        id: moving
                        anchors.fill: parent
                        active: tile.gif && (hover.containsMouse || tile.chosen)
                        sourceComponent: AnimatedImage {
                            source: tile.fileUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            // Read as it plays: some are hundreds of large frames.
                            cache: false
                            playing: true
                        }
                    }
                    Icon {
                        visible: tile.clip_ && still.status !== Image.Ready
                        anchors.centerIn: parent
                        name: "play"
                        size: 26
                        color: Theme.gold
                    }
                    Rectangle {
                        visible: tile.kind !== ""
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 4
                        width: gifLabel.implicitWidth + 8
                        height: 16
                        color: Theme.alpha(Theme.deepest, 0.85)
                        border.width: 1
                        border.color: Theme.khaki

                        Txt {
                            id: gifLabel
                            anchors.centerIn: parent
                            text: tile.kind
                            mono: true
                            font.pixelSize: 9
                            color: Theme.khaki
                        }
                    }
                    Txt {
                        visible: !tile.fileIsDir && still.status === Image.Error
                        anchors.centerIn: parent
                        text: "?"
                        color: Theme.text3
                    }
                }
                Txt {
                    x: 8
                    y: tile.height - 28
                    width: tile.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideMiddle
                    text: tile.fileName
                    font.pixelSize: 11
                    color: tile.chosen ? Theme.select : (tile.fileIsDir ? Theme.text1 : Theme.text2)
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        grid.currentIndex = tile.index;
                        grid.forceActiveFocus();
                        if (tile.fileIsDir)
                            root.go(tile.filePath);
                        else
                            root.selected = tile.filePath;
                    }
                    onDoubleClicked: tile.activate()
                }
            }

            Txt {
                visible: root.engine ? root.shelf.length === 0 : files.status === FolderListModel.Ready && files.count === 0
                anchors.centerIn: parent
                text: I18n.t("pbEmpty")
                color: Theme.text3
            }
        }

        // ── What is selected, and the buttons
        Item {
            id: foot
            x: 20
            y: plate.height - 16 - height
            width: plate.width - 40
            height: 36

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - buttons.width - 20
                elide: Text.ElideMiddle
                text: clips.preparing === 1 ? I18n.t("pbPreparing") : (clips.preparing === 2 ? I18n.t("pbNoVideo") : (root.selected !== "" ? (root.engine ? (clips.walls.find(w => w.path === root.selected)?.title ?? "") : root.shortPath(root.selected)) : I18n.t(root.engine ? "pbEngineHint" : "pbHint")))
                font.pixelSize: 12
                color: root.selected !== "" ? Theme.text1 : Theme.text3
            }
            Row {
                id: buttons
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Seg {
                    visible: !!root.picked?.pack
                    label: I18n.t("pbScene")
                    options: [
                        {
                            label: I18n.t("pbSceneArt"),
                            value: false
                        },
                        {
                            label: I18n.t("pbSceneCover"),
                            value: true
                        }
                    ]
                    current: root.cover
                    onPicked: v => root.cover = v
                }
                Btn {
                    ends: false
                    text: I18n.t("cancel")
                    onClicked: root.close()
                }
                Btn {
                    ends: false
                    text: I18n.t("choose")
                    primary: true
                    enabledState: root.selected !== "" && clips.preparing !== 1
                    onClicked: root.take(root.selected)
                }
            }
        }
    }
}
