// Ryoku adapter for minflair's WeatherSettings: the weather's place and unit
// are Ryoku Settings'.
import QtQuick
import Quickshell
import "../../../Core/Components"

AppGroup {
    title: "Dashboard Weather"
    showDividers: false

    SettingRowTemplate {
        label: "Location & Units"
        description: "Set in Ryoku Settings, Time & language"

        ThemedButton {
            text: "Open"
            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "time-language"])
        }
    }
}
