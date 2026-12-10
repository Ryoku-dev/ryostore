.pragma library

// Launcher settings (~/.config/yu-panda/launcher.json). The file is plain JSON
// anyone can edit, so every value is checked and falls back to its default.
var DEFAULTS = {
    mode: "centered",      // "centered" | "fullscreen"
    image: "",             // "" for the style's own, "none", or a path or file:// URL
    hero: true,            // image, clock and weather card
    media: true,
    bluetooth: true,
    files: true,           // file results while searching
    decor: true,
    iconSize: "medium",    // one of ICON_SIZES
    engine: "duckduckgo"   // "duckduckgo" | "google"
};

// smallest first; the design sheets are drawn at medium
var ICON_SIZES = ["tiny", "small", "medium"];
var ICON_SCALES = { tiny: 0.56, small: 0.72, medium: 1 };

// The size `step` places up or down; step 0 is the default.
function stepIconSize(name, step) {
    if (step === 0)
        return DEFAULTS.iconSize;
    const at = Math.max(0, ICON_SIZES.indexOf(name));
    return ICON_SIZES[Math.max(0, Math.min(ICON_SIZES.length - 1, at + step))];
}

// `source` is the file text or an object already read from it.
function normalize(source) {
    let data = {};
    try {
        const parsed = typeof source === "object" ? source : JSON.parse(String(source || ""));
        if (parsed !== null && typeof parsed === "object" && !Array.isArray(parsed))
            data = parsed;
    } catch (e) {}
    const out = {};
    for (const key in DEFAULTS) {
        const fallback = DEFAULTS[key];
        out[key] = typeof data[key] === typeof fallback ? data[key] : fallback;
    }
    if (out.mode !== "fullscreen")
        out.mode = "centered";
    if (out.engine !== "google")
        out.engine = "duckduckgo";
    if (ICON_SIZES.indexOf(out.iconSize) < 0)
        out.iconSize = DEFAULTS.iconSize;
    return out;
}

function imageUrl(path) {
    const p = String(path || "");
    if (p === "" || p.indexOf("file://") === 0)
        return p;
    if (p.charAt(0) !== "/")
        return "";
    return "file://" + p.split("/").map(encodeURIComponent).join("/");
}

// What the picture card shows: `own` is the style's picture.
function picture(value, own) {
    if (value === "")
        return String(own);
    return value === "none" ? "" : imageUrl(value);
}
