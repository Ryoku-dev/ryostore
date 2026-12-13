import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as Ryoku
import "../widgets"

// The `hub.widgets` MacShell's Dock Preferences, Desktop and Menu Bar glass
// read. Upstream's MacWidgets kept its own widget layer; under Ryoku the
// Gokko faces live on Ryoku's desktop (the gokko-widgets part), so this
// adapter lists the Gokko faces placed there (read from Ryoku's widgets.json,
// watched, never polled), hands arranging, adding and removing to Ryoku's
// Stage Editor, keeps MacShell's "Widget size" for every Gokko face, and maps
// the weather unit and location to Ryoku's weather settings. It is a FaceHost
// too: the Menu Bar's glass draws the placed faces behind it with this host.
FaceHost {
    id: host

    active: host.hasPlayer
    property bool hasPlayer: false

    // ── the Gokko faces (roster.json's ids and prefixes) ──
    readonly property var faces: [
        { "type": "weather", "prefix": "gokkoWeather" },
        { "type": "calendar", "prefix": "gokkoCalendar" },
        { "type": "clock", "prefix": "gokkoClock" },
        { "type": "player", "prefix": "gokkoPlayer" },
        { "type": "image", "prefix": "gokkoImage" }
    ]
    readonly property var typeNames: ({ "weather": "Weather", "calendar": "Calendar", "clock": "Clock", "player": "Player", "image": "Image" })
    readonly property var sizeNames: ({ "small": "Small", "medium": "Medium", "large": "Large" })
    readonly property var styleNames: ({ "liquid": "Liquid Glass", "normal": "Normal", "light": "Light", "dark": "Dark" })

    property int rev: 0
    readonly property int widgetCount: placed.count
    readonly property alias model: placed
    function count(type) {
        let n = 0;
        for (let i = 0; i < placed.count; i++)
            if (placed.get(i).wtype === type)
                n++;
        return n;
    }

    ListModel {
        id: placed
    }

    // Ryoku keeps an item's widget keys in widgets.json's `contributed` map,
    // and per output once Stage edits fork them; the first output that has the
    // face places it.
    function rebuild(text) {
        let cfg = {};
        try {
            cfg = JSON.parse(text || "{}") || {};
        } catch (e) {
            cfg = {};
        }
        const shared = cfg.contributed && typeof cfg.contributed === "object" ? cfg.contributed : {};
        const monitors = cfg.monitors && typeof cfg.monitors === "object" ? cfg.monitors : {};
        const order = Object.keys(monitors);
        const primary = Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
        if (primary !== "" && order.indexOf(primary) > 0) {
            order.splice(order.indexOf(primary), 1);
            order.unshift(primary);
        }
        placed.clear();
        for (const face of host.faces) {
            let where = null;
            for (const name of order) {
                if (monitors[name] && monitors[name][face.prefix + "Enabled"] === true) {
                    where = monitors[name];
                    break;
                }
            }
            if (!where && shared[face.prefix + "Enabled"] === true)
                where = shared;
            if (!where)
                continue;
            const read = key => where[face.prefix + key] !== undefined ? where[face.prefix + key] : shared[face.prefix + key];
            let opts = {};
            try {
                opts = JSON.parse(String(read("Opts") || "{}")) || {};
            } catch (e) {
                opts = {};
            }
            const size = ["small", "medium", "large"].indexOf(String(read("Size"))) >= 0 ? String(read("Size")) : "small";
            placed.append({
                "wid": face.prefix,
                "wtype": face.type,
                "wstyle": typeof opts.style === "string" ? opts.style : "liquid",
                "wsize": size,
                "wx": Number(read("X")) || 0,
                "wy": Number(read("Y")) || 0,
                "wsrc": typeof opts.imagePath === "string" ? opts.imagePath : "",
                "wmode": typeof opts.mode === "string" ? opts.mode : "auto"
            });
        }
        host.hasPlayer = host.count("player") > 0;
        host.rev++;
    }
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/widgets.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: host.rebuild(text())
        onLoadFailed: host.rebuild("{}")
    }

    // ── arranging, adding and removing: Ryoku's Stage Editor owns the desktop ──
    // "Edit on Desktop" opens the editor on its widget catalogue, where the Gokko
    // faces are added, moved, resized and removed; the editor shows its own Done.
    onEditingChanged: {
        if (!host.editing)
            return;
        host.openEditor();
        host.editing = false;
    }
    function openEditor() {
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "desktop", "editSection", "widgets", ""]);
    }
    function addWidget(type, style, size) {
        host.openEditor();
    }
    function pickImage(wid, size) {
        host.openEditor();
    }
    readonly property string pickError: ""
    // the face's own menu on Ryoku's desktop, which has Remove
    function removeWidget(wid) {
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "desktop", "menu", String(wid), ""]);
    }

    // ── geometry MacShell's Desktop and Menu Bar glass read (dims: FaceHost) ──
    // A Player face's buttons live in Ryoku's widget surface, which takes its own clicks.
    function pr(i, k) {
        return 0;
    }

    // ── "Widget size": every Gokko face, kept in Gokko's own settings ──
    // MacShell's Preferences assign these four, so they are plain properties
    // that hand each change to its owner and follow the owner back.
    widgetScale: 1.0
    onWidgetScaleChanged: {
        const v = Math.max(0.6, Math.min(1.5, Number(host.widgetScale) || 1));
        if (v !== host.widgetScale) {
            host.widgetScale = v;
            return;
        }
        if (scaleJson.widgetScale !== v) {
            scaleJson.widgetScale = v;
            scaleFile.writeAdapter();
        }
    }
    FileView {
        id: scaleFile
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/gokko/widgets.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: host.widgetScale = Math.max(0.6, Math.min(1.5, Number(scaleJson.widgetScale) || 1))
        JsonAdapter {
            id: scaleJson
            property real widgetScale: 1.0
        }
    }

    // ── weather: Ryoku's unit and location ──
    readonly property string ryokuUnit: String(Ryoku.Config.weatherUnit) === "fahrenheit" ? "F" : "C"
    readonly property string ryokuCity: String(Ryoku.Config.weatherLocation || "")
    property string tempUnit: "C"
    property string locMode: "auto"
    property string cityName: ""
    Component.onCompleted: host.followRyoku()
    onRyokuUnitChanged: host.followRyoku()
    onRyokuCityChanged: host.followRyoku()
    function followRyoku() {
        host.tempUnit = host.ryokuUnit;
        host.cityName = host.ryokuCity;
        if (host.ryokuCity !== "")
            host.locMode = "city";
    }
    onTempUnitChanged: {
        if (host.tempUnit !== host.ryokuUnit)
            Ryoku.Weather.setUnit(host.tempUnit === "F" ? "fahrenheit" : "celsius");
    }
    // Automatic is Ryoku's empty location; City waits for a name.
    onLocModeChanged: {
        if (host.locMode === "auto" && host.ryokuCity !== "")
            RyokuUi.ShellSettings.patch("weatherLocation", "");
    }
    onCityNameChanged: {
        const city = String(host.cityName || "").trim();
        if (host.locMode === "city" && city !== host.ryokuCity)
            RyokuUi.ShellSettings.patch("weatherLocation", city);
    }
    readonly property var weather: null
}
