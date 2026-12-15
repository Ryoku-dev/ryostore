/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: root

    property var backdrop: null
    property real targetRightX: 0
    property real targetTopY: 120
    property real maxAvailableHeight: 540

    property string kind: ""
    property bool open: false
    property bool _closing: false
    property bool _mounted: false
    property real _srcX: 0
    property real _srcY: 0

    property real _flight: 0.0
    property bool _orbVisible: false

    property real _across: 0.0
    property real _down: 0.0
    property real _settle: 0.0
    property int _sweepNonce: 0

    property string _pwdSsid: ""
    property bool _pwdReveal: false

    readonly property int menuWidth: 344
    readonly property real menuX: Math.max(12, targetRightX - menuWidth)
    readonly property real menuHeight: Math.min(maxAvailableHeight, Math.max(220, contentCol.implicitHeight + 30))
    readonly property real menuY: Math.max(12, Math.min(parent ? (parent.height - menuHeight - 16) : targetTopY, targetTopY))
    readonly property real landX: menuX + menuWidth - 26
    readonly property real landY: menuY + 26

    readonly property real pourMin: Math.min(_across, _down)
    readonly property real pourDiff: Math.max(-0.45, Math.min(0.45, _across - _down))
    readonly property bool isPouring: _across < 0.995 || _down < 0.995
    readonly property real pourScaleX: (isPouring || Math.abs(_settle) > 0.002)
        ? (1.0 + pourDiff * Motion.menuLiquidStretchX + _settle * 0.020) : 1.0
    readonly property real pourScaleY: (isPouring || Math.abs(_settle) > 0.002)
        ? (1.0 - pourDiff * Motion.menuLiquidSquashY - _settle * 0.024) : 1.0
    readonly property real contentReveal: Math.max(0.0, Math.min(1.0, (pourMin - 0.18) / 0.82))

    visible: _mounted

    function openKind(newKind, sx, sy) {
        if (open && !_closing && kind === newKind) {
            closeMenu();
            return;
        }
        var switching = open && !_closing && kind !== newKind;
        if (kind === "bluetooth" && newKind !== "bluetooth" && BluetoothService.scanning)
            BluetoothService.stopScan();
        kind = newKind;
        _srcX = sx;
        _srcY = sy;
        _pwdSsid = "";
        _pwdReveal = false;
        _closing = false;
        _mounted = true;
        open = true;
        _sweepNonce++;

        if (kind === "bluetooth") {
            BluetoothService.refresh();
            BluetoothService.refreshDevices();
        } else if (kind === "wifi") {
            NetworkService.refresh();
            if (NetworkService.wifiEnabled) NetworkService.scanNetworks(false);
        }

        if (Motion.reducedMotion) {
            _orbVisible = false;
            _flight = 1.0;
            acrossSpring.snapTo(1.0);
            downSpring.snapTo(1.0);
            _across = 1.0;
            _down = 1.0;
            return;
        }

        titleMarker.draw();

        if (switching) {

            _orbVisible = true;
            orbReturnAnim.stop();
            orbSpitAnim.restart();
            settleSpring.impulse(1.0, 0.0, 0.0);
            return;
        }

        _orbVisible = true;
        _flight = 0.0;
        acrossSpring.snapTo(0.0);
        downSpring.snapTo(0.0);
        _across = 0.0;
        _down = 0.0;
        orbReturnAnim.stop();
        orbSpitAnim.restart();
        morphKickTimer.restart();
    }

    function closeMenu() {
        if (!_mounted || _closing) return;
        _closing = true;
        open = false;
        _pwdSsid = "";
        if (BluetoothService.scanning) BluetoothService.stopScan();

        if (Motion.reducedMotion) {
            _mounted = false;
            _closing = false;
            _orbVisible = false;
            return;
        }

        morphKickTimer.stop();
        downStagger.stop();
        settleDelay.stop();
        orbSpitAnim.stop();
        settleSpring.snapTo(0.0);

        acrossSpring.stiffness = Motion.springMenuRetract.stiffness;
        acrossSpring.dampingRatio = Motion.springMenuRetract.dampingRatio;
        downSpring.stiffness = Motion.springMenuRetract.stiffness;
        downSpring.dampingRatio = Motion.springMenuRetract.dampingRatio;
        acrossSpring.target = 0.0;
        downSpring.target = 0.0;
        orbReturnDelay.restart();
    }

    function _finishClose() {
        _closing = false;
        _mounted = false;
        _orbVisible = false;
        kind = "";
    }

    NumberAnimation {
        id: orbSpitAnim
        target: root
        property: "_flight"
        from: 0.0
        to: 1.0
        duration: 230
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
        onFinished: {
            if (!root._closing) root._orbVisible = false;
        }
    }

    Timer {
        id: orbReturnDelay
        interval: 95
        onTriggered: {
            if (!root._closing) return;
            root._orbVisible = true;
            orbReturnAnim.restart();
        }
    }

    NumberAnimation {
        id: orbReturnAnim
        target: root
        property: "_flight"
        from: 1.0
        to: 0.0
        duration: 190
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveExit
        onFinished: {
            if (root._closing) root._finishClose();
        }
    }

    Timer {
        id: morphKickTimer
        interval: 155
        onTriggered: {
            if (root._closing) return;
            acrossSpring.stiffness = Motion.springMenuPourAcross.stiffness;
            acrossSpring.dampingRatio = Motion.springMenuPourAcross.dampingRatio;
            downSpring.stiffness = Motion.springMenuPourDown.stiffness;
            downSpring.dampingRatio = Motion.springMenuPourDown.dampingRatio;
            acrossSpring.target = 1.0;
            downStagger.restart();
            settleDelay.restart();
        }
    }

    Timer {
        id: downStagger
        interval: Motion.menuPourStaggerMs
        onTriggered: if (!root._closing) downSpring.target = 1.0
    }

    Timer {
        id: settleDelay
        interval: 120
        onTriggered: {
            if (!root._closing && !Motion.reducedMotion) {
                settleSpring.impulse(1.0, 0.0, 0.0);
            }
        }
    }

    Timer {
        id: closeSafety
        interval: 420
        running: root._closing
        onTriggered: if (root._closing) root._finishClose()
    }

    ValenSpring {
        id: acrossSpring
        stiffness: Motion.springMenuPourAcross.stiffness
        dampingRatio: Motion.springMenuPourAcross.dampingRatio
        value: 0.0
        target: 0.0
        onValueChanged: root._across = value
    }

    ValenSpring {
        id: downSpring
        stiffness: Motion.springMenuPourDown.stiffness
        dampingRatio: Motion.springMenuPourDown.dampingRatio
        value: 0.0
        target: 0.0
        onValueChanged: root._down = value
    }

    ValenSpring {
        id: settleSpring
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        value: 0.0
        target: 0.0
        onValueChanged: root._settle = value
    }

    Item {
        id: spitOrbHost
        visible: root._orbVisible
        readonly property real t: root._flight
        readonly property real arcLift: Math.sin(t * Math.PI) * 32.0
        readonly property real cx: root._srcX + (root.landX - root._srcX) * t
        readonly property real cy: root._srcY + (root.landY - root._srcY) * t - arcLift
        readonly property real stretchX: 1.0 + Math.sin(t * Math.PI) * 0.28
        readonly property real stretchY: 1.0 - Math.sin(t * Math.PI) * 0.14
        readonly property real orbScale: 0.42 + 0.58 * Math.min(1.0, t * 1.45)

        x: cx - width * 0.5
        y: cy - height * 0.5
        width: 48
        height: 48
        z: 40
        opacity: Math.max(0.0, Math.min(1.0, t * 4.0)) * (root._closing ? 1.0 : Math.max(0.0, 1.0 - Math.max(0.0, root.pourMin - 0.10) * 3.0))

        transform: Scale {
            origin.x: 24
            origin.y: 24
            xScale: spitOrbHost.orbScale * spitOrbHost.stretchX
            yScale: spitOrbHost.orbScale * spitOrbHost.stretchY
        }

        GlassSurface {
            anchors.fill: parent
            radius: 24
            backdrop: root.backdrop
            screenX: spitOrbHost.x
            screenY: spitOrbHost.y
            magnifyMul: 0.40
            blurRadius: Math.max(10, Settings.glassBlurRadius)
            tintStrength: Math.min(0.46, Settings.glassTint + 0.08)
            rimStrength: Math.max(1.05, Settings.glassRim + 0.20)
            mediaTinted: true

            MaterialIcon {
                anchors.centerIn: parent
                icon: root.kind === "bluetooth" ? "bluetooth" : "wifi"
                size: 18
                color: ValenPalette.primary
                opacity: 0.90
            }
        }
    }

    Item {
        id: menuHost
        x: root.menuX
        y: root.menuY
        width: root.menuWidth
        height: root.menuHeight
        visible: root._across > 0.01 || root._down > 0.01
        opacity: Math.max(0.0, Math.min(1.0, root.pourMin * 1.65))
        z: 30

        transform: Scale {
            origin.x: menuHost.width - 24
            origin.y: 24
            xScale: root.pourScaleX
            yScale: root.pourScaleY
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Item {
            id: pourClip
            readonly property real dropD: 48.0
            readonly property real a: Math.max(0.0, Math.min(1.0, root._across))
            readonly property real d: Math.max(0.0, Math.min(1.0, root._down))
            readonly property real startL: Math.max(0, menuHost.width - dropD)

            x: root.isPouring ? (startL * (1.0 - a)) : 0
            y: 0
            width: root.isPouring ? Math.max(dropD, menuHost.width - x) : menuHost.width
            height: root.isPouring ? Math.max(dropD, dropD + (menuHost.height - dropD) * d) : menuHost.height
            clip: root.isPouring

            GlassSurface {
                id: menuGlass
                x: -pourClip.x
                y: -pourClip.y
                width: menuHost.width
                height: menuHost.height
                radius: 28
                backdrop: root.backdrop
                screenX: menuHost.x
                screenY: menuHost.y
                magnifyMul: 0.24
                blurRadius: Math.max(10, Settings.glassBlurRadius)
                tintStrength: Math.min(0.46, Settings.glassTint + 0.08)
                rimStrength: Math.max(0.88, Settings.glassRim)
                sweepKey: root.kind + ":" + root._sweepNonce

                ColumnLayout {
                    id: contentCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 16
                    spacing: 11
                    opacity: root.contentReveal
                    scale: 0.95 + 0.05 * root.contentReveal
                    transformOrigin: Item.TopRight

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Column {
                            spacing: 0
                            Text {
                                id: titleTxt
                                text: root.kind === "bluetooth" ? "Bluetooth" : "Wi-Fi"
                                color: ValenPalette.text
                                font.family: Type.displayFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 20
                                font.letterSpacing: Type.tracking(20, -0.025)
                            }
                            MarkerLine {
                                id: titleMarker
                                width: Math.max(52, titleTxt.implicitWidth * 0.92)
                                height: 11
                                strokeWidth: 2.5
                                dripPosition: 0.26
                                ink: ValenPalette.primary
                            }
                        }

                        Item { Layout.fillWidth: true }

                        LiquidWait {
                            visible: root.kind === "bluetooth" ? BluetoothService.scanning : NetworkService.scanning
                            running: visible && root.open
                            implicitWidth: 20
                            implicitHeight: 20
                            strokeWidth: 2.4
                        }

                        ValenTap {
                            visible: !(root.kind === "bluetooth" ? BluetoothService.scanning : NetworkService.scanning)
                            width: 30; height: 30; radius: 15
                            baseColor: ValenPalette.fill
                            onClicked: {
                                if (root.kind === "bluetooth") BluetoothService.startScan();
                                else NetworkService.scanNetworks(true);
                            }
                            MaterialIcon {
                                anchors.centerIn: parent
                                icon: "refresh"
                                size: 16
                                color: ValenPalette.text2
                            }
                        }

                        ValenToggle {
                            checked: root.kind === "bluetooth" ? BluetoothService.powered : NetworkService.wifiEnabled
                            onToggled: function(val) {
                                if (root.kind === "bluetooth") BluetoothService.setPowered(val);
                                else NetworkService.setWifiEnabled(val);
                            }
                        }
                    }

                    RowLayout {
                        visible: root.kind === "wifi" && NetworkService.ethernetName.length > 0
                        Layout.fillWidth: true
                        spacing: 8

                        MaterialIcon {
                            icon: "lan"
                            size: 15
                            color: ValenPalette.primary
                        }
                        Row {
                            Layout.fillWidth: true
                            spacing: 0
                            Text {
                                text: "Wired on "
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 12
                            }
                            Text {
                                text: NetworkService.ethernetName
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 12
                            }
                        }
                    }

                    Text {
                        visible: text.length > 0
                        Layout.fillWidth: true
                        text: root.kind === "bluetooth" ? BluetoothService.statusMessage : NetworkService.errorText
                        color: root.kind === "wifi" && NetworkService.errorText.length > 0 ? ValenPalette.danger : ValenPalette.text2
                        font.family: Type.uiMediumFamily
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: ValenPalette.hairline
                    }

                    Flickable {
                        id: listFlick
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.min(290, Math.max(76, listCol.implicitHeight))
                        contentHeight: listCol.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ColumnLayout {
                            id: listCol
                            width: listFlick.width
                            spacing: 4

                            Repeater {
                                model: (root.kind === "bluetooth" && BluetoothService.powered) ? BluetoothService.devices : []

                                ValenTap {
                                    id: btRow
                                    required property var modelData
                                    readonly property bool isBusy: BluetoothService.busyMac === modelData.mac

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 50
                                    radius: 15
                                    baseColor: modelData.connected
                                        ? ValenPalette.withAlpha(ValenPalette.container, 0.52)
                                        : "transparent"
                                    onClicked: BluetoothService.toggleConnect(modelData)

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 10

                                        Rectangle {
                                            Layout.preferredWidth: 32
                                            Layout.preferredHeight: 32
                                            radius: 16
                                            color: btRow.modelData.connected ? ValenPalette.primary : ValenPalette.fill

                                            MaterialIcon {
                                                anchors.centerIn: parent
                                                icon: btRow.modelData.icon || "bluetooth"
                                                size: 16
                                                filled: btRow.modelData.connected
                                                color: btRow.modelData.connected ? ValenPalette.textOnPrimary : ValenPalette.text2
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1
                                            Text {
                                                Layout.fillWidth: true
                                                text: btRow.modelData.name
                                                color: btRow.modelData.connected ? ValenPalette.textOnContainer : ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 13
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                text: {
                                                    if (btRow.isBusy) return btRow.modelData.connected ? "Disconnecting…" : "Connecting…";
                                                    if (btRow.modelData.connected) {
                                                        return btRow.modelData.battery >= 0
                                                            ? ("Connected · " + btRow.modelData.battery + "%")
                                                            : "Connected";
                                                    }
                                                    return btRow.modelData.paired ? "Paired" : "Available";
                                                }
                                                color: btRow.modelData.connected ? ValenPalette.primary : ValenPalette.text3
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 11
                                                font.features: Type.tabularFeatures
                                            }
                                        }

                                        LiquidWait {
                                            visible: btRow.isBusy
                                            running: visible
                                            implicitWidth: 18
                                            implicitHeight: 18
                                            strokeWidth: 2.2
                                        }

                                        MaterialIcon {
                                            visible: !btRow.isBusy && btRow.modelData.connected
                                            icon: "check"
                                            size: 16
                                            color: ValenPalette.primary
                                        }
                                    }
                                }
                            }

                            Column {
                                visible: root.kind === "bluetooth" && (!BluetoothService.powered || BluetoothService.devices.length === 0)
                                Layout.fillWidth: true
                                Layout.topMargin: 12
                                Layout.bottomMargin: 12
                                spacing: 3

                                Text {
                                    text: BluetoothService.powered ? "No devices found yet" : "Bluetooth is off"
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                }
                                Text {
                                    text: BluetoothService.powered ? "Tap scan below to look nearby." : "Flip the switch above to connect."
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 11
                                }
                            }

                            Repeater {
                                model: (root.kind === "wifi" && NetworkService.wifiEnabled) ? NetworkService.networks : []

                                ColumnLayout {
                                    id: wifiWrap
                                    required property var modelData
                                    readonly property bool isBusy: NetworkService.busySsid === modelData.ssid
                                    readonly property bool needsPwd: root._pwdSsid === modelData.ssid

                                    Layout.fillWidth: true
                                    spacing: 6

                                    ValenTap {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 48
                                        radius: 15
                                        baseColor: wifiWrap.modelData.active
                                            ? ValenPalette.withAlpha(ValenPalette.container, 0.52)
                                            : "transparent"
                                        onClicked: {
                                            if (wifiWrap.modelData.active) {
                                                NetworkService.disconnectWifi(wifiWrap.modelData.ssid);
                                            } else if (wifiWrap.modelData.saved || !wifiWrap.modelData.secured) {
                                                root._pwdSsid = "";
                                                NetworkService.connectWifi(wifiWrap.modelData.ssid, "");
                                            } else {
                                                root._pwdSsid = (root._pwdSsid === wifiWrap.modelData.ssid) ? "" : wifiWrap.modelData.ssid;
                                                pwdInput.text = "";
                                                pwdInput.forceActiveFocus();
                                            }
                                        }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 10
                                            anchors.rightMargin: 10
                                            spacing: 10

                                            Rectangle {
                                                Layout.preferredWidth: 32
                                                Layout.preferredHeight: 32
                                                radius: 16
                                                color: wifiWrap.modelData.active ? ValenPalette.primary : ValenPalette.fill

                                                MaterialIcon {
                                                    anchors.centerIn: parent
                                                    icon: wifiWrap.modelData.icon || "wifi"
                                                    size: 16
                                                    color: wifiWrap.modelData.active ? ValenPalette.textOnPrimary : ValenPalette.text2
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 1
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: wifiWrap.modelData.ssid
                                                    color: wifiWrap.modelData.active ? ValenPalette.textOnContainer : ValenPalette.text
                                                    font.family: Type.uiFamily
                                                    font.weight: Font.DemiBold
                                                    font.pixelSize: 13
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: {
                                                        if (wifiWrap.isBusy) return "Connecting…";
                                                        if (wifiWrap.modelData.active) return "Connected · " + wifiWrap.modelData.signal + "%";
                                                        var tag = wifiWrap.modelData.saved ? "Saved" : (wifiWrap.modelData.secured ? "Secured" : "Open");
                                                        return tag + " · " + wifiWrap.modelData.signal + "%";
                                                    }
                                                    color: wifiWrap.modelData.active ? ValenPalette.primary : ValenPalette.text3
                                                    font.family: Type.uiMediumFamily
                                                    font.pixelSize: 11
                                                    font.features: Type.tabularFeatures
                                                }
                                            }

                                            LiquidWait {
                                                visible: wifiWrap.isBusy
                                                running: visible
                                                implicitWidth: 18
                                                implicitHeight: 18
                                                strokeWidth: 2.2
                                            }

                                            MaterialIcon {
                                                visible: !wifiWrap.isBusy && wifiWrap.modelData.secured && !wifiWrap.modelData.active
                                                icon: "lock"
                                                size: 13
                                                color: ValenPalette.text3
                                            }

                                            MaterialIcon {
                                                visible: !wifiWrap.isBusy && wifiWrap.modelData.active
                                                icon: "check"
                                                size: 16
                                                color: ValenPalette.primary
                                            }
                                        }
                                    }

                                    RowLayout {
                                        visible: wifiWrap.needsPwd
                                        Layout.fillWidth: true
                                        Layout.leftMargin: 6
                                        Layout.rightMargin: 6
                                        spacing: 6

                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 34
                                            radius: Dimens.radiusPill
                                            color: ValenPalette.fill
                                            border.width: 1
                                            border.color: pwdInput.activeFocus ? ValenPalette.glassEdge : ValenPalette.hairline

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 8
                                                spacing: 6

                                                TextInput {
                                                    id: pwdInput
                                                    Layout.fillWidth: true
                                                    echoMode: root._pwdReveal ? TextInput.Normal : TextInput.Password
                                                    color: ValenPalette.text
                                                    font.family: Type.uiMediumFamily
                                                    font.pixelSize: 12
                                                    clip: true
                                                    Keys.onReturnPressed: {
                                                        if (text.length > 0) {
                                                            NetworkService.connectWifi(wifiWrap.modelData.ssid, text);
                                                            root._pwdSsid = "";
                                                        }
                                                    }
                                                    Keys.onEscapePressed: root._pwdSsid = ""

                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        visible: pwdInput.text.length === 0
                                                        text: "Password"
                                                        color: ValenPalette.text3
                                                        font.family: Type.uiMediumFamily
                                                        font.pixelSize: 12
                                                    }
                                                }

                                                ValenTap {
                                                    width: 24; height: 24; radius: 12
                                                    onClicked: root._pwdReveal = !root._pwdReveal
                                                    MaterialIcon {
                                                        anchors.centerIn: parent
                                                        icon: root._pwdReveal ? "visibility_off" : "visibility"
                                                        size: 14
                                                        color: ValenPalette.text3
                                                    }
                                                }
                                            }
                                        }

                                        ValenTap {
                                            Layout.preferredWidth: joinLbl.implicitWidth + 24
                                            Layout.preferredHeight: 34
                                            radius: Dimens.radiusPill
                                            baseColor: ValenPalette.primary
                                            onClicked: {
                                                if (pwdInput.text.length > 0) {
                                                    NetworkService.connectWifi(wifiWrap.modelData.ssid, pwdInput.text);
                                                    root._pwdSsid = "";
                                                }
                                            }
                                            Text {
                                                id: joinLbl
                                                anchors.centerIn: parent
                                                text: "Join"
                                                color: ValenPalette.textOnPrimary
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 12
                                            }
                                        }
                                    }
                                }
                            }

                            Column {
                                visible: root.kind === "wifi" && (!NetworkService.wifiEnabled || NetworkService.networks.length === 0)
                                Layout.fillWidth: true
                                Layout.topMargin: 12
                                Layout.bottomMargin: 12
                                spacing: 3

                                Text {
                                    text: NetworkService.wifiEnabled
                                        ? (NetworkService.scanning ? "Looking for networks…" : "No Wi-Fi networks found")
                                        : "Wi-Fi is off"
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                }
                                Text {
                                    text: NetworkService.wifiEnabled
                                        ? "Tap rescan below to check again."
                                        : "Flip the switch above to browse Wi-Fi."
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: ValenPalette.hairline
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        ValenTap {
                            Layout.preferredWidth: scanLbl.implicitWidth + 24
                            Layout.preferredHeight: 30
                            radius: Dimens.radiusPill
                            baseColor: ValenPalette.fill
                            onClicked: {
                                if (root.kind === "bluetooth") {
                                    if (BluetoothService.scanning) BluetoothService.stopScan();
                                    else BluetoothService.startScan();
                                } else {
                                    NetworkService.scanNetworks(true);
                                }
                            }
                            Text {
                                id: scanLbl
                                anchors.centerIn: parent
                                text: root.kind === "bluetooth"
                                    ? (BluetoothService.scanning ? "Stop scan" : "Scan nearby")
                                    : (NetworkService.scanning ? "Scanning…" : "Rescan")
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 11
                            }
                        }

                        Item { Layout.fillWidth: true }

                        ValenTap {
                            Layout.preferredWidth: closeLbl.implicitWidth + 22
                            Layout.preferredHeight: 30
                            radius: Dimens.radiusPill
                            onClicked: root.closeMenu()
                            Text {
                                id: closeLbl
                                anchors.centerIn: parent
                                text: "Done"
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }
}
