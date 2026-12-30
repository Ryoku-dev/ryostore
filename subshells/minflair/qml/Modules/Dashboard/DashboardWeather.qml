// Ryoku adapter for minflair's DashboardWeather: the daemon's weather instead
// of its own Open-Meteo requests. Place and unit are Ryoku Settings'.
pragma Singleton

import QtQuick
import shell.services as Ryoku

QtObject {
    id: root

    readonly property string city: Ryoku.Weather.city || Ryoku.Weather.location
    readonly property string temperature: Ryoku.Weather.available ? Ryoku.Weather.temp : ""
    // Upstream's icon names, from the same WMO codes.
    readonly property string icon: {
        if (!Ryoku.Weather.available)
            return "";

        const code = Ryoku.Weather.current.code;
        if (code <= 1)
            return Ryoku.Weather.isDay ? "sun" : "moon-stars";
        if (code <= 3)
            return "cloud";
        if (code === 45 || code === 48)
            return "cloud-fog";
        if (code >= 95)
            return "cloud-storm";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86)
            return "cloud-snow";
        return "cloud-rain";
    }
}
