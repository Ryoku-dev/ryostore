import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../../../../Core"
import "../../../../../Core/Components"

Rectangle {
    id: root

    property bool expanded: false
    property bool isActive: false
    property var btList: []
    property bool isScanning: false
    property bool timedOut: false
    property bool isVisible: true
    readonly property var pairedList: {
        let res = [];
        for (let i = 0; i < root.btList.length; i++) {
            if (root.btList[i].paired || root.btList[i].connected)
                res.push(root.btList[i]);

        }
        return res;
    }
    readonly property var availableList: {
        let res = [];
        for (let i = 0; i < root.btList.length; i++) {
            if (!root.btList[i].paired && !root.btList[i].connected)
                res.push(root.btList[i]);

        }
        return res;
    }

    signal connect(string mac)
    signal refreshRequested()

    // Ryoku: disconnect / forget act on the BlueZ device through Quickshell.
    function deviceAction(mac, action) {
        const dev = Ryoku.BluetoothPower.devices.find((d) => {
            return d && d.address === mac;
        });
        if (dev)
            dev[action]();
    }

    Layout.fillWidth: true
    Layout.fillHeight: expanded
    implicitHeight: expanded ? Math.max(btListCol.implicitHeight, 80) : 0
    opacity: expanded ? 1 : 0
    visible: opacity > 0
    clip: true
    radius: 0
    color: "transparent"
    border.width: 0

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Constants.sizeSm
        visible: root.expanded && root.btList.length === 0

        Item {
            Layout.alignment: Qt.AlignHCenter
            width: Constants.size2Xl
            height: Constants.size2Xl
            visible: root.isScanning

            SvgIcon {
                anchors.centerIn: parent
                icon: "reload"
                iconColor: Theme.accent
                iconSize: Constants.sizeLg
                flat: true
            }

            RotationAnimation on rotation {
                from: 0
                to: 360
                duration: Constants.animExpressive * 2
                loops: Animation.Infinite
                running: root.expanded && root.isScanning && root.btList.length === 0 && Constants.durationFactor > 0
            }

        }

        SvgIcon {
            Layout.alignment: Qt.AlignHCenter
            icon: "bluetooth-off"
            iconColor: Theme.muted
            iconSize: Constants.size2Xl
            flat: true
            visible: !root.isScanning
        }

        ThemedText {
            Layout.alignment: Qt.AlignHCenter
            text: root.isScanning ? "Searching for devices..." : "No devices found"
            color: root.isScanning ? Theme.fg : Theme.muted
            font.bold: root.isScanning
        }

        ThemedText {
            Layout.alignment: Qt.AlignHCenter
            text: "Make sure device is in pairing mode"
            color: Theme.muted
            customSize: Constants.sizeXs + 2
            visible: !root.isScanning
        }

    }

    ColumnLayout {
        id: btListCol

        anchors.fill: parent
        visible: root.btList.length > 0

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true
            ScrollBar.vertical.policy: ScrollBar.AsNeeded

            ColumnLayout {
                width: parent.width
                spacing: Constants.sizeMd

                // Paired / My Devices
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Constants.sizeSm
                    visible: root.pairedList.length > 0

                    ThemedText {
                        text: "PAIRED DEVICES"
                        customSize: Constants.sizeXs + 2
                        font.weight: Font.Bold
                        font.letterSpacing: 0.8
                        color: Theme.muted
                        Layout.fillWidth: true
                        Layout.leftMargin: Constants.size2Xs
                    }

                    Repeater {
                        model: root.pairedList

                        ControlCenterListDelegate {
                            Layout.fillWidth: true
                            width: parent.width
                            titleText: modelData.name
                            subtitleText: modelData.connected ? "Connected" : "Paired"
                            iconName: modelData.connected ? "bluetooth" : "bluetooth-off"
                            isActive: modelData.connected
                            canForget: true
                            onClicked: root.connect(modelData.mac)
                            onActionClicked: {
                                Quickshell.execDetached(["ryoku-shell", "hub", "open", "bluetooth"]);
                            }
                            onDisconnectClicked: {
                                root.deviceAction(modelData.mac, "disconnect");
                            }
                            onForgetClicked: {
                                root.deviceAction(modelData.mac, "forget");
                            }
                        }

                    }

                }

                // Available Devices (Never connected)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Constants.sizeSm
                    visible: root.availableList.length > 0

                    ThemedText {
                        text: "AVAILABLE DEVICES"
                        customSize: Constants.sizeXs + 2
                        font.weight: Font.Bold
                        font.letterSpacing: 0.8
                        color: Theme.muted
                        Layout.fillWidth: true
                        Layout.leftMargin: Constants.size2Xs
                    }

                    Repeater {
                        model: root.availableList

                        ControlCenterListDelegate {
                            Layout.fillWidth: true
                            width: parent.width
                            titleText: modelData.name
                            subtitleText: "Available"
                            iconName: "bluetooth-off"
                            isActive: false
                            onClicked: root.connect(modelData.mac)
                        }

                    }

                }

            }

        }

    }

    transform: Translate {
        y: root.expanded ? 0 : -Constants.sizeSm

        Behavior on y {
            NumberAnimation {
                duration: Constants.animNormal
                easing.type: Easing.OutCubic
            }

        }

    }

    Behavior on Layout.preferredHeight {
        NumberAnimation {
            duration: Constants.animNormal
            easing.type: root.expanded ? Easing.OutExpo : Easing.OutCubic
        }

    }

    Behavior on opacity {
        NumberAnimation {
            duration: Constants.animNormal
            easing.type: root.expanded ? Easing.Linear : Easing.OutCubic
        }

    }

}
