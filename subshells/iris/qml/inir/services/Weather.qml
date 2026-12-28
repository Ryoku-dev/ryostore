pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as ShellServices

import inir.modules.common
import inir.services

// iNiR's weather surface over Ryoku's daemon weather topic. The daemon owns the
// fetch, the place and the units (Ryoku Settings), so nothing here touches the
// network: the frame it streams is reshaped into the fields iNiR's faces read,
// with wttr-style codes for their icons and the shell's language for the words.
Singleton {
    id: root

    readonly property bool enabled: Config.options?.weather?.enable ?? false
    readonly property bool hideLocation: Config.options?.weather?.hideLocation ?? false

    readonly property var _feed: ShellServices.Weather
    readonly property var _current: root._feed.current

    readonly property var location: ({
        valid: root._feed.location.length > 0,
        name: root._feed.location
    })

    readonly property bool hasData: root._feed.hasData && root._current !== null
    // Shown data that is not current: the last fetch failed, or there is no internet.
    readonly property bool stale: root.hasData && (root._feed.status === "error" || !Network.online)
    readonly property string updatedLabel: root._feed.updatedAt.length > 0 ? root._feed.updatedAt : "--:--"

    readonly property var data: root.hasData ? root._reshape() : ({
        uv: "0",
        humidity: "0%",
        sunrise: "--:--",
        sunset: "--:--",
        windDir: "N",
        wCode: "113",
        description: "",
        city: "",
        wind: "",
        precip: "",
        visib: "",
        press: "",
        temp: "--°C",
        tempFeelsLike: "--°C",
        lastRefresh: "--:--",
        tempMax: "",
        tempMin: "",
        forecast: [],
        hourly: []
    })

    function _reshape(): var {
        const c = root._current
        const night = !c.isDay
        const wCode = root._wmoToWttr(c.code)
        const speed = String(c.windUnits ?? "").indexOf("mph") >= 0 ? "mph" : "km/h"
        const today = new Date()
        const forecast = root._feed.daily.map((day, i) => ({
            dayName: i === 0 ? Translation.tr("Today")
                : Translation.locale.toString(new Date(today.getFullYear(), today.getMonth(), today.getDate() + i), "ddd"),
            code: root._wmoToWttr(day.code),
            hi: day.high,
            lo: day.low,
            hiVal: day.hi,
            loVal: day.lo
        }))
        const hourly = root._feed.hourly.slice(0, 8).map(hour => {
            const h = parseInt(hour.hour)
            return {
                label: RyokuUi.TimeFormat.format(new Date(2000, 0, 1, isNaN(h) ? 0 : h, 0)),
                minuteOfDay: isNaN(h) ? -1 : h * 60,
                temp: hour.temp + "°",
                precipProbability: hour.precip,
                code: root._wmoToWttr(hour.code),
                isNight: !hour.isDay
            }
        })
        return {
            uv: String(c.uvIndex ?? 0),
            humidity: (c.humidity ?? 0) + "%",
            sunrise: c.sunrise || "--:--",
            sunset: c.sunset || "--:--",
            windDir: c.windDir || "N",
            wCode: wCode,
            description: root.describeWeather(wCode, night),
            city: root._feed.city || root._feed.location,
            wind: (c.wind ?? "0") + " " + speed,
            precip: c.precip ?? "",
            visib: c.visibility ?? "",
            press: c.pressure ?? "",
            temp: c.temperature,
            tempFeelsLike: c.feelsLike,
            lastRefresh: root.updatedLabel,
            tempMax: c.high ?? "",
            tempMin: c.low ?? "",
            forecast: forecast,
            hourly: hourly
        }
    }

    // Ryoku's frame carries the European index only.
    readonly property var airQuality: {
        const air = root._feed.air
        if (!root.hasData || !air?.available)
            return ({ available: false, aqi: "", scale: "", label: "", pm25: "", pm10: "", ozone: "" })
        return {
            available: true,
            aqi: String(air.eaqi),
            scale: "EAQI",
            label: root._euAqiLabel(air.eaqi),
            pm25: air.pm25,
            pm10: air.pm10,
            ozone: air.ozone
        }
    }
    function _euAqiLabel(v): string {
        if (v <= 20) return Translation.tr("Good")
        if (v <= 40) return Translation.tr("Fair")
        if (v <= 60) return Translation.tr("Moderate")
        if (v <= 80) return Translation.tr("Poor")
        if (v <= 100) return Translation.tr("Very poor")
        return Translation.tr("Extremely poor")
    }

    function probability(slot): string {
        const value = slot?.precipProbability
        return Number.isFinite(value) && value >= 0 && value <= 100 ? Math.round(value) + "%" : ""
    }
    readonly property string rainChance: root.enabled ? root.probability(root.data.hourly?.[0]) : ""
    readonly property string rainLabel: root.rainChance ? Translation.tr("Rain") + " " + root.rainChance : ""
    function withRain(label, compact = false): string {
        const chance = compact ? root.rainChance : root.rainLabel
        if (!chance) return label || ""
        return label ? label + " · " + chance : chance
    }

    readonly property string visibleCity: {
        if (root.hideLocation)
            return ""
        const city = String(root.data?.city ?? "")
        return city.toLowerCase() === "unknown" ? "" : city
    }
    readonly property bool showVisibleCity: root.visibleCity.length > 0

    function displayTime(value, minuteOfDay = -1): string {
        const provided = Number(minuteOfDay)
        const minutes = Number.isFinite(provided) && provided >= 0
            ? provided : root._timeToMinutes(value)
        if (minutes < 0) return String(value ?? "")
        const date = new Date(2000, 0, 1, Math.floor(minutes / 60), minutes % 60)
        return RyokuUi.TimeFormat.format(date)
    }

    function isNightNow(): bool {
        if (root._current)
            return !root._current.isDay
        const h = new Date().getHours()
        return h < 6 || h >= 18
    }

    // Fetching is the daemon's: a refresh asks it to poll again now.
    function hasRunningRequests(): bool { return root._feed.status === "loading" }
    function getData(): void { root._feed.retry() }
    function forceRefresh(): void { root._feed.retry() }

    // Parse "HH:MM", "H:MM", or "hh:MM AM/PM" into minutes-of-day; -1 if unknown.
    function _timeToMinutes(s): int {
        if (!s) return -1
        const str = String(s).trim()
        const ampm = str.match(/(\d{1,2}):(\d{2})\s*([AaPp][Mm])/)
        if (ampm) {
            let h = parseInt(ampm[1]); const m = parseInt(ampm[2])
            const pm = ampm[3].toLowerCase() === "pm"
            if (h === 12) h = 0
            if (pm) h += 12
            return h * 60 + m
        }
        const hm = str.match(/(\d{1,2}):(\d{2})/)
        if (hm) return parseInt(hm[1]) * 60 + parseInt(hm[2])
        return -1
    }

    // 0..1 progress from sunrise to sunset (0 before sunrise, 1 after sunset).
    readonly property real sunProgress: {
        void DateTime.clock.date // follows the clock between frames
        const sr = root._timeToMinutes(root.data?.sunrise)
        const ss = root._timeToMinutes(root.data?.sunset)
        if (sr < 0 || ss < 0 || ss <= sr) return 0
        const now = new Date(); const nowMin = now.getHours() * 60 + now.getMinutes()
        if (nowMin <= sr) return 0
        if (nowMin >= ss) return 1
        return (nowMin - sr) / (ss - sr)
    }
    readonly property string sunState: {
        void DateTime.clock.date // follows the clock between frames
        const sr = root._timeToMinutes(root.data?.sunrise)
        const ss = root._timeToMinutes(root.data?.sunset)
        if (sr < 0 || ss < 0) return root.isNightNow() ? "night" : "day"
        const now = new Date(); const nowMin = now.getHours() * 60 + now.getMinutes()
        return (nowMin >= sr && nowMin < ss) ? "day" : "night"
    }

    readonly property real moonAge: {
        const now = DateTime.clock.date
        const ref = Date.UTC(2000, 0, 6, 18, 14, 0)
        const synodic = 29.530588853
        let age = ((now.getTime() - ref) / 86400000) % synodic
        if (age < 0) age += synodic
        return age
    }
    readonly property real moonIllumination: (1 - Math.cos(2 * Math.PI * (root.moonAge / 29.530588853))) / 2
    readonly property string moonPhaseName: {
        const age = root.moonAge
        if (age < 1.84566) return Translation.tr("New Moon")
        if (age < 5.53699) return Translation.tr("Waxing Crescent")
        if (age < 9.22831) return Translation.tr("First Quarter")
        if (age < 12.91963) return Translation.tr("Waxing Gibbous")
        if (age < 16.61096) return Translation.tr("Full Moon")
        if (age < 20.30228) return Translation.tr("Waning Gibbous")
        if (age < 23.99361) return Translation.tr("Last Quarter")
        if (age < 27.68493) return Translation.tr("Waning Crescent")
        return Translation.tr("New Moon")
    }

    function describeWeather(code, night): string {
        // With no frame a face would name the placeholder code, "Sunny".
        if (!root.hasData) return Translation.tr("No weather")
        const weatherCode = String(code ?? "113")
        if (weatherCode === "113" && night === true) return Translation.tr("Clear skies")
        const descriptions = {
            "113": Translation.tr("Sunny"),
            "116": Translation.tr("Partly cloudy"),
            "122": Translation.tr("Overcast"),
            "143": Translation.tr("Mist"),
            "200": Translation.tr("Thunderstorm"),
            "248": Translation.tr("Fog"),
            "263": Translation.tr("Light drizzle"),
            "266": Translation.tr("Light drizzle"),
            "281": Translation.tr("Freezing drizzle"),
            "284": Translation.tr("Freezing drizzle"),
            "293": Translation.tr("Light rain"),
            "299": Translation.tr("Moderate rain"),
            "302": Translation.tr("Heavy rain"),
            "311": Translation.tr("Freezing rain"),
            "314": Translation.tr("Freezing rain"),
            "323": Translation.tr("Light snow"),
            "329": Translation.tr("Moderate snow"),
            "335": Translation.tr("Heavy snow"),
            "353": Translation.tr("Light showers"),
            "356": Translation.tr("Moderate showers"),
            "359": Translation.tr("Heavy showers"),
            "368": Translation.tr("Snow showers"),
            "371": Translation.tr("Snow showers"),
            "386": Translation.tr("Thunderstorm"),
            "392": Translation.tr("Thunderstorm")
        }
        return descriptions[weatherCode] ?? Translation.tr("Unknown")
    }

    // The daemon speaks WMO codes; iNiR's icons and words key on wttr-style codes.
    function _wmoToWttr(code): string {
        const c = parseInt(code)
        const m = {
            0: "113", 1: "116", 2: "116", 3: "122",
            45: "143", 48: "248",
            51: "263", 53: "266", 55: "281", 56: "281", 57: "284",
            61: "293", 63: "299", 65: "302", 66: "311", 67: "314",
            71: "323", 73: "329", 75: "335", 77: "368",
            80: "353", 81: "356", 82: "359", 85: "368", 86: "371",
            95: "200", 96: "386", 99: "392"
        }
        return m[c] ?? "113"
    }
}
