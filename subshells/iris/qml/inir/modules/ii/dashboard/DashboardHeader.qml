import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

/**
 * Dashboard header strip: uptime chip on the left, quick actions on the
 * right (DND, settings, wallpapers, lock, session).
 */
RowLayout {
    id: root
    spacing: 8

    property bool full: true
    property bool editMode: false
    signal editToggled()

    readonly property bool inirEverywhere: Appearance.inirEverywhere
    readonly property bool auroraEverywhere: Appearance.auroraEverywhere
    readonly property bool showPowerButtons: Config.options?.material?.dashboard?.showPowerButtons ?? true
    readonly property color colText: Appearance.angelEverywhere ? Appearance.angel.colText
        : inirEverywhere ? Appearance.inir.colText
        : Appearance.editorialEverywhere ? Appearance.editorial.ink
        : Appearance.colors.colOnLayer0
    readonly property color colSubtext: Appearance.angelEverywhere ? Appearance.angel.colTextSecondary
        : inirEverywhere ? Appearance.inir.colTextSecondary
        : Appearance.editorialEverywhere ? Appearance.editorial.muted
        : Appearance.colors.colSubtext

    component HeaderButton: RippleButton {
        id: headerButton
        property alias iconName: headerSymbol.text
        property string tooltip: ""
        implicitWidth: 38
        implicitHeight: 38
        buttonRadius: Appearance.editorialEverywhere
            ? Appearance.rounding.small
            : (toggled ? Appearance.rounding.normal : Appearance.rounding.full)
        colBackground: Appearance.angelEverywhere ? Appearance.angel.colGlassCard
            : root.inirEverywhere ? Appearance.inir.colLayer1
            : root.auroraEverywhere ? Appearance.aurora.colSubSurface
            : Appearance.editorialEverywhere ? Appearance.editorial.layer(1)
            : Appearance.colors.colLayer1
        colBackgroundHover: Appearance.angelEverywhere ? Appearance.angel.colGlassCardHover
            : root.inirEverywhere ? Appearance.inir.colLayer1Hover
            : root.auroraEverywhere ? Appearance.aurora.colSubSurfaceHover
            : Appearance.editorialEverywhere ? Appearance.editorial.field
            : Appearance.colors.colLayer1Hover
        colBackgroundToggled: Appearance.colors.colSecondaryContainer
        colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
        Behavior on buttonRadius {
            enabled: Appearance.animationsEnabled
            NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
        }
        contentItem: MaterialSymbol {
            id: headerSymbol
            anchors.centerIn: parent
            iconSize: 20
            horizontalAlignment: Text.AlignHCenter
            color: headerButton.toggled
                ? (Appearance.editorialEverywhere ? Appearance.editorial.fieldInk : Appearance.colors.colOnSecondaryContainer)
                : root.colText
        }
        Accessible.name: headerButton.tooltip
        Keys.onReturnPressed: headerButton.clicked()
        Keys.onEnterPressed: headerButton.clicked()
        StyledToolTip { text: headerButton.tooltip }
    }

    // Uptime and dashboard context. Editorial adds a compact title/date stack;
    // the existing uptime row remains the complete non-Editorial treatment.
    ColumnLayout {
        visible: root.full
        Layout.alignment: Qt.AlignVCenter
        Layout.minimumWidth: 0
        spacing: 1

        StyledText {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            visible: Appearance.editorialEverywhere
            text: Translation.tr("DASHBOARD")
            font.family: Appearance.font.family.main
            font.pixelSize: Appearance.font.pixelSize.smallest
            font.weight: Appearance.editorial.labelWeight
            font.letterSpacing: Appearance.editorial.metadataTracking
            color: root.colText
            elide: Text.ElideRight
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 8
            MaterialSymbol {
                text: "timelapse"
                iconSize: 20
                color: root.colSubtext
            }
            StyledText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: Translation.tr("Uptime: %1").arg((DateTime.uptimeDisplay ?? DateTime.uptime))
                font.pixelSize: Appearance.font.pixelSize.small
                color: root.colSubtext
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                visible: Appearance.editorialEverywhere
                text: "· " + DateTime.date
                font.pixelSize: Appearance.font.pixelSize.smallest
                color: root.colSubtext
                elide: Text.ElideRight
            }
        }
    }

    Item { Layout.fillWidth: true; Layout.minimumWidth: 0 }

    HeaderButton {
        iconName: root.editMode ? "done" : "edit"
        tooltip: root.editMode ? Translation.tr("Done") : Translation.tr("Edit layout")
        toggled: root.editMode
        onClicked: root.editToggled()
    }
    HeaderButton {
        visible: root.full
        iconName: "notifications_paused"
        tooltip: Translation.tr("Do Not Disturb")
        toggled: Notifications.silent
        onClicked: Notifications.toggleSilent()
    }
    HeaderButton {
        visible: root.full
        iconName: "wallpaper"
        tooltip: Translation.tr("Wallpapers")
        onClicked: {
            GlobalStates.dashboardOpen = false
            GlobalStates.wallpaperSelectorOpen = true
        }
    }
    HeaderButton {
        visible: root.full
        iconName: "settings"
        tooltip: Translation.tr("Settings")
        onClicked: {
            GlobalStates.dashboardOpen = false
            GlobalStates.toggleSettings()
        }
    }
    HeaderButton {
        visible: root.full && root.showPowerButtons
        iconName: "lock"
        tooltip: Translation.tr("Lock")
        onClicked: {
            GlobalStates.dashboardOpen = false
            ShellExec.ipc("lock", "activate")
        }
    }
    HeaderButton {
        visible: root.full && root.showPowerButtons
        iconName: "power_settings_new"
        tooltip: Translation.tr("Session")
        onClicked: {
            GlobalStates.dashboardOpen = false
            GlobalStates.sessionOpen = true
        }
    }
}
