import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import shell.modules.stage.Singletons as StageCfg
import "../"
import "../../"
import "../../reusables"
import "../../widgets"

GuideTab {
    id: displayWidgetsRoot

    ConfigSection {
        id: widgetsCfg
        section: "widgets"
        defaults: ({
            "hideBarInRedactor": true,
            "showDistances": true
        })
    }

    readonly property var widgetsSettings: widgetsCfg.values
    readonly property bool currentHideBarInRedactor: Boolean(widgetsSettings.hideBarInRedactor !== undefined ? widgetsSettings.hideBarInRedactor : true)
    // Ryoku: the redactor is Ryoku's Stage Editor, which measures a move against
    // its grid and alignment guides; this row is that grid (shown and snapped to).
    readonly property bool currentShowDistances: StageCfg.Config.editGridSnap

    function updateWidgetsSetting(key, value) {
        if (key === "showDistances") {
            if (StageCfg.Config.editGridSnap !== value)
                StageCfg.Config.toggleEditGridSnap();
            return;
        }
        widgetsCfg.set(key, value);
    }

    // Ryoku: outputs come from Quickshell's screens (the wm seam keeps them
    // current); no compositor query.
    readonly property var monitorsList: {
        let list = [];
        let screens = Quickshell.screens || [];
        for (let i = 0; i < screens.length; i++) {
            list.push({ name: screens[i].name });
        }
        return list;
    }
    // Ryoku: each output's Python faces, read from Ryoku's widgets.json through
    // WidgetSync, so the cards follow the desktop and the Stage Editor live.
    readonly property var monitorWidgetsMap: {
        let m = {};
        for (let i = 0; i < monitorsList.length; i++) {
            m[monitorsList[i].name] = WidgetSync.widgetsFor(monitorsList[i].name);
        }
        return m;
    }

    property var systemPresets: []
    property var userPresets: []
    property var availablePresets: []

    // Ryoku: the output the widget picker adds to (Settings › Display › Widgets).
    property string pickerMonitor: monitorsList.length > 0 ? monitorsList[0].name : ""

    function reloadPresets() {
        presetsLoader.running = false;
        presetsLoader.running = true;
    }

    function getScreen(monName) {
        let scr = Compositor.screenByName(monName);
        if (scr) return scr;
        return (Quickshell.screens && Quickshell.screens.length > 0) ? Quickshell.screens[0] : null;
    }

    function getScreenDimensions(monName) {
        let sw = 1920;
        let sh = 1080;
        let scr = getScreen(monName);
        if (scr) {
            if (scr.width > 0) sw = scr.width;
            if (scr.height > 0) sh = scr.height;
        }
        return { w: sw, h: sh };
    }

    // Ryoku: Ryogami owns the wallpaper; Session carries its path and the live
    // still it extracts while a clip plays.
    function getWallpaperSource(monName) {
        let p = Ryoku.Session.wallIsVideo ? Ryoku.Session.livePoster : Ryoku.Session.wallpaper;
        if (p) {
            return p.indexOf("://") !== -1 ? p : ("file://" + p);
        }
        return "";
    }

    function resolveDimension(val, screenDim, defVal) {
        if (typeof WidgetRegistry !== "undefined" && typeof WidgetRegistry.resolveDimension === "function") {
            return WidgetRegistry.resolveDimension(val, screenDim, defVal);
        }
        if (typeof val === "string" && val.indexOf("%") !== -1) {
            return (parseFloat(val) / 100) * screenDim;
        }
        let n = parseFloat(val);
        return !isNaN(n) ? n : defVal;
    }

    function resolvePosition(cfg, sw, sh, w, h) {
        if (typeof WidgetRegistry !== "undefined" && typeof WidgetRegistry.resolvePosition === "function") {
            return WidgetRegistry.resolvePosition(cfg, sw, sh, w, h);
        }
        let isStretchW = !!(cfg.stretchWidth || cfg.wStretchWidth);
        let isStretchH = !!(cfg.stretchHeight || cfg.wStretchHeight);
        let anchor = (cfg.anchor || "").toLowerCase().trim();
        let rawX = cfg.x !== undefined ? cfg.x : (cfg.wX !== undefined ? cfg.wX : 0);
        let rawY = cfg.y !== undefined ? cfg.y : (cfg.wY !== undefined ? cfg.wY : 0);
        let x = resolveDimension(rawX, sw, 0);
        let y = resolveDimension(rawY, sh, 0);

        if (isStretchW) x = 0;
        if (isStretchH) y = 0;

        if (!anchor) {
            return { x: x, y: y };
        }

        let resX = isStretchW ? 0 : x;
        let resY = isStretchH ? 0 : y;
        if (!isStretchW) {
            if (anchor.indexOf("right") !== -1) {
                resX = sw - w - x;
            } else if (anchor.indexOf("center") !== -1 && anchor.indexOf("left") === -1) {
                resX = (sw - w) / 2 + x;
            }
        }
        if (!isStretchH) {
            if (anchor.indexOf("bottom") !== -1) {
                resY = sh - h - y;
            } else if (anchor.indexOf("vcenter") !== -1 || (anchor.indexOf("center") !== -1 && anchor.indexOf("top") === -1 && anchor.indexOf("bottom") === -1)) {
                resY = (sh - h) / 2 + y;
            }
        }
        return { x: resX, y: resY };
    }

    function getFaceUrl(type, variant) {
        if (!type) return "";
        let vKey = variant || "";
        if (typeof WidgetRegistry !== "undefined") {
            if (typeof WidgetRegistry.faceFile === "function") {
                let f = WidgetRegistry.faceFile(type, vKey);
                if (f && f !== "") return f;
            }
            if (WidgetRegistry.types && WidgetRegistry.types[type]) {
                let t = WidgetRegistry.types[type];
                let v = (vKey && t.variants && t.variants[vKey]) ? t.variants[vKey] : (t.variants ? t.variants[t.defaultVariant] : null);
                if (v && v.file) {
                    return Qt.resolvedUrl("../../widgets/" + v.file);
                }
            }
        }
        let cap = type.charAt(0).toUpperCase() + type.slice(1);
        return Qt.resolvedUrl("../../widgets/faces/" + cap + "Face.qml");
    }

    // Read once each time the tab opens (no polling).
    Process {
        id: presetsLoader
        running: false
        command: {
            // Ryoku: the presets ship in the item's payload; saved ones live in its state dir.
            let assetsDir = Caching.assetsPath ? (Caching.assetsPath + "/widgets") : "";
            let userDir = Caching.getStateDir("widgets/presets");
            let pyScript =
                "import os, json, glob, sys\n" +
                "assets_d = sys.argv[1]\n" +
                "user_d = sys.argv[2]\n" +
                "dirs = [d for d in [user_d, assets_d] if d and os.path.isdir(d)]\n" +
                "res = []\n" +
                "seen = set()\n" +
                "for d in dirs:\n" +
                "    is_user = (d == user_d)\n" +
                "    for f in sorted(glob.glob(os.path.join(d, '*.json'))):\n" +
                "        base = os.path.splitext(os.path.basename(f))[0]\n" +
                "        if base in seen:\n" +
                "            continue\n" +
                "        try:\n" +
                "            with open(f, 'r', encoding='utf-8') as fp:\n" +
                "                obj = json.load(fp)\n" +
                "            if isinstance(obj, dict):\n" +
                "                obj['id'] = base\n" +
                "                if is_user or obj.get('category') == 'user' or obj.get('isCustom'):\n" +
                "                    obj['isCustom'] = True\n" +
                "                    obj['category'] = 'user'\n" +
                "                else:\n" +
                "                    obj['isCustom'] = False\n" +
                "                    obj['category'] = 'system'\n" +
                "                if not obj.get('name'):\n" +
                "                    obj['name'] = 'widgets.presets.' + base + '.name'\n" +
                "                res.append(obj)\n" +
                "                seen.add(base)\n" +
                "        except Exception:\n" +
                "            pass\n" +
                "print(json.dumps(res))\n";
            return ["python3", "-c", pyScript, assetsDir, userDir];
        }
        stdout: StdioCollector {
            onStreamFinished: {
                let out = this.text.trim();
                if (!out) return;
                try {
                    let arr = JSON.parse(out);
                    if (Array.isArray(arr) && arr.length > 0) {
                        displayWidgetsRoot.availablePresets = arr;
                        let sys = [];
                        let usr = [];
                        for (let i = 0; i < arr.length; i++) {
                            let item = arr[i];
                            if (item.isCustom === true || item.category === "user") {
                                usr.push(item);
                            } else {
                                sys.push(item);
                            }
                        }
                        displayWidgetsRoot.userPresets = usr;
                        displayWidgetsRoot.systemPresets = sys;
                    }
                } catch(e) {
                }
            }
        }
    }

    function widgetProps(item) {
        let props = JSON.parse(JSON.stringify(item || {}));
        return Object.assign(WidgetRegistry.extractProps(props), props.wProps || {});
    }

    function applyWidgetPreset(monName, presetData) {
        if (!monName || !presetData) {
            return;
        }
        let widgetsList = presetData.widgets;
        if (!widgetsList) {
            return;
        }

        let len = widgetsList.length !== undefined ? widgetsList.length : 0;
        let screenDims = displayWidgetsRoot.getScreenDimensions(monName);
        let sw = screenDims.w > 0 ? screenDims.w : 1920;
        let sh = screenDims.h > 0 ? screenDims.h : 1080;
        let formattedList = [];

        for (let i = 0; i < len; i++) {
            let w = widgetsList[i];
            let type = w.type || w.wType || "time";
            let defSize = (typeof WidgetRegistry !== "undefined" && typeof WidgetRegistry.defaultSize === "function")
                ? WidgetRegistry.defaultSize(type)
                : { w: 250, h: 120 };
            let defVariant = (typeof WidgetRegistry !== "undefined" && typeof WidgetRegistry.defaultVariant === "function")
                ? WidgetRegistry.defaultVariant(type)
                : "default";

            let isStretchW = !!(w.stretchWidth || w.wStretchWidth);
            let isStretchH = !!(w.stretchHeight || w.wStretchHeight);

            let rawW = w.w !== undefined ? w.w : (w.width !== undefined ? w.width : (w.wWidth !== undefined ? w.wWidth : defSize.w));
            let rawH = w.h !== undefined ? w.h : (w.height !== undefined ? w.height : (w.wHeight !== undefined ? w.wHeight : defSize.h));
            let resW = isStretchW ? sw : displayWidgetsRoot.resolveDimension(rawW, sw, defSize.w);
            let resH = isStretchH ? sh : displayWidgetsRoot.resolveDimension(rawH, sh, defSize.h);

            let rawX = w.x !== undefined ? w.x : (w.wX !== undefined ? w.wX : 100);
            let rawY = w.y !== undefined ? w.y : (w.wY !== undefined ? w.wY : 100);

            let hasAnchor = !!(w.anchor || w.anchors || w.anchorH || w.anchorV || w.anchorX || w.anchorY || w.horizontalAnchor || w.verticalAnchor || w.hAnchor || w.vAnchor);
            let resPos = hasAnchor
                ? displayWidgetsRoot.resolvePosition(w, sw, sh, resW, resH)
                : { x: displayWidgetsRoot.resolveDimension(rawX, sw, 100), y: displayWidgetsRoot.resolveDimension(rawY, sh, 100) };

            if (isStretchW) resPos.x = 0;
            if (isStretchH) resPos.y = 0;

            formattedList.push(Object.assign(displayWidgetsRoot.widgetProps(w), {
                type: type,
                wType: type,
                wVariant: w.variant || w.wVariant || defVariant,
                anchor: "",
                wX: resPos.x,
                wY: resPos.y,
                wWidth: resW,
                wHeight: resH,
                stretchWidth: isStretchW,
                stretchHeight: isStretchH,
                wOpacity: w.opacity !== undefined ? w.opacity : (w.wOpacity !== undefined ? w.wOpacity : 1.0),
                wRotation: w.rotation !== undefined ? w.rotation : (w.wRotation !== undefined ? w.wRotation : 0),
                wImagePath: w.imagePath || w.wImagePath || "",
                imagePath: w.imagePath || w.wImagePath || "",
                wId: "w_" + Date.now() + "_" + i + "_" + Math.floor(Math.random() * 1000)
            }));
        }

        // Ryoku: the preset lands in widgets.json (WidgetSync), not layout.json.
        if (formattedList.length > 0) {
            WidgetSync.applyPreset(monName, formattedList, true);
        }
    }

    function deleteWidget(monName, widgetId) {
        if (!widgetId) return;
        WidgetSync.removeWidget(monName, String(widgetId).trim());
    }

    function deleteCustomPreset(presetName) {
        if (!presetName) return;
        let userPath = Caching.getStateDir("widgets/presets");
        let sanitizeName = String(presetName).replace(/[^a-zA-Z0-9_\- ]/g, "").trim();
        let filePath = userPath + "/" + sanitizeName + ".json";
        let escapeBash = function(str) { return String(str).replace(/(["\\$`])/g, '\\$1'); };
        let cmd = "rm -f \"" + escapeBash(filePath) + "\"";
        Quickshell.execDetached(["bash", "-c", cmd]);

        displayWidgetsRoot.userPresets = displayWidgetsRoot.userPresets.filter(p => p.name !== presetName && p.id !== presetName && p.name !== sanitizeName && p.id !== sanitizeName);
        displayWidgetsRoot.availablePresets = displayWidgetsRoot.availablePresets.filter(p => p.name !== presetName && p.id !== presetName && p.name !== sanitizeName && p.id !== sanitizeName);
    }

    FileView {
        id: presetWriter
        printErrors: false
        preload: false
    }

    function saveCustomPreset(presetName, monName, widgetsList) {
        let userPath = Caching.getStateDir("widgets/presets");
        let sanitizeName = presetName.replace(/[^a-zA-Z0-9_\- ]/g, "").trim();
        if (sanitizeName === "") sanitizeName = "CustomPreset";

        let cleanWidgets = [];
        let list = widgetsList || [];
        for (let i = 0; i < list.length; i++) {
            let item = list[i];
            cleanWidgets.push(Object.assign(displayWidgetsRoot.widgetProps(item), {
                type: item.type || item.wType || "time",
                variant: item.variant || item.wVariant || "default",
                anchor: "",
                x: item.wX !== undefined ? item.wX : (item.x !== undefined ? item.x : 0),
                y: item.wY !== undefined ? item.wY : (item.y !== undefined ? item.y : 0),
                width: item.wWidth !== undefined ? item.wWidth : (item.width !== undefined ? item.width : (item.w !== undefined ? item.w : 250)),
                height: item.wHeight !== undefined ? item.wHeight : (item.height !== undefined ? item.height : (item.h !== undefined ? item.h : 120)),
                stretchWidth: !!(item.stretchWidth || item.wStretchWidth),
                stretchHeight: !!(item.stretchHeight || item.wStretchHeight),
                opacity: item.opacity !== undefined ? item.opacity : (item.wOpacity !== undefined ? item.wOpacity : 1.0),
                rotation: item.rotation !== undefined ? item.rotation : (item.wRotation !== undefined ? item.wRotation : 0),
                imagePath: item.imagePath || item.wImagePath || ""
            }));
        }

        let presetObj = {
            id: sanitizeName.toLowerCase().replace(/ /g, "_"),
            name: sanitizeName,
            description: "",
            widgets: cleanWidgets,
            isCustom: true,
            category: "user"
        };

        presetWriter.path = userPath + "/" + sanitizeName + ".json";
        presetWriter.setText(JSON.stringify(presetObj, null, 2) + "\n");

        let uArr = displayWidgetsRoot.userPresets.filter(p => p.name !== sanitizeName && p.id !== presetObj.id);
        uArr.push(presetObj);
        displayWidgetsRoot.userPresets = uArr;

        let arr = displayWidgetsRoot.availablePresets.filter(p => p.name !== sanitizeName && p.id !== presetObj.id);
        arr.push(presetObj);
        displayWidgetsRoot.availablePresets = arr;
    }

    function closeSettings() {
        if (rootObj && typeof rootObj.closePopup === "function") {
            rootObj.closePopup();
        } else {
            ShellRouter.close();
        }
    }

    // Ryoku: Serpantinum's redactor is Ryoku's Stage Editor on that output.
    function openRedactor(mon) {
        let m = mon || displayWidgetsRoot.pickerMonitor;
        if (StageCfg.StageSession.onMonitor(m))
            StageCfg.StageSession.openSection("widgets");
        else
            StageCfg.StageSession.enterWidgets(m, "widgets");
        displayWidgetsRoot.closeSettings();
    }

    // Ryoku: the redactor opened on one widget is that face's Customize sheet
    // (its options page) on Ryoku's desktop.
    function openWidgetEditor(mon, widgetId) {
        let face = WidgetSync.face(widgetId);
        if (!face) return;
        Ryoku.ShellState.requestWidgetCustomize(WidgetSync.monitorName(mon), face.prefix);
        displayWidgetsRoot.closeSettings();
    }

    // ── Ryoku: the desktop menu's rows (Ryoku's desktop owns right-click) ──

    function playClick() {
        if (typeof Sounds !== "undefined" && typeof Sounds.playSfx === "function") {
            Sounds.playSfx("system/quick_click.wav");
        }
    }

    function shuffleWallpaper(mon) {
        let argv = ["ryogami", "wallpaper", "random"];
        if (mon) argv.push("--screen", String(mon));
        Quickshell.execDetached(argv);
    }

    function toggleNightLight() {
        displayWidgetsRoot.playClick();
        let on = !Gamma.anyEnabled;
        for (let i = 0; i < monitorsList.length; i++) {
            Gamma.setEnabled(monitorsList[i].name, on);
        }
    }

    function reloadShell() {
        displayWidgetsRoot.closeSettings();
        Bus.run("reload");
    }

    function lockScreen() {
        displayWidgetsRoot.closeSettings();
        Ryoku.SessionActions.run("lock");
    }

    function selectWallpaper(mon) {
        displayWidgetsRoot.closeSettings();
        Ryoku.ShellState.requestSurfaceActive("wallpaper", mon || "");
    }

    function openThemeTab() {
        if (rootObj && typeof rootObj.gotoTab === "function") {
            rootObj.gotoTab("theme", "");
        }
    }

    Component.onCompleted: {
        reloadPresets();
    }

    onVisibleChanged: {
        if (visible) {
            reloadPresets();
        } else {
            savePresetPopup.close();
        }
    }

    property alias savePresetPopup: savePresetPopup

    SavePresetPopup {
        id: savePresetPopup
        rootObj: displayWidgetsRoot.rootObj
        onSaveRequested: function(presetName, monName, widgetsList) {
            displayWidgetsRoot.saveCustomPreset(presetName, monName, widgetsList);
        }
    }
}
