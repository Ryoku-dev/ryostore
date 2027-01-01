/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// twin-pane clipboard deck. fixed rowPitch keeps the gliding plates aligned.
PanelWindow {
    id: win

    property var targetScreen: null
    property var clipboard: null
    property bool open: false
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen
    visible: open || reveal > 0.01
    color: "transparent"

    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-clipboard"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    property real reveal: 0
    property string query: ""
    property string filter: "all"   // "all" | "text" | "image" | "star"
    property int selIdx: 0
    property int hovIdx: -1
    property int _pendingHovOut: -1
    property bool clearArmed: false
    property real fuseFrac: 1.0
    property bool _closing: false
    property bool _copyFlash: false
    property real previewSlideY: 0
    property int _prevSelIdx: 0

    readonly property int rowH: 48
    readonly property int rowGap: 6
    readonly property int rowPitch: rowH + rowGap

    readonly property var rawEntries: (clipboard && Array.isArray(clipboard.entries)) ? clipboard.entries : []
    readonly property var entries: {
        const q = win.query.trim().toLowerCase();
        const f = win.filter;
        const out = [];
        for (let i = 0; i < rawEntries.length; i++) {
            const e = rawEntries[i];
            if (!e) continue;
            const kind = String(e.kind || e.type || "text");
            const starred = !!e.starred;
            if (f === "star" && !starred) continue;
            if (f === "text" && kind !== "text") continue;
            if (f === "image" && kind !== "image") continue;
            if (q.length > 0) {
                const hay = (String(e.preview || e.text || "") + " " + String(e.mime || "")).toLowerCase();
                if (hay.indexOf(q) < 0) continue;
            }
            out.push(e);
        }
        return out;
    }

    readonly property var selectedEntry: (entries.length > 0 && selIdx >= 0 && selIdx < entries.length)
        ? entries[selIdx] : null
    readonly property string selKind: _entryKind(selectedEntry)
    readonly property bool selStarred: !!(selectedEntry && selectedEntry.starred)

    onEntriesChanged: {
        if (entries.length === 0) selIdx = 0;
        else if (selIdx >= entries.length) selIdx = entries.length - 1;
        hovIdx = -1;
    }

    onSelIdxChanged: {
        const dir = selIdx > _prevSelIdx ? 14 : -14;
        _prevSelIdx = selIdx;
        if (!Settings.motionReduced) {
            previewSlideY = dir;
            previewAnim.restart();
        } else {
            previewSlideY = 0;
        }
        listFlick.ensureVisible(selIdx);
    }

    function _entryKind(e) { return String((e && (e.kind || e.type)) || "text"); }
    function _entryId(e) { return e ? e.id : ""; }
    function _entryTime(e) {
        const at = e ? Number(e.at || 0) : 0;
        if (!at) return "";
        const mins = Math.floor(Math.max(0, Date.now() - at) / 60000);
        if (mins < 1) return "now";
        if (mins < 60) return mins + "m";
        const hrs = Math.floor(mins / 60);
        if (hrs < 24) return hrs + "h";
        return Math.floor(hrs / 24) + "d";
    }
    function _entrySize(bytes) {
        const b = Number(bytes || 0);
        if (b >= 1048576) return (b / 1048576).toFixed(1) + " MB";
        if (b >= 1024) return Math.round(b / 1024) + " KB";
        return b + " B";
    }
    function _entrySnippet(e) {
        if (!e) return "";
        const k = _entryKind(e);
        if (k === "image") return "image " + (e.w || 0) + "\u00D7" + (e.h || 0);
        if (k === "binary") return String(e.mime || "binary") + " \u00B7 " + _entrySize(e.size);
        return String(e.preview || e.text || "").replace(/\s+/g, " ").trim();
    }
    function _copyEntry(e) {
        if (!e || !win.clipboard || win._copyFlash) return;
        win.clipboard.copy(win._entryId(e));
        if (Settings.motionReduced) {
            win.closeRequested();
            return;
        }
        win._copyFlash = true;
        sparks.burstArc(deck.x + leftPane.width + rightPane.width * 0.5, deck.y + deck.height * 0.52, 22, -1.2, 1.75);
        copyCloseTimer.restart();
    }
    function _toggleStar(e) {
        if (!e || !win.clipboard || typeof win.clipboard.star !== "function") return;
        win.clipboard.star(win._entryId(e), !e.starred);
    }
    function _delEntry(e) {
        if (!e || !win.clipboard || typeof win.clipboard.del !== "function") return;
        win.clipboard.del(win._entryId(e));
    }
    function _step(delta) {
        if (entries.length === 0) return;
        selIdx = Math.max(0, Math.min(entries.length - 1, selIdx + delta));
    }

    function openSeq() {
        _closing = false;
        _copyFlash = false;
        clearArmed = false;
        selIdx = 0;
        hovIdx = -1;
        _prevSelIdx = 0;
        previewSlideY = 0;
        listFlick.contentY = 0;
        fuseAnim.stop();
        copyCloseTimer.stop();
        exitAnim.stop();
        if (win.clipboard && typeof win.clipboard.wake === "function") win.clipboard.wake();
        searchBox.forceActiveFocus(Qt.OtherFocusReason);
        if (Settings.motionReduced) reveal = 1;
        else enterAnim.restart();
    }
    function closeSeq() {
        if (_closing) return;
        _closing = true;
        fuseAnim.stop();
        copyCloseTimer.stop();
        enterAnim.stop();
        if (Settings.motionReduced) { reveal = 0; exitFinished(); }
        else exitAnim.restart();
    }

    onOpenChanged: open ? openSeq() : closeSeq()
    Component.onCompleted: if (open) openSeq()

    Timer { id: copyCloseTimer; interval: 140; onTriggered: win.closeRequested() }
    Timer {
        id: hovClearTimer
        interval: 60
        repeat: false
        onTriggered: {
            if (win._pendingHovOut === win.hovIdx) win.hovIdx = -1;
            win._pendingHovOut = -1;
        }
    }

    NumberAnimation {
        id: enterAnim
        target: win; property: "reveal"
        to: 1; duration: 210
        easing.type: Easing.OutBack; easing.overshoot: 1.1
    }
    SequentialAnimation {
        id: exitAnim
        NumberAnimation { target: win; property: "reveal"; to: 0; duration: 155; easing.type: Easing.InCubic }
        ScriptAction { script: win.exitFinished() }
    }
    NumberAnimation {
        id: previewAnim
        target: win; property: "previewSlideY"
        to: 0; duration: 170
        easing.type: Easing.OutBack; easing.overshoot: 1.08
    }
    SequentialAnimation {
        id: fuseAnim
        NumberAnimation { target: win; property: "fuseFrac"; from: 1.0; to: 0.0; duration: 3600; easing.type: Easing.Linear }
        ScriptAction { script: win.clearArmed = false }
    }

    ScreenDoor {
        anchors.fill: parent
        coverage: 0.68 * win.reveal
        pixel: 3
    }

    Item {
        id: rootKeys
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(ev) {
            if (ev.key === Qt.Key_Escape) {
                if (win.clearArmed) { win.clearArmed = false; fuseAnim.stop(); }
                else if (searchBox.text.length > 0) searchBox.text = "";
                else win.closeRequested();
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Down || (ev.key === Qt.Key_J && !searchBox.activeFocus)) {
                win._step(1); ev.accepted = true;
            } else if (ev.key === Qt.Key_Up || (ev.key === Qt.Key_K && !searchBox.activeFocus)) {
                win._step(-1); ev.accepted = true;
            } else if (ev.key === Qt.Key_PageDown) {
                win._step(6); ev.accepted = true;
            } else if (ev.key === Qt.Key_PageUp) {
                win._step(-6); ev.accepted = true;
            } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
                if (win.selectedEntry) win._copyEntry(win.selectedEntry);
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Delete && !searchBox.activeFocus) {
                if (win.selectedEntry) win._delEntry(win.selectedEntry);
                ev.accepted = true;
            } else if (ev.key === Qt.Key_S && !searchBox.activeFocus) {
                if (win.selectedEntry) win._toggleStar(win.selectedEntry);
                ev.accepted = true;
            } else if (ev.key === Qt.Key_Slash && !searchBox.activeFocus) {
                searchBox.forceActiveFocus(Qt.OtherFocusReason);
                ev.accepted = true;
            }
        }

        // Click outside deck to dismiss
        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.x < deck.x || m.x > deck.x + deck.width || m.y < deck.y || m.y > deck.y + deck.height)
                    win.closeRequested();
            }
        }

        Item {
            id: deck
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: Math.round(20 + (1 - win.reveal) * 110)
            }
            width: Math.min(parent.width - 56, 860)
            height: Math.min(parent.height - 120, 500)
            scale: 0.93 + 0.07 * win.reveal

            Chamfer { x: 7; y: 7; width: parent.width; height: parent.height; cut: 10; fill: Pyro.ink; strokeW: 0 }

            Item {
                anchors.fill: parent
                clip: true
                CharMesh {
                    anchors.fill: parent
                    cellSize: 46
                    seed: 19.4
                    lightAt: Qt.point(
                        leftPane.width + 24,
                        Math.max(40, Math.min(deck.height - 40, 108 + win.selIdx * win.rowPitch - listFlick.contentY))
                    )
                    lightReach: win._copyFlash ? 620 : 420
                    heat: win._copyFlash ? 1.1 : 0.42
                }
            }

            Chamfer {
                anchors.fill: parent; cut: 10; fill: "transparent"
                strokeColor: win._copyFlash ? Pyro.core : Pyro.ink
                strokeW: Pyro.stroke
            }

            Column {
                anchors { fill: parent; margins: 18 }
                spacing: 12

                Row {
                    id: topRow
                    width: parent.width
                    height: 32
                    spacing: 10

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "display"; size: 19
                        color: Pyro.bone
                        text: "CLIP"
                    }

                    // Unified gliding filter slab
                    Item {
                        id: tabStrip
                        readonly property var defs: [
                            { id: "all",   label: "ALL" },
                            { id: "text",  label: "TXT" },
                            { id: "image", label: "IMG" },
                            { id: "star",  label: "PIN" }
                        ]
                        readonly property int curIdx: {
                            for (let i = 0; i < defs.length; i++) if (defs[i].id === win.filter) return i;
                            return 0;
                        }
                        width: 4 * 46 + 3 * 4
                        height: 28
                        anchors.verticalCenter: parent.verticalCenter

                        BoneSlab {
                            x: tabStrip.curIdx * 50
                            width: 46; height: 28
                            small: true; selected: true; fill: Pyro.ember
                            Behavior on x {
                                enabled: !Settings.motionReduced
                                NumberAnimation { duration: 155; easing.type: Easing.OutBack; easing.overshoot: 1.16 }
                            }
                        }

                        Row {
                            spacing: 4
                            Repeater {
                                model: tabStrip.defs
                                delegate: Item {
                                    id: tItem
                                    required property var modelData
                                    readonly property bool cur: win.filter === modelData.id
                                    width: 46; height: 28
                                    Label {
                                        anchors.centerIn: parent
                                        voice: "mono"; size: 9
                                        color: tItem.cur ? Pyro.hot : (tHov.hovered ? Pyro.bone : Pyro.ash)
                                        text: tItem.modelData.label
                                    }
                                    HoverHandler { id: tHov; cursorShape: Qt.PointingHandCursor }
                                    TapHandler {
                                        onTapped: {
                                            win.filter = tItem.modelData.id;
                                            win.selIdx = 0;
                                            listFlick.contentY = 0;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Inline search well
                    Item {
                        width: Math.max(120, topRow.width - 420)
                        height: 28
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            anchors.fill: parent
                            color: Pyro.ink
                            border.width: 2
                            border.color: searchBox.activeFocus ? Pyro.flame : Pyro.char3
                        }
                        TextInput {
                            id: searchBox
                            anchors { fill: parent; leftMargin: 10; rightMargin: 40 }
                            verticalAlignment: TextInput.AlignVCenter
                            color: Pyro.bone; selectionColor: Pyro.ember; selectedTextColor: Pyro.hot
                            font.family: Pyro.mono; font.pixelSize: 10
                            onTextChanged: { win.query = text; win.selIdx = 0; listFlick.contentY = 0; }
                            Keys.onDownPressed: win._step(1)
                            Keys.onUpPressed: win._step(-1)
                            Keys.onReturnPressed: if (win.selectedEntry) win._copyEntry(win.selectedEntry)
                            Keys.onEnterPressed: if (win.selectedEntry) win._copyEntry(win.selectedEntry)
                        }
                        Label {
                            visible: searchBox.text.length === 0 && !searchBox.activeFocus
                            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                            voice: "mono"; size: 9; color: Pyro.smoke
                            text: "/ filter clips..."
                        }
                        Label {
                            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                            voice: "mono"; size: 9; color: Pyro.core
                            text: String(win.entries.length)
                        }
                    }

                    // Two-tap Clear button with shrinking fuse indicator
                    Item {
                        width: 72; height: 28
                        anchors.verticalCenter: parent.verticalCenter
                        BoneSlab {
                            anchors.fill: parent; small: true
                            hovered: clHov.hovered; pressed: clTap.pressed
                            fill: win.clearArmed ? Pyro.blood : (clHov.hovered ? Pyro.char3 : Pyro.char2)
                            Label {
                                anchors.centerIn: parent
                                voice: "mono"; size: 9
                                color: win.clearArmed ? Pyro.hot : Pyro.bone2
                                text: win.clearArmed ? "confirm?" : "clear"
                            }
                            Rectangle {
                                visible: win.clearArmed
                                anchors { left: parent.left; bottom: parent.bottom; margins: 2 }
                                height: 2
                                width: Math.max(0, Math.round((parent.width - 4) * win.fuseFrac))
                                color: Pyro.core
                            }
                        }
                        HoverHandler { id: clHov; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            id: clTap
                            onTapped: {
                                if (!win.clearArmed) {
                                    win.clearArmed = true;
                                    win.fuseFrac = 1.0;
                                    fuseAnim.restart();
                                } else {
                                    win.clearArmed = false;
                                    fuseAnim.stop();
                                    if (win.clipboard && typeof win.clipboard.clear === "function") win.clipboard.clear();
                                }
                            }
                        }
                    }

                    // Close chip
                    Item {
                        width: 28; height: 28
                        anchors.verticalCenter: parent.verticalCenter
                        BoneSlab {
                            anchors.fill: parent; small: true
                            hovered: clsHov.hovered
                            fill: clsHov.hovered ? Pyro.ember : Pyro.char2
                            Label { anchors.centerIn: parent; voice: "mono"; size: 12; color: clsHov.hovered ? Pyro.hot : Pyro.ash; text: "\u00D7" }
                        }
                        HoverHandler { id: clsHov; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: win.closeRequested() }
                    }
                }

                Rectangle { width: parent.width; height: 2; color: Pyro.ink }

                Row {
                    id: bodyRow
                    width: parent.width
                    height: Math.max(160, deck.height - 96)
                    spacing: 14

                    // LEFT PANE: Slip list with unified gliding plates!
                    Item {
                        id: leftPane
                        width: Math.floor((bodyRow.width - 14) * 0.44)
                        height: bodyRow.height

                        Label {
                            visible: win.entries.length === 0
                            anchors.centerIn: parent
                            voice: "mono"; size: 11; color: Pyro.smoke
                            text: win.query.length > 0 ? "no matches" : "archive empty"
                        }

                        Flickable {
                            id: listFlick
                            anchors.fill: parent
                            clip: true
                            contentWidth: width
                            contentHeight: Math.max(height, win.entries.length * win.rowPitch)
                            boundsBehavior: Flickable.StopAtBounds

                            function ensureVisible(idx) {
                                const topY = idx * win.rowPitch;
                                const botY = topY + win.rowH;
                                if (topY < contentY) contentY = Math.max(0, topY);
                                else if (botY > contentY + height) contentY = Math.min(contentHeight - height, botY - height);
                            }

                            Behavior on contentY {
                                enabled: !Settings.motionReduced
                                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                            }

                            Item {
                                id: slipCanvas
                                width: listFlick.width
                                height: listFlick.contentHeight

                                Chamfer {
                                    visible: win.hovIdx >= 0 && win.hovIdx !== win.selIdx && win.hovIdx < win.entries.length
                                    x: 0
                                    y: Math.max(0, win.hovIdx) * win.rowPitch
                                    width: slipCanvas.width; height: win.rowH
                                    cut: 5; fill: "transparent"
                                    strokeColor: Pyro.flame; strokeW: 2
                                    z: 6
                                    Behavior on y {
                                        enabled: win.open && !Settings.motionReduced
                                        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                                    }
                                }

                                // separate z-layers so the ember plate and hover ring never dip under a row back  asdlkfjŞLKqw
                                Repeater {
                                    model: win.entries.length
                                    delegate: Chamfer {
                                        required property int index
                                        y: index * win.rowPitch
                                        width: slipCanvas.width
                                        height: win.rowH
                                        cut: 5
                                        fill: (win.hovIdx === index && win.selIdx !== index) ? Pyro.char2 : Pyro.char0
                                        strokeColor: Pyro.ink
                                        strokeW: 2
                                        z: 0
                                    }
                                }

                                Chamfer {
                                    visible: win.entries.length > 0 && win.selIdx >= 0 && win.selIdx < win.entries.length
                                    y: win.selIdx * win.rowPitch
                                    width: slipCanvas.width; height: win.rowH
                                    cut: 5
                                    fill: win._copyFlash ? Pyro.flame : Pyro.ember
                                    strokeColor: Pyro.core; strokeW: 2
                                    z: 1
                                    Behavior on y {
                                        enabled: win.open && !Settings.motionReduced
                                        NumberAnimation { duration: 165; easing.type: Easing.OutBack; easing.overshoot: 1.12 }
                                    }
                                }

                                Repeater {
                                    model: win.entries
                                    delegate: Item {
                                        id: slip
                                        required property var modelData
                                        required property int index
                                        readonly property string kind: win._entryKind(modelData)
                                        readonly property bool sel: win.selIdx === index
                                        readonly property bool starred: !!(modelData && modelData.starred)

                                        y: index * win.rowPitch
                                        width: slipCanvas.width
                                        height: win.rowH
                                        z: 2

                                        Row {
                                            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                                            spacing: 8

                                            // Compact kind / pin pip
                                            Rectangle {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 30; height: 20
                                                color: slip.sel ? Pyro.ink : Pyro.char2
                                                border.width: 1
                                                border.color: slip.sel ? Pyro.hot : Pyro.char3
                                                Label {
                                                    anchors.centerIn: parent
                                                    voice: "mono"; size: 8
                                                    color: slip.sel ? Pyro.core : (slip.kind === "image" ? Pyro.flame : Pyro.ash)
                                                    text: slip.kind === "image" ? "IMG" : (slip.kind === "binary" ? "BIN" : "TXT")
                                                }
                                            }

                                            Column {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: Math.max(40, parent.width - 76)
                                                spacing: 1
                                                Label {
                                                    width: parent.width
                                                    voice: "mono"; size: 10
                                                    color: slip.sel ? Pyro.hot : Pyro.bone
                                                    elide: Text.ElideRight
                                                    text: win._entrySnippet(slip.modelData)
                                                }
                                                Label {
                                                    voice: "mono"; size: 8
                                                    color: slip.sel ? Pyro.bone : Pyro.smoke
                                                    text: win._entryTime(slip.modelData) + (slip.starred ? " \u00B7 pinned" : "")
                                                }
                                            }

                                            // Starred diamond indicator
                                            Rectangle {
                                                visible: slip.starred
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 8; height: 8
                                                rotation: 45
                                                color: slip.sel ? Pyro.hot : Pyro.core
                                                border.width: 1; border.color: Pyro.ink
                                            }
                                        }

                                        HoverHandler {
                                            cursorShape: Qt.PointingHandCursor
                                            onHoveredChanged: {
                                                if (hovered) {
                                                    hovClearTimer.stop();
                                                    win._pendingHovOut = -1;
                                                    win.hovIdx = slip.index;
                                                } else if (win.hovIdx === slip.index) {
                                                    win._pendingHovOut = slip.index;
                                                    hovClearTimer.restart();
                                                }
                                            }
                                        }
                                        TapHandler {
                                            onTapped: {
                                                if (win.selIdx === slip.index) win._copyEntry(slip.modelData);
                                                else win.selIdx = slip.index;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Solid vertical divider
                    Rectangle { width: 2; height: bodyRow.height; color: Pyro.ink }

                    // RIGHT PANE: Live Inspection Desk with directional slide settle!
                    Item {
                        id: rightPane
                        width: Math.max(160, bodyRow.width - leftPane.width - 30)
                        height: bodyRow.height
                        clip: true

                        Label {
                            visible: !win.selectedEntry
                            anchors.centerIn: parent
                            voice: "mono"; size: 11; color: Pyro.smoke
                            text: "select a clip to inspect"
                        }

                        Item {
                            id: previewCard
                            visible: !!win.selectedEntry
                            anchors.fill: parent
                            transform: Translate { y: Math.round(win.previewSlideY) }

                            // Header metadata row
                            Row {
                                id: pvHead
                                anchors { left: parent.left; right: parent.right; top: parent.top }
                                height: 24
                                spacing: 8

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 46; height: 20
                                    color: win.selKind === "image" ? Pyro.flame : (win.selKind === "binary" ? Pyro.blood : Pyro.char2)
                                    border.width: 1; border.color: Pyro.ink
                                    Label {
                                        anchors.centerIn: parent
                                        voice: "mono"; size: 9
                                        color: win.selKind === "image" ? Pyro.ink : Pyro.bone
                                        text: win.selKind === "image" ? "IMAGE" : (win.selKind === "binary" ? "BIN" : "TEXT")
                                    }
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 120
                                    voice: "mono"; size: 9; color: Pyro.ash
                                    elide: Text.ElideRight
                                    text: {
                                        const e = win.selectedEntry;
                                        if (!e) return "";
                                        if (win.selKind === "image") return (e.w || 0) + "\u00D7" + (e.h || 0) + " px";
                                        if (win.selKind === "binary") return String(e.mime || "data") + " \u00B7 " + win._entrySize(e.size);
                                        const txt = String(e.preview || e.text || "");
                                        return txt.length + " chars";
                                    }
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 58; horizontalAlignment: Text.AlignRight
                                    voice: "mono"; size: 9; color: Pyro.core
                                    text: win._entryTime(win.selectedEntry)
                                }
                            }

                            // Inspection body well
                            Item {
                                anchors {
                                    left: parent.left; right: parent.right
                                    top: pvHead.bottom; bottom: pvActions.top
                                    topMargin: 10; bottomMargin: 12
                                }

                                Chamfer { anchors.fill: parent; cut: 7; fill: Pyro.ink; strokeColor: Pyro.char3; strokeW: 2 }

                                // TEXT preview
                                Flickable {
                                    visible: win.selKind === "text"
                                    anchors { fill: parent; margins: 12 }
                                    clip: true
                                    contentWidth: width
                                    contentHeight: pvText.implicitHeight
                                    boundsBehavior: Flickable.StopAtBounds
                                    Label {
                                        id: pvText
                                        width: parent.width
                                        voice: "mono"; size: 11
                                        color: Pyro.bone
                                        wrapMode: Text.Wrap
                                        text: win.selectedEntry ? String(win.selectedEntry.preview || win.selectedEntry.text || "") : ""
                                    }
                                }

                                // IMAGE preview
                                Item {
                                    visible: win.selKind === "image"
                                    anchors { fill: parent; margins: 10 }
                                    clip: true
                                    Image {
                                        anchors.fill: parent
                                        source: (win.selKind === "image" && win.selectedEntry && win.selectedEntry.thumb)
                                            ? ("file://" + String(win.selectedEntry.thumb)) : ""
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        smooth: true
                                    }
                                }

                                // BINARY preview
                                Column {
                                    visible: win.selKind === "binary"
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        voice: "display"; size: 16; color: Pyro.flame
                                        text: win.selectedEntry ? win._entrySize(win.selectedEntry.size) : ""
                                    }
                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        voice: "mono"; size: 10; color: Pyro.ash
                                        text: win.selectedEntry ? String(win.selectedEntry.mime || "application/octet-stream") : ""
                                    }
                                }
                            }

                            // Action bar anchored cleanly under preview
                            Row {
                                id: pvActions
                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                                height: 38
                                spacing: 8

                                Item {
                                    width: Math.floor((rightPane.width - 16) * 0.54)
                                    height: 38
                                    BoneSlab {
                                        anchors.fill: parent; small: true; selected: true
                                        pressed: cpTap.pressed
                                        fill: cpHov.hovered ? Pyro.flame : Pyro.ember
                                        Label {
                                            anchors.centerIn: parent
                                            voice: "display"; size: 12
                                            color: Pyro.hot
                                            text: "COPY \u21B5"
                                        }
                                    }
                                    HoverHandler { id: cpHov; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { id: cpTap; onTapped: win._copyEntry(win.selectedEntry) }
                                }

                                Item {
                                    width: Math.floor((rightPane.width - 16) * 0.25)
                                    height: 38
                                    BoneSlab {
                                        anchors.fill: parent; small: true
                                        selected: win.selStarred
                                        hovered: pnHov.hovered && !win.selStarred
                                        pressed: pnTap.pressed
                                        fill: win.selStarred ? Pyro.core : (pnHov.hovered ? Pyro.char3 : Pyro.char2)
                                        Label {
                                            anchors.centerIn: parent
                                            voice: "mono"; size: 10
                                            color: win.selStarred ? Pyro.ink : Pyro.bone2
                                            text: win.selStarred ? "PINNED" : "PIN"
                                        }
                                    }
                                    HoverHandler { id: pnHov; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { id: pnTap; onTapped: win._toggleStar(win.selectedEntry) }
                                }

                                Item {
                                    width: Math.max(40, rightPane.width - Math.floor((rightPane.width - 16) * 0.54) - Math.floor((rightPane.width - 16) * 0.25) - 16)
                                    height: 38
                                    BoneSlab {
                                        anchors.fill: parent; small: true
                                        hovered: rmHov.hovered; pressed: rmTap.pressed
                                        fill: rmHov.hovered ? Pyro.blood : Pyro.char2
                                        Label {
                                            anchors.centerIn: parent
                                            voice: "mono"; size: 10
                                            color: rmHov.hovered ? Pyro.hot : Pyro.ash
                                            text: "DEL"
                                        }
                                    }
                                    HoverHandler { id: rmHov; cursorShape: Qt.PointingHandCursor }
                                    TapHandler { id: rmTap; onTapped: win._delEntry(win.selectedEntry) }
                                }
                            }
                        }
                    }
                }
            }
        }

        PixelParticles {
            id: sparks
            anchors.fill: parent
            kind: "sparks"
            z: 20
        }
    }
}
