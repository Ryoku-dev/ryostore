.pragma library
// What a theme may hold: a setting, and what it may be. A list of words, or
// a range of numbers, or true/false. Anything else in a file is left out.
var words = {
    edition: ["sparkfrost", "ryoku"],
    barStyle: ["line", "band", "shards", "engraved"],
    starLook: ["auto", "gold", "ice", "silver", "accent", "aurora"],
    starRings: ["both", "dots", "line", "none"],
    wsLook: ["auto", "stars", "tabs"],
    wsNumerals: ["arabic", "roman", "kanji", "none"],
    skySeason: ["auto", "spring", "summer", "autumn", "winter", "off"],
    reaction: ["scene", "wave", "constellation", "stardust", "rings", "rays", "crystals", "spectrum", "off"],
    barScene: ["auto", "land", "sound", "both"],
    waveTheme: ["ice", "aurora", "ember", "astral", "print"],
    launcherStyle: ["full", "simple"],
    launcherOpening: ["flow", "run", "curtain", "sides", "strokes", "drops", "fade"],
    launcherHome: ["tiles", "rows"],
    launcherIcons: ["medal", "box", "plain"],
    colorMode: ["theme", "mine", "wallpaper"],
    accent: ["ice", "wallpaper", "aurora", "amethyst", "ember", "sun", "custom"]
};
var numbers = {
    transparency: [0, 100], frost: [0, 100], paletteFollow: [0, 100], starSize: [30, 46], starMotes: [0, 8], starGlow: [0, 100], starSpeed: [25, 300],
    barSky: [0, 150], barThreads: [0, 150], barEnds: [0, 150], ambience: [0, 100], sceneStars: [0, 150], sceneOrbits: [0, 150], sceneHaze: [0, 150],
    plateRim: [0, 200], plateOpenSpeed: [50, 200], sweepEvery: [6, 60], sweepStrength: [20, 200], animSpeed: [25, 200], waveSize: [40, 100], skySize: [80, 150],
    launcherFall: [0, 100], launcherDim: [0, 80]
};
var switches = ["solidPanels", "highContrast", "starDisc", "starTails", "starGlint", "starMusic", "wsTrail", "wsFlow", "wsTwinkle", "wsMusic", "wsNumbers", "barIce", "barIceSheet", "barIcicles", "barCrystals", "barJoin", "lightSweep", "scenes", "statDials", "skyFill", "skyScene", "iceCold", "plateFlare", "plateGrow", "plateRunners", "clockFlourish", "launcherSky"];
// "" or #rrggbb
var colours = ["accentCustom", "myIce", "myIceMetal", "myIcePlate", "myRyoku", "myRyokuMetal", "myRyokuPlate", "waveColor", "sweepColor"];
var keys = Object.keys(words).concat(Object.keys(numbers), switches, colours);

function clean(look) {
    const out = {};
    if (!look || typeof look !== "object")
        return out;
    for (const k of Object.keys(words))
        if (words[k].indexOf(look[k]) >= 0)
            out[k] = look[k];
    for (const k of Object.keys(numbers))
        if (typeof look[k] === "number" && isFinite(look[k]))
            out[k] = Math.max(numbers[k][0], Math.min(numbers[k][1], look[k]));
    for (const k of switches)
        if (typeof look[k] === "boolean")
            out[k] = look[k];
    for (const k of colours)
        if (typeof look[k] === "string" && /^(#[0-9a-fA-F]{6})?$/.test(look[k]))
            out[k] = look[k];
    return out;
}
function title(text) {
    return String(text === undefined || text === null ? "" : text).replace(/[\u0000-\u001f<>&]/g, " ").replace(/\s+/g, " ").trim().slice(0, 28);
}
function slug(text) {
    return title(text).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
}
function read(text) {
    try {
        const t = JSON.parse(String(text));
        const look = clean(t.look);
        return t.sparkfrostTheme && Object.keys(look).length > 0 ? { name: title(t.name), look: look } : null;
    } catch (e) {
        return null;
    }
}

// The ones that come with it. Each says all of these, so none leaves traces
// of the one before: its colours too, unless you keep yours (themeKeep).
var plain = {
    edition: "sparkfrost", barStyle: "line", accent: "ice", colorMode: "theme", reaction: "scene", barScene: "sound", transparency: 45, frost: 20, solidPanels: false, starLook: "auto", starTails: true, wsLook: "auto", skySeason: "auto",
    waveTheme: "ice", waveColor: "", sweepColor: "", ambience: 60, scenes: true, sceneStars: 100, sceneOrbits: 100, sceneHaze: 100, barSky: 100, barThreads: 100,
    barIce: true, lightSweep: true, plateFlare: true, plateGrow: true, plateRunners: true, launcherStyle: "full", launcherOpening: "flow", launcherSky: true
};
function made(more) {
    return Object.assign({}, plain, more);
}
var ready = [
    { name: "themeIce", look: made({}) },
    { name: "themeRyoku", look: made({ edition: "ryoku", barStyle: "engraved", accent: "sun", wsLook: "tabs", starLook: "accent", waveTheme: "print", barScene: "land" }) },
    { name: "themeAurora", look: made({ barStyle: "band", accent: "aurora", starLook: "aurora", waveTheme: "aurora", sceneHaze: 140 }) },
    { name: "themeWinter", look: made({ barStyle: "engraved", accent: "ice", starLook: "ice", skySeason: "winter", frost: 70, launcherOpening: "curtain" }) },
    { name: "themeAstral", look: made({ barStyle: "shards", accent: "amethyst", starLook: "silver", waveTheme: "astral", sceneStars: 140 }) },
    { name: "themeQuiet", look: made({ barStyle: "line", accent: "ice", barScene: "land", transparency: 20, ambience: 20, starTails: false, scenes: false, sceneStars: 40, sceneOrbits: 0, barSky: 40, barThreads: 0, barIce: false, lightSweep: false, plateFlare: false, plateRunners: false, launcherStyle: "simple", launcherOpening: "fade" }) }
];
