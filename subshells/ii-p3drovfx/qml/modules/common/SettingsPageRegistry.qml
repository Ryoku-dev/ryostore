pragma Singleton
import QtQuick
import Quickshell

/**
 * Metadata for the settings window's pages. Loadable paths live in
 * settings/SettingsPagePaths.js, used by the settings and search surfaces.
 *
 * Pages are addressed by stable string `id` — never by array index.
 * `name` holds the untranslated string key; display code (SettingsWindow,
 * Sidebar) applies Translation.tr so language switches stay reactive.
 *
 * Fields per page:
 *  - id:         stable identifier used by deep links and navigation helpers
 *  - name:       untranslated display name key
 *  - icon:       Material Symbol name
 *  - aliases:    extra untranslated search terms (old page names etc.)
 *  - hidden:     not shown in the sidebar, excluded from keyboard cycling.
 *                Hidden pages must stay at the END of the list.
 *  - families:   panel families this page applies to. Absent means every family.
 *                A restricted family (tablet) does not render some surfaces at all,
 *                and a settings page for a surface that cannot exist is worse than
 *                no page: every switch on it is inert. Filtering happens in the
 *                sidebar and in keyboard cycling; the flat `pages` array keeps every
 *                entry so page indices stay stable across families.
 *  - searchable: set false to skip the file during search indexing
 *  - movedTo:    id of the page that now holds this one's content. The entry stays so
 *                deep links (IPC, AI, RelatedChip, old bookmarks) keep working:
 *                SettingsWindow.pageIndexById() resolves it to the target page.
 */
Singleton {
    // Group 1 – Look & Feel
    // Group 2 – Modules
    // Group 3 – Desktop & Windows
    // Group 4 – Tools
    // Group 5 – System & Services
    // Hidden pages — keep at the end of the list

    id: root

    readonly property var pages: [
        {
            "id": "colors",
            "name": "Colors & Themes",
            "icon": "palette",
            "aliases": []
        },
        {
            "id": "bar",
            "name": "Bar",
            "icon": "space_bar",
            "searchComponent": false,
            "aliases": ["Bar & Status Bar", "Status Bar", "Shell mode", "Waffle", "Bar appearance", "Bar layout", "Bar style", "Brand icon", "Bar popups", "Floating popups", "Click bar to open sidebars"]
        },
        {
            "id": "wallpaper",
            "name": "Background",
            "icon": "wallpaper",
            "searchComponent": false,
            // The context menus page is a sub-page here; its options open it.
            "aliases": ["Wallpaper", "Backgrounds", "Wallpaper Engine", "Context menus", "Right-click menu", "Compact menu", "Custom commands"]
        },
        {
            "id": "interfaceFonts",
            "name": "Interface & Fonts",
            "icon": "font_download",
            "searchComponent": false,
            "aliases": ["Base Icon Themes", "Decorative Options", "Shell family", "Panel family", "Tablet mode", "Waffle", "illogical-impulse", "Switch shell", "QR code", "QR style"]
        },
        {
            "id": "presets",
            "name": "Presets",
            "icon": "auto_awesome",
            "aliases": []
        },
        {
            "id": "tablet",
            "name": "Tablet",
            "icon": "tablet_android",
            // Only for the family it configures. Everything on it is inert elsewhere.
            "families": ["tablet"],
            "aliases": ["Shade", "Home screen", "Dock", "App drawer", "Gestures", "Android"]
        },
        {
            "id": "sidebars",
            "name": "Sidebars",
            "icon": "side_navigation",
            "searchComponent": false,
            "aliases": ["Sidebars & Panels", "Panels"]
        },
        {
            "id": "dock",
            // The tablet family draws no ii dock; an Android-style dock replaces it.
            "families": ["ii", "waffle"],
            "name": "Dock",
            "icon": "dock_to_bottom",
            "aliases": ["Dock Content", "Dock Widgets", "Widgets & buttons", "Utility widgets", "Dock presets", "Dock folders", "Stopwatch", "Pomodoro", "Shelf", "Color picker", "Dock Appearance", "Taskbar", "Pinned apps", "Magnification", "Smart grouping"]
        },
        {
            "id": "workspaces",
            "name": "Workspaces",
            "icon": "workspaces",
            "searchComponent": false,
            "aliases": ["Tint workspaces icons", "Active indicator", "Numerals", "Workspace arranger", "Workspace compactor", "Insert workspace", "Close workspace gaps"]
        },
        {
            "id": "overview",
            "name": "Overview",
            "icon": "grid_view",
            "aliases": ["Overview Screen"]
        },
        {
            "id": "widgets",
            "name": "Desktop Widgets",
            "icon": "widgets",
            "aliases": []
        },
        {
            "id": "dynamicIsland",
            // No notch on a fixed tablet status bar.
            "families": ["ii", "waffle"],
            "name": "Dynamic Island",
            "icon": "water_drop",
            "aliases": ["Notch", "Floating notch", "Activity notches", "Island activities", "Earbuds battery", "Weather", "Dynamic Island in bar center"]
        },
        {
            "id": "overlays",
            "name": "Apps & Overlays",
            "icon": "apps",
            "aliases": ["Overlays & OSD", "System Overlays", "Media overlay", "Game overlay", "Performance HUD", "FPS counter", "MangoHud", "RivaTuner",
                "OSD", "On-screen display", "On-screen keyboard", "Notes app", "Clock app", "EasyEffects app", "Live draw",
                "App Usage", "Usage stats", "Screen time", "Digital wellbeing", "Sampler",
                "Modes & Routines", "Modes", "Routines", "Automation", "Focus mode",
                "System Health", "Health", "ii Vitals", "Vitals"]
        },
        {
            "id": "modes",
            // Folded into Apps & Overlays as an app card (2026-11-07)
            "movedTo": "overlays",
            "hidden": true,
            "searchable": false,
            "name": "Modes & Routines",
            "icon": "tune",
            "aliases": ["Modes", "Routines", "Automation", "Game detection", "Focus mode", "Do not disturb", "Gaming mode", "Activity log"]
        },
        {
            "id": "screenCapture",
            "name": "Screenshots & Recording",
            "icon": "screenshot_region",
            "aliases": ["Region Selector", "Screenshot", "Screen recording", "Google Lens", "wf-recorder", "gpu-screen-recorder", "GPU Screen Recorder", "OBS", "Circle to Search"]
        },
        {
            "id": "notifications",
            "name": "Notifications",
            "icon": "notifications",
            "aliases": []
        },
        {
            "id": "launcher",
            "name": "Launcher",
            "icon": "search",
            "aliases": ["App Search", "Search Prefixes", "App Aliases", "Search Modules", "Quicklinks", "Web search", "Engine shortcuts", "Search bangs", "Search suggestions", "Open address", "Search Shortcuts", "Type to search", "Type to run", "KRunner", "Launcher Privacy", "Search matching", "Typo tolerance", "Fuzzy matching", "Best match", "Result priority", "Clipboard", "Clipboard History", "Content detectors"]
        },
        {
            "id": "dictation",
            "name": "Dictation",
            "icon": "mic",
            "aliases": ["Speech to text", "Voice typing", "Voxtype", "Whisper", "Transcription", "Dictate"]
        },
        {
            "id": "cheatSheet",
            // A keyboard-shortcut reference, on a device with no keyboard.
            "families": ["ii", "waffle"],
            "name": "Cheat Sheet",
            "icon": "help",
            "searchComponent": false,
            "aliases": ["Shortcuts", "Keybinds", "Timetable", "Gmail", "Amino acids", "Commands reference", "Periodic table"]
        },
        {
            "id": "windows",
            "name": "Windows",
            "icon": "rule",
            "aliases": ["Hyprland Rules", "Transparency", "Blur", "Advanced blur", "Gaps", "Borders", "Animations", "Alt+Tab", "Window switcher", "Task switcher"]
        },
        {
            "id": "tiling",
            // Dragging windows into a tiling grid needs a pointer.
            "families": ["ii", "waffle"],
            "name": "Window Tiling",
            "icon": "view_quilt",
            "aliases": ["Tiling assistant", "Snap", "Zones", "Quick tile", "Window snapping", "Tiling popup"]
        },
        {
            "id": "displays",
            "name": "Displays",
            "icon": "monitor",
            "aliases": ["Monitors", "hyprmon", "Resolution", "Refresh rate", "Scale", "OLED Saver", "Blackout", "Always On Display", "AOD"]
        },
        {
            "id": "hyprland",
            "name": "Hyprland",
            "icon": "instant_mix",
            "aliases": ["Compositor", "Keyboard layout", "Key repeat", "Mouse", "Touchpad", "Cursor", "Dwindle", "Master layout", "Keybinds", "Default apps", "Default applications", "XDG", "MIME types", "File associations", "Window rules", "Layer rules", "Environment variables", "hyprland.conf", "custom lua"]
        },
        {
            "id": "startup",
            "name": "Startup & Services",
            "icon": "rocket_launch",
            "aliases": ["Startup apps", "Startup programs", "Autostart", "Start at login", "exec-once", "execs.lua",
                "Services", "systemd", "Daemons", "Units", "Timers", "Enable service", "Disable service",
                "Failed services", "journalctl", "Service log", "keyd"]
        },
        {
            "id": "touchGestures",
            "name": "Touch & Gestures",
            "icon": "touch_app",
            "aliases": ["Touchscreen", "Touch", "Swipe", "Gestures", "Edge gestures", "Tablet", "Calibration", "Touchpad", "Touchpad gestures", "Pinch", "Three finger swipe", "Four finger swipe"]
        },
        {
            "id": "mediaMusic",
            "name": "Media & Music",
            "icon": "album",
            "aliases": ["Core Services", "Media Integrations", "Media Downloader", "Music", "Music Downloads", "ii Music Downloads", "Download music", "MP3", "FLAC", "Opus", "M4A", "OGG", "Lyrics", "yt-dlp"]
        },
        {
            "id": "languageTime",
            "name": "Language & Time",
            "icon": "translate",
            "aliases": ["Core Services", "Language & Translation", "Translate with AI", "AI translation", "Interface language", "Time & Date", "World Clocks", "Alarms", "Translator", "Date format", "Clock format", "Custom format strings"]
        },
        {
            "id": "apis",
            "name": "APIs",
            "icon": "api",
            "aliases": ["Sports", "Sports tracker", "ESPN", "Scores", "Leagues", "Competitions", "Teams", "Football", "Soccer",
                "Goal celebration", "Card notices", "Data sources", "Integrations",
                "Weather", "Weather Service", "Open-Meteo", "Forecast", "Weather location", "GPS location", "Fahrenheit", "Celsius", "Polling interval"]
        },
        {
            "id": "weather",
            // Folded into APIs as a source card (2026-11-08)
            "movedTo": "apis",
            "hidden": true,
            "searchable": false,
            "name": "Weather",
            "icon": "cloud",
            "aliases": ["Core Services", "Weather Service"]
        },
        {
            "id": "aiAssistant",
            "name": "AI Assistant",
            "icon": "neurology",
            "aliases": ["Core Services", "Gemini", "AI", "System prompt", "Tokens", "Usage", "Context", "Memory", "Formatting", "Thinking", "Cost", "Privacy"]
        },
        {
            "id": "tasksAccounts",
            "name": "Accounts & Backup",
            "icon": "checklist",
            "aliases": ["Core Services", "Tasks & Accounts", "TickTick", "Google Tasks", "Google Tasks API", "Tasks", "Accounts", "Google Drive", "Backup", "Cloud backup", "rclone", "Settings backup", "Restore", "Restore settings", "Export settings", "Import settings", "Zip"]
        },
        {
            "id": "soundAlerts",
            "name": "Sound & Alerts",
            "icon": "volume_up",
            "aliases": ["Core Services", "Audio Controls", "Earbang protection", "Interactive Alerts", "Battery sound", "Pomodoro sound"]
        },
        {
            "id": "power",
            "name": "Power & Battery",
            "icon": "battery_android_full",
            "aliases": ["Core Services", "Suspend", "Fan curve", "Fans", "Fan control", "Temperature",
                "Thermals", "Turbo boost", "TCC offset", "Throttling", "Power mode", "Power profile",
                "Power saver", "Performance", "Keep awake", "Battery history", "Battery usage by app",
                "Keyboard backlight", "Low battery", "Critical battery", "Battery warning", "Automatic suspend",
                "Charge limit", "Charge threshold", "Conservation mode", "Battery care", "Charge to 80%", "Battery full notification", "Battery health"]
        },
        {
            "id": "usageStats",
            // Folded into Apps & Overlays as an app card (2026-11-07)
            "movedTo": "overlays",
            "hidden": true,
            "searchable": false,
            "name": "App Usage",
            "icon": "bar_chart",
            "aliases": ["Usage stats", "Screen time", "App usage", "Digital wellbeing", "Energy per app", "RAPL", "History retention", "Sampler"]
        },
        {
            "id": "network",
            "name": "Network",
            "icon": "wifi",
            "aliases": ["Wi-Fi", "WiFi", "Wireless", "Bluetooth", "Pairing", "Hotspot", "Tethering", "Access point", "Ethernet", "Wired", "802.1X", "Enterprise Wi-Fi", "Hidden network", "NetworkManager", "IP address", "DNS"]
        },
        {
            "id": "devicesPhone",
            "name": "Devices & Phone",
            "icon": "smartphone",
            "aliases": ["Core Services", "Bluetooth Device Images", "LocalSend", "Phone", "KDE Connect", "File Sharing", "Share files", "ii tools", "ii link", "Companion app", "Pair phone", "Remote control", "Live updates"]
        },
        {
            "id": "iiTools",
            "movedTo": "devicesPhone",
            "hidden": true,
            "searchable": false,
            "name": "ii tools",
            "icon": "phonelink",
            "aliases": ["Android", "Phone app", "Companion app", "Pair phone", "Remote control", "Live updates", "ii link"]
        },
        {
            "id": "privacy",
            "name": "Privacy & Content",
            "icon": "policy",
            "aliases": ["Core Services", "Work Safety", "Hide clipboard images", "Hide suspect wallpapers", "Hiding Suspects"]
        },
        {
            "id": "lockScreen",
            "name": "Lock Screen",
            "icon": "lock",
            "aliases": ["Lock screen layout", "Neural Expressive", "Fingerprint", "Biometrics", "fprintd", "Fingerprint reader", "Lock blur", "Vignette", "Color wash", "Desaturate"]
        },
        {
            "id": "about",
            "name": "About & Updates",
            "icon": "info",
            "aliases": []
        },
        {
            "id": "profile",
            "name": "User Profile",
            "icon": "account_circle",
            "aliases": ["Profile", "Avatar Appearance", "Sidebar header", "Right Sidebar Banner"],
            "hidden": true
        },
        {
            "id": "clipboard",
            "name": "Clipboard",
            "icon": "content_paste",
            "aliases": ["Clipboard History Search", "Clipboard"],
            "hidden": true
        },
        {
            "id": "search",
            "name": "Search Results",
            "icon": "search",
            "aliases": [],
            "hidden": true,
            "searchable": false
        }
    ]
    /// Whether a page applies to the running panel family. Pages without a `families`
    /// field apply everywhere, which is the overwhelming majority.
    function availableForFamily(page, family) {
        if (!page || !page.families)
            return true;
        return page.families.indexOf(family ?? "ii") !== -1;
    }

    readonly property var groups: [
        {
            "id": "lookAndFeel",
            "name": "Look & Feel",
            "pageIds": ["colors", "bar", "interfaceFonts", "presets"]
        },
        {
            "id": "modules",
            "name": "Modules",
            "pageIds": ["tablet", "sidebars", "dock", "dynamicIsland", "overlays"]
        },
        {
            "id": "desktopWindows",
            "name": "Desktop & Windows",
            "pageIds": ["wallpaper", "workspaces", "overview", "windows", "tiling", "lockScreen", "widgets"]
        },
        {
            "id": "tools",
            "name": "Tools",
            "pageIds": ["launcher", "dictation", "screenCapture", "notifications", "cheatSheet"]
        },
        {
            "id": "servicesIntegrations",
            "name": "Services & Integrations",
            "pageIds": ["mediaMusic", "languageTime", "apis", "aiAssistant", "tasksAccounts", "devicesPhone"]
        },
        {
            "id": "system",
            "name": "System",
            "pageIds": ["displays", "hyprland", "startup", "network", "soundAlerts", "touchGestures", "power", "privacy", "about"]
        }
    ]

    function pageIndexById(id) {
        for (let i = 0; i < pages.length; i++) {
            if (pages[i].id === id)
                return i;
        }
        return -1;
    }

    function pageById(id) {
        const i = pageIndexById(id);
        return i >= 0 ? pages[i] : null;
    }
}
