.pragma library

// CHROMA's per-widget defaults and normalisation, from upstream
// desktop/WidgetStore.qml (aethctl/chroma-shell ac23177b): clamp, defaultSize,
// defaultSettings, normaliseSurface, mergeSettings and the width/height ranges
// of normaliseWidget. Upstream's store also kept each widget's monitor,
// position, lock, the edit mode and its own ~/.config/chroma/widgets.json;
// under Ryoku the desktop host owns all of that (the Stage editor and the
// widget's menu, keys <prefix>Enabled/Anchor/X/Y/Scale/Locked per output in
// ~/.config/ryoku/widgets.json). What stays is the per-widget settings object,
// kept as JSON in the widget's <prefix>Opts with upstream's own key names plus
// the widget's `width` and `height`.
//
// Changed: fontFamily defaults to "" (the desktop font, ChromaShell
// fontFamily) instead of the literal "JetBrainsMono Nerd Font", so Ryoku's
// design follows; with CHROMA's original design that is the same font.

var types = ["music", "clock", "system", "cava"];

// The Ryoku widget prefix of each CHROMA widget type (roster.json).
var prefixes = {
    "clock": "chromaClock",
    "music": "chromaMusic",
    "system": "chromaSystem",
    "cava": "chromaCava"
};

var fontOptions = ["", "JetBrainsMono Nerd Font", "Inter", "Noto Sans"];
var surfaceOptions = ["SOLID", "TRANSLUCENT", "TRANSPARENT"];

function clamp(value, minimum, maximum) {
    return Math.max(minimum, Math.min(maximum, Number(value)));
}

function normaliseType(type) {
    var name = String(type || "clock").toLowerCase();
    return types.indexOf(name) >= 0 ? name : "clock";
}

function typeOfPrefix(prefix) {
    for (var type in prefixes) {
        if (prefixes[type] === prefix)
            return type;
    }
    return "clock";
}

function defaultSize(type) {
    switch (String(type).toLowerCase()) {
    case "music": return { width: 520, height: 180 };
    case "cava": return { width: 460, height: 180 };
    case "system": return { width: 360, height: 230 };
    default: return { width: 380, height: 180 };
    }
}

function defaultSettings(type) {
    var common = {
        fontFamily: "",
        fontScale: 1.0,
        surface: "SOLID"
    };

    switch (String(type).toLowerCase()) {
    case "music":
        common.artwork = true;
        common.progress = true;
        common.controls = true;
        return common;
    case "clock":
        common.seconds = false;
        common.date = true;
        common.layout = "DIGITAL";
        common.surface = "TRANSPARENT";
        return common;
    case "system":
        common.cpu = true;
        common.gpu = true;
        common.memory = true;
        common.temperature = true;
        return common;
    case "cava":
        common.bars = 28;
        common.mode = "THEME";
        return common;
    default:
        return common;
    }
}

function normaliseSurface(value) {
    var mode = String(value || "SOLID").toUpperCase();
    return surfaceOptions.indexOf(mode) >= 0 ? mode : "SOLID";
}

function mergeSettings(type, candidate) {
    var merged = defaultSettings(type);
    var source = candidate || ({});
    for (var key in source) {
        if (key !== "width" && key !== "height")
            merged[key] = source[key];
    }
    merged.fontFamily = String(merged.fontFamily || "");
    merged.fontScale = clamp(merged.fontScale || 1.0, 0.70, 1.80);
    merged.surface = normaliseSurface(merged.surface);
    return merged;
}

// The parsed <prefix>Opts object: Ryoku hands the widget the parsed value; an
// options page reads the stored string.
function parse(raw) {
    if (raw && typeof raw === "object")
        return Object.assign({}, raw);
    if (!raw || String(raw).length === 0)
        return {};
    try {
        var parsed = JSON.parse(String(raw));
        return parsed && typeof parsed === "object" ? parsed : {};
    } catch (error) {
        return {};
    }
}

// Upstream's widget record ({ id, type, width, height, settings }) for one
// Ryoku widget, from its <prefix>Opts.
function record(type, opts) {
    var name = normaliseType(type);
    var size = defaultSize(name);
    var source = opts || ({});
    return {
        id: prefixes[name],
        type: name,
        width: Math.round(clamp(source.width || size.width, 220, 900)),
        height: Math.round(clamp(source.height || size.height, 120, 600)),
        settings: mergeSettings(name, source)
    };
}
