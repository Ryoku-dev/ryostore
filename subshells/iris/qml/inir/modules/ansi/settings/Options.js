.pragma library
.import "Rows.js" as Rows
.import "SystemOptions.js" as System
.import "../../../services/ryoku/HiddenSettings.js" as Hidden

// Every option ANSi offers, page by page. Settings draws its rows from this list and nothing else, so an option exists
// for people the moment it is written here.
var toggle = Rows.toggle
var choice = Rows.choice
var level = Rows.level
var text = Rows.text
var drawn = Rows.drawn
var when = Rows.when
var screens = Rows.screens
var tone = Rows.tone
var action = Rows.action
var system = Rows.system
// The palettes of one light have no accent to choose.
var hued = "ansi.look.palette!=amber & ansi.look.palette!=green & ansi.look.palette!=ice & ansi.look.palette!=night"

// What each surface may wear of its own, on one page and leading to it from the page of the thing itself.
var frames = [["", "Like the rest"], ["round", "Round"], ["light", "Thin"], ["heavy", "Heavy"], ["double", "Double"], ["dashed", "Dashed"], ["ascii", "ASCII"], ["block", "Block"], ["none", "None"]]
function dress(part, title, keywords) {
    var titled = part !== "bar" && part !== "dock"
    var rows = [choice("dress." + part + ".frame", "Frame", frames), tone("dress." + part + ".line", "Line")].concat(titled ? [tone("dress." + part + ".title", "Title")] : [],
        tone("dress." + part + ".accent", "In use"), tone("dress." + part + ".ground", "Ground"))
    if (part !== "widgets") rows.push(Object.assign(level("dress." + part + ".opacity", "Solid", 0, 1, 0.05, "percent", "Never thinner than the words need over your wallpaper"), { fit: -1, fitLabel: "Like the rest" }))
    var said = { frame: ["border", "outline"], line: ["border", "outline", "color"], title: ["color"], accent: ["color", "selected", "focus"], ground: ["background", "color"], opacity: ["transparency", "background"] }
    rows.forEach(function (row) { row.keywords = said[row.key.split(".")[2]].concat(keywords || []) })
    return { title: title, rows: rows }
}
// More words people call a row by.
function called(row, words) { row.keywords = (row.keywords || []).concat(words); return row }
function toDress(section) { return called(action("dress:" + section, "Frame and colours of its own", "", "Open it"), ["color", "border", "outline", "background"]) }

// What the sound draws on the wallpaper; a picture torn or in pieces has no columns.
var columned = "ansi.sound.form!=tear & ansi.sound.form!=mosaic"
function heard(rows) {
    rows.forEach(function (row) { when(row, "ansi.look.motion=sound"); row.keywords = (row.keywords || []).concat(["music", "visualizer", "equalizer", "wallpaper"]) })
    return rows
}

var pages = [
    { id: "home", title: "Home", summary: "", view: "home", sections: [
        { title: "Header", rows: [
            choice("home.head", "Size", [["tall", "Tall"], ["low", "Low"], ["none", "None"]]),
            Object.assign(when(drawn("sprite", choice("home.face", "Drawing", [["you", "Your picture"], ["none", "None"], ["ghost", "Ghost"], ["robot", "Robot"], ["cassette", "Cassette"], ["floppy", "Diskette"], ["palm", "Palm tree"],
                ["mug", "Coffee"], ["moon", "Moon"], ["snowflake", "Snow"], ["globe", "Globe"], ["cloud", "Cloud"], ["hourglass", "Hourglass"], ["window", "Window"], ["prompt", "Prompt"]])), "ansi.home.head!=none"), { keywords: ["avatar", "picture"] }),
            when(choice("home.big", "Written tall", [["name", "Your name"], ["time", "The time"], ["host", "This computer"], ["words", "Your words"]]), "ansi.home.head!=none"),
            when(text("home.words", "Your words", ""), "ansi.home.big=words & ansi.home.head!=none"),
            when(choice("home.line", "Line under it", [["day", "One a day"], ["own", "Your words"], ["none", "None"]]), "ansi.home.head!=none"),
            when(text("home.lineOwn", "Your words", ""), "ansi.home.line=own & ansi.home.head!=none"),
            when(toggle("home.wallpaper", "Wallpaper behind"), "ansi.home.head!=none"),
            toggle("home.families", "Families"),
            action("resetHome", "Home as it came", "", "Bring back")
        ] }
    ] },
    { id: "looks", title: "Looks", summary: "A whole look at once, yours included", view: "looks" },
    {
        id: "appearance", title: "Appearance", summary: "Colours, lines, letters and how things are drawn",
        sections: [
            { title: "Colour", rows: [
                choice("look.scheme", "Scheme", [["auto", "Automatic"], ["dark", "Dark"], ["light", "Light"]]),
                drawn("palette", choice("look.palette", "Palette", [["terminal", "Terminal"], ["mono", "One ink"], ["amber", "Amber"], ["green", "Green"], ["ice", "Ice"], ["night", "Darkroom"], ["vga", "VGA"], ["cga", "CGA"], ["paper", "Paper"], ["own", "Custom"]], "Terminal takes the sixteen colours your wallpaper gives your terminals")),
                when(tone("look.ground", "Ground", "", true), "ansi.look.palette=own"),
                when(tone("look.ink", "Ink", "", true), "ansi.look.palette=own"),
                when(drawn("accent", choice("look.accent", "Accent", [["wallpaper", "Wallpaper"], ["red", "Red"], ["green", "Green"], ["yellow", "Yellow"], ["blue", "Blue"], ["magenta", "Magenta"], ["cyan", "Cyan"], ["ink", "Ink"], ["own", "Custom"]])), hued),
                when(tone("look.accentOwn", "Accent", "", true), "ansi.look.accent=own & " + hued),
                toggle("look.forApps", "Apps wear them too", "Terminals, GTK, Qt and the browsers take this palette and accent")
            ] },
            { title: "Palette colours", rows: [
                tone("look.tones.ground", "Ground", "", true),
                tone("look.tones.ink", "Ink", "", true),
                tone("look.tones.red", "Red", "", true), tone("look.tones.green", "Green", "", true), tone("look.tones.yellow", "Yellow", "", true),
                tone("look.tones.blue", "Blue", "", true), tone("look.tones.magenta", "Magenta", "", true), tone("look.tones.cyan", "Cyan", "", true),
                action("resetTones", "The palette as it came", "", "Bring back")
            ] },
            { title: "Colour by element", rows: [
                tone("look.tones.title", "Titles"), tone("look.tones.quiet", "Quiet words"),
                tone("look.tones.figures", "Big figures"), tone("look.tones.gauge", "Gauges"), tone("look.tones.graph", "Graphs"), tone("look.tones.row", "Selected row"),
                toggle("look.heat", "Levels warm up", "They turn yellow and red as they rise"),
                when(tone("look.tones.calm", "Low"), "ansi.look.heat"), when(tone("look.tones.warm", "Medium"), "ansi.look.heat"), when(tone("look.tones.hot", "High"), "ansi.look.heat")
            ] },
            { title: "Outlines", rows: [
                called(tone("look.tones.line", "Line"), ["border", "outline", "frame"]),
                called(tone("look.tones.focus", "Line in use"), ["border", "outline", "frame", "focus", "selected"]),
                called(Object.assign(level("look.stroke", "Thickness", 1, 5, 1, "px"), { fit: 0, fitLabel: "With the letters" }), ["border", "outline", "width"]),
                called(action("dress:", "Each surface with its own", "", "Open it"), ["border", "outline", "frame", "color"]),
                drawn("frame", choice("look.frame", "Frame", [["round", "Round"], ["light", "Thin"], ["heavy", "Heavy"], ["double", "Double"], ["dashed", "Dashed"], ["ascii", "ASCII"], ["block", "Block"], ["none", "None"]]))
            ] },
            { title: "Titles", rows: [
                drawn("title", choice("look.title", "Title", [["line", "In the line"], ["tab", "Tab"], ["bracket", "Brackets"], ["inverse", "Reverse"], ["plain", "Plain"]])),
                choice("look.titleAlign", "Titles sit", [["left", "Left"], ["center", "Centre"], ["right", "Right"]]),
                Object.assign(choice("look.letterCase", "Letters", [["lower", "lower case"], ["upper", "UPPER CASE"], ["asis", "As Written"]], "What the shell says itself; your own words are never touched"), { raw: true }),
                level("look.gap", "Space between panes", 0, 3, 1, "cells")
            ] },
            { title: "Typography", rows: [
                { type: "choice", key: "look.font", label: "Font", note: "Every font of one width on this computer", options: [], source: "fonts" },
                level("look.fontSize", "Size", 9, 24, 1, "px", "Everything grows with it: the whole desktop is measured in letters"),
                level("look.leading", "Row height", 0.9, 1.8, 0.05, "times")
            ] },
            { title: "Drawings", rows: [
                drawn("gauge", choice("look.gauge", "Gauges", [["blocks", "Blocks"], ["line", "Line"], ["dots", "Dots"], ["bricks", "Bricks"], ["shades", "Shades"], ["ascii", "ASCII"]])),
                drawn("graph", choice("look.graph", "Graphs", [["braille", "Braille"], ["blocks", "Blocks"], ["line", "Line"], ["bars", "Solid bars"]])),
                drawn("clock", choice("look.clock", "Clock", [["digits", "Figures"], ["binary", "Binary"], ["bars", "Solid bars"]])),
                toggle("look.clockSeconds", "Seconds"),
                drawn("digits", choice("look.digits", "Big figures", [["block", "Block"], ["outline", "Outline"], ["dots", "Dots"], ["shade", "Shade"], ["thin", "Thin"]])),
                drawn("picture", choice("look.pictures", "Pictures", [["halves", "Half blocks"], ["braille", "Braille"], ["letters", "Letters"], ["shades", "Shades"], ["picture", "Picture"]], "Covers and wallpapers clear into the real picture under the pointer")),
                when(drawn("colours", choice("look.pictureColours", "Their colours", [["own", "Their own"], ["sixteen", "Sixteen"], ["ink", "One ink"]])), "ansi.look.pictures!=picture"),
                drawn("picture", choice("look.wallpaper", "Wallpaper", [["look", "Like the pictures"], ["halves", "Half blocks"], ["braille", "Braille"], ["letters", "Letters"], ["shades", "Shades"], ["picture", "As it is"]])),
                when(level("look.wallpaperGrain", "Cells of the wallpaper", 0.25, 2, 0.25, "times", "One is a letter of the desktop; smaller ones show more of the picture"), "ansi.look.wallpaper!=picture"),
                drawn("motion", choice("look.motion", "Wallpaper motion", [["none", "None"], ["rain", "Rain"], ["swell", "Swell"], ["stars", "Stars"], ["sound", "Sound"]])),
                when(level("look.motionStrength", "Intensity", 0.1, 1, 0.05, "percent"), "ansi.look.motion!=none"),
                toggle("look.lens", "The pointer clears the wallpaper"),
                choice("look.appIcons", "App icons", [["icon", "Icon"], ["letters", "Two letters"]])
            ] },
            { title: "Wallpaper sound", sound: true, rows: heard([
                drawn("sound", choice("sound.form", "Drawn as", [["columns", "Columns"], ["wave", "Waves"], ["ring", "Ring"], ["ripples", "Ripples"], ["tear", "Torn"], ["mosaic", "Mosaic"]])),
                when(drawn("sound", choice("sound.fill", "Made of", [["light", "Light"], ["solid", "Solid"], ["shades", "Shades"], ["dots", "Dots"], ["letters", "Letters"], ["line", "Outline"]])), columned),
                when(drawn("sound", choice("sound.edge", "Comes from", [["bottom", "Bottom"], ["top", "Top"], ["left", "Left"], ["right", "Right"], ["both", "Top and bottom"], ["middle", "Middle"]])), columned),
                drawn("sound", choice("sound.tint", "Colours", [["picture", "The picture's"], ["accent", "Accent"], ["ink", "One ink"], ["heat", "By loudness"], ["hues", "Six colours"], ["own", "Your own"]])),
                when(tone("sound.low", "Quiet end"), "ansi.sound.tint=own"),
                when(tone("sound.high", "Loud end"), "ansi.sound.tint=own"),
                when(choice("sound.bass", "Bass", [["middle", "In the middle"], ["first", "At the beginning"], ["last", "At the end"], ["ends", "At both ends"]]), columned + " & ansi.sound.form!=ripples"),
                level("sound.reach", "Reach", 0.1, 1, 0.02, "percent"),
                when(level("sound.wide", "Width", 1, 12, 1, "cells"), "ansi.sound.form!=mosaic"),
                when(level("sound.space", "Space between them", 0, 8, 1, "cells"), "ansi.sound.form!=mosaic & ansi.sound.form!=wave"),
                when(toggle("sound.peaks", "Peaks that fall behind"), columned + " & ansi.sound.form!=ripples & ansi.sound.form!=wave"),
                level("sound.fall", "Falls slowly", 0, 1, 0.05, "percent"),
                level("sound.gain", "Sensitivity", 0.25, 4, 0.05, "times"),
                level("sound.beat", "The bass lights the picture", 0, 1, 0.05, "percent"),
                level("sound.rate", "Smoothness", 10, 60, 5, "fps", "More steps cost more; it only draws while something sounds and the desktop shows"),
                toggle("sound.breathes", "Breathes in silence")
            ]) },
            { title: "Glass", rows: [
                Object.assign(level("look.opacity", "Ground", 0, 1, 0.05, "percent", "Never thinner than the words need over your wallpaper"), { keywords: ["transparency", "opacity"] }),
                level("widgets.opacity", "Ground of the widgets", 0, 1, 0.05, "percent", "The panes on the desktop; each one can also go without"),
                toggle("look.blur", "Blur what is behind"),
                level("look.scanlines", "Scanlines", 0, 1, 0.05, "percent")
            ] },
            { title: "Motion", rows: [
                choice("look.opening", "Surfaces come", [["draw", "Row by row"], ["dissolve", "Out of loose cells"], ["fade", "Faded in"], ["none", "At once"]]),
                when(level("look.speed", "Length", 0.25, 3, 0.05, "times", "Under one is faster"), "ansi.look.opening!=none"),
                drawn("cursor", choice("look.cursor", "Cursor", [["block", "Block"], ["bar", "Thin bar"], ["underline", "Underline"]])),
                toggle("look.blink", "The cursor blinks")
            ] }
        ]
    },
    {
        id: "dress", title: "Each surface", summary: "Frame and colours of its own",
        sections: [dress("bar", "Status lines", ["bar", "panel"]), dress("dock", "Dock"), dress("board", "Board"), dress("panes", "Panes", ["popup"]), dress("launcher", "Launcher"), dress("menus", "Menus"),
            dress("switcher", "Window switcher", ["alt tab"]), dress("notices", "Notifications"), dress("osd", "Volume and brightness"), dress("power", "Power menu", ["session"]), dress("widgets", "Widgets")]
    },
    {
        id: "bar", title: "Status lines", summary: "What each line holds, and how it is written",
        sections: [
            { title: "What they hold", arrange: true, rows: [] },
            { title: "Look", rows: [
                drawn("bar", choice("bar.style", "Style", [["strip", "Whole side"], ["float", "Floating"], ["blocks", "Apart"]])),
                when(drawn("separator", choice("bar.separator", "Between parts", [["pipe", "Line"], ["space", "Space"], ["slash", "Slash"], ["dot", "Dot"], ["bracket", "Brackets"], ["arrow", "Segments"]])), "ansi.bar.style!=blocks"),
                choice("bar.visibility", "Shown", [["always", "Always"], ["desktop", "On an empty workspace"], ["hover", "At the pointer"]]),
                choice("bar.names", "Names", [["word", "In words"], ["none", "Hidden"]]),
                toggle("bar.gauges", "Gauges"),
                when(level("bar.gaugeWidth", "Gauge length", 3, 16, 1, "cells"), "ansi.bar.gauges"),
                level("bar.padding", "Air above and below", 0, 16, 1, "px"),
                when(level("bar.margin", "Space from the edge", 0, 40, 1, "px"), "ansi.bar.style!=strip"),
                text("bar.mark", "Board key says", "Shima"),
                toDress("Status lines")
            ] },
            { title: "Parts", rows: [
                drawn("workspaces", choice("bar.workspaceStyle", "Workspaces", [["numbers", "Numbers"], ["names", "Names"], ["dots", "Dots"]])),
                toggle("bar.date", "Date beside the clock"),
                level("bar.titleLength", "Longest window title", 10, 120, 2, "cells"),
                screens("bar.screenList", "Screens", "With none marked it shows on all of them")
            ] },
            { title: "Tray", rows: [
                level("bar.traySize", "Icon size", 0.6, 2, 0.05, "times", "Against a letter, up to the height of the line"),
                choice("bar.trayLook", "Look", [["own", "As in the dock"], ["clear", "As they come"], ["ink", "One ink"]]),
                level("bar.trayMax", "Shown at once", 1, 16, 1)
            ] },
            { title: "Player", rows: [
                called(choice("bar.media.wheel", "The wheel over it changes", [["songs", "The song"], ["players", "The player"], ["volume", "Volume"]]), ["media", "music", "scroll"]),
                called(toggle("bar.media.keys", "Previous and next beside it"), ["media", "music", "buttons"]),
                called(toggle("bar.media.progress", "How far it is, under the words"), ["media", "music", "progress"]),
                called(toggle("bar.media.artist", "Artist"), ["media", "music"]),
                called(level("bar.media.length", "Longest song title", 8, 100, 2, "cells"), ["media", "music", "width"])
            ] }
        ]
    },
    {
        id: "dock", title: "Dock", summary: "The apps you keep and the ones that are open",
        sections: [
            { title: "Dock", rows: [
                toggle("dock.enable", "Dock"),
                when(choice("dock.visibility", "Shown", [["desktop", "On an empty workspace"], ["always", "Always"], ["hover", "At the pointer"]]), "ansi.dock.enable"),
                when(choice("dock.edge", "Edge", [["bottom", "Bottom"], ["left", "Left"], ["right", "Right"]]), "ansi.dock.enable"),
                when(choice("dock.align", "Along it", [["start", "Beginning"], ["center", "Centre"], ["end", "End"]]), "ansi.dock.enable"),
                when(level("dock.margin", "Distance to the edge", 0, 40, 2, "px"), "ansi.dock.enable"),
                when(screens("dock.screenList", "Screens", "With none marked it shows on all of them"), "ansi.dock.enable")
            ] },
            { title: "Drawings", rows: [
                when(drawn("dockStyle", choice("dock.style", "Apps as", [["icons", "Icons in cells"], ["clear", "Icon"], ["letters", "Two letters"], ["names", "Names"]])), "ansi.dock.enable"),
                when(drawn("dockGround", choice("dock.ground", "Frame", [["frame", "Framed"], ["bare", "Ground"], ["none", "None"]])), "ansi.dock.enable"),
                when(drawn("dockMarks", choice("dock.marks", "Open windows", [["line", "Line"], ["dots", "Dots"], ["fill", "Reverse"], ["none", "None"]])), "ansi.dock.enable"),
                when(level("dock.iconSize", "Icon size", 2, 8, 1, "cells"), "ansi.dock.enable & ansi.dock.style!=names & ansi.dock.style!=letters"),
                when(level("dock.gap", "Space between apps", 0, 4, 1, "cells"), "ansi.dock.enable"),
                when(choice("dock.grain", "Cells", [["fine", "Fine"], ["medium", "Medium"], ["coarse", "Coarse"]]), "ansi.dock.enable & ansi.dock.style=icons"),
                when(choice("dock.colours", "Their colours", [["look", "Like the pictures"], ["own", "Their own"], ["ink", "One ink"]]), "ansi.dock.enable & ansi.dock.style=icons"),
                when(toDress("Dock"), "ansi.dock.enable")
            ] },
            { title: "Apps", rows: [
                when(choice("dock.show", "Which apps", [["all", "Kept and open"], ["kept", "Only kept"], ["open", "Only open"]], "Drag a kept app to move it"), "ansi.dock.enable"),
                when(called(choice("dock.previews", "Windows of the app under the pointer", [["open", "Any that is open"], ["several", "With several"], ["none", "None"]]), ["preview", "thumbnail"]), "ansi.dock.enable"),
                when(called(level("dock.previewWidth", "Their width", 16, 60, 2, "cells"), ["preview"]), "ansi.dock.enable & ansi.dock.previews!=none"),
                when(called(choice("dock.previewPictures", "Drawn", [["picture", "As it is"], ["cells", "In cells"]]), ["preview"]), "ansi.dock.enable & ansi.dock.previews!=none"),
                when(toggle("dock.names", "Name under the pointer"), "ansi.dock.enable & ansi.dock.style!=names"),
                when(toggle("dock.launcher", "Launcher"), "ansi.dock.enable"),
                when(toggle("dock.clickMinimizes", "A click on the app in front minimizes it"), "ansi.dock.enable")
            ] }
        ]
    },
    {
        id: "board", title: "Board", summary: "The tiled desk of modules, and your own commands",
        sections: [
            { title: "Pages", rows: [
                action("arrangeBoard", "Panes and pages", "Split, resize, swap and change panes in place", "Arrange"),
                action("resetBoard", "The pages ANSi came with", "", "Bring back")
            ] },
            { title: "Room", rows: [
                choice("board.place", "Place", [["center", "Centre"], ["drop", "Under the bar"], ["full", "Whole screen"]]),
                when(level("board.width", "Width", 0.4, 1, 0.02, "percent"), "ansi.board.place!=full"),
                when(level("board.height", "Height", 0.4, 1, 0.02, "percent"), "ansi.board.place!=full"),
                level("board.veil", "Dim the desktop behind", 0, 0.9, 0.05, "percent"),
                toggle("board.hints", "Keys written on the pane in use"),
                toDress("Board")
            ] },
            { title: "Your commands", commands: true, note: "What a command prints becomes a module: for the board, the bar and the desktop", rows: [] },
            { title: "Modules", rows: [
                choice("processes.sort", "Processes in order of", [["cpu", "Processor"], ["memory", "Memory"]])
            ] }
        ]
    },
    {
        id: "launcher", title: "Launcher", summary: "The command line",
        sections: [
            { title: "Launcher", rows: [
                choice("launcher.place", "Place", [["center", "Centre"], ["top", "Top"], ["bottom", "Bottom"]]),
                level("launcher.width", "Width", 48, 160, 2, "cells"),
                level("launcher.rows", "Rows", 6, 30, 1),
                toggle("launcher.preview", "Preview beside the list"),
                choice("launcher.home", "Before you write", [["recent", "Used most"], ["windows", "Open windows"]]),
                system("search.engineBaseUrl", "Search the web with", "choice", "https://www.google.com/search?q=", { options: [["https://www.google.com/search?q=", "Google"], ["https://duckduckgo.com/?q=", "DuckDuckGo"],
                    ["https://search.brave.com/search?q=", "Brave"], ["https://www.bing.com/search?q=", "Bing"], ["https://www.startpage.com/do/search?q=", "Startpage"]], keywords: ["buscador", "search engine"] }),
                system("search.sloppy", "Forgive typos", "switch", false),
                toDress("Launcher")
            ] },
            { title: "Prefixes", rows: [
                system("search.prefix.app", "Apps only", "text", ">", { short: true, placeholder: ">", note: "Typed first, leaves out everything but apps." }),
                system("search.prefix.action", "Actions", "text", "/", { short: true, placeholder: "/" }),
                system("search.prefix.clipboard", "Clipboard", "text", ";", { short: true, placeholder: ";" }),
                system("search.prefix.emojis", "Emoji", "text", ":", { short: true, placeholder: ":" }),
                system("search.prefix.math", "Calculator", "text", "=", { short: true, placeholder: "=" }),
                system("search.prefix.shellCommand", "Command", "text", "$", { short: true, placeholder: "$" }),
                system("search.prefix.webSearch", "Web", "text", "?", { short: true, placeholder: "?" })
            ] }
        ]
    },
    {
        id: "switcher", title: "Window switcher", summary: "Alt+Tab: how it looks and what it goes through",
        sections: [
            { title: "Look", rows: [
                Object.assign(drawn("switcher", choice("switcher.look", "Alt+Tab", [["panes", "Panes"], ["reel", "Reel"], ["stack", "Stack"], ["icons", "Icons"], ["list", "List"], ["tree", "Tree"], ["line", "Status line"], ["none", "Nothing drawn"]], "While it is open, S goes to the next one")), { source: "switcher", keywords: ["alt tab", "style"] }),
                when(called(level("switcher.size", "Size", 0.5, 1.4, 0.05, "percent"), ["alt tab"]), "#switcher & ansi.switcher.look!=none & ansi.switcher.look!=line"),
                when(called(choice("switcher.pictures", "Windows drawn", [["cells", "In cells"], ["picture", "As it is"]]), ["alt tab", "preview"]), "#switcher & ansi.switcher.look!=none & ansi.switcher.look!=line & ansi.switcher.look!=tree"),
                when(called(Object.assign(level("switcher.veil", "Dim the desktop behind", 0, 0.9, 0.05, "percent"), { fit: -1, fitLabel: "Like the board" }), ["alt tab"]), "#switcher & ansi.switcher.look!=none & ansi.switcher.look!=line"),
                when(toDress("Window switcher"), "#switcher")
            ] },
            { title: "Windows", rows: [
                when(called(choice("switcher.scope", "Windows of", [["all", "Every workspace"], ["workspace", "This workspace"]]), ["alt tab"]), "#switcher & ansi.switcher.look!=none"),
                system("altSwitcher.useMostRecentFirst", "Last used first", "switch", true)
            ] }
        ]
    },
    {
        id: "alerts", title: "Alerts and power", summary: "What arrives, what just changed and the way out",
        sections: [
            { title: "Notifications", rows: [
                choice("notifications.position", "Position", [["topRight", "Top right"], ["top", "Top"], ["topLeft", "Top left"], ["bottomRight", "Bottom right"], ["bottom", "Bottom"], ["bottomLeft", "Bottom left"], ["off", "Off"]]),
                when(level("notifications.maxVisible", "Shown at once", 1, 8, 1), "ansi.notifications.position!=off"),
                when(level("notifications.width", "Width", 28, 80, 2, "cells"), "ansi.notifications.position!=off"),
                when(level("notifications.lines", "Rows of text", 0, 10, 1, "", "The rest of it shows under the pointer"), "ansi.notifications.position!=off"),
                when(toggle("notifications.pictures", "Pictures"), "ansi.notifications.position!=off"),
                when(toggle("notifications.time", "Time"), "ansi.notifications.position!=off"),
                toDress("Notifications")
            ] },
            { title: "Volume and brightness", rows: [
                choice("osd.position", "Position", [["bottom", "Bottom"], ["center", "Centre"], ["top", "Top"], ["line", "On the status line"], ["off", "Off"]]),
                when(level("osd.holdMs", "Stays for", 400, 5000, 100, "ms"), "ansi.osd.position!=off"),
                when(level("osd.width", "Width", 24, 90, 2, "cells"), "ansi.osd.position!=off & ansi.osd.position!=line"),
                toDress("Volume and brightness")
            ] },
            { title: "Power menu", rows: [
                choice("power.look", "Style", [["list", "List"], ["row", "Drawings in a row"]]),
                when(toggle("power.drawing", "Drawing beside it"), "ansi.power.look=list"),
                level("power.veil", "Dim the desktop behind", 0, 0.9, 0.05, "percent"),
                toDress("Power menu")
            ] }
        ]
    },
    { id: "widgets", title: "Widgets", summary: "What lives on the desktop", view: "widgets" },
    { id: "hub", title: "Hub", summary: "Widgets, themes and web apps made by people who use Shima", view: "hub" }
].concat(System.pages, [
    { id: "about", title: "About", summary: "The family, and what you changed", view: "about" }
])

// Ryoku: rows it owns are links to its pages, rows with no effect here are not offered.
pages = Hidden.pages(pages, "ansi")

function find(id) { return pages.find(function (page) { return page.id === id }) }

// Every row of every page, each knowing the page it lives on.
function allRows() {
    var rows = []
    pages.forEach(function (page) {
        (page.sections || []).forEach(function (section) {
            section.rows.forEach(function (row) { rows.push(Object.assign({ page: page.title, section: section.title }, row)) })
        })
    })
    return rows
}
