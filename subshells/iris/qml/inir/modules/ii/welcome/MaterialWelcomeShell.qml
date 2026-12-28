pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.welcome
import inir.modules.common.widgets
import inir.modules.common.functions

// The wizard in Material 3 Expressive: two tonal panes. The left one speaks (a shape that morphs with the step, a display
// headline, the wavy progress); the right one is the sheet where the choices stand.
Item {
    id: shell
    readonly property var wizard: WelcomeHost.wizard
    readonly property var step: shell.wizard.steps[shell.wizard.currentStep]
    readonly property alias stage: stage
    readonly property bool narrow: shell.width < 1020 || shell.height < 620
    readonly property string progress: Translation.tr("Step %1 of %2").arg(shell.wizard.currentStep + 1).arg(shell.wizard.totalSteps)
    readonly property var shapes: [MaterialShape.Shape.Flower, MaterialShape.Shape.Cookie9Sided, MaterialShape.Shape.Clover8Leaf,
        MaterialShape.Shape.Puffy, MaterialShape.Shape.SoftBurst]

    Rectangle {
        anchors.fill: parent
        radius: 36
        color: Appearance.m3colors.m3surfaceContainerLow
    }
    GlyphField {
        anchors.fill: parent
        radius: 36
        ground: 0.4
    }

    Item {
        id: speech
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 32 }
        width: shell.narrow ? 0 : 280
        visible: !shell.narrow

        MaterialShapeWrappedMaterialSymbol {
            id: mark
            shape: shell.shapes[shell.wizard.currentStep] ?? MaterialShape.Shape.Flower
            implicitSize: 92
            iconSize: 40
            fill: 0
            text: shell.step.icon
            color: Appearance.m3colors.m3primaryContainer
            colSymbol: Appearance.m3colors.m3onPrimaryContainer
        }
        Column {
            anchors { top: mark.bottom; topMargin: 28; left: parent.left; right: parent.right }
            spacing: 14
            WelcomeText {
                width: parent.width
                text: shell.step.headline
                font.family: shell.wizard.welcomeFontTitle
                font.pixelSize: 44
                font.weight: Font.Bold
                font.letterSpacing: -0.6
                lineHeight: 0.98
                wrapMode: Text.WordWrap
                color: Appearance.m3colors.m3onSurface
            }
            WelcomeText {
                width: parent.width
                text: shell.step.subtitle
                font.pixelSize: 17
                lineHeight: 1.18
                wrapMode: Text.WordWrap
                color: Appearance.m3colors.m3onSurfaceVariant
            }
        }
        Column {
            anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
            spacing: 14
            WelcomeText {
                text: shell.progress
                font.pixelSize: shell.wizard.welcomeFontCaption
                font.weight: Font.DemiBold
                color: Appearance.m3colors.m3onSurfaceVariant
            }
            StyledProgressBar {
                width: parent.width
                valueBarWidth: parent.width
                valueBarHeight: 5
                wavy: true
                animateWave: false
                waveAmplitudeMultiplier: 0.55
                value: (shell.wizard.currentStep + 1) / shell.wizard.totalSteps
                highlightColor: Appearance.m3colors.m3primary
                trackColor: Appearance.m3colors.m3surfaceContainerHighest
            }
        }
    }

    Rectangle {
        id: sheet
        anchors { left: shell.narrow ? parent.left : speech.right; leftMargin: shell.narrow ? 14 : 32; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 14 }
        radius: 28
        color: Appearance.m3colors.m3surfaceContainerHigh

        RowLayout {
            id: compactHeading
            visible: shell.narrow
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20; topMargin: 14 }
            spacing: 12
            WelcomeText {
                Layout.fillWidth: true
                text: shell.step.headline
                font.family: shell.wizard.welcomeFontTitle
                font.pixelSize: Appearance.font.pixelSize.title
                font.weight: Font.Bold
                wrapMode: Text.Wrap
            }
            WelcomeText {
                text: shell.progress
                font.pixelSize: shell.wizard.welcomeFontCaption
                color: Appearance.m3colors.m3primary
                font.weight: Font.DemiBold
            }
        }
        Item {
            id: stage
            anchors { fill: parent; leftMargin: 20; rightMargin: 20; topMargin: shell.narrow ? compactHeading.height + 20 : 8; bottomMargin: 84 }
        }
        RowLayout {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 18 }
            spacing: 10
            RippleButton {
                visible: !shell.wizard.lastStep
                implicitHeight: 48
                implicitWidth: skipWords.implicitWidth + 32
                buttonRadius: 24
                colBackground: "transparent"
                colBackgroundHover: ColorUtils.applyAlpha(Appearance.m3colors.m3primary, 0.1)
                Accessible.name: skipWords.text
                onClicked: shell.wizard.skipRest()
                contentItem: Item {
                    WelcomeText {
                        id: skipWords
                        anchors.centerIn: parent
                        text: Translation.tr("Skip setup")
                        font.pixelSize: shell.wizard.welcomeFontBody
                        font.weight: Font.DemiBold
                        color: Appearance.m3colors.m3primary
                    }
                }
            }
            Item { Layout.fillWidth: true }
            WelcomeActionButton {
                visible: shell.wizard.currentStep > 0
                label: Translation.tr("Back")
                onClicked: shell.wizard.back()
            }
            WelcomeActionButton {
                primary: true
                label: shell.wizard.lastStep ? Translation.tr("Get Started") : Translation.tr("Continue")
                onClicked: shell.wizard.next()
            }
        }
    }
}
