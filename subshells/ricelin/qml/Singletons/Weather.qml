pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Platform
import "../lib/weather-migration.js" as Migration

Singleton {
    id: root
    property bool migrating: false
    readonly property string locationSetting: ShellSettings.get("weatherLocation", Flags.weatherCity)
    function migrate() {
        if (!ShellSettings.ready || root.migrating) return;
        const city = Migration.locationFor(ShellSettings.data, Flags.weatherCity, Flags.weatherMigrated);
        if (city === null) return;
        root.migrating = true;
        ShellSettings.patch("weatherLocation", city, ok => {
            root.migrating = false;
            if (ok) Flags.weatherMigrated = true;
        });
    }
    Component.onCompleted: Qt.callLater(root.migrate)
    Connections {
        target: ShellSettings
        function onReadyChanged() { root.migrate(); }
        function onChanged() { root.migrate(); }
    }

    readonly property int tempNow: Platform.Weather.tempNow
    readonly property int codeNow: Platform.Weather.current ? Platform.Weather.current.code : 0
    readonly property int humidity: Platform.Weather.humidity
    readonly property bool isDay: Platform.Weather.isDay
    readonly property string city: Platform.Weather.city
    readonly property var hourly: Platform.Weather.hourly
    readonly property var daily: Platform.Weather.daily.map(day => ({day: day.label || day.day || "", code: day.code || 0, temp: day.high ?? day.temp ?? 0}))
    readonly property bool ready: Platform.Weather.available
    function glyphFor(code, day) {
        if (code === 0)
            return day ? "sun" : "moon";
        if (code <= 3)
            return "cloud";
        if (code === 45 || code === 48)
            return "cloud-fog";
        if (code >= 95)
            return "cloud-lightning";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86)
            return "cloud-snow";
        if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82))
            return "cloud-rain";
        return "cloud";
    }

    /** Short english word for a WMO weather code, for labels and accessibility. */
    function labelFor(code) {
        if (code === 0)
            return "Clear";
        if (code <= 3)
            return "Cloudy";
        if (code === 45 || code === 48)
            return "Fog";
        if (code >= 95)
            return "Thunder";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86)
            return "Snow";
        if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82))
            return "Rain";
        return "Cloudy";
    }

    function setCity(value) { ShellSettings.patch("weatherLocation", value); }
}
