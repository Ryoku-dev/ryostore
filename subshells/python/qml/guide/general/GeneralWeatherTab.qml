import QtQuick
import QtQuick.Layouts
import shell.services as Host
import "../"
import "../../"
import "../../reusables"
import "../../reusables/guide"

// Ryoku: weather comes from Ryoku's daemon weather service (ryoku-shell), which
// owns the fetch, its 15 minute cadence, the place and the unit. The unit row
// changes Ryoku's weather unit; the polling row shows Ryoku's cadence. Ryoku's
// weather service sends no alerts, so the alert rows stay to say so instead of
// storing choices nothing reads.
GuideTab {
    id: weatherTabRoot
    deferredStages: 3

    onVisibleChanged: {
        if (!visible) {
            if (weatherUnitDropdown.isOpen) weatherUnitDropdown.closePopup();
        }
    }

    // Ryoku: Ryoku's weather units; "auto" follows the regional formats, and
    // Ryoku offers no Kelvin.
    readonly property string weatherUnit: String(Host.Config.weatherUnit || "auto")
    property var weatherUnitCodes: ["auto", "celsius", "fahrenheit"]
    property var weatherUnitNames: [
        I18n.t("guide.general.weatherunit.auto", "Automatic"),
        I18n.t("guide.general.weatherunit.celsius", "Celsius"),
        I18n.t("guide.general.weatherunit.fahrenheit", "Fahrenheit")
    ]

    // Ryoku: Ryoku's weather service sends no alerts.
    readonly property bool alertsOn: false

    readonly property var forecastKinds: [
        { key: "rain_soon", title: "Rain soon", desc: "Rain is expected within the next few hours" },
        { key: "snow_soon", title: "Snow soon", desc: "Snow is expected within the next few hours" },
        { key: "heavy_rain", title: "Heavy rain", desc: "Heavy rainfall is forecast" },
        { key: "heavy_snow", title: "Heavy snow", desc: "Heavy snowfall is forecast" },
        { key: "thunderstorm", title: "Thunderstorms", desc: "Thunderstorms are forecast" },
        { key: "ice", title: "Ice", desc: "Icy conditions are forecast" },
        { key: "fog", title: "Fog", desc: "Fog is forecast" },
        { key: "temp_rise", title: "Temperature rise", desc: "The temperature is expected to rise sharply" },
        { key: "temp_drop", title: "Temperature drop", desc: "The temperature is expected to fall sharply" },
        { key: "hot", title: "Heat", desc: "Very high temperatures are forecast" },
        { key: "cold", title: "Cold", desc: "Very low temperatures are forecast" },
        { key: "wind", title: "Strong wind", desc: "Strong winds are forecast" },
        { key: "uv", title: "UV index", desc: "The UV index is expected to be high" },
        { key: "air_quality", title: "Air quality", desc: "Poor air quality is forecast" }
    ]

    // Ryoku: what Ryoku does in place of an upstream control.
    component RyokuNote: Rectangle {
        property var rootObj
        property string text: I18n.t("guide.ryoku.not_offered", "Not offered by Ryoku")
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        implicitWidth: noteText.implicitWidth + rootObj.s(16)
        implicitHeight: rootObj.s(24)
        radius: rootObj.s(6)
        color: Qt.alpha(ThemeBackend.surface1, 0.6)

        Text {
            id: noteText
            anchors.centerIn: parent
            text: parent.text
            font.family: ThemeBackend.fontFamily
            font.pixelSize: parent.rootObj.s(10)
            font.bold: true
            color: ThemeBackend.subtext0
        }
    }

    GuideScrollView {
        rootObj: weatherTabRoot.rootObj

            SettingsBlob {
                // Ryoku: the daemon polls every 15 minutes, a cadence Ryoku sets
                // for everyone; the row says so and shows a fetch in progress.
                SettingsRow {
                    rootObj: weatherTabRoot.rootObj
                    settingId: "weather_polling_interval"
                    searchKeywords: "weather polling refresh update interval minutes frequency"
                    icon: "󰔛"
                    title: I18n.t("guide.general.weatherinterval.title", "Weather polling interval")
                    description: I18n.t("guide.general.weatherinterval.desc", "Polling frequency in minutes")

                    LoaderIcon {
                        Layout.preferredWidth: rootObj.s(28)
                        Layout.preferredHeight: rootObj.s(28)
                        Layout.alignment: Qt.AlignVCenter
                        running: Weather.isLoading
                        visible: Weather.isLoading
                        accentColor: ThemeBackend.mauve
                    }

                    RyokuNote { rootObj: weatherTabRoot.rootObj; text: I18n.t("guide.weather.ryoku.interval", "Every 15 minutes") }
                }

                SettingsRow {
                    rootObj: weatherTabRoot.rootObj
                    settingId: "weather_unit"
                    searchKeywords: "weather unit temperature celsius fahrenheit kelvin metric imperial"
                    icon: "󰔏"
                    title: I18n.t("guide.general.weatherunit.title", "Weather unit")
                    description: I18n.t("guide.general.weatherunit.desc", "Temperature scale for weather displays")

                    Dropdown {
                        id: weatherUnitDropdown
                        implicitWidth: rootObj.s(180)
                        implicitHeight: rootObj.s(32)
                        options: weatherTabRoot.weatherUnitNames
                        currentIndex: {
                            let idx = weatherTabRoot.weatherUnitCodes.indexOf(weatherTabRoot.weatherUnit);
                            return idx !== -1 ? idx : 0;
                        }
                        accentColor: ThemeBackend.mauve
                        baseColor: ThemeBackend.surface0
                        hoverColor: ThemeBackend.surface1
                        dropdownColor: ThemeBackend.surface0
                        borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
                        textColor: ThemeBackend.text
                        activeTextColor: ThemeBackend.crust
                        cornerRadius: ThemeBackend.borderRadius
                        fontPixelSize: rootObj.s(11)
                        onValueChanged: function(index, value) {
                            // Ryoku: Ryoku's weather unit, through its settings seam.
                            Host.Weather.setUnit(weatherTabRoot.weatherUnitCodes[index]);
                        }
                    }
                }
            }

            SettingsBlob {
                SettingsRow {
                    rootObj: weatherTabRoot.rootObj
                    icon: "󰖕"
                    title: I18n.t("guide.weather.enabled.title", "Weather alerts")
                    // Ryoku: says what Ryoku's weather service offers.
                    description: I18n.t("guide.weather.ryoku.alerts_desc", "Ryoku's weather service shows the conditions, UV and air quality, but sends no weather alerts yet")
                    settingId: "weather_alerts_enabled"
                    searchKeywords: "weather alerts notifications warnings forecast rain storm"

                    RyokuNote { rootObj: weatherTabRoot.rootObj }
                }
            }

            Loader {
                Layout.fillWidth: true
                active: weatherTabRoot.deferredStage >= 1
                sourceComponent: SettingsBlob {
                    opacity: weatherTabRoot.alertsOn ? 1.0 : 0.5

                    SettingsRow {
                        rootObj: weatherTabRoot.rootObj
                        icon: "󰖕"
                        title: I18n.t("guide.weather.daily.title", "Twice-daily forecast")
                        description: I18n.t("guide.weather.daily.desc", "Send a morning and evening summary of the day's conditions")
                        settingId: "weather_daily_forecast"
                        searchKeywords: "weather daily forecast morning evening summary briefing"

                        RyokuNote { rootObj: weatherTabRoot.rootObj }
                    }

                    // Ryoku: not included, because it sends the location to
                    // national warning services beyond Ryoku's weather provider.
                    SettingsRow {
                        rootObj: weatherTabRoot.rootObj
                        icon: "󰖕"
                        title: I18n.t("guide.weather.government.title", "Government warnings")
                        description: I18n.t("guide.weather.ryoku.government_desc", "Not included: it would send your location to national warning services")
                        settingId: "weather_government_warnings"
                        searchKeywords: "weather government severe official alerts warnings advisory emergency"

                        RyokuNote { rootObj: weatherTabRoot.rootObj }
                    }

                    SettingsRow {
                        rootObj: weatherTabRoot.rootObj
                        icon: "󰋼"
                        title: I18n.t("guide.weather.government.status.title", "Warning source status")
                        description: I18n.t("guide.weather.government.status.disabled", "Disabled")
                        settingId: "weather_government_status"
                        searchKeywords: "weather warning source status health connection feeds"
                    }
                }
            }

            Loader {
                Layout.fillWidth: true
                active: weatherTabRoot.deferredStage >= 2
                sourceComponent: SettingsBlob {
                    opacity: weatherTabRoot.alertsOn ? 1.0 : 0.5

                    SettingsRow {
                        rootObj: weatherTabRoot.rootObj
                        icon: "󰖔"
                        title: I18n.t("guide.weather.quiet.title", "Quiet hours")
                        description: I18n.t("guide.weather.quiet.desc", "Hold back non-urgent alerts during these hours. Severe government warnings, thunderstorms and ice still arrive")
                        settingId: "weather_quiet_hours"
                        searchKeywords: "weather quiet hours night sleep dnd mute schedule"

                        RyokuNote { rootObj: weatherTabRoot.rootObj }
                    }

                    SettingsRow {
                        rootObj: weatherTabRoot.rootObj
                        icon: "󰔛"
                        title: I18n.t("guide.weather.quiet.range.title", "Quiet period")
                        description: I18n.t("guide.weather.quiet.range.desc", "Drag the handles to choose when alerts are held back")
                        settingId: "weather_quiet_range"
                        searchKeywords: "weather quiet period hours start end range night"

                        RyokuNote { rootObj: weatherTabRoot.rootObj }
                    }
                }
            }

            Loader {
                Layout.fillWidth: true
                active: weatherTabRoot.deferredStage >= 3
                sourceComponent: SettingsBlob {
                    opacity: weatherTabRoot.alertsOn ? 1.0 : 0.5

                    Repeater {
                        model: weatherTabRoot.forecastKinds

                        SettingsRow {
                            required property var modelData

                            rootObj: weatherTabRoot.rootObj
                            icon: "󰖕"
                            title: I18n.t("guide.weather.kinds." + modelData.key + ".title", modelData.title)
                            description: I18n.t("guide.weather.kinds." + modelData.key + ".desc", modelData.desc)
                            settingId: "weather_kind_" + modelData.key
                            searchKeywords: "weather alert forecast " + modelData.key + " " + modelData.title

                            RyokuNote { rootObj: weatherTabRoot.rootObj }
                        }
                    }
                }
            }
        }
    }
