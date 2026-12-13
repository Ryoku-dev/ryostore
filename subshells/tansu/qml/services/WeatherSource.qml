import Quickshell
import QtQuick
import shell.services as Ryoku
import "."
import "../modules/common/functions/OpenMeteo.js" as OM

// Ryoku adapter for upstream's WeatherSource: the bar's weather pill, its
// dropdown (WeatherPopup.qml) and the desktop weather card read the reading
// Ryoku's daemon keeps (Ryoku.Weather: one Open-Meteo fetch for the whole
// system, its place, unit and clock format set in Ryoku), instead of running curl
// themselves. The fields keep upstream's shape:
//
//   temperatureText   e.g. "18°C" ("" until the first reading)
//   conditionText, iconName (Material Symbols), feelsLikeText, humidityText,
//   windText, pressureText, visibilityText, uvText, precipText, areaText,
//   sunriseText, sunsetText
//   forecast          [{ label, date, iconName, condition, high, low, rain }] today
//                     and the next two days
//   hourly            [{ label, iconName, condition, temp, rain, feels }] the next
//                     eight readings
//   updatedText       "Updated 14:05"
//   loading / failed / problemText
//   lastFetchMs       when the reading on show arrived (a new one changes it)
//
// The daemon polls on its own schedule, so `polling` only says whether this copy
// is on screen; refresh() asks the daemon to fetch again now.
Scope {
    id: root

    // Ryoku's unit and clock choice decide the text; these stay for upstream's API.
    property bool useFahrenheit: SettingsService.flag("weather.fahrenheit")
    property bool use24h: SettingsService.flag("time.use24h")

    readonly property var lastData: Ryoku.Weather.frame
    readonly property var current: Ryoku.Weather.current

    readonly property string temperatureText: root.current ? String(root.current.temperature || "") : ""
    readonly property string conditionText: root.current
        ? (root.current.condition ? String(root.current.condition) : OM.describe(root.current.code)) : ""
    readonly property string iconName: root.current ? OM.iconFor(root.current.code, root.current.isDay === false) : "cloud"
    readonly property string feelsLikeText: root.current ? String(root.current.feelsLike || "") : ""
    readonly property string humidityText: root.current ? Math.round(Number(root.current.humidity) || 0) + "%" : ""
    readonly property string windText: {
        const c = root.current
        if (!c || c.wind === undefined || c.wind === "")
            return ""
        return String(c.wind) + (c.windUnits ? " " + c.windUnits : "") + (c.windDir ? " " + c.windDir : "")
    }
    readonly property string pressureText: root.current ? String(root.current.pressure || "") : ""
    readonly property string visibilityText: root.current ? String(root.current.visibility || "") : ""
    readonly property string uvText: root.current ? String(Math.round(Number(root.current.uvIndex) || 0)) : ""
    readonly property string precipText: root.current ? String(root.current.precip || "") : ""
    readonly property string areaText: Ryoku.Weather.city || Ryoku.Weather.location || ""
    readonly property string sunriseText: root.current ? String(root.current.sunrise || "") : ""
    readonly property string sunsetText: root.current ? String(root.current.sunset || "") : ""

    // Today and the next two days.
    readonly property var forecast: {
        const list = Ryoku.Weather.daily || []
        const out = []
        for (let i = 0; i < list.length && i < 3; i++) {
            const d = list[i]
            const day = parseInt(String(d.day || ""), 10)
            out.push({
                label: i === 0 ? "Today" : String(d.weekday || d.day || ""),
                date: isFinite(day) ? day : 0,
                iconName: OM.iconFor(d.code, false),
                condition: OM.describe(d.code),
                high: (typeof d.hi === "number" ? d.hi : "--") + "°",
                low: (typeof d.lo === "number" ? d.lo : "--") + "°",
                rain: i === 0 && root.current ? Math.round(Number(root.current.precipProb) || 0) : 0
            })
        }
        return out
    }

    // The next eight readings, three hours apart when the daemon gives a full day
    // of hours, else the next eight it gives.
    readonly property var hourly: {
        const list = Ryoku.Weather.hourly || []
        const step = list.length >= 22 ? 3 : 1
        const out = []
        for (let j = 0; j < list.length && out.length < 8; j += step) {
            const h = list[j]
            const temp = (typeof h.temp === "number" ? h.temp : "--") + "°"
            out.push({
                label: String(h.time || h.hour || ""),
                iconName: OM.iconFor(h.code, h.isDay === false),
                condition: OM.describe(h.code),
                temp: temp,
                feels: temp,
                rain: Math.round(Number(h.precip) || 0)
            })
        }
        return out
    }

    readonly property string updatedText: Ryoku.Weather.updatedAt !== "" ? "Updated " + Ryoku.Weather.updatedAt : ""

    readonly property bool loading: Ryoku.Weather.status === "loading"
    readonly property bool failed: !Ryoku.Weather.hasData && (Ryoku.Weather.status === "error" || Ryoku.Weather.errorText !== "")
    readonly property string problemText: Ryoku.Weather.errorText !== "" ? Ryoku.Weather.errorText
        : (root.failed ? "Couldn't reach Open-Meteo" : "")

    // When the reading on show arrived.
    property double lastFetchMs: 0

    Connections {
        target: Ryoku.Weather
        function onFrameChanged() {
            if (Ryoku.Weather.hasData)
                root.lastFetchMs = Date.now()
        }
    }

    Component.onCompleted: {
        if (Ryoku.Weather.hasData)
            root.lastFetchMs = Date.now()
    }

    // Where: Ryoku's weather location (set in Ryoku Hub).
    readonly property string location: Ryoku.Weather.location
    readonly property var place: Ryoku.Weather.hasData ? ({ label: root.areaText }) : null

    // The daemon keeps its own poll; this copy being on screen changes nothing.
    property bool polling: true

    function refresh() {
        Ryoku.Weather.retry()
    }

    // For the popup: only ask again when the last try failed (the daemon keeps a
    // good reading fresh by itself).
    function refreshIfStale() {
        if (root.failed)
            Ryoku.Weather.retry()
    }
}
