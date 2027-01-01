import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import inir.services
import inir.modules.common
import inir.modules.common.widgets

// The power modes side by side, the one in use filled. Without a daemon (TLP and the like) there is nothing to show and
// PowerProfiles is never touched: Quickshell warns on it.
Loader {
    id: root
    readonly property color colText: Appearance.angelEverywhere ? Appearance.angel.colText
        : Appearance.inirEverywhere ? Appearance.inir.colText : Appearance.colors.colOnLayer1
    readonly property color colTextSecondary: Appearance.inirEverywhere ? Appearance.inir.colTextSecondary : Appearance.colors.colSubtext
    readonly property color colBg: Appearance.angelEverywhere ? Appearance.angel.colGlassCard
        : Appearance.inirEverywhere ? Appearance.inir.colLayer1
        : Appearance.auroraEverywhere ? "transparent"
        : Appearance.colors.colLayer1
    readonly property color colBgHover: Appearance.angelEverywhere ? Appearance.angel.colGlassCardHover
        : Appearance.inirEverywhere ? Appearance.inir.colLayer1Hover
        : Appearance.auroraEverywhere ? Appearance.aurora.colSubSurface
        : Appearance.colors.colLayer1Hover
    readonly property real radius: Appearance.angelEverywhere ? Appearance.angel.roundingSmall
        : Appearance.inirEverywhere ? Appearance.inir.roundingSmall : Appearance.rounding.verysmall

    active: PowerProfilePersistence.available
    visible: root.active

    sourceComponent: RowLayout {
        spacing: 4
        uniformCellSizes: true

        Mode {
            profile: PowerProfile.PowerSaver
            profileIcon: "energy_savings_leaf"
            label: Translation.tr("Saver")
        }
        Mode {
            profile: PowerProfile.Balanced
            profileIcon: "balance"
            label: Translation.tr("Balanced")
        }
        Mode {
            profile: PowerProfile.Performance
            profileIcon: "local_fire_department"
            label: Translation.tr("Performance")
            enabled: PowerProfiles.hasPerformanceProfile
        }
    }

    component Mode: RippleButton {
        id: mode
        required property int profile
        required property string profileIcon
        required property string label
        readonly property bool isActive: PowerProfiles.profile === mode.profile

        Layout.fillWidth: true
        implicitHeight: 56
        buttonRadius: root.radius
        colBackground: mode.isActive ? Appearance.colors.colPrimary : root.colBg
        colBackgroundHover: mode.isActive ? Appearance.colors.colPrimaryHover : root.colBgHover
        Accessible.name: mode.label
        onClicked: PowerProfiles.profile = mode.profile

        contentItem: ColumnLayout {
            anchors.centerIn: parent
            spacing: 2

            MaterialSymbol {
                Layout.alignment: Qt.AlignHCenter
                text: mode.profileIcon
                iconSize: 20
                fill: mode.isActive ? 1 : 0
                animateFill: true
                color: mode.isActive ? Appearance.colors.colOnPrimary : root.colText
            }
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: mode.width - 8
                elide: Text.ElideRight
                text: mode.label
                font.pixelSize: Appearance.font.pixelSize.smallest
                color: mode.isActive ? Appearance.colors.colOnPrimary : root.colTextSecondary
            }
        }
    }
}
