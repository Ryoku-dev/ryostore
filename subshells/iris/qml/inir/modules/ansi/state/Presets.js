.pragma library
// Whole looks. Each names every key a preset owns, so wearing one never leaves a piece of another behind.
var base = { "look.palette": "terminal", "look.accent": "wallpaper", "look.frame": "round", "look.title": "line", "look.titleAlign": "left",
    "look.letterCase": "lower", "look.gauge": "blocks", "look.graph": "braille", "look.digits": "block", "look.clock": "digits", "look.pictures": "halves",
    "look.pictureColours": "own", "look.wallpaper": "look", "look.wallpaperGrain": 0.75, "look.motion": "none", "look.scanlines": 0, "look.opacity": 0.9, "look.gap": 0, "look.heat": true, "look.opening": "draw",
    "look.cursor": "block", "look.leading": 1.1, "bar.style": "strip", "bar.separator": "pipe", "bar.names": "word", "bar.gauges": true, "bar.workspaceStyle": "numbers",
    "look.stroke": 0, "sound.form": "columns", "sound.fill": "light", "sound.edge": "bottom", "sound.tint": "picture", "sound.low": "", "sound.high": "", "sound.bass": "middle", "sound.reach": 0.62,
    "sound.wide": 1, "sound.space": 0, "sound.peaks": false, "sound.fall": 0.3, "sound.gain": 1, "sound.beat": 0, "sound.rate": 15, "sound.breathes": false }
// The colours over the palette and what each surface wears of its own: nothing, until the person says.
var tones = ["ground", "ink", "red", "green", "yellow", "blue", "magenta", "cyan", "line", "focus", "title", "quiet", "figures", "gauge", "graph", "row", "calm", "warm", "hot"]
var surfaces = ["bar", "dock", "board", "panes", "launcher", "menus", "switcher", "notices", "osd", "power", "widgets"]
tones.forEach(function (name) { base["look.tones." + name] = "" })
surfaces.forEach(function (part) {
    ["frame", "line", "title", "accent", "ground"].forEach(function (key) { base["dress." + part + "." + key] = "" })
    if (part !== "widgets") base["dress." + part + ".opacity"] = -1
})
var list = [
    { id: "box", label: "Box", note: "Round lines, your terminal's colours", values: {} },
    { id: "monitor", label: "System monitor", note: "Tabs in the lines, braille, heat", values: { "look.frame": "light", "look.title": "tab", "look.gauge": "bricks", "look.digits": "dots", "look.pictures": "braille", "bar.style": "float", "bar.separator": "dot" } },
    { id: "commander", label: "Commander", note: "Double lines, upper case, solid ground", values: { "look.frame": "double", "look.title": "inverse", "look.titleAlign": "center", "look.letterCase": "upper", "look.accent": "cyan", "look.opacity": 1, "look.gauge": "shades", "look.graph": "blocks", "look.digits": "shade", "look.pictures": "shades", "look.pictureColours": "sixteen", "bar.separator": "space", "bar.gauges": false } },
    { id: "teletype", label: "Teletype", note: "Nothing a printer could not write", values: { "look.palette": "mono", "look.accent": "ink", "look.frame": "ascii", "look.title": "bracket", "look.gauge": "ascii", "look.graph": "bars", "look.heat": false, "look.digits": "outline", "look.pictures": "letters", "look.pictureColours": "ink", "look.cursor": "underline", "bar.separator": "bracket" } },
    { id: "tube", label: "Tube", note: "Amber phosphor behind glass", values: { "look.palette": "amber", "look.frame": "heavy", "look.title": "plain", "look.letterCase": "upper", "look.gauge": "bricks", "look.graph": "line", "look.heat": false, "look.pictures": "letters", "look.pictureColours": "ink", "look.scanlines": 0.6, "look.opacity": 0.96, "look.opening": "dissolve", "bar.separator": "slash" } },
    { id: "prompt", label: "Prompt", note: "Segments and heavy lines", values: { "look.frame": "heavy", "look.title": "tab", "look.accent": "blue", "look.gauge": "line", "look.graph": "blocks", "look.digits": "dots", "look.wallpaperGrain": 1, "bar.separator": "arrow", "bar.gauges": false } },
    { id: "board", label: "Bulletin board", note: "Double lines, sixteen colours", values: { "look.frame": "double", "look.title": "bracket", "look.titleAlign": "center", "look.accent": "magenta", "look.letterCase": "asis", "look.gauge": "shades", "look.graph": "bars", "look.digits": "shade", "look.pictures": "halves", "look.pictureColours": "sixteen", "look.wallpaperGrain": 1, "look.motion": "stars", "look.opacity": 0.95, "look.opening": "dissolve", "bar.style": "blocks" } },
    { id: "rain", label: "Rain", note: "Green letters that fall", values: { "look.palette": "green", "look.frame": "light", "look.title": "bracket", "look.gauge": "ascii", "look.graph": "bars", "look.heat": false, "look.digits": "dots", "look.pictures": "letters", "look.pictureColours": "ink", "look.motion": "rain", "look.opening": "dissolve", "bar.separator": "bracket" } },
    { id: "blueprint", label: "Blueprint", note: "Dashed cold lines", values: { "look.palette": "ice", "look.frame": "dashed", "look.title": "line", "look.titleAlign": "right", "look.letterCase": "upper", "look.gauge": "line", "look.graph": "line", "look.heat": false, "look.digits": "outline", "look.pictures": "braille", "look.pictureColours": "ink", "look.motion": "swell", "bar.style": "float", "bar.separator": "slash" } },
    { id: "quiet", label: "Quiet", note: "No lines at all, only words and air", values: { "look.frame": "none", "look.title": "plain", "look.wallpaperGrain": 0.5, "look.gauge": "line", "look.graph": "line", "look.heat": false, "look.digits": "thin", "look.gap": 1, "look.leading": 1.25, "look.opening": "fade", "look.cursor": "bar", "bar.style": "blocks", "bar.separator": "space", "bar.names": "none", "bar.gauges": false, "bar.workspaceStyle": "dots" } },
    { id: "editor", label: "Editor", note: "Blue ground, yellow keys, grey by day", values: { "look.palette": "vga", "look.accent": "yellow", "look.frame": "double", "look.titleAlign": "center", "look.letterCase": "asis", "look.gauge": "shades", "look.graph": "blocks", "look.pictures": "halves", "look.pictureColours": "sixteen", "look.wallpaperGrain": 1, "look.opacity": 1, "look.opening": "none", "bar.separator": "space", "bar.gauges": false } },
    { id: "print", label: "Newsprint", note: "Ink dots on warm paper", values: { "look.palette": "paper", "look.accent": "red", "look.frame": "light", "look.title": "plain", "look.titleAlign": "center", "look.letterCase": "asis", "look.gauge": "dots", "look.graph": "bars", "look.heat": false, "look.digits": "thin", "look.pictures": "braille", "look.pictureColours": "ink", "look.wallpaperGrain": 0.5, "look.opacity": 0.96, "look.opening": "fade", "look.leading": 1.2, "bar.separator": "slash", "bar.names": "word", "bar.gauges": false } },
    { id: "darkroom", label: "Darkroom", note: "One red light, easy on the eyes at night", values: { "look.palette": "night", "look.title": "tab", "look.gauge": "line", "look.graph": "line", "look.heat": false, "look.digits": "thin", "look.pictures": "shades", "look.pictureColours": "ink", "look.wallpaperGrain": 0.5, "look.opening": "fade", "look.cursor": "bar", "bar.style": "float", "bar.separator": "dot" } },
    { id: "arcade", label: "Arcade", note: "Four colours and thick walls", values: { "look.palette": "cga", "look.accent": "magenta", "look.frame": "block", "look.title": "inverse", "look.letterCase": "upper", "look.gauge": "bricks", "look.graph": "bars", "look.pictures": "halves", "look.pictureColours": "sixteen", "look.wallpaperGrain": 1.25, "look.opacity": 1, "look.opening": "dissolve", "bar.style": "blocks", "bar.gauges": false } }
]
var keys = Object.keys(base)
// What a look the person keeps holds besides: the face it is written in.
var kept = keys.concat(["look.font", "look.blur", "look.accentOwn", "look.ground", "look.ink"])
function values(id) {
    var preset = list.find(function (item) { return item.id === id })
    return preset ? Object.assign({}, base, preset.values) : null
}
