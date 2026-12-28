pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.bar

// What just arrived, each in its pane. The bottom line of the pane is the time it has left; the pointer stops it.
Scope {
    id: root
    readonly property var opts: Config.options?.ansi?.notifications
    readonly property string position: Tui.oneOf(root.opts?.position ?? "topRight", ["topRight", "top", "topLeft", "bottomRight", "bottom", "bottomLeft", "off"])
    readonly property int most: Math.max(1, Math.min(8, Number(root.opts?.maxVisible ?? 4)))
    readonly property int lines: Math.max(0, Math.min(10, Number(root.opts?.lines ?? 3)))
    readonly property bool quiet: GlobalStates.screenLocked || (GameMode.active && GameMode.suppressNotifications)
    readonly property var arrived: root.quiet || root.position === "off" ? [] : Array.from(Notifications.popupList ?? []).slice(0, root.most)
    readonly property bool low: root.position.startsWith("bottom")
    readonly property bool wanted: root.arrived.length > 0
    Component.onCompleted: Notifications.ensureInitialized()

    LazyLoader {
        active: root.wanted
        component: PanelWindow {
            id: window
            screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: !root.low; bottom: root.low; left: root.position.endsWith("Left"); right: root.position.endsWith("Right") }
            readonly property string output: window.screen?.name ?? ""
            margins {
                top: AnsiBars.kept("top", window.output) + Math.round(Tui.ch / 2); bottom: AnsiBars.kept("bottom", window.output) + Math.round(Tui.ch / 2)
                left: Tui.cw; right: Tui.cw
            }
            implicitWidth: Math.max(28, Math.min(80, Number(root.opts?.width ?? 48))) * Tui.cw
            implicitHeight: Math.max(1, stack.height)
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:ansi-notices"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region { item: stack }
            BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur ? zone : null
            Region {
                id: zone
                regions: { const all = []; for (let i = 0; i < cards.count; i++) { const card = cards.itemAt(i); if (card && card.blurs) all.push(card.region) } return all }
            }
            Column {
                id: stack
                width: parent.width
                Repeater {
                    id: cards
                    model: ScriptModel { values: root.arrived; objectProp: "notificationId" }
                    TReveal {
                        id: card
                        required property var modelData
                        open: true
                        width: stack.width
                        height: pane.height
                        readonly property bool critical: card.modelData.urgency === NotificationUrgency.Critical
                        readonly property string body: StringUtils.stripHtmlTags(card.modelData.body ?? "").trim()
                        readonly property string art: !(root.opts?.pictures ?? true) || String(card.modelData.image ?? "").startsWith("image://icon/") ? "" : String(card.modelData.image ?? "")
                        readonly property var deeds: Array.from(card.modelData.actions ?? []).filter(action => action.identifier !== "default").slice(0, 3)
                        readonly property int span: Math.max(1000, card.modelData.timer?.interval ?? 7000)
                        property real remaining: 1
                        NumberAnimation on remaining {
                            id: drain
                            from: 1
                            to: 0
                            duration: card.span
                            running: !card.critical && Tui.motion > 0
                            paused: running && hand.hovered
                        }
                        HoverHandler { id: hand; onHoveredChanged: if (hand.hovered) Notifications.cancelTimeout(card.modelData.notificationId) }
                        TFrame {
                            id: pane
                            width: parent.width
                            height: (Math.max(texts.rows, card.art.length > 0 ? 4 : 1) + 2) * Tui.ch
                            ground: true
                            focused: hand.hovered
                            tone: card.critical ? Tui.red : pane.focused ? pane.wear.accent : pane.wear.line
                            titleTone: card.critical ? Tui.red : pane.wear.own ? pane.wear.title : Tui.accent
                            title: card.modelData.appName ?? ""
                            status: root.opts?.time ?? true ? Qt.locale().toString(new Date(card.modelData.time), "HH:mm") : ""
                            level: card.critical || Tui.motion <= 0 || hand.hovered ? -1 : card.remaining
                            levelTone: Tui.accent
                            TPicture { id: art; visible: card.art.length > 0; source: card.art; height: Tui.ch * 4; width: Math.round(height / Tui.cw) * Tui.cw; grain: 0.5 }
                            Column {
                                id: texts
                                readonly property int rows: Tui.rows(height)
                                x: card.art.length > 0 ? art.width + Tui.cw : 0
                                width: pane.body.width - x
                                TText { width: parent.width; say: card.modelData.summary ?? ""; font.bold: true; wrapMode: Text.Wrap; maximumLineCount: 2 }
                                TText { width: parent.width; visible: card.body.length > 0 && (root.lines > 0 || hand.hovered); say: card.body; color: Tui.soft; wrapMode: Text.Wrap; maximumLineCount: Math.max(root.lines, hand.hovered ? 6 : 0) }
                                Row {
                                    visible: card.deeds.length > 0
                                    Repeater {
                                        model: card.deeds
                                        TButton {
                                            required property var modelData
                                            raw: true
                                            focusable: false
                                            z: 2
                                            label: modelData.text
                                            onClicked: Notifications.attemptInvokeAction(card.modelData.notificationId, modelData.identifier)
                                        }
                                    }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                z: -1
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => mouse.button === Qt.LeftButton ? Notifications.open(card.modelData.notificationId) : Notifications.discardNotification(card.modelData.notificationId)
                                Accessible.role: Accessible.Button
                                Accessible.name: card.modelData.summary ?? ""
                            }
                        }
                    }
                }
            }
        }
    }
}
