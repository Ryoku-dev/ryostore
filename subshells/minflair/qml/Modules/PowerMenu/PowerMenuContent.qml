import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../Core"
import "../../Core/Components"
import "../../Core/Services"

Item {
    id: root

    property var widget: null
    readonly property string lockScript: Quickshell.shellDir + "/Scripts/system/lock-session.sh"
    property var menuModel: [{
        "id": "lock",
        "label": "Lock",
        "icon": "lock",
        "confirm": false
    }, {
        "id": "suspend",
        "label": "Suspend",
        "icon": "moon",
        "confirm": true
    }, {
        "id": "logout",
        "label": "Logout",
        "icon": "logout",
        "confirm": true
    }, {
        "id": "reboot",
        "label": "Reboot",
        "icon": "reload",
        "confirm": true
    }, {
        "id": "shutdown",
        "label": "Shutdown",
        "icon": "power",
        "confirm": true
    }]
    property int pendingActionIndex: -1
    property alias initialFocusItem: menuView
    readonly property int buttonWidth: 64
    readonly property int buttonHeight: Constants.size5Xl

    function closeWidget() {
        if (root.widget && typeof root.widget.close === "function")
            root.widget.close();
        else if (root.widget && root.widget.close !== undefined)
            root.widget.close();
        else if (root.widget && root.widget.isOpen !== undefined)
            root.widget.isOpen = false;
        if (!SettingsService.barEdgeMode)
            AppState.activeWidget = "";

        root.pendingActionIndex = -1;
    }

    function runAction(index) {
        if (index >= 0 && index < root.menuModel.length) {
            let modelData = root.menuModel[index];
            if (modelData.confirm) {
                root.pendingActionIndex = index;
            } else {
                Ryoku.SessionActions.run(modelData.id);
                root.closeWidget();
            }
        }
    }

    function resetPowerMenu() {
        root.pendingActionIndex = -1;
        menuView.currentIndex = 0;
        menuView.forceActiveFocus();
    }

    implicitWidth: buttonWidth * root.menuModel.length + Math.max(0, root.menuModel.length - 1) * Constants.sizeXs
    implicitHeight: buttonHeight
    width: implicitWidth
    height: implicitHeight
    Component.onCompleted: {
        resetPowerMenu();
    }
    onPendingActionIndexChanged: {
        if (pendingActionIndex === -1) {
            menuView.forceActiveFocus();
        } else {
            confirmMenu.currentIndex = 0;
            confirmMenu.forceActiveFocus();
        }
    }

    ActionMenu {
        id: menuView

        anchors.fill: parent
        visible: opacity > 0
        opacity: root.pendingActionIndex === -1 ? 1 : 0
        scale: root.pendingActionIndex === -1 ? 1 : 0.95
        enabled: root.pendingActionIndex === -1
        actionModel: root.menuModel
        onActionTriggered: (index) => {
            root.runAction(index);
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Constants.animNormal
                easing.type: Easing.OutCubic
            }

        }

        Behavior on scale {
            NumberAnimation {
                duration: Constants.animNormal
                easing.type: Easing.OutBack
            }

        }

    }

    RowLayout {
        id: confirmView

        anchors.fill: parent
        visible: opacity > 0
        opacity: root.pendingActionIndex !== -1 ? 1 : 0
        scale: root.pendingActionIndex !== -1 ? 1 : 0.95
        enabled: root.pendingActionIndex !== -1
        spacing: 0

        Item {
            Layout.preferredWidth: Constants.sizeLg
        }

        ThemedText {
            text: "Confirm " + (root.pendingActionIndex !== -1 ? root.menuModel[root.pendingActionIndex].label : "") + "?"
            font.bold: true
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignLeft
        }

        ActionMenu {
            id: confirmMenu

            actionModel: [{
                "label": "Cancel",
                "icon": "x"
            }, {
                "label": "Confirm",
                "icon": "check"
            }]
            onActionTriggered: (index) => {
                if (index === 1) {
                    let modelData = root.menuModel[root.pendingActionIndex];
                    Ryoku.SessionActions.run(modelData.id);
                    root.closeWidget();
                } else {
                    root.pendingActionIndex = -1;
                }
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Constants.animNormal
                easing.type: Easing.OutCubic
            }

        }

        Behavior on scale {
            NumberAnimation {
                duration: Constants.animNormal
                easing.type: Easing.OutBack
            }

        }

    }

}
