pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.settings
import inir.modules.iris.components

// The widgets, as a list of tracks: columns of rows that are all alike (a glyph, the name, what it shows), an aisle after
// another, and at the row's left one sleeve with the picture of whichever the hand is on. So what each one is called is
// read in the same place every time, and what it looks like is seen large, one at a time.
// A click puts one on the desktop, a pull puts it where the hand lets go, and the list stays for the next one. Typing
// anywhere in it searches, in the field at its head's end, which the Deck holds: it is asked for before the gallery is there.
FocusScope {
    id: root

    property var entries: []
    property var categories: []
    property var categoryNames: ({})
    property int enabledCount: 0
    property var enabledOf: key => false
    property var portraits: null
    property Item carrier: null
    property Item ghostLayer: null
    // Only the ones on the desktop.
    property bool onlyOut: false
    property bool confirmingClear: false
    // A widget of the desktop is held over the row: let go, it comes off.
    property bool receiving: false
    // What the field holds, whether it is being typed in, and the room it takes at the head's end.
    property string query: ""
    property bool searching: false
    property real fieldRoom: 0
    readonly property alias headHeight: head.height
    // Where the row starts and ends: under the line's own edge.
    property real edge: Math.round(24 * root.d)
    signal typed(string what)
    signal searchLeft()
    signal searchWanted()
    readonly property real d: IrisStyle.density
    // As many rows as fit at a height the hand hits without aiming; the rest of the height goes to them.
    readonly property int rows: Math.max(2, Math.floor(view.height / (50 * root.d)))
    readonly property real rowHeight: Math.floor(view.height / root.rows)
    readonly property real columnWidth: Math.round(288 * root.d)
    // `byKeys`: taken with Enter, so the arrows stay with the row.
    signal taken(Item tile, bool byKeys)
    signal putBack(Item tile)
    signal cleared()
    signal settled()

    function enter(): void {
        const first = root.tiles()[0]
        if (!first) return
        first.forceActiveFocus(Qt.TabFocusReason)
        root.reveal(first)
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Right) { root.enter(); event.accepted = true; return }
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
        if (!/^[^\s\x00-\x1f\x7f]+$/.test(event.text)) return
        root.typed(event.text)
        event.accepted = true
    }
    function stepBack(): bool {
        if (root.confirmingClear) { root.confirmingClear = false; return true }
        if (root.onlyOut) { root.onlyOut = false; return true }
        return false
    }
    // With nothing left out there the row goes back to everything.
    onEnabledCountChanged: if (root.enabledCount === 0) root.onlyOut = false
    onOnlyOutChanged: {
        root.confirmingClear = false
        root.rewind()
    }

    readonly property string wanted: root.query.trim()
    readonly property bool finding: root.wanted.length > 0
    // [{ id, entries }]: what the search found in one run, the ones out, else an aisle after another.
    readonly property var sections: {
        if (root.finding) {
            const found = root.entries.map(entry => ({ entry: entry, score: IrisSearch.score(root.wanted, entry) }))
                .filter(item => item.score > 0).sort((a, b) => b.score - a.score).map(item => item.entry)
            return found.length > 0 ? [{ id: "found", entries: found }] : []
        }
        if (root.onlyOut) {
            Config.revision
            const out = root.entries.filter(entry => root.enabledOf(entry.key))
            return out.length > 0 ? [{ id: "out", entries: out }] : []
        }
        return root.categories.map(id => ({ id: id, entries: root.entries.filter(entry => entry.category === id) }))
    }
    readonly property bool whole: !root.finding && !root.onlyOut
    onWantedChanged: root.rewind()

    // ── Where the row stands ──
    // The aisle at the row's head, or the one asked for last while the row cannot bring it there.
    property string place: root.categories[0] ?? ""
    property bool led: false
    readonly property real end: Math.max(0, view.contentWidth - view.width)
    function clampX(x: real): real { return Math.max(0, Math.min(root.end, x)) }
    function rewind(): void {
        slide.stop()
        view.contentX = 0
        root.place = root.categories[0] ?? ""
    }
    function slideTo(x: real): void {
        slide.stop()
        slide.to = root.clampX(x)
        slide.start()
    }
    function readPlace(): void {
        if (!root.whole || root.led) return
        let at = root.categories[0] ?? ""
        for (let i = 0; i < sectionList.count; i++) {
            const item = sectionList.itemAt(i)
            if (item && item.x <= view.contentX + view.width * 0.3) at = item.modelData.id
        }
        root.place = root.end > 0 && view.contentX >= root.end - 1 ? root.categories[root.categories.length - 1] : at
    }
    function lead(id: string): void {
        root.searchLeft()
        root.onlyOut = false
        for (let i = 0; i < sectionList.count; i++) {
            const item = sectionList.itemAt(i)
            if (item?.modelData.id !== id) continue
            root.led = true
            root.place = id
            root.slideTo(i === 0 ? 0 : item.x + item.lead)
        }
    }
    NumberAnimation {
        id: slide
        target: view
        property: "contentX"
        duration: IrisStyle.duration(320)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: IrisStyle.morphCurve
        onFinished: root.settled()
    }

    // The one the sleeve shows: under the hand, else the last one looked at.
    property var subject: null
    readonly property var shownSubject: root.entries.find(entry => entry.key === root.subject?.key) ?? root.sections[0]?.entries[0] ?? null
    // The hand crossing the list on its way elsewhere does not turn the sleeve at every row.
    property var asked: null
    function look(entry: var, now: bool): void {
        root.asked = entry
        if (now) { dwell.stop(); root.subject = entry }
        else dwell.restart()
    }
    Timer { id: dwell; interval: 70; onTriggered: root.subject = root.asked }
    onSectionsChanged: { root.settled(); if (root.finding && root.sections.length > 0) root.look(root.sections[0].entries[0], true) }

    // Every tile on show, in reading order.
    function tiles(): var {
        const out = []
        for (let i = 0; i < sectionList.count; i++)
            for (const child of (sectionList.itemAt(i)?.run.children ?? [])) if (child.key !== undefined && child.visible) out.push(child)
        return out
    }
    function tileRect(tile: Item): rect {
        const at = tile.picture.mapToItem(null, 0, 0)
        const left = view.mapToItem(null, 0, 0).x
        const w = tile.picture.width
        return Qt.rect(Math.max(left, Math.min(left + view.width - w, at.x)), at.y, w, tile.picture.height)
    }
    function reveal(tile: Item): void {
        const x = tile.mapToItem(view.contentItem, 0, 0).x
        const pad = Math.round(48 * root.d)
        root.led = false
        const from = slide.running ? slide.to : view.contentX
        root.slideTo(Math.max(x + tile.width + pad - view.width, Math.min(from, x - pad)))
    }
    // Up and down run through the list as it reads; to a side, the row at the same height of the next column.
    function walk(from: Item, step: int): void {
        const all = root.tiles()
        root.go(all[all.indexOf(from) + step] ?? null)
    }
    function cross(from: Item, side: int): void {
        const at = item => item.mapToItem(view.contentItem, 0, 0)
        const here = at(from)
        let best = null
        let cost = Infinity
        for (const tile of root.tiles()) {
            const there = at(tile)
            const away = (there.x - here.x) * side
            if (away < 8) continue
            const c = away * 10 + Math.abs(there.y - here.y)
            if (c < cost) { cost = c; best = tile }
        }
        root.go(best)
    }
    function go(tile: Item): void {
        if (!tile) return
        tile.forceActiveFocus(Qt.TabFocusReason)
        root.reveal(tile)
    }

    // An aisle's name as a heading that is also the way to it: the one at the row's head in full ink.
    component Aisle: IrisButton {
        id: aisle
        implicitHeight: head.height
        implicitWidth: aisleName.implicitWidth + Math.round(20 * root.d)
        buttonRadius: IrisStyle.capsule(height)
        buttonRadiusPressed: buttonRadius
        quiet: true
        colBackgroundToggled: "transparent"
        colBackgroundToggledHover: "transparent"
        colBackgroundHover: "transparent"
        Accessible.name: aisleName.text
        property alias label: aisleName.text
        IrisText {
            id: aisleName
            anchors.centerIn: parent
            color: aisle.selected ? IrisTone.ink : aisle.buttonHovered ? IrisTone.ink2 : IrisTone.ink3
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
            font.family: IrisStyle.fontTitle
            font.pixelSize: IrisStyle.typeTitle
            font.weight: IrisStyle.weight(Font.Bold)
        }
    }

    component HeadKey: AlbumKey {
        implicitHeight: head.height
        glyphSize: Math.round(17 * root.d)
    }

    RowLayout {
        id: head
        x: Math.round(view.x + view.lead - 10 * root.d)
        width: parent.width - x - root.edge - root.fieldRoom
        height: Math.round(34 * root.d)
        spacing: Math.round(6 * root.d)
        // On a narrow screen the key for what is out gives up its word before the aisles lose theirs.
        readonly property bool tight: aisles.implicitWidth + Math.round(290 * root.d) > width

        Row {
            id: aisles
            Repeater {
                model: root.categories
                delegate: Aisle {
                    required property string modelData
                    label: root.categoryNames[modelData] ?? modelData
                    selected: root.whole && root.place === modelData
                    onClicked: root.lead(modelData)
                }
            }
        }
        Item { Layout.fillWidth: true }
        // Clearing asks once, in the same place.
        HeadKey {
            visible: root.onlyOut && root.confirmingClear
            plain: true
            words: Translation.tr("Cancel")
            onClicked: root.confirmingClear = false
        }
        HeadKey {
            visible: root.onlyOut && root.enabledCount > 0
            words: Translation.tr("Clear")
            danger: true
            plain: !root.confirmingClear
            onClicked: {
                if (!root.confirmingClear) { root.confirmingClear = true; return }
                root.confirmingClear = false
                root.cleared()
            }
        }
        // What is out on the desktop, as what plays: the bars, how many, and the words in full ink while the row holds only them.
        MouseArea {
            id: out
            readonly property bool lit: root.onlyOut && !root.finding
            readonly property string label: Translation.tr("On the desktop")
            function toggle(): void {
                const on = out.lit
                root.searchLeft()
                root.onlyOut = !on
            }
            Layout.preferredWidth: outRow.implicitWidth + Math.round(20 * root.d)
            Layout.fillHeight: true
            visible: root.enabledCount > 0
            hoverEnabled: true
            activeFocusOnTab: visible
            cursorShape: Qt.PointingHandCursor
            onClicked: out.toggle()
            Keys.onReturnPressed: out.toggle()
            Keys.onSpacePressed: out.toggle()
            Accessible.role: Accessible.Button
            Accessible.name: out.label
            Accessible.checkable: true
            Accessible.checked: out.lit
            Accessible.onPressAction: out.toggle()
            Rectangle {
                anchors.fill: parent
                visible: out.activeFocus
                radius: IrisStyle.radiusChip
                color: "transparent"
                border.width: 2
                border.color: IrisTone.ink
            }
            Row {
                id: outRow
                anchors.centerIn: parent
                spacing: Math.round(8 * root.d)
                AlbumBars { anchors.verticalCenter: parent.verticalCenter }
                IrisText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: (head.tight ? "" : out.label + "  ") + root.enabledCount
                    color: out.lit ? IrisTone.ink : out.containsMouse ? IrisTone.ink2 : IrisTone.ink3
                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                    font.pixelSize: IrisStyle.typeBody
                    font.weight: IrisStyle.weight(Font.Bold)
                }
            }
            Loader {
                anchors.fill: parent
                active: head.tight
                sourceComponent: StyledToolTip { text: out.label; position: "top"; extraVisibleCondition: out.containsMouse }
            }
        }
    }

    Flickable {
        id: view
        // It runs from edge to edge of the screen, and starts where the line does.
        readonly property real lead: Math.round(28 * root.d)
        x: sleeve.x + sleeve.width
        y: head.height + Math.round(8 * root.d)
        width: root.width - x
        height: root.height - y
        contentWidth: row.width + 2 * lead
        contentHeight: height
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        interactive: !(root.carrier?.carrying ?? false)
        clip: true
        opacity: root.receiving ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
        onContentXChanged: root.readPlace()
        onContentWidthChanged: if (view.contentX > root.end) view.contentX = root.end
        onMovementStarted: { slide.stop(); root.led = false }
        onMovementEnded: root.settled()
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                root.led = false
                const sideways = Math.abs(event.angleDelta.x) > Math.abs(event.angleDelta.y)
                // A touchpad is followed 1:1; a wheel has no phase and moves a notch at a time.
                if (event.phase !== Qt.NoScrollPhase && (event.pixelDelta.x !== 0 || event.pixelDelta.y !== 0)) {
                    slide.stop()
                    view.contentX = root.clampX(view.contentX - (sideways ? event.pixelDelta.x : event.pixelDelta.y))
                    settle.restart()
                } else {
                    root.slideTo((slide.running ? slide.to : view.contentX) - (sideways ? event.angleDelta.x : event.angleDelta.y) / 120 * 220 * root.d)
                }
                event.accepted = true
            }
        }
        Timer { id: settle; interval: 160; onTriggered: root.settled() }

        Row {
            id: row
            x: view.lead
            height: view.height
            Repeater {
                id: sectionList
                model: ScriptModel { objectProp: "id"; values: root.sections }
                delegate: Item {
                    id: section
                    required property var modelData
                    required property int index
                    readonly property Item run: tileRow
                    // Aisles stand apart by a longer rest.
                    readonly property real lead: section.index > 0 ? Math.round(28 * root.d) : 0
                    width: section.lead + tileRow.width
                    height: row.height
                    Grid {
                        id: tileRow
                        x: section.lead
                        flow: Grid.TopToBottom
                        rows: root.rows
                        columnSpacing: Math.round(12 * root.d)
                        Repeater {
                            model: ScriptModel { objectProp: "key"; values: section.modelData.entries }
                            delegate: AlbumTile {
                                id: tile
                                required property int index
                                width: root.columnWidth
                                height: root.rowHeight
                                ruled: tile.index % root.rows > 0
                                pictureUrl: root.portraits?.url(tile.key) ?? ""
                                on: root.enabledOf(tile.key)
                                marked: root.finding && root.searching && tile.index === 0
                                carrier: root.carrier
                                ghostLayer: root.ghostLayer
                                onLooked: now => root.look(tile.modelData, now)
                                onTaken: byKeys => root.taken(tile, byKeys)
                                onPutBack: if (tile.on) root.putBack(tile)
                                Keys.onUpPressed: if (tile.index % root.rows === 0) root.searchWanted(); else root.walk(tile, -1)
                                Keys.onDownPressed: root.walk(tile, 1)
                                Keys.onLeftPressed: root.cross(tile, -1)
                                Keys.onRightPressed: root.cross(tile, 1)
                            }
                        }
                    }
                }
            }
        }
    }
    AlbumSleeve {
        id: sleeve
        x: root.edge
        height: root.height
        entry: root.shownSubject
        pictureOf: key => root.portraits?.url(key) ?? ""
        on: root.enabledOf(root.shownSubject?.key ?? "")
        carrier: root.carrier
        ghostLayer: root.ghostLayer
        onTaken: byKeys => root.taken(sleeve, byKeys)
        onPutBack: if (sleeve.on) root.putBack(sleeve)
    }
    AlbumShore {
        anchors.fill: view
        flick: view
        headReach: view.lead
        visible: !root.receiving
    }
    IrisText {
        anchors.centerIn: view
        visible: root.sections.length === 0 && !root.receiving
        width: Math.min(implicitWidth, view.width)
        elide: Text.ElideRight
        text: root.finding ? Translation.tr("No widget is called “%1”").arg(root.wanted) : Translation.tr("Nothing matches")
        color: IrisTone.ink2
        font.pixelSize: IrisStyle.typeBody
    }
    Row {
        anchors.centerIn: view
        spacing: Math.round(8 * root.d)
        visible: opacity > 0.01
        opacity: root.receiving ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            text: "remove_circle"
            fill: 1
            iconSize: Math.round(20 * root.d)
            color: IrisTone.danger
        }
        IrisText {
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr("Let go to take it out")
            color: IrisTone.ink
            font.pixelSize: IrisStyle.typeBody
            font.weight: IrisStyle.weight(Font.DemiBold)
        }
    }
}
