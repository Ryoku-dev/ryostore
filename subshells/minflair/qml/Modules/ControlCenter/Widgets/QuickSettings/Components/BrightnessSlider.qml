// Ryoku adapter for minflair's BrightnessSlider: the brightness.sh get/set
// processes are replaced by Ryoku.Devices (backlight topic, backlight.set).
// Public members kept: brightness, isVisible, setBrightness().
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../../../../Core"
import "../../../../../Core/Components"

ThemedSlider {
    id: root

    // Ryoku: the panel backlight is the daemon's `backlight` topic, set through
    // its `backlight.set` call (Ryoku.Devices); hidden without a backlight.
    property int brightness: Math.max(0, Ryoku.Devices.backlightPct)
    property bool isVisible: true
    property int _pendingBrightness: 0

    function setBrightness(val) {
        let finalVal = Math.max(5, val);
        root._pendingBrightness = finalVal;
        if (!brightnessThrottleTimer.running)
            brightnessThrottleTimer.start();

    }

    visible: Ryoku.Devices.backlightAvailable
    value: root.brightness
    icon: "sun"
    onMoved: (val) => {
        return root.setBrightness(val);
    }
    onIconClicked: root.setBrightness(root.brightness <= 5 ? 100 : 5)

    Timer {
        id: brightnessThrottleTimer

        interval: 35
        repeat: false
        onTriggered: {
            Ryoku.Devices.setBacklight(root._pendingBrightness);
        }
    }

}
