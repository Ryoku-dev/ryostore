import QtQuick
import shell.barkit as PlatformShape
import QtQuick.Layouts
import nomarchy.Commons
import Ryoku.Ui.Singletons

Item {
    implicitWidth: 720
    implicitHeight: 250
    PlatformShape.StyleRect {
        anchors.centerIn: parent
        width: 340; height: 220
        color: Color.menu.background
        radius: Style.cornerRadius
        border.color: Color.menu.border
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Style.spacing.panelPadding
            spacing: Style.spacing.sm
            Text { text: I18n.tr("Search apps and actions"); color: Color.menu.text; font.family: Style.font.menuFamily; font.pixelSize: Style.font.body }
            Repeater {
                model: [I18n.tr("Apps"), I18n.tr("Settings"), I18n.tr("System")]
                Text { required property string modelData; text: modelData; color: Color.menu.text; font.family: Style.font.menuFamily; font.pixelSize: Style.font.body; Layout.fillHeight: true }
            }
        }
    }
}
