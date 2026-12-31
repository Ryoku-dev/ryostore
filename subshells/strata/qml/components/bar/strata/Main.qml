import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// Clean Strata 3.2 coordinator: holds shared state, Settings Studio, Stage Clock,
// and mounts a fresh static-anchor PanelWindow per edge so Wayland never sees stale geometry.
Item {
    id: root
    required property var modelData
    width: 0
    height: 0

    StrataConfig { id: strataCfg }
    StrataStyle { id: strataStyle; config: strataCfg }
    StrataActivity { id: strataActivity }

    readonly property alias activity: strataActivity
    readonly property alias dateObj: clock.date
    readonly property string output: String(modelData.name)
    readonly property bool isPrimaryOutput: String(Quickshell.screens[0]?.name || output) === output
    readonly property var spaces: (Wm.workspaces || []).filter(w => w && w.special !== true && String(w.output || "") === output)
    readonly property var sink: Ryoku.Audio.sink?.audio ?? null
    readonly property var source: Ryoku.Audio?.source?.audio ?? null
    readonly property string sinkLabel: String(Ryoku.Audio.sink?.description || Ryoku.Audio.sink?.nickname || "System Output")
    readonly property string sourceLabel: String(Ryoku.Audio?.source?.description || Ryoku.Audio?.source?.nickname || "Microphone")
    readonly property bool monitorFocused: String(Wm.focusedWorkspace?.output || output) === output

    property bool trayOpen: false
    property bool settingsOpen: false
    property string activeTab: "overview"
    property var inspectedWindow: null
    property bool trayInteracting: false
    property bool pointerVisitedTray: false

    // Zero-Timer 25m Focus Sprint state (driven strictly by SystemClock)
    property real focusEndMs: 0
    property int focusTotalSec: 1500
    property int clockTick: 0
    readonly property bool focusActive: focusEndMs > 0
    readonly property int focusRemainingSec: {
        const _t = root.clockTick;
        if (root.focusEndMs <= 0) return 0;
        return Math.max(0, Math.ceil((root.focusEndMs - Date.now()) / 1000));
    }
    readonly property real focusProgress: focusActive ? Math.max(0, Math.min(1, 1.0 - (focusRemainingSec / Math.max(1, focusTotalSec)))) : 0
    readonly property string focusLabel: {
        const s = root.focusRemainingSec;
        const m = Math.floor(s / 60);
        const r = s % 60;
        return (m < 10 ? "0" + m : "" + m) + ":" + (r < 10 ? "0" + r : "" + r);
    }

    readonly property real railMediaProgress: {
        const _t = root.clockTick;
        const pl = Ryoku.Media?.player;
        if (!pl) return 0;
        const len = Number(pl.length ?? 0);
        const pos = Number(pl.position ?? 0);
        return (len > 0.5 && isFinite(len)) ? Math.max(0, Math.min(1, pos / len)) : 0;
    }

    readonly property string currentEdge: strataCfg.barEdge
    onCurrentEdgeChanged: {
        Ryoku.Shells.activeBarEdge = root.currentEdge;
        root.closeTray();
    }

    readonly property var focusedWin: Wm.focusedWindow
    readonly property string focusedWsId: String(Wm.focusedWorkspace?.id ?? "")
    onFocusedWinChanged: {
        strataActivity.recordFocus(focusedWin, Wm.focusedWorkspace?.id);
        if (root.trayOpen) root.closeTray();
    }
    onFocusedWsIdChanged: if (root.trayOpen) root.closeTray()

    // Single SystemClock: minute precision at idle; second precision ONLY when needed
    SystemClock {
        id: clock
        precision: (strataCfg.showSeconds || root.focusActive || (strataCfg.showMediaPeek && Ryoku.Media.playing))
            ? SystemClock.Seconds
            : SystemClock.Minutes
        onDateChanged: {
            root.clockTick += 1;
            strataActivity.tick();
            if (root.focusEndMs > 0 && Date.now() >= root.focusEndMs) {
                root.focusEndMs = 0;
            }
        }
    }

    // Multi-monitor safe typed IPC Handler (`qs ipc call strata <method> [arg]`)
    Loader {
        active: root.isPrimaryOutput
        sourceComponent: Component {
            IpcHandler {
                target: "strata"
                function toggleTray(tab: string): void {
                    const t = (tab === "media" || tab === "power" || tab === "window") ? tab : "overview";
                    root.openTab(t);
                }
                function toggleSettings(): void {
                    root.toggleSettingsApp();
                }
                function setEdge(edgeName: string): void {
                    if (["left", "right", "top", "bottom"].indexOf(edgeName) >= 0) {
                        strataCfg.barEdge = edgeName;
                        strataCfg.save();
                    }
                }
                function setStyle(name: string): void {
                    if (["auto", "glass", "lithic", "material", "adwaita", "fluent"].indexOf(name) >= 0) {
                        strataCfg.surfaceStyle = name;
                        strataCfg.save();
                    }
                }
                function setPalette(name: string): void {
                    if (["live", "glacier", "obsidian", "botanical", "amber", "sakura", "alabaster"].indexOf(name) >= 0) {
                        strataCfg.colorPalette = name;
                        strataCfg.save();
                    }
                }
                function setLogo(preset: string): void {
                    if (["strata", "ryoku", "arch", "cachyos", "nixos", "void", "custom_image", "custom_symbol"].indexOf(preset) >= 0) {
                        strataCfg.logoPreset = preset;
                        strataCfg.save();
                    }
                }
                function toggleAutoHide(): void {
                    strataCfg.autoHide = !strataCfg.autoHide;
                    strataCfg.save();
                }
                function toggleFocusSprint(): void {
                    root.toggleFocusSprint();
                }
            }
        }
    }

    function openTab(tabName) {
        if (trayOpen && activeTab === tabName) {
            closeTray();
            return;
        }
        activeTab = tabName;
        pointerVisitedTray = false;
        trayInteracting = false;
        trayOpen = true;
    }

    function closeTray() {
        trayOpen = false;
        trayInteracting = false;
    }

    function toggleSettingsApp() {
        closeTray();
        settingsOpen = !settingsOpen;
    }

    function toggleFocusSprint() {
        if (focusEndMs > 0) {
            focusEndMs = 0;
        } else {
            focusTotalSec = 1500;
            focusEndMs = Date.now() + focusTotalSec * 1000;
            clockTick += 1;
        }
    }

    function runLogoAction(action) {
        if (action === "settings") {
            toggleSettingsApp();
        } else if (action === "overview") {
            settingsOpen = false;
            openTab("overview");
        } else {
            closeTray();
            settingsOpen = false;
            Ryoku.ShellState.requestSurface("launcher", root.output);
        }
    }

    function formatWsBadge(space, index) {
        const raw = space ? String(space.name || space.idx || (index + 1)) : String(index + 1);
        const num = parseInt(raw, 10);
        const ws = strataCfg.workspaceStyle;
        if (ws === "kanji" && !isNaN(num) && num >= 1 && num <= 10) {
            return ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"][num - 1];
        }
        if (ws === "roman" && !isNaN(num) && num >= 1 && num <= 10) {
            return ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"][num - 1];
        }
        if (ws === "padded" && raw.length === 1 && /^[0-9]$/.test(raw)) return "0" + raw;
        return raw.slice(0, 2);
    }

    function cycleWorkspace(deltaY) {
        if (root.spaces.length < 2) return;
        const curId = String(Wm.focusedWorkspace?.id ?? "");
        let curIdx = 0;
        for (let i = 0; i < root.spaces.length; i++) {
            if (String(root.spaces[i]?.id ?? "") === curId) { curIdx = i; break; }
        }
        const dir = deltaY < 0 ? 1 : -1;
        const nextIdx = (curIdx + dir + root.spaces.length) % root.spaces.length;
        if (root.spaces[nextIdx]) Wm.focusWorkspace(root.spaces[nextIdx].id);
    }

    function adjustVolume(deltaY) {
        if (!root.sink) return;
        const step = deltaY > 0 ? 0.05 : -0.05;
        if (root.sink.muted && step > 0) root.sink.muted = false;
        root.sink.volume = Math.max(0, Math.min(1, (root.sink.volume ?? 0) + step));
    }

    // =========================================================================
    // 1. DEDICATED PER-EDGE BAR LOADER (Destroys & Recreates PanelWindow Cleanly!)
    // =========================================================================
    Loader {
        id: barLoader
        active: true
        sourceComponent: {
            if (strataCfg.barEdge === "right") return rightBarComp;
            if (strataCfg.barEdge === "top") return topBarComp;
            if (strataCfg.barEdge === "bottom") return bottomBarComp;
            return leftBarComp;
        }
    }

    Component {
        id: leftBarComp
        StrataVerticalBar {
            screenModel: root.modelData
            controller: root
            style: strataStyle
            config: strataCfg
            barEdge: "left"
        }
    }

    Component {
        id: rightBarComp
        StrataVerticalBar {
            screenModel: root.modelData
            controller: root
            style: strataStyle
            config: strataCfg
            barEdge: "right"
        }
    }

    Component {
        id: topBarComp
        StrataHorizontalBar {
            screenModel: root.modelData
            controller: root
            style: strataStyle
            config: strataCfg
            barEdge: "top"
        }
    }

    Component {
        id: bottomBarComp
        StrataHorizontalBar {
            screenModel: root.modelData
            controller: root
            style: strataStyle
            config: strataCfg
            barEdge: "bottom"
        }
    }

    // =========================================================================
    // 2. DEDICATED CENTERED STRATA SETTINGS STUDIO (Stays open across edge swaps!)
    // =========================================================================
    PanelWindow {
        id: settingsWin
        screen: root.modelData
        visible: root.settingsOpen || settingsAnimWrap.opacity > 0.01
        color: "transparent"
        implicitWidth: Math.min(920, Math.max(740, Math.round((root.modelData?.width ?? 1920) * 0.86)))
        implicitHeight: Math.min(620, Math.max(500, Math.round((root.modelData?.height ?? 1080) * 0.84)))
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strata-settings"
        WlrLayershell.keyboardFocus: root.settingsOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Item {
            id: settingsAnimWrap
            width: parent.width
            height: parent.height
            y: root.settingsOpen ? 0 : 14
            scale: root.settingsOpen ? 1.0 : 0.95
            opacity: root.settingsOpen ? 1.0 : 0.0
            Behavior on y { enabled: !strataStyle.reduceMotion; NumberAnimation { duration: root.settingsOpen ? 240 : 160; easing.type: root.settingsOpen ? Easing.OutExpo : Easing.InCubic } }
            Behavior on scale { enabled: !strataStyle.reduceMotion; NumberAnimation { duration: root.settingsOpen ? 240 : 160; easing.type: root.settingsOpen ? Easing.OutExpo : Easing.InCubic } }
            Behavior on opacity { enabled: !strataStyle.reduceMotion; NumberAnimation { duration: root.settingsOpen ? 190 : 140; easing.type: Easing.OutCubic } }

            focus: root.settingsOpen
            Keys.onEscapePressed: root.settingsOpen = false

            Loader {
                anchors.fill: parent
                active: settingsWin.visible
                asynchronous: true
                sourceComponent: Component {
                    StrataSettingsApp {
                        style: strataStyle
                        config: strataCfg
                        onCloseRequested: root.settingsOpen = false
                    }
                }
            }
        }
    }

    // =========================================================================
    // 3. OPTIONAL DESKTOP STAGE CLOCK WIDGET (0 MB RAM when OFF!)
    // =========================================================================
    Loader {
        active: strataCfg.showStageClock && root.isPrimaryOutput
        asynchronous: true
        sourceComponent: Component {
            StrataStageClock {
                screenModel: root.modelData
                style: strataStyle
                config: strataCfg
                dateObj: clock.date
                focusActive: root.focusActive
                focusLabel: root.focusLabel
            }
        }
    }

    Component.onCompleted: {
        Ryoku.Shells.activeBarEdge = root.currentEdge;
        strataActivity.recordFocus(Wm.focusedWindow, Wm.focusedWorkspace?.id);
    }
}
