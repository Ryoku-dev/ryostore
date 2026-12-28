import inir
import QtQuick
import Quickshell
import inir.services
import inir.modules.waffle.looks

OSDValue {
    id: root
    property var screen: root.QsWindow.window?.screen
    property var brightnessMonitor: screen ? Brightness.getMonitorForScreen(screen) : null
    iconName: "weather-sunny"
    label: Translation.tr("Brightness")
    value: brightnessMonitor?.brightness ?? 0
    showNumber: true

    adjustable: brightnessMonitor?.ready ?? false
    onSetLevel: level => brightnessMonitor?.setBrightness(level)

    Connections {
        target: Brightness
        function onBrightnessChanged() {
            root.timer.restart();
        }
    }
}
