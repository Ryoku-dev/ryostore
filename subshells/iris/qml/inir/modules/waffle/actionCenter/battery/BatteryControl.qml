pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter

// What the battery in the footer opens: the charge, how long it lasts and the power mode.
Item {
    id: root

    readonly property string lasts: {
        const seconds = Battery.isCharging ? Battery.timeToFull : Battery.onBattery ? Battery.timeToEmpty : 0
        if (!(seconds > 0)) return ""
        const minutes = Math.round(seconds / 60)
        const span = minutes >= 60 ? Translation.tr("%1 h %2 min").arg(Math.floor(minutes / 60)).arg(minutes % 60)
            : Translation.tr("%1 min").arg(minutes)
        return (Battery.isCharging ? Translation.tr("Full in %1") : Translation.tr("%1 left")).arg(span)
    }

    WPanelPageColumn {
        anchors.fill: parent

        BodyRectangle {
            implicitHeight: Looks.dp(400)
            implicitWidth: Looks.dp(50)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Looks.dp(4)
                spacing: Looks.dp(4)

                HeaderRow {
                    Layout.fillWidth: true
                    title: Translation.tr("Battery")
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: Looks.dp(12)
                    spacing: Looks.dp(12)
                    FluentIcon {
                        icon: WIcons.batteryLevelIcon
                        implicitSize: Looks.dp(32)
                        FluentIcon {
                            anchors.fill: parent
                            icon: WIcons.batteryIcon
                            implicitSize: parent.implicitSize
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        WText {
                            text: Math.round(Battery.percentage * 100) + "%"
                            font.pixelSize: Looks.font.pixelSize.xlarger
                            font.weight: Looks.font.weight.stronger
                        }
                        WText {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: (Battery.isCharging ? Translation.tr("Charging") : Battery.onBattery ? Translation.tr("On battery") : Translation.tr("Plugged in"))
                                + (root.lasts.length > 0 ? " • " + root.lasts : "")
                            color: Looks.colors.subfg
                        }
                    }
                }

                // Without a daemon (TLP and the like) there is no mode to choose, and PowerProfiles is never touched.
                Loader {
                    Layout.fillWidth: true
                    active: PowerProfilePersistence.available
                    visible: active
                    sourceComponent: ColumnLayout {
                        spacing: Looks.dp(4)
                        SectionText { text: Translation.tr("Power Profile") }
                        Repeater {
                            model: [{ value: PowerProfile.PowerSaver, label: Translation.tr("Saver"), icon: "leaf-two" },
                                { value: PowerProfile.Balanced, label: Translation.tr("Balanced"), icon: "flash-on" }]
                                .concat(PowerProfiles.hasPerformanceProfile ? [{ value: PowerProfile.Performance, label: Translation.tr("Performance"), icon: "fire" }] : [])
                            WChoiceButton {
                                id: choice
                                required property var modelData
                                checked: PowerProfiles.profile === choice.modelData.value
                                icon.name: choice.modelData.icon
                                text: choice.modelData.label
                                Accessible.name: choice.modelData.label
                                onClicked: PowerProfiles.profile = choice.modelData.value
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        WPanelSeparator {}

        FooterRectangle {}
    }
}
