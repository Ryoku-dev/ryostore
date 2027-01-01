pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Current weather and the next eight hours from Open-Meteo (no key needed).
Singleton {
    id: root

    property bool ready: false
    property real temp: 0
    property real feels: 0
    property real humidity: 0
    property real wind: 0
    property real rainChance: 0
    property int code: 0
    property bool isDay: true
    property var hours: []          // [{ time: Date, temp, code }]
    property string error: ""

    readonly property string unit: Settings.o.units === "f" ? "°F" : "°C"
    readonly property string icon: root.iconFor(root.code, root.isDay)

    // WMO weather codes → condition key (translated in I18n) and icon.
    function conditionKey(c) {
        if (c === 0)
            return "w_clear";
        if (c <= 2)
            return "w_partly";
        if (c === 3)
            return "w_cloudy";
        if (c === 45 || c === 48)
            return "w_fog";
        if (c >= 51 && c <= 57)
            return "w_drizzle";
        if ((c >= 61 && c <= 67) || (c >= 80 && c <= 82))
            return "w_rain";
        if ((c >= 71 && c <= 77) || c === 85 || c === 86)
            return "w_snow";
        if (c >= 95)
            return "w_storm";
        return "w_cloudy";
    }
    // What the engraved bar's sky shows of it, each 0..1.
    readonly property var sky: root.skyFor(root.ready ? root.code : 0)
    function skyFor(c) {
        const k = root.conditionKey(c);
        const hard = [55, 57, 65, 67, 75, 82, 86, 96, 99].includes(c), light = [51, 56, 61, 66, 71, 80, 85].includes(c);
        const much = hard ? 1 : (light ? 0.4 : 0.7);
        return {
            cloud: ({ "w_clear": 0, "w_partly": c === 1 ? 0.25 : 0.5, "w_cloudy": 0.85, "w_fog": 0.3, "w_drizzle": 0.75, "w_rain": 0.9, "w_snow": 0.8, "w_storm": 1 })[k] ?? 0,
            rain: k === "w_drizzle" ? 0.3 * much + 0.1 : (k === "w_rain" ? much : (k === "w_storm" ? Math.max(0.8, much) : 0)),
            snow: k === "w_snow" ? much : 0,
            storm: k === "w_storm" ? 1 : 0,
            fog: k === "w_fog" ? 1 : 0
        };
    }
    function iconFor(c, day) {
        const k = root.conditionKey(c);
        return ({
                "w_clear": day ? "sun" : "moon",
                "w_partly": "cloudSun",
                "w_cloudy": "cloud",
                "w_fog": "fog",
                "w_drizzle": "rain",
                "w_rain": "rain",
                "w_snow": "snow",
                "w_storm": "storm"
            })[k] ?? "cloud";
    }

    function refresh() {
        // The settings file is read by now; an empty city is a first start.
        if (Settings.o.city === "")
            return root.guess();
        root.askedAt = Date.now();
        const lat = Settings.o.latitude, lon = Settings.o.longitude;
        const f = Settings.o.units === "f";
        const url = "https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day" + "&hourly=temperature_2m,weather_code,precipitation_probability&forecast_hours=12&timezone=auto" + (f ? "&temperature_unit=fahrenheit&wind_speed_unit=mph" : "&wind_speed_unit=kmh");
        fetch.run(["curl", "-sf", "--max-time", "10", url], text => {
            let d;
            try {
                d = JSON.parse(text);
            } catch (e) {
                // Not an answer: asked again soon, not in a quarter of an hour.
                root.error = "offline";
                root.askedAt = 0;
                again.interval = Math.min(15 * 60 * 1000, again.interval * 2);
                again.restart();
                return;
            }
            const c = d.current ?? {};
            root.temp = c.temperature_2m ?? 0;
            root.feels = c.apparent_temperature ?? 0;
            root.humidity = c.relative_humidity_2m ?? 0;
            root.wind = c.wind_speed_10m ?? 0;
            root.code = c.weather_code ?? 0;
            root.isDay = (c.is_day ?? 1) === 1;
            const h = d.hourly ?? {};
            const out = [];
            const times = h.time ?? [];
            for (let i = 0; i < times.length && out.length < 8; i++) {
                out.push({
                    time: new Date(times[i]),
                    temp: h.temperature_2m[i],
                    code: h.weather_code[i]
                });
            }
            root.rainChance = (h.precipitation_probability ?? [0])[0] ?? 0;
            root.hours = out;
            root.error = "";
            root.ready = true;
            again.stop();
            again.interval = 15000;
        });
    }

    // Before a city is chosen: the one this computer's time zone is named
    // after, with the coordinates the system's own table has for it. Nothing
    // is asked of anybody. Without that table the sun follows the time zone
    // and there is no weather until a city is set.
    function guess() {
        guesser.run(["sh", "-c", "z=${TZ#:}; case $z in */*) ;; *) z=$(readlink -f /etc/localtime | sed 's|.*/zoneinfo/||');; esac; case $z in */*) ;; *) z=$(cat /etc/timezone 2>/dev/null);; esac; for t in zone1970.tab zone.tab; do for d in /usr/share/zoneinfo /etc/zoneinfo /run/current-system/sw/share/zoneinfo; do [ -r \"$d/$t\" ] && awk -F'\\t' -v z=\"$z\" '$3 == z {print $1 \"\\t\" $2 \"\\t\" $3; exit}' \"$d/$t\"; done; done | head -n1"], text => {
            if (Settings.o.city !== "")
                return;
            const p = String(text).trim().split("\t");
            const c = (p[1] ?? "").match(/^([+-])(\d{2})(\d{2})(\d{2})?([+-])(\d{3})(\d{2})(\d{2})?$/);
            if (!c) {
                root.error = "nocity";
                Settings.o.longitude = Math.round(-new Date().getTimezoneOffset() / 4);
                return;
            }
            const deg = (sign, d, m, s) => (sign === "-" ? -1 : 1) * Math.round((Number(d) + Number(m) / 60 + Number(s ?? 0) / 3600) * 10000) / 10000;
            Settings.o.latitude = deg(c[1], c[2], c[3], c[4]);
            Settings.o.longitude = deg(c[5], c[6], c[7], c[8]);
            if (p[0].split(",")[0] === "US")
                Settings.o.units = "f";
            Settings.o.city = p[2].split("/").pop().replace(/_/g, " ");
            root.refresh();
        });
    }

    // City name → coordinates, then refresh. What went wrong is said beside
    // the field: "" while nothing did.
    property string searched: ""
    function locate(name) {
        const q = encodeURIComponent(String(name).trim());
        if (q === "")
            return;
        root.searched = "";
        geo.run(["curl", "-sf", "--max-time", "10", "https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + q + "&language=" + I18n.lang], text => {
            try {
                const r = JSON.parse(text).results?.[0];
                if (!r) {
                    root.searched = "cityNone";
                    return;
                }
                Settings.o.city = r.name;
                Settings.o.latitude = r.latitude;
                Settings.o.longitude = r.longitude;
                root.refresh();
            } catch (e) {
                root.searched = "weatherOffline";
            }
        });
    }

    Cmd {
        id: fetch
    }
    Cmd {
        id: geo
    }
    Cmd {
        id: guesser
    }

    Timer {
        interval: 15 * 60 * 1000
        repeat: true
        // Not while nobody is there to read it; coming back asks again only
        // if the last answer is old.
        running: root.wanted
        triggeredOnStart: true
        onTriggered: {
            if (Date.now() - root.askedAt > 14 * 60 * 1000)
                root.refresh();
        }
    }
    Timer {
        id: again
        interval: 15000
        onTriggered: if (root.wanted)
            root.refresh()
    }
    readonly property bool wanted: ShellState.panelOpen || !AmbientClock.resting
    property real askedAt: 0

    Connections {
        target: Settings.o
        function onUnitsChanged() {
            root.refresh();
        }
        function onLatitudeChanged() {
            moved.restart();
        }
        function onLongitudeChanged() {
            moved.restart();
        }
    }
    // Another place, from a copy put back or a file: once for both numbers.
    Timer {
        id: moved
        interval: 600
        onTriggered: root.refresh()
    }
}
