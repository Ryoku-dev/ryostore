pragma Singleton

import QtQuick
import Quickshell
import "../config"
import "../port/i18n"
import "../port/services" as Ryo

// Ryoku: upstream's service located the user through ip-api.com and fetched
// open-meteo itself on a timer. Ryoku's daemon owns weather (location, units,
// refresh), so this keeps upstream's API and reads it from the item's
// Ryoku-backed adapter (port/services/Weather, over shell.services Weather).
// The location is chosen in Ryoku Settings > Time & language.
Singleton {
    id: root

    readonly property string city: Ryo.Weather.city
    readonly property string loc: Ryo.Weather.loc
    readonly property var cc: Ryo.Weather.hasWeather ? {
        weatherCode: Ryo.Weather.weatherCode,
        tempC: Ryo.Weather.tempC,
        feelsLikeC: Ryo.Weather.feelsLikeC,
        humidity: Ryo.Weather.humidity,
        windSpeed: Ryo.Weather.windSpeed,
        isDay: Ryo.Weather.isDay
    } : null
    readonly property list<var> forecast: Ryo.Weather.forecast
    readonly property list<var> hourlyForecast: Ryo.Weather.hourlyForecast

    readonly property string icon: cc ? Ryo.Weather.icon : "cloud_alert"
    readonly property string description: cc ? Ryo.Weather.description : Tr.tr("No weather")
    readonly property string temp: formatTemp(cc?.tempC)
    readonly property string feelsLike: formatTemp(cc?.feelsLikeC)
    readonly property int humidity: cc?.humidity ?? 0
    readonly property real windSpeed: cc?.windSpeed ?? 0
    readonly property string sunrise: Ryo.Weather.sunrise
    readonly property string sunset: Ryo.Weather.sunset

    function formatTemp(temp: var, compact = false): string {
        const unit = GlobalConfig.services.weatherUnits;
        const value = temp !== undefined && temp !== null ? Math.round(Units.toTemperature(temp, unit)) : "--";
        return Units.formatTemp(value, unit, compact);
    }

    // Ryoku's daemon refreshes the forecast itself; a reload asks nothing.
    function reload(): void {
    }

    function getWeatherCondition(code: string): string {
        return Ryo.Weather.getWeatherCondition(Number(code));
    }
}
