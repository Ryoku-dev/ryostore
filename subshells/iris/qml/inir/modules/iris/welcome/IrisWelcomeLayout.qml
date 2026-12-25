import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.welcome
import inir.modules.iris.style
import inir.modules.iris.preview
import inir.modules.iris.components as Iris

// The desktop as it will stand, live, and beside it the three things this step decides: where the Island sits, where
// the Dock goes, and whether widgets live on the wallpaper. The arrangement itself was chosen two steps back; it is not
// offered again here, so nothing on this page undoes that choice.
Flickable {
    id: page
    Iris.IrisScrollFeel {}
    readonly property var root: WelcomeHost.wizard
    readonly property bool narrow: width < 820
    readonly property real gap: root.compact ? 22 : 30
    readonly property real controlsWidth: page.narrow ? page.width : Math.min(380, Math.max(300, page.width * 0.36))
    readonly property real previewWidth: page.narrow ? page.width
        : Math.min(page.width - page.controlsWidth - page.gap, (page.height - page.topMargin - page.bottomMargin) * root.screenAspect)
    width: root.stepWidth
    contentHeight: grid.implicitHeight
    clip: true
    interactive: contentHeight > height
    topMargin: root.compact ? 8 : 14
    bottomMargin: 8

    component Caption: WelcomeText {
        Layout.fillWidth: true
        font.pixelSize: root.welcomeFontBody
        font.weight: Font.DemiBold
        color: root.welcomeOnSurface
    }
    component Rule: Iris.IrisHairline {
        Layout.fillWidth: true
        Layout.topMargin: 6
        Layout.bottomMargin: 6
    }

    GridLayout {
        id: grid
        width: parent.width
        columns: page.narrow ? 1 : 2
        columnSpacing: page.gap
        rowSpacing: 18

        // The subject: the desktop, drawn from the live config, at the screen's own proportions.
        IrisScreenPreview {
            Layout.preferredWidth: page.previewWidth
            Layout.preferredHeight: page.previewWidth / root.screenAspect
            Layout.alignment: Qt.AlignTop
            screen: root.focusedScreen
            maxScale: 1
            radius: IrisStyle.radiusPlate
        }

        ColumnLayout {
            Layout.preferredWidth: page.controlsWidth
            Layout.fillWidth: page.narrow
            Layout.alignment: Qt.AlignTop
            spacing: 10

            Caption { text: Translation.tr("Island edge") }
            WelcomeSegmentedControl {
                Layout.fillWidth: true
                currentValue: Config.options?.iris?.bar?.position ?? "top"
                options: [
                    { displayName: Translation.tr("Top"), icon: "vertical_align_top", value: "top" },
                    { displayName: Translation.tr("Bottom"), icon: "vertical_align_bottom", value: "bottom" },
                    { displayName: Translation.tr("Left"), icon: "align_horizontal_left", value: "left" },
                    { displayName: Translation.tr("Right"), icon: "align_horizontal_right", value: "right" }
                ]
                onSelected: value => Config.setNestedValue("iris.bar.position", value)
            }

            Rule {}

            Caption { text: Translation.tr("Dock edge") }
            WelcomeSegmentedControl {
                Layout.fillWidth: true
                currentValue: Config.options?.iris?.dock?.position ?? "auto"
                options: [
                    { displayName: Translation.tr("Auto"), icon: "swap_calls", value: "auto" },
                    { displayName: Translation.tr("Top"), icon: "north", value: "top" },
                    { displayName: Translation.tr("Bottom"), icon: "south", value: "bottom" },
                    { displayName: Translation.tr("Left"), icon: "west", value: "left" },
                    { displayName: Translation.tr("Right"), icon: "east", value: "right" }
                ]
                onSelected: value => Config.setNestedValue("iris.dock.position", value)
            }
            WelcomeText {
                Layout.fillWidth: true
                text: Translation.tr("Auto keeps the Dock opposite the Island. Choosing the same edge swaps them.")
                font.pixelSize: root.welcomeFontCaption
                color: root.welcomeSecondaryText
                wrapMode: Text.WordWrap
            }

            Rule {}

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                Caption { text: Translation.tr("Desktop widgets") }
                Iris.IrisSwitch {
                    on: Config.options?.iris?.modules?.desktopWidgets ?? true
                    name: Translation.tr("Desktop widgets")
                    onToggled: Config.setNestedValue("iris.modules.desktopWidgets", !on)
                }
            }
        }
    }
}
