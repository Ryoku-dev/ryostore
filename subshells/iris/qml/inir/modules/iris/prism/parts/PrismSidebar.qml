import QtQuick
import QtQuick.Effects
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// The sidebar is a map before it is a list: every chapter on one line that says what it holds, the chapter you are in
// open on its pages, the page you are on lit, and that page's outline under it. A long list of forty pages read as a
// wall; eleven chapters are read at a glance, and the one you need opens where it stands.
Item {
    id: root
    // A pinned row opens its page with the row lit.
    signal reach(var row)
    // Enter in the search: the page takes its first hit.
    signal searchEntered()
    property alias search: searchField
    // The body's corner radius: the list's fade meets the body's lower left corner.
    property real corner: 0
    // The open page's parts (its groups' names) under its line, and those the page shows now; a press goes to one.
    property var subsections: []
    property var reading: []
    signal pickGroup(string title)
    // Narrow room: the sidebar stands as a column of chapter marks, and a mark (or the search) opens the whole map over
    // the page until a page is chosen.
    property bool compact: false
    property bool peeking: false
    readonly property bool full: !root.compact || root.peeking
    FontMetrics { id: titles; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.row; font.weight: Font.DemiBold }
    FontMetrics { id: captions; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.small }
    // Leave room for the disclosure even at rest. Longer translations can borrow a little of the page.
    readonly property real fullWidth: {
        const font = titles.font
        const widest = Math.max(0, ...PrismModel.groups.map(name => titles.advanceWidth(Translation.tr(name))))
        return Math.min(PrismTheme.dp(306), Math.max(PrismTheme.dp(260), Math.ceil(widest) + 2 * root.side + root.step + PrismTheme.dp(34)))
    }
    function visit(page: string): void {
        root.peeking = false
        PrismState.go(page)
    }
    readonly property real thinWidth: PrismTheme.dp(64)
    onCompactChanged: if (!root.compact) root.peeking = false
    function peekAt(caption: string): void {
        root.peeking = true
        if (caption.length === 0) return
        PrismState.fold(caption, true)
        // The narrow rail and the open map scroll independently. Bring the requested chapter into view.
        const chapter = chapters.itemAt(chapters.model.indexOf(caption))
        if (chapter) {
            revealLater.stop()
            slide.stop()
            flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, chapter.y - PrismTheme.dp(12)))
        }
    }
    // Where something differs from iNiR's: every page holding a change, and under the open page each group holding one.
    // Read from PrismModel.changes, which settles once a burst of writes ends; a row this machine hides is no place to go.
    readonly property var changedAt: {
        const out = ({})
        for (const row of PrismModel.changes) {
            out[row.page] = true
            out[row.page + "|" + row.section] = true
        }
        return out
    }
    // A chapter stands open when the person opened it, or while it holds the page on screen and they have not shut it.
    function chapterOpen(caption: string, here: bool): bool {
        const said = PrismState.unfolded[caption]
        return said === undefined ? PrismState.everyPage || here : said === true
    }
    // The open page's place in the map (its `line` is what the list scrolls to).
    property var opened: null
    function reveal(item: Item, below: real): void {
        if (!item || !root.full) return
        const top = item.mapToItem(flick.contentItem, 0, 0).y
        const end = top + item.height + below
        const room = flick.height - PrismTheme.dp(28)
        let to = flick.contentY
        if (top < flick.contentY + PrismTheme.dp(12)) to = top - PrismTheme.dp(12)
        else if (end > flick.contentY + room) to = Math.min(top - PrismTheme.dp(12), end - room)
        to = Math.max(0, Math.min(flick.contentHeight - flick.height, to))
        if (Math.abs(to - flick.contentY) < 1) return
        slide.to = to
        slide.restart()
    }
    NumberAnimation { id: slide; target: flick; property: "contentY"; duration: PrismTheme.ms(300); easing.type: Easing.OutCubic }
    Timer {
        id: revealLater
        interval: PrismTheme.ms(260)
        // The page and as much of its outline as fits in most of the list (Island's sixteen parts opened under the
        // fold, out of sight): the outline is how a long page is found.
        onTriggered: root.reveal(root.opened?.line ?? null, root.subsections.length > 1
            ? Math.min(root.subsections.length * PrismTheme.dp(25) + PrismTheme.dp(8), flick.height * 0.6) : 0)
    }
    Connections {
        target: PrismState
        function onPageChanged() {
            root.peeking = false
            // A page opened from elsewhere opens its chapter, even one shut by hand.
            PrismState.unshut(String(PrismModel.page(PrismState.page)?.group ?? ""))
            // Home has no line in the list: the list goes back to its top.
            if (PrismState.page !== "general") return
            root.opened = null
            slide.to = 0
            slide.restart()
        }
    }
    readonly property real side: PrismTheme.dp(12)
    // Where a chapter's name and a page's mark start: the chapter's mark stands left of it, its pages' marks under it.
    readonly property real step: PrismTheme.dp(39)

    // Opened over the page from the narrow column: a sheet of its own, so the page does not read through it.
    Rectangle {
        anchors.fill: parent
        visible: root.compact && root.peeking
        color: PrismTheme.canvas
        topLeftRadius: root.corner
        bottomLeftRadius: root.corner
        Rectangle {
            anchors.right: parent.right
            width: 1
            height: parent.height
            color: PrismTheme.line
        }
    }

    Item {
        id: wholeMap
        anchors.fill: parent
        opacity: root.full ? 1 : 0
        visible: opacity > 0
        enabled: root.full
        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }

    // The search and the person stay put; only the map scrolls under them.
    Column {
        id: head
        z: 1
        x: root.side
        width: root.width - 2 * root.side
        spacing: 0
        Item { width: 1; height: PrismTheme.dp(18) }
        PrismField {
            id: searchField
            width: head.width
            height: PrismTheme.dp(36)
            glyph: "search"
            searchMode: true
            placeholder: Translation.tr("Search settings")
            text: PrismState.query
            onEdited: text => PrismState.query = text
            onCommitted: text => PrismState.query = text
            onEntered: text => { PrismState.query = text; root.searchEntered() }
            // The search's index is made as the field takes focus, so the first key finds it ready.
            Connections {
                target: searchField.input
                function onActiveFocusChanged() { if (searchField.input.activeFocus) PrismModel.searchIndex() }
            }
            // A search ended from elsewhere (a page picked, an answer opened) empties the field though it holds the focus.
            Connections {
                target: PrismState
                function onQueryChanged() { if (searchField.input.text !== PrismState.query) searchField.input.text = PrismState.query }
            }
        }
        Item { width: 1; height: PrismTheme.dp(10) }
        // Home is the person's: their picture and name open it. Its picture stands where the chapters' marks stand, its
        // name where their names start, so Home reads as the first line of the map, not a card over it. The picture is
        // its own light: open, Home wears the wash and its name the voice, with no bar over the face.
        Item {
            id: you
            readonly property bool current: !PrismState.searching && PrismState.page === "general"
            width: head.width
            height: PrismTheme.dp(44)
            PrismFade {
                anchors.fill: parent
                tone: youArea.pressed ? PrismTheme.fillPress : you.current ? PrismTheme.washNear(PrismTheme.navHue)
                    : youArea.containsMouse ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                border.width: youArea.activeFocus ? 1 : 0
                border.color: PrismTheme.navVoice
            }
            PrismAvatar {
                id: face
                x: PrismTheme.dp(5)
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: PrismTheme.dp(28)
            }
            Column {
                x: root.step
                width: parent.width - x - PrismTheme.dp(8)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                PrismText {
                    width: parent.width
                    text: face.name.length > 0 ? face.name : Translation.tr("Home")
                    color: you.current ? PrismTheme.navVoice : PrismTheme.ink
                    font.pixelSize: PrismTheme.row
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                PrismText {
                    width: parent.width
                    visible: face.name.length > 0
                    text: Translation.tr("Home")
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                }
            }
            MouseArea {
                id: youArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.PageTab
                Accessible.name: Translation.tr("Home")
                Accessible.selected: you.current
                Accessible.onPressAction: root.visit("general")
                activeFocusOnTab: true
                Keys.onReturnPressed: root.visit("general")
                Keys.onSpacePressed: root.visit("general")
                onClicked: root.visit("general")
            }
        }
        Item { width: 1; height: PrismTheme.dp(4) }
    }

    Flickable {
        id: flick
        // On a whole pixel: over glass the list is drawn through a layer, and a layer at a half pixel blurs its text.
        y: Math.ceil(head.height)
        height: parent.height - y
        width: parent.width
        contentHeight: column.implicitHeight + PrismTheme.dp(28)
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        // Over glass the rows fade out through a mask: a band of the fill would stand darker than the glass.
        layer.enabled: listEdge.active
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: listEdge.mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        Column {
            id: column
            x: root.side
            width: root.width - 2 * root.side
            spacing: 0

            // Pinned rows are the person's own chapter, under Home: what they come back to stands first.
            Column {
                id: pinned
                width: column.width
                readonly property var rows: PrismModel.pinnedRows()
                visible: pinned.rows.length > 0
                Item {
                    width: pinned.width
                    height: PrismTheme.dp(30)
                    PrismGlyph {
                        x: PrismTheme.dp(9)
                        width: PrismTheme.dp(20)
                        horizontalAlignment: Text.AlignHCenter
                        anchors.verticalCenter: parent.verticalCenter
                        text: "keep"
                        iconSize: PrismTheme.dp(17)
                        color: PrismTheme.ink2
                    }
                    PrismText {
                        x: root.step
                        anchors.verticalCenter: parent.verticalCenter
                        text: Translation.tr("Pinned")
                        color: PrismTheme.ink
                        font.pixelSize: PrismTheme.row
                        font.weight: Font.DemiBold
                    }
                }
                Repeater {
                    model: ScriptModel { objectProp: "key"; values: pinned.rows }
                    delegate: PrismNavItem {
                        id: pinLine
                        required property var modelData
                        width: pinned.width
                        inset: root.step
                        glyph: modelData.glyph
                        tone: PrismModel.hueOf(String(modelData.page ?? ""))
                        text: Translation.tr(modelData.label)
                        trailing: "close"
                        onFocused: { revealLater.stop(); root.reveal(pinLine, 0) }
                        onClicked: { root.peeking = false; root.reach(modelData) }
                        onTrailingClicked: PrismModel.togglePin(modelData)
                    }
                }
                Item { width: 1; height: PrismTheme.dp(6) }
            }

            // The map's own line: what it is, and one press to open every chapter or fold them back.
            Item {
                width: column.width
                height: PrismTheme.dp(30)
                PrismText {
                    x: PrismTheme.dp(9)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr("Sections")
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.DemiBold
                }
                Item {
                    id: everyToggle
                    objectName: "everyPage"
                    readonly property string said: PrismState.everyPage ? Translation.tr("Fold to sections") : Translation.tr("Show every page")
                    anchors.right: parent.right
                    width: PrismTheme.dp(30)
                    height: parent.height
                    PrismFade {
                        anchors.centerIn: parent
                        width: PrismTheme.dp(26)
                        height: width
                        radius: width / 2
                        far: 1
                        tone: everyArea.pressed ? PrismTheme.fillPress : everyArea.containsMouse ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                        border.width: everyArea.activeFocus ? 1 : 0
                        border.color: PrismTheme.navVoice
                    }
                    PrismGlyph {
                        anchors.centerIn: parent
                        text: PrismState.everyPage ? "unfold_less" : "unfold_more"
                        iconSize: PrismTheme.dp(17)
                        color: everyArea.containsMouse || everyArea.activeFocus ? PrismTheme.ink : PrismTheme.ink2
                    }
                    MouseArea {
                        id: everyArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.Button
                        Accessible.name: everyToggle.said
                        Accessible.onPressAction: everyArea.flip()
                        activeFocusOnTab: true
                        Keys.onReturnPressed: everyArea.flip()
                        Keys.onSpacePressed: everyArea.flip()
                        onClicked: everyArea.flip()
                        // Either way the chapters start again from the rule: what was opened or shut by hand is let go.
                        function flip(): void {
                            PrismState.unfolded = ({})
                            PrismState.everyPage = !PrismState.everyPage
                        }
                    }
                    StyledToolTip {
                        text: everyToggle.said
                        position: "right"
                        extraVisibleCondition: everyArea.containsMouse
                    }
                }
            }

            Repeater {
                id: chapters
                // Home has its own place above; every other chapter with its pages.
                model: PrismModel.groups.filter(group => group.length > 0)
                delegate: Column {
                    id: group
                    required property string modelData
                    required property int index
                    readonly property var pages: PrismModel.inGroup(group.modelData)
                    readonly property string chapter: String(group.pages[0]?.chapter ?? "")
                    readonly property color tone: PrismModel.chapterTone(group.chapter)
                    readonly property color voice: PrismTheme.inkOf(group.tone)
                    readonly property bool here: !PrismState.searching && group.pages.some(page => page.pageId === PrismState.page)
                    // A chapter that is one page of its own name (Community Hub) is that page's line, nothing to open.
                    readonly property bool leaf: group.pages.length === 1 && group.pages[0].name === group.modelData
                    readonly property bool open: !group.leaf && root.chapterOpen(group.modelData, group.here)
                    readonly property bool changed: group.pages.some(page => root.changedAt[page.pageId] === true)
                    function flip(): void { PrismState.fold(group.modelData, !group.open) }
                    width: column.width
                    visible: group.pages.length > 0

                    // Chapters part by a fading line, from under their names: one list, never boxes.
                    Item {
                        visible: group.index > 0
                        width: group.width
                        height: PrismTheme.dp(9)
                        IrisHairline {
                            x: root.step
                            y: PrismTheme.dp(4)
                            width: parent.width - x
                        }
                    }

                    PrismNavItem {
                        id: leafLine
                        visible: group.leaf
                        width: group.width
                        glyph: group.pages[0]?.glyph ?? "circle"
                        tone: group.tone
                        text: Translation.tr(group.modelData)
                        current: group.here
                        changed: group.changed
                        onCurrentChanged: if (leafLine.current) { root.opened = leafPlace; revealLater.restart() }
                        onFocused: { revealLater.stop(); root.reveal(leafLine, 0) }
                        onClicked: root.visit(String(group.pages[0]?.pageId ?? ""))
                        QtObject { id: leafPlace; readonly property Item line: leafLine }
                    }

                    // The chapter's own line: its mark, its name, and while it is folded what it holds, so the map is
                    // read without opening it. The chapter you are in wears its tone.
                    Item {
                        id: chapterLine
                        visible: !group.leaf
                        readonly property bool engaged: chapterArea.containsMouse || chapterArea.activeFocus
                        // Folded over the page you are on, the chapter's line is the place you are.
                        readonly property bool holds: group.here && !group.open
                        width: group.width
                        height: group.open ? PrismTheme.dp(34) : PrismTheme.dp(34) + summary.height
                        Behavior on height {
                            enabled: PrismTheme.motion
                            NumberAnimation { duration: PrismTheme.ms(200); easing.type: Easing.OutCubic }
                        }
                        PrismFade {
                            anchors.fill: parent
                            tone: chapterArea.pressed ? PrismTheme.fillPress : chapterLine.holds ? PrismTheme.washNear(group.tone)
                                : chapterLine.engaged ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                            border.width: chapterArea.activeFocus ? 1 : 0
                            border.color: group.voice
                        }
                        PrismLitEdge {
                            height: parent.height
                            tone: group.voice
                            shown: chapterLine.holds
                        }
                        PrismGlyph {
                            id: chapterMark
                            x: PrismTheme.dp(9)
                            y: PrismTheme.dp(17) - height / 2
                            width: PrismTheme.dp(20)
                            horizontalAlignment: Text.AlignHCenter
                            text: PrismModel.chapterGlyph(group.chapter)
                            iconSize: PrismTheme.dp(18)
                            filled: group.here
                            color: group.here ? group.voice : chapterLine.engaged ? PrismTheme.ink : PrismTheme.ink2
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                        }
                        PrismText {
                            id: chapterName
                            x: root.step
                            y: PrismTheme.dp(17) - height / 2
                            // The fold's arrow shows where it is pointed or open; at rest a changed dot takes its place, in
                            // the pages' dot column, and the name keeps the room.
                            width: parent.width - x - PrismTheme.dp(chapterLine.engaged || group.open ? 32 : group.changed ? 24 : 8)
                            text: Translation.tr(group.modelData)
                            color: group.here ? group.voice : PrismTheme.ink
                            font.pixelSize: PrismTheme.row
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                        }
                        // Folded: its pages by name, the one you are on first among them in the chapter's voice.
                        PrismText {
                            id: summary
                            x: root.step
                            y: chapterName.y + chapterName.height
                            width: parent.width - x - PrismTheme.dp(12)
                            // One line's height, set from the type: a height read from the text itself loops with its elide.
                            height: group.open ? 0 : Math.ceil(PrismTheme.small * 1.4) + PrismTheme.dp(6)
                            verticalAlignment: Text.AlignTop
                            opacity: group.open ? 0 : 1
                            Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                            textFormat: Text.PlainText
                            text: {
                                const font = captions.font
                                const on = page => group.here && page.pageId === PrismState.page
                                const names = group.pages.filter(on).concat(group.pages.filter(page => !on(page)))
                                    .map(page => Translation.tr(page.name))
                                // End at a page boundary. A single very long name can still elide.
                                for (let n = names.length; n > 1; --n) {
                                    const line = names.slice(0, n).join(" · ")
                                    if (captions.advanceWidth(line) <= summary.width - 2) return line
                                }
                                return names[0] ?? ""
                            }
                            color: chapterLine.holds ? group.voice : PrismTheme.ink2
                            font.pixelSize: PrismTheme.small
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.rightMargin: PrismTheme.dp(12)
                            y: PrismTheme.dp(17) - height / 2
                            width: PrismTheme.dp(5)
                            height: width
                            radius: width / 2
                            visible: group.changed && !group.open && !chapterLine.engaged
                            color: chapterLine.holds ? PrismTheme.ink : PrismTheme.ink2
                        }
                        PrismGlyph {
                            id: fold
                            anchors.right: parent.right
                            anchors.rightMargin: PrismTheme.dp(8)
                            y: PrismTheme.dp(17) - height / 2
                            text: "keyboard_arrow_down"
                            iconSize: PrismTheme.dp(18)
                            rotation: group.open ? 180 : 0
                            Behavior on rotation {
                                enabled: PrismTheme.motion
                                NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic }
                            }
                            color: chapterLine.engaged ? PrismTheme.ink : PrismTheme.ink2
                            opacity: chapterLine.engaged || group.open ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                        }
                        MouseArea {
                            id: chapterArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            Accessible.role: Accessible.Button
                            Accessible.name: Translation.tr(group.modelData)
                            Accessible.description: group.open ? Translation.tr("Open") : Translation.tr("Folded")
                            Accessible.onPressAction: group.flip()
                            activeFocusOnTab: true
                            onActiveFocusChanged: if (activeFocus) { revealLater.stop(); root.reveal(chapterLine, 0) }
                            Keys.onReturnPressed: group.flip()
                            Keys.onSpacePressed: group.flip()
                            Keys.onRightPressed: if (!group.open) group.flip()
                            Keys.onLeftPressed: if (group.open) group.flip()
                            onClicked: group.flip()
                        }
                    }

                    // The chapter's pages, under a thread in its tone that runs down from its mark.
                    Item {
                        id: body
                        visible: !group.leaf && body.height > 0
                        width: group.width
                        height: group.open ? pageList.implicitHeight : 0
                        clip: true
                        Behavior on height {
                            enabled: PrismTheme.motion
                            NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic }
                        }
                        Rectangle {
                            x: PrismTheme.dp(19)
                            width: 1
                            height: Math.max(0, pageList.implicitHeight - PrismTheme.dp(18))
                            color: PrismTheme.thread(group.tone)
                            opacity: group.here ? 1 : 0.6
                        }
                        Column {
                            id: pageList
                            width: body.width
                            bottomPadding: PrismTheme.dp(4)
                            Repeater {
                                model: group.leaf ? [] : group.pages
                                delegate: Column {
                                    id: place
                                    required property var modelData
                                    readonly property bool current: !PrismState.searching && PrismState.page === place.modelData.pageId
                                    onCurrentChanged: if (place.current) { root.opened = place; revealLater.restart() }
                                    Component.onCompleted: if (place.current) { root.opened = place; revealLater.restart() }
                                    width: pageList.width
                                    readonly property Item line: navLine
                                    PrismNavItem {
                                        id: navLine
                                        width: place.width
                                        inset: root.step
                                        glyph: place.modelData.glyph
                                        tone: group.tone
                                        text: Translation.tr(place.modelData.name)
                                        current: place.current
                                        changed: root.changedAt[place.modelData.pageId] === true
                                        off: PrismModel.isOff(place.modelData.pageId)
                                        onFocused: { revealLater.stop(); root.reveal(navLine, 0) }
                                        onClicked: root.visit(place.modelData.pageId)
                                    }
                                    // The open page's outline: its groups, the ones on screen marked.
                                    Item {
                                        id: parts
                                        readonly property bool open: place.current && group.open && root.subsections.length > 1
                                        readonly property real at: root.step + PrismTheme.dp(10)
                                        width: place.width
                                        height: parts.open ? partList.implicitHeight : 0
                                        clip: true
                                        Behavior on height { NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic } }
                                        Rectangle {
                                            x: parts.at
                                            y: PrismTheme.dp(4)
                                            width: 1
                                            height: Math.max(0, partList.implicitHeight - PrismTheme.dp(12))
                                            color: PrismTheme.thread(group.tone)
                                        }
                                        Column {
                                            id: partList
                                            width: parts.width
                                            topPadding: PrismTheme.dp(2)
                                            bottomPadding: PrismTheme.dp(6)
                                            Repeater {
                                                model: parts.open ? root.subsections : []
                                                delegate: Item {
                                                    id: part
                                                    required property string modelData
                                                    readonly property bool here: root.reading.includes(part.modelData)
                                                    readonly property bool changed: root.changedAt[PrismState.page + "|" + part.modelData] === true
                                                    width: partList.width
                                                    // The page's outline reads as a quieter step under its page: a tighter row than a page's own.
                                                    height: Math.max(PrismTheme.dp(25), partName.implicitHeight + PrismTheme.dp(8))
                                                    PrismFade {
                                                        x: parts.at + PrismTheme.dp(13)
                                                        width: parent.width - x
                                                        height: parent.height
                                                        radius: PrismTheme.dp(8)
                                                        tone: partArea.pressed ? PrismTheme.fillPress : partArea.containsMouse ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                                                        border.width: partArea.activeFocus ? 1 : 0
                                                        border.color: PrismTheme.navVoice
                                                    }
                                                    Rectangle {
                                                        x: parts.at - PrismTheme.dp(1)
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        width: PrismTheme.dp(3)
                                                        height: PrismTheme.dp(14)
                                                        radius: width / 2
                                                        color: group.voice
                                                        opacity: part.here ? 1 : 0
                                                        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                                                    }
                                                    PrismText {
                                                        id: partName
                                                        x: parts.at + PrismTheme.dp(22)
                                                        width: parent.width - x - (part.changed ? PrismTheme.dp(24) : PrismTheme.dp(8))
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: Translation.tr(part.modelData)
                                                        color: part.here ? group.voice : partArea.containsMouse || partArea.activeFocus ? PrismTheme.ink : PrismTheme.ink2
                                                        font.pixelSize: PrismTheme.body
                                                        font.weight: part.here ? Font.DemiBold : Font.Normal
                                                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                                                        wrapMode: Text.WordWrap
                                                        maximumLineCount: 2
                                                        elide: Text.ElideRight
                                                    }
                                                    Rectangle {
                                                        anchors.right: parent.right
                                                        anchors.rightMargin: PrismTheme.dp(12)
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        width: PrismTheme.dp(5)
                                                        height: width
                                                        radius: width / 2
                                                        visible: part.changed
                                                        color: part.here || partArea.containsMouse ? PrismTheme.ink : PrismTheme.ink2
                                                    }
                                                    MouseArea {
                                                        id: partArea
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        Accessible.role: Accessible.Link
                                                        function visit(): void { root.peeking = false; root.pickGroup(part.modelData) }
                                                        Accessible.name: Translation.tr(part.modelData)
                                                        Accessible.onPressAction: partArea.visit()
                                                        activeFocusOnTab: activeFocus || parts.open
                                                        onActiveFocusChanged: if (activeFocus) { revealLater.stop(); root.reveal(part, 0) }
                                                        Keys.onReturnPressed: partArea.visit()
                                                        Keys.onSpacePressed: partArea.visit()
                                                        onClicked: partArea.visit()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // What the dots say, once, where the map ends.
            PrismText {
                visible: Object.keys(root.changedAt).length > 0
                width: column.width
                topPadding: PrismTheme.dp(18)
                leftPadding: PrismTheme.dp(9)
                rightPadding: PrismTheme.dp(10)
                text: "•  " + Translation.tr("Changed from Shima's defaults")
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.small
                wrapMode: Text.WordWrap
            }
        }
    }

    // The list fades where it meets the column's ends: into the fill over a solid body, through the mask over glass.
    IrisScrollEdge {
        id: listEdge
        flick: flick
        anchors.fill: flick
        blurs: false
        // A Rectangle clamps each corner to half its height.
        reach: Math.max(PrismTheme.dp(24), 2 * root.corner)
        headReach: PrismTheme.dp(24)
        veil: PrismTheme.glass && !root.peeking ? "transparent" : PrismTheme.canvas
        bottomLeftRadius: root.corner
    }
    }

    // The narrow column: the search, Home and a mark per chapter, each named on hover. A mark opens the map on its chapter.
    Item {
        id: thin
        width: root.thinWidth
        height: parent.height
        opacity: root.full ? 0 : 1
        visible: opacity > 0
        enabled: !root.full
        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }

        component ThinMark: Item {
            id: mark
            property string glyph: "circle"
            property string name: ""
            property color tone: PrismTheme.accent
            readonly property color voice: PrismTheme.inkOf(mark.tone)
            property bool here: false
            property bool changed: false
            signal pressed()
            objectName: "mark " + mark.name
            width: thin.width
            height: PrismTheme.dp(42)
            PrismFade {
                x: PrismTheme.dp(8)
                width: parent.width - 2 * x
                height: parent.height
                tone: markArea.pressed ? PrismTheme.fillPress : mark.here ? PrismTheme.washNear(mark.tone)
                    : markArea.containsMouse ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                border.width: markArea.activeFocus ? 1 : 0
                border.color: mark.voice
            }
            PrismLitEdge {
                x: PrismTheme.dp(5)
                height: parent.height
                tone: mark.voice
                shown: mark.here
            }
            PrismGlyph {
                anchors.centerIn: parent
                text: mark.glyph
                iconSize: PrismTheme.dp(20)
                filled: mark.here
                color: mark.here ? mark.voice : markArea.containsMouse || markArea.activeFocus ? PrismTheme.ink : PrismTheme.ink2
            }
            Rectangle {
                x: parent.width / 2 + PrismTheme.dp(9)
                y: PrismTheme.dp(9)
                width: PrismTheme.dp(5)
                height: width
                radius: width / 2
                visible: mark.changed
                color: PrismTheme.ink2
            }
            MouseArea {
                id: markArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: mark.name
                Accessible.onPressAction: mark.pressed()
                activeFocusOnTab: true
                Keys.onReturnPressed: mark.pressed()
                Keys.onSpacePressed: mark.pressed()
                onClicked: mark.pressed()
            }
            StyledToolTip {
                text: mark.name
                position: "right"
                extraVisibleCondition: markArea.containsMouse
            }
        }

        Column {
            id: thinHead
            width: thin.width
            Item { width: 1; height: PrismTheme.dp(16) }
            ThinMark {
                glyph: "search"
                name: Translation.tr("Search settings")
                onPressed: { root.peekAt(""); Qt.callLater(() => searchField.input.forceActiveFocus()) }
            }
            Item {
                width: thin.width
                height: PrismTheme.dp(46)
                PrismFade {
                    anchors.centerIn: parent
                    width: PrismTheme.dp(40)
                    height: width
                    radius: width / 2
                    far: 1
                    tone: you.current ? PrismTheme.washNear(PrismTheme.navHue) : thinYou.containsMouse ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                    border.width: thinYou.activeFocus ? 1 : 0
                    border.color: PrismTheme.navVoice
                }
                PrismAvatar {
                    anchors.centerIn: parent
                    implicitWidth: PrismTheme.dp(30)
                }
                MouseArea {
                    id: thinYou
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.PageTab
                    Accessible.name: Translation.tr("Home")
                    activeFocusOnTab: true
                    Keys.onReturnPressed: root.visit("general")
                    Keys.onSpacePressed: root.visit("general")
                    onClicked: root.visit("general")
                }
                StyledToolTip {
                    text: Translation.tr("Home")
                    position: "right"
                    extraVisibleCondition: thinYou.containsMouse
                }
            }
            Item {
                width: thin.width
                height: PrismTheme.dp(9)
                IrisHairline {
                    x: PrismTheme.dp(14)
                    y: PrismTheme.dp(4)
                    width: parent.width - 2 * x
                }
            }
        }
        Flickable {
            id: thinFlick
            y: thinHead.height
            width: thin.width
            height: parent.height - y
            contentHeight: thinList.implicitHeight + PrismTheme.dp(16)
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            Column {
                id: thinList
                width: thin.width
                spacing: PrismTheme.dp(2)
                Repeater {
                    model: PrismModel.groups.filter(group => group.length > 0)
                    delegate: ThinMark {
                        id: thinGroup
                        required property string modelData
                        readonly property var pages: PrismModel.inGroup(thinGroup.modelData)
                        readonly property bool leaf: thinGroup.pages.length === 1 && thinGroup.pages[0].name === thinGroup.modelData
                        visible: thinGroup.pages.length > 0
                        glyph: thinGroup.leaf ? String(thinGroup.pages[0]?.glyph ?? "circle") : PrismModel.chapterGlyph(String(thinGroup.pages[0]?.chapter ?? ""))
                        name: Translation.tr(thinGroup.modelData)
                        tone: PrismModel.chapterTone(String(thinGroup.pages[0]?.chapter ?? ""))
                        here: !PrismState.searching && thinGroup.pages.some(page => page.pageId === PrismState.page)
                        changed: thinGroup.pages.some(page => root.changedAt[page.pageId] === true)
                        onPressed: thinGroup.leaf ? PrismState.go(String(thinGroup.pages[0].pageId)) : root.peekAt(thinGroup.modelData)
                    }
                }
            }
        }
        IrisScrollEdge {
            flick: thinFlick
            anchors.fill: thinFlick
            blurs: false
            reach: Math.max(PrismTheme.dp(20), 2 * root.corner)
            headReach: PrismTheme.dp(20)
            bottomLeftRadius: root.corner
            veil: PrismTheme.glass ? "transparent" : PrismTheme.canvas
        }
    }
}
