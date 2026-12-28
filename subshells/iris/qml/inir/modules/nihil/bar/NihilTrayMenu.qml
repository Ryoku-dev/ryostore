pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.nihil.style

// A tray app's own menu on NiHiL's glass: its entries, marks, icons and submenus (walked in place, with a way back),
// under the icon that asked. Arrows move, Enter takes, Left goes back; a click outside or Escape closes it.
Item {
    id: root

    property var item: null
    property var screen: null
    // The icon's centre on its screen, and the edge the bar stands on: the menu opens beside the bar.
    property point at: Qt.point(0, 0)
    property string edge: "left"
    property var trail: []
    property int highlighted: -1

    readonly property var handle: root.item?.menu ?? null
    readonly property var current: root.trail.length > 0 ? root.trail[root.trail.length - 1] : root.handle
    // Open while it is wanted; the item and its rows stay until it has folded away, so it leaves whole.
    property bool open: false

    function show(item: var, screen: var, at: point, edge: string): void {
        root.trail = []
        root.highlighted = -1
        root.screen = screen
        root.at = at
        root.edge = edge
        root.item = item
        root.open = true
    }
    function close(): void { root.open = false }
    // An entry the app already took back (a new layout, or the app went away): its wrapper outlives it.
    function alive(entry: var): bool { return !!entry && typeof entry.triggered === "function" }
    function label(text: string): string {
        return String(text ?? "").replace(/__/g, "\u0000").replace(/_/g, "").replace(/\u0000/g, "_")
    }
    function take(row: var): void {
        if (!row || row.type || row.enabled === false) return
        if (row.back) { root.trail = root.trail.slice(0, -1); root.highlighted = -1; return }
        if (row.submenu) { root.trail = root.trail.concat([row.entry]); root.highlighted = -1; return }
        if (root.alive(row.entry)) row.entry.triggered()
        root.close()
    }
    function step(by: int): void {
        const rows = root.rows
        for (let i = 1; i <= rows.length; i++) {
            const at = (Math.max(root.highlighted, by > 0 ? -1 : 0) + by * i + rows.length * 4) % rows.length
            if (!rows[at].type && rows[at].enabled !== false) { root.highlighted = at; return }
        }
    }

    QsMenuOpener {
        id: opener
        menu: root.current
    }
    // Holds the whole menu while a submenu shows, or the runtime lets the root go and the submenu with it.
    QsMenuOpener {
        menu: root.handle
    }

    readonly property var rows: {
        const rows = []
        if (root.trail.length > 0) {
            rows.push({ back: true, text: root.label(root.trail[root.trail.length - 1]?.text ?? "") || Translation.tr("Back") })
            rows.push({ type: "separator" })
        }
        for (const entry of opener.children?.values ?? []) {
            if (!entry) continue
            if (entry.isSeparator) {
                if (rows.length > 0 && rows[rows.length - 1].type !== "separator") rows.push({ type: "separator" })
                continue
            }
            rows.push({
                entry,
                text: root.label(entry.text),
                image: String(entry.icon ?? ""),
                enabled: entry.enabled,
                mark: entry.buttonType === QsMenuButtonType.RadioButton ? "radio"
                    : entry.buttonType === QsMenuButtonType.CheckBox ? "check" : "",
                checked: entry.checkState === Qt.Checked,
                submenu: entry.hasChildren
            })
        }
        while (rows.length > 0 && rows[rows.length - 1].type === "separator") rows.pop()
        return rows
    }
    readonly property bool marked: root.rows.some(row => row.mark || row.image || row.back)
    readonly property string title: String(root.item?.tooltipTitle || root.item?.title || root.item?.id || "")

    // A layout the app replaces under the open menu: a submenu whose entry is gone falls back to the top.
    onRowsChanged: if (root.trail.some(entry => !root.alive(entry))) root.trail = []

    // Loaded from its opening until it has folded away.
    property bool held: false
    onOpenChanged: {
        if (root.open) {
            release.stop()
            root.held = true
        } else {
            release.restart()
        }
    }
    Timer {
        id: release
        interval: NihilStyle.durationRecede + 60
        onTriggered: {
            root.held = false
            if (root.open) return
            root.item = null
            root.trail = []
        }
    }

    LazyLoader {
        active: root.open || root.held

        NPopup {
            id: popup
            open: root.open
            screen: root.screen
            namespace: "nihil-tray-menu"
            blurPieces: [card.region]
            onDismissed: root.close()
            // It grows out of the bar, under the icon that opened it.
            origin: Qt.point(root.edge === "left" ? card.x : root.edge === "right" ? card.x + card.width
                    : NihilStyle.clamp(root.at.x, card.x, card.x + card.width),
                root.edge === "top" ? card.y : root.edge === "bottom" ? card.y + card.height
                    : NihilStyle.clamp(root.at.y, card.y, card.y + card.height))

            NGlass {
                id: card
                readonly property real edge: NihilStyle.s(8)
                width: NihilStyle.s(290)
                height: column.implicitHeight + NihilStyle.s(16)
                radius: NihilStyle.r(24)
                tint: NihilStyle.menuBackground
                followPointer: true
                readonly property real away: NihilStyle.barSpace + NihilStyle.s(8)
                x: root.edge === "left" ? card.away : root.edge === "right" ? popup.width - card.away - width
                    : NihilStyle.clamp(root.at.x - width / 2, edge, popup.width - width - edge)
                y: root.edge === "top" ? card.away : root.edge === "bottom" ? popup.height - card.away - height
                    : NihilStyle.clamp(root.at.y - NihilStyle.s(28), edge, popup.height - height - edge)

                // Clicks on the card stay on the card.
                MouseArea { anchors.fill: parent }

                focus: true
                Keys.onUpPressed: root.step(-1)
                Keys.onDownPressed: root.step(1)
                Keys.onReturnPressed: root.take(root.rows[root.highlighted])
                Keys.onEnterPressed: root.take(root.rows[root.highlighted])
                Keys.onRightPressed: if (root.rows[root.highlighted]?.submenu) root.take(root.rows[root.highlighted])
                Keys.onLeftPressed: if (root.trail.length > 0) { root.trail = root.trail.slice(0, -1); root.highlighted = -1 }

                Column {
                    id: column
                    x: NihilStyle.s(8)
                    y: NihilStyle.s(8)
                    width: parent.width - NihilStyle.s(16)

                    // The app's name over its entries.
                    Item {
                        width: parent.width
                        height: NihilStyle.s(44)
                        visible: root.trail.length === 0 && root.title.length > 0
                        Image {
                            id: appIcon
                            x: NihilStyle.s(10)
                            anchors.verticalCenter: parent.verticalCenter
                            width: NihilStyle.s(20)
                            height: width
                            sourceSize: Qt.size(width * 2, height * 2)
                            source: root.item ? TrayService.getSafeIcon(root.item) : ""
                        }
                        NText {
                            x: NihilStyle.s(40)
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - NihilStyle.s(10)
                            text: root.title
                            font.pixelSize: NihilStyle.textLarge
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }
                    }

                    Repeater {
                        model: root.rows
                        delegate: Item {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool line: row.modelData.type === "separator"
                            readonly property bool usable: !row.line && row.modelData.enabled !== false
                            width: column.width
                            readonly property bool hot: root.highlighted === row.index && row.usable
                            height: row.line ? NihilStyle.s(10) : NihilStyle.s(38)

                            MouseArea {
                                id: hit
                                anchors.fill: parent
                                visible: !row.line
                                enabled: row.usable
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: if (hit.containsMouse) root.highlighted = row.index
                                onClicked: root.take(row.modelData)

                                Rectangle {
                                    anchors.fill: parent
                                    radius: height / 2
                                    color: NihilStyle.accent
                                    visible: row.hot
                                }

                                // The entry's own mark: a check, a radio dot, its icon, or the way back.
                                Item {
                                    id: mark
                                    x: NihilStyle.s(12)
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: NihilStyle.s(16)
                                    height: width
                                    visible: root.marked
                                    NIcon {
                                        anchors.centerIn: parent
                                        visible: row.modelData.back || (row.modelData.mark === "check" && row.modelData.checked)
                                        text: row.modelData.back ? "chevron_left" : "check"
                                        size: NihilStyle.s(15)
                                        color: row.hot ? NihilStyle.accentText : row.modelData.back ? NihilStyle.textSecondary : NihilStyle.accent
                                    }
                                    Rectangle {
                                        anchors.centerIn: parent
                                        visible: row.modelData.mark === "radio"
                                        width: NihilStyle.s(12)
                                        height: width
                                        radius: width / 2
                                        color: "transparent"
                                        border.width: row.modelData.checked ? 0 : 1
                                        border.color: row.hot ? NihilStyle.accentText : NihilStyle.textTertiary
                                        Rectangle {
                                            anchors.centerIn: parent
                                            visible: row.modelData.checked === true
                                            width: parent.width
                                            height: width
                                            radius: width / 2
                                            color: row.hot ? NihilStyle.accentText : NihilStyle.accent
                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: NihilStyle.s(4)
                                                height: width
                                                radius: width / 2
                                                color: row.hot ? NihilStyle.accent : NihilStyle.accentText
                                            }
                                        }
                                    }
                                    Image {
                                        anchors.fill: parent
                                        visible: !row.modelData.mark && !row.modelData.back && row.modelData.image?.length > 0
                                        sourceSize: Qt.size(width * 2, height * 2)
                                        source: visible ? row.modelData.image : ""
                                        asynchronous: true
                                    }
                                }

                                NText {
                                    x: root.marked ? NihilStyle.s(38) : NihilStyle.s(16)
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - x - NihilStyle.s(row.modelData.submenu ? 32 : 16)
                                    text: row.modelData.text ?? ""
                                    color: row.hot ? NihilStyle.accentText : row.modelData.back ? NihilStyle.textSecondary : NihilStyle.text
                                    opacity: row.usable ? 1 : 0.4
                                    elide: Text.ElideRight
                                }
                                NIcon {
                                    anchors.right: parent.right
                                    anchors.rightMargin: NihilStyle.s(12)
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: row.modelData.submenu === true
                                    text: "chevron_right"
                                    size: NihilStyle.s(14)
                                    color: row.hot ? NihilStyle.accentText : NihilStyle.textSecondary
                                }
                            }
                        }
                    }

                    // An app that offers no entries still says so, instead of an empty card.
                    NText {
                        visible: root.rows.length === 0
                        x: NihilStyle.s(12)
                        height: NihilStyle.s(32)
                        verticalAlignment: Text.AlignVCenter
                        text: Translation.tr("No actions")
                        color: NihilStyle.textSecondary
                    }
                }
            }
        }
    }
}
