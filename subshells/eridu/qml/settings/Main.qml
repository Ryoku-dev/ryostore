import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../kit"

// Eridu's own settings, on Super+. The agent stays in view, so every change shows at once.
Scope {
    id: root
    property bool open: false
    property bool alive: false
    property var target: null
    property int page: 0
    readonly property bool shown: open
    function show(mon) { root.target = Stagehand.screenFor(mon); root.alive = true; root.open = true }
    function hide() { root.open = false }
    function toggle(mon) { root.open ? root.hide() : root.show(mon) }
    readonly property var pages: [
        { label: I18n.tr("Agent"), icon: "person", file: "StagePage.qml" },
        { label: I18n.tr("Look"), icon: "palette", file: "LookPage.qml" },
        { label: I18n.tr("Bar"), icon: "toolbar", file: "BarPage.qml" },
        { label: I18n.tr("Dock"), icon: "dock_to_bottom", file: "DockPage.qml" },
        { label: I18n.tr("Launcher"), icon: "apps", file: "LauncherPage.qml" },
        { label: I18n.tr("Widgets"), icon: "widgets", file: "WidgetsPage.qml" },
        { label: I18n.tr("Terminal"), icon: "terminal", file: "TerminalPage.qml" },
        { label: I18n.tr("Messages"), icon: "notifications", file: "AlertsPage.qml" },
        { label: I18n.tr("Motion"), icon: "animation", file: "MotionPage.qml" },
        { label: I18n.tr("About"), icon: "info", file: "AboutPage.qml" }
    ]

    LazyLoader {
        active: root.alive
        PanelWindow {
            id: win
            screen: root.target
            color: "transparent"
            anchors { left: true; right: true; top: true; bottom: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "eridu-settings"
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            readonly property real stage: Stagehand.stageWidth(root.target?.name ?? "")
            MouseArea { anchors.fill: parent; onClicked: root.hide() }

            Sheet {
                id: sheet
                stage: win.stage
                x: win.stage; width: parent.width - x; height: parent.height
                Behavior on x { NumberAnimation { duration: Look.swift; easing.type: Easing.OutCubic } }
                word: "NEW ERIDU  OPTIONS"
                open: root.open
                onClosed: root.alive = false
                MouseArea { anchors.fill: parent }

                FocusScope {
                    id: desk
                    readonly property real room: Math.min(parent.width - Look.px(80), Look.px(1240))
                    width: room; height: Math.min(parent.height - Look.px(150), Look.px(860))
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Math.max(Look.px(92), (parent.height - height) / 2)
                    focus: true
                    Keys.onEscapePressed: root.hide()

                    Housing {
                        id: nav
                        width: Math.min(Look.px(248), desk.width * 0.26); height: parent.height
                        activeFocusOnTab: true
                        focus: true
                        rimColor: activeFocus ? Look.rimHi : Look.rim
                        Keys.onUpPressed: root.page = Math.max(0, root.page - 1)
                        Keys.onDownPressed: root.page = Math.min(root.pages.length - 1, root.page + 1)
                        component Cap: Rectangle {
                            property string icon
                            property int by
                            width: parent.width - Look.px(8); x: Look.px(4); height: Look.px(34); radius: height / 2
                            color: capPress.flash > 0 ? Look.volt : Look.rim
                            Icon { anchors.centerIn: parent; name: parent.icon; size: 26; color: Look.ink }
                            Press { id: capPress; anchors.fill: parent; onActed: root.page = Math.max(0, Math.min(root.pages.length - 1, root.page + parent.by)) }
                        }
                        Cap { icon: "arrow_drop_up"; by: -1; y: Look.px(4) }
                        Cap { icon: "arrow_drop_down"; by: 1; y: parent.height - height - Look.px(4) }
                        Item {
                            id: list
                            y: Look.px(48); width: parent.width; height: parent.height - Look.px(96)
                            readonly property real pitch: Math.min(Look.px(66), height / root.pages.length)
                            Rectangle {
                                width: parent.width + Look.px(8); x: -Look.px(4); height: list.pitch - Look.px(2); radius: Look.px(7); color: Look.volt
                                y: root.page * list.pitch - Look.px(1)
                                Behavior on y { NumberAnimation { duration: Look.snap; easing.type: Easing.OutCubic } }
                                Component.onCompleted: Look.beat(this, true)
                                Component.onDestruction: Look.beat(this, false)
                            }
                            Repeater {
                                model: root.pages
                                Item {
                                    id: entry
                                    required property var modelData
                                    required property int index
                                    y: index * list.pitch; width: parent.width; height: list.pitch - Look.px(4)
                                    Rectangle { width: parent.width; height: Look.px(3); y: list.pitch - Look.px(3); color: Look.shell; visible: entry.index !== root.page && entry.index !== root.page - 1 }
                                    Icon { x: Look.px(26); anchors.verticalCenter: parent.verticalCenter; name: entry.modelData.icon; size: 24; color: entry.index === root.page ? Look.onVolt : Look.steel }
                                    Say { x: Look.px(64); width: parent.width - x - Look.px(12); anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 19; text: entry.modelData.label; color: entry.index === root.page ? Look.onVolt : Look.paper }
                                    Press { anchors.fill: parent; Accessible.role: Accessible.PageTab; Accessible.name: entry.modelData.label; onActed: root.page = entry.index }
                                }
                            }
                        }
                    }
                    Housing {
                        anchors { left: nav.right; leftMargin: Look.px(14); right: parent.right; top: parent.top; bottom: parent.bottom }
                        Flickable {
                            id: flick
                            anchors { fill: parent; leftMargin: Look.px(28); rightMargin: Look.px(28); topMargin: Look.px(8); bottomMargin: Look.px(8) }
                            contentHeight: body.item ? body.item.implicitHeight + Look.px(48) : 0
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true
                            Loader {
                                id: body
                                y: Look.px(24); width: flick.width
                                source: root.pages[root.page].file
                                onLoaded: { flick.contentY = 0; item.width = Qt.binding(() => body.width); if (item.leave) item.leave.connect(root.hide); pop.restart() }
                                transform: Translate { id: shift }
                                ParallelAnimation {
                                    id: pop
                                    NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: Look.ms(90) }
                                    NumberAnimation { target: shift; property: "x"; from: Look.px(26); to: 0; duration: Look.quick; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                        Icon { name: "arrow_drop_down"; size: 34; color: Look.paper; visible: !flick.atYEnd; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -Look.px(6) } }
                    }
                }
                Closer { x: desk.x + Look.px(6); y: desk.y - Look.px(62); onClicked: root.hide() }
                Row {
                    anchors { right: desk.right; rightMargin: Look.px(10); top: desk.bottom; topMargin: Look.px(12) }
                    spacing: Look.px(20)
                    component Hint: Row {
                        property string key
                        property alias text: words.text
                        spacing: Look.px(7)
                        Rectangle { width: cap.implicitWidth + Look.px(14); height: Look.px(24); radius: height / 2; color: Look.shell; Say { id: cap; anchors.centerIn: parent; size: 11; text: parent.parent.key } }
                        Say { id: words; size: 13; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Hint { key: "↑ ↓"; text: I18n.tr("Chapter") }
                    Hint { key: "Tab"; text: I18n.tr("Next option") }
                    Hint { key: "Esc"; text: I18n.tr("Return") }
                }
            }
        }
    }
}
