import stage.modules.common as PlatformSoundSettings
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../../../shared/services"
import "../../../shared/common"
import "../../../shared/common/widgets"

ContentPage {
    id: root
    forceWidth: false
    property bool showBackButton: false
    signal goBack()

    RowLayout {
        visible: root.showBackButton
        spacing: 12

        RippleButton {
            implicitWidth: implicitHeight
            implicitHeight: 40
            topLeftRadius: Appearance.rounding.full
            topRightRadius: Appearance.rounding.full
            bottomLeftRadius: Appearance.rounding.full
            bottomRightRadius: Appearance.rounding.full
            colBackground: Appearance.colors.colSecondaryContainer
            colBackgroundHover: Appearance.colors.colSecondaryContainerHover
            colRipple: Appearance.colors.colSecondaryContainerActive

            MaterialSymbol {
                anchors.centerIn: parent
                text: "arrow_back"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnSecondaryContainer
            }

            onClicked: root.goBack()
        }

        StyledText {
            text: Translation.tr("Event Sound Triggers")
            font.pixelSize: Appearance.font.pixelSize.large
            font.family: Appearance.font.family.title
            color: Appearance.colors.colOnLayer0
        }
    }

    ContentSection {
        title: Translation.tr("System Sound Events")
        icon: "notifications_active"

        ConfigSwitch {
            buttonIcon: "notifications"
            text: Translation.tr("Notifications")
            checked: PlatformSoundSettings.Config.options.sounds.notifications
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.notifications = checked;
            }
            StyledToolTip {
                text: Translation.tr("Play a sound when a notification arrives. Muted in Do Not Disturb mode.")
            }
        }

        ConfigSwitch {
            buttonIcon: "volume_up"
            text: Translation.tr("Volume change")
            checked: PlatformSoundSettings.Config.options.sounds.volumeChange
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.volumeChange = checked;
            }
        }

        ConfigSwitch {
            buttonIcon: "battery_alert"
            text: Translation.tr("Battery & power")
            checked: PlatformSoundSettings.Config.options.sounds.battery
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.battery = checked;
            }
            StyledToolTip {
                text: Translation.tr("Charger plug/unplug, battery low and battery full.")
            }
        }

        ConfigSwitch {
            buttonIcon: "photo_camera"
            text: Translation.tr("Screenshot shutter")
            checked: PlatformSoundSettings.Config.options.sounds.screenshot
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.screenshot = checked;
            }
        }

        ConfigSwitch {
            buttonIcon: "bluetooth_connected"
            text: Translation.tr("Device connections")
            checked: PlatformSoundSettings.Config.options.sounds.devices
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.devices = checked;
            }
            StyledToolTip {
                text: Translation.tr("Bluetooth devices connecting/disconnecting and KDE Connect phone reachability.")
            }
        }

        ConfigSwitch {
            buttonIcon: "lock"
            text: Translation.tr("Screen lock & unlock")
            checked: PlatformSoundSettings.Config.options.sounds.lock
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.lock = checked;
            }
        }

        ConfigSwitch {
            buttonIcon: "av_timer"
            text: Translation.tr("Pomodoro")
            checked: PlatformSoundSettings.Config.options.sounds.pomodoro
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.pomodoro = checked;
            }
        }

        ConfigSwitch {
            buttonIcon: "hourglass_top"
            text: Translation.tr("Timer finished")
            checked: PlatformSoundSettings.Config.options.sounds.timer
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.timer = checked;
            }
        }

        ConfigSwitch {
            buttonIcon: "alarm"
            text: Translation.tr("Alarm ring")
            checked: PlatformSoundSettings.Config.options.sounds.alarm
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.alarm = checked;
            }
            StyledToolTip {
                text: Translation.tr("Rings even when system sounds are disabled, so the master switch can't silence your alarm.")
            }
        }

        ConfigSwitch {
            buttonIcon: "waves"
            text: Translation.tr("Gentle wake (alarm fade-in)")
            enabled: PlatformSoundSettings.Config.options.sounds.alarm
            checked: PlatformSoundSettings.Config.options.sounds.alarmFadeIn
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.alarmFadeIn = checked;
            }
            StyledToolTip {
                text: Translation.tr("The alarm starts silent and ramps up to full volume instead of blasting instantly.")
            }
        }

        ConfigSpinBox {
            visible: PlatformSoundSettings.Config.options.sounds.alarm && PlatformSoundSettings.Config.options.sounds.alarmFadeIn
            icon: "schedule"
            text: Translation.tr("Fade-in duration (seconds)")
            value: PlatformSoundSettings.Config.options.sounds.alarmFadeInSeconds
            from: 5
            to: 120
            stepSize: 5
            onValueChanged: {
                PlatformSoundSettings.Config.options.sounds.alarmFadeInSeconds = value;
            }
        }

        ConfigSwitch {
            buttonIcon: "login"
            text: Translation.tr("Login")
            checked: PlatformSoundSettings.Config.options.sounds.session
            onCheckedChanged: {
                PlatformSoundSettings.Config.options.sounds.session = checked;
            }
            StyledToolTip {
                text: Translation.tr("Play a welcome sound when the shell starts.")
            }
        }
    }
}
