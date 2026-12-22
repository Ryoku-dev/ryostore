import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Ryoku.Ui.Singletons
import "../../../services"
import ".." as ActionMenu
import "../../ui" as UI

ActionMenu.ActionMenuPage {
    id: root

    title: "Exit Session"
    subtitle: "Active processes will be terminated"
    icon: "󰍃"
    geometryProfile: "exitReport"

    property bool fromPower: false
    property var processItems: []
    property bool reportLoading: true
    property string reportError: ""
    property int selectedActionIndex: 0 // 0: Cancel, 1: Exit Anyway
    property bool exiting: false

    Component.onCompleted: {
        Bus.call("processes.snapshot", {}, function(ok, result, error) {
            if (!root) return;
            root.reportLoading = false;
            if (!ok || !result || !result.processes) {
                root.reportError = error || "Process report unavailable";
                return;
            }
            var groups = Object.create(null);
            for (var i = 0; i < result.processes.length; i++) {
                var process = result.processes[i];
                var name = String(process.name || "Unknown");
                if (!groups[name]) groups[name] = {comm: name, count: 0, bytes: 0};
                groups[name].count++;
                groups[name].bytes += Math.max(0, Number(process.rss) || 0);
            }
            var items = Object.keys(groups).map(function(name) {
                var group = groups[name];
                var mib = group.bytes / 1048576;
                return {comm: group.comm, pids: group.count + " pids",
                        ram: mib.toFixed(1) + " MiB", highRam: mib >= 300, bytes: group.bytes};
            });
            items.sort(function(a, b) { return b.bytes - a.bytes || a.comm.localeCompare(b.comm); });
            root.processItems = items;
        });
    }

    // Aborts session termination and returns to previous menu or closes layer.
    function doCancel() {
        if (root.canGoBack) {
            root.requestBack();
        } else {
            root.requestClose();
        }
    }

    function doExit() {
        if (root.exiting) return;
        root.exiting = true;
        RyokuSession.power("logout");
        root.requestClose();
    }

    onScrollPrevious: {
        root.selectedActionIndex = Math.max(0, root.selectedActionIndex - 1);
    }

    onScrollNext: {
        root.selectedActionIndex = Math.min(1, root.selectedActionIndex + 1);
    }

    Keys.onLeftPressed: event => {
        root.selectedActionIndex = Math.max(0, root.selectedActionIndex - 1);
        event.accepted = true;
    }

    Keys.onRightPressed: event => {
        root.selectedActionIndex = Math.min(1, root.selectedActionIndex + 1);
        event.accepted = true;
    }

    Keys.onTabPressed: event => {
        root.selectedActionIndex = Math.min(1, root.selectedActionIndex + 1);
        event.accepted = true;
    }

    Keys.onBacktabPressed: event => {
        root.selectedActionIndex = Math.max(0, root.selectedActionIndex - 1);
        event.accepted = true;
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) {
            root.selectedActionIndex = 0;
            event.accepted = true;
        } else if (event.key === Qt.Key_End) {
            root.selectedActionIndex = 1;
            event.accepted = true;
        }
    }

    // Triggers execution or cancellation depending on selected button index.
    function activateCurrent() {
        if (root.selectedActionIndex === 1) doExit();
        else doCancel();
    }

    Keys.onReturnPressed: event => {
        activateCurrent();
        event.accepted = true;
    }

    Keys.onEnterPressed: event => {
        activateCurrent();
        event.accepted = true;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.actionLayerSectionSpacing

        // Process report table header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(Theme.actionLayerExitHeaderHeight, Theme.fontSize * 2.5)
            radius: Math.max(6, Math.round(Theme.radius * 0.5))
            color: Qt.alpha(Theme.overlayInk, 0.04)

            Item {
                id: headerCols
                anchors.fill: parent
                anchors.leftMargin: Theme.actionLayerButtonPaddingX
                anchors.rightMargin: Theme.actionLayerButtonPaddingX

                readonly property real colAppWidth: Math.floor(width * 0.50)
                readonly property real colInstWidth: Math.floor(width * 0.25)
                readonly property real colMemWidth: width - colAppWidth - colInstWidth

                Text {
                    x: 0
                    width: parent.colAppWidth
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Application"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: Font.DemiBold
                    color: Theme.fgMuted
                    elide: Text.ElideRight
                }

                Text {
                    x: parent.colAppWidth
                    width: parent.colInstWidth
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: "Instances"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: Font.DemiBold
                    color: Theme.fgMuted
                }

                Text {
                    x: parent.colAppWidth + parent.colInstWidth
                    width: parent.colMemWidth
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    text: "Memory"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: Font.DemiBold
                    color: Theme.fgMuted
                }
            }
        }

        // Scrollable process report
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radius
            color: Theme.surfaceQuiet
            clip: true

            Text {
                visible: root.reportLoading || root.reportError !== ""
                anchors.centerIn: parent
                text: root.reportLoading ? "Scanning active processes..." : root.reportError
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 1
                color: Theme.fgMuted
            }

            ListView {
                id: processList
                anchors.fill: parent
                anchors.margins: Theme.spaceSm
                bottomMargin: Theme.spaceSm
                spacing: Theme.actionLayerListSpacing
                clip: true
                model: root.processItems

                ScrollBar.vertical: UI.ScrollBar {
                    id: vbar
                }

                delegate: Rectangle {
                    width: processList.width - vbar.reservedGutter
                    height: Theme.actionLayerExitRowHeight
                    radius: Math.max(6, Math.round(Theme.radius * 0.5))
                    color: index % 2 === 0 ? "transparent" : Qt.alpha(Theme.overlayInk, 0.03)

                    Item {
                        id: rowCols
                        anchors.fill: parent
                        anchors.leftMargin: Theme.actionLayerButtonPaddingX
                        anchors.rightMargin: Theme.actionLayerButtonPaddingX

                        readonly property real colAppWidth: Math.floor(width * 0.50)
                        readonly property real colInstWidth: Math.floor(width * 0.25)
                        readonly property real colMemWidth: width - colAppWidth - colInstWidth

                        Text {
                            x: 0
                            width: parent.colAppWidth
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.comm
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize + 2
                            font.weight: modelData.highRam ? Font.DemiBold : Font.Medium
                            color: modelData.highRam ? Theme.danger : Theme.fg
                            elide: Text.ElideRight
                        }

                        Text {
                            x: parent.colAppWidth
                            width: parent.colInstWidth
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData.pids
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize + 1
                            color: Theme.fgMuted
                        }

                        Item {
                            x: parent.colAppWidth + parent.colInstWidth
                            width: parent.colMemWidth
                            height: parent.height

                            Row {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 6

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.ram
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize + 1
                                    font.weight: modelData.highRam ? Font.DemiBold : Font.Normal
                                    color: modelData.highRam ? Theme.danger : Theme.fgDim
                                }

                                Rectangle {
                                    visible: modelData.highRam
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitWidth: 8
                                    implicitHeight: 8
                                    radius: 4
                                    color: Theme.danger
                                }
                            }
                        }
                    }
                }
            }
        }

        // Bottom Action buttons
        RowLayout {
            id: bottomRow
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.actionLayerRowHeight
            spacing: Theme.actionLayerPowerSpacing

            ActionMenu.ActionMenuSelectionPill {
                id: selectionPill
                z: -1
                targetItem: root.selectedActionIndex === 1 ? exitBtn : cancelBtn
                parent: root.contentItem
                coordinateSpace: root.contentItem
            }

            Item { Layout.fillWidth: true }

            ActionMenu.ActionMenuButton {
                id: cancelBtn
                z: 1
                centered: true
                labelFontSize: Theme.fontSize + 2
                labelFontWeight: Font.DemiBold
                Layout.preferredWidth: Math.max(Theme.actionLayerExitButtonMinWidth, Theme.fontSize * 13)
                Layout.preferredHeight: Theme.actionLayerRowHeight
                radius: Theme.radius
                selected: root.selectedActionIndex === 0
                focused: selected
                selectedOverridesHover: true

                idleColor: (selected || focused) ? "transparent" : Theme.surfaceSubtle(1.18)
                hoverColor: (selected || focused) ? "transparent" : Theme.surfaceSubtle(1.35)
                pressedColor: (selected || focused) ? "transparent" : Theme.surfaceSubtle(1.55)
                selectedColor: "transparent"
                focusColor: "transparent"

                foregroundColor: (selected || focused) ? Theme.onAccentColor : Theme.fg
                hoverForegroundColor: (selected || focused) ? Theme.onAccentColor : Theme.fg
                selectedForegroundColor: Theme.onAccentColor

                label: "Cancel"
                onPointerSelected: {
                    if (hovered) {
                        root.selectedActionIndex = 0;
                    }
                }
                onClicked: {
                    root.selectedActionIndex = 0;
                    doCancel();
                }
            }

            ActionMenu.ActionMenuButton {
                id: exitBtn
                z: 1
                danger: true
                centered: true
                labelFontSize: Theme.fontSize + 2
                labelFontWeight: Font.DemiBold
                Layout.preferredWidth: Math.max(Theme.actionLayerExitButtonMinWidth + 24, Theme.fontSize * 15)
                Layout.preferredHeight: Theme.actionLayerRowHeight
                radius: Theme.radius
                selected: root.selectedActionIndex === 1
                focused: selected
                selectedOverridesHover: true

                idleColor: (selected || focused) ? "transparent" : Theme.dangerBg
                hoverColor: (selected || focused) ? "transparent" : Qt.alpha(Theme.danger, 0.35)
                pressedColor: (selected || focused) ? "transparent" : Qt.alpha(Theme.danger, 0.5)
                selectedColor: "transparent"
                focusColor: "transparent"

                foregroundColor: (selected || focused) ? Theme.onDangerColor : Theme.danger
                hoverForegroundColor: Theme.onDangerColor
                selectedForegroundColor: Theme.onDangerColor

                label: "Exit Anyway"
                onPointerSelected: {
                    if (hovered) {
                        root.selectedActionIndex = 1;
                    }
                }
                onClicked: {
                    root.selectedActionIndex = 1;
                    doExit();
                }
            }
        }
    }
}
