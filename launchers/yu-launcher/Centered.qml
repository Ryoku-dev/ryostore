import QtQuick
import Quickshell.Widgets
import "parts"
import "lib/search.js" as Search

// The centred panel: widget column, then search, categories and results.
Item {
    id: root

    property var look
    property var prefs
    property var session
    property bool live: false

    signal dismiss()
    signal playPause()

    function focusInput() { field.focusInput(); }

    readonly property bool side: widgets.any
    readonly property real sideWidth: root.side ? 360 : 0
    readonly property real mainWidth: root.look.ink ? 680 : 720
    readonly property real pad: root.look.ink ? 40 : 28
    readonly property real listTop: root.look.brutal ? 232 : root.look.galdr ? 216 : 228
    readonly property real footLine: root.look.brutal ? 626 : root.look.galdr ? 632 : 650
    // rows grow and shrink by as much as their icon does
    readonly property real iconGrowth: Math.round((root.look.ink ? 48 : root.look.galdr ? 42 : 40)
        * (root.prefs.iconScale - 1))
    // never lower than the two lines of text need
    readonly property real rowHeight: Math.max(root.look.ink ? 48 : 44, root.iconGrowth + (root.session.searching
        ? (root.look.brutal ? 52 : root.look.galdr ? 54 : 56)
        : (root.look.brutal ? 60 : root.look.galdr ? 64 : 72)))
    readonly property real corner: root.look.style.radius

    implicitWidth: root.sideWidth + root.mainWidth
    implicitHeight: root.look.ink ? 720 : 688

    // the list: headers while searching, then one line per result
    readonly property var entries: {
        const out = [];
        const apps = root.session.apps, files = root.session.files;
        const count = n => String(n).padStart(2, "0");
        if (root.session.searching && apps.length > 0)
            out.push({ header: root.look.t("APPLICATIONS · %1", [count(apps.length)]) });
        for (let i = 0; i < apps.length; i++)
            out.push({ app: apps[i], index: i });
        if (files.length > 0)
            out.push({ header: root.look.t("FILES · %1", [count(files.length)]) });
        for (let j = 0; j < root.session.extras.length; j++) {
            const extra = root.session.extras[j];
            if (extra.kind === "web")
                out.push({ header: root.look.t("WEB") });
            out.push({ extra: extra, index: apps.length + j });
        }
        return out;
    }
    function follow() {
        for (let i = 0; i < root.entries.length; i++)
            if (root.entries[i].index === root.session.selected) {
                // keep a section header visible with its first line
                if (i > 0 && root.entries[i - 1].header !== undefined)
                    list.positionViewAtIndex(i - 1, ListView.Contain);
                list.positionViewAtIndex(i, ListView.Contain);
                return;
            }
    }
    Connections {
        target: root.session
        function onSelectedChanged() { root.follow(); }
    }
    onEntriesChanged: Qt.callLater(() => {
        if (root.session.selected === 0)
            list.positionViewAtBeginning();
    })

    // hard offset shadow
    Rectangle {
        visible: root.look.style.shadowLevel === 2
        x: 14; y: 14
        width: parent.width; height: parent.height
        radius: root.corner
        color: root.look.alpha(Qt.darker(root.look.surface, 2.2), 0.65)
    }

    // clicks on the panel are not clicks outside
    MouseArea { anchors.fill: parent }

    Widgets {
        id: widgets
        visible: root.side
        width: root.sideWidth
        height: parent.height
        look: root.look
        prefs: root.prefs
        live: root.live
        joined: true
    }
    Rectangle {
        visible: root.side
        x: root.sideWidth
        width: 1; height: parent.height
        z: 2
        color: root.look.ink ? root.look.line : "transparent"
    }

    Item {
        id: main
        x: root.sideWidth
        width: root.mainWidth
        height: parent.height

        Surface {
            anchors.fill: parent
            radius: root.corner
            rounded: [!root.side, true, true, !root.side]
            chamfer: root.look.galdr ? root.look.style.chamferSize : 0
            cuts: [false, true, false, !root.side]
            fill: root.look.surface
        }

        // paper washes
        ClippingRectangle {
            anchors.fill: parent
            color: "transparent"
            topRightRadius: root.corner
            bottomRightRadius: root.corner
            topLeftRadius: root.side ? 0 : root.corner
            bottomLeftRadius: root.side ? 0 : root.corner
            visible: root.look.ink && root.prefs.value.decor
            Blot { x: parent.width - 230; y: -130; width: 340; height: 280; tone: root.look.text; strength: 0.34 }
            Text {
                x: parent.width - 290; y: parent.height - 300
                text: root.look.glyphs.charAt(1)
                color: root.look.alpha(root.look.text, 0.07)
                font.family: root.look.serif
                font.pixelSize: 300
            }
        }

        // ── header ──────────────────────────────────────────────────────
        Loader {
            anchors.fill: parent
            sourceComponent: root.look.galdr ? galdrHead : root.look.ink ? inkHead : brutalHead
        }

        SearchField {
            id: field
            x: root.pad
            y: root.look.brutal ? 96 : root.look.galdr ? 92 : 106
            width: parent.width - 2 * root.pad
            height: root.look.ink ? 58 : 56
            look: root.look
            session: root.session
            textSize: root.look.ink ? 22 : 18
            onDismiss: root.dismiss()
            onPlayPause: root.playPause()
            onResize: step => root.prefs.resizeIcons(step)
        }

        Categories {
            x: root.pad
            y: root.look.ink ? 184 : 170
            look: root.look
            session: root.session
        }
        Rectangle {
            visible: !root.look.ink
            x: root.pad; y: root.look.brutal ? 218 : 202
            width: parent.width - 2 * root.pad; height: 1
            color: root.look.line
        }

        ListView {
            id: list
            x: root.look.brutal ? root.pad : root.look.galdr ? root.pad : 24
            y: root.listTop
            width: parent.width - 2 * x
            height: root.footLine - y - 6
            clip: true
            spacing: root.look.ink && !root.session.searching ? 10 : root.session.searching ? 2 : 4
            boundsBehavior: Flickable.StopAtBounds
            model: root.entries

            delegate: Loader {
                id: slot
                required property var modelData
                width: ListView.view.width
                height: modelData.header !== undefined ? 22 : root.rowHeight
                sourceComponent: modelData.header !== undefined ? heading : line

                Component {
                    id: heading
                    Meta {
                        look: root.look
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: root.look.ink ? 16 : 0
                        text: slot.modelData.header
                        font.pixelSize: root.look.ink ? 10 : 11
                        color: root.look.galdr ? root.look.accentText : root.look.muted
                    }
                }
                Component {
                    id: line
                    ResultRow {
                        look: root.look
                        iconScale: root.prefs.iconScale
                        app: slot.modelData.app || null
                        extra: slot.modelData.extra || null
                        query: root.session.query
                        number: slot.modelData.index + 1
                        selected: root.session.selected === slot.modelData.index
                        onPointed: root.session.selected = slot.modelData.index
                        onChosen: root.session.activate(slot.modelData.index)
                    }
                }
            }
        }

        Meta {
            visible: root.session.total === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.listTop + 60
            look: root.look
            text: root.look.t("NOTHING IN THIS CATEGORY")
        }

        Rectangle {
            x: root.pad; y: root.footLine
            width: parent.width - 2 * root.pad; height: 1
            color: root.look.line
        }
        Ruler {
            visible: root.look.galdr && root.prefs.value.decor
            x: root.pad; y: root.footLine - 7
            height: 7
            look: root.look
        }
        Footer {
            x: root.pad; y: root.footLine + (root.look.ink ? 24 : 20)
            look: root.look
        }
        IconSize {
            anchors { right: parent.right; rightMargin: root.pad + (root.look.ink ? 0 : 46) }
            y: root.footLine + 14
            look: root.look
            prefs: root.prefs
        }
        Meta {
            visible: !root.look.ink
            anchors { right: parent.right; rightMargin: root.pad }
            y: root.footLine + 20
            look: root.look
            color: root.look.text
            text: String(root.session.total).padStart(2, "0")
            font.pixelSize: 12
        }

        Item {
            visible: root.look.galdr && root.prefs.value.decor
            anchors.fill: parent
            Poly { x: parent.width - 18; y: parent.height - 18; width: 28; height: 28; d: "M28 0 L28 28 L0 28"; stroke: root.look.accent; line: 2 }
        }
    }

    Poly {
        visible: root.look.galdr && root.prefs.value.decor
        x: -10; y: -10; width: 28; height: 28
        d: "M0 28 L0 0 L28 0"
        stroke: root.look.accent
        line: 2
    }

    Component {
        id: brutalHead
        Item {
            Row {
                x: 28; y: 22
                spacing: 6
                Title { id: name; look: root.look; text: root.look.t("APPS"); font.pixelSize: 40 }
                Rectangle { anchors.baseline: name.baseline; anchors.baselineOffset: -10; width: 10; height: 10; color: root.look.accent }
            }
            Meta { x: 188; y: 48; look: root.look; text: "起動 // " + root.look.t("LAUNCHER"); font.pixelSize: 12 }
            Hanko {
                visible: root.prefs.value.decor
                anchors { right: parent.right; rightMargin: 28 }
                y: 16
                look: root.look
            }
        }
    }
    Component {
        id: galdrHead
        Item {
            Row {
                x: 28; y: 18
                spacing: 6
                Title { id: name; look: root.look; text: root.look.t("LAUNCHER"); font.pixelSize: 46; font.letterSpacing: 1 }
                Rectangle { anchors.baseline: name.baseline; anchors.baselineOffset: -8; width: 8; height: 8; color: root.look.accent }
            }
            Text {
                visible: root.prefs.value.decor
                anchors { right: parent.right; rightMargin: 28 }
                y: 34
                text: root.look.glyphs
                color: root.look.muted
                font.family: root.look.runes
                font.pixelSize: 18
                font.letterSpacing: 6
            }
        }
    }
    Component {
        id: inkHead
        Item {
            Text {
                x: 40; y: 28
                text: root.look.glyphs.charAt(0)
                color: root.look.accent
                font.family: root.look.serif
                font.weight: Font.Bold
                font.pixelSize: 34
            }
            Title { x: 94; y: 38; look: root.look; text: root.look.t("APPLICATIONS"); font.pixelSize: 28; font.letterSpacing: 8 }
        }
    }
}
