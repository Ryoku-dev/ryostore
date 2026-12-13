import QtQuick
import Ryoku.Ui.Singletons
import "../Singletons" as Ricelin

AppPage {
    pageId: "weather"
    function reset() { Ricelin.Weather.setCity(""); ShellSettings.patch("weatherUnit", "auto"); }
    AppGroup {
        title: "Location and units"
        AppRow { label: "Town"; sub: "Leave empty to find your location automatically"; key: "weather.city"
            AppField { text: Ricelin.Weather.locationSetting; placeholder: "Automatic location"; onAccepted: v => Ricelin.Weather.setCity(v.trim()) }
        }
        AppRow { label: "Temperature unit"; sub: "Used across the desktop"; key: "weather.unit"
            AppSeg { options: [{label:"Auto",value:"auto"},{label:"°C",value:"celsius"},{label:"°F",value:"fahrenheit"}]; value: ShellSettings.get("weatherUnit", "auto"); onPicked: v => ShellSettings.patch("weatherUnit", v) }
        }
    }
}
