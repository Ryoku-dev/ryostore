pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.onScreenKeyboard
import inir.modules.ansi.bar
import inir.modules.ansi.state
import inir.modules.ansi.style

// A keyboard to press on the screen, drawn as a table. The shared one types; dragged by its upper line it goes to a side.
Scope {
    id: root
    property bool pinned: Config.options?.osk?.pinnedOnStartup ?? false
    readonly property bool above: Config.options?.osk?.keepOnTop ?? false
    readonly property var screen: held.screen
    // It stays where it was opened.
    QtObject { id: held; property var screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]; Component.onCompleted: held.screen = held.screen }

    PanelWindow {
        id: window
        property bool remapping: false
        screen: root.screen
        visible: !GlobalStates.screenLocked && !window.remapping
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: "quickshell:ansi-keyboard"
        mask: Region { item: desk }
        BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur && reveal.blurs ? reveal.region : null

        // A layer keeps the order its windows were mapped in: mapped again it is over whatever opened after it.
        readonly property string rivals: [AnsiState.view, AnsiState.powerOpen, GlobalStates.settingsOverlayOpen, GlobalStates.overlayOpen, GlobalStates.regionSelectorOpen, GlobalStates.altSwitcherOpen].join()
        onRivalsChanged: if (root.above && !GlobalStates.screenLocked) { window.remapping = true; again.restart() }
        Timer { id: again; interval: 40; onTriggered: window.remapping = false }

        readonly property string output: window.screen?.name ?? ""
        readonly property int highest: AnsiBars.kept("top", window.output) + Tui.ch
        readonly property int lowest: window.height - AnsiBars.foot(window.output) - desk.height
        // The left, the middle or the right; the head or the foot.
        function settle(): void {
            const middle = desk.x + desk.width / 2
            glide.enabled = true
            desk.x = middle < window.width / 3 ? Tui.cw * 2 : middle > window.width * 2 / 3 ? window.width - desk.width - Tui.cw * 2 : Math.round((window.width - desk.width) / 2)
            desk.y = desk.y + desk.height / 2 < window.height / 2 ? window.highest : window.lowest
        }

        Item {
            id: desk
            width: keys.implicitWidth + Tui.cw * 4
            height: keys.implicitHeight + Math.round(Tui.ch * 3.5)
            x: Math.round((window.width - width) / 2)
            y: window.lowest
            Behavior on x { id: glide; enabled: false; NumberAnimation { duration: Tui.ms(180); easing.type: Easing.OutCubic } }
            Behavior on y { enabled: glide.enabled; NumberAnimation { duration: Tui.ms(180); easing.type: Easing.OutCubic } }

            TReveal {
                id: reveal
                anchors.fill: parent
                open: GlobalStates.oskOpen
                upward: true
                TFrame {
                    id: frame
                    anchors.fill: parent
                    ground: true
                    title: Translation.tr("Keyboard")
                    status: keys.currentLayout?.name_short ?? ""

                    THand {
                        id: grip
                        width: parent.width
                        height: Tui.ch
                        enabled: !root.pinned
                        cursorShape: root.pinned ? Qt.ArrowCursor : Qt.SizeAllCursor
                        drag.target: desk
                        drag.minimumX: 0
                        drag.maximumX: window.width - desk.width
                        drag.minimumY: 0
                        drag.maximumY: window.height - desk.height
                        drag.onActiveChanged: if (grip.drag.active) glide.enabled = false; else window.settle()
                        TText { visible: !root.pinned; say: "::::"; color: grip.over || grip.pressed ? Tui.accent : Tui.line }
                    }
                    Row {
                        anchors.right: parent.right
                        TButton { label: Translation.tr("Pin"); on: root.pinned; focusable: false; onClicked: root.pinned = !root.pinned }
                        TButton { label: Translation.tr("On top"); name: Translation.tr("Keep keyboard above launcher and other overlays"); on: root.above; focusable: false; onClicked: Config.setNestedValue("osk.keepOnTop", !root.above) }
                        TButton { label: Translation.tr("Hide"); focusable: false; onClicked: GlobalStates.oskOpen = false }
                    }
                    Rectangle { y: Math.round(Tui.ch * 1.5) - 1; width: keys.width; height: 1; color: Tui.line }
                    Rectangle { x: -1; y: Math.round(Tui.ch * 1.5) - 1; width: 1; height: keys.height + 1; color: Tui.line }
                    OskContent {
                        id: keys
                        y: Math.round(Tui.ch * 1.5)
                        width: implicitWidth
                        height: implicitHeight
                        keySpacing: 0
                        keyComponent: Component { KeyCap { required property var modelData; keyData: modelData } }
                    }
                }
            }
        }
    }
}
