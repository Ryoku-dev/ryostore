import QtQuick
import "../../../shared"

LauncherBody {
    implicitWidth: 720
    implicitHeight: 250
    property var settings: ({})
    signal editRequested(string key, var value)
    query: "term"
    entries: [{name:"Terminal"}, {name:"Terminal preferences"}]
}
