pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.shared.lock
import inir.modules.ansi.style

// The lock is a login on the console: the wallpaper written in cells, the time, and one prompt.
MouseArea {
    id: root

    required property LockContext context
    readonly property var opts: Config.options?.ansi?.lock
    readonly property bool busy: root.context.unlockInProgress
    readonly property bool failed: root.context.showFailure && root.context.currentText.length === 0
    readonly property bool requirePasswordToPower: Config.options?.lock?.security?.requirePasswordToPower ?? true
    readonly property string layoutCode: NiriService.hasMultipleKeyboardLayouts ? String(NiriService.keyboardLayoutNames[NiriService.currentKeyboardLayoutIndex] ?? "").slice(0, 2).toLowerCase() : ""

    function take(): void { Qt.callLater(() => field.input.forceActiveFocus()) }
    function submit(): void { if (root.context.currentText.length > 0 && !root.busy) root.context.tryUnlock() }
    function power(action: var): void {
        if (!root.requirePasswordToPower) {
            if (action === LockContext.ActionEnum.Poweroff) Session.poweroff()
            else Session.reboot()
            return
        }
        root.context.targetAction = action
        if (root.context.currentText.length > 0) root.submit()
        else root.take()
    }
    hoverEnabled: true
    onClicked: root.take()
    Component.onCompleted: root.take()
    Connections {
        target: root.context
        function onShouldReFocus(): void { root.take() }
        function onFailed(): void { root.take() }
        function onCurrentTextChanged(): void { if (field.text !== root.context.currentText) field.text = root.context.currentText }
    }

    Rectangle { anchors.fill: parent; color: Tui.bg }
    readonly property string kind: { const asked = String(root.opts?.picture ?? "letters"); return asked === "look" ? Tui.pictures : Tui.oneOf(asked, ["letters", "halves", "braille", "shades", "picture"]) }
    readonly property string scene: String(root.opts?.scene ?? "none")
    Loader {
        anchors.fill: parent
        opacity: 1 - Tui.clamp(Number(root.opts?.dim ?? 0.45), 0, 1)
        sourceComponent: Tui.scenes.includes(root.scene) ? moving : still
    }
    Component { id: still; TPicture { source: Wallpapers.effectiveWallpaperUrl; kind: root.kind; answers: false } }
    Component { id: moving; TScene { scene: root.scene; kind: root.kind } }

    TFrame {
        id: pane
        readonly property int wide: Math.min(64, Tui.cols(root.width) - 4)
        width: pane.wide * Tui.cw
        height: Tui.ch * (figure.unitH * 5 / Tui.ch > 0 ? Math.ceil(figure.height / Tui.ch) + 9 : 12)
        // On the picture's own cells, so none of its letters is cut in two.
        x: Tui.snapW((root.width - width) / 2)
        y: Tui.snapH((root.height - height) / 2)
        ground: true
        groundColor: Qt.alpha(Tui.bg, Math.max(0.86, Tui.opacity))
        focused: true
        tone: root.failed ? Tui.red : Tui.accent
        titleTone: tone
        padX: 2
        padY: 0
        title: SystemInfo.distroName
        status: "tty1"
        footer: root.opts?.facts ?? true ? facts.said : ""
        TBig {
            id: figure
            y: Tui.ch
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale().toString(DateTime.clock.date, Config.options?.time?.format ?? "hh:mm").replace(/\s*[AaPp]\.?\s*[Mm]\.?$/, "")
            size: Math.min(2, figure.fit(pane.body.width, Tui.ch * 6))
            tone: root.failed ? Tui.red : Tui.accent
        }
        TText {
            id: day
            y: Math.ceil(figure.height / Tui.ch + 2) * Tui.ch
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            label: true
            say: Translation.locale.toString(DateTime.clock.date, "dddd d MMMM")
            color: Tui.soft
        }
        Column {
            y: day.y + Tui.ch * 2
            width: parent.width
            Row {
                TText { say: SystemInfo.hostname + " login: "; color: Tui.soft }
                TText { say: SystemInfo.username; font.bold: true }
            }
            TField {
                id: field
                width: parent.width
                secret: true
                prompt: Tui.say(Translation.tr("Password")) + ": "
                promptTone: Tui.soft
                input.inputMethodHints: Qt.ImhSensitiveData
                enabled: !root.busy
                input.onTextChanged: if (root.context.currentText !== input.text) root.context.currentText = input.text
                onEntered: root.submit()
                Keys.onEscapePressed: { root.context.resetTargetAction(); root.context.clearText() }
            }
            TText {
                label: true
                say: root.busy ? Translation.tr("Checking…") : root.failed ? Translation.tr("Login incorrect")
                    : root.context.targetAction === LockContext.ActionEnum.Poweroff ? Translation.tr("Enter your password to shut down") : root.context.targetAction === LockContext.ActionEnum.Reboot ? Translation.tr("Enter your password to restart") : ""
                color: root.failed ? Tui.red : Tui.dim
            }
        }
        QtObject {
            id: facts
            readonly property string said: [Battery.available ? "bat " + Math.round(Battery.percentage * 100) + "%" : "",
                Network.ethernet ? "eth" : Network.networkName, root.layoutCode.length > 0 ? "kbd " + root.layoutCode : ""].filter(part => part.length > 0).join("  ")
        }
        // The way out, on a ground of its own under the prompt.
        Rectangle {
            parent: pane
            x: pane.width - width - Tui.cw * 2
            y: pane.height
            width: ways.width
            height: Tui.ch
            color: Qt.alpha(Tui.bg, Math.max(0.86, Tui.opacity))
            Row {
                id: ways
                spacing: Tui.cw
                TButton { label: Translation.tr("Sleep"); onClicked: Session.suspend() }
                TButton { label: Translation.tr("Restart"); onClicked: root.power(LockContext.ActionEnum.Reboot) }
                TButton { label: Translation.tr("Shut down"); onClicked: root.power(LockContext.ActionEnum.Poweroff) }
            }
        }
    }
    TScan { anchors.fill: parent }
}
