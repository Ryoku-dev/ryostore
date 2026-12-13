import QtQuick
import QtQuick.Layouts
import Quickshell
import ".."
import "../../../services"

Item {
    id: root
    implicitHeight: col.implicitHeight

    ColumnLayout {
        id: col
        width: root.width
        spacing: 8

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: schemeGrid.implicitHeight + 20
            radius: Appearance.rounding.verylarge
            color: Appearance.colors.colUiBackground

            WindowGlass {
                anchors.fill: parent
                cardRadius: parent.radius
                tint: parent.color
            }

            GridLayout {
                id: schemeGrid
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
                columns: 3
                rowSpacing: 6
                columnSpacing: 6

                Repeater {
                    id: schemeRepeater
                    model: [
                        { value: "auto", displayName: Translation.tr("Auto"), icon: "auto_awesome" },
                        { value: "scheme-content", displayName: Translation.tr("Content"), icon: "image" },
                        { value: "scheme-expressive", displayName: Translation.tr("Expressive"), icon: "palette" },
                        { value: "scheme-fidelity", displayName: Translation.tr("Fidelity"), icon: "equal" },
                        { value: "scheme-fruit-salad", displayName: Translation.tr("Fruit Salad"), icon: "nutrition" },
                        { value: "scheme-monochrome", displayName: Translation.tr("Monochrome"), icon: "invert_colors" },
                        { value: "scheme-neutral", displayName: Translation.tr("Neutral"), icon: "tonality" },
                        { value: "scheme-rainbow", displayName: Translation.tr("Rainbow"), icon: "gradient" },
                        { value: "scheme-tonal-spot", displayName: Translation.tr("Tonal Spot"), icon: "lens" }
                    ]

                    delegate: Rectangle {
                        id: schemeTile
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        readonly property int row: Math.floor(index / schemeGrid.columns)
                        readonly property int col: index % schemeGrid.columns
                        readonly property int lastRow: Math.floor((schemeRepeater.count - 1) / schemeGrid.columns)
                        readonly property int lastRowCount: schemeRepeater.count - lastRow * schemeGrid.columns
                        readonly property bool isSelected: Config.options.appearance.palette.type === modelData.value
                        property real ownRadius: isSelected ? height / 2 : Appearance.rounding.normal
                        topLeftRadius: row === 0 && col === 0 ? Appearance.rounding.verylarge : ownRadius
                        topRightRadius: row === 0 && col === schemeGrid.columns - 1 ? Appearance.rounding.verylarge : ownRadius
                        bottomLeftRadius: row === lastRow && col === 0 ? Appearance.rounding.verylarge : ownRadius
                        bottomRightRadius: row === lastRow && col === lastRowCount - 1 ? Appearance.rounding.verylarge : ownRadius
                        color: isSelected ? Appearance.colors.colPrimary
                            : hoverArea.containsMouse ? Appearance.colors.colSecondaryContainerHover
                            : Appearance.colors.colSecondaryContainer
                        Behavior on ownRadius { animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this) }
                        Behavior on color { animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this) }
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: schemeTile.modelData.icon
                            iconSize: Appearance.font.pixelSize.larger
                            color: schemeTile.isSelected ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSecondaryContainer
                        }
                        MouseArea {
                            id: hoverArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Config.options.appearance.palette.type = schemeTile.modelData.value
                                Quickshell.execDetached(["bash", "-c", `${Directories.wallpaperSwitchScriptPath} --noswitch`])
                            }
                        }
                        StyledToolTip { text: schemeTile.modelData.displayName }
                    }
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            color: Appearance.colors.colOnLayer1
            text: Translation.tr("Ryogami manages wallpaper and transitions. Choose Wallpaper layout in the picker to edit layouts per display.")
        }

        RippleButton {
            Layout.fillWidth: true
            implicitHeight: 44
            buttonRadius: Appearance.rounding.normal
            colBackground: Appearance.colors.colLayer1
            colBackgroundHover: Appearance.colors.colLayer1Hover
            onClicked: Quickshell.execDetached(["ryogami", "wallpaper", "ui"])
            contentItem: StyledText {
                anchors.centerIn: parent
                text: Translation.tr("Open wallpaper picker")
                color: Appearance.colors.colOnLayer1
            }
        }

        RippleButton {
            Layout.fillWidth: true
            implicitHeight: 44
            buttonRadius: Appearance.rounding.normal
            colBackground: Appearance.colors.colLayer1
            colBackgroundHover: Appearance.colors.colLayer1Hover
            onClicked: Quickshell.execDetached(["ryogami", "wallpaper", "settings", "wallpaper", "transitions"])
            contentItem: StyledText {
                anchors.centerIn: parent
                text: Translation.tr("Wallpaper transition settings")
                color: Appearance.colors.colOnLayer1
            }
        }
    }
}
