pragma Singleton
import QtQuick
import Quickshell
import shell.services as Host
import "../../"

// Python's weather view of the host's daemon weather. Ryoku's ryoku-shell owns
// the fetch, the location (typed place or its own fallback) and the unit, so
// this singleton only reshapes the daemon frame into the forecast record the
// Serpantinum calendar, bar and faces read. Upstream ran weather.sh with its own
// IP geolocation instead.
Singleton {
    id: root

    readonly property var frame: Host.Weather.frame
    readonly property var current: Host.Weather.current
    readonly property bool fahrenheit: !!root.current && String(root.current.temperature).indexOf("°F") >= 0

    readonly property string unit: root.fahrenheit ? "imperial" : "metric"
    readonly property string unitSym: root.fahrenheit ? "°F" : "°C"
    readonly property string windUnit: root.fahrenheit ? "mph" : "km/h"
    readonly property bool isReady: Host.Weather.hasData
    readonly property bool isLoading: Host.Weather.status === "loading"

    // A tenth of a degree, in the configured unit.
    readonly property string currentTemp: {
        if (!root.current) return "";
        const c = Number(root.current.tempC);
        return (root.fahrenheit ? c * 9 / 5 + 32 : c).toFixed(1);
    }
    readonly property string currentTempFormatted: root.currentTemp !== "" ? root.currentTemp + root.unitSym : "--°"
    readonly property string currentIcon: root.current ? root.glyph(root.current.code, root.current.isDay) : ""
    readonly property color currentHex: root.current ? root.tint(root.current.code, root.current.isDay) : ThemeBackend.yellow
    readonly property var forecast: root.data.forecast
    readonly property int currentCode: root.current ? root.current.code : -1
    readonly property int currentIsDay: root.current && !root.current.isDay ? 0 : 1

    // Upstream's WMO buckets: sunny/clear, cloudy, mist, rain, snow, storm.
    function bucket(code, isDay) {
        if (code === 0) return isDay ? "sunny" : "clear";
        if (code >= 1 && code <= 3) return "cloudy";
        if (code === 45 || code === 48) return "mist";
        if ((code >= 51 && code <= 57) || (code >= 61 && code <= 67) || (code >= 80 && code <= 82)) return "rainy";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "snow";
        if (code === 95 || code === 96 || code === 99) return "storm";
        return "unknown";
    }

    function glyph(code, isDay) {
        switch (root.bucket(code, isDay)) {
        case "sunny": return String.fromCodePoint(0xF185);
        case "clear": return String.fromCodePoint(0xF186);
        case "mist":  return String.fromCodePoint(0xF0591);
        case "rainy": return String.fromCodePoint(0xF0597);
        case "snow":  return String.fromCodePoint(0xF2DC);
        case "storm": return String.fromCodePoint(0xF0E7);
        }
        return String.fromCodePoint(0xF0C2);
    }

    function tint(code, isDay) {
        switch (root.bucket(code, isDay)) {
        case "sunny":
        case "storm": return ThemeBackend.yellow;
        case "clear": return ThemeBackend.mauve;
        case "mist":
        case "rainy": return ThemeBackend.sapphire;
        case "snow":  return ThemeBackend.text;
        }
        return ThemeBackend.subtext1;
    }

    function dayRecord(i, day) {
        const date = new Date();
        date.setDate(date.getDate() + i);
        const loc = Qt.locale(I18n.qtLocaleName);
        const today = i === 0 && root.current;
        const kind = root.bucket(day.code, true);
        let hourly = [];
        if (i === 0) {
            const hours = root.frame.hourly || [];
            for (let h = 0; h < hours.length; h += 3)
                hourly.push({
                    time: hours[h].hour + ":00",
                    temp: String(hours[h].temp),
                    icon: root.glyph(hours[h].code, hours[h].isDay),
                    hex: String(root.tint(hours[h].code, hours[h].isDay))
                });
        }
        return {
            id: String(i),
            day: date.toLocaleDateString(loc, "ddd"),
            day_full: date.toLocaleDateString(loc, "dddd"),
            date: date.toLocaleDateString(loc, "d MMM"),
            max: String(day.hi),
            min: String(day.lo),
            feels_like: today ? String(root.current.feels) : "--",
            wind: today ? String(root.current.windValue) : "--",
            humidity: today ? String(root.current.humidity) : "--",
            pop: today ? String(root.current.precipProb) : "--",
            icon: root.glyph(day.code, true),
            hex: String(root.tint(day.code, true)),
            desc: I18n.t("weather.desc." + kind),
            hourly: hourly
        };
    }

    // The record shape the upstream weather.sh wrote; forecast is always an
    // array because the calendar reads it unguarded.
    readonly property var data: {
        const days = root.frame.daily || [];
        let out = [];
        for (let i = 0; i < Math.min(5, days.length); i++)
            out.push(root.dayRecord(i, days[i]));
        return {
            offline: !root.isReady,
            city: Host.Weather.city,
            unit: root.unit,
            unit_sym: root.unitSym,
            current_temp: root.currentTemp,
            current_temp_formatted: root.currentTempFormatted,
            current_feels_like: root.current ? String(root.current.feels) : "",
            current_icon: root.currentIcon,
            current_hex: String(root.currentHex),
            forecast: out
        };
    }

    // The daemon polls on its own cadence; a refresh only re-kicks a failed fetch.
    function refresh() {
        if (Host.Weather.status === "error")
            Host.Weather.retry();
    }

    function forceFetch() {
        Host.Weather.retry();
        return root.data;
    }

    function getData() {
        return root.data;
    }
}
