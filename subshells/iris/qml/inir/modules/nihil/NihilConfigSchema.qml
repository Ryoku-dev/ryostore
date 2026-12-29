import QtQuick
import Quickshell.Io

// NiHiL's part of the shell config (`nihil.*`). `look` is the material; the rest is the desktop's structure.
JsonObject {
    // "custom" once anything is changed by hand; otherwise the profile last applied.
    property string profile: "vertical"
    // The factory look a file was moved to (ConfigMigrations.js).
    property int factoryLook: 1

    property JsonObject look: JsonObject {
        // NiHiL's scheme: "dark", "light" or "auto" (follow the system palette).
        property string scheme: "dark"
        // "white", "blue", "green", "orange", "yellow", "wallpaper" or "custom".
        property string accent: "white"
        property string customAccent: "#9CCBF2" // literal: initial editable accent seed
        // "smoke", "frost", "fluted" or "prism".
        property string material: "smoke"
        property real wallpaperFrost: 0.16
        property bool illustratedEmptyStates: false
        property bool materialForApps: true
        property bool livePreview: true
        // Width of each rib of fluted glass.
        property int ribWidth: 14
        property real glass: 0.62
        property real tint: 0
        property real shadow: 1
        property bool blur: true
        property real grain: 0.25
        property real edgeLight: 1
        // Glow along the glass edge, strongest where the light falls.
        property real edgeGlow: 1
        property real corners: 1
        property real scale: 1
        // Multiplies every animation; 0 turns movement off.
        property real motion: 1
        // Body text: "geist" or "system".
        property string font: "geist"
        // Titles: "geist" or "system".
        property string titleFont: "geist"
    }
    // What draws every desktop widget that keeps "auto": NiHiL's faces ("nihil"), iRiS's ("iris", "prism"), each
    // widget's own style ("material"), "instrument" or "readout".
    property JsonObject widgets: JsonObject {
        property string design: "nihil"
        // What NiHiL's faces stand on: "glass", "tinted" (glass with the accent's colour), "solid" or "clear" (none).
        property string material: "glass"
        // "default" (the palette's glass), "light" or "dark", as the dock's.
        property string tone: "default"
        // The glass's texture: "shell", the four original finishes, or "glass", "liquid", "blur".
        property string texture: "shell"
        property real opacity: 0.62
        // How much the glass frosts the wallpaper under it, 0 for none.
        property real blur: 1
        property int radius: 18
    }
    // The pattern the overview can stand on: 0 beam, 1 streaks, 2 haze, 3 plain.
    property JsonObject backdrop: JsonObject {
        property int pattern: 0
        property real variation: 0.37
        property real glow: 1
    }
    // The bar: the column (or row) of glass along one edge that holds everything at hand.
    property JsonObject panel: JsonObject {
        // "left", "right", "top" or "bottom".
        property string position: "left"
        // "float" stands clear of the edge with round ends; "edge" lies flush against it.
        property string style: "float"
        property int thickness: 52
        // Space between the floating bar and the screen's edge.
        property int margin: 10
        // "always", "desktop" (while no window is open on the workspace, and in the overview), "overview" or "hidden".
        property string visibility: "always"
        // In the overview: "same" keeps the glass, "transparent" drops it.
        property string overviewStyle: "same"
        property bool transparent: false
        property int vignette: 0
        property string clickAction: "none"
        property bool unread: true
        property JsonObject icons: JsonObject {
            property string logo: ""
            property string media: ""
            property string focus: ""
            property string calculator: ""
            property string clipboard: ""
            property string wallpapers: ""
            property string weather: ""
            property string notifications: ""
            property string status: ""
            property string clock: ""
            property string power: ""
        }
        property list<string> screenList: []
        // Where each part stands: "start", "centerLeft", "center", "centerRight", "end" or "off".
        property JsonObject parts: JsonObject {
            property string logo: "start"
            property string weather: "off"
            property string notifications: "off"
            property string spacer: "off"
            property string spacer2: "off"
            property string focus: "off"
            property string calculator: "off"
            property string clipboard: "off"
            property string wallpapers: "off"
            property string workspaces: "start"
            property string windows: "start"
            property string media: "center"
            property string tray: "end"
            property string update: "end"
            property string status: "end"
            property string clock: "end"
            property string power: "end"
        }
        property list<string> order: ["logo", "workspaces", "windows", "media", "focus", "calculator", "clipboard", "wallpapers", "tray", "update", "status", "clock", "power", "weather", "notifications", "spacer", "spacer2"]
        // "dots" or "numbers".
        property string workspaceStyle: "dots"
        // The open windows of the workspace, at most this many; fewer when the bar has no room.
        property int windowsMax: 8
        // Tray icons on the bar; the rest wait behind one key.
        property int trayMax: 6
        // The date beside the time on a horizontal bar.
        property bool date: true
    }
    // The dashboard: the one pane beside the bar that holds every page.
    property JsonObject dashboard: JsonObject {
        property string presentation: "dashboard"
        // "full" names each page; "icons" keeps only their marks; "top" uses tabs.
        property string sidebar: "full"
        // Along the bar: "start", "center" or "end". Individual panels still follow their key.
        property string alignment: "center"
        // How much the desktop dims behind it.
        property real dim: 0.22
        // Its size in pixels at interface size 1, kept within the screen.
        property int width: 960
        property int height: 600
    }
    property JsonObject modules: JsonObject {
        // Turn a whole surface off.
        property bool panel: true
        property bool dash: true
        // The dash on the desktop, outside the overview.
        property bool dock: true
        property bool thumbnails: true
        property bool search: true
        property bool appGrid: true
        property bool switcher: true
        property bool hotCorner: true
        property bool osd: true
        property bool notifications: true
        // Pages of the dashboard.
        property bool media: true
        property bool focus: true
        property bool calculator: true
    }
    property JsonObject calculator: JsonObject {
        // What was worked out, newest first: [{ of, is }]
        property var tape: []
    }
    // The overview is the compositor's own (Niri's or Umbriel's): it moves the live windows. NiHiL dresses it with the
    // search line, the dash, the workspace list and what stands behind it.
    property JsonObject overview: JsonObject {
        // Behind the compositor's overview: "wallpaper" (blurred), "pattern" or "off".
        property string backdrop: "wallpaper"
        property real backdropWallpaper: 0.6
        // "desktop", "overview" or "apps": where the session starts.
        property string startup: "desktop"
        // "default" steps back one view at a time, "close" leaves the overview at once.
        property string escapeKey: "default"
        // "position" (as laid out), "recent" (last used first) or "stable" (oldest first).
        property string sortWindows: "position"
        // How matches are marked in results: "bold", "underline" or "none".
        property string highlight: "bold"
        // What `inir nihil superKey` does on one press and on two: "none", "follow" (open or close the overview),
        // "windows", "apps", "searchWindows" or "recentFiles".
        property string superKey: "follow"
        property string superKeyDouble: "apps"
        // "none", "topLeft", "topRight", "bottomLeft", "bottomRight", "topEdge" or "bottomEdge".
        property string hotCorner: "topLeft"
        // "none", "windows", "apps" or "searchWindows".
        property string hotCornerAction: "windows"
        // Also works over a fullscreen window.
        property bool hotCornerFullscreen: false
        // A ripple of light where the corner was hit.
        property bool hotCornerRipples: true
        // Page Up and Page Down switch workspaces.
        property bool pageShortcuts: true
    }
    property JsonObject dash: JsonObject {
        // "left", "right", "top", "bottom" or "hidden".
        property string position: "left"
        // Pixels; 0 fits the icons to the room there is.
        property int iconSize: 48
        // "start", "end" or "hidden".
        property string showApps: "end"
        property bool runningDots: true
        // "dot" or "line".
        property string runningStyle: "dot"
        // "default" (the palette's glass), "light" or "dark".
        property string tone: "default"
        property real opacity: 0.2
        property int radius: 20
        property bool isolateWorkspace: false
        // "activate", "workspaceFirst" (go to its workspace), "newWindow" or "preferCurrent" (a window here, if any).
        property string click: "activate"
        // "none", "workspace", "cycleWindows" (the app's windows here) or "cycleWindowsAll" (on every workspace).
        property string scroll: "cycleWindowsAll"
        // What the right-click menu offers.
        property bool menuForceQuit: true
        property bool menuCloseOnWorkspace: true
        property bool menuMoveApp: true
        property bool menuThumbnail: true
    }
    // The desktop dock wears the dash's apps, icons, clicks and menu.
    property JsonObject dock: JsonObject {
        // "bottom", "left" or "right".
        property string position: "bottom"
        // "always" (keeps its room), "desktop" (on an empty workspace and at the pointer) or "hover" (at the pointer).
        property string visibility: "desktop"
        // Pixels from the screen's edge.
        property int margin: 8
        // "float", "attached" (on the edge, only its inner corners round) or "panel" (the whole side).
        property string style: "float"
        // Its own size and glass, apart from the overview's dash.
        property int iconSize: 36
        property string tone: "default"
        property real opacity: 0.6
        property int radius: 22
        // How much icons swell under the pointer, 0 for not at all.
        property real magnify: 0.18
        // Pictures of an app's windows when the pointer rests on its icon.
        property bool previews: true
        property int previewDelay: 420
        // A click on the app already in front sends its window away.
        property bool clickMinimizes: true
        // The key to the app grid at its end.
        property bool appGrid: true
        property list<string> screenList: []
    }
    property JsonObject search: JsonObject {
        property bool showEntry: true
        property real width: 1
        property int maxRows: 8
        // A sum written in the search is worked out.
        property bool sums: true
    }
    property JsonObject switcher: JsonObject {
        // "off", "all" (every screen) or "current" (the focused one).
        property string popup: "current"
        // "all" draws every workspace, "active" only the one reached.
        property string popupScope: "all"
        // "default" springs between workspaces, "static" jumps.
        property string mode: "default"
        // How the popup arrives: "default", "none", "left", "right", "up" or "down".
        property string animation: "default"
        // Going past the last workspace comes back to the first.
        property bool wrap: false
        // Leaves the empty last workspace out of the cycle.
        property bool ignoreLast: false
        property real horizontal: 0.5
        property real vertical: 0.95
        property int timeout: 900
    }
    property JsonObject motion: JsonObject {
        // Multiplies how long every animation lasts: under 1 is faster.
        property real speed: 1
        // How panes open: "rise", "unfold" (out of the bar), "fade" or "none".
        property string open: "rise"
    }
    property JsonObject attention: JsonObject {
        // A window asking for attention: "show" (notify), "hide" (nothing) or "focus" (take it there).
        property string mode: "show"
        // Notify only for apps pinned on the dash.
        property bool favoritesNotify: false
    }
    // Profiles saved over the four presets: { id: { "dash.position": value, ... } }.
    property var savedProfiles: ({})
    property JsonObject apps: JsonObject {
        // "grid" is pages of icons and folders; "list" is every app in rows, the most used first.
        property string view: "grid"
        // "vertical" turns pages up and down, as the compositor stacks workspaces; "horizontal" turns them sideways.
        property string orientation: "vertical"
        // -1 fits the page; otherwise pixels, 32 to 256.
        property int iconSize: -1
        // 0 fits the page.
        property int columns: 0
        property int rows: 0
        property int spacing: 20
        property bool center: false
        // "custom", "name", "foldersFirst", "foldersLast" or "usage" (usage shows no folders).
        property string order: "custom"
        // "all", "favoritesFirst", "noFavorites", "noRunning" or "noFavoritesNoRunning".
        property string content: "noFavorites"
        // "ellipsized" (the selected one expands), "expanded" or "hidden" (only the selected one shows).
        property string names: "ellipsized"
        // A place emptied by hand stays empty instead of pulling the next apps forward.
        property bool incompletePages: false
        property bool rememberPage: false
        property int lastPage: 0
        property bool pageArrows: true
        property bool pageIndicators: true
        // Mark launchers that come from Flatpak, Snap or an AppImage.
        property bool packageBadge: true
        // "default", "none", "left", "right", "up" or "down".
        property string animation: "default"
        // Lighter drawing for slow machines: no icon shadows, no page fade.
        property bool performance: false
        // Desktop ids in the order they were arranged by hand.
        property list<string> customOrder: []
        // [{ id, name, apps: [desktop ids] }]
        property list<var> folders: []
        // Times opened, from before every launcher shared one count: AppSearch takes it over.
        property var usage: ({})
    }
    property JsonObject folders: JsonObject {
        // "custom", "name" or "usage".
        property string order: "custom"
        property int iconSize: -1
        property int columns: 0
        property int rows: 0
        property int spacing: 12
        property bool center: true
        // 2: a 2x2 preview; 3: 3x3 from five apps; 4: 3x3 from nine apps.
        property int previewGrid: 2
        // The icons in a folder's preview open their apps directly.
        property bool activePreview: false
        // "hidden", "click" or "doubleClick".
        property string removeButton: "click"
        property bool closeButton: true
    }
    property JsonObject results: JsonObject {
        // "view" lists results, "filter" narrows the app grid in place.
        property string appsMode: "view"
        property bool fuzzy: false
        property bool includeSettings: true
        property bool includeWindows: true
        // Where open windows rank: "first" or "last".
        property string windowsOrder: "last"
        property int iconSize: 0
        // "default", "switch" (jump to the window's workspace) or "bring" (move it here).
        property string activateSettings: "switch"
    }
    property JsonObject lock: JsonObject {
        property bool blur: true
        property int blurRadius: 64
        property real dim: 0.26
        property bool showDate: true
        property bool showBattery: true
    }
    property JsonObject osd: JsonObject {
        // "off", "topLeft", "top", "topRight", "center", "bottomLeft", "bottom" or "bottomRight".
        property string position: "bottom"
        property int holdMs: 1400
    }
    property JsonObject notifications: JsonObject {
        // "topLeft", "top", "topRight", "bottomLeft", "bottom" or "bottomRight".
        property string position: "top"
        property int maxVisible: 4
    }
    property JsonObject settings: JsonObject {
        // Settings opens over the desktop, inside the shell, instead of in its own window.
        property bool overlay: false
        property string density: "comfortable"
        property int sidebarWidth: 268
    }
}
