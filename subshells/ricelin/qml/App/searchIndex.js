.pragma library
.import "pages.js" as Pages

var rows = [
    ["pill", "Module list", "pill.list"],
    ["pill", "Arrange modules", "pill.modules"],
    ["pill", "Live activity sources", "pill.live"],
    ["sound", "Equalizer", "sound.enabled"],
    ["sound", "Equalizer preset", "sound.preset"],
    ["presets", "Save preset", "presets.save"],
    ["presets", "Built-in presets", "presets.builtin"],
    ["pill", "Height", "pill.height"],
    ["pill", "Corners", "pill.rounding"],
    ["pill", "Idle width", "pill.width"],
    ["appearance", "Kanji glyphs", "appearance.glyphs"],
    ["appearance", "Music visualizer", "appearance.visualizer"],
    ["appearance", "Font", "appearance.font"],
    ["appearance", "Pill gap", "appearance.topgap"],
    ["appearance", "App gap", "appearance.appgap"],
    ["appearance", "Pill opacity", "appearance.opacity"],
    ["appearance", "Pill size", "appearance.size"],
    ["appearance", "Reduce motion", "appearance.motion"],
    ["clock", "Clock format", "clock.format"],
    ["clock", "Seconds", "clock.seconds"],
    ["clock", "Date style", "clock.dateStyle"],
    ["clock", "Date language", "clock.lang"],
    ["clock", "Week starts", "clock.weekStart"],
    ["notifications", "Volume", "notif.volume"],
    ["notifications", "Brightness", "notif.brightness"],
    ["notifications", "Workspace", "notif.workspace"],
    ["notifications", "Charging", "notif.battery"],
    ["notifications", "Screen recording", "notif.record"],
    ["notifications", "Flash duration", "notif.osdtime"],
    ["notifications", "Do not disturb", "notif.dnd"],
    ["notifications", "Notification duration", "notif.secs"],
    ["wallpaper", "Wallpaper folder", "wallpaper.folder"],
    ["weather", "Town", "weather.city"],
    ["weather", "Temperature unit", "weather.unit"],
    ["wallpaper", "Random wallpaper", "wallpaper.random"],
    ["recorder", "Countdown", "recorder.countdown"],
    ["recorder", "Desktop audio", "recorder.desktop"],
    ["recorder", "Microphone", "recorder.microphone"]
];
function all() {
    const pages = Pages.order.map(id => ({page: id, label: Pages.pages[id].name, sub: Pages.pages[id].desc, key: ""}));
    return pages.concat(rows.map(r => ({page: r[0], label: r[1], key: r[2]})));
}
