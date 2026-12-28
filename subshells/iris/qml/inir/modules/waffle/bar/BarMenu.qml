import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

BarPopup {
    id: root
    default property var menuData
    property var model: [
        { iconName: "start-here", text: "Start", action: () => {print("hello")} },
        { type : "separator" },
    ]
    readonly property bool hasIcons: model.some(item => item.iconName !== undefined && item.iconName !== "")
    padding: Lattice.space2
    
    // Context menus close on focus lost (click outside) and hover lost (mouse leaves)
    closeOnFocusLost: true
    closeOnHoverLost: true

    content: ColumnLayout {
        anchors.centerIn: parent
        spacing: 0

        Repeater {
            model: root.model
            delegate: DelegateChooser {
                role: "type"
                DelegateChoice {
                    roleValue: "separator"
                    Rectangle {
                        Layout.topMargin: 2
                        Layout.bottomMargin: 2
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Looks.colors.bg0Border
                    }
                }
                DelegateChoice {
                    roleValue: undefined
                    WButton {
                        id: btn
                        Layout.fillWidth: true
                        inset: Lattice.space1
                        radius: Lattice.radiusControl
                        border.width: 0
                        horizontalPadding: Lattice.space4
                        verticalPadding: Lattice.space3
                        font.pixelSize: Looks.font.pixelSize.small
                        readonly property var menuPopup: root
                        
                        // Hover más visible con accent color
                        colBackground: "transparent"
                        colBackgroundHover: Lattice.accentQuiet
                        colBackgroundActive: Lattice.subtlePressed

                        required property var modelData
                        forceShowIcon: root.hasIcons
                        icon.name: modelData.iconName ? modelData.iconName : ""
                        monochromeIcon: modelData.monochromeIcon ?? true
                        text: modelData.text ? modelData.text : ""

                        onClicked: {
                            if (modelData.action) modelData.action();
                            menuPopup.close();
                        }
                    }
                }
            }
        }
    }
}
