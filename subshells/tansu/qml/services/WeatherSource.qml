import Quickshell
import QtQuick
import shell.services as Ryoku
import "."
import "../modules/common/functions/OpenMeteo.js" as OM
import "../modules/common/functions/AqiMath.js" as AM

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

    // Air quality from the same daemon reading: the European index and the three pollutants it keeps, so no
    // request of its own. Upstream reads the US index for six; the bands below are the European ones.
    readonly property bool airEnabled: SettingsService.flag("weather.air")
    readonly property var air: airState

    QtObject {
        id: airState

        readonly property var reading: Ryoku.Weather.air
        readonly property bool enabled: root.airEnabled
        readonly property bool ready: airState.enabled && airState.reading !== null && airState.reading.available === true
        readonly property var aqi: airState.ready ? airState.reading.eaqi : null
        readonly property string aqiText: AM.aqiText(airState.aqi)
        // Where the drawn scales end: the last European band opens at 100.
        readonly property int scaleMax: 120
        // The European index's own concentration bands, 20 points of index each.
        readonly property var bands: ({ pm2_5: [0, 10, 20, 25, 50, 75, 800], pm10: [0, 20, 40, 50, 100, 150, 1200],
            ozone: [0, 50, 100, 130, 240, 380, 800] })
        function subIndex(key, value) {
            const b = airState.bands[key]
            let i = 0
            while (i < 5 && value > b[i + 1])
                i++
            return Math.round(20 * (i + Math.min(1, (value - b[i]) / (b[i + 1] - b[i]))))
        }
        readonly property var pollutants: !airState.ready ? [] : [["pm2_5", "pm25"], ["pm10", "pm10"], ["ozone", "ozone"]].map(p => {
            const value = Number(airState.reading[p[1]]) || 0
            const sub = airState.subIndex(p[0], value)
            return { key: p[0], label: AM.LABELS[p[0]], name: AM.NAMES[p[0]], value: value, unit: "µg/m³", sub: sub,
                valueText: value + " µg/m³", subText: AM.aqiText(sub) }
        })
        // The worst of the three is named only when it reaches the overall index's band: the daemon's index
        // also counts two gases it does not list.
        readonly property var worst: airState.pollutants.reduce((a, b) => a === null || b.sub > a.sub ? b : a, null)
        readonly property bool named: airState.worst !== null && airState.levelFor(airState.worst.sub) === airState.level
        readonly property string dominant: airState.named ? airState.worst.key : ""
        readonly property var dominantInfo: airState.named ? airState.worst : ({ label: "—", valueText: "", sub: null })

        readonly property var levels: AM.LEVELS.map((level, i) => Object.assign({}, level,
            { max: [19, 39, 59, 79, 99, 99999][i], status: ["Good", "Fair", "Moderate", "Poor", "Very poor", "Extremely poor"][i] }))
        readonly property int levelIndex: airState.ready ? airState.levels.findIndex(level => airState.aqi <= level.max) : -1
        readonly property var level: airState.levelFor(airState.aqi)
        function levelFor(v) {
            const found = AM.num(v) === null ? undefined : airState.levels.find(level => v <= level.max)
            return found || AM.NONE
        }

        readonly property bool loading: root.loading
        readonly property bool noPlace: !Ryoku.Weather.hasData
        readonly property bool failed: !airState.ready && !root.loading
        readonly property string problemText: root.problemText || "Air quality unavailable"
        readonly property string placeLabel: root.areaText
        readonly property string updatedText: root.updatedText

        function refresh() { root.refresh() }
    }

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
