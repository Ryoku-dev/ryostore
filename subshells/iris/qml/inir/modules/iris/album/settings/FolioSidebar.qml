import QtQuick
import QtQuick.Effects
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// The sidebar is the whole map, words on the page itself: Home, what the person pinned, and the sections in families with
// air between them. A thin rail runs down beside them and its heavy part glides to the open one, as Edit Mode's tools
// do on theirs. A section's pages stand under its name on the page.
Item {
    id: root
    // A pinned row opens its page with the row lit.
    signal reach(var row)
    // Enter in the search: the page takes its first hit.
    signal searchEntered()
    property alias search: searchField
    // The body's corner radius: the list's fade meets the body's lower left corner.
    property real corner: 0
    // Narrow room: the sidebar stands as a column of covers, and the search opens the whole list over the page until a
    // page is chosen.
    property bool compact: false
    property bool peeking: false
    readonly property bool full: !root.compact || root.peeking
    FontMetrics { id: titles; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.head; font.weight: Font.DemiBold }
    // Longer translations can borrow a little of the page.
    readonly property real fullWidth: {
        const font = titles.font
        const widest = Math.max(0, ...PrismModel.groups.map(name => titles.advanceWidth(Translation.tr(name))))
        return Math.min(PrismTheme.dp(290), Math.max(PrismTheme.dp(228), Math.ceil(widest) + root.side + PrismTheme.dp(40)))
    }
    function visit(page: string): void {
        root.peeking = false
        PrismState.go(page)
    }
    readonly property real thinWidth: PrismTheme.dp(64)
    onCompactChanged: if (!root.compact) root.peeking = false
    // The open page's line, which the list scrolls to.
    property Item opened: null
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
        onTriggered: root.reveal(root.opened, 0)
    }
    Connections {
        target: PrismState
        function onPageChanged() {
            root.peeking = false
            // Home has no line in the list: the list goes back to its top.
            if (PrismState.page !== "general") return
            root.opened = null
            slide.to = 0
            slide.restart()
        }
    }
    // The plate stands off the panel's edges, and its round follows the panel's.
    readonly property real inset: PrismTheme.dp(8)
    readonly property real plateRadius: Math.max(PrismTheme.dp(18), root.corner - root.inset)
    readonly property real side: PrismTheme.dp(26)
    // Sections that belong together stand together, in whatever order the person keeps them.
    function familyOf(chapter: string): int {
        return ({ look: 0, islandDock: 0, desk: 0, tools: 1, media: 1, notifications: 1, devices: 2, lockLogin: 2, compositor: 2, hub: 3, foot: 3 })[chapter] ?? 3
    }
    // Opened over the page from the narrow column: a sheet of its own, so the page does not read through it.
    Rectangle {
        x: root.inset
        y: root.inset
        width: parent.width - root.inset
        height: parent.height - 2 * root.inset
        visible: root.compact && root.peeking
        radius: root.plateRadius
        color: PrismTheme.card
        border.width: 1
        border.color: PrismTheme.line
    }

    Item {
        id: wholeMap
        anchors.fill: parent
        opacity: root.full ? 1 : 0
        visible: opacity > 0
        enabled: root.full
        Behavior on opacity { enabled: root.compact; NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }

    // The search and the person stay put; only the map scrolls under them.
    Column {
        id: head
        z: 1
        x: root.side
        width: root.width - root.side - PrismTheme.dp(8)
        spacing: 0
        Item { width: 1; height: root.side }
        PrismField {
            id: searchField
            width: head.width
            height: PrismTheme.dp(36)
            glyph: "search"
            bare: true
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
        Item { width: 1; height: PrismTheme.dp(14) }
    }

    Flickable {
        id: flick
        // On a whole pixel: over glass the list is drawn through a layer, and a layer at a half pixel blurs its text.
        y: Math.ceil(head.height)
        height: parent.height - y - root.inset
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

        Rectangle {
            id: rail
            x: root.side
            width: 1
            height: column.implicitHeight
            color: IrisTone.line
            readonly property Item at: homeLine.current ? homeLine : root.opened
            readonly property real place: rail.at ? (rail.at === homeLine ? homeLine.y : rail.at.y + rail.at.topPadding) + PrismTheme.dp(7) : 0
            Rectangle {
                x: -1
                y: rail.place
                width: 3
                height: PrismTheme.dp(20)
                radius: 1.5
                color: PrismTheme.ink
                opacity: rail.at && !PrismState.searching ? 1 : 0
                Behavior on y { NumberAnimation { duration: PrismTheme.ms(320); easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
            }
        }
        Column {
            id: column
            x: root.side
            width: root.width - root.side - PrismTheme.dp(8)
            spacing: PrismTheme.dp(2)

            FolioNavItem {
                id: homeLine
                width: column.width
                text: Translation.tr("Home")
                current: !PrismState.searching && PrismState.page === "general"
                onFocused: { revealLater.stop(); root.reveal(homeLine, 0) }
                onClicked: root.visit("general")
            }
            // Pinned rows are the person's own section, under Home: what they come back to stands first.
            Column {
                id: pinned
                width: column.width
                readonly property var rows: PrismModel.pinnedRows()
                visible: pinned.rows.length > 0
                topPadding: PrismTheme.dp(10)
                bottomPadding: PrismTheme.dp(10)
                PrismText {
                    x: PrismTheme.dp(16)
                    height: PrismTheme.dp(28)
                    text: Translation.tr("Pinned")
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.DemiBold
                }
                Repeater {
                    model: ScriptModel { objectProp: "key"; values: pinned.rows }
                    delegate: FolioNavItem {
                        id: pinLine
                        required property var modelData
                        width: pinned.width
                        text: Translation.tr(modelData.label)
                        trailing: "close"
                        onFocused: { revealLater.stop(); root.reveal(pinLine, 0) }
                        onClicked: { root.peeking = false; root.reach(modelData) }
                        onTrailingClicked: PrismModel.togglePin(modelData)
                    }
                }
            }

            Repeater {
                id: sections
                // Home has its own place above.
                readonly property var ids: PrismModel.navOrder.filter(id => PrismModel.frontOf(id).length > 0)
                model: sections.ids
                delegate: Column {
                    id: family
                    required property string modelData
                    required property int index
                    readonly property var pages: PrismModel.chapterPages(family.modelData)
                    readonly property bool current: !PrismState.searching && family.pages.some(page => page.pageId === PrismState.page)
                    width: column.width
                    topPadding: family.index > 0 && root.familyOf(family.modelData) !== root.familyOf(sections.ids[family.index - 1]) ? PrismTheme.dp(14) : 0
                    onCurrentChanged: if (family.current) { root.opened = family; revealLater.restart() }
                    FolioNavItem {
                        id: line
                        width: column.width
                        text: Translation.tr(PrismModel.captionOf(PrismModel.chapterById(family.modelData)))
                        current: family.current
                        off: family.pages.length === 1 && PrismModel.isOff(String(family.pages[0]?.pageId ?? ""))
                        onFocused: { revealLater.stop(); root.reveal(line, 0) }
                        onClicked: root.visit(PrismModel.frontOf(family.modelData))
                    }
                }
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
        veil: PrismTheme.glass && !root.peeking ? "transparent" : root.peeking ? PrismTheme.card : PrismTheme.canvas
        bottomLeftRadius: root.plateRadius
        bottomRightRadius: root.plateRadius
    }
    }

    // The narrow column: the search, Home and a cover per section, each named on hover.
    Item {
        id: thin
        x: Math.round(root.inset / 2)
        width: root.thinWidth
        height: parent.height
        opacity: root.full ? 0 : 1
        visible: opacity > 0
        enabled: !root.full
        Behavior on opacity { enabled: root.compact; NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }

        component ThinMark: Item {
            id: mark
            property string glyph: ""
            property string cover: ""
            property string name: ""
            property bool here: false
            signal pressed()
            objectName: "mark " + mark.name
            width: thin.width
            height: PrismTheme.dp(42)
            Rectangle {
                visible: mark.here
                y: Math.round((parent.height - height) / 2)
                width: 3
                height: PrismTheme.dp(20)
                radius: 1.5
                color: PrismTheme.ink
            }
            Rectangle {
                visible: markArea.activeFocus
                x: PrismTheme.dp(10)
                width: parent.width - 2 * x
                height: parent.height
                radius: IrisStyle.radiusChip
                color: "transparent"
                border.width: PrismTheme.dp(2)
                border.color: PrismTheme.ink
            }
            Loader {
                anchors.centerIn: parent
                active: mark.cover.length > 0
                width: PrismTheme.dp(26)
                height: width
                sourceComponent: FolioMark { chapter: mark.cover; current: mark.here || markArea.containsMouse }
            }
            PrismGlyph {
                visible: mark.cover.length === 0
                anchors.centerIn: parent
                text: mark.glyph
                iconSize: PrismTheme.dp(20)
                filled: mark.here
                color: markArea.containsMouse ? PrismTheme.ink : PrismTheme.ink2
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
            Item { width: 1; height: root.side }
            ThinMark {
                glyph: "search"
                name: Translation.tr("Search settings")
                onPressed: { root.peeking = true; Qt.callLater(() => searchField.input.forceActiveFocus()) }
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
                    tone: PrismState.page === "general" || thinYou.containsMouse ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
                    border.width: thinYou.activeFocus ? 1 : 0
                    border.color: PrismTheme.ink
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
            Item { width: 1; height: PrismTheme.dp(6) }
        }
        Flickable {
            id: thinFlick
            y: thinHead.height
            width: thin.width
            height: parent.height - y - root.inset
            contentHeight: thinList.implicitHeight + PrismTheme.dp(16)
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            Column {
                id: thinList
                width: thin.width
                spacing: PrismTheme.dp(2)
                Repeater {
                    model: PrismModel.navOrder.filter(id => PrismModel.frontOf(id).length > 0)
                    delegate: ThinMark {
                        id: thinLine
                        required property string modelData
                        cover: thinLine.modelData
                        name: Translation.tr(PrismModel.captionOf(PrismModel.chapterById(thinLine.modelData)))
                        here: !PrismState.searching && PrismModel.chapterPages(thinLine.modelData).some(page => page.pageId === PrismState.page)
                        onPressed: PrismState.go(PrismModel.frontOf(thinLine.modelData))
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
