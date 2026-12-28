pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.welcome
import inir.modules.nihil.style

// The wizard in NiHiL: a pane of its glass, the bar standing at the left with a place for each step, light words, and the
// dial's ruler counting the way.
Item {
    id: shell
    readonly property var wizard: WelcomeHost.wizard
    readonly property var step: shell.wizard.steps[shell.wizard.currentStep]
    readonly property alias stage: stage
    readonly property int side: NihilStyle.s(30)

    NGlass {
        anchors.fill: parent
        radius: NihilStyle.radiusWindow
        tint: NihilStyle.dark ? Qt.alpha(NihilStyle.glassBase, 1) : NihilStyle.surface
        blurred: false
        followPointer: true
        activeGlow: 0.5
    }
    GlyphField {
        anchors.fill: parent
        radius: NihilStyle.radiusWindow
        tint: NihilStyle.accent
        warmth: NihilStyle.textSecondary
        ground: 0.42
    }

    NInset {
        id: rail
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: NihilStyle.s(14) }
        width: NihilStyle.s(60)
        radius: NihilStyle.radiusPanel - NihilStyle.s(2)

        NLogo {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: NihilStyle.s(18) }
            size: NihilStyle.s(26)
        }
        Column {
            anchors.centerIn: parent
            spacing: NihilStyle.s(10)
            Repeater {
                model: shell.wizard.steps
                NButton {
                    required property int index
                    required property var modelData
                    readonly property bool here: index === shell.wizard.currentStep
                    implicitWidth: NihilStyle.s(40)
                    implicitHeight: NihilStyle.s(40)
                    icon: index < shell.wizard.currentStep ? "check" : ({ waving_hand: "star", celebration: "bolt" })[modelData.icon] ?? modelData.icon
                    highlighted: here
                    enabled: index <= shell.wizard.currentStep
                    opacity: enabled ? 1 : 0.42
                    Accessible.name: modelData.title
                    onClicked: shell.wizard.go(index)
                }
            }
        }
        NButton {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: NihilStyle.s(12) }
            visible: !shell.wizard.lastStep
            icon: "close"
            Accessible.name: Translation.tr("Skip setup")
            onClicked: shell.wizard.skipRest()
        }
    }

    Column {
        id: words
        anchors { left: rail.right; leftMargin: shell.side; right: parent.right; rightMargin: shell.side; top: parent.top; topMargin: NihilStyle.s(26) }
        spacing: NihilStyle.s(4)
        NText {
            width: parent.width
            text: shell.step.headline
            font.pixelSize: NihilStyle.textHeadline
            font.weight: Font.Light
            font.letterSpacing: -0.6
        }
        NText {
            width: parent.width
            visible: !shell.wizard.veryCompact
            text: shell.step.subtitle
            color: NihilStyle.textSecondary
            font.pixelSize: NihilStyle.textBody + 1
        }
    }
    Item {
        id: stage
        anchors { left: words.left; right: words.right; top: words.bottom; topMargin: NihilStyle.s(8); bottom: foot.top; bottomMargin: NihilStyle.s(12) }
    }
    Item {
        id: foot
        anchors { left: words.left; right: words.right; bottom: parent.bottom; bottomMargin: NihilStyle.s(22) }
        height: NihilStyle.s(42)
        NRuler {
            anchors.verticalCenter: parent.verticalCenter
            width: NihilStyle.s(240)
            handled: false
            value: (shell.wizard.currentStep + 1) / shell.wizard.totalSteps
            name: Translation.tr("Step %1 of %2").arg(shell.wizard.currentStep + 1).arg(shell.wizard.totalSteps)
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: NihilStyle.s(8)
            NButton {
                visible: shell.wizard.currentStep > 0
                implicitHeight: NihilStyle.s(42)
                implicitWidth: NihilStyle.s(104)
                label: Translation.tr("Back")
                onClicked: shell.wizard.back()
            }
            NButton {
                implicitHeight: NihilStyle.s(42)
                implicitWidth: NihilStyle.s(152)
                highlighted: true
                label: shell.wizard.lastStep ? Translation.tr("Get Started") : Translation.tr("Continue")
                onClicked: shell.wizard.next()
            }
        }
    }
}
