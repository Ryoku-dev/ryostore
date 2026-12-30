import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets

// What the update of a bar says under the pointer: the version, its first news or how far it goes.
Item {
    readonly property real minW: 220
    readonly property real maxW: 280
    anchors.centerIn: parent
    width: Math.min(Math.max(columnContent.implicitWidth, minW), maxW)
    height: columnContent.implicitHeight
    implicitWidth: width
    implicitHeight: height
    clip: true

    ColumnLayout {
        id: columnContent
        width: parent.width
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            UpdateMark {
                size: 28
                ink: Appearance.colors.colOnSurfaceVariant
                accent: Appearance.colors.colPrimary
                track: Appearance.colors.colOutlineVariant
                progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                StyledText {
                    Layout.fillWidth: true
                    text: ShellUpdates.headline
                    elide: Text.ElideRight
                    font { weight: Font.Medium; pixelSize: Appearance.font.pixelSize.normal }
                    color: Appearance.colors.colOnSurfaceVariant
                }
                StyledText {
                    Layout.fillWidth: true
                    text: ShellUpdates.isUpdating ? [ShellUpdates.updateStage, ShellUpdates.updateDetail].filter(text => text.length > 0).join(" · ") || ShellUpdates.standing
                        : ShellUpdates.repoDiverged ? Translation.tr("Repository history changed upstream") : ShellUpdates.standing
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                }
            }
        }

        Repeater {
            model: ShellUpdates.isUpdating ? [] : ShellUpdates.highlights
            StyledText {
                required property var modelData
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: modelData.text
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colOnSurfaceVariant
            }
        }

        // Non-main branch hint
        StyledText {
            visible: ShellUpdates.isNonMainBranch && !ShellUpdates.isUpdating
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: Translation.tr("You are on a non-release branch. Updates track this branch.")
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colTertiary
            wrapMode: Text.WordWrap
            opacity: 0.85
        }

        StyledText {
            visible: ShellUpdates.repoDiverged && !ShellUpdates.isUpdating
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: Translation.tr("Repair & Update will only auto-realign a clean checkout when Git recorded a forced upstream rewrite.")
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colWarning
            wrapMode: Text.WordWrap
        }

        // Error display
        RowLayout {
            spacing: 5
            visible: !ShellUpdates.isUpdating && ShellUpdates.lastError.length > 0
            Layout.fillWidth: true
            Layout.minimumWidth: 0

            MaterialSymbol {
                text: "error"
                color: Appearance.m3colors?.m3error ?? Appearance.colors.colOnSurfaceVariant
                iconSize: Appearance.font.pixelSize.large
            }
            StyledText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: ShellUpdates.lastError
                font.pixelSize: Appearance.font.pixelSize.smallest
                color: Appearance.m3colors?.m3error ?? Appearance.colors.colOnSurfaceVariant
                wrapMode: Text.WordWrap
            }
        }

        // Separator
        Rectangle {
            visible: !ShellUpdates.isUpdating
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: 2
            Layout.bottomMargin: 2
            color: Appearance.angelEverywhere ? Appearance.angel.colBorderSubtle
                : Appearance.inirEverywhere ? (Appearance.inir?.colBorder ?? Appearance.colors.colLayer0Border)
                : Appearance.colors.colLayer0Border
            opacity: 0.5
        }

        // Hint
        StyledText {
            visible: !ShellUpdates.isUpdating
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: Translation.tr("Click for details · Right-click to dismiss")
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colOnSurfaceVariant
            opacity: 0.6
        }
    }
}
