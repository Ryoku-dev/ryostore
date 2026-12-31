import QtQuick
import "../../../shared"

StrataLauncherBody {
    implicitWidth: 720
    implicitHeight: 250
    property var settings: ({})
    signal editRequested(string key, var value)
    query: ""
    entries: [
        { name: "Kitty", comment: "GPU terminal emulator", icon: "kitty" },
        { name: "Zed", comment: "Code editor", icon: "zed" },
        { name: "Ryoku Settings", comment: "System settings", icon: "preferences-system" },
        { name: "Vesktop", comment: "Discord client", icon: "discord" }
    ]
}
