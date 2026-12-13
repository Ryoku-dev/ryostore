.pragma library

var sections = [
    { title: "Pill", pages: ["pill", "appearance", "clock", "notifications", "presets", "wallpaper", "recorder", "weather"] },
    { title: "Desktop", pages: ["windows", "workspaces", "animation"] },
    { title: "Devices", pages: ["sound", "display", "keyboard", "input"] },
    { title: "System", pages: ["keybinds", "idlelock", "updates"] }
];
var pages = {
    pill: { name: "Pill", kanji: "丸", icon: "minimize", file: "PagePill.qml", preview: true, desc: "Shape of the resting pill" },
    appearance: { name: "Appearance", kanji: "相", icon: "sparkles", file: "PageAppearance.qml", preview: true, desc: "Pill appearance and motion" },
    clock: { name: "Clock & date", kanji: "暦", icon: "clock", file: "PageClock.qml", preview: true, desc: "How time reads in the pill" },
    notifications: { name: "Notifications", kanji: "知", icon: "inbox", file: "PageNotifications.qml", desc: "Pill flashes and app notifications" },
    presets: { name: "Presets", kanji: "型", icon: "palette", file: "PagePresets.qml", preview: true, desc: "Save and switch pill looks" },
    wallpaper: { name: "Wallpaper strip", kanji: "壁", icon: "image", file: "PageWallpaper.qml", desc: "Folder and random selection" },
    recorder: { name: "Recorder", kanji: "録", icon: "video", file: "PageRecorder.qml", desc: "Countdown and audio" },
    weather: { name: "Weather", kanji: "天", icon: "cloud", file: "PageWeather.qml", desc: "Town and temperature units" },
    sound: { name: "Sound", kanji: "音", icon: "speaker", file: "PageSound.qml", desc: "Output equalizer" },
    windows: { name: "Windows", kanji: "窓", icon: "app-window", handoff: "window-style", desc: "Corners, blur, shadows and opacity" },
    workspaces: { name: "Workspaces", kanji: "場", icon: "layers", handoff: "window-behaviour", desc: "Window placement and workspaces" },
    animation: { name: "Animation", kanji: "動", icon: "waves", handoff: "animations", desc: "Window motion" },
    display: { name: "Display", kanji: "画", icon: "monitor", handoff: "displays", desc: "Monitors, modes and scale" },
    keyboard: { name: "Keyboard", kanji: "鍵", icon: "keyboard", handoff: "keyboard", desc: "Keyboard and layout" },
    input: { name: "Mouse & touchpad", kanji: "操", icon: "mouse", handoff: "mouse-touchpad", desc: "Pointer and touchpad" },
    keybinds: { name: "Keybinds", kanji: "鍵", icon: "keyboard", handoff: "shortcuts", desc: "Keyboard shortcuts" },
    idlelock: { name: "Idle & lock", kanji: "錠", icon: "lock", handoff: "power", desc: "Idle, lock and suspend" },
    updates: { name: "Updates", kanji: "更", icon: "download", handoff: "updates", desc: "System updates" }
};
var home = "pill";
var order = [].concat.apply([], sections.map(s => s.pages));
