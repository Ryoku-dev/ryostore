import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "../../Core"
import "../../Core/Components"
import "../../Core/Services"
import shell.services as Ryoku

Item {
    id: root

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
    property alias initialFocusItem: shotView
    readonly property int buttonWidth: 64
    readonly property int buttonHeight: Constants.size5Xl

    function hideWidget() {
        if (root.widget && typeof root.widget.close === "function")
            root.widget.close();
        else if (root.widget && root.widget.close !== undefined)
            root.widget.close();
        else if (root.widget && root.widget.isOpen !== undefined)
            root.widget.isOpen = false;
        AppState.activeWidget = "";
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

    function resetScreenCapture() {
        shotView.currentIndex = 0;
        shotView.forceActiveFocus();
    }

    implicitWidth: buttonWidth * root.shotModel.length
    implicitHeight: buttonHeight
    width: implicitWidth
    height: implicitHeight
    Keys.forwardTo: [shotView]
    Keys.onEscapePressed: {
        root.hideWidget();
    }
    Component.onCompleted: {
        resetScreenCapture();
    }

    Connections {
        function onRunningChanged() {
            if (RecorderService.running)
                root.hideWidget();

        }

        target: RecorderService
    }

    ActionMenu {
        id: shotView

        anchors.fill: parent
        actionModel: root.shotModel
        onActionTriggered: (index) => {
            let item = root.shotModel[index];
            if (item.actionType === "shot") {
                root.runShot(item.shotMode);
            } else if (item.actionType === "record") {
                if (item.shotMode === "record_area")
                    RecorderService.toggle(["-s", "-r"]);
                else if (item.shotMode === "record_full")
                    RecorderService.toggle(["-s"]);
                else
                    RecorderService.toggle();
                root.hideWidget();
            }
        }
    }

}
