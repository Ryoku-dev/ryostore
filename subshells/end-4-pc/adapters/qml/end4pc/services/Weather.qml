pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: the daemon `weather` topic (Ryoku.Weather) owns the fetch,
// location and units, so nothing here talks to the network. `data` keeps the
// upstream field names. wCode is translated from the daemon's WMO code into
// the wttr.in code set that Icons.getWeatherIcon maps.

import Quickshell
import QtQuick
import shell.services as Ryoku

Singleton {
    id: root

    // Ryoku resolves the location in the daemon and publishes no coordinates.
    readonly property bool gpsActive: false
    readonly property var location: ({
        valid: false,
        lat: 0,
        lon: 0
    })

    function wttrCode(wmo) {
        if (wmo === 0) return 113;
        if (wmo === 1 || wmo === 2) return 116;
        if (wmo === 3) return 119;
        if (wmo === 45) return 143;
        if (wmo === 48) return 248;
        if (wmo === 51 || wmo === 53) return 266;
        if (wmo === 55) return 296;
        if (wmo === 56 || wmo === 57) return 281;
        if (wmo === 61) return 296;
        if (wmo === 63) return 302;
        if (wmo === 65) return 308;
        if (wmo === 66 || wmo === 67) return 311;
        if (wmo === 71) return 326;
        if (wmo === 73) return 332;
        if (wmo === 75) return 338;
        if (wmo === 77) return 179;
        if (wmo === 80) return 353;
        if (wmo === 81) return 356;
        if (wmo === 82) return 359;
        if (wmo === 85) return 368;
        if (wmo === 86) return 371;
        if (wmo === 95) return 386;
        if (wmo === 96 || wmo === 99) return 389;
        return 119;
    }

    readonly property var data: {
        const c = Ryoku.Weather.current;
        if (!c) {
            return {
                uv: 0,
                humidity: 0,
                sunrise: 0,
                sunset: 0,
                windDir: 0,
                wCode: 0,
                city: Ryoku.Weather.city,
                description: "",
                cr: "",
                wind: "",
                precip: "",
                visib: "",
                press: "",
                temp: "",
                tempFeelsLike: "",
                lastRefresh: ""
            };
        }
        return {
            uv: c.uvIndex || 0,
            humidity: (c.humidity || 0) + "%",
            sunrise: c.sunrise || "0",
            sunset: c.sunset || "0",
            windDir: c.windDeg || 0,
            wCode: root.wttrCode(c.code),
            city: Ryoku.Weather.city || Ryoku.Weather.location || "City",
            description: c.condition || "",
            cr: (c.precipProb || 0) + "%",
            wind: c.wind ? (c.wind + (c.windUnits ? " " + c.windUnits : "")) : "",
            precip: c.precip || "",
            visib: c.visibility || "",
            press: c.pressure || "",
            temp: c.temperature || "",
            tempFeelsLike: c.feelsLike || "",
            lastRefresh: Ryoku.Weather.updatedAt
        };
    }

    // Asks the daemon to fetch again; the frame arrives on the topic.
    function getData() {
        Ryoku.Weather.retry();
    }
}
