.pragma library

// Per-style settings, shared by the Yu Settings app, the launcher, the dock and
// the top bar. The file (~/.config/yu-panda/launcher.json, dock.json or
// bar.json) is
//   {"mode": "centered", "styles": {"galdr": {"mode": "fullscreen"}}}
// A style's own value wins. The flat top-level keys are the fallback for every
// style, so a file written before options were per style keeps working. Keys
// nobody knows are preserved.
//
// bar.json may also hold one monitor's own values, in the same shape:
//   {"styles": {...}, "monitors": {"HDMI-A-2": {"styles": {"galdr": {...}}}}}
// They win over the ones for all monitors, key by key.

function isObject(v) {
    return v !== null && typeof v === "object" && !Array.isArray(v);
}

// The file text as an object; {} for a missing file or bad JSON.
function parse(text) {
    try {
        const data = JSON.parse(String(text || ""));
        return isObject(data) ? data : {};
    } catch (e) {
        return {};
    }
}

function stringify(data) {
    return JSON.stringify(data, null, 4) + "\n";
}

// What one style has set for itself.
function own(data, style) {
    const all = isObject(data) && isObject(data.styles) ? data.styles : {};
    return isObject(all[style]) ? all[style] : {};
}

// One monitor's part of the file.
function screenData(data, monitor) {
    const all = isObject(data) && isObject(data.monitors) ? data.monitors : {};
    return isObject(all[monitor]) ? all[monitor] : {};
}

function withScreen(data, monitor, values) {
    const out = Object.assign({}, data);
    const all = Object.assign({}, isObject(out.monitors) ? out.monitors : {});
    if (Object.keys(values).length > 0)
        all[monitor] = values;
    else
        delete all[monitor];
    if (Object.keys(all).length > 0)
        out.monitors = all;
    else
        delete out.monitors;
    return out;
}

// The values in force for a style: its own over the flat ones, and over both
// what the monitor has, when one is named.
function effective(data, style, monitor) {
    const out = Object.assign({}, data, own(data, style));
    delete out.styles;
    delete out.monitors;
    return monitor ? Object.assign(out, effective(screenData(data, monitor), style)) : out;
}

function withStyle(data, style, values) {
    const out = Object.assign({}, data);
    const all = Object.assign({}, isObject(out.styles) ? out.styles : {});
    if (Object.keys(values).length > 0)
        all[style] = values;
    else
        delete all[style];
    if (Object.keys(all).length > 0)
        out.styles = all;
    else
        delete out.styles;
    return out;
}

// A copy of the file with the changes written into that style only, for one
// monitor when it is named.
function change(data, style, changes, monitor) {
    if (monitor)
        return withScreen(data, monitor, change(screenData(data, monitor), style, changes));
    return withStyle(data, style, Object.assign({}, own(data, style), changes));
}

// A copy of the file without that style's own values of the given keys, so the
// fallback applies again. Other keys of the style are kept.
function reset(data, style, keys, monitor) {
    if (monitor)
        return withScreen(data, monitor, reset(screenData(data, monitor), style, keys));
    const values = Object.assign({}, own(data, style));
    for (let i = 0; i < keys.length; i++)
        delete values[keys[i]];
    return withStyle(data, style, values);
}

var DOCK_KEYS = ["floating", "media", "decor", "launcherButton"];

// "floating", "media" and "launcherButton" need true; "decor" is off only when
// false.
function dock(values) {
    return {
        floating: values.floating === true,
        media: values.media === true,
        decor: values.decor !== false,
        launcherButton: values.launcherButton === true
    };
}

// The volume and brightness pill (~/.config/yu-panda/osd.json): lying at the
// foot of the screen, or standing at its right side.
var OSD_POSITIONS = ["bottom", "side"];
var OSD_KEYS = ["position"];
function osd(values) {
    return { position: OSD_POSITIONS.indexOf(values.position) >= 0 ? values.position : "bottom" };
}

// The top bar's options (~/.config/yu-panda/bar.json) and their defaults.
var BAR_DEFAULTS = {
    format: "full",         // one of BAR_FORMATS
    height: 48,             // the full bar's height in px, one of BAR_HEIGHTS
    workspaces: "a",        // one of BAR_WORKSPACES: the style's workspace model
    workspaceCount: 5,      // empty workspaces shown up to this number
    workspaceDot: true,     // mark under a workspace that has windows
    windowTitle: true,
    windowWidth: "full",    // one of BAR_WIDTHS
    media: true,
    mediaWidth: "medium",   // one of BAR_SIZES
    stats: true,            // CPU and memory
    statsShow: "both",      // one of BAR_STATS
    weather: true,
    battery: true,          // batteries of the laptop and of wireless devices
    batteryPercent: true,
    batteryScope: "all",    // one of BAR_BATTERIES
    leftButton: "menu",     // one of BAR_LEFT: the menu button's job
    settingsButton: true,   // button on the bar that opens Yu Settings
    showWorkspaces: true,
    clock: true,
    date: true,             // day and date beside the time
    bluetooth: true,
    network: true,
    volume: true,
    volumePercent: true,
    notifications: true,
    power: true,
    phone: true,            // KDE Connect: battery and notifications
    phoneBattery: true,
    tray: true,             // the apps in the system tray
    trayMax: 5,             // icons on the bar before the arrow, 0 to 10
    traySize: "medium",     // one of BAR_SIZES
    trayAlert: true,        // pulse and mark an app that asks for attention
    trayColor: "style"      // one of BAR_TRAY_COLORS
};
var BAR_FORMATS = ["full", "islands"];
var BAR_LEFT = ["menu", "launcher", "none"];
var BAR_TRAY_COLORS = ["style", "original"];
var BAR_WORKSPACES = ["a", "b", "c"];
var BAR_WORKSPACE_COUNTS = [3, 5, 7, 9];
var BAR_HEIGHTS = [28, 32, 36, 40, 44, 48, 52, 56, 60];
var BAR_SIZES = ["small", "medium", "large"];
var BAR_WIDTHS = ["small", "medium", "full"];
var BAR_STATS = ["both", "cpu", "memory"];
var BAR_BATTERIES = ["all", "laptop", "wireless"];
// every option, and where the items stand
var BAR_KEYS = Object.keys(BAR_DEFAULTS).concat(["layout"]);

// ── where the items stand ──
var BAR_ZONES = ["left", "middle", "right"];
// the items, in the default order of each zone
var BAR_LAYOUT = {
    left: ["menu", "battery", "workspaces", "window"],
    middle: ["clock", "media"],
    right: ["stats", "tray", "phone", "bluetooth", "network", "volume", "notifications", "settings", "power"]
};
var BAR_ITEMS = BAR_LAYOUT.left.concat(BAR_LAYOUT.middle, BAR_LAYOUT.right);
// the switch each item had before items could be moved
var BAR_SWITCHES = {
    battery: "battery", workspaces: "showWorkspaces", window: "windowTitle", clock: "clock", media: "media",
    stats: "stats", tray: "tray", phone: "phone", bluetooth: "bluetooth", network: "network", volume: "volume",
    notifications: "notifications", settings: "settingsButton", power: "power"
};

function defaultZone(id) {
    return BAR_ZONES.find(z => BAR_LAYOUT[z].indexOf(id) >= 0);
}

// { left, middle, right, hidden }: every item exactly once. A saved layout wins
// over the old switches; an item it does not know of joins its default zone.
function barLayout(values) {
    const saved = values.layout !== null && typeof values.layout === "object" ? values.layout : null;
    const out = { left: [], middle: [], right: [], hidden: [] };
    const placed = {};
    const put = (zone, id) => {
        if (BAR_ITEMS.indexOf(id) >= 0 && !placed[id]) {
            placed[id] = true;
            out[zone].push(id);
        }
    };
    if (saved) {
        for (const zone of BAR_ZONES.concat(["hidden"]))
            (Array.isArray(saved[zone]) ? saved[zone] : []).forEach(id => put(zone, id));
        BAR_ITEMS.forEach(id => put(defaultZone(id), id));
    } else {
        BAR_ITEMS.forEach(id => {
            const off = id === "menu"
                ? values.leftButton === "none" || values.leftButton === undefined && values.launcherButton === false
                : values[BAR_SWITCHES[id]] === false;
            put(off ? "hidden" : defaultZone(id), id);
        });
    }
    return out;
}

// The layout with `id` taken to `zone` ("hidden" too), before the item now at
// `index` there, not counting the one moved. No index puts it at the end.
function barMove(layout, id, zone, index) {
    const out = {};
    for (const key of BAR_ZONES.concat(["hidden"]))
        out[key] = (layout[key] || []).filter(i => i !== id);
    const at = index === undefined || index < 0 ? out[zone].length : Math.min(index, out[zone].length);
    out[zone].splice(at, 0, id);
    return out;
}

// A switch is off only when false; an unknown value is the default.
function bar(values) {
    const out = {};
    for (const key in BAR_DEFAULTS)
        out[key] = typeof values[key] === typeof BAR_DEFAULTS[key] ? values[key] : BAR_DEFAULTS[key];
    const known = (key, list) => {
        if (list.indexOf(out[key]) < 0)
            out[key] = BAR_DEFAULTS[key];
    };
    // before the number there were two ways to show the tray
    if (values.trayMax === undefined && values.trayMode === "arrow")
        out.trayMax = 0;
    out.trayMax = Math.max(0, Math.min(10, Math.round(out.trayMax)));
    known("format", BAR_FORMATS);
    known("leftButton", BAR_LEFT);
    known("workspaces", BAR_WORKSPACES);
    known("workspaceCount", BAR_WORKSPACE_COUNTS);
    known("trayColor", BAR_TRAY_COLORS);
    known("traySize", BAR_SIZES);
    known("mediaWidth", BAR_SIZES);
    known("windowWidth", BAR_WIDTHS);
    known("statsShow", BAR_STATS);
    known("batteryScope", BAR_BATTERIES);
    known("height", BAR_HEIGHTS);
    // the layout says what is shown
    out.layout = barLayout(values);
    const shown = id => out.layout.hidden.indexOf(id) < 0;
    for (const id in BAR_SWITCHES)
        out[BAR_SWITCHES[id]] = shown(id);
    if (!shown("menu"))
        out.leftButton = "none";
    else if (out.leftButton === "none")
        out.leftButton = "menu";
    return out;
}
