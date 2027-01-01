pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// An eyedropper over the wallpaper: say which of the three colours, then
// click the picture or one of the colours found in it. Works on a small still
// kept in ~/.cache/sparkfrost/wallstill, whatever the wallpaper is: a
// picture, a video, a GIF or a Wallpaper Engine folder.
Item {
    id: root

    property string part: "main"
    property string still: ""
    property bool waiting: false
    property bool screenToo: false
    // The still's pixels as shown, and the colours that stand out in it.
    property var pixels: null
    property var found: []
    readonly property int high: Math.round((root.width - 32) * 9 / 21)

    implicitHeight: body.implicitHeight + 2 * Theme.s4

    function take(hex) {
        WallAccent.choose(root.part, hex);
    }
    function fromScreen() {
        screen.run(["hyprpicker", "-b", "-f", "hex"], text => {
            const m = String(text).match(/#[0-9a-fA-F]{6}/);
            if (m)
                root.take(m[0].toLowerCase());
        });
    }
    function look() {
        if (!root.visible)
            return;
        const path = WallAccent.picture;
        if (path === "") {
            root.still = "";
            return;
        }
        root.waiting = true;
        maker.run(["sh", "-c", root.script, "sh", path, root.scenePic], text => {
            root.waiting = false;
            root.still = String(text).trim();
        });
    }
    onVisibleChanged: root.look()
    Component.onCompleted: {
        root.look();
        asks.run(["sh", "-c", "command -v hyprpicker"], text => root.screenToo = String(text).trim() !== "");
    }
    Connections {
        target: WallAccent
        function onPictureChanged() {
            root.look();
        }
    }
    Cmd {
        id: maker
    }
    Cmd {
        id: screen
    }
    Cmd {
        id: asks
    }
    readonly property string scenePic: decodeURIComponent(String(Qt.resolvedUrl("scenepic.py")).replace(/^file:\/\//, ""))
    readonly property string script: `
src=$1; d="\${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/wallstill"
[ -e "$src" ] || exit 0
command -v ffmpeg >/dev/null || { case $src in *.png|*.jpg|*.jpeg|*.webp|*.gif|*.bmp) printf '%s' "$src" ;; esac; exit 0; }
mkdir -p "$d" || exit 0
k=$(stat -L -c '%n %s %Y' "$src" | md5sum | cut -c1-20)
[ -s "$d/$k.jpg" ] && { printf '%s' "$d/$k.jpg"; exit 0; }
# At most this many are kept.
ls -t "$d" | tail -n +60 | while IFS= read -r old; do rm -f -- "$d/$old"; done
if [ -d "$src" ]; then
  in=
  if [ -f "$src/scene.pkg" ] && command -v python3 >/dev/null; then in=$(nice python3 -I "$2" "$src/scene.pkg" "$d/.$k" 2>/dev/null); fi
  [ -n "$in" ] || in=$(find "$src" -maxdepth 2 -type f \\( -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' -o -iname '*.avi' -o -iname '*.wmv' \\) | head -n 1)
  [ -n "$in" ] || in=$(find "$src" -maxdepth 1 -type f -iname 'preview.*' | head -n 1)
  src=$in
fi
[ -f "$src" ] || exit 0
for at in 1 0; do
  nice ffmpeg -nostdin -v error -y -ss $at -i "$src" -frames:v 1 -vf "scale='min(960,iw)':-2" -q:v 2 "$d/.$k.new.jpg" </dev/null 2>/dev/null
  [ -s "$d/.$k.new.jpg" ] && { mv "$d/.$k.new.jpg" "$d/$k.jpg"; break; }
done
rm -f -- "$d/.$k.jpg" "$d/.$k.mp4"
# Some ffmpeg versions cannot read a moving WebP: Qt can, from the file itself.
if [ -s "$d/$k.jpg" ]; then printf '%s' "$d/$k.jpg"; else case $src in *.png|*.jpg|*.jpeg|*.webp|*.gif|*.bmp) printf '%s' "$src" ;; esac; fi
`

    function hexOf(r, g, b) {
        const f = v => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, "0");
        return "#" + f(r) + f(g) + f(b);
    }
    // The colour at a place, over nine pixels: one alone may be noise.
    function at(x, y) {
        const p = root.pixels;
        if (!p)
            return "";
        let r = 0, g = 0, b = 0, n = 0;
        for (let j = -1; j <= 1; j++)
            for (let i = -1; i <= 1; i++) {
                const px = Math.round(x) + i, py = Math.round(y) + j;
                if (px < 0 || py < 0 || px >= p.width || py >= p.height)
                    continue;
                const o = (py * p.width + px) * 4;
                r += p.data[o];
                g += p.data[o + 1];
                b += p.data[o + 2];
                n++;
            }
        return n > 0 ? root.hexOf(r / n, g / n, b / n) : "";
    }
    // Eight colours that differ: the common ones, the strong ones first.
    function sift() {
        const p = root.pixels, bins = {}, step = Math.max(1, Math.floor(p.width * p.height / 9000));
        for (let i = 0; i < p.width * p.height; i += step) {
            const r = p.data[i * 4], g = p.data[i * 4 + 1], b = p.data[i * 4 + 2], key = (r >> 5) * 64 + (g >> 5) * 8 + (b >> 5);
            const c = bins[key] ?? (bins[key] = [0, 0, 0, 0]);
            c[0] += r;
            c[1] += g;
            c[2] += b;
            c[3]++;
        }
        const list = Object.values(bins).map(c => {
            const rgb = [c[0] / c[3], c[1] / c[3], c[2] / c[3]], most = Math.max(...rgb), strong = (most - Math.min(...rgb)) / 255;
            return {
                rgb: rgb,
                worth: Math.sqrt(c[3]) * (0.12 + strong) * (0.25 + most / 255)
            };
        }).sort((a, b) => b.worth - a.worth);
        const out = [];
        for (const apart of [70, 40, 22])
            for (const c of list)
                if (out.length < 8 && out.every(o => Math.hypot(o[0] - c.rgb[0], o[1] - c.rgb[1], o[2] - c.rgb[2]) > apart))
                    out.push(c.rgb);
        root.found = out.map(c => root.hexOf(c[0], c[1], c[2]));
    }

    Column {
        id: body
        x: 16
        y: Theme.s4
        width: parent.width - 32
        spacing: Theme.s3

        // Which colour.
        Row {
            id: parts
            spacing: Theme.s2
            Repeater {
                model: ["main", "metal", "plate"]
                delegate: Item {
                    id: chip
                    required property string modelData
                    readonly property bool on: root.part === chip.modelData
                    readonly property bool byHand: (WallAccent.picks[chip.modelData] ?? "") !== ""
                    width: (body.width - 2 * parts.spacing) / 3
                    height: 52
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: name.text + ", " + state.text
                    Accessible.checked: chip.on
                    Keys.onReturnPressed: root.part = chip.modelData
                    Keys.onSpacePressed: root.part = chip.modelData
                    Rectangle {
                        anchors.fill: parent
                        color: chip.on ? Theme.alpha(Theme.khaki, 0.10) : over.containsMouse ? Theme.hover : "transparent"
                        border.width: chip.on ? 2 : 1
                        border.color: chip.on ? Theme.khaki : chip.activeFocus || over.containsMouse ? Theme.hoverEdge : Theme.hairline
                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.t200
                            }
                        }
                    }
                    Rectangle {
                        x: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: 17
                        height: 17
                        rotation: chip.on ? 45 : 0
                        antialiasing: true
                        color: Theme.worn[chip.modelData]
                        border.width: 1
                        border.color: Theme.hairlineStrong
                        Behavior on rotation {
                            NumberAnimation {
                                duration: Theme.t300
                                easing.type: Easing.OutCubic
                            }
                        }
                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.t300
                            }
                        }
                    }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.part = chip.modelData
                    }
                    Txt {
                        id: name
                        x: 50
                        y: 8
                        width: chip.width - 50 - (back.visible ? 38 : 8)
                        elide: Text.ElideRight
                        text: I18n.t(({
                                main: "myMain",
                                metal: "myMetal",
                                plate: "myPlate"
                            })[chip.modelData])
                    }
                    Txt {
                        id: state
                        x: 50
                        y: 27
                        text: I18n.t(chip.byHand ? "wallPickHand" : "wallPickSelf")
                        font.pixelSize: 12
                        color: chip.byHand ? Theme.gold : Theme.text3
                    }
                    GlyphBtn {
                        id: back
                        visible: chip.byHand
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "x"
                        iconSize: 14
                        label: I18n.t("wallPickSelf")
                        onClicked: WallAccent.choose(chip.modelData, "")
                    }
                }
            }
        }

        // The picture.
        Item {
            width: parent.width
            height: root.high
            clip: true

            // Read from here, seen through the one above it.
            Canvas {
                id: reader
                anchors.fill: parent
                visible: picture.status === Image.Ready
                readonly property string url: String(picture.source)
                onUrlChanged: {
                    root.pixels = null;
                    root.found = [];
                    if (reader.url !== "")
                        reader.loadImage(reader.url);
                }
                onImageLoaded: reader.requestPaint()
                onWidthChanged: reader.requestPaint()
                onPaint: {
                    if (reader.url === "" || !reader.isImageLoaded(reader.url) || picture.status !== Image.Ready || reader.width < 2 || reader.height < 2)
                        return;
                    const c = reader.getContext("2d"), w = Math.floor(reader.width), h = Math.floor(reader.height), k = Math.max(w / picture.implicitWidth, h / picture.implicitHeight);
                    const iw = picture.implicitWidth * k, ih = picture.implicitHeight * k;
                    c.drawImage(reader.url, (w - iw) / 2, (h - ih) / 2, iw, ih);
                    const got = c.getImageData(0, 0, w, h);
                    root.pixels = {
                        width: w,
                        height: h,
                        data: got.data
                    };
                    root.sift();
                }
            }
            Image {
                id: picture
                anchors.fill: parent
                source: root.still !== "" ? "file://" + root.still.split("/").map(encodeURIComponent).join("/") : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                onStatusChanged: reader.requestPaint()
            }
            Txt {
                visible: picture.status !== Image.Ready
                anchors.centerIn: parent
                width: parent.width - 80
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: I18n.t(root.waiting || picture.status === Image.Loading ? "wallPickWait" : "wallPickNone")
                color: Theme.text2
            }
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Theme.hairlineStrong
            }
            MouseArea {
                id: aim
                anchors.fill: parent
                enabled: root.pixels !== null
                hoverEnabled: true
                preventStealing: true
                cursorShape: Qt.CrossCursor
                onClicked: m => {
                    const hex = root.at(m.x, m.y);
                    if (hex !== "") {
                        root.take(hex);
                        drop.restart();
                    }
                }
            }

            // The loupe: eleven pixels a side, and what the click would take.
            Item {
                id: loupe
                visible: aim.containsMouse && root.pixels !== null
                readonly property string hex: loupe.visible ? root.at(aim.mouseX, aim.mouseY) : ""
                width: 110
                height: 138
                x: aim.mouseX + 20 + width > parent.width ? aim.mouseX - 20 - width : aim.mouseX + 20
                y: Math.max(4, Math.min(parent.height - height - 4, aim.mouseY - 55))
                Rectangle {
                    anchors.fill: parent
                    color: Theme.deepest
                    border.width: 1
                    border.color: Theme.khaki
                }
                ShaderEffectSource {
                    x: 1
                    y: 1
                    width: 108
                    height: 108
                    smooth: false
                    live: loupe.visible
                    textureSize: Qt.size(11, 11)
                    sourceItem: picture
                    sourceRect: Qt.rect(Math.round(aim.mouseX) - 5, Math.round(aim.mouseY) - 5, 11, 11)
                }
                Rectangle {
                    x: 1 + 108 * 4 / 11
                    y: 1 + 108 * 4 / 11
                    width: 108 * 3 / 11
                    height: width
                    color: "transparent"
                    border.width: 1
                    border.color: "#ffffff"
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -1
                        color: "transparent"
                        border.width: 1
                        border.color: "#000000"
                    }
                    SequentialAnimation on scale {
                        id: drop
                        running: false
                        NumberAnimation {
                            to: 0.6
                            duration: Theme.t100
                        }
                        NumberAnimation {
                            to: 1
                            duration: Theme.t300
                            easing.type: Easing.OutBack
                        }
                    }
                }
                Rectangle {
                    x: 12
                    y: 116
                    width: 13
                    height: 13
                    rotation: 45
                    antialiasing: true
                    color: loupe.hex !== "" ? loupe.hex : "transparent"
                    border.width: 1
                    border.color: Theme.hairlineStrong
                }
                Txt {
                    x: 36
                    y: 114
                    text: loupe.hex
                    font.family: Theme.mono
                    font.pixelSize: 12
                }
            }
        }

        // What stands out in it.
        Row {
            id: swatches
            visible: root.found.length > 0
            spacing: 6
            Repeater {
                model: root.found
                delegate: Rectangle {
                    id: swatch
                    required property string modelData
                    readonly property bool on: WallAccent.picks[root.part] === swatch.modelData
                    width: (body.width - 7 * swatches.spacing) / 8
                    height: 28
                    color: swatch.modelData
                    border.width: swatch.on || swatch.activeFocus ? 2 : 1
                    border.color: swatch.on || swatch.activeFocus ? Theme.khaki : hand.containsMouse ? Theme.text1 : Theme.hairline
                    scale: hand.pressed ? 0.95 : 1
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: swatch.modelData
                    Keys.onReturnPressed: root.take(swatch.modelData)
                    Keys.onSpacePressed: root.take(swatch.modelData)
                    MouseArea {
                        id: hand
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.take(swatch.modelData)
                    }
                }
            }
        }
    }
}
