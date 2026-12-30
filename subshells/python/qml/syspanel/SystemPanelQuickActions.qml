import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Layouts
import "../"

Item {
    id: view
    required property var panel
    property alias nightLight: nightLightBtn
    property alias coffee: coffeeBtn

    readonly property var idleService: ShellRouter.idleService

    component QuickActionBtn : HyperionShape.StyleRect {
        id: qaBtn
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: view.panel.cardRadius

        property bool isActive: false
        property string iconText: ""
        property color activeColor: ThemeBackend.blue
        readonly property bool isHovered: qaMa.containsMouse
        property real customFontSize: 0
        property string customFontFamily: ""
        property string actionId: ""
        property color festiveBulbColor: Festive.gold
        property int festiveSeed: 1
        property bool festiveShowHat: false
        property bool festiveShowHolly: false

        property real togglePulse: 0.0

        onIsActiveChanged: {
            if (qaGlass.active) togglePulseAnim.restart();
        }

        SequentialAnimation {
            id: togglePulseAnim
            NumberAnimation { target: qaBtn; property: "togglePulse"; to: 1.0; duration: 90; easing.type: Easing.OutQuad }
            NumberAnimation { target: qaBtn; property: "togglePulse"; to: 0.0; duration: 560; easing.type: Easing.OutCubic }
        }

        signal leftClicked()
        signal rightClicked()

        color: qaGlass.active ? "transparent" : (isActive ? activeColor : ThemeBackend.faded(qaMa.containsMouse ? ThemeBackend.surface1 : Qt.darker(ThemeBackend.surface0, 1.04)))

        GlassFill {
            id: qaGlass
            anchors.fill: parent
            radius: parent.radius
            tintColor: qaBtn.isActive ? qaBtn.activeColor : (qaMa.containsMouse ? ThemeBackend.surface1 : ThemeBackend.surface0)
            tintAmount: qaBtn.isActive ? 0.6 : 0.3
            shadow: 1
            press: qaMa.pressed ? 1 : (qaMa.containsMouse ? 0.25 : 0)
            pulse: qaBtn.togglePulse
            Behavior on press { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            Behavior on tintAmount { NumberAnimation { duration: 150 } }
        }
        Behavior on color {
            enabled: view.panel.visible
            ColorAnimation { duration: 150 }
        }

        scale: qaMa.pressed ? 0.95 : (qaMa.containsMouse ? 1.01 : 1.0)
        Behavior on scale {
            enabled: view.panel.visible
            NumberAnimation { duration: 250; easing.type: Easing.OutQuart }
        }

        Loader {
            anchors.fill: parent
            active: Festive.decorations
            sourceComponent: Component {
                Item {
                    id: qaUnder
                    anchors.fill: parent
                    enabled: false
                    readonly property bool running: view.panel.visible && visible
                    readonly property bool glowing: qaBtn.actionId === "nightlight" && qaBtn.isActive
                    readonly property bool brewing: qaBtn.actionId === "caffeine" && qaBtn.isActive

                    Rectangle {
                        anchors.fill: parent
                        radius: qaBtn.radius
                        visible: !qaBtn.isActive
                        color: Qt.rgba(Festive.green.r, Festive.green.g, Festive.green.b, qaGlass.active ? 0.08 : 0.1)
                    }

                    Rectangle {
                        id: nightHalo
                        anchors.centerIn: parent
                        property real pulse: 0
                        width: Math.min(parent.width, parent.height) * (0.62 + 0.16 * pulse)
                        height: width
                        radius: width / 2
                        visible: qaUnder.glowing
                        color: Qt.rgba(Festive.gold.r, Festive.gold.g, Festive.gold.b, 1)
                        opacity: 0.18 + 0.14 * pulse

                        SequentialAnimation on pulse {
                            running: nightHalo.visible && qaUnder.running
                            loops: Animation.Infinite
                            NumberAnimation { to: 1; duration: 1100; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 0; duration: 1100; easing.type: Easing.InOutSine }
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) * 0.64
                        height: width
                        radius: width / 2
                        visible: qaUnder.brewing
                        color: Qt.rgba(Festive.gold.r, Festive.gold.g, Festive.gold.b, 0.18)
                    }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            font.family: qaBtn.customFontFamily !== "" ? qaBtn.customFontFamily : ThemeBackend.iconFont
            font.pixelSize: qaBtn.customFontSize > 0 ? qaBtn.customFontSize : view.panel.s(18)
            font.weight: qaBtn.customFontSize > 0 ? Font.Bold : Font.Normal
            color: (qaBtn.isActive && !qaGlass.active) ? ThemeBackend.crust : ((qaBtn.isActive || qaMa.containsMouse) ? ThemeBackend.text : ThemeBackend.subtext0)
            text: qaBtn.iconText
            Behavior on color {
                enabled: view.panel.visible
                ColorAnimation { duration: 150 }
            }
        }

        MouseArea {
            id: qaMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) qaBtn.rightClicked();
                else qaBtn.leftClicked();
            }
        }

        Loader {
            z: 3
            anchors.fill: parent
            active: Festive.decorations
            sourceComponent: Component {
                SystemPanelQuickActionChristmasDecor {
                    panel: view.panel
                    actionId: qaBtn.actionId
                    isActive: qaBtn.isActive
                    isHovered: qaBtn.isHovered
                    cornerRadius: qaBtn.radius
                    bulbColor: qaBtn.festiveBulbColor
                    seed: qaBtn.festiveSeed
                    showHat: qaBtn.festiveShowHat
                    showHolly: qaBtn.festiveShowHolly
                }
            }
        }
    }

    z: 5
    Layout.fillWidth: true
    Layout.preferredHeight: rows.implicitHeight
    Layout.maximumHeight: rows.implicitHeight
    opacity: view.panel.introQuickActions
    transform: Translate { x: (view.panel.isLeftAnchored ? -view.panel.rowSlideDistance : view.panel.rowSlideDistance) * (1.0 - view.panel.introQuickActions) }

    PluginParts {
        id: pluginToggles
        place: "system.toggle"
        shown: view.panel.visible
    }

    ColumnLayout {
        id: rows
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: view.panel.s(6)

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: view.panel.s(73)
            spacing: view.panel.s(6)

            SystemPanelQuickActionButton {
                id: nightLightBtn
                panel: view.panel
                actionId: "nightlight"
                festiveBulbColor: Festive.gold
                festiveSeed: 3
                festiveShowHat: true
                iconText: "󰖔"
                activeColor: ThemeBackend.peach
                isActive: Gamma.anyEnabled

                onLeftClicked: {
                    Sounds.playSfx("system/quick_click.wav");
                    Gamma.toggleAll();
                }

                onRightClicked: {
                    ShellRouter.toggle("settings", "display");
                }
            }

        QuickActionBtn {
            id: coffeeBtn
            actionId: "caffeine"
            festiveBulbColor: Festive.green
            festiveSeed: 7
            activeColor: ThemeBackend.peach

                iconText: (isActive && isHovered) ? remainingTimeString : "󰅶"
                customFontSize: (isActive && isHovered) ? view.panel.s(12) : 0
                customFontFamily: (isActive && isHovered) ? ThemeBackend.fontFamily : ""

                onLeftClicked: {
                    Sounds.playSfx("system/quick_click.wav");
                    if (view.idleService) view.idleService.toggleCaffeine();
                }

                onRightClicked: {
                    Sounds.playSfx("system/quick_click.wav");
                    if (view.idleService) view.idleService.increaseCaffeine(60);
                }
            }

            SystemPanelQuickActionButton {
                panel: view.panel
                actionId: "wifi"
                festiveBulbColor: Festive.blue
                festiveSeed: 11
                iconText: isActive ? "󰤨" : "󰤮"
                activeColor: ThemeBackend.blue
                isActive: Connectivity.wifiEnabled
                onLeftClicked: {
                    Sounds.playSfx("system/quick_click.wav");
                    Connectivity.setWifiEnabled(!Connectivity.wifiEnabled);
                }
                onRightClicked: {
                    ShellRouter.toggle("network", "wifi");
                }
            }

            SystemPanelQuickActionButton {
                panel: view.panel
                actionId: "bluetooth"
                festiveBulbColor: Festive.gold
                festiveSeed: 23
                iconText: isActive ? "󰂯" : "󰂲"
                activeColor: ThemeBackend.mauve
                isActive: Connectivity.bluetoothEnabled
                onLeftClicked: {
                    Sounds.playSfx("system/quick_click.wav");
                    Connectivity.setBluetoothEnabled(!Connectivity.bluetoothEnabled);
                }
                onRightClicked: {
                    ShellRouter.toggle("network", "bt");
                }
            }

            SystemPanelQuickActionButton {
                panel: view.panel
                actionId: "airplane"
                festiveBulbColor: Festive.red
                festiveSeed: 31
                festiveShowHolly: true
                iconText: "󰀝"
                activeColor: ThemeBackend.red
                isActive: Connectivity.airplaneMode
                onLeftClicked: {
                    Sounds.playSfx("system/quick_click.wav");
                    Connectivity.toggleAirplaneMode();
                }
            }
        }

        Repeater {
            model: Math.ceil(pluginToggles.ready.length / 5)

            RowLayout {
                id: pluginRow

                required property int index
                readonly property var toggles: pluginToggles.ready.slice(index * 5, index * 5 + 5)

                Layout.fillWidth: true
                Layout.preferredHeight: view.panel.s(46)
                spacing: view.panel.s(6)

                Repeater {
                    model: pluginRow.toggles

                    SystemPanelQuickActionButton {
                        required property var modelData
                        required property int index
                        readonly property var toggle: modelData.item
                        readonly property bool showsText: isHovered && toggle.text !== ""

                        panel: view.panel
                        festiveBulbColor: [Festive.gold, Festive.green, Festive.blue, Festive.red][index % 4]
                        festiveSeed: 41 + index * 6
                        isActive: toggle.checked
                        activeColor: toggle.color
                        iconText: showsText ? toggle.text : (toggle.icon !== "" ? toggle.icon : modelData.entry.icon)
                        customFontSize: showsText ? view.panel.s(12) : 0
                        customFontFamily: showsText ? ThemeBackend.fontFamily : ""
                        label: showsText || pluginRow.toggles.length > 2 ? "" : modelData.entry.name

                        onLeftClicked: {
                            Sounds.playSfx("system/quick_click.wav");
                            toggle.clicked();
                        }
                        onRightClicked: toggle.rightClicked()
                    }
                }
            }
        }
    }
}
