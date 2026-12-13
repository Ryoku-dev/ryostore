import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import shell.services as Ryoku
import gokko

// The `host` MacShell's WidgetVisual reads, for one widget Ryoku's desktop
// hosts. Upstream's MacWidgets fetched weather and lyrics itself; here the
// weather comes from Ryoku's weather topic, the player from MPRIS, the
// wallpaper from Ryogami and the light/dark look from Ryoku Settings.
Item {
    id: host

    property bool active: true
    // MacShell's "Widget size" (Dock Preferences › Widgets), for every Gokko
    // face; WidgetsHost, which keeps it, sets its own.
    property real widgetScale: Runtime.widgets ? Runtime.widgets.widgetScale : 1.0
    readonly property string fontFamily: "Open Runde"
    readonly property string boldFontFamily: Runtime.boldFontFamily
    readonly property real playerScale: 0.8
    property bool editing: false

    // glass, with upstream's defaults and its prebuilt shader
    property string glassState: "ready"
    readonly property string glassShaderOut: decodeURIComponent(String(Qt.resolvedUrl("../../macshell/liquidglass.frag.qsb")).replace(/^file:\/\//, ""))
    readonly property real glassOpacity: 0.42
    readonly property real glassBlur: 16
    readonly property real glassLiquid: 1.0
    readonly property real glassRim: 0.45
    readonly property real glassGrain: 0.03
    readonly property color borderTint: Ryoku.Theme.outlineVariant
    readonly property bool darkGlass: Ryoku.Theme.dark
    readonly property string liveWallVideo: ""
    readonly property bool liveWallPaused: true
    function wallpaperFor(screenName) {
        return Runtime.hostWallpaper;
    }
    function fileUrl(p) {
        if (!p)
            return "";
        if (String(p).indexOf("file://") === 0)
            return p;
        return "file://" + encodeURI(p).replace(/#/g, "%23").replace(/\?/g, "%3F");
    }

    // weather: upstream's labels and icon kinds, from Ryoku's frame
    function wmo(code, day) {
        switch (code) {
        case 0: return day ? { "t": "Sunny", "k": "sun" } : { "t": "Clear", "k": "moon" };
        case 1: return day ? { "t": "Mostly Sunny", "k": "sun" } : { "t": "Mostly Clear", "k": "moon" };
        case 2: return { "t": "Partly Cloudy", "k": day ? "partly" : "partlyNight" };
        case 3: return { "t": "Cloudy", "k": "cloud" };
        case 45: case 48: return { "t": "Foggy", "k": "fog" };
        case 51: case 53: case 55: return { "t": "Drizzle", "k": "rain" };
        case 56: case 57: return { "t": "Freezing Drizzle", "k": "rain" };
        case 61: return { "t": "Light Rain", "k": "rain" };
        case 63: return { "t": "Rain", "k": "rain" };
        case 65: return { "t": "Heavy Rain", "k": "rain" };
        case 66: case 67: return { "t": "Freezing Rain", "k": "rain" };
        case 71: return { "t": "Light Snow", "k": "snow" };
        case 73: return { "t": "Snow", "k": "snow" };
        case 75: case 77: return { "t": "Heavy Snow", "k": "snow" };
        case 80: case 81: return { "t": "Showers", "k": "rain" };
        case 82: return { "t": "Heavy Showers", "k": "rain" };
        case 85: case 86: return { "t": "Snow Showers", "k": "snow" };
        case 95: case 96: case 99: return { "t": "Thunderstorms", "k": "storm" };
        }
        return { "t": "Cloudy", "k": "cloud" };
    }
    readonly property var current: Ryoku.Weather.current
    readonly property bool wxReady: Ryoku.Weather.available
    readonly property string wxCity: Ryoku.Weather.city || Ryoku.Weather.location || "\u2014"
    readonly property bool wxLocated: true
    readonly property int wxTemp: Ryoku.Weather.tempNow
    readonly property int wxHi: host.current ? host.current.hi : 0
    readonly property int wxLo: host.current ? host.current.lo : 0
    readonly property bool wxDay: Ryoku.Weather.isDay
    readonly property string wxError: Ryoku.Weather.errorText
    readonly property var wxInfo: host.wmo(host.current ? host.current.code : 3, host.wxDay)
    readonly property var wxHourly: {
        const hours = Ryoku.Weather.hourly || [];
        const out = [];
        for (let i = 0; i < hours.length && out.length < 6; i++)
            out.push({ "h": i === 0 ? "Now" : String(hours[i].hour || ""), "t": hours[i].temp, "k": host.wmo(hours[i].code, hours[i].isDay === true).k });
        return out;
    }
    readonly property var wxDaily: {
        const days = Ryoku.Weather.daily || [];
        const names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        const today = new Date().getDay();
        const out = [];
        for (let i = 0; i < days.length && i < 5; i++)
            out.push({ "d": i === 0 ? "Today" : names[(today + i) % 7], "lo": days[i].lo, "hi": days[i].hi, "k": host.wmo(days[i].code, true).k });
        return out;
    }

    // the player that is playing, otherwise the first one
    readonly property var player: {
        const ps = Mpris.players.values;
        let best = null;
        for (let i = 0; i < ps.length; i++) {
            if (ps[i].isPlaying)
                return ps[i];
            if (!best)
                best = ps[i];
        }
        return best;
    }
    // MPRIS does not announce the position; ask once a second while playing and shown.
    Timer {
        interval: 1000
        repeat: true
        running: host.active && host.player !== null && host.player.isPlaying
        onTriggered: {
            try {
                host.player.positionChanged();
            } catch (err) {
            }
        }
    }
    // Lyrics: Ryoku's music service (the daemon's LRCLIB lookup every Ryoku
    // lyric surface shares) for the player Ryoku follows; upstream's Genius
    // scraper is not shipped.
    property bool lyricsWanted: false
    readonly property bool lyricsForPlayer: host.player !== null && host.player === Ryoku.Media.player
    readonly property bool lyricsSynced: host.lyricsForPlayer && Ryoku.Music.synced
    readonly property var lyricsLines: {
        if (!host.lyricsForPlayer)
            return [];
        if (Ryoku.Music.synced)
            return Ryoku.Music.lines;
        if (Ryoku.Music.unsynced)
            return Ryoku.Music.plain.map(text => ({ "t": -1, "text": text }));
        return [];
    }
    readonly property string lyricsState: !host.lyricsWanted ? "idle"
        : (host.lyricsLines.length > 0 ? "ok" : (host.lyricsForPlayer && Ryoku.Music.searching ? "loading" : "none"))

    function dims(size) {
        const b = size === "large" ? [375, 385] : (size === "medium" ? [395, 185] : [185, 185]);
        return [Math.round(b[0] * host.widgetScale), Math.round(b[1] * host.widgetScale)];
    }
}
