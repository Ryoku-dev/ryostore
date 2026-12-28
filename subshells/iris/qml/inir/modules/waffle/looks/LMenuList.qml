pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services

FocusScope {
    id: root

    property var rows: []
    property int current: -1
    property real minimumWidth: Lattice.s(200)
    property real maximumWidth: Lattice.s(360)
    readonly property bool glyphs: root.rows.some(row => String(row?.icon ?? row?.iconName ?? row?.image ?? "").length > 0 || row?.checked !== undefined)
    readonly property real rowHeight: Lattice.s(36)
    readonly property real widest: Math.max(0, ...Array.from(stack.children).map(child => child.natural ?? 0))
    signal chosen(var row)

    function label(row: var): string { return String(row?.label ?? row?.text ?? "") }
    function usable(i: int): bool { const row = root.rows[i]; return !!row && !row.line && row.enabled !== false }
    function move(by: int): void {
        if (!root.rows.length) return
        let i = root.current
        for (let n = 0; n < root.rows.length; n++) {
            i = (i + by + root.rows.length) % root.rows.length
            if (root.usable(i)) { root.current = i; return }
        }
    }
    function pick(i: int): void {
        if (!root.usable(i)) return
        const row = root.rows[i]
        const run = row.run ?? row.action
        root.chosen(row)
        if (typeof run === "function") run()
    }

    implicitWidth: Lattice.clamp(root.widest, root.minimumWidth, root.maximumWidth) + Lattice.space2 * 2
    implicitHeight: stack.implicitHeight + Lattice.space2 * 2
    activeFocusOnTab: true
    Keys.onUpPressed: root.move(-1)
    Keys.onDownPressed: root.move(1)
    Keys.onTabPressed: root.move(1)
    Keys.onBacktabPressed: root.move(-1)
    Keys.onRightPressed: if (root.rows[root.current]?.more) root.pick(root.current)
    Keys.onLeftPressed: {
        const i = root.rows.findIndex(row => !!row?.back)
        if (i >= 0) root.pick(i)
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) { root.current = -1; root.move(1) }
        else if (event.key === Qt.Key_End) { root.current = 0; root.move(-1) }
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) root.pick(root.current)
        else return
        event.accepted = true
    }
    onActiveFocusChanged: if (root.activeFocus && root.current < 0) root.move(1)
    onRowsChanged: {
        root.current = -1
        if (root.activeFocus) root.move(1)
    }

    Column {
        id: stack
        x: Lattice.space2
        y: Lattice.space2
        width: root.width - Lattice.space2 * 2

        Repeater {
            model: root.rows
            Item {
                id: entry
                required property var modelData
                required property int index
                readonly property bool line: !!entry.modelData?.line
                readonly property bool usable: root.usable(entry.index)
                readonly property bool lit: entry.index === root.current
                readonly property string icon: String(entry.modelData?.icon ?? entry.modelData?.iconName ?? "")
                readonly property string image: String(entry.modelData?.image ?? "")
                readonly property bool more: !!entry.modelData?.more
                readonly property bool checkable: entry.modelData?.checked !== undefined || entry.modelData?.on !== undefined
                readonly property bool checked: !!(entry.modelData?.checked ?? entry.modelData?.on)
                readonly property string detail: String(entry.modelData?.detail ?? entry.modelData?.shortcut ?? "")
                readonly property color ink: !entry.usable ? Lattice.textDisabled : entry.modelData?.danger ? Lattice.critical : Lattice.text
                readonly property real natural: entry.line ? 0 : Lattice.space4 * 2 + (root.glyphs ? Lattice.iconSize + Lattice.space4 : 0)
                    + words.implicitWidth + (entry.detail.length > 0 ? Lattice.space7 + aside.implicitWidth : 0)
                    + (entry.more ? Lattice.space5 + Lattice.s(12) : 0)
                width: stack.width
                height: entry.line ? Lattice.space3 + 1 : root.rowHeight

                LDivider {
                    visible: entry.line
                    anchors.verticalCenter: parent.verticalCenter
                    x: -Lattice.space2
                    width: stack.width + Lattice.space2 * 2
                }

                Rectangle {
                    visible: !entry.line
                    anchors.fill: parent
                    anchors.topMargin: 1
                    anchors.bottomMargin: 1
                    radius: Math.min(height / 2, Lattice.radiusControl)
                    color: !entry.usable ? "transparent" : hand.held ? Lattice.subtlePressed : entry.lit ? Lattice.subtleHover : "transparent"

                    Rectangle {
                        visible: entry.checkable && entry.checked && !root.glyphs
                        anchors.verticalCenter: parent.verticalCenter
                        width: Lattice.s(3)
                        height: Lattice.s(16)
                        radius: width / 2
                        color: Lattice.accent
                    }
                }

                IconImage {
                    visible: !entry.line && entry.image.length > 0 && !entry.checkable
                    x: Lattice.space4
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: Lattice.iconSize
                    asynchronous: true
                    mipmap: true
                    source: entry.image
                }
                LGlyph {
                    visible: !entry.line && ((entry.icon.length > 0 && entry.image.length === 0) || (entry.checkable && entry.checked))
                    x: Lattice.space4
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.checkable ? (entry.checked ? "check" : "") : entry.icon
                    filled: entry.checked
                    color: entry.checkable ? Lattice.accentText : entry.ink
                }
                LText {
                    id: words
                    visible: !entry.line
                    x: Lattice.space4 + (root.glyphs ? Lattice.iconSize + Lattice.space4 : 0)
                    width: Math.max(0, entry.width - x - Lattice.space4 - (aside.visible ? aside.implicitWidth + Lattice.space5 : 0) - (entry.more ? Lattice.s(12) + Lattice.space3 : 0))
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.label(entry.modelData)
                    color: entry.ink
                }
                LText {
                    id: aside
                    visible: !entry.line && entry.detail.length > 0
                    anchors.right: parent.right
                    anchors.rightMargin: Lattice.space4
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.detail
                    kind: "caption"
                    color: Lattice.textTertiary
                }

                LIcon {
                    visible: !entry.line && entry.more
                    anchors.right: parent.right
                    anchors.rightMargin: Lattice.space4
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevron-right"
                    size: Lattice.s(12)
                    color: entry.usable ? Lattice.textSecondary : Lattice.textDisabled
                }

                LPointer {
                    id: hand
                    anchors.fill: parent
                    enabled: !entry.line && entry.usable
                    onHoveredChanged: if (hand.hovered) root.current = entry.index
                    onClicked: root.pick(entry.index)
                }
            }
        }
    }
}
