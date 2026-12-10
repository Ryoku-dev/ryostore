import QtQuick
import "parts"
import "lib/search.js" as Search

// The fullscreen shelf, drawn on a sheet that the stage scales: 1920 x 1080, or
// 1080 wide and as tall as the screen asks when the monitor stands upright.
Item {
    id: root

    property var look
    property var prefs
    property var session
    property bool live: false

    signal dismiss()
    signal playPause()

    function focusInput() { field.focusInput(); }

    // height over width of the screen; the stage sets it
    property real ratio: 1080 / 1920
    readonly property bool portrait: root.ratio > 1

    implicitWidth: root.portrait ? 1080 : 1920
    implicitHeight: root.portrait ? Math.round(1080 * Math.max(1.3, Math.min(2.4, root.ratio))) : 1080
    readonly property real sheetW: root.implicitWidth
    readonly property real sheetH: root.implicitHeight
    // upright, the cards lie along the foot of the sheet
    readonly property real cardsY: root.sheetH - 442

    readonly property bool side: widgets.any
    readonly property bool decor: root.prefs.value.decor
    readonly property bool searching: root.session.searching

    // ── geometry per style, from the design sheets ──────────────────────
    // `tw` x `th` is the tile at medium icons, `cols` x 3 of them fill the grid.
    readonly property var base: {
        const side = root.side;
        if (root.portrait) {
            const b = root.look.galdr ? { gx: 52, gy: 380, tw: 232, th: 220, hg: 16, vg: 16 }
                : root.look.ink ? { gx: 76, gy: 340, tw: 232, th: 160, hg: 0, vg: 36 }
                : { gx: 72, gy: 428, tw: 225, th: 188, hg: 12, vg: 12 };
            const width = 4 * b.tw + 3 * b.hg;
            return Object.assign(b, {
                cols: 4, height: (side ? root.cardsY - 30 : root.sheetH - 130) - b.gy,
                col: [b.gx, root.cardsY, width, 312], headY: b.gy, searchY: b.gy + 28
            });
        }
        if (root.look.galdr)
            return { gx: 136, gy: 176, tw: 232, th: 236, hg: 16, vg: 16, cols: side ? 5 : 7,
                col: [1396, 176, 480, 740], headY: 144, searchY: 176 };
        if (root.look.ink)
            return { gx: 300, gy: 360, tw: 240, th: 160, hg: 0, vg: 36, cols: side ? 4 : 6,
                col: [1420, 340, 400, 572], headY: 320, searchY: 360 };
        return { gx: 420, gy: 280, tw: side ? 236 : 220, th: 200, hg: 12, vg: 12, cols: side ? 4 : 6,
            col: [1440, 280, 360, 624], headY: 280, searchY: 308 };
    }
    // The same area, refilled with tiles sized for the chosen icons.
    readonly property var geo: {
        const b = root.base, k = root.prefs.iconScale;
        const width = b.cols * b.tw + (b.cols - 1) * b.hg;
        const height = b.height || 3 * b.th + 2 * b.vg;
        const fit = (room, size, gap) => Math.max(1, Math.floor((room + gap) / (size * k + gap)));
        const cols = fit(width, b.tw, b.hg), rows = fit(height, b.th, b.vg);
        return Object.assign({}, b, {
            cols: cols, rows: rows,
            tw: Math.floor((width - (cols - 1) * b.hg) / cols),
            th: Math.floor((height - (rows - 1) * b.vg) / rows)
        });
    }
    readonly property int pageRows: root.geo.rows
    readonly property int pageSize: root.geo.cols * root.pageRows
    readonly property real gridWidth: root.geo.cols * root.geo.tw + (root.geo.cols - 1) * root.geo.hg
    readonly property int pages: Math.max(1, Math.ceil(root.session.apps.length / root.pageSize))
    readonly property int page: root.searching ? 0
        : Math.min(root.pages - 1, Math.floor(root.session.selected / root.pageSize))
    readonly property var shown: root.searching ? root.session.apps
        : root.session.apps.slice(root.page * root.pageSize, (root.page + 1) * root.pageSize)
    readonly property real gridY: root.searching ? root.geo.searchY : root.geo.gy
    readonly property real extrasY: root.session.apps.length > 0 ? root.gridY + root.geo.th + 28 : root.geo.headY

    // a click on the bare sheet closes; the wheel turns pages
    MouseArea {
        anchors.fill: parent
        onClicked: root.dismiss()
        onWheel: wheel => {
            if (root.searching)
                return;
            const next = root.page + (wheel.angleDelta.y < 0 ? 1 : -1);
            if (next >= 0 && next < root.pages)
                root.session.selected = next * root.pageSize;
        }
    }

    // ── backdrop and header, per style ──────────────────────────────────
    Loader {
        anchors.fill: parent
        sourceComponent: root.look.galdr ? galdrSheet : root.look.ink ? inkSheet : brutalSheet
    }

    SearchField {
        id: field
        x: root.portrait ? (root.sheetW - width) / 2
            : root.look.galdr ? 1176 : root.look.ink ? (root.side ? 460 : 640) : 560
        y: root.portrait ? (root.look.galdr ? 196 : root.look.ink ? 168 : 272)
            : root.look.galdr ? 60 : root.look.ink ? 168 : 112
        width: root.portrait ? (root.look.galdr ? root.gridWidth : root.look.ink ? 760 : root.gridWidth)
            : root.look.galdr ? 640 : root.look.ink ? 640 : 800
        height: root.look.galdr ? 60 : 64
        look: root.look
        session: root.session
        gridKeys: true
        centred: true
        // the Galdr sheet has its own close button beside the field
        closeMark: !root.look.galdr
        textSize: root.look.ink ? 30 : 20
        onDismiss: root.dismiss()
        onPlayPause: root.playPause()
        onResize: step => root.prefs.resizeIcons(step)
    }

    Categories {
        // upright there is no room for a side rail: one line under the search
        x: root.portrait ? (root.sheetW - width) / 2
            : root.look.galdr ? 0 : root.look.ink ? field.x + (field.width - width) / 2 : 120
        y: root.portrait ? (root.look.galdr ? 290 : root.look.ink ? 262 : 362)
            : root.look.galdr ? 176 : root.look.ink ? 258 : 280
        scale: root.portrait ? Math.min(1, (root.sheetW - 60) / Math.max(1, implicitWidth)) : 1
        look: root.look
        session: root.session
        mode: root.portrait || root.look.ink ? "row" : root.look.galdr ? "runes" : "rail"
    }

    Meta {
        visible: root.searching && root.session.apps.length > 0
        x: root.geo.gx; y: root.geo.headY
        look: root.look
        text: root.look.t("APPLICATIONS · %1", [String(root.session.apps.length).padStart(2, "0")])
        font.pixelSize: 12
        color: root.look.galdr ? root.look.accentText : root.look.muted
    }

    Repeater {
        model: root.shown
        AppTile {
            required property var modelData
            required property int index
            readonly property int at: root.page * (root.searching ? 0 : root.pageSize) + index
            x: root.geo.gx + (index % root.geo.cols) * (root.geo.tw + root.geo.hg)
            y: root.gridY + Math.floor(index / root.geo.cols) * (root.geo.th + root.geo.vg)
            width: root.geo.tw
            height: root.geo.th
            look: root.look
            iconScale: root.prefs.iconScale
            app: modelData
            query: root.session.query
            number: at + 1
            selected: root.session.selected === at
            onPointed: root.session.selected = at
            onChosen: root.session.activate(at)
        }
    }

    // files and web, below the matching apps
    Column {
        visible: root.searching
        x: root.geo.gx; y: root.extrasY
        width: root.gridWidth
        spacing: 4

        Meta {
            look: root.look
            height: 24
            text: root.session.files.length > 0
                ? root.look.t("FILES · %1", [String(root.session.files.length).padStart(2, "0")]) : root.look.t("WEB")
            font.pixelSize: 12
            color: root.look.galdr ? root.look.accentText : root.look.muted
        }
        Repeater {
            model: root.session.extras
            ResultRow {
                required property var modelData
                required property int index
                readonly property int at: root.session.apps.length + index
                width: root.gridWidth
                height: Math.max(root.look.ink ? 68 : 60, iconSize + 12)
                iconScale: Math.min(1.25, root.prefs.iconScale)
                look: root.look
                extra: modelData
                query: root.session.query
                number: at + 1
                plate: root.look.brutal && modelData.kind === "file"
                selected: root.session.selected === at
                onPointed: root.session.selected = at
                onChosen: root.session.activate(at)
            }
        }
    }

    Meta {
        visible: root.session.total === 0
        x: root.geo.gx; y: root.geo.gy + 40
        look: root.look
        text: root.look.t("NOTHING IN THIS CATEGORY")
        font.pixelSize: 13
    }

    Widgets {
        id: widgets
        visible: root.side
        x: root.geo.col[0]; y: root.geo.col[1]
        width: root.geo.col[2]; height: root.geo.col[3]
        wide: root.portrait
        look: root.look
        prefs: root.prefs
        live: root.live
    }

    Footer {
        x: root.portrait ? root.geo.gx : root.look.galdr ? 336 : root.geo.gx
        y: root.portrait ? root.sheetH - 48 : root.look.galdr ? 986 : root.look.ink ? 1000 : 990
        look: root.look
        grid: true
    }

    IconSize {
        x: root.portrait ? root.geo.gx + root.gridWidth - width : root.look.galdr ? 900 : root.look.ink ? 800 : 980
        y: root.portrait ? root.sheetH - 53 : root.look.ink ? 994 : root.look.galdr ? 983 : 985
        look: root.look
        prefs: root.prefs
    }

    // page marks
    Row {
        visible: !root.searching && root.pages > 1
        x: root.portrait ? (root.sheetW - width) / 2 : root.sheetW - width - (root.look.galdr ? 140 : 120)
        y: root.portrait ? (root.side ? root.cardsY - 24 : root.sheetH - 98)
            : root.look.ink ? 1001 : root.look.galdr ? 989 : 992
        spacing: root.look.ink ? 12 : 8
        Repeater {
            // at most twelve marks; the rest are counted by the page number
            model: Math.min(12, root.pages)
            Rectangle {
                required property int index
                readonly property bool on: index === Math.min(11, root.page)
                width: on && root.look.brutal ? 28 : root.look.ink ? 8 : 12
                height: root.look.ink ? 8 : 12
                radius: root.look.ink ? 4 : 0
                color: on ? (root.look.ink ? root.look.text : root.look.accent)
                    : root.look.ink ? "transparent" : root.look.lineStrong
                border.width: root.look.ink && !on ? 1 : 0
                border.color: root.look.text
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.session.selected = parent.index * root.pageSize
                }
            }
        }
    }

    Component {
        id: brutalSheet
        Item {
            Meta { visible: root.decor; x: 40; y: 28; look: root.look; text: "+  +  +  +  +  +  +  +"; font.pixelSize: 14 }
            Grid {
                visible: root.decor
                x: root.sheetW - 294; y: 24
                columns: 12
                columnSpacing: 19; rowSpacing: 12
                Repeater {
                    model: 36
                    Rectangle { width: 2; height: 2; color: root.look.alpha(root.look.muted, 0.7) }
                }
            }
            // upright the header lines up with the grid
            readonly property real margin: root.portrait ? root.geo.gx : 120
            id: brutal
            Row {
                x: brutal.margin; y: 88
                spacing: 10
                Title { id: name; look: root.look; text: root.look.t("APPS"); font.pixelSize: 96 }
                Rectangle { anchors.baseline: name.baseline; anchors.baselineOffset: -24; width: 24; height: 24; color: root.look.accent }
            }
            Meta {
                x: brutal.margin + 4; y: 200
                look: root.look
                font.pixelSize: 13
                text: "起動 // " + root.look.t(root.searching ? root.look.mark("%1 RESULTS")
                    : root.look.mark("%1 APPLICATIONS"), [String(root.session.total).padStart(2, "0")])
            }
            Rectangle { x: brutal.margin; y: 240; width: root.sheetW - 2 * x; height: 1; color: root.look.lineStrong }
            Hanko {
                visible: root.decor
                x: root.portrait ? root.sheetW - 128 - brutal.margin : 120
                y: root.portrait ? 76 : 752
                size: 128
                look: root.look
            }
        }
    }

    Component {
        id: galdrSheet
        Item {
            Rectangle {
                visible: !root.portrait
                width: 96; height: parent.height
                color: root.look.mix(root.look.surface, root.look.raised, 0.5)
            }
            Row {
                x: root.portrait ? root.geo.gx : 136; y: 40
                spacing: 8
                Title { id: name; look: root.look; text: root.look.t("LAUNCHER ARCHIVE"); font.pixelSize: 72; font.letterSpacing: 1 }
                Rectangle { anchors.baseline: name.baseline; anchors.baselineOffset: -12; width: 12; height: 12; color: root.look.accent }
            }
            Surface {
                x: root.sheetW - (root.portrait ? 60 + root.geo.gx : 92); y: 60
                width: 60; height: 60
                chamfer: 12
                fill: root.look.text
                Meta { anchors.centerIn: parent; look: root.look; text: root.look.t("ESC"); font.pixelSize: 13; color: root.look.surface }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.dismiss() }
            }
            Title { id: shelf; x: root.portrait ? root.geo.gx : 136; y: root.portrait ? root.sheetH - 108 : 948; look: root.look; text: root.look.t("COLLECTION"); color: root.look.accentText; font.pixelSize: 18; font.weight: Font.DemiBold; font.letterSpacing: 2 }
            Rectangle {
                visible: !root.portrait
                x: Math.max(232, shelf.x + shelf.width + 16); y: 961; width: 1876 - x; height: 2
                color: root.look.alpha(root.look.accent, 0.35)
            }
            Ruler { visible: root.decor && !root.portrait; x: 136; y: 988; ticks: 11; look: root.look }
            Meta {
                anchors { right: parent.right; rightMargin: root.portrait ? root.geo.gx : 44 }
                y: root.portrait ? root.sheetH - 102 : 988
                look: root.look
                color: root.look.text
                font.pixelSize: 13
                text: root.searching ? root.look.t("%1 RESULTS", [String(root.session.total).padStart(2, "0")])
                    : root.look.t("%1 APPS", [root.session.apps.length])
            }
        }
    }

    Component {
        id: inkSheet
        Item {
            Item {
                anchors.fill: parent
                visible: root.decor
                Blot { x: root.sheetW - 580; y: -380; width: 960; height: 860; tone: root.look.text; strength: 0.3 }
                Blot { x: root.sheetW - 320; y: -170; width: 460; height: 380; tone: root.look.text; strength: 0.3 }
                Blot { x: -360; y: root.sheetH - 360; width: 900; height: 620; tone: root.look.text; strength: 0.22 }
                Text {
                    x: root.sheetW - (root.portrait ? 620 : 500); y: root.portrait ? root.sheetH * 0.42 : 520
                    text: root.look.glyphs.charAt(1)
                    color: root.look.alpha(root.look.text, 0.065)
                    font.family: root.look.serif
                    font.pixelSize: 560
                }
                Text {
                    visible: !root.portrait
                    x: 100; y: 360
                    text: "静\nけ\nさ\nの\n中\nで"
                    horizontalAlignment: Text.AlignHCenter
                    lineHeight: 1.4
                    color: root.look.muted
                    font.family: root.look.serif
                    font.pixelSize: 20
                }
            }
            Text {
                x: 96; y: 66
                text: root.look.glyphs.charAt(0)
                color: root.look.accent
                font.family: root.look.serif
                font.weight: Font.Bold
                font.pixelSize: 56
            }
            Title { x: 180; y: 82; look: root.look; text: root.look.t("APPLICATIONS"); font.pixelSize: 40; font.letterSpacing: 12 }
            Rectangle {
                x: root.geo.gx
                y: root.sheetH - (root.portrait ? 72 : 106)
                width: root.portrait ? root.gridWidth : 1820 - x
                height: 1
                color: root.look.line
            }
        }
    }
}
