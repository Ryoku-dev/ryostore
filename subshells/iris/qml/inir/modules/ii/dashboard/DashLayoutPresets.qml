import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets

ColumnLayout {
    Layout.fillWidth: true
    spacing: 8
    ConfigSelectionArray {
        currentValue: DashboardLayouts.currentPreset
        options: [
            { displayName: Translation.tr("Overview"), icon: "space_dashboard", value: "overview" },
            { displayName: Translation.tr("Focus"), icon: "timer", value: "focus" },
            { displayName: Translation.tr("Media"), icon: "music_note", value: "media" },
            { displayName: Translation.tr("Minimal"), icon: "crop_square", value: "minimal" }
        ]
        onSelected: value => DashboardLayouts.applyPreset(value)
    }
    RippleButton {
        visible: DashboardLayouts.saved !== null
        implicitWidth: restoreLabel.implicitWidth + 28
        implicitHeight: 36
        buttonRadius: Appearance.rounding.small
        onClicked: DashboardLayouts.restore()
        contentItem: StyledText {
            id: restoreLabel
            text: Translation.tr("Restore saved layout")
            font.pixelSize: Appearance.font.pixelSize.small
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
