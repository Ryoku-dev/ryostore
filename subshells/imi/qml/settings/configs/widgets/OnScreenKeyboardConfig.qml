import QtQuick
import QtQuick.Layouts
import "../../../shared/common"
import "../../../shared/common/widgets"
import "../../../shared/services"
import "../../.."

Item {
    id: subPageRoot
    anchors.fill: parent

    property bool showBackButton: false
    signal goBack()

    ContentPage {
        anchors.fill: parent
        forceWidth: false

        RowLayout {
            visible: subPageRoot.showBackButton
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
                onClicked: subPageRoot.goBack()

                MaterialSymbol {
                    anchors.centerIn: parent
                    text: "arrow_back"
                    iconSize: Appearance.font.pixelSize.large
                    color: Appearance.colors.colOnSecondaryContainer
                }
            }

            StyledText {
                text: Translation.tr("On-Screen Keyboard")
                font.pixelSize: Appearance.font.pixelSize.large
                font.family: Appearance.font.family.title
                color: Appearance.colors.colOnLayer0
            }
        }

        KeyboardShortcutBox {
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            text: Translation.tr("Toggle On-Screen Keyboard")
            keys: ["Super", "K"]
        }

        ContentSection {
            title: Translation.tr("General")
            icon: "tune"

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                ConfigSwitch {
                    buttonIcon: "keyboard"
                    text: Translation.tr("Show on-screen keyboard")
                    checked: GlobalStates.oskOpen
                    onCheckedChanged: {
                        GlobalStates.oskOpen = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Open or close the virtual keyboard on screen")
                    }
                }

                ConfigSwitch {
                    buttonIcon: "splitscreen"
                    text: Translation.tr("Split the keyboard for thumb typing")
                    checked: Config.options.osk.split
                    onCheckedChanged: Config.options.osk.split = checked

                    StyledToolTip {
                        text: Translation.tr("Pushes the two halves apart with an empty middle. On a tablet held in two hands the middle columns of a full-width keyboard are out of reach of either thumb.")
                    }
                }
            }
        }
    }
}
