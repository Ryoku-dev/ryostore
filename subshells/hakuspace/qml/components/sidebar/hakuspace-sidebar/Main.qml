import QtQuick
import "../../../hakuspace/services"
import "../../../hakuspace/components/hakumenu" as HakuMenu

// Ryoku control menu (Super+Escape) as HakuSpace's Control Center: upstream's
// toggle grid with the Wi-Fi and Bluetooth lists, sliders, power and profile, drawn in
// Ryoku's sidebar card in HakuSpace's colours.
Item {
    id: root
    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "top-left"
    signal closeRequested()
    implicitWidth: Math.round(420 * us)
    implicitHeight: Math.round(470 * us)
    Rectangle { anchors.fill: parent; radius: Theme.largeRadius; color: Theme.surface }
    HakuMenu.ControlCenter {
        anchors.fill: parent
        anchors.margins: Theme.pad
        focus: root.active
        onCloseRequested: root.closeRequested()
        onActionRequested: key => {
            if (key === "wallpaper") UiState.openWallpaperWorkspace(root.screen ? root.screen.name : "")
            else UiState.openSettings(root.screen ? root.screen.name : "")
            root.closeRequested()
        }
        onSettingsRequested: category => { root.closeRequested(); UiState.openSettings(root.screen ? root.screen.name : "", category) }
        onPowerActionRequested: id => { root.closeRequested(); RyokuSession.power(id) }
    }
}
