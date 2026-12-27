import "Components"
import QtQuick
import "../../Core"
import "../../Core/Services"
import shell.services as Ryoku

Item {
    id: root

    readonly property int outerRadius: DisplayProfileService.gameModeActive ? 0 : Constants.sizeXl
    property var widget: null
    property alias initialFocusItem: root
    readonly property bool hidden: controller.hidden
    readonly property bool counting: controller.phase === "countdown"
    readonly property bool pendingPhoto: controller.pendingPhoto
    readonly property alias controllerRef: controller

    function cancel() {
        controller.cancel();
    }

    function close() {
        controller.cancel();
        AppState.closeWidget("screenshot");
    }

    // Ryoku: shots go through Ryoku.Capture (the shell's own selection overlays
    // and save prefs); OCR through ryoshot's OCR action. The 3s modes latch a
    // 3s delay into shoot() and restore the user's delay right after.
    function runShot(mode) {
        if (mode === "ocr") {
            Quickshell.execDetached(["env", "RYOSHOT_ACTION=ocr", "ryoku-cmd-ryoshot"]);
        } else {
            const base = mode.endsWith("_3s") ? mode.slice(0, -3) : mode;
            const prevDelay = Ryoku.Capture.delay;
            if (base !== mode)
                Ryoku.Capture.delay = 3;
            Ryoku.Capture.shoot(base === "full" ? "all" : (base === "area" ? "region" : base));
            Ryoku.Capture.delay = prevDelay;
        }
        root.hideWidget();
    }

    CaptureController {
        id: controller

        onDismiss: root.close()
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.bg, 0)
        radius: root.outerRadius
        border.color: Theme.border
        border.width: Constants.hairline
    }

    CaptureToolbar {
        id: toolbar

        anchors.centerIn: parent
        controller: root.controllerRef
        visible: !compact.active
    }

    Loader {
        id: compact

        anchors.centerIn: parent
        active: root.counting || controller.busy
        sourceComponent: root.counting ? countdown : recording
    }

    Component {
        id: countdown

        CaptureCountdown {
            controller: root.controllerRef
        }

    }

    Component {
        id: recording

        RecordingControls {
            controller: root.controllerRef
        }

    }

}
