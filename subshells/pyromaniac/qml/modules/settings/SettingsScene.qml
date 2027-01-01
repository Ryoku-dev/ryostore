/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import QtQuick3D
import Quickshell
import "../../theme"
import "../../primitives"
import "../../props"
import "../../services"

// lighter drops in, strikes, burns open the settings sheet.
Item {
    id: root

    property bool open: false
    property bool previewMode: false
    signal closeRequested()
    signal closed()

    readonly property real upp: 220 / Math.max(1, height)
    readonly property point lighterHomePx: Qt.point(Math.round(width * 0.14), Math.round(height * 0.58))
    readonly property rect sheetRect: Qt.rect(
        Math.round(width * 0.36),
        Math.round(height * 0.08),
        Math.round(Math.min(1140, width * 0.59)),
        Math.round(Math.min(900, height * 0.84))
    )
    function px2u(x, y) { return Qt.vector3d((x - width / 2) * upp, -(y - height / 2) * upp, 0); }

    property real door: 0
    property real dropY: 0          // 0 above screen, 1 settled, 2 fallen through floor
    property real swing: 0          // pendulum angle in degrees
    property real lid: 0
    property real wheel: 0
    property real flame: 0
    property real reveal: 0
    property bool _closing: false
    property int activeRow: 0
    property string activeTab: "all" // "all" | "city" | "bar" | "lighter" | "theme" | "about"

    readonly property var categoryTabs: [
        { id: "all",     label: "ALL" },
        { id: "city",    label: "CITY" },
        { id: "bar",     label: "BAR & DESK" },
        { id: "lighter", label: "LAUNCHER" },
        { id: "theme",   label: "THEME" },
        { id: "about",   label: "ABOUT" }
    ]

    function openExternal(url) {
        if (!previewMode && url && url.length > 0)
            Quickshell.execDetached(["xdg-open", url]);
    }

    readonly property var allRows: [
        {
            cat: "city",
            section: "// 01   left city sidebar",
            key: "cityEnabled",
            label: "City strip",
            hint: "Interactive 2 a.m. street on the left edge",
            current: Settings.cityEnabled,
            options: [{ value: true, label: "ON" }, { value: false, label: "OFF" }]
        },
        {
            cat: "city",
            section: "",
            key: "cityAutohide",
            label: "City autohide",
            hint: "Slide left sidebar away when windows crowd it",
            current: Settings.cityAutohide,
            options: [{ value: false, label: "OFF" }, { value: true, label: "ON" }]
        },
        {
            cat: "city",
            section: "",
            key: "cityWidth",
            label: "City width",
            hint: "Sidebar width in pixels",
            current: Settings.cityWidth,
            options: [{ value: 240, label: "240" }, { value: 300, label: "300" }, { value: 360, label: "360" }]
        },
        {
            cat: "city",
            section: "",
            key: "cityPixel",
            label: "City pixel size",
            hint: "Integer art pixel scale",
            current: Settings.cityPixel,
            options: [{ value: 2, label: "2PX" }, { value: 3, label: "3PX" }, { value: 4, label: "4PX" }]
        },
        {
            cat: "city",
            section: "",
            key: "cityTicker",
            label: "Scanner ticker",
            hint: "30 cps event readout in the top bar",
            current: Settings.cityTicker,
            options: [{ value: true, label: "ON" }, { value: false, label: "OFF" }]
        },
        {
            cat: "city",
            section: "",
            key: "cityFollowsPalette",
            label: "City palette",
            hint: "Follow wallpaper colours or stay classic amber",
            current: Settings.cityFollowsPalette,
            options: [{ value: true, label: "MATCH" }, { value: false, label: "PYRO" }]
        },
        {
            cat: "bar",
            section: "// 02   top bar & desk",
            key: "barAutohide",
            label: "Bar autohide",
            hint: "Hide top bar when windows are near; push top edge",
            current: Settings.barAutohide,
            options: [{ value: false, label: "OFF" }, { value: true, label: "ON" }]
        },
        {
            cat: "bar",
            section: "",
            key: "clock24",
            label: "Clock format",
            hint: "Top bar time display",
            current: Settings.clock24,
            options: [{ value: true, label: "24H" }, { value: false, label: "12H" }]
        },
        {
            cat: "bar",
            section: "",
            key: "screencopy",
            label: "Overview previews",
            hint: "Live window frames vs pixel icons",
            current: Settings.screencopy,
            options: [{ value: true, label: "LIVE" }, { value: false, label: "ICONS" }]
        },
        {
            cat: "lighter",
            section: "// 03   launcher & 3d",
            key: "launcherIntro",
            label: "Launcher intro",
            hint: "Lighter choreography on open",
            current: Settings.launcherIntro,
            options: [{ value: "full", label: "FULL" }, { value: "quick", label: "QUICK" }, { value: "off", label: "OFF" }]
        },
        {
            cat: "lighter",
            section: "",
            key: "launcherSpeed",
            label: "Launcher speed",
            hint: "Playback speed for open, close, and launch",
            current: Settings.launcherSpeed,
            options: [
                { value: 50, label: "0.5X" },
                { value: 100, label: "1X" },
                { value: 150, label: "1.5X" },
                { value: 200, label: "2X" }
            ]
        },
        {
            cat: "lighter",
            section: "",
            key: "stagePixel",
            label: "3D pixel size",
            hint: "PS2 downscale factor for 3D props",
            current: Settings.stagePixel,
            options: [{ value: 2, label: "2PX" }, { value: 3, label: "3PX" }, { value: 4, label: "4PX" }]
        },
        {
            cat: "theme",
            section: "// 04   theme & motion",
            key: "paletteMode",
            label: "Wallpaper palette",
            hint: "Follow Ryoku matugen colours (fire only or full)",
            current: Settings.paletteMode,
            options: [
                { value: "pyro", label: "PYRO" },
                { value: "accent", label: "ACCENT" },
                { value: "full", label: "FULL" }
            ]
        },
        {
            cat: "theme",
            section: "",
            key: "ditherIcons",
            label: "15-colour icon palette",
            hint: "Bayer-dither app and tray icons into Pyro hues",
            current: Settings.ditherIcons,
            options: [{ value: true, label: "PS2" }, { value: false, label: "RAW" }]
        },
        {
            cat: "theme",
            section: "",
            key: "reducedMotion",
            label: "Reduce motion",
            hint: "Cut animations and stepped loops",
            current: Settings.reducedMotion,
            options: [{ value: false, label: "OFF" }, { value: true, label: "ON" }]
        }
    ]

    readonly property var rowsModel: {
        if (activeTab === "about") return [];
        if (activeTab === "all") return allRows;
        return allRows.filter(function(r) { return r.cat === activeTab; });
    }
    onActiveTabChanged: {
        activeRow = 0;
        if (flick) flick.contentY = 0;
    }

    function stepOption(rowIndex, delta) {
        if (rowIndex < 0 || rowIndex >= rowsModel.length) return;
        const item = rowsModel[rowIndex];
        let curIdx = 0;
        for (let i = 0; i < item.options.length; ++i) {
            if (item.options[i].value === item.current) { curIdx = i; break; }
        }
        const nextIdx = (curIdx + delta + item.options.length) % item.options.length;
        applySetting(item.key, item.options[nextIdx].value);
    }

    focus: !previewMode
    Keys.onPressed: function(ev) {
        if (ev.key === Qt.Key_Escape) { root.closeRequested(); ev.accepted = true; }
        else if (root.rowsModel.length === 0) { return; }
        else if (ev.key === Qt.Key_Down || ev.key === Qt.Key_J) {
            root.activeRow = (root.activeRow + 1) % root.rowsModel.length;
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Up || ev.key === Qt.Key_K) {
            root.activeRow = (root.activeRow - 1 + root.rowsModel.length) % root.rowsModel.length;
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Right || ev.key === Qt.Key_L || ev.key === Qt.Key_Space || ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
            root.stepOption(root.activeRow, 1);
            ev.accepted = true;
        } else if (ev.key === Qt.Key_Left || ev.key === Qt.Key_H) {
            root.stepOption(root.activeRow, -1);
            ev.accepted = true;
        }
    }

    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    function openSeq() {
        _closing = false;
        activeRow = 0;
        closeAnim.stop();
        if (!previewMode) root.forceActiveFocus();
        if (Settings.motionReduced) {
            door = 0.76; dropY = 1; swing = 0; lid = 1; wheel = 540; flame = 1; reveal = 1;
        } else {
            openAnim.restart();
        }
    }

    function closeSeq() {
        if (_closing) return;
        _closing = true;
        openAnim.stop();
        closeAnim.restart();
    }

    function applySetting(key, value) {
        if (!previewMode) Settings.set(key, value);
        if (!Settings.motionReduced) sparks.burstArc(root.wickPx.x + 8, root.wickPx.y - 4, 12, -0.7, 1.4);
    }

    function resetAll() {
        if (!previewMode) Settings.resetDefaults();
        if (!Settings.motionReduced) sparks.burstArc(root.wickPx.x + 8, root.wickPx.y - 6, 22, -0.9, 1.8);
    }

    SequentialAnimation {
        id: openAnim
        ScriptAction { script: { root.door = 0; root.dropY = 0; root.swing = 22; root.lid = 0; root.wheel = 0; root.flame = 0; root.reveal = 0; } }
        ParallelAnimation {
            NumberAnimation { target: root; property: "door"; to: 0.76; duration: 180 }
            NumberAnimation { target: root; property: "dropY"; to: 1; duration: Pyro.drop; easing.type: Easing.OutBounce }
            SequentialAnimation {
                NumberAnimation { target: root; property: "swing"; to: -14; duration: 220; easing.type: Easing.InOutSine }
                NumberAnimation { target: root; property: "swing"; to: 8; duration: 180; easing.type: Easing.InOutSine }
                NumberAnimation { target: root; property: "swing"; to: -3; duration: 140; easing.type: Easing.InOutSine }
                NumberAnimation { target: root; property: "swing"; to: 0; duration: 110; easing.type: Easing.OutQuad }
            }
        }
        NumberAnimation { target: root; property: "lid"; to: 1; duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "wheel"; to: 540; duration: 140; easing.type: Easing.OutQuad }
            ScriptAction { script: sparks.burstArc(root.wickPx.x + 14, root.wickPx.y + 2, 24, -0.65, 1.35) }
        }
        NumberAnimation { target: root; property: "flame"; to: 1; duration: 120; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "reveal"; to: 1; duration: 520; easing.type: Easing.InOutQuad }
    }

    SequentialAnimation {
        id: closeAnim
        ParallelAnimation {
            NumberAnimation { target: root; property: "reveal"; to: 0; duration: Settings.motionReduced ? 1 : 240; easing.type: Easing.InQuad }
            NumberAnimation { target: root; property: "lid"; to: 0; duration: Settings.motionReduced ? 1 : 120; easing.type: Easing.InQuad }
            SequentialAnimation {
                PauseAnimation { duration: Settings.motionReduced ? 0 : 60 }
                NumberAnimation { target: root; property: "flame"; to: 0; duration: 1 }
            }
            SequentialAnimation {
                PauseAnimation { duration: Settings.motionReduced ? 0 : 120 }
                NumberAnimation { target: root; property: "dropY"; to: 2; duration: Settings.motionReduced ? 1 : 260; easing.type: Easing.InQuad }
            }
            SequentialAnimation {
                PauseAnimation { duration: Settings.motionReduced ? 0 : 220 }
                NumberAnimation { target: root; property: "door"; to: 0; duration: Settings.motionReduced ? 1 : 150 }
            }
        }
        ScriptAction { script: root.closed() }
    }

    // Click outside the sheet closes settings
    MouseArea {
        anchors.fill: parent
        enabled: !root.previewMode
        onClicked: function(m) {
            const r = root.sheetRect;
            if (m.x < r.x - 24 || m.x > r.x + r.width + 24 || m.y < r.y - 24 || m.y > r.y + r.height + 24)
                root.closeRequested();
        }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: root.door
        visible: root.door > 0
        pixel: 3
    }

    // ── settings sheet revealed via BurnReveal from the flame ──────────
    Item {
        id: sheetLayer
        anchors.fill: parent

        Item {
            id: sheetBox
            x: root.sheetRect.x
            y: root.sheetRect.y
            width: root.sheetRect.width
            height: root.sheetRect.height

            // Hard 10 px ink offset shadow
            Chamfer {
                x: 10; y: 10
                width: parent.width; height: parent.height
                cut: 24
                fill: Pyro.ink
                strokeW: 0
            }

            // Chamfered char-mesh slab body lit from the lighter flame
            Item {
                id: sheetClip
                anchors.fill: parent

                CharMesh {
                    id: sheetMesh
                    anchors.fill: parent
                    visible: false
                    layer.enabled: true
                    cellSize: 54
                    seed: 19.7
                    lightAt: Qt.point(root.wickPx.x - sheetBox.x, root.wickPx.y - sheetBox.y)
                    lightReach: Math.max(width, height) * 0.9
                    heat: 0.68 * root.flame
                }

                Shape {
                    id: sheetShape
                    anchors.fill: parent
                    preferredRendererType: Shape.GeometryRenderer
                    antialiasing: false
                    readonly property real k: 24
                    readonly property real i: Pyro.stroke / 2
                    ShapePath {
                        fillItem: sheetMesh
                        strokeColor: Pyro.ink
                        strokeWidth: Pyro.stroke
                        joinStyle: ShapePath.MiterJoin
                        capStyle: ShapePath.SquareCap
                        startX: sheetShape.i + sheetShape.k; startY: sheetShape.i
                        PathLine { x: sheetBox.width - sheetShape.i - sheetShape.k; y: sheetShape.i }
                        PathLine { x: sheetBox.width - sheetShape.i; y: sheetShape.i + sheetShape.k }
                        PathLine { x: sheetBox.width - sheetShape.i; y: sheetBox.height - sheetShape.i - sheetShape.k }
                        PathLine { x: sheetBox.width - sheetShape.i - sheetShape.k; y: sheetBox.height - sheetShape.i }
                        PathLine { x: sheetShape.i + sheetShape.k; y: sheetBox.height - sheetShape.i }
                        PathLine { x: sheetShape.i; y: sheetBox.height - sheetShape.i - sheetShape.k }
                        PathLine { x: sheetShape.i; y: sheetShape.i + sheetShape.k }
                        PathLine { x: sheetShape.i + sheetShape.k; y: sheetShape.i }
                    }
                }

                // Header
                Item {
                    id: header
                    anchors {
                        left: parent.left; right: parent.right; top: parent.top
                        leftMargin: 36; rightMargin: 32; topMargin: 24
                    }
                    height: 64

                    Label {
                        id: heading
                        anchors { left: parent.left; top: parent.top }
                        voice: "display"
                        size: 44
                        color: Pyro.bone
                        text: "Settings"
                    }

                    Label {
                        anchors { left: heading.left; top: heading.bottom; topMargin: 2 }
                        voice: "mono"
                        size: 13
                        color: Pyro.ash
                        text: "\u2191\u2193 row   \u2190\u2192 set   esc close"
                    }

                    Item {
                        anchors { right: parent.right; top: parent.top; topMargin: 4 }
                        width: 78
                        height: 34

                        BoneSlab {
                            anchors.fill: parent
                            small: true
                            hovered: escHover.hovered
                            pressed: escTap.pressed
                            Label {
                                anchors.centerIn: parent
                                voice: "mono"
                                size: 13
                                color: Pyro.ink
                                text: "ESC \u00D7"
                            }
                        }
                        HoverHandler { id: escHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: escTap; onTapped: root.closeRequested() }
                    }
                }

                Rectangle {
                    id: headerRule
                    anchors {
                        left: parent.left; right: parent.right; top: header.bottom
                        leftMargin: 36; rightMargin: 32; topMargin: 10
                    }
                    height: 3
                    color: Pyro.ink
                }

                Item {
                    id: catStrip
                    anchors {
                        left: parent.left; right: parent.right; top: headerRule.bottom
                        leftMargin: 36; rightMargin: 32; topMargin: 10
                    }
                    height: 30
                    readonly property int curIdx: {
                        for (let i = 0; i < root.categoryTabs.length; i++)
                            if (root.categoryTabs[i].id === root.activeTab) return i;
                        return 0;
                    }
                    readonly property real tabW: Math.floor((width - (root.categoryTabs.length - 1) * 6) / root.categoryTabs.length)

                    BoneSlab {
                        x: catStrip.curIdx * (catStrip.tabW + 6)
                        width: catStrip.tabW
                        height: 30
                        small: true
                        selected: true
                        fill: Pyro.ember
                        z: 1
                        Behavior on x {
                            enabled: !Settings.motionReduced
                            NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
                        }
                    }

                    Row {
                        anchors.fill: parent
                        spacing: 6
                        z: 2
                        Repeater {
                            model: root.categoryTabs
                            delegate: Item {
                                id: cTab
                                required property var modelData
                                readonly property bool cur: root.activeTab === modelData.id
                                width: catStrip.tabW
                                height: 30

                                Chamfer {
                                    visible: !cTab.cur
                                    anchors.fill: parent; cut: 5
                                    fill: ctHov.hovered ? Pyro.char2 : Pyro.char0
                                    strokeColor: Pyro.ink; strokeW: 2
                                }
                                Label {
                                    anchors.centerIn: parent
                                    voice: "mono"; size: 10
                                    color: cTab.cur ? Pyro.hot : (ctHov.hovered ? Pyro.bone : Pyro.ash)
                                    text: cTab.modelData.label
                                }
                                HoverHandler { id: ctHov; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: root.activeTab = cTab.modelData.id }
                            }
                        }
                    }
                }

                Flickable {
                    id: flick
                    anchors {
                        left: parent.left; right: parent.right
                        top: catStrip.bottom; bottom: footerBar.top
                        leftMargin: 36; rightMargin: 32; topMargin: 10; bottomMargin: 12
                    }
                    clip: true
                    contentWidth: width
                    contentHeight: root.activeTab === "about" ? aboutCol.implicitHeight : rowsCol.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: aboutCol
                        visible: root.activeTab === "about"
                        width: parent.width
                        spacing: 12

                        Item {
                            width: parent.width
                            height: 22
                            Row {
                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 2 }
                                spacing: 10
                                Rectangle { width: 6; height: 6; anchors.verticalCenter: parent.verticalCenter; color: Pyro.ember }
                                Label { id: abSec; voice: "mono"; size: 12; color: Pyro.flame; text: "// credits & licence" }
                                Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Math.max(0, parent.width - abSec.implicitWidth - 26); height: 2; color: Pyro.char3 }
                            }
                        }

                        // Author dossier
                        Item {
                            width: parent.width
                            height: 88
                            Chamfer { x: 4; y: 4; width: parent.width - 4; height: parent.height - 4; cut: 10; fill: Pyro.ink; strokeW: 0 }
                            Chamfer { width: parent.width - 4; height: parent.height - 4; cut: 10; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: Pyro.stroke }
                            Column {
                                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 20; rightMargin: 20 }
                                spacing: 5
                                Row {
                                    spacing: 10
                                    Label { voice: "display"; size: 22; color: Pyro.hot; text: "PYROMANIAC" }
                                    Label { anchors.bottom: parent.bottom; anchors.bottomMargin: 2; voice: "mono"; size: 11; color: Pyro.flame; text: "v1.0.0  ·  GPL-3.0-only" }
                                }
                                Label { voice: "label"; size: 14; color: Pyro.bone; text: "Created by dodo986" }
                            }
                        }

                        // Links
                        Flow {
                            width: parent.width
                            spacing: 8
                            Repeater {
                                model: [
                                    { label: "GitHub · dodo986", url: "https://github.com/dodo986" },
                                    { label: "Pyromaniac in ryostore", url: "https://github.com/Ryoku-dev/ryostore/tree/unstable-dev/subshells/pyromaniac" },
                                    { label: "Internet Angel", url: "https://github.com/Ryoku-dev/ryostore/tree/unstable-dev/subshells/internet-angel" },
                                    { label: "Valentines", url: "https://github.com/Ryoku-dev/ryostore/tree/unstable-dev/subshells/valentines" }
                                ]
                                delegate: Item {
                                    id: linkBtn
                                    required property var modelData
                                    width: Math.max(150, linkLbl.implicitWidth + 24)
                                    height: 36
                                    BoneSlab {
                                        anchors.fill: parent
                                        cut: 6
                                        selected: linkHov.hovered
                                        pressed: linkTap.pressed
                                        Label {
                                            id: linkLbl
                                            anchors.centerIn: parent
                                            voice: "mono"
                                            size: 11
                                            color: linkHov.hovered ? Pyro.hot : Pyro.ink
                                            text: linkBtn.modelData.label + " \u2197"
                                        }
                                    }
                                    HoverHandler { id: linkHov; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { id: linkTap; onTapped: root.openExternal(linkBtn.modelData.url) }
                                }
                            }
                        }

                        // GPLv3 Section 7 attribution terms
                        Item {
                            width: parent.width
                            height: 118
                            Chamfer { x: 4; y: 4; width: parent.width - 4; height: parent.height - 4; cut: 10; fill: Pyro.ink; strokeW: 0 }
                            Chamfer { width: parent.width - 4; height: parent.height - 4; cut: 10; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: Pyro.stroke }
                            Column {
                                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 20; rightMargin: 20 }
                                spacing: 5
                                Label { voice: "mono"; size: 11; color: Pyro.flame; text: "// licence & attribution  (GPL-3.0-only, section 7)" }
                                Label { width: parent.width; wrapMode: Text.WordWrap; voice: "mono"; size: 11; color: Pyro.bone; text: "Every copy or modified version must keep NOTICE, credit dodo986, mark changes clearly, and show:" }
                                Label { width: parent.width; wrapMode: Text.WordWrap; voice: "mono"; size: 10; color: Pyro.core; text: "Based on Pyromaniac by dodo986, made for Ryoku (https://github.com/Ryoku-dev/ryostore/tree/unstable-dev/subshells/pyromaniac)" }
                            }
                        }
                    }

                    Column {
                        id: rowsCol
                        visible: root.activeTab !== "about"
                        width: parent.width
                        spacing: 5

                        Repeater {
                            model: root.rowsModel
                            delegate: Column {
                                id: rowWrap
                                required property var modelData
                                required property int index
                                readonly property bool isFocused: index === root.activeRow
                                width: rowsCol.width
                                spacing: 3

                                // Section divider when starting a new group
                                Item {
                                    visible: rowWrap.modelData.section.length > 0
                                    width: parent.width
                                    height: rowWrap.index === 0 ? 18 : 22

                                    Row {
                                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 2 }
                                        spacing: 10

                                        Rectangle {
                                            width: 6; height: 6
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: Pyro.ember
                                        }

                                        Label {
                                            id: secLbl
                                            voice: "mono"
                                            size: 12
                                            color: Pyro.flame
                                            text: rowWrap.modelData.section
                                        }

                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: Math.max(0, parent.width - secLbl.implicitWidth - 26)
                                            height: 2
                                            color: Pyro.char3
                                        }
                                    }
                                }

                                // Chamfered char-slab row with hard 4 px ink offset shadow (no rounded SaaS boxes)
                                Item {
                                    width: parent.width
                                    height: 41

                                    Chamfer {
                                        x: 4; y: 4
                                        width: parent.width - 4
                                        height: parent.height - 4
                                        cut: 9
                                        fill: Pyro.ink
                                        strokeW: 0
                                    }

                                    Chamfer {
                                        width: parent.width - 4
                                        height: parent.height - 4
                                        cut: 9
                                        fill: rowWrap.isFocused ? Pyro.char2 : (rowHover.hovered ? Pyro.char1 : Pyro.char0)
                                        strokeColor: Pyro.ink
                                        strokeW: Pyro.stroke
                                    }

                                    // Chunky PS2 diamond indicator on active row (no SaaS vertical bar)
                                    Rectangle {
                                        visible: rowWrap.isFocused
                                        x: 10; y: 15; width: 8; height: 8
                                        rotation: 45
                                        color: Pyro.ember
                                        border.width: 2
                                        border.color: Pyro.ink
                                    }

                                    HoverHandler {
                                        id: rowHover
                                        onHoveredChanged: if (hovered) root.activeRow = rowWrap.index
                                    }

                                    Column {
                                        anchors {
                                            left: parent.left
                                            leftMargin: 26
                                            verticalCenter: parent.verticalCenter
                                            verticalCenterOffset: -2
                                        }
                                        spacing: 1

                                        Label {
                                            voice: "label"
                                            size: 14
                                            color: rowWrap.isFocused ? Pyro.hot : Pyro.bone
                                            text: rowWrap.modelData.label
                                        }

                                        Label {
                                            voice: "mono"
                                            size: 11
                                            color: Pyro.ash
                                            text: rowWrap.modelData.hint
                                        }
                                    }

                                    Row {
                                        anchors {
                                            right: parent.right
                                            rightMargin: 12
                                            verticalCenter: parent.verticalCenter
                                        }
                                        spacing: 8

                                        Repeater {
                                            model: rowWrap.modelData.options
                                            delegate: Item {
                                                id: optBtn
                                                required property var modelData
                                                readonly property bool active: rowWrap.modelData.current === modelData.value

                                                width: Math.max(62, optLabel.implicitWidth + 22)
                                                height: 32

                                                BoneSlab {
                                                    id: optSlab
                                                    anchors.fill: parent
                                                    cut: 6
                                                    selected: optBtn.active
                                                    hovered: optHover.hovered && !optBtn.active
                                                    pressed: optTap.pressed

                                                    Label {
                                                        id: optLabel
                                                        anchors.centerIn: parent
                                                        voice: "mono"
                                                        size: 12
                                                        color: optSlab.textColor
                                                        text: optBtn.modelData.label
                                                    }
                                                }

                                                HoverHandler { id: optHover; cursorShape: Qt.PointingHandCursor }
                                                TapHandler {
                                                    id: optTap
                                                    onTapped: {
                                                        root.activeRow = rowWrap.index;
                                                        root.applySetting(rowWrap.modelData.key, optBtn.modelData.value);
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Footer bar: item store path + Reset Defaults chip
                Item {
                    id: footerBar
                    anchors {
                        left: parent.left; right: parent.right; bottom: parent.bottom
                        leftMargin: 36; rightMargin: 32; bottomMargin: 18
                    }
                    height: 44

                    Rectangle {
                        anchors { left: parent.left; right: parent.right; top: parent.top }
                        height: 2
                        color: Pyro.ink
                    }

                    Row {
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter; verticalCenterOffset: 3 }
                        spacing: 12

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            voice: "mono"
                            size: 11
                            color: Pyro.smoke
                            text: "~/.config/ryoku/subshells/pyromaniac/settings.json"
                        }

                        Item {
                            width: creditLbl.implicitWidth + 14
                            height: 22
                            Chamfer {
                                anchors.fill: parent
                                cut: 4
                                fill: crHov.hovered ? Pyro.ember : Pyro.char2
                                strokeColor: Pyro.ink
                                strokeW: 2
                            }
                            Label {
                                id: creditLbl
                                anchors.centerIn: parent
                                voice: "mono"
                                size: 10
                                color: crHov.hovered ? Pyro.hot : Pyro.bone
                                text: "by dodo986"
                            }
                            HoverHandler { id: crHov; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: root.activeTab = "about" }
                        }
                    }

                    Item {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter; verticalCenterOffset: 2 }
                        width: 126
                        height: 32

                        BoneSlab {
                            id: resetSlab
                            anchors.fill: parent
                            cut: 6
                            hovered: resetHover.hovered
                            pressed: resetTap.pressed
                            fill: resetHover.hovered ? Pyro.ember : Pyro.blood
                            strokeColor: Pyro.ink

                            Label {
                                anchors.centerIn: parent
                                voice: "mono"
                                size: 11
                                color: Pyro.bone
                                text: "RESET DEFAULTS"
                            }
                        }

                        HoverHandler { id: resetHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: resetTap; onTapped: root.resetAll() }
                    }
                }
            }
        }
    }

    BurnReveal {
        anchors.fill: parent
        source: sheetLayer
        progress: root.reveal
        origin: root.wickPx
        band: Math.round(root.height * 0.04)
        visible: root.reveal > 0
    }

    // ── 3D lighter dropping from top & lighting the sheet ──────────────
    Ps2Stage {
        id: ps2
        anchors.fill: parent
        pixel: Settings.stagePixel
        camera.position: Qt.vector3d(0, 0, 440)
        camera.fieldOfView: 28

        Node {
            id: lighterRig
            readonly property vector3d home: root.px2u(root.lighterHomePx.x, root.lighterHomePx.y)
            readonly property real yOffset: root.dropY <= 1
                ? (1 - root.dropY) * (root.height * 0.55 * root.upp + 130)
                : -(root.dropY - 1) * (root.height * 0.55 * root.upp + 150)

            position: Qt.vector3d(home.x, home.y + yOffset, home.z)
            eulerRotation: Qt.vector3d(12, -20, root.swing)
            scale: Qt.vector3d(1.42, 1.42, 1.42)

            Lighter {
                id: lighter
                ink: ps2.ink
                position: Qt.vector3d(0, -28, 0)
                lid: root.lid
                wheel: root.wheel
                flame: root.flame
            }
        }
    }

    property point wickPx: ps2.project(lighter.wick.scenePosition)
    FrameAnimation {
        running: root.visible && (root.dropY !== 1 || root.swing !== 0 || root.flame > 0) && !Settings.motionReduced
        onTriggered: root.wickPx = ps2.project(lighter.wick.scenePosition)
    }
    Timer {
        interval: 60
        running: root.visible && root.flame > 0 && Settings.motionReduced
        repeat: false
        onTriggered: root.wickPx = ps2.project(lighter.wick.scenePosition)
    }

    RetroFire {
        visible: root.flame > 0.02
        running: root.visible && root.flame > 0.02 && !Settings.motionReduced
        width: 72 * root.height / 1080
        height: 168 * root.height / 1080
        x: root.wickPx.x - width / 2
        y: root.wickPx.y - height - 2
        intensity: 0.4 + root.flame * 0.85
        spread: 0.36
        seed: 0.61
    }

    PixelParticles {
        id: sparks
        anchors.fill: parent
        kind: "sparks"
    }
}
