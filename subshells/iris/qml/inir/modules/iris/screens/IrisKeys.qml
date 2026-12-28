pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.state
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.frame
import inir.modules.iris.album.kit

// Every shortcut of the computer on one page, in as many columns as fit. A letter typed filters them where they stand; the
// periodic table keeps its own side.
PanelWindow {
    id: root

    readonly property bool open: GlobalStates.cheatsheetOpen
    readonly property real d: IrisStyle.density
    readonly property real shown: Math.max(0, Math.min(1, rise.value))
    property string words: ""
    property int page: Persistent.states?.cheatsheet?.tabIndex ?? 0
    readonly property real wide: Math.min(root.width - 2 * Math.round(40 * root.d), Math.round(1680 * root.d))
    readonly property int columns: Math.max(1, Math.min(4, Math.floor(root.wide / Math.round(390 * root.d))))

    readonly property var groups: {
        const asked = root.words.trim().toLowerCase()
        return Array.from(NiriKeybinds.keybinds?.children ?? []).map(category => {
            const name = String(category.name ?? "")
            const whole = asked.length > 0 && (name + " " + Translation.tr(name)).toLowerCase().includes(asked)
            return { name: name, keys: Array.from(category.children?.[0]?.keybinds ?? []).filter(bind => asked.length === 0 || whole
                || [bind.key, bind.comment, Translation.trLabel(bind.comment ?? ""), ...(bind.mods ?? [])].join(" ").toLowerCase().includes(asked)) }
        }).filter(group => group.keys.length > 0)
    }
    readonly property int count: root.groups.reduce((sum, group) => sum + group.keys.length, 0)
    // Each group goes under the shortest column so far, so the page ends even.
    readonly property var stacks: {
        const out = Array.from({ length: root.columns }, () => ({ height: 0, groups: [] }))
        for (const group of root.groups) {
            const shortest = out.reduce((best, stack) => stack.height < best.height ? stack : best, out[0])
            shortest.groups.push(group)
            shortest.height += group.keys.length + 2.4
        }
        return out.map(stack => stack.groups)
    }

    IrisOutputHold { id: hold; wanted: GlobalStates.focusedScreen; live: root.visible }
    screen: hold.output
    visible: root.open || rise.value > 0.004
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:cheatsheet"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: PolkitService.active || IrisState.menusUp > 0 ? WlrKeyboardFocus.None : root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: root.open ? sheet : null }

    IrisSpring { id: rise; surface: "panels"; intent: "auto"; minimum: 0; to: root.open && entrance.entered ? 1 : 0 }
    IrisEntrance { id: entrance; open: root.open; progress: rise.value }
    Component.onCompleted: root.standOver()
    onOpenChanged: if (root.open) { root.words = ""; field.text = ""; flick.contentY = 0; field.forceActiveFocus() }
    onVisibleChanged: root.standOver()
    onScreenChanged: root.standOver()
    Component.onDestruction: IrisFrame.stackOverlay("keys", "", false)
    function standOver(): void { IrisFrame.stackOverlay("keys", root.screen?.name ?? "", root.visible) }
    function close(): void { GlobalStates.cheatsheetOpen = false }
    function turnTo(page: int): void {
        root.page = (page + 2) % 2
        if (Persistent.states?.cheatsheet) Persistent.states.cheatsheet.tabIndex = root.page
        field.forceActiveFocus()
    }

    FocusScope {
        id: sheet
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const ctrl = event.modifiers & Qt.ControlModifier
            if (event.key === Qt.Key_Escape) { if (field.text.length > 0) field.text = ""; else root.close() }
            else if (ctrl && [Qt.Key_Tab, Qt.Key_PageDown].includes(event.key)) root.turnTo(root.page + 1)
            else if (ctrl && [Qt.Key_Backtab, Qt.Key_PageUp].includes(event.key)) root.turnTo(root.page - 1)
            else if (event.key === Qt.Key_Down) flick.go(Math.round(120 * root.d))
            else if (event.key === Qt.Key_Up) flick.go(-Math.round(120 * root.d))
            else if (event.key === Qt.Key_PageDown) flick.go(flick.height * 0.85)
            else if (event.key === Qt.Key_PageUp) flick.go(-flick.height * 0.85)
            else return
            event.accepted = true
        }

        Rectangle {
            anchors.fill: parent
            color: IrisStyle.surfaceOpaque
            opacity: Math.max(entrance.warmth, root.shown)
        }
        // Album opens every page with the picture, melting into it before the words begin.
        Loader {
            width: parent.width
            height: Math.round(380 * root.d)
            active: IrisDesign.album
            opacity: root.shown
            sourceComponent: IrisMelt { art: root.visible ? IrisTone.wallpaper : ""; from: 0; to: 0.94; least: Math.round(6 * root.d); wash: IrisTone.light ? 0.66 : 0.34 } // iris-literal: the page over its picture
        }
        Loader { anchors.fill: parent; active: IrisDesign.album; opacity: root.shown; sourceComponent: AlbumGlow { strength: IrisTone.light ? 0.4 : 0.62 } }
        MouseArea { anchors.fill: parent; onClicked: root.close() }

        Item {
            anchors.fill: parent
            anchors.topMargin: Math.round((1 - root.shown) * 40 * root.d)
            opacity: Math.max(entrance.warmth, IrisStyle.contentAt(root.shown))

            Flickable {
                id: flick
                visible: root.page === 0
                x: Math.round((root.width - root.wide) / 2)
                y: head.y + head.height
                width: root.wide
                height: root.height - y
                contentWidth: width
                contentHeight: body.height + Math.round(72 * root.d)
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                IrisScrollFeel {}
                NumberAnimation { id: glide; target: flick; property: "contentY"; duration: IrisStyle.duration(260); easing.type: Easing.OutCubic }
                function go(by: real): void {
                    const from = glide.running ? glide.to : flick.contentY
                    glide.stop()
                    glide.to = Math.max(0, Math.min(flick.contentHeight - flick.height, from + by))
                    glide.start()
                }
                Row {
                    id: body
                    y: Math.round(12 * root.d)
                    spacing: Math.round((IrisDesign.album ? 40 : 16) * root.d)
                    Repeater {
                        model: root.columns
                        Column {
                            id: stack
                            required property int index
                            width: Math.floor((root.wide - (root.columns - 1) * body.spacing) / root.columns)
                            spacing: Math.round((IrisDesign.album ? 24 : 16) * root.d)
                            Repeater {
                                model: ScriptModel { values: root.stacks[stack.index] ?? []; objectProp: "name" }
                                IrisKeyCard { required property var modelData; width: stack.width; group: modelData }
                            }
                        }
                    }
                }
            }
            IrisEmpty {
                visible: root.page === 0 && root.count === 0
                anchors.centerIn: parent
                width: Math.round(360 * root.d)
                glyph: "keyboard"
                text: Translation.tr("No results")
            }
            Loader {
                active: root.page === 1
                x: Math.round((root.width - width) / 2)
                y: flick.y
                width: Math.min(root.wide, Math.round(1320 * root.d))
                height: flick.height
                source: active ? Plugins.baseUrl("modules/shared/cheatsheet/CheatsheetPeriodicTable.qml") : ""
            }

            Item {
                id: head
                x: flick.x
                y: Math.round(36 * root.d)
                width: root.wide
                height: Math.round(76 * root.d)
                IrisText {
                    visible: root.width > Math.round(1000 * root.d)
                    anchors.verticalCenter: seek.verticalCenter
                    text: Translation.tr("Keybinds")
                    font.family: IrisStyle.fontTitle
                    font.pixelSize: Math.round(32 * root.d) // iris-literal: the page's one title
                    font.weight: IrisStyle.weight(Font.Bold)
                }
                Rectangle {
                    id: seek
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.min(Math.round(460 * root.d), parent.width * 0.42)
                    height: Math.round(48 * root.d)
                    radius: height / 2
                    color: IrisDesign.album ? "transparent" : IrisStyle.fill
                    Rectangle { visible: IrisDesign.album; y: parent.height - Math.round(4 * root.d); width: parent.width; height: 1; color: field.text.length > 0 ? IrisStyle.text : IrisStyle.textTertiary }
                    MaterialSymbol { id: glass; x: IrisDesign.album ? 0 : Math.round(18 * root.d); anchors.verticalCenter: parent.verticalCenter; text: "search"; iconSize: Math.round(22 * root.d); color: IrisStyle.textSecondary }
                    TextInput {
                        id: field
                        anchors { left: glass.right; right: parent.right; leftMargin: Math.round(10 * root.d); rightMargin: Math.round(18 * root.d); verticalCenter: parent.verticalCenter }
                        focus: true
                        clip: true
                        color: IrisStyle.text
                        selectionColor: IrisStyle.accentFill
                        selectedTextColor: IrisStyle.inkOnAccentFill
                        font.family: IrisStyle.fontRead
                        font.pixelSize: IrisStyle.typeHeadline
                        font.weight: IrisStyle.weight(Font.Medium)
                        cursorDelegate: TextCursor { accent: IrisStyle.accent }
                        Accessible.name: Translation.tr("Search")
                        onTextChanged: { root.words = text; if (text.length > 0 && root.page !== 0) root.turnTo(0); flick.contentY = 0 }
                        IrisText {
                            visible: field.text.length === 0 && !field.inputMethodComposing
                            anchors.verticalCenter: parent.verticalCenter
                            text: Translation.tr("Search")
                            color: IrisStyle.textTertiary
                            font: field.font
                        }
                    }
                }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: seek.verticalCenter
                    spacing: Math.round(14 * root.d)
                    IrisSegmented {
                        id: sides
                        anchors.verticalCenter: parent.verticalCenter
                        width: sides.fitWidth
                        height: Math.round(36 * root.d)
                        accessibleName: Translation.tr("Keybinds")
                        options: [{ value: 0, label: "Keybinds" }, { value: 1, label: "Elements" }]
                        current: root.page
                        onPicked: value => root.turnTo(value)
                    }
                    AlbumMark { anchors.verticalCenter: parent.verticalCenter; glyph: "close"; label: Translation.tr("Close"); ink: IrisStyle.textSecondary; onClicked: root.close() }
                }
            }
        }
    }
}
