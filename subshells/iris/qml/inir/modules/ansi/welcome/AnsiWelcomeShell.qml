pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.welcome
import inir.modules.ansi.style

// The first run in ANSi: one pane, its steps as the tabs of a program along the top, and its two keys at the foot.
Item {
    id: shell
    readonly property var wizard: WelcomeHost.wizard
    readonly property var step: shell.wizard.steps[shell.wizard.currentStep]
    readonly property alias stage: stage

    TFrame {
        id: pane
        width: Tui.snapW(parent.width)
        height: Tui.snapH(parent.height)
        ground: true
        groundColor: Tui.bg
        focused: true
        padX: 2
        title: "Shima"
        raw: true
        status: Translation.tr("Step %1 of %2").arg(shell.wizard.currentStep + 1).arg(shell.wizard.totalSteps)

        Row {
            id: tabs
            spacing: Tui.cw
            Repeater {
                model: shell.wizard.steps
                TButton {
                    required property int index
                    required property var modelData
                    readonly property bool here: index === shell.wizard.currentStep
                    readonly property bool roomy: pane.cols >= 90
                    plain: true
                    on: here
                    raw: true
                    label: (index < shell.wizard.currentStep ? "✓" : String(index + 1)) + (roomy || here ? " " + Tui.say(modelData.title) : "")
                    name: modelData.title
                    enabled: index <= shell.wizard.currentStep
                    onClicked: shell.wizard.go(index)
                }
            }
        }
        TButton {
            anchors.right: parent.right
            plain: true
            visible: !shell.wizard.lastStep
            label: Translation.tr("Skip setup")
            onClicked: shell.wizard.skipRest()
        }
        TText { id: head; y: Tui.ch * 2; width: parent.width; say: shell.step.headline; color: Tui.accent; font.bold: true }
        TText { id: sub; y: Tui.ch * 3; width: parent.width; visible: !shell.wizard.veryCompact; say: shell.step.subtitle; color: Tui.soft }
        Item {
            id: stage
            y: Tui.ch * (sub.visible ? 5 : 4)
            width: parent.width
            height: parent.height - y - Tui.ch * 2
        }
        TGauge { y: parent.height - Tui.ch; width: Math.min(Tui.cw * 24, parent.width / 3); value: (shell.wizard.currentStep + 1) / shell.wizard.totalSteps }
        Row {
            anchors.right: parent.right
            y: parent.height - Tui.ch
            spacing: Tui.cw
            TButton { visible: shell.wizard.currentStep > 0; label: Translation.tr("Back"); onClicked: shell.wizard.back() }
            TButton { on: true; label: shell.wizard.lastStep ? Translation.tr("Get Started") : Translation.tr("Continue"); onClicked: shell.wizard.next() }
        }
    }
    TScan { anchors.fill: pane }
}
