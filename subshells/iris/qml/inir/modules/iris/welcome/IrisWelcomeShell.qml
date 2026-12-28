pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.welcome
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls
import inir.modules.iris.components as Iris

// The wizard in iRiS: one sheet of glass, the Island at its head carrying the steps, the words centred, one key.
Item {
    id: shell
    readonly property var wizard: WelcomeHost.wizard
    readonly property var step: shell.wizard.steps[shell.wizard.currentStep]
    readonly property alias stage: stage
    readonly property real side: shell.wizard.compact ? 26 : 34

    Iris.IrisMorphSurface {
        anchors.fill: parent
        open: shell.wizard._contentReady
        radius: IrisStyle.radiusPanel + 8
        color: PrismTheme.canvas
        light: IrisStyle.wallpaperLight
        motionSurface: "settings"
    }
    GlyphField {
        surface: "settings"
        active: IrisStyle.motionEnabled
        paper: IrisStyle.light
        anchors.fill: parent
        radius: IrisStyle.radiusPanel + 8
        tint: IrisStyle.accent
        warmth: IrisStyle.secondaryAccent
        ground: 0.4
    }

    Iris.IrisIconButton {
        x: shell.side - 8
        anchors.verticalCenter: island.verticalCenter
        visible: shell.wizard.currentStep > 0
        materialIcon: "chevron_left"
        iconSize: 22
        implicitWidth: 38
        tooltip: Translation.tr("Back")
        onClicked: shell.wizard.back()
    }
    Iris.IrisButton {
        anchors { right: parent.right; rightMargin: shell.side - 8; verticalCenter: island.verticalCenter }
        visible: !shell.wizard.lastStep
        quiet: true
        text: Translation.tr("Skip setup")
        onClicked: shell.wizard.skipRest()
    }

    // The Island: black in every scheme, as on the desktop; it widens for the step's name and its pips walk.
    Rectangle {
        id: island
        anchors.horizontalCenter: parent.horizontalCenter
        y: shell.wizard.compact ? 16 : 20
        height: 40
        width: islandRow.implicitWidth + 30
        radius: height / 2
        color: IrisStyle.posterGround
        Behavior on width { enabled: IrisStyle.motionEnabled; SpringAnimation { spring: 4.2; damping: 0.36; epsilon: 0.2 } }
        Row {
            id: islandRow
            anchors.centerIn: parent
            spacing: 12
            Iris.IrisMark { anchors.verticalCenter: parent.verticalCenter; implicitSize: 20 }
            WelcomeText {
                anchors.verticalCenter: parent.verticalCenter
                text: shell.step.title
                visible: shell.width >= 500
                color: IrisStyle.onMedia
                font.pixelSize: shell.wizard.welcomeFontCaption
                font.weight: Font.DemiBold
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Repeater {
                    model: shell.wizard.totalSteps
                    Rectangle {
                        id: pip
                        required property int index
                        readonly property bool here: index === shell.wizard.currentStep
                        width: pip.here ? 18 : 6
                        height: 6
                        radius: 3
                        color: pip.here ? IrisStyle.accentOnMedia : index < shell.wizard.currentStep ? IrisStyle.onMediaSecondary : IrisStyle.onMediaFillHover
                        Behavior on width { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                        TapHandler { margin: 6; onTapped: shell.wizard.go(pip.index) }
                    }
                }
            }
        }
    }

    Column {
        id: words
        anchors { top: island.bottom; topMargin: shell.wizard.compact ? 16 : 22; left: parent.left; right: parent.right; margins: shell.side }
        spacing: 5
        WelcomeText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: shell.step.headline
            font.family: IrisStyle.fontTitle
            font.pixelSize: shell.wizard.compact ? 31 : 36
            font.weight: Font.Bold
            font.letterSpacing: -0.8
            color: IrisStyle.textStrong
            wrapMode: Text.WordWrap
        }
        WelcomeText {
            width: parent.width
            visible: !shell.wizard.veryCompact
            horizontalAlignment: Text.AlignHCenter
            text: shell.step.subtitle
            font.pixelSize: 16
            color: IrisStyle.textSecondary
            wrapMode: Text.WordWrap
        }
    }
    Item {
        id: stage
        anchors { top: words.bottom; topMargin: 8; bottom: act.top; bottomMargin: 14; left: parent.left; right: parent.right; leftMargin: shell.side; rightMargin: shell.side }
    }
    // Prism's one act: the white key, standing on its lip
    PrismPill {
        id: act
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: shell.wizard.compact ? 18 : 24 }
        width: Math.max(implicitWidth, 240)
        height: PrismTheme.dp(40)
        tone: "solid"
        text: shell.wizard.lastStep ? Translation.tr("Get Started") : Translation.tr("Continue")
        onClicked: shell.wizard.next()
    }
}
