pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The system asks for a password, on one line of a prompt.
Scope {
    id: root
    property var targetScreen: null
    Connections {
        target: PolkitService
        function onActiveChanged(): void { root.targetScreen = PolkitService.active ? GlobalStates.focusedScreen : null }
    }
    Loader {
        active: PolkitService.active
        sourceComponent: PanelWindow {
            id: window
            screen: root.targetScreen ?? GlobalStates.focusedScreen ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            color: Qt.alpha(Tui.bg, 0.5)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:polkit"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur && card.blurs ? card.region : null
            readonly property string title: PolkitService.actionLabel !== Translation.tr("Authentication") ? PolkitService.actionLabel : Translation.tr("Your password is needed")
            property bool wrong: false
            Connections {
                target: PolkitService
                function onInteractionAvailableChanged(): void {
                    if (!PolkitService.interactionAvailable) return
                    window.wrong = field.tried
                    field.clear()
                    field.input.forceActiveFocus()
                }
            }
            TReveal {
                id: card
                width: Math.min(Tui.cw * 64, Tui.snapW(window.width - Tui.cw * 4))
                height: (Math.max(1, reason.lines) + 7) * Tui.ch
                x: Math.round((window.width - width) / 2)
                y: Math.round((window.height - height) / 2)
                Component.onCompleted: { open = true; field.input.forceActiveFocus() }
                TFrame {
                    id: pane
                    anchors.fill: parent
                    ground: true
                    focused: true
                    tone: window.wrong ? Tui.red : Tui.accent
                    titleTone: tone
                    title: window.title
                    padX: 2
                    TText { id: reason; y: Tui.ch; width: parent.width; say: PolkitService.cleanMessage; color: Tui.soft; wrapMode: Text.Wrap; maximumLineCount: 5; visible: say.length > 0 }
                    TField {
                        id: field
                        property bool tried: false
                        y: (reason.lines + 2) * Tui.ch
                        width: parent.width
                        secret: !(PolkitService.flow?.responseVisible ?? false)
                        enabled: PolkitService.interactionAvailable
                        prompt: "[sudo] " + Tui.say(Translation.tr("Password for %1")).arg(SystemInfo.username) + ": "
                        promptTone: window.wrong ? Tui.red : Tui.fg
                        onEntered: if (text.length > 0) { tried = true; PolkitService.submit(text) }
                        Keys.onEscapePressed: PolkitService.cancel()
                    }
                    TText { y: field.y + Tui.ch; visible: window.wrong; label: true; say: Translation.tr("Wrong password, try again"); color: Tui.red }
                    Row {
                        anchors { right: parent.right; bottom: parent.bottom }
                        TButton { hot: "esc"; label: Translation.tr("Cancel"); onClicked: PolkitService.cancel() }
                        TButton { hot: "⏎"; label: PolkitService.interactionAvailable ? Translation.tr("Allow") : Translation.tr("Checking…"); onClicked: field.entered() }
                    }
                }
            }
        }
    }
}
