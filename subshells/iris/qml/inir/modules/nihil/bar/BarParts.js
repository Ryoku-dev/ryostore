.pragma library

var list = [
    { id: "logo", label: "Dashboard key", glyph: "", zone: "start" },
    { id: "workspaces", label: "Workspaces", glyph: "layers", zone: "start" },
    { id: "windows", label: "Open windows", glyph: "windows", zone: "start", note: "Middle click closes one, right click minimizes" },
    { id: "media", label: "What plays", glyph: "music", zone: "center", note: "Middle click plays or pauses, right click skips" },
    { id: "focus", label: "Focus", glyph: "timer", zone: "off" },
    { id: "calculator", label: "Calculator", glyph: "calculator", zone: "off" },
    { id: "clipboard", label: "Clipboard", glyph: "clipboard", zone: "off" },
    { id: "wallpapers", label: "Wallpapers", glyph: "image", zone: "off" },
    { id: "tray", label: "Tray", glyph: "category", zone: "end" },
    { id: "update", label: "New Shima", glyph: "download", zone: "end", note: "Only while one waits" },
    { id: "status", label: "Status", glyph: "wifi", zone: "end", note: "Network, Bluetooth, sound and battery" },
    { id: "clock", label: "Clock", glyph: "clock", zone: "end" },
    { id: "power", label: "Power", glyph: "power", zone: "end" },
    { id: "weather", label: "Weather", glyph: "partly_cloudy", zone: "off" },
    { id: "notifications", label: "Notifications", glyph: "bell", zone: "off" },
    { id: "spacer", label: "Flexible space", glyph: "expand", zone: "off" },
    { id: "spacer2", label: "Flexible space", glyph: "expand", zone: "off" }
]

var ids = list.map(function (part) { return part.id })

function find(id) {
    return list[ids.indexOf(id)] || null
}

function arranged(asked) {
    var known = Array.from(asked || []).map(String).filter(function (id, at, all) {
        return ids.indexOf(id) >= 0 && all.indexOf(id) === at
    })
    // A part newer than the order kept stands where it would by itself: before the one that follows it.
    for (var at = ids.length - 1; at >= 0; at--) {
        if (known.indexOf(ids[at]) >= 0) continue
        var next = known.indexOf(ids[at + 1])
        known.splice(next < 0 ? known.length : next, 0, ids[at])
    }
    return known
}

function placeOf(asked, id) {
    var place = asked === undefined || asked === null ? (find(id) || { zone: "off" }).zone : String(asked)
    return ["start", "centerLeft", "center", "centerRight", "end"].indexOf(place) >= 0 ? place : "off"
}
