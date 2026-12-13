import QtQuick
import QtQuick.Layouts
import "../../../common"
import "../../../common/widgets"
import "../../../../services"

Item {
    id: root

    implicitHeight: contentLayout.implicitHeight
    Layout.fillWidth: true

    StyledFlickable {
        id: flickable

        anchors.fill: parent
        contentHeight: contentLayout.implicitHeight
        contentWidth: width
        clip: true

        ColumnLayout {
            id: contentLayout

            width: flickable.width

            Repeater {
                model: [
                    { customTheme: false, builtInTheme: false },
                    { customTheme: false, builtInTheme: true },
                    { customTheme: true, builtInTheme: false }
                ]

                delegate: ColorPreviewGrid {
                    required property var modelData

                    customTheme: modelData.customTheme
                    builtInTheme: modelData.builtInTheme
                }
            }
        }
    }
}
