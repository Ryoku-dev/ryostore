.pragma library
// What only the home of Settings holds.
var home = [
    { id: "desktop", title: "Your desktop", file: "../settings/HomeLines.qml" },
    { id: "options", title: "At hand", file: "../settings/HomeOptions.qml" }
]
// Every module there is, and what it is `of`. `cols` and `rows` are the room it asks for alone, beside the bar.
var list = [
    { id: "clock", of: "Time", title: "Clock", file: "ClockPane.qml", cols: 38, rows: 11 },
    { id: "agenda", of: "Time", title: "Coming up", file: "AgendaPane.qml", cols: 46, rows: 14 },
    { id: "day", of: "Time", title: "Day", file: "DayPane.qml", cols: 46, rows: 9 },
    { id: "calendar", of: "Time", title: "Calendar", file: "CalendarPane.qml", cols: 38, rows: 19 },
    { id: "weather", of: "Time", title: "Weather", file: "WeatherPane.qml", cols: 46, rows: 17 },
    { id: "media", of: "Media", title: "Media", file: "MediaPane.qml", cols: 64, rows: 14 },
    { id: "visualizer", of: "Media", title: "Spectrum", file: "SpectrumPane.qml", cols: 56, rows: 12 },
    { id: "lyrics", of: "Media", title: "Lyrics", file: "LyricsPane.qml", cols: 48, rows: 13 },
    { id: "audio", of: "Media", title: "Sound", file: "AudioPane.qml", cols: 54, rows: 17 },
    { id: "system", of: "System", title: "System", file: "SystemPane.qml", cols: 70, rows: 19 },
    { id: "processes", of: "System", title: "Processes", file: "ProcessesPane.qml", cols: 66, rows: 20 },
    { id: "network", of: "System", title: "Network", file: "NetworkPane.qml", cols: 50, rows: 17 },
    { id: "bluetooth", of: "System", title: "Bluetooth", file: "BluetoothPane.qml", cols: 46, rows: 13 },
    { id: "vpn", of: "System", title: "VPN", file: "VpnPane.qml", cols: 46, rows: 11 },
    { id: "battery", of: "System", title: "Power", file: "BatteryPane.qml", cols: 46, rows: 11 },
    { id: "controls", of: "Desktop", title: "Controls", file: "ControlsPane.qml", cols: 46, rows: 19 },
    { id: "notices", of: "Desktop", title: "Notifications", file: "NoticesPane.qml", cols: 58, rows: 19 },
    { id: "workspaces", of: "Desktop", title: "Windows", file: "WindowsPane.qml", cols: 60, rows: 18 },
    { id: "clipboard", of: "Desktop", title: "Clipboard", file: "ClipboardPane.qml", cols: 88, rows: 22 },
    { id: "wallpapers", of: "Desktop", title: "Wallpapers", file: "WallpapersPane.qml", cols: 112, rows: 28 },
    { id: "todo", of: "Tools", title: "To do", file: "TodoPane.qml", cols: 46, rows: 16 },
    { id: "notes", of: "Tools", title: "Notes", file: "NotesPane.qml", cols: 58, rows: 18 },
    { id: "timer", of: "Time", title: "Timer", file: "TimerPane.qml", cols: 40, rows: 12 },
    { id: "news", of: "Tools", title: "News", file: "NewsPane.qml", cols: 76, rows: 20 },
    { id: "world", of: "Time", title: "World clock", file: "WorldPane.qml", cols: 42, rows: 9 },
    { id: "screentime", of: "Tools", title: "Screen time", file: "ScreenTimePane.qml", cols: 50, rows: 14 },
    { id: "fetch", of: "System", title: "This computer", file: "FetchPane.qml", cols: 54, rows: 15 },
    { id: "sky", of: "Time", title: "Sky", file: "SkyPane.qml", cols: 66, rows: 12 },
    { id: "keys", of: "Desktop", title: "Shortcuts", file: "KeysPane.qml", cols: 72, rows: 26 },
    { id: "journal", of: "System", title: "Journal", file: "JournalPane.qml", cols: 110, rows: 24 },
    { id: "city", of: "Desktop", title: "City", file: "CityPane.qml", cols: 72, rows: 15 },
    { id: "scene", of: "Media", title: "Scene", file: "ScenePane.qml", cols: 72, rows: 22 },
    { id: "assistant", of: "Tools", title: "Assistant", file: "AssistantPane.qml", cols: 76, rows: 26 },
    { id: "characters", of: "Tools", title: "Characters", file: "CharactersPane.qml", cols: 82, rows: 20 },
    { id: "calculator", of: "Tools", title: "Calculator", file: "CalculatorPane.qml", cols: 48, rows: 16 },
    { id: "packages", of: "System", title: "Packages", file: "PackagesPane.qml", cols: 76, rows: 22 },
    { id: "disks", of: "System", title: "Disks", file: "DisksPane.qml", cols: 54, rows: 14 },
    { id: "year", of: "Time", title: "Year", file: "YearPane.qml", cols: 70, rows: 16 },
    { id: "elements", of: "Tools", title: "Elements", file: "ElementsPane.qml", cols: 76, rows: 22 },
    { id: "version", of: "System", title: "Version", file: "VersionPane.qml", cols: 78, rows: 26 },
    { id: "snake", of: "Tools", title: "Snake", file: "SnakePane.qml", cols: 60, rows: 20 }
]
function find(id) { return list.find(function (item) { return item.id === id }) || null }
// What a bar part opens, and what it is called in Settings.
var parts = [
    { id: "logo", label: "Board key", opens: "board" }, { id: "workspaces", label: "Workspaces", opens: "workspaces" },
    { id: "title", label: "Window title", opens: "workspaces" }, { id: "windows", label: "Open windows", opens: "workspaces" },
    { id: "clock", label: "Clock", opens: "calendar" }, { id: "media", label: "What plays", opens: "media" },
    { id: "spectrum", label: "Spectrum", opens: "visualizer" }, { id: "cpu", label: "Processor", opens: "system" },
    { id: "memory", label: "Memory", opens: "processes" }, { id: "temperature", label: "Temperature", opens: "system" },
    { id: "disk", label: "Disk", opens: "disks" }, { id: "network", label: "Network", opens: "network" },
    { id: "bluetooth", label: "Bluetooth", opens: "bluetooth" }, { id: "volume", label: "Volume", opens: "audio" },
    { id: "brightness", label: "Brightness", opens: "controls" }, { id: "battery", label: "Battery", opens: "battery" },
    { id: "weather", label: "Weather", opens: "weather" }, { id: "notices", label: "Notifications", opens: "notices" },
    { id: "todo", label: "To do", opens: "todo" }, { id: "timer", label: "Timer", opens: "timer" },
    { id: "keyboard", label: "Keyboard layout", opens: "" }, { id: "updates", label: "Updates", opens: "packages" },
    { id: "uptime", label: "Uptime", opens: "fetch" }, { id: "tray", label: "Tray", opens: "" },
    { id: "controls", label: "Controls", opens: "controls" }, { id: "power", label: "Power", opens: "power" },
    { id: "speed", label: "Network speed", opens: "network" }, { id: "gpu", label: "GPU", opens: "system" },
    { id: "lyrics", label: "Lyrics", opens: "lyrics" }, { id: "privacy", label: "Privacy", opens: "" },
    { id: "record", label: "Screen recording", opens: "" }, { id: "awake", label: "Keep awake", opens: "" },
    { id: "scheme", label: "Dark or light", opens: "" }, { id: "caps", label: "Caps Lock", opens: "" },
    { id: "release", label: "New version", opens: "version" },
    { id: "vpn", label: "VPN", opens: "vpn" }, { id: "launcher", label: "Launcher", opens: "launcher" }
]
function part(id) { return parts.find(function (item) { return item.id === id }) || null }
