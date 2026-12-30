import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions

/**
 * Compact iNiR shell update indicator for the bar.
 * Shows when a new version is available in the git repo, and handles live update progress.
 */
MouseArea {
    id: root

    property bool vertical: false
    readonly property bool wanted: ShellUpdates.showUpdate || ShellUpdates.isUpdating
    visible: root.vertical ? root.wanted : implicitWidth > 0
    implicitWidth: root.vertical ? Appearance.sizes.verticalBarWidth : root.wanted ? pill.width : 0
    implicitHeight: root.vertical ? pill.height : Appearance.sizes.barHeight

    Behavior on implicitWidth {
        enabled: Appearance.animationsEnabled
        animation: NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Appearance.animation.elementResize.type; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve }
    }

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    readonly property color accentColor: Appearance.angelEverywhere ? Appearance.angel.colPrimary
        : Appearance.inirEverywhere ? (Appearance.inir?.colAccent ?? Appearance.colors.colPrimary)
        : Appearance.auroraEverywhere ? (Appearance.aurora?.colAccent ?? Appearance.colors.colPrimary)
        : Appearance.colors.colPrimary

    onClicked: (mouse) => {
        if (mouse.button === Qt.LeftButton) ShellUpdates.openOverlay()
        else if (!ShellUpdates.isUpdating) ShellUpdates.dismiss()
    }

    // Easter egg: long-press instead of clicking and she takes the credit
    onPressAndHold: {
        if (Config.options?.mascot?.enable ?? false)
            ShellExec.ipc("mascot", "appearWithLine", ["update-ready", "top", Translation.tr("Pressed it. You're welcome.")])
    }

    // Background pill
    Rectangle {
        id: pill
        anchors.centerIn: parent
        width: contentRow.implicitWidth + 16
        height: contentRow.implicitHeight + 8
        radius: Appearance.angelEverywhere ? Appearance.angel.roundingSmall : height / 2
        scale: (!ShellUpdates.isUpdating && root.pressed) ? 0.93 : ((!ShellUpdates.isUpdating && root.containsMouse) ? 1.03 : 1.0)
        color: {
            if (ShellUpdates.isUpdating) {
                if (Appearance.angelEverywhere) return ColorUtils.transparentize(Appearance.angel.colPrimary, 0.92)
                if (Appearance.inirEverywhere) return ColorUtils.transparentize(Appearance.inir?.colAccent ?? Appearance.colors.colPrimary, 0.92)
                if (Appearance.auroraEverywhere) return ColorUtils.transparentize(Appearance.aurora?.colAccent ?? Appearance.colors.colPrimary, 0.92)
                return ColorUtils.transparentize(Appearance.colors.colPrimary, 0.92)
            }
            if (root.pressed) {
                if (Appearance.angelEverywhere) return Appearance.angel.colGlassCardActive
                if (Appearance.inirEverywhere) return Appearance.inir.colLayer2Active
                if (Appearance.auroraEverywhere) return Appearance.aurora.colSubSurfaceActive
                return Appearance.colors.colLayer1Active
            }
            if (root.containsMouse) {
                if (Appearance.angelEverywhere) return Appearance.angel.colGlassCardHover
                if (Appearance.inirEverywhere) return Appearance.inir.colLayer1Hover
                if (Appearance.auroraEverywhere) return Appearance.aurora.colSubSurface
                return Appearance.colors.colLayer1Hover
            }
            if (Appearance.angelEverywhere) return ColorUtils.transparentize(Appearance.angel.colPrimary, 0.85)
            if (Appearance.inirEverywhere) return ColorUtils.transparentize(Appearance.inir?.colAccent ?? Appearance.colors.colPrimary, 0.85)
            if (Appearance.auroraEverywhere) return ColorUtils.transparentize(Appearance.aurora?.colAccent ?? Appearance.colors.colPrimary, 0.85)
            return ColorUtils.transparentize(Appearance.colors.colPrimary, 0.88)
        }

        border.width: (Appearance.angelEverywhere || Appearance.inirEverywhere) ? 1 : 0
        border.color: Appearance.angelEverywhere ? Appearance.angel.colBorder
            : Appearance.inirEverywhere ? Appearance.inir.colBorder : "transparent"

        Behavior on color {
            enabled: Appearance.colourFades
            animation: ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
        }
        Behavior on scale {
            enabled: Appearance.animationsEnabled
            NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
        }
    }

    GridLayout {
        id: contentRow
        anchors.centerIn: pill
        columns: root.vertical ? 1 : -1
        columnSpacing: 5
        rowSpacing: 2

        UpdateMark {
            Layout.alignment: Qt.AlignCenter
            size: 14
            ink: Appearance.colors.colOnLayer0
            accent: root.accentColor
            track: Qt.alpha(ink, 0.24)
            progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
        }
        StyledText {
            Layout.alignment: Qt.AlignCenter
            visible: text.length > 0
            text: ShellUpdates.isUpdating ? ShellUpdates.progressText : ""
            font.pixelSize: root.vertical ? Appearance.font.pixelSize.smallest : Appearance.font.pixelSize.smaller
            font.weight: Font.DemiBold
            color: root.accentColor
        }
    }

    StyledPopup {
        hoverTarget: root
        ShellUpdateSummary {}
    }
}
