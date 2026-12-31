pragma Singleton
import QtQuick
import Quickshell
// Ryoku: Python's desktop faces are a Ryoku desktopWidgets part, placed by
// Ryoku's desktop host and Stage Editor. Their layout lives in Ryoku's
// widgets.json (python<Face>Enabled/Size/X/Y/Scale/Opts), written through the
// desktop's own Config singleton, so every upstream WidgetSync call edits that
// store instead of Serpantinum's per-monitor layout.json, and the running
// desktop follows the write with no IPC.
import shell.modules.desktop.Singletons as WidgetStore
import "../.."
import "../../widgets"
import "../../components/desktopWidgets/python/PythonRoster.js" as PythonRoster

QtObject {
    id: root

    signal geometryChanged(string monitor, string widgetId, real x, real y, real w, real h, real opacity, real rotation)
    signal positionChanged(string monitor, string widgetId, real x, real y)
    signal opacityChanged(string monitor, string widgetId, real opacity)
    signal rotationChanged(string monitor, string widgetId, real rotation)
    signal variantChanged(string monitor, string widgetId, string variant)
    signal imagePathChanged(string monitor, string widgetId, string imagePath)
    signal propertyChanged(string monitor, string widgetId, string propName, var val)
    signal widgetAdded(string monitor, string widgetId, string type, real x, real y, real w, real h, real opacity, string imagePath, real rotation, string variant)
    signal widgetRemoved(string monitor, string widgetId)
    signal widgetsCleared(string monitor)
    signal presetApplied(string monitor, var widgetsList)
    signal bringToFrontRequested(string monitor, string widgetId)
    signal redactModeChanged(string monitor, bool active)

    function matchesMonitor(a: string, b: string): bool {
        let sa = String(a || "").trim().toLowerCase();
        let sb = String(b || "").trim().toLowerCase();
        if (sa === "" || sb === "") return false;
        if (sa === sb) return true;
        return sa.replace(/[^a-z0-9_-]/g, "_") === sb.replace(/[^a-z0-9_-]/g, "_");
    }

    // ── Ryoku: the store behind the upstream API ──

    readonly property var store: WidgetStore.Config
    readonly property bool ready: root.store !== null && root.store.ready === true

    // The output name widgets.json keys by, from upstream's (maybe sanitised) name.
    function monitorName(monitor) {
        const screens = Quickshell.screens || [];
        for (let i = 0; i < screens.length; i++) {
            if (root.matchesMonitor(screens[i].name, monitor))
                return screens[i].name;
        }
        return String(monitor || "");
    }

    function screenFor(monitor) {
        const screens = Quickshell.screens || [];
        for (let i = 0; i < screens.length; i++) {
            if (root.matchesMonitor(screens[i].name, monitor))
                return screens[i];
        }
        return screens.length > 0 ? screens[0] : null;
    }

    // A face by roster prefix (pythonTime), upstream type (time) or upstream id.
    function face(idOrType) {
        const key = String(idOrType || "");
        const list = PythonRoster.faces;
        for (let i = 0; i < list.length; i++) {
            if (list[i].prefix === key || list[i].id === key)
                return list[i];
        }
        return null;
    }

    function variantFor(record, variant) {
        const sizes = record ? record.sizes : [];
        const v = String(variant || "");
        if (sizes.indexOf(v) >= 0)
            return v;
        const def = WidgetRegistry.defaultVariant(record ? record.id : "");
        return sizes.indexOf(def) >= 0 ? def : (sizes.length > 0 ? sizes[0] : "");
    }

    function options(prefix) {
        const raw = root.store ? root.store.get(prefix + "Opts", "") : "";
        if (raw && typeof raw === "object")
            return Object.assign({}, raw);
        if (!raw || String(raw).length === 0)
            return {};
        try {
            const parsed = JSON.parse(String(raw));
            return parsed && typeof parsed === "object" ? parsed : {};
        } catch (e) {
            return {};
        }
    }

    // Ryoku's slot scales a face from its natural size; upstream sized it in pixels.
    function scaleFor(record, w, h, stretchWidth) {
        const def = WidgetRegistry.defaultSize(record.id);
        const sw = def.w > 0 ? Number(w) / def.w : 1;
        const sh = def.h > 0 ? Number(h) / def.h : 1;
        let s = stretchWidth ? sh : Math.min(sw, sh);
        if (!isFinite(s) || s <= 0)
            s = 1;
        return Math.round(Math.max(0.4, Math.min(3, s)) * 100) / 100;
    }

    // The faces placed on one output, in upstream's widget-list shape.
    function widgetsFor(monitor) {
        if (!root.ready)
            return [];
        const mon = root.monitorName(monitor);
        const scr = root.screenFor(mon);
        const sw = scr && scr.width > 0 ? scr.width : 1920;
        const out = [];
        const list = PythonRoster.faces;
        for (let i = 0; i < list.length; i++) {
            const rec = list[i];
            if (root.store.get(rec.prefix + "Enabled", mon) !== true)
                continue;
            const opts = root.options(rec.prefix);
            const scale = Number(root.store.get(rec.prefix + "Scale", mon)) || 1;
            const def = WidgetRegistry.defaultSize(rec.id);
            const stretch = rec.id === "visualizer" && opts.stretchWidth === true;
            out.push(Object.assign({}, opts, {
                id: rec.prefix,
                wId: rec.prefix,
                type: rec.id,
                wType: rec.id,
                wVariant: root.variantFor(rec, root.store.get(rec.prefix + "Size", mon)),
                anchor: "",
                wX: Number(root.store.get(rec.prefix + "X", mon)) || 0,
                wY: Number(root.store.get(rec.prefix + "Y", mon)) || 0,
                wWidth: stretch ? sw : Math.round(def.w * scale),
                wHeight: Math.round(def.h * scale),
                stretchWidth: stretch,
                wOpacity: 1.0,
                wRotation: 0,
                imagePath: typeof opts.imagePath === "string" ? opts.imagePath : "",
                wImagePath: typeof opts.imagePath === "string" ? opts.imagePath : ""
            }));
        }
        const placed = PluginDesktop.on(mon);
        for (let i = 0; i < placed.length; i++) {
            const e = placed[i];
            out.push({ id: e.id, wId: e.id, type: e.type, wType: e.type, wVariant: e.variant, anchor: "",
                wX: e.x, wY: e.y, wWidth: e.w, wHeight: e.h, stretchWidth: false, wOpacity: 1.0, wRotation: 0,
                imagePath: "", wImagePath: "" });
        }
        return out;
    }

    // One upstream widget entry (preset or layout row) as widgets.json writes.
    function _entryWrites(mon, w, local, shared) {
        const type = String(w.type || w.wType || "");
        const rec = root.face(type);
        if (!rec)
            return false;
        const scr = root.screenFor(mon);
        const sw = scr && scr.width > 0 ? scr.width : 1920;
        const sh = scr && scr.height > 0 ? scr.height : 1080;
        const def = WidgetRegistry.defaultSize(rec.id);
        const stretchW = !!(w.stretchWidth || w.wStretchWidth);
        const rawW = w.w !== undefined ? w.w : (w.width !== undefined ? w.width : (w.wWidth !== undefined ? w.wWidth : def.w));
        const rawH = w.h !== undefined ? w.h : (w.height !== undefined ? w.height : (w.wHeight !== undefined ? w.wHeight : def.h));
        const resW = stretchW ? sw : WidgetRegistry.resolveDimension(rawW, sw, def.w);
        const resH = WidgetRegistry.resolveDimension(rawH, sh, def.h);
        const pos = WidgetRegistry.resolvePosition(w, sw, sh, resW, resH);
        local[rec.prefix + "Enabled"] = true;
        local[rec.prefix + "Anchor"] = "free";
        local[rec.prefix + "X"] = stretchW ? 0 : Math.round(pos.x);
        local[rec.prefix + "Y"] = Math.round(pos.y);
        local[rec.prefix + "Size"] = root.variantFor(rec, w.variant || w.wVariant);
        local[rec.prefix + "Scale"] = root.scaleFor(rec, resW, resH, stretchW);
        const opts = Object.assign(root.options(rec.prefix),
            WidgetRegistry.extractProps(w), w.wProps || {});
        delete opts.wProps;
        const img = w.imagePath || w.wImagePath || "";
        if (img !== "")
            opts.imagePath = img;
        if (rec.id === "visualizer")
            opts.stretchWidth = stretchW;
        shared[rec.prefix + "Opts"] = JSON.stringify(opts);
        return true;
    }

    function _write(mon, local, shared) {
        if (!root.ready)
            return;
        if (Object.keys(local).length > 0)
            root.store.setManyFor(mon, local);
        if (Object.keys(shared).length > 0)
            root.store.setManyFor("", shared);
    }

    function _setOpt(monitor, widgetId, key, value) {
        const rec = root.face(widgetId);
        if (!rec || !root.ready)
            return;
        const opts = root.options(rec.prefix);
        if (opts[key] === value)
            return;
        opts[key] = value;
        root.store.setManyFor("", { [rec.prefix + "Opts"]: JSON.stringify(opts) });
    }

    // ── upstream API ──

    function setPosition(monitor: string, widgetId: string, x: real, y: real): void {
        const rec = root.face(widgetId);
        if (rec)
            root._write(root.monitorName(monitor), {
                [rec.prefix + "Anchor"]: "free",
                [rec.prefix + "X"]: Math.round(x),
                [rec.prefix + "Y"]: Math.round(y)
            }, {});
        root.positionChanged(monitor, widgetId, x, y);
    }

    function setGeometry(monitor: string, widgetId: string, x: real, y: real, w: real, h: real, opacity: real, rotation: real): void {
        const rec = root.face(widgetId);
        if (rec) {
            const stretch = root.options(rec.prefix).stretchWidth === true;
            root._write(root.monitorName(monitor), {
                [rec.prefix + "Anchor"]: "free",
                [rec.prefix + "X"]: Math.round(x),
                [rec.prefix + "Y"]: Math.round(y),
                [rec.prefix + "Scale"]: root.scaleFor(rec, w, h, stretch)
            }, {});
        }
        root.geometryChanged(monitor, widgetId, x, y, w, h, opacity, rotation);
    }

    // Ryoku: a desktop slot has no per-face opacity or rotation of its own, so
    // these two only tell listeners; nothing upstream-reachable calls them here.
    function setOpacity(monitor: string, widgetId: string, opacity: real): void {
        root.opacityChanged(monitor, widgetId, opacity);
    }

    function setRotation(monitor: string, widgetId: string, rotation: real): void {
        root.rotationChanged(monitor, widgetId, rotation);
    }

    function setVariant(monitor: string, widgetId: string, variant: string): void {
        const rec = root.face(widgetId);
        if (rec)
            root._write(root.monitorName(monitor), { [rec.prefix + "Size"]: root.variantFor(rec, variant) }, {});
        root.variantChanged(monitor, widgetId, variant);
    }

    function setImagePath(monitor: string, widgetId: string, imagePath: string): void {
        root._setOpt(monitor, widgetId, "imagePath", String(imagePath || ""));
        root.imagePathChanged(monitor, widgetId, imagePath);
    }

    function setProperty(monitor: string, widgetId: string, propName: string, val: var): void {
        let m = monitor;
        let id = widgetId;
        let prop = propName;
        let v = val;
        if (v === undefined && prop !== undefined) {
            v = prop;
            prop = id;
            id = m;
            m = "";
        }
        root._setOpt(m, id, prop, v);
        root.propertyChanged(m, id, prop, v);
    }

    function addWidget(monitor: string, widgetId: string, type: string, x: real, y: real, w: real, h: real, opacity: real, imagePath: string, rotation: real, variant: string): void {
        const mon = root.monitorName(monitor);
        const rec = root.face(type);
        if (!rec) {
            // A plugin's widget: Python places and draws it itself (PluginDesktop).
            if (!WidgetRegistry.isPluginType(type))
                return;
            const area = root.screenFor(mon);
            const size = WidgetRegistry.defaultSize(type, variant, area);
            const pw = isFinite(w) && w > 0 ? w : size.w;
            const ph = isFinite(h) && h > 0 ? h : size.h;
            PluginDesktop.add(mon, type, variant || "", isFinite(x) ? x : (area.width - pw) / 2,
                isFinite(y) ? y : (area.height - ph) / 2, pw, ph);
            return;
        }
        const scr = root.screenFor(mon);
        const def = WidgetRegistry.defaultSize(rec.id);
        const ww = isFinite(w) && w > 0 ? w : def.w;
        const hh = isFinite(h) && h > 0 ? h : def.h;
        const sw = scr && scr.width > 0 ? scr.width : 1920;
        const sh = scr && scr.height > 0 ? scr.height : 1080;
        const local = {};
        const shared = {};
        root._entryWrites(mon, {
            type: rec.id,
            variant: variant,
            x: isFinite(x) ? x : Math.round((sw - ww) / 2),
            y: isFinite(y) ? y : Math.round((sh - hh) / 2),
            w: ww,
            h: hh,
            imagePath: imagePath || ""
        }, local, shared);
        root._write(mon, local, shared);
        root.widgetAdded(monitor, rec.prefix, rec.id, x, y, ww, hh, opacity, imagePath || "", rotation, variant || "");
    }

    function removeWidget(monitor: string, widgetId: string): void {
        if (PluginDesktop.entry(widgetId))
            PluginDesktop.remove(widgetId);
        const rec = root.face(widgetId);
        if (rec)
            root._write(root.monitorName(monitor), { [rec.prefix + "Enabled"]: false }, {});
        root.widgetRemoved(monitor, widgetId);
    }

    function clearWidgets(monitor: string): void {
        const local = {};
        const list = PythonRoster.faces;
        for (let i = 0; i < list.length; i++)
            local[list[i].prefix + "Enabled"] = false;
        root._write(root.monitorName(monitor), local, {});
        PluginDesktop.clear(root.monitorName(monitor));
        root.widgetsCleared(monitor);
    }

    function applyPreset(monitor: string, widgetsList: var, clearFirst: bool): void {
        let len = (widgetsList && widgetsList.length !== undefined) ? widgetsList.length : 0;
        if (!widgetsList || len === 0) return;
        const mon = root.monitorName(monitor);
        const local = {};
        const shared = {};
        if (clearFirst) {
            const list = PythonRoster.faces;
            for (let i = 0; i < list.length; i++)
                local[list[i].prefix + "Enabled"] = false;
        }
        if (clearFirst)
            PluginDesktop.clear(mon);
        for (let i = 0; i < len; i++) {
            const w = widgetsList[i];
            const type = String(w.type || w.wType || "");
            if (WidgetRegistry.isPluginType(type) && WidgetRegistry.types[type])
                root.addWidget(mon, "", type, w.wX, w.wY, w.wWidth, w.wHeight, 1.0, "", 0, w.wVariant || "");
            else
                root._entryWrites(mon, w, local, shared);
        }
        root._write(mon, local, shared);
        root.presetApplied(monitor, root.widgetsFor(mon));
    }

    // Ryoku: stacking is the Stage Editor's (its layer order); a face raised
    // here would fight it, so this only tells listeners.
    function bringToFront(monitor: string, widgetId: string): void {
        root.bringToFrontRequested(monitor, widgetId);
    }

    function setRedactMode(monitor: string, active: bool): void {
        root.redactModeChanged(monitor, active);
    }
}
