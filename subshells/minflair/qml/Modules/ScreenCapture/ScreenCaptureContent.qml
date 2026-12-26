import "Components"
import QtQuick
import "../../Core"
import "../../Core/Services"
import shell.services as Ryoku

Item {
    id: root

    readonly property int outerRadius: DisplayProfileService.gameModeActive ? 0 : Constants.sizeXl
    property var widget: null
    property var shotModel: {
        let items = [{
            "label": "Full Screen",
            "icon": "monitor",
            "shotMode": "full",
            "actionType": "shot"
        }, {
            "label": "Full (3s)",
            "icon": "clock",
            "shotMode": "full_3s",
            "actionType": "shot"
        }, {
            "label": "Select Area",
            "icon": "screenshot-area",
            "shotMode": "area",
            "actionType": "shot"
        }, {
            "label": "Area (3s)",
            "icon": "3s",
            "shotMode": "area_3s",
            "actionType": "shot"
        }, {
            "label": "Current Window",
            "icon": "window",
            "shotMode": "window",
            "actionType": "shot"
        }, {
            "label": "Extract Text",
            "icon": "ocr",
            "shotMode": "ocr",
            "actionType": "shot"
        }];
        if (RecorderService.running || RecorderService.pending) {
            items.push({
                "label": RecorderService.niriState === "stopping" ? "Finishing" : (RecorderService.running ? "Stop Record" : "Cancel Record"),
                "icon": "player-stop",
                "shotMode": "stop_record",
                "actionType": "record"
            });
        } else {
            items.push({
                "label": "Record Area",
                "icon": "record-area",
                "shotMode": "record_area",
                "actionType": "record"
            });
            items.push({
                "label": "Record Full",
                "icon": "record-icon",
                "shotMode": "record_full",
                "actionType": "record"
            });
        }
        return items;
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
        Quickshell.execDetached(["bash", scriptPath, mode]);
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
