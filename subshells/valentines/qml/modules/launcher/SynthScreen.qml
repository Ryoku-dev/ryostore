/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: root

    property string query: ""
    property int bankIndex: 0
    property int viewIndex: Settings.synthViewMode === "grid" ? 1 : (Settings.synthViewMode === "compact" ? 2 : 0)
    property int selectedIndex: 0
    property bool active: true
    property real tubeOpen: 1.0

    readonly property var bankNames: ["All apps", "Pinned", "Recent", "Windows", "Tools"]
    readonly property var bankChips: ["All", "Pinned", "Recent", "Windows", "Tools"]
    readonly property var viewNames: ["List", "Grid", "Compact"]

    signal closeRequested()
    signal appLaunched()
    signal charTyped(string ch)
    signal keyNavigated(string dir)
    signal modePulse(real energy)
    signal statusHint(string text)

    readonly property bool isCommandMode: query.trim().indexOf(">") === 0
    readonly property string commandText: isCommandMode ? query.trim().slice(1).trim() : ""
    readonly property string mathResult: {
        var q = query.trim();
        if (q.length === 0 || isCommandMode) return "";
        if (q.indexOf("=") === 0) return AppService.evalMath(q);
        if (/[+\-*/^%]/.test(q) && /^[0-9+\-*/().%\s^]+$/.test(q)) {
            return AppService.evalMath(q);
        }
        return "";
    }
    readonly property bool isMathMode: query.trim().indexOf("=") === 0
    readonly property bool isHeroStage: isMathMode || isCommandMode

    readonly property string headlineText: {
        if (isMathMode) return "Calculate";
        if (isCommandMode) return "Run";
        if (query.trim().length > 0) return "Search";
        return bankNames[bankIndex];
    }

    readonly property var toolItems: [
        { kind: "tool", id: "valen",      name: "Open Valen",          subtitle: "Focus or start music player",     icon: "music_note" },
        { kind: "tool", id: "settings",   name: "Valentines Settings", subtitle: "Colour, optical glass & hardware",icon: "tune" },
        { kind: "tool", id: "wallpapers", name: "Wallpaper Picker",    subtitle: "Pasted poster wallpaper wall",    icon: "wallpaper" },
        { kind: "tool", id: "overview",   name: "Workspaces",          subtitle: "3D CRT broadcast studio",         icon: "grid_view" },
        { kind: "tool", id: "control",    name: "Control Center",      subtitle: "Audio, Wi-Fi, Bluetooth & media", icon: "sliders" },
        { kind: "tool", id: "ipod",       name: "3D Valen iPod",       subtitle: "Music deck & quick actions",      icon: "album" },
        { kind: "tool", id: "cheatsheet", name: "Shortcuts",           subtitle: "Ruled sound-notebook keybinds",   icon: "keyboard" },
        { kind: "tool", id: "power",      name: "Power Menu",          subtitle: "Lock, suspend, reboot, power off",icon: "power_settings_new" }
    ]

    function _wrapApp(entry) {
        return {
            kind: "app",
            id: String(entry.id || entry.name || ""),
            name: String(entry.name || entry.id || "App"),
            subtitle: String(entry.comment || entry.genericName || ""),
            icon: String(entry.icon || ""),
            entry: entry,
            pinned: Settings.isLauncherPinned(entry.id || entry.name)
        };
    }

    readonly property var results: {
        var _p = Settings.launcherPinned;
        var _r = Settings.launcherRecent;
        var _w = WmBridge.windows;
        var q = query.trim();
        var ql = q.toLowerCase();

        if (isCommandMode) {
            return [{
                kind: "cmd",
                id: "cmd",
                name: commandText.length > 0 ? commandText : "Type a command",
                subtitle: "Run detached in shell",
                icon: "terminal"
            }];
        }

        if (isMathMode) {
            return [{
                kind: "math",
                id: "math",
                name: mathResult.length > 0 ? mathResult : "0",
                subtitle: mathResult.length > 0 ? "Press Enter to copy" : "Type an expression",
                icon: "calculate"
            }];
        }

        if (bankIndex === 3) {
            var wins = WmBridge.windows || [];
            var outW = [];
            for (var wi = 0; wi < wins.length; ++wi) {
                var w = wins[wi];
                var title = String(w.title || w.appId || "Window");
                var appId = String(w.appId || w.className || "");
                if (ql.length > 0 && title.toLowerCase().indexOf(ql) < 0 && appId.toLowerCase().indexOf(ql) < 0) continue;
                var matched = AppService.findById(appId);
                outW.push({
                    kind: "window",
                    id: String(w.id || wi),
                    name: title,
                    subtitle: (appId.length > 0 ? appId : "Window") + (w.workspace ? (" · Workspace " + w.workspace) : ""),
                    icon: matched ? String(matched.icon || "") : "",
                    winObj: w
                });
            }
            return outW;
        }

        if (bankIndex === 4) {
            var outT = [];
            for (var ti = 0; ti < toolItems.length; ++ti) {
                var t = toolItems[ti];
                if (ql.length > 0 && t.name.toLowerCase().indexOf(ql) < 0 && t.subtitle.toLowerCase().indexOf(ql) < 0) continue;
                outT.push(t);
            }
            return outT;
        }

        if (ql.length > 0) {
            var searched = AppService.searchApps(q, 36);
            var outS = [];
            if (mathResult.length > 0) {
                outS.push({
                    kind: "math",
                    id: "math",
                    name: "= " + mathResult,
                    subtitle: "Press Enter to copy",
                    icon: "calculate"
                });
            }
            for (var si = 0; si < searched.length; ++si) outS.push(_wrapApp(searched[si]));
            return outS;
        }

        if (bankIndex === 1) {
            var pins = _p || [];
            var outP = [];
            for (var pi = 0; pi < pins.length; ++pi) {
                var eP = AppService.findById(pins[pi]);
                if (eP) outP.push(_wrapApp(eP));
            }
            return outP;
        }

        if (bankIndex === 2) {
            var recs = _r || [];
            var outR = [];
            for (var ri = 0; ri < recs.length; ++ri) {
                var eR = AppService.findById(recs[ri]);
                if (eR) outR.push(_wrapApp(eR));
            }
            return outR;
        }

        var all = AppService.allApps || [];
        var pinnedSet = {};
        var pinnedTop = [];
        var rest = [];
        var pinList = _p || [];
        for (var k = 0; k < pinList.length; ++k) {
            var found = AppService.findById(pinList[k]);
            if (found) {
                var fid = String(found.id || found.name).toLowerCase();
                if (!pinnedSet[fid]) {
                    pinnedSet[fid] = true;
                    pinnedTop.push(_wrapApp(found));
                }
            }
        }
        for (var ai = 0; ai < all.length; ++ai) {
            var aid = String(all[ai].id || all[ai].name).toLowerCase();
            if (!pinnedSet[aid]) rest.push(_wrapApp(all[ai]));
        }
        return pinnedTop.concat(rest);
    }

    readonly property var quickKeySlots: {
        var out = [];
        var src = results;
        for (var i = 0; i < src.length && out.length < 10; ++i) {
            if (src[i].kind === "app") {
                out.push({
                    name: src[i].name,
                    icon: src[i].icon,
                    entry: src[i].entry,
                    appId: src[i].id,
                    resultIndex: i
                });
            }
        }
        if (out.length === 0) {
            var pins = Settings.launcherPinned || [];
            for (var p = 0; p < pins.length && out.length < 10; ++p) {
                var ep = AppService.findById(pins[p]);
                if (ep) out.push({ name: String(ep.name), icon: String(ep.icon || ""), entry: ep, appId: String(ep.id), resultIndex: -1 });
            }
            var all = AppService.allApps || [];
            for (var a = 0; a < all.length && out.length < 10; ++a) {
                var dup = false;
                for (var d = 0; d < out.length; ++d) {
                    if (out[d].appId === String(all[a].id)) { dup = true; break; }
                }
                if (!dup) out.push({ name: String(all[a].name), icon: String(all[a].icon || ""), entry: all[a], appId: String(all[a].id), resultIndex: -1 });
            }
        }
        return out;
    }

    readonly property var currentItem: (results && selectedIndex >= 0 && selectedIndex < results.length)
        ? results[selectedIndex] : null
    readonly property bool currentIsPinned: currentItem && currentItem.kind === "app"
        ? Settings.isLauncherPinned(currentItem.id) : false

    readonly property string activeKeybedMode: {
        if (isMathMode) return "math";
        if (isCommandMode) return "cmd";
        if (bankIndex === 0) return "all";
        if (bankIndex === 1) return "pinned";
        if (bankIndex === 3) return "windows";
        return "";
    }

    property int _pageEpoch: 0
    property real _pourSeed: 1.73
    property bool _typingBurst: false

    function playArrivalPour() {
        _pageEpoch++;
        _pourSeed += 1.41;
        titleRiseAnim.restart();
        titleUnderline.replay();
        if (!Motion.reducedMotion) {
            pagePour.triggerPour(_pourSeed);
        }
    }

    function triggerWave(energy) {
        if (Motion.reducedMotion) return;
        _typingBurst = true;
        burstClearTimer.restart();
        modePulse(energy || 0.7);
    }

    Timer {
        id: burstClearTimer
        interval: 380
        onTriggered: root._typingBurst = false
    }

    onHeadlineTextChanged: {
        titleRiseAnim.restart();
        titleUnderline.replay();
    }

    onResultsChanged: {
        if (selectedIndex >= results.length) selectedIndex = Math.max(0, results.length - 1);
        if (selectedIndex < 0) selectedIndex = 0;
    }

    onViewIndexChanged: {
        Settings.synthViewMode = viewIndex === 1 ? "grid" : (viewIndex === 2 ? "compact" : "list");
    }

    function reset() {
        query = "";
        searchInput.text = "";
        bankIndex = 0;
        selectedIndex = 0;
        playArrivalPour();
        focusSearch();
    }

    function focusSearch() {
        searchInput.forceActiveFocus();
    }

    function setQuery(text) {
        var s = String(text || "");
        query = s;
        if (searchInput.text !== s) searchInput.text = s;
        searchInput.cursorPosition = searchInput.text.length;
        selectedIndex = 0;
        focusSearch();
    }

    function stepBank(delta) {
        var n = bankNames.length;
        bankIndex = (bankIndex + delta + n) % n;
        selectedIndex = 0;
        if (isCommandMode || isMathMode) setQuery("");
        playArrivalPour();
        triggerWave(0.75);
        statusHint("Bank · " + bankNames[bankIndex]);
    }

    function setBank(idx) {
        var target = Math.max(0, Math.min(bankNames.length - 1, idx));
        var changed = (target !== bankIndex) || isCommandMode || isMathMode;
        bankIndex = target;
        selectedIndex = 0;
        if (isCommandMode || isMathMode) setQuery("");
        if (changed) playArrivalPour();
        triggerWave(0.75);
        statusHint("Bank · " + bankNames[bankIndex]);
    }

    function stepView(delta) {
        var n = viewNames.length;
        viewIndex = (viewIndex + delta + n) % n;
        _pageEpoch++;
        if (!Motion.reducedMotion) {
            _pourSeed += 0.93;
            pagePour.triggerPour(_pourSeed);
        }
        triggerWave(0.6);
        statusHint("View · " + viewNames[viewIndex]);
    }

    function moveSelection(delta) {
        var count = results.length;
        if (count <= 0) return;
        selectedIndex = ((selectedIndex + delta) % count + count) % count;
        if (viewIndex === 1) gridView.positionViewAtIndex(selectedIndex, GridView.Contain);
        else listView.positionViewAtIndex(selectedIndex, ListView.Contain);
        triggerWave(0.4);
    }

    function togglePinCurrent() {
        if (!currentItem || currentItem.kind !== "app") {
            statusHint("Select an app to pin");
            return;
        }
        var nowPinned = Settings.toggleLauncherPin(currentItem.id);
        triggerWave(0.85);
        statusHint((nowPinned ? "Pinned · " : "Unpinned · ") + currentItem.name);
    }

    function activateItem(item) {
        if (!item) return;
        if (item.kind === "app") {
            AppService.launch(item.entry);
            appLaunched();
            closeRequested();
        } else if (item.kind === "window") {
            if (item.winObj && item.winObj.id !== undefined) {
                WmBridge.focusWindow(item.winObj.id);
            }
            appLaunched();
            closeRequested();
        } else if (item.kind === "math") {
            if (mathResult.length > 0) {
                Quickshell.execDetached(["wl-copy", mathResult]);
                statusHint("Copied " + mathResult);
                triggerWave(1.0);
                closeRequested();
            }
        } else if (item.kind === "cmd") {
            if (commandText.length > 0) {
                Quickshell.execDetached(["sh", "-c", commandText]);
                appLaunched();
                closeRequested();
            }
        } else if (item.kind === "tool") {
            var id = item.id;
            closeRequested();
            if (id === "valen") AppService.launchId("valen");
            else if (id === "settings") Runtime.openSettings(Runtime.targetScreen);
            else if (id === "wallpapers") Runtime.toggleWallpapers(Runtime.targetScreen);
            else if (id === "overview") Runtime.toggleOverview(Runtime.targetScreen);
            else if (id === "control") Runtime.toggleControlCenter(Runtime.targetScreen);
            else if (id === "ipod") Runtime.toggleIpod(Runtime.targetScreen);
            else if (id === "cheatsheet") Runtime.toggleCheatsheet(Runtime.targetScreen);
            else if (id === "power") Runtime.togglePower(Runtime.targetScreen);
        }
    }

    function activateSelected() {
        if (currentItem) activateItem(currentItem);
    }

    function activateQuickSlot(slotIdx) {
        if (!quickKeySlots || slotIdx < 0 || slotIdx >= quickKeySlots.length) return;
        var slot = quickKeySlots[slotIdx];
        if (slot && slot.entry) {
            AppService.launch(slot.entry);
            appLaunched();
            closeRequested();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: ValenPalette.background
        clip: true

        Item {
            anchors.centerIn: parent
            width: parent.width
            height: Math.max(3, parent.height * root.tubeOpen)
            clip: true

            Rectangle {
                anchors.fill: parent
                color: ValenPalette.background
            }

            ValenPourReveal {
                id: pagePour
                anchors.fill: parent
                active: root.active
                waveAmplitude: 8.0
                dripMax: 78.0
                paintInk: ValenPalette.primary

                AmbientWash {
                    anchors.fill: parent
                    drift: root.visible && root.active
                    lit: true
                    fade: 0.72
                    strength: 0.92
                }

                WallGrain {
                    anchors.fill: parent
                    strength: Settings.grainStrength
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    anchors.topMargin: 10
                    anchors.bottomMargin: 6
                    spacing: 7

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Column {
                            spacing: 0

                            Item {
                                id: titleClip
                                width: Math.min(250, titleLbl.implicitWidth + 4)
                                height: titleLbl.implicitHeight
                                clip: true

                                property real _rise: 1.0
                                NumberAnimation {
                                    id: titleRiseAnim
                                    target: titleClip
                                    property: "_rise"
                                    from: Motion.reducedMotion ? 1.0 : 0.0
                                    to: 1.0
                                    duration: Motion.kineticMs
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Motion.curveKinetic
                                }

                                Text {
                                    id: titleLbl
                                    text: root.headlineText
                                    color: ValenPalette.text
                                    font.family: Type.displayFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 22
                                    font.letterSpacing: Type.tracking(22, -0.03)
                                    y: (1.0 - titleClip._rise) * (height * 0.95)
                                    opacity: Math.min(1.0, titleClip._rise * 1.4)
                                }
                            }

                            SynthValenMarks {
                                id: titleUnderline
                                kind: "underline"
                                width: Math.max(46, Math.min(124, titleLbl.implicitWidth * 0.92))
                                height: 11
                                strokeWidth: 2.5
                                dripPosition: 0.24
                                ink: ValenPalette.primary
                                active: true
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Row {
                            spacing: 8
                            Layout.alignment: Qt.AlignVCenter

                            PlayingBars {
                                anchors.verticalCenter: parent.verticalCenter
                                playing: root._typingBurst || MediaService.playing
                                ink: ValenPalette.primary
                                barWidth: 3
                                barMaxHeight: 13
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !root.isHeroStage
                                text: String(root.results.length)
                                color: ValenPalette.text3
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 11
                                font.features: Type.tabularFeatures
                            }
                        }
                    }

                    Rectangle {
                        id: searchCapsule
                        Layout.fillWidth: true
                        height: 33
                        radius: Dimens.radiusPill
                        color: ValenPalette.surface
                        border.width: 1
                        border.color: searchInput.activeFocus ? ValenPalette.glassEdge : ValenPalette.hairline

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 8
                            spacing: 8

                            MaterialIcon {
                                icon: root.isMathMode ? "calculate" : (root.isCommandMode ? "terminal" : "search")
                                size: 15
                                color: (root.isMathMode || root.isCommandMode) ? ValenPalette.primary : ValenPalette.text2
                            }

                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                color: ValenPalette.text
                                selectionColor: ValenPalette.container
                                selectedTextColor: ValenPalette.textOnContainer
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 13
                                font.letterSpacing: Type.tracking(13, -0.015)
                                clip: true
                                focus: true

                                onTextEdited: {
                                    var prev = root.query;
                                    root.query = text;
                                    root.selectedIndex = 0;
                                    if (text.length > prev.length) {
                                        var ch = text.charAt(text.length - 1);
                                        root.charTyped(ch);
                                        root.triggerWave(0.9);
                                    } else {
                                        root.triggerWave(0.45);
                                    }
                                }

                                Keys.onPressed: function(ev) {
                                    if (ev.key === Qt.Key_Escape) {
                                        if (root.query.length > 0) {
                                            root.setQuery("");
                                            root.triggerWave(0.4);
                                        } else {
                                            root.closeRequested();
                                        }
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) {
                                        root.activateSelected();
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Down || (ev.key === Qt.Key_N && (ev.modifiers & Qt.ControlModifier))) {
                                        root.moveSelection(root.viewIndex === 1 ? 3 : 1);
                                        root.keyNavigated("down");
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Up || (ev.key === Qt.Key_P && (ev.modifiers & Qt.ControlModifier))) {
                                        root.moveSelection(root.viewIndex === 1 ? -3 : -1);
                                        root.keyNavigated("up");
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Left && root.viewIndex === 1 && cursorPosition === 0) {
                                        root.moveSelection(-1);
                                        root.keyNavigated("left");
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Right && root.viewIndex === 1 && cursorPosition === text.length) {
                                        root.moveSelection(1);
                                        root.keyNavigated("right");
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Tab) {
                                        root.stepBank(1);
                                        root.keyNavigated("right");
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_Backtab) {
                                        root.stepBank(-1);
                                        root.keyNavigated("left");
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_G && (ev.modifiers & Qt.ControlModifier)) {
                                        root.stepView(1);
                                        ev.accepted = true;
                                    } else if (ev.key === Qt.Key_D && (ev.modifiers & Qt.ControlModifier)) {
                                        root.togglePinCurrent();
                                        ev.accepted = true;
                                    } else if ((ev.modifiers & Qt.AltModifier) && ev.key >= Qt.Key_0 && ev.key <= Qt.Key_9) {
                                        var slot = (ev.key === Qt.Key_0) ? 9 : (ev.key - Qt.Key_1);
                                        root.activateQuickSlot(slot);
                                        ev.accepted = true;
                                    }
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: searchInput.text.length === 0
                                    text: "Apps, = math, > command"
                                    color: ValenPalette.text3
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 12
                                }
                            }

                            ValenTap {
                                visible: root.query.length > 0
                                width: 22
                                height: 22
                                radius: Dimens.radiusPill
                                onClicked: root.setQuery("")
                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: "close"
                                    size: 13
                                    color: ValenPalette.text2
                                }
                            }
                        }
                    }

                    Row {
                        Layout.fillWidth: true
                        spacing: 6
                        visible: !root.isHeroStage

                        Repeater {
                            model: root.bankChips
                            ValenTap {
                                id: chipBtn
                                required property string modelData
                                required property int index
                                readonly property bool chosen: root.bankIndex === index && root.query.trim().length === 0

                                width: chipTxt.implicitWidth + 18
                                height: 22
                                radius: Dimens.radiusPill
                                baseColor: chosen ? ValenPalette.primary : ValenPalette.fill
                                onClicked: {
                                    root.setBank(chipBtn.index);
                                    root.focusSearch();
                                }

                                Text {
                                    id: chipTxt
                                    anchors.centerIn: parent
                                    text: chipBtn.modelData
                                    color: chipBtn.chosen ? ValenPalette.textOnPrimary : ValenPalette.text2
                                    font.family: chipBtn.chosen ? Type.uiFamily : Type.uiMediumFamily
                                    font.weight: chipBtn.chosen ? Font.DemiBold : Font.Medium
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Column {
                            visible: root.isHeroStage
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6

                            Row {
                                spacing: 0
                                Text {
                                    text: root.isMathMode ? "Answer for " : "Run in "
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 12
                                }
                                Text {
                                    text: root.isMathMode
                                        ? (root.query.trim().slice(1).trim() || "expression")
                                        : "shell"
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 12
                                }
                            }

                            Column {
                                spacing: 2
                                Text {
                                    id: heroAnswer
                                    width: Math.min(370, implicitWidth)
                                    text: root.isMathMode
                                        ? (root.mathResult.length > 0 ? root.mathResult : "…")
                                        : (root.commandText.length > 0 ? root.commandText : "…")
                                    color: ValenPalette.text
                                    font.family: root.isMathMode ? Type.displayFamily : Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: root.isMathMode ? 32 : 20
                                    font.features: root.isMathMode ? Type.tabularFeatures : ({})
                                    elide: Text.ElideRight
                                }

                                SynthValenMarks {
                                    kind: "underline"
                                    width: Math.max(48, Math.min(220, heroAnswer.implicitWidth))
                                    height: 12
                                    strokeWidth: 3.0
                                    dripPosition: 0.30
                                    ink: ValenPalette.primary
                                    active: root.isHeroStage && (root.mathResult.length > 0 || root.commandText.length > 0)
                                }
                            }

                            Item { width: 1; height: 4 }

                            ValenTap {
                                width: heroBtnTxt.implicitWidth + 28
                                height: 30
                                radius: Dimens.radiusPill
                                baseColor: ValenPalette.primary
                                onClicked: root.activateSelected()

                                Text {
                                    id: heroBtnTxt
                                    anchors.centerIn: parent
                                    text: root.isMathMode ? "Copy answer" : "Run command"
                                    color: ValenPalette.textOnPrimary
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 12
                                }
                            }
                        }

                        ListView {
                            id: listView
                            anchors.fill: parent
                            visible: !root.isHeroStage && root.viewIndex !== 1
                            model: root.results
                            spacing: root.viewIndex === 2 ? 1 : 2
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true

                            delegate: Item {
                                id: rowItem
                                required property var modelData
                                required property int index
                                readonly property bool isSelected: index === root.selectedIndex
                                readonly property bool isCompact: root.viewIndex === 2

                                width: listView.width
                                height: isCompact ? 30 : 42

                                property real _rise: (Motion.reducedMotion || index >= 8) ? 1.0 : 0.0
                                property int _lastEpoch: -1

                                function triggerRise() {
                                    if (Motion.reducedMotion || index >= 8) { _rise = 1.0; return; }
                                    rowRiseSeq.restart();
                                }

                                Component.onCompleted: {
                                    _lastEpoch = root._pageEpoch;
                                    triggerRise();
                                }

                                Connections {
                                    target: root
                                    function on_PageEpochChanged() {
                                        if (rowItem._lastEpoch !== root._pageEpoch) {
                                            rowItem._lastEpoch = root._pageEpoch;
                                            rowItem.triggerRise();
                                        }
                                    }
                                }

                                SequentialAnimation {
                                    id: rowRiseSeq
                                    PropertyAction { target: rowItem; property: "_rise"; value: 0.0 }
                                    PauseAnimation { duration: Math.min(260, rowItem.index * 36) }
                                    NumberAnimation {
                                        target: rowItem
                                        property: "_rise"
                                        from: 0.0
                                        to: 1.0
                                        duration: Motion.enterMs
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Motion.curveEnter
                                    }
                                }

                                ValenSpring {
                                    id: rowSquish
                                    stiffness: Motion.springSquish.stiffness
                                    dampingRatio: Motion.springSquish.dampingRatio
                                    target: rowMouse.pressed ? 0.95 : 1.0
                                    Component.onCompleted: snapTo(1.0)
                                }

                                Item {
                                    anchors.fill: parent
                                    y: (1.0 - rowItem._rise) * 14
                                    opacity: rowItem._rise
                                    scale: rowSquish.value

                                    SynthValenMarks {
                                        anchors.fill: parent
                                        anchors.topMargin: 1
                                        anchors.bottomMargin: 1
                                        kind: "swipe"
                                        ink: ValenPalette.container
                                        fillAlpha: 0.78
                                        active: rowItem.isSelected
                                    }

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 14
                                        color: rowMouse.pressed
                                            ? "#1AFFFFFF"
                                            : (rowMouse.containsMouse && !rowItem.isSelected ? "#0FFFFFFF" : "transparent")
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 6
                                        anchors.rightMargin: 8
                                        spacing: 10

                                        Rectangle {
                                            width: rowItem.isCompact ? 22 : 30
                                            height: width
                                            radius: rowItem.isCompact ? 6 : 9
                                            color: "#12FFFFFF"

                                            IconImage {
                                                visible: (rowItem.modelData.kind === "app" || rowItem.modelData.kind === "window")
                                                    && String(rowItem.modelData.icon || "").length > 0
                                                anchors.centerIn: parent
                                                width: parent.width - 4
                                                height: width
                                                source: (rowItem.modelData.icon) ? Quickshell.iconPath(rowItem.modelData.icon, true) : ""
                                            }

                                            MaterialIcon {
                                                visible: !((rowItem.modelData.kind === "app" || rowItem.modelData.kind === "window")
                                                    && String(rowItem.modelData.icon || "").length > 0)
                                                anchors.centerIn: parent
                                                icon: (rowItem.modelData.kind === "tool" || rowItem.modelData.kind === "math" || rowItem.modelData.kind === "cmd")
                                                    ? String(rowItem.modelData.icon || "apps")
                                                    : "apps"
                                                size: rowItem.isCompact ? 13 : 16
                                                color: rowItem.isSelected ? ValenPalette.primary : ValenPalette.text2
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 0

                                            Text {
                                                Layout.fillWidth: true
                                                text: rowItem.modelData.name
                                                color: rowItem.isSelected ? ValenPalette.textOnContainer : ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: rowItem.isCompact ? 12 : 13
                                                font.letterSpacing: Type.tracking(13, -0.02)
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                visible: !rowItem.isCompact && String(rowItem.modelData.subtitle || "").length > 0
                                                Layout.fillWidth: true
                                                text: String(rowItem.modelData.subtitle || "")
                                                color: rowItem.isSelected ? "#B0FFFFFF" : ValenPalette.text2
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 10
                                                elide: Text.ElideRight
                                            }
                                        }

                                        MaterialIcon {
                                            visible: rowItem.modelData.kind === "app" && rowItem.modelData.pinned
                                            icon: "push_pin"
                                            size: 13
                                            color: ValenPalette.primary
                                            opacity: rowItem.isSelected ? 1.0 : 0.72
                                        }
                                    }
                                }

                                MouseArea {
                                    id: rowMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: root.selectedIndex = rowItem.index
                                    onClicked: root.activateItem(rowItem.modelData)
                                }
                            }
                        }

                        GridView {
                            id: gridView
                            anchors.fill: parent
                            visible: !root.isHeroStage && root.viewIndex === 1
                            model: root.results
                            cellWidth: Math.floor(width / 3)
                            cellHeight: 74
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true

                            delegate: Item {
                                id: gridTile
                                required property var modelData
                                required property int index
                                readonly property bool isSelected: index === root.selectedIndex
                                readonly property real restTilt: ((index * 7 + 3) % 5 - 2) * 0.75

                                width: gridView.cellWidth
                                height: gridView.cellHeight

                                property real _slap: (Motion.reducedMotion || index >= 9) ? 1.0 : 0.0
                                property int _lastEpoch: -1

                                function triggerSlap() {
                                    if (Motion.reducedMotion || index >= 9) { _slap = 1.0; return; }
                                    slapSeq.restart();
                                }

                                Component.onCompleted: {
                                    _lastEpoch = root._pageEpoch;
                                    triggerSlap();
                                }

                                Connections {
                                    target: root
                                    function on_PageEpochChanged() {
                                        if (gridTile._lastEpoch !== root._pageEpoch) {
                                            gridTile._lastEpoch = root._pageEpoch;
                                            gridTile.triggerSlap();
                                        }
                                    }
                                }

                                SequentialAnimation {
                                    id: slapSeq
                                    PropertyAction { target: gridTile; property: "_slap"; value: 0.0 }
                                    PauseAnimation { duration: Math.min(240, gridTile.index * 28) }
                                    NumberAnimation {
                                        target: gridTile
                                        property: "_slap"
                                        from: 0.0
                                        to: 1.0
                                        duration: Motion.kineticMs
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Motion.curveKinetic
                                    }
                                }

                                ValenSpring {
                                    id: tileScaleSpring
                                    stiffness: Motion.springLean.stiffness
                                    dampingRatio: Motion.springLean.dampingRatio
                                    target: tileMouse.pressed ? 0.94 : (gridTile.isSelected || tileMouse.containsMouse ? 1.04 : 1.0)
                                    Component.onCompleted: snapTo(1.0)
                                }

                                ValenSpring {
                                    id: tileRotSpring
                                    stiffness: Motion.springLean.stiffness
                                    dampingRatio: Motion.springLean.dampingRatio
                                    target: (gridTile.isSelected || tileMouse.containsMouse) ? 0.0 : gridTile.restTilt
                                    Component.onCompleted: snapTo(gridTile.restTilt)
                                }

                                Item {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    opacity: Math.min(1.0, gridTile._slap * 1.6)
                                    scale: tileScaleSpring.value * (1.18 - 0.18 * gridTile._slap)
                                    rotation: tileRotSpring.value + (1.0 - gridTile._slap) * (gridTile.index % 2 === 0 ? -4.0 : 4.0)

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 14
                                        color: gridTile.isSelected ? ValenPalette.container : ValenPalette.surface

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 6
                                            spacing: 4

                                            Item {
                                                Layout.alignment: Qt.AlignHCenter
                                                width: 28; height: 28
                                                IconImage {
                                                    visible: String(gridTile.modelData.icon || "").length > 0
                                                        && (gridTile.modelData.kind === "app" || gridTile.modelData.kind === "window")
                                                    anchors.fill: parent
                                                    source: gridTile.modelData.icon ? Quickshell.iconPath(gridTile.modelData.icon, true) : ""
                                                }
                                                MaterialIcon {
                                                    visible: !(String(gridTile.modelData.icon || "").length > 0
                                                        && (gridTile.modelData.kind === "app" || gridTile.modelData.kind === "window"))
                                                    anchors.centerIn: parent
                                                    icon: String(gridTile.modelData.icon || "apps")
                                                    size: 19
                                                    color: gridTile.isSelected ? ValenPalette.primary : ValenPalette.text2
                                                }
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                text: gridTile.modelData.name
                                                color: gridTile.isSelected ? ValenPalette.textOnContainer : ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 10
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }

                                    Rectangle {
                                        visible: gridTile.modelData.kind === "app" && gridTile.modelData.pinned
                                        anchors.top: parent.top
                                        anchors.right: parent.right
                                        anchors.topMargin: -2
                                        anchors.rightMargin: 2
                                        width: 22
                                        height: 7
                                        radius: 1
                                        rotation: 28
                                        color: ValenPalette.tape
                                    }

                                    SynthValenMarks {
                                        anchors.fill: parent
                                        anchors.margins: -3
                                        kind: "loop"
                                        ink: ValenPalette.primary
                                        strokeWidth: 2.2
                                        active: gridTile.isSelected
                                    }
                                }

                                MouseArea {
                                    id: tileMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: root.selectedIndex = gridTile.index
                                    onClicked: root.activateItem(gridTile.modelData)
                                }
                            }
                        }

                        Column {
                            anchors.centerIn: parent
                            visible: !root.isHeroStage && root.results.length === 0
                            spacing: 3
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.bankIndex === 1 ? "Nothing pinned yet"
                                    : (root.bankIndex === 2 ? "No recent apps yet"
                                    : (root.bankIndex === 3 ? "No open windows" : "Nothing matched"))
                                color: ValenPalette.text
                                font.family: Type.displayFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 15
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.bankIndex === 1 ? "Highlight an app and press Pin." : "Try another name or bank."
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 11
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 16
                            visible: !root.isHeroStage
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "transparent" }
                                GradientStop { position: 1.0; color: ValenPalette.background }
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                color: "#FFFFFF"
                opacity: Math.max(0, 1.0 - root.tubeOpen * 1.45)
                visible: opacity > 0.01
            }

            Repeater {
                model: 42
                Rectangle {
                    required property int index
                    x: 0; y: index * 6
                    width: parent.width; height: 1
                    color: "#12000000"
                }
            }
        }
    }
}
