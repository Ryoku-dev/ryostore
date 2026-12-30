.pragma library
.import "../bar/BarParts.js" as Parts
.import "../../common/models/SharedOptions.js" as Shared
.import "../../../services/ryoku/HiddenSettings.js" as Hidden

// Every option NiHiL offers, page by page. Settings draws its rows from this list and nothing else, so an option exists
// for people the moment it is written here. Keys are relative to `nihil.`.

function toggle(key, label, note) {
    return { type: "switch", key: key, label: label, note: note || "" }
}

function choice(key, label, options, note) {
    return { type: "choice", key: key, label: label, note: note || "",
             options: options.map(function (option) { return { value: option[0], label: option[1] } }) }
}

// `unit`: "percent", "px", "ms", "times" or "". `extra` may hold `fit` (the value that means automatic) and `fitLabel`.
function level(key, label, from, to, step, unit, note, extra) {
    var row = { type: "level", key: key, label: label, note: note || "", from: from, to: to, step: step, unit: unit || "" }
    if (extra) {
        row.fit = extra.fit
        row.fitLabel = extra.fitLabel
    }
    return row
}

// A choice of looks drawn as what each one gives (DrawnChoices' `art`).
function drawn(draw, row) {
    row.draw = draw
    return row
}

// A setting of the compositor itself (a row of CompositorSettingRows), written to Niri's or Umbriel's own config.
function compositor(comp, key, label, kind, note, range) {
    var row = { type: "compositor", comp: comp, key: key, label: label, note: note || "", kind: kind, options: [] }
    if (range) {
        row.from = range[0]; row.to = range[1]; row.step = range[2]; row.unit = range[3] || ""
    }
    return row
}

// A row that only means something while `condition` holds (see the view's `shown`); one more joins with " & ".
function when(row, condition) {
    row.when = row.when ? row.when + " & " + condition : condition
    return row
}

function screens(key, label, note) {
    return { type: "screens", key: key, label: label, note: note || "" }
}

// A setting of the shell itself, kept at its full path in the config (not under `nihil.`); `fallback` is how iNiR
// ships it. `more` may hold `note`, `options` as [value, label] pairs, `from`, `to`, `step`, `unit`, `fit`/`fitLabel`,
// `placeholder`, `source` (choices read live: "languages", "iconThemes", "screens", "families") and `when` (a path that
// must be on, "!path" off, or "path=value").
function system(path, label, kind, fallback, more) {
    var row = { type: kind, base: true, key: path, label: label, note: "", fallback: fallback, options: [] }
    for (var name in (more || {}))
        row[name] = more[name]
    row.options = row.options.map(function (option) { return { value: option[0], label: option[1] } })
    return row
}

// One thing to do instead of a value: `act` names it for Settings (see NihilSettingsApp.act).
function action(act, label, note, button) {
    return { type: "action", act: act, label: label, note: note || "", button: button }
}

// A whole group of the compositor's own settings (CompositorSettingRows), as Niri or Umbriel can do them right now.
function compositorGroup(title, group) {
    return { title: title, group: group, rows: [] }
}

var idleTimes = [[0, "Never"], [60, "1 min"], [120, "2 min"], [300, "5 min"], [600, "10 min"], [900, "15 min"],
                 [1800, "30 min"], [3600, "1 hour"]]

var fitted = { fit: 0, fitLabel: "Fit" }
var fittedLow = { fit: -1, fitLabel: "Fit" }
var hiddenAtZero = { fit: 0, fitLabel: "Hidden" }

var edges = [["left", "Left"], ["right", "Right"], ["top", "Top"], ["bottom", "Bottom"], ["hidden", "Hidden"]]
var arrivals = [["default", "Default"], ["none", "None"], ["left", "From the left"], ["right", "From the right"],
                ["up", "From above"], ["down", "From below"]]
var corners = [["topLeft", "Top left"], ["top", "Top"], ["topRight", "Top right"], ["bottomLeft", "Bottom left"],
               ["bottom", "Bottom"], ["bottomRight", "Bottom right"]]
var superActions = [["none", "Nothing"], ["follow", "Open or close the overview"], ["windows", "Windows"], ["apps", "App grid"],
                    ["searchWindows", "Search windows"], ["recentFiles", "Recent files"]]

var pages = [
    {
        id: "home", summary: "Your desktop at a glance", title: "Home", glyph: "home", view: "home"
    },
    {
        id: "profiles", summary: "Start from a whole desktop layout", title: "Profiles", glyph: "layout", view: "profiles"
    },
    {
        id: "appearance", summary: "Colour, glass, shape and type", title: "Appearance", glyph: "palette",
        sections: [
            { title: "Colour", rows: [
                choice("look.scheme", "Scheme", [["dark", "Dark"], ["light", "Light"], ["auto", "Automatic"]]),
                choice("look.accent", "Accent", [["white", "White"], ["blue", "Blue"], ["green", "Green"], ["orange", "Orange"], ["yellow", "Yellow"], ["wallpaper", "From the wallpaper"], ["custom", "Custom"]], "Colours the active page, workspace and button"),
                { type: "color", key: "look.customAccent", label: "Custom", note: "" }
            ] },
            { title: "Glass", rows: [
                drawn("glass", choice("look.material", "Material", [["smoke", "Smoked"], ["frost", "Frosted"], ["fluted", "Fluted"], ["prism", "Prism"], ["glass", "Glass"], ["liquid", "Liquid"], ["blur", "Compositor blur"]])),
                when(level("look.ribWidth", "Rib width", 6, 32, 1, "px"), "nihil.look.material=fluted"),
                when(level("look.wallpaperFrost", "Frost", 0, 1, 0.01, "percent"), "nihil.look.material=glass"),
                when(system("appearance.liquid.blur", "Blur", "level", 13, { from: 0, to: 64, step: 1, unit: "px" }), "nihil.look.material=liquid"),
                when(system("appearance.liquid.bevel", "Liquid rim bevel", "level", 64, { from: 4, to: 160, step: 4, unit: "px" }), "nihil.look.material=liquid"),
                when(system("appearance.liquid.depth", "Refraction depth", "level", 210, { from: 0, to: 400, step: 10, unit: "px" }), "nihil.look.material=liquid"),
                when(system("appearance.liquid.ior", "Refractive index", "level", 152, { from: 100, to: 250, step: 2 }), "nihil.look.material=liquid"),
                when(system("appearance.liquid.dispersion", "Chromatic dispersion", "level", 40, { from: 0, to: 100, step: 5 }), "nihil.look.material=liquid"),
                when(system("appearance.liquid.bulge", "Lens dome", "level", 5, { from: 0, to: 20, step: 1 }), "nihil.look.material=liquid"),
                when(system("appearance.liquid.adapt", "Adaptive tint", "level", 35, { from: 0, to: 100, step: 5 }), "nihil.look.material=liquid"),
                level("look.glass", "Opacity", 0, 1, 0.01, "percent"),
                level("look.tint", "Tint", 0, 1, 0.01, "percent"),
                level("look.shadow", "Shadow", 0, 1, 0.01, "percent"),
                toggle("look.blur", "Blur what is behind"),
                level("look.grain", "Grain", 0, 1, 0.01, "percent"),
                level("look.edgeLight", "Edge light", 0, 1, 0.01, "percent"),
                level("look.edgeGlow", "Edge glow", 0, 1, 0.01, "percent")
            ] },
            { title: "Shape and type", rows: [
                level("look.corners", "Roundness", 0, 2, 0.05, "times"),
                level("look.scale", "Interface size", 0.75, 1.5, 0.01, "times"),
                choice("look.titleFont", "Titles", [["geist", "Geist"], ["system", "System"]]),
                choice("look.font", "Text", [["geist", "Geist"], ["system", "System"]])
            ] },
            { title: "Motion", rows: [
                choice("motion.open", "How panes open", [["rise", "Rise"], ["unfold", "Unfold"], ["fade", "Fade"], ["none", "At once"]], "The dashboard, menus and popups"),
                level("look.motion", "Amount of movement", 0, 2, 0.05, "times", "At zero nothing animates"),
                level("motion.speed", "Animation length", 0.25, 3, 0.05, "times", "Under one is faster")
            ] },
            { title: "Glyph effect", rows: [
                toggle("look.illustratedEmptyStates", "Illustrated empty states"),
                system("appearance.imageDust", "Glyphs under the pointer", "switch", false, { note: "Pictures and covers come apart into glyphs where you point." }),
                when(drawn("hand", system("appearance.glyph.hand", "Made of", "choice", "auto", { options: [["auto", "Automatic"], ["type", "Letters"], ["dash", "Dashes"], ["coin", "Discs"], ["tile", "Tiles"], ["dust", "Dust"]] })), "appearance.imageDust"),
                when(system("appearance.glyph.reach", "Reach", "level", 1, { from: 0.4, to: 1.6, step: 0.1, unit: "times" }), "appearance.imageDust")
            ] }
        ]
    },
    {
        id: "bar", summary: "Where the bar sits and what it holds", title: "Bar", glyph: "bar",
        sections: [
            { title: "Bar", module: "modules.panel", rows: [
                toggle("panel.transparent", "Transparent shell"),
                level("panel.vignette", "Screen vignette", 0, 85, 5, "%"),
                choice("panel.position", "Edge", [["left", "Left"], ["right", "Right"], ["top", "Top"], ["bottom", "Bottom"]]),
                choice("panel.style", "Style", [["float", "Floating"], ["islands", "Islands"], ["edge", "Attached"]]),
                level("panel.thickness", "Thickness", 40, 72, 1, "px"),
                when(level("panel.margin", "Space from the edge", 0, 32, 1, "px"), "nihil.panel.style!=edge"),
                choice("panel.visibility", "Shown", [["always", "Always"], ["desktop", "On an empty desktop"],
                                                     ["overview", "In the overview"], ["hidden", "Never"]]),
                when(choice("panel.overviewStyle", "In the overview", [["same", "Keep the glass"], ["transparent", "Transparent"]]), "nihil.panel.visibility!=hidden"),
                screens("panel.screenList", "Screens", "With none marked it shows on all of them")
            ] },
            { title: "On the bar", module: "modules.panel", rows: [
                choice("dashboard.presentation", "Panel mode", [["dashboard", "Dashboard"], ["individual", "Individual panels"]])
            ] },
            { title: "Placement", module: "modules.panel", rows: [
                { type: "arrange", key: "panel.order", label: "What the bar holds", note: "Drag a part where it goes on the bar, or hide it",
                  keys: Parts.ids.map(function (id) { return "panel.parts." + id }).concat(["panel.order"]),
                  keywords: Parts.list.map(function (part) { return part.label }) }
            ] },
            { title: "Behaviour", module: "modules.panel", rows: [
                choice("panel.clickAction", "Bar click", [["none", "Default"], ["focus", "Focus"], ["today", "Today"], ["split", "Both sides"]]),
                toggle("panel.unread", "Unread indicator"),
                when(choice("panel.workspaceStyle", "Workspaces as", [["dots", "Dots"], ["numbers", "Numbers"]]), "nihil.panel.parts.workspaces!=off"),
                when(level("panel.windowsMax", "Windows shown", 1, 16, 1, "", "Fewer when the bar has no room"), "nihil.panel.parts.windows!=off"),
                when(level("panel.trayMax", "Tray icons shown", 1, 16, 1, "", "The rest wait behind one key"), "nihil.panel.parts.tray!=off"),
                when(toggle("panel.date", "Date beside the time", "On a horizontal bar"), "nihil.panel.parts.clock!=off")
            ] },
            { title: "Module icons", module: "modules.panel", rows: [
                ["panel.icons.logo", "logo"], ["panel.icons.media", "media"],
                ["panel.icons.focus", "focus"], ["panel.icons.calculator", "calculator"], ["panel.icons.clipboard", "clipboard"],
                ["panel.icons.wallpapers", "wallpapers"], ["panel.icons.weather", "weather"],
                ["panel.icons.notifications", "notifications"], ["panel.icons.status", "status"],
                ["panel.icons.clock", "clock"], ["panel.icons.power", "power"]
            ].map(function (entry) {
                return choice(entry[0], Parts.find(entry[1]).label, [["", "Default"], ["distro", "Distribution logo"],
                    ["apps", "Apps"], ["star", "Star"], ["heart", "Heart"], ["moon", "Moon"], ["sun", "Sun"],
                    ["calendar", "Calendar"], ["bell", "Notifications"], ["tune", "Control"], ["power", "Power"]])
            }) }
        ]
    },
    {
        id: "overview", summary: "How you see and reach every window", title: "Overview", glyph: "overview",
        sections: [
            { title: "Behind the overview", rows: [
                choice("overview.backdrop", "Background", [["wallpaper", "Blurred wallpaper"], ["pattern", "Pattern"], ["off", "Plain"]]),
                when(level("overview.backdropWallpaper", "Wallpaper strength", 0, 1, 0.01, "percent"), "nihil.overview.backdrop=wallpaper"),
                when(drawn("pattern", choice("backdrop.pattern", "Pattern", [[0, "Beam"], [1, "Streaks"], [2, "Haze"], [3, "Plain"]])), "nihil.overview.backdrop=pattern"),
                when(level("backdrop.variation", "Variation", 0, 1, 0.01), "nihil.overview.backdrop=pattern"),
                when(level("backdrop.glow", "Glow", 0, 2, 0.05, "times"), "nihil.overview.backdrop=pattern"),
                compositor("layout", "overview.zoom", "Workspace size", "range", "How big the compositor draws each workspace", [0.2, 0.75, 0.05, "percent"]),
                compositor("glass", "overview", "Blur behind the overview", "switch")
            ] },
            { title: "Keys", rows: [
                choice("overview.startup", "When the session starts", [["desktop", "Desktop"], ["overview", "Overview"], ["apps", "App grid"]]),
                choice("overview.escapeKey", "Escape", [["default", "One view back"], ["close", "Close at once"]]),
                choice("overview.sortWindows", "Tab walks the windows", [["position", "As laid out"], ["recent", "Last used first"], ["stable", "Oldest first"]]),
                toggle("overview.pageShortcuts", "Page keys switch workspaces")
            ] },
            { title: "Search", module: "modules.search", rows: [
                toggle("search.showEntry", "Search line over the workspaces"),
                when(level("search.width", "Width", 0.5, 2, 0.05, "times"), "nihil.search.showEntry"),
                level("search.maxRows", "Rows for each kind of result", 1, 20, 1),
                toggle("search.sums", "Work out sums", "Sums, units and currencies"),
                choice("overview.highlight", "Matches in results", [["bold", "Bold"], ["underline", "Underlined"], ["none", "Unmarked"]])
            ] },
            { title: "Super key", rows: [
                choice("overview.superKey", "One press", superActions),
                choice("overview.superKeyDouble", "Two presses", superActions)
            ] },
            { title: "Hot corner", module: "modules.hotCorner", rows: [
                choice("overview.hotCorner", "Place", [["none", "Off"], ["topLeft", "Top left"], ["topRight", "Top right"], ["bottomLeft", "Bottom left"],
                                                       ["bottomRight", "Bottom right"], ["topEdge", "Top edge"], ["bottomEdge", "Bottom edge"]]),
                when(choice("overview.hotCornerAction", "Opens", [["none", "Nothing"], ["windows", "Windows"], ["apps", "App grid"], ["searchWindows", "Search windows"]]), "nihil.overview.hotCorner!=none"),
                when(toggle("overview.hotCornerFullscreen", "Works over a fullscreen window"), "nihil.overview.hotCorner!=none"),
                when(toggle("overview.hotCornerRipples", "Ripple of light where it is hit"), "nihil.overview.hotCorner!=none")
            ] }
        ]
    },
    {
        id: "workspaces", summary: "The list beside the overview and the switcher", title: "Workspaces", glyph: "layers",
        sections: [
            { title: "Workspace list", rows: [
                toggle("modules.thumbnails", "Workspace list in the overview", "What lives on each workspace, opposite the dash")
            ] },
            { title: "Workspace switcher", module: "modules.switcher", rows: [
                choice("switcher.popup", "Popup", [["off", "Off"], ["current", "Focused screen"], ["all", "Every screen"]]),
                when(choice("switcher.popupScope", "Popup draws", [["all", "Every workspace"], ["active", "Only the one reached"]]), "nihil.switcher.popup!=off"),
                choice("switcher.mode", "Movement", [["default", "Spring"], ["static", "Jump"]]),
                when(choice("switcher.animation", "Popup arrives", arrivals), "nihil.switcher.popup!=off"),
                toggle("switcher.wrap", "Wrap around at the ends"),
                toggle("switcher.ignoreLast", "Skip the empty last workspace"),
                when(level("switcher.horizontal", "Horizontal position", 0, 1, 0.01, "percent"), "nihil.switcher.popup!=off"),
                when(level("switcher.vertical", "Vertical position", 0, 1, 0.01, "percent"), "nihil.switcher.popup!=off"),
                when(level("switcher.timeout", "Stays for", 100, 3000, 50, "ms"), "nihil.switcher.popup!=off")
            ] }
        ]
    },
    {
        id: "dock", summary: "The dash beside the overview and the dock on the desktop", title: "Dash and dock", glyph: "pin",
        sections: [
            { title: "Dash", module: "modules.dash", rows: [
                choice("dash.position", "Position", edges, "On the dock's own edge the dock stays and the dash steps aside"),
                level("dash.iconSize", "Icon size", 16, 96, 1, "px", "", fitted),
                choice("dash.showApps", "App grid key", [["start", "First"], ["end", "Last"], ["hidden", "Hidden"]]),
                toggle("dash.runningDots", "Mark running apps"),
                when(choice("dash.runningStyle", "Running mark", [["dot", "Dot"], ["line", "Line"]]), "nihil.dash.runningDots"),
                choice("dash.tone", "Tone", [["default", "Glass"], ["light", "Light"], ["dark", "Dark"]]),
                level("dash.opacity", "Glass opacity", 0, 1, 0.05, "percent"),
                level("dash.radius", "Corner radius", 0, 48, 1, "px")
            ] },
            { title: "Clicks and menu", module: "modules.dash", rows: [
                choice("dash.click", "Click on an app", [["activate", "Focus or open"], ["workspaceFirst", "Go to its workspace"],
                                                         ["newWindow", "Open a new window"], ["preferCurrent", "Prefer one on this workspace"]]),
                choice("dash.scroll", "Scroll over an app", [["none", "Nothing"], ["workspace", "Switch workspace"], ["cycleWindows", "Its windows here"],
                                                             ["cycleWindowsAll", "Its windows everywhere"]]),
                toggle("dash.isolateWorkspace", "Only apps on this workspace"),
                toggle("dash.menuForceQuit", "Menu offers force quit"),
                toggle("dash.menuCloseOnWorkspace", "Menu offers closing on this workspace"),
                toggle("dash.menuMoveApp", "Menu offers moving the app here"),
                toggle("dash.menuThumbnail", "Menu offers a floating thumbnail")
            ] },
            { title: "Dock", module: "modules.dock", rows: [
                choice("dock.position", "Position", [["bottom", "Bottom"], ["left", "Left"], ["right", "Right"]]),
                choice("dock.visibility", "Shown", [["always", "Always"], ["desktop", "On an empty desktop"],
                                                    ["hover", "Only at the pointer"]],
                       "Away, it comes back when the pointer reaches the edge"),
                choice("dock.style", "Shape", [["float", "Floating"], ["attached", "On the edge"], ["panel", "Whole side"]]),
                level("dock.iconSize", "Icon size", 16, 96, 1, "px"),
                level("dock.magnify", "Swell under the pointer", 0, 1, 0.05, "percent"),
                toggle("dock.previews", "Window previews", "Resting on an icon shows its windows"),
                level("dock.previewDelay", "Hover delay", 0, 1200, 50, "ms"),
                toggle("dock.clickMinimizes", "Click the app in front to hide it"),
                toggle("dock.appGrid", "App grid key"),
                choice("dock.tone", "Tone", [["default", "Glass"], ["light", "Light"], ["dark", "Dark"]]),
                level("dock.opacity", "Glass opacity", 0, 1, 0.05, "percent"),
                when(level("dock.radius", "Corner radius", 0, 48, 1, "px"), "nihil.dock.style!=panel"),
                when(level("dock.margin", "Space from the edge", 0, 48, 1, "px"), "nihil.dock.style!=attached & nihil.dock.style!=panel"),
                screens("dock.screenList", "Screens", "With none marked it shows on all of them")
            ] }
        ]
    },
    {
        id: "apps", summary: "How the app grid is laid out and sorted", title: "App grid", glyph: "apps",
        sections: [
            { title: "The launcher", rows: [
                choice("apps.view", "Opens as", [["grid", "App grid"], ["list", "App list"]])
            ] },
            { title: "Pages", module: "modules.appGrid", rows: [
                choice("apps.orientation", "Pages turn", [["vertical", "Up and down"], ["horizontal", "Sideways"]]),
                toggle("apps.center", "Centre the icons on the page"),
                toggle("apps.pageArrows", "Page arrows"),
                toggle("apps.pageIndicators", "Page indicators"),
                toggle("apps.rememberPage", "Open on the last page used"),
                toggle("apps.incompletePages", "Keep emptied places empty"),
                choice("apps.animation", "Page turn", arrivals),
                toggle("apps.performance", "Lighter drawing for slow machines")
            ] },
            { title: "Icons", module: "modules.appGrid", rows: [
                level("apps.iconSize", "Size", 32, 256, 1, "px", "", fittedLow),
                level("apps.columns", "Columns", 1, 16, 1, "", "", fitted),
                level("apps.rows", "Rows", 1, 12, 1, "", "", fitted),
                level("apps.spacing", "Space between icons", 0, 96, 1, "px"),
                choice("apps.names", "Names", [["ellipsized", "Shortened"], ["expanded", "Whole"], ["hidden", "Only the selected"]]),
                toggle("apps.packageBadge", "Mark Flatpak, Snap and AppImage apps")
            ] },
            { title: "What it holds", module: "modules.appGrid", rows: [
                choice("apps.order", "Order", [["custom", "Arranged by hand"], ["name", "By name"], ["foldersFirst", "Folders first"],
                                               ["foldersLast", "Folders last"], ["usage", "Most used first"]]),
                choice("apps.content", "Apps shown", [["all", "All"], ["favoritesFirst", "Favorites and running first"], ["noFavorites", "Without favorites"],
                                                      ["noRunning", "Without running apps"], ["noFavoritesNoRunning", "Without either"]])
            ] },
            { title: "Folders", module: "modules.appGrid", rows: [
                choice("folders.order", "Order inside", [["custom", "Arranged by hand"], ["name", "By name"], ["usage", "Most used first"]]),
                level("folders.iconSize", "Icon size", 32, 128, 1, "px", "", fittedLow),
                level("folders.columns", "Columns", 1, 8, 1, "", "", fitted),
                level("folders.rows", "Rows", 1, 8, 1, "", "", fitted),
                level("folders.spacing", "Space between icons", 0, 48, 1, "px"),
                toggle("folders.center", "Open in the centre"),
                choice("folders.previewGrid", "Preview", [[2, "Two by two"], [3, "Three by three"], [4, "Four by four"]]),
                toggle("folders.activePreview", "Preview icons open their apps"),
                choice("folders.removeButton", "Remove key", [["hidden", "Hidden"], ["click", "One click"], ["doubleClick", "Two clicks"]]),
                toggle("folders.closeButton", "Close key")
            ] },
            { title: "Search results", rows: [
                choice("results.appsMode", "Results appear", [["view", "As a list"], ["filter", "Narrowing the app grid"]]),
                toggle("results.fuzzy", "Match loosely"),
                toggle("results.includeSettings", "Include system settings"),
                toggle("results.includeWindows", "Include open windows"),
                when(choice("results.windowsOrder", "Open windows rank", [["first", "First"], ["last", "Last"]]), "nihil.results.includeWindows"),
                when(choice("results.activateSettings", "Choosing a window", [["default", "Focus it"], ["switch", "Go to its workspace"], ["bring", "Bring it here"]]), "nihil.results.includeWindows"),
                level("results.iconSize", "Larger rows", 0, 48, 1, "px")
            ] }
        ]
    },
    {
        id: "modules", summary: "Turn each part on or off and shape its panels", title: "Modules", glyph: "extension",
        sections: [
            { title: "Surfaces", rows: [
                toggle("modules.panel", "Panel"),
                toggle("modules.dash", "Dash"),
                toggle("modules.dock", "Dock on the desktop"),
                toggle("modules.thumbnails", "Workspace list"),
                toggle("modules.search", "Search"),
                toggle("modules.appGrid", "App grid"),
                toggle("modules.switcher", "Workspace switcher"),
                toggle("modules.hotCorner", "Hot corner")
            ] },
            { title: "Controls", rows: [
                toggle("modules.osd", "Volume and brightness popup"),
                toggle("modules.notifications", "Notification popups")
            ] },
            { title: "Dashboard", rows: [
                choice("dashboard.sidebar", "Navigation", [["full", "Icons and names"], ["icons", "Icons only"], ["top", "Top tabs"]]),
                choice("dashboard.alignment", "Alignment", [["start", "Start"], ["center", "Center"], ["end", "End"]]),
                level("dashboard.width", "Width", 720, 1600, 10, "px"),
                level("dashboard.height", "Height", 440, 960, 10, "px"),
                level("dashboard.dim", "Dim the desktop behind", 0, 0.6, 0.01, "percent"),
                toggle("modules.media", "Media page"),
                toggle("modules.focus", "Focus page", "Tasks, a timer and a note"),
                toggle("modules.calculator", "Calculator page", "Sums, units and currencies")
            ] },
            { title: "Volume and brightness popup", module: "modules.osd", rows: [
                choice("osd.position", "Position", [["center", "Centre"]].concat(corners)),
                level("osd.holdMs", "Stays for", 400, 5000, 100, "ms")
            ] },
            { title: "Notifications", module: "modules.notifications", rows: [
                choice("notifications.position", "Position", corners),
                level("notifications.maxVisible", "Shown at once", 1, 8, 1)
            ] },
            { title: "Windows asking for attention", rows: [
                choice("attention.mode", "When one asks", [["show", "Notify"], ["focus", "Go to it"], ["hide", "Ignore it"]]),
                when(toggle("attention.favoritesNotify", "Notify only for pinned apps"), "nihil.attention.mode=show")
            ] }
        ]
    },
    {
        id: "widgets", summary: "Edit desktop widgets", title: "Widgets", glyph: "widgets", view: "widgets"
    },
    {
        id: "hub", summary: "Widgets, themes and web apps made by people who use Shima", title: "Hub", glyph: "extension", view: "hub"
    },
    {
        id: "screens", heading: "This computer", summary: "Resolution, refresh, rotation, colour and Night Light", title: "Screens", glyph: "desktop",
        sections: [
            { title: "Screen", screenPicker: true, group: "Screen", rows: [] },
            compositorGroup("Colour", "Colour"),
            compositorGroup("Graphics", "Graphics"),
            { title: "Night Light", rows: [
                system("light.night.automatic", "On a schedule", "switch", false),
                system("light.night.from", "From", "text", "19:00", { when: "light.night.automatic", placeholder: "19:00" }),
                system("light.night.to", "Until", "text", "06:30", { when: "light.night.automatic", placeholder: "06:30" }),
                system("light.night.enabled", "Night Light now", "switch", false, { when: "!light.night.automatic" }),
                system("light.night.colorTemperature", "Warmth", "level", 6000, { from: 2500, to: 6500, step: 100, unit: "K" }),
                system("light.antiFlashbang.enable", "Soften bright flashes", "switch", false,
                       { note: "A white page opening in the dark comes in dimmed" })
            ] },
            { title: "Several screens", rows: [
                system("display.primaryMonitor", "Main screen for the shell", "choice", "", { source: "screens", when: "#screens" })
            ] }
        ]
    },
    {
        id: "windows", summary: "Layout, borders, corners, tabs and motion", title: "Windows", glyph: "windows",
        sections: [
            compositorGroup("Arrangement", "Arrangement"),
            compositorGroup("Layout", "Layout"),
            compositorGroup("Borders", "Borders"),
            compositorGroup("Shape", "Shape"),
            compositorGroup("Tabs", "Tabs"),
            compositorGroup("Title bars", "Title bars"),
            compositorGroup("Glass behind apps", "Glass behind apps"),
            compositorGroup("Movement", "Movement"),
            compositorGroup("Hot corners", "Hot corners"),
            { title: "Closing", rows: [
                system("closeConfirm.enabled", "Confirm before closing windows", "switch", false)
            ] }
        ]
    },
    {
        id: "input", summary: "Keyboard layout, mouse, trackpad and pointer", title: "Keyboard and mouse", glyph: "keyboard",
        sections: [
            compositorGroup("Keyboard", "Keyboard"),
            compositorGroup("Mouse", "Mouse"),
            compositorGroup("Trackpad", "Trackpad"),
            compositorGroup("Pointer", "Pointer"),
            compositorGroup("Tablet", "Tablet"),
            compositorGroup("Touch screen", "Touch screen")
        ]
    },
    {
        id: "commands", summary: "Everything the shell can do, to try and to put on a key", title: "Commands", glyph: "bolt", view: "commands",
        keywords: ["shortcuts", "keybinds", "keys", "record", "ipc", "terminal", "atajos", "comandos"]
    },
    {
        id: "sound", summary: "Do Not Disturb, alerts and ear protection", title: "Sound and alerts", glyph: "bell",
        sections: [
            { title: "Notifications", rows: [
                system("notifications.silent", "Do Not Disturb", "switch", false),
                system("notifications.quietHours.enable", "Quiet hours", "switch", false, { note: "Do Not Disturb by itself, every day" }),
                system("notifications.quietHours.start", "From", "text", "22:00", { when: "notifications.quietHours.enable", placeholder: "22:00" }),
                system("notifications.quietHours.end", "Until", "text", "08:00", { when: "notifications.quietHours.enable", placeholder: "08:00" }),
                system("notifications.ignoreAppTimeout", "Ignore how long apps ask", "switch", false),
                system("notifications.timeoutCritical", "Urgent banners stay", "level", 0,
                       { from: 0, to: 60000, step: 5000, unit: "s", fit: 0, fitLabel: "Until dismissed" }),
                system("notifications.maxPopupLifetime", "Longest a banner stays", "level", 30000,
                       { from: 0, to: 120000, step: 5000, unit: "s", fit: 0, fitLabel: "No limit" })
            ] },
            { title: "Sound pack", rows: [
                system("sounds.pack", "Sound pack", "choice", "orbit", { source: "soundPacks" }),
                action("previewSoundPack", "Preview", "", "Preview"),
                system("sounds.session", "Startup and lock", "switch", false),
                system("sounds.ui", "Interface sounds", "switch", false),
                system("sounds.uiVolume", "Interface volume", "level", 0.6, { from: 0, to: 1, step: 0.05, unit: "percent", when: "sounds.ui" })
            ] },
            { title: "Sounds", rows: [
                system("sounds.notifications", "Play a sound for notifications", "switch", false),
                system("sounds.volume", "Alert volume", "level", 0.5, { from: 0, to: 1, step: 0.05, unit: "percent" }),
                system("sounds.timer", "Timers", "switch", false),
                system("sounds.pomodoro", "Focus sessions", "switch", false),
                system("sounds.battery", "Battery warnings", "switch", false)
            ] },
            { title: "Event sounds", soundEvents: true, rows: [] },
            { title: "Ear protection", rows: [
                system("audio.protection.enable", "Ear protection", "switch", true, { note: "Holds back sudden jumps in volume" }),
                system("audio.protection.maxAllowedIncrease", "Largest jump", "level", 10, { from: 2, to: 50, step: 2, unit: "share", when: "audio.protection.enable" }),
                system("audio.protection.maxAllowed", "Volume limit", "level", 100, { from: 50, to: 154, step: 2, unit: "share", when: "audio.protection.enable" })
            ] }
        ]
    },
    Object.assign({ glyph: "select" }, Shared.captures),
    {
        id: "power", summary: "Battery, sleep, lock and game mode", title: "Power and lock", glyph: "power",
        sections: [
            { title: "Login screen", rows: [
                // Ryoku draws the login screen and keeps its editor.
                system("lock.loginScreen", "Login screen", "choice", "auto", {
                    options: [["auto", "Automatic"], ["classic", "Classic"], ["iris", "Shima"], ["waffle", "Waffle"], ["nihil", "NiHiL"], ["ansi", "ANSi"]],
                    keywords: ["SDDM", "greeter", "login", "boot"],
                    note: "Where you sign in after starting the computer. Automatic wears the look of the family you use."
                }),
                system("lock.loginStyle", "Login style", "choice", "lens", {
                    options: [["cover", "Cover"], ["frame", "Frame"], ["lens", "Lens"]],
                    when: "lock.loginScreen=iris", keywords: ["SDDM", "greeter"]
                })
            ] },
            { title: "Lock screen", rows: [
                system("lock.launchOnStartup", "Lock when the session starts", "switch", false),
                system("lock.security.requirePasswordToPower", "Require password to power off/restart", "switch", false),
                system("lock.security.unlockKeyring", "Unlock the keyring", "switch", true, { note: "Your password also opens the keyring" }),
                system("lock.useHyprlock", "Lock with Hyprlock", "switch", false),
                when(toggle("lock.blur", "Blur the wallpaper"), "!lock.useHyprlock"),
                when(level("lock.blurRadius", "Blur radius", 4, 96, 2, "px"), "!lock.useHyprlock & nihil.lock.blur"),
                when(level("lock.dim", "Dim wallpaper", 0, 1, 0.01, "percent"), "!lock.useHyprlock"),
                when(toggle("lock.showDate", "Show date"), "!lock.useHyprlock"),
                when(toggle("lock.showBattery", "Show the battery"), "!lock.useHyprlock"),
                system("lock.enableAnimation", "Play live wallpapers on the lock screen", "switch", false, { when: "!lock.useHyprlock" })
            ] },
            { title: "Battery", rows: [
                system("battery.low", "Low battery", "level", 20, { from: 5, to: 50, step: 5, unit: "share" }),
                system("battery.critical", "Critical battery", "level", 5, { from: 1, to: 20, step: 1, unit: "share" }),
                system("battery.full", "Charged notice", "choice", 101, { options: [[101, "Never"], [80, "80%"], [90, "90%"], [100, "Full"]] }),
                system("battery.automaticSuspend", "Suspend when almost empty", "switch", false),
                system("battery.suspend", "At", "level", 3, { from: 1, to: 10, step: 1, unit: "share", when: "battery.automaticSuspend" }),
                system("battery.chargeLimit.enable", "Limit charging", "switch", false, { note: "Keeps the battery healthy on a laptop that stays plugged in" }),
                system("battery.chargeLimit.threshold", "Stop at", "level", 80, { from: 50, to: 100, step: 5, unit: "share", when: "battery.chargeLimit.enable" }),
                system("performance.lowPower", "Low power", "switch", false, { note: "Fewer effects and slower updates" })
            ] },
            { title: "When idle", rows: [
                system("idle.restTimeout", "Rest screen after", "choice", 120, { options: idleTimes }),
                system("idle.restMedia", "Show media on the rest screen", "switch", true),
                action("previewRest", "See the rest screen", "", "Preview"),
                system("idle.screenOffTimeout", "Turn the screen off after", "choice", 300, { options: idleTimes }),
                system("idle.lockTimeout", "Lock after", "choice", 600, { options: idleTimes }),
                system("idle.suspendTimeout", "Suspend after", "choice", 0, { options: idleTimes }),
                system("idle.lockBeforeSleep", "Lock before sleeping", "switch", true),
                system("idle.onBattery.enable", "Shorter times on battery", "switch", false),
                system("idle.onBattery.screenOffTimeout", "On battery, screen off after", "choice", 120, { options: idleTimes }),
                system("idle.onBattery.lockTimeout", "On battery, lock after", "choice", 300, { options: idleTimes }),
                system("idle.onBattery.suspendTimeout", "On battery, suspend after", "choice", 600, { options: idleTimes })
            ] },
            { title: "Game mode", rows: [
                system("gameMode.autoDetect", "Turn on for fullscreen apps", "switch", true),
                system("gameMode.disableAnimations", "Stop shell animations", "switch", false),
                system("gameMode.disableEffects", "Stop glass and blur", "switch", false),
                system("gameMode.disableNiriAnimations", "Stop window animations", "switch", false),
                system("gameMode.suppressNotifications", "Hold notifications", "switch", true),
                system("gameMode.disableVisualizers", "Stop audio visualizers", "switch", true),
                system("gameMode.disableReloadToasts", "Hide reload notices", "switch", true)
            ] }
        ]
    },
    {
        id: "wallpaper", summary: "The picture, how it changes and which apps take its colours", title: "Wallpaper and themes", glyph: "image",
        sections: [
            { title: "Wallpaper", rows: [
                action("wallpapers", "Choose a wallpaper", "", "Open"),
                toggle("look.livePreview", "Preview on the desktop"),
                action("nextWallpaper", "Next wallpaper", "From the same folder", "Next"),
                system("wallpapers.directory", "Wallpapers folder", "text", "", { placeholder: "~/Pictures/Wallpapers" }),
                system("background.fillMode", "Scaling", "choice", "fill", { options: [["fill", "Fill"], ["fit", "Fit"], ["stretch", "Stretch"], ["tile", "Tile"]] }),
                system("background.parallax.enable", "Parallax", "switch", false, { when: "background.fillMode=fill", note: "It drifts a little as you change workspace" }),
                system("background.multiMonitor.enable", "A wallpaper per screen", "switch", false, { when: "#screens" })
            ] },
            { title: "From the web", rows: [
                system("wallhaven.enable", "Wallpapers from the web", "switch", true, { keywords: ["online", "download", "live", "wallhaven"] }),
                system("wallhaven.sources", "Sources", "pieces", ["wallhaven", "live"], { when: "wallhaven.enable",
                    note: "The catalogs beside your wallpapers. Live ones are videos.",
                    options: [["wallhaven", "Wallhaven"], ["commons", "Wikimedia Commons"], ["konachan", "Konachan"], ["yandere", "yande.re"],
                              ["live", "MotionBGs"], ["moewalls", "MoeWalls"], ["lw4f", "LiveWallpapers4Free"], ["safebooru", "Safebooru"], ["danbooru", "Danbooru"], ["desktophut", "DesktopHut"], ["sakuga", "Sakugabooru"], ["commonsvideo", "Commons Video"]],
                    keywords: ["online", "provider", "catalog", "motionbgs", "moewalls", "livewallpapers4free", "commons", "konachan", "yandere", "live"] })
            ] },
            { title: "Shuffle", rows: [
                system("background.autoWallpaper.enable", "Shuffle wallpapers", "switch", false),
                system("background.autoWallpaper.intervalMinutes", "Every", "level", 30, { from: 1, to: 240, step: 1, unit: "min", when: "background.autoWallpaper.enable" }),
                system("background.autoWallpaper.folder", "From the folder", "text", "", { placeholder: "~/Pictures/Wallpapers", when: "background.autoWallpaper.enable" }),
                system("background.autoWallpaper.generateColors", "Colours follow", "switch", true, { when: "background.autoWallpaper.enable" })
            ] },
            { title: "Change", rows: [
                system("background.transition.enable", "Animate the change", "switch", true),
                system("background.transition.type", "Style", "choice", "crossfade", { when: "background.transition.enable", options: [
                    ["none", "None"], ["crossfade", "Fade"], ["simple", "Simple"], ["left", "From left"], ["right", "From right"],
                    ["top", "From top"], ["bottom", "From bottom"], ["wipe", "Wipe"], ["wave", "Wave"], ["grow", "Grow"],
                    ["center", "Center"], ["any", "Any"], ["outer", "Outer"], ["random", "Random"], ["circleSelect", "Circle shader"],
                    ["circlePit", "Circle pit"], ["magic", "Magic"], ["Doom", "Doom"], ["Peel", "Peel"], ["transition", "Shader fade"],
                    ["pixelate", "Pixelate"], ["stripes", "Stripes"], ["crt", "CRT"], ["dissolve", "Dissolve"], ["glitch", "Glitch"],
                    ["ripple", "Ripple"], ["shatter", "Shatter"], ["inirMelt", "Shima Melt"], ["inirVeil", "Chromatic Veil"],
                    ["inirFracture", "Glass Fracture"], ["inirInk", "Sumi Wash"], ["inirPrism", "Prism Slices"],
                    ["photoCutout", "Photo Cutout"], ["cropRelay", "Crop Relay"], ["softWarp", "Soft Warp"],
                    ["filmGate", "Film Gate"], ["silkFold", "Silk Fold"], ["glassTide", "Glass Tide"], ["orbitPrint", "Orbit Print"],
                    ["shaderRandom", "Random shader"]] }),
                system("background.transition.duration", "Duration", "level", 0, { from: 0, to: 6000, step: 100, unit: "ms", fit: 0, fitLabel: "Automatic", when: "background.transition.enable" })
            ] },
            { title: "Effects", rows: [
                system("background.effects.glyphs.enable", "Draw the wallpaper as glyphs", "switch", false, { note: "Pictures, GIFs and videos are redrawn as glowing characters." }),
                system("background.effects.enableBlur", "Blur the wallpaper", "switch", true),
                system("background.effects.blurRadius", "Blur", "level", 22, { from: 4, to: 80, step: 2, unit: "px", when: "background.effects.enableBlur" }),
                system("background.effects.dim", "Always dim", "level", 0, { from: 0, to: 60, step: 5, unit: "share" }),
                system("background.effects.dynamicDim", "Dim with windows open", "level", 0, { from: 0, to: 60, step: 5, unit: "share" }),
                system("background.enableAnimation", "Play live wallpapers", "switch", true),
                system("background.videoPause", "Pause live wallpapers", "choice", "covered", { options: [["never", "Never"], ["fullscreen", "Behind fullscreen"], ["covered", "When covered"]] }),
                system("background.pauseAnimationOnBattery", "Pause on battery", "switch", true)
            ] },
            { title: "Apps take the colours", rows: [
                when(toggle("look.materialForApps", "The shell's material"), "appearance.theme=auto"),
                system("appearance.wallpaperTheming.enableAppsAndShell", "GTK and KDE apps", "switch", true),
                system("appearance.wallpaperTheming.enableQtApps", "Qt apps", "switch", true, { when: "appearance.wallpaperTheming.enableAppsAndShell" }),
                system("appearance.wallpaperTheming.enableTerminal", "Terminals", "switch", true),
                system("appearance.wallpaperTheming.enableFirefox", "Firefox", "switch", true),
                system("appearance.wallpaperTheming.enableChrome", "Chrome and Chromium", "switch", true),
                system("appearance.wallpaperTheming.enableVSCode", "VS Code", "switch", true),
                system("appearance.wallpaperTheming.enableZed", "Zed", "switch", true),
                system("appearance.wallpaperTheming.enableVesktop", "Discord (Vesktop)", "switch", true),
                system("appearance.wallpaperTheming.enableSpicetify", "Spotify (Spicetify)", "switch", true),
                system("appearance.wallpaperTheming.enablePearDesktop", "YouTube Music (Pear Desktop)", "switch", true),
                system("appearance.wallpaperTheming.enableSteam", "Steam", "switch", true),
                system("appearance.wallpaperTheming.enableNeovim", "Neovim", "switch", false),
                system("appearance.wallpaperTheming.enableCava", "Cava", "switch", true)
            ] },
            { title: "Icons and fonts", rows: [
                system("appearance.iconTheme", "Icons", "choice", "", { source: "iconThemes" }),
                system("appearance.typography.syncWithSystem", "Apps use the shell's font", "switch", true)
            ] }
        ]
    },
    {
        id: "system", summary: "Language, clock, apps, weather and updates", title: "System", glyph: "settings",
        sections: [
            { title: "Language and time", rows: [
                system("language.ui", "Language", "choice", "auto", { source: "languages" }),
                system("time.format", "Clock", "choice", "hh:mm", { options: [["hh:mm", "24-hour"], ["h:mm ap", "12-hour"], ["h:mm AP", "12-hour AM/PM"]] }),
                system("time.secondPrecision", "Exact seconds", "switch", false)
            ] },
            { title: "Apps", rows: [
                system("apps.terminal", "Terminal", "text", "kitty", { placeholder: "kitty" })
            ] },
            { title: "Desktop", rows: [
                system("panelFamily", "Family", "choice", "nihil", { source: "families", note: "The whole desktop changes to it" }),
                system("familyTransitionAnimation", "Animate the switch", "switch", true),
                toggle("settings.overlay", "Settings over the desktop", "Opens inside the shell, with the desktop in sight, instead of in a window"),
                choice("settings.density", "Settings density", [["comfortable", "Comfortable"], ["compact", "Compact"]]),
                level("settings.sidebarWidth", "Navigation width", 200, 320, 4, "px")
            ] },
            { title: "Weather", rows: [
                system("weather.enable", "Weather", "switch", true),
                system("weather.city", "Place", "text", "", { when: "weather.enable", placeholder: "Buenos Aires" }),
                system("weather.enableGPS", "Use GPS when there is one", "switch", false, { when: "weather.enable" }),
                system("weather.hideLocation", "Hide location", "switch", false, { when: "weather.enable" }),
                system("weather.useUSCS", "Fahrenheit", "switch", false, { when: "weather.enable" }),
                system("weather.fetchInterval", "Check every", "level", 10, { from: 5, to: 60, step: 5, unit: "min", when: "weather.enable" })
            ] },
            { title: "Updates", rows: [
                system("shellUpdates.enabled", "Watch for new Shima versions", "switch", true),
                system("shellUpdates.checkIntervalMinutes", "Check every", "level", 360, { from: 60, to: 1440, step: 60, unit: "min", when: "shellUpdates.enabled" }),
                system("shellUpdates.openTerminalOnUpdate", "Update in a terminal", "switch", true, { when: "shellUpdates.enabled" })
            ] }
        ]
    },
    {
        id: "about", summary: "The family and its defaults", title: "About", glyph: "info", view: "about"
    }
]

Shared.into("nihil", pages)
// Ryoku: rows it owns are links to its pages, rows with no effect here are not offered.
pages = Hidden.pages(pages, "nihil")

// Every row of every page, each knowing the page it lives on.
function allRows() {
    var rows = []
    pages.forEach(function (page) {
        (page.sections || []).forEach(function (section) {
            section.rows.forEach(function (row) {
                rows.push(Object.assign({ page: page.title, section: section.title, module: section.module }, row))
            })
        })
    })
    return rows
}
