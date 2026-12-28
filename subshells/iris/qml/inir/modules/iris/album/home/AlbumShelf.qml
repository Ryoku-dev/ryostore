pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// A shelf of Home: its name, and what is on it running from edge to edge of the screen. Cards or rows, it is walked,
// paged and arranged the same way.
FocusScope {
    id: root

    property string kind: ""
    property var shelf: null
    property real edge: 64
    property bool arranging: false
    property bool shown: true
    property bool first: false
    property bool last: false
    // Its cards exist; until then it only holds its place.
    property bool built: true
    signal moved(int step)
    signal toggled()
    // Out of its top or its foot by the arrows; `x` is where on the screen the hand was.
    signal stepped(int way, real x)
    signal focused()

    readonly property real d: IrisStyle.density
    readonly property var items: root.shelf?.items ?? []
    readonly property bool rows: root.shelf?.shape === "rows"
    readonly property bool icons: root.shelf?.shape === "icons"
    // Its whole length laid out down the page instead of running off its side.
    property bool spread: false
    readonly property int across: Math.max(1, Math.floor((root.width - 2 * root.edge + root.gap) / root.cellWidth))
    readonly property int deep: root.rows ? 3 : root.icons ? 2 : 1
    readonly property bool bare: root.items.length === 0
    readonly property real cardHeight: Math.round((root.shelf?.shape === "square" ? 148 : 140) * root.d)
    readonly property real cellWidth: Math.round((root.rows ? 316 : root.icons ? 104 : root.shelf?.shape === "square" ? 148 : 248) * root.d) + root.gap
    readonly property real cellHeight: root.rows ? Math.round(58 * root.d) : root.icons ? Math.round(100 * root.d) : root.cardHeight + Math.round(48 * root.d)
    readonly property real gap: Math.round((root.icons ? 8 : root.rows ? 16 : 20) * root.d)
    readonly property bool folded: root.arranging || !root.shown

    // An empty shelf says so only where that is worth knowing.
    readonly property bool worth: root.arranging || root.shown && (!root.bare || !!root.shelf?.empty)
    visible: root.worth
    implicitHeight: head.height + (root.folded || root.bare ? 0 : grid.height + Math.round(10 * root.d))
    height: implicitHeight
    activeFocusOnTab: activeFocus || root.worth && !root.bare && !root.arranging
    onActiveFocusChanged: if (root.activeFocus) root.focused()

    // Taken by the arrows from the shelf over or under it, at the card nearest to where they left.
    function enter(x: real): void {
        root.forceActiveFocus(Qt.TabFocusReason)
        const column = Math.max(0, Math.floor((x - root.edge + (root.spread ? 0 : grid.contentX - grid.originX)) / root.cellWidth))
        grid.currentIndex = Math.min(root.items.length - 1, root.spread ? Math.min(column, root.across - 1) : column * root.deep)
    }
    Keys.onPressed: event => {
        const at = grid.currentIndex
        const row = at % root.deep
        const x = grid.currentItem ? grid.currentItem.mapToItem(null, 0, 0).x : 0
        let to = at
        if (root.spread && [Qt.Key_Right, Qt.Key_Left, Qt.Key_Down, Qt.Key_Up].includes(event.key)) {
            const step = event.key === Qt.Key_Right ? 1 : event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Down ? root.across : -root.across
            if (at + step < 0 || at + step >= root.items.length && Math.floor(at / root.across) === Math.floor((root.items.length - 1) / root.across)) { if (Math.abs(step) > 1) root.stepped(step > 0 ? 1 : -1, x) }
            else grid.currentIndex = Math.min(root.items.length - 1, at + step)
            root.focused()
            event.accepted = true
            return
        }
        if (event.key === Qt.Key_Right) to = Math.min(root.items.length - 1, at + root.deep)
        else if (event.key === Qt.Key_Left) to = at - root.deep < 0 ? at : at - root.deep
        else if (event.key === Qt.Key_Home) to = 0
        else if (event.key === Qt.Key_End) to = root.items.length - 1
        else if (event.key === Qt.Key_Down) { if (row < root.deep - 1 && at < root.items.length - 1) to = at + 1; else { root.stepped(1, x); event.accepted = true; return } }
        else if (event.key === Qt.Key_Up) { if (row > 0) to = at - 1; else { root.stepped(-1, x); event.accepted = true; return } }
        else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) { root.items[at]?.act?.(); event.accepted = true; return }
        else if (event.key === Qt.Key_Delete) { root.items[at]?.drop?.(); event.accepted = true; return }
        else return
        grid.currentIndex = to
        event.accepted = true
    }

    Item {
        id: head
        x: root.edge
        width: root.width - 2 * root.edge
        height: Math.round(38 * root.d)
        AlbumWords {
            id: title
            anchors.verticalCenter: parent.verticalCenter
            voice: "shelf"
            text: root.shelf?.title ?? ""
            color: root.shown ? IrisTone.ink : IrisTone.ink3
            Accessible.role: Accessible.Heading
            Accessible.name: text
        }
        AlbumWords {
            anchors.left: title.right
            anchors.leftMargin: Math.round((more.visible ? 44 : 16) * root.d)
            anchors.baseline: title.baseline
            visible: root.bare && root.shown
            voice: "name"
            font.weight: IrisStyle.weight(Font.Medium)
            text: root.shelf?.empty ?? ""
            color: IrisTone.ink2
        }
        // All of them, where there is a place that has them all.
        MouseArea {
            id: more
            visible: !!root.shelf?.more && !root.arranging
            anchors.fill: title
            anchors.rightMargin: -Math.round(28 * root.d)
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("See all")
            onClicked: root.icons ? root.spread = !root.spread : root.shelf.more()
            MaterialSymbol {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "chevron_right"
                rotation: root.spread ? 90 : 0
                Behavior on rotation { NumberAnimation { duration: IrisStyle.duration(260); easing.type: Easing.OutCubic } }
                iconSize: Math.round(24 * root.d)
                color: more.containsMouse ? IrisTone.ink : IrisTone.ink3
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.arranging
            spacing: Math.round(4 * root.d)
            AlbumMark { glyph: "keyboard_arrow_up"; label: Translation.tr("Move up"); ink: IrisTone.ink; enabled: !root.first; onClicked: root.moved(-1) }
            AlbumMark { glyph: "keyboard_arrow_down"; label: Translation.tr("Move down"); ink: IrisTone.ink; enabled: !root.last; onClicked: root.moved(1) }
            AlbumMark { glyph: root.shown ? "visibility" : "visibility_off"; label: root.shown ? Translation.tr("Hide") : Translation.tr("Show"); ink: root.shown ? IrisTone.ink : IrisTone.ink3; onClicked: root.toggled() }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.folded && !root.spread && grid.contentWidth > grid.width - grid.leftMargin - grid.rightMargin + 1
            spacing: Math.round(4 * root.d)
            AlbumMark { glyph: "chevron_left"; label: Translation.tr("Previous"); ink: IrisTone.ink; activeFocusOnTab: false; enabled: grid.contentX > grid.originX - grid.leftMargin + 1; onClicked: grid.page(-1) }
            AlbumMark { glyph: "chevron_right"; label: Translation.tr("Next"); ink: IrisTone.ink; activeFocusOnTab: false; enabled: grid.contentX < grid.last - 1; onClicked: grid.page(1) }
        }
        Rectangle { visible: root.arranging; anchors.bottom: parent.bottom; width: parent.width; height: 1; color: IrisTone.line }
    }

    GridView {
        id: grid
        y: head.height
        width: root.width
        height: (root.spread ? Math.ceil(root.items.length / root.across) : Math.min(root.deep, Math.max(1, root.items.length))) * root.cellHeight
        interactive: !root.spread
        Behavior on height { enabled: IrisStyle.motionEnabled && root.icons; NumberAnimation { duration: IrisStyle.duration(420); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
        visible: !root.folded && !root.bare
        flow: root.spread ? GridView.FlowLeftToRight : GridView.FlowTopToBottom
        flickableDirection: root.spread ? Flickable.VerticalFlick : Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        cellWidth: root.cellWidth
        cellHeight: root.cellHeight
        // A row's picture stands under its shelf's name; the plate the hand brings goes past it.
        readonly property real inset: root.edge - (root.rows ? Math.round(8 * root.d) : root.icons ? Math.round(26 * root.d) : 0)
        leftMargin: grid.inset
        rightMargin: root.edge
        onOriginXChanged: grid.home()
        onContentWidthChanged: grid.home()
        onLeftMarginChanged: grid.home()
        property bool still: true
        function home(): void { if (grid.still && !root.spread) grid.contentX = grid.originX - grid.leftMargin }
        cacheBuffer: Math.round(root.cellWidth * 2)
        keyNavigationEnabled: false
        highlightFollowsCurrentItem: false
        currentIndex: 0
        readonly property real last: Math.max(grid.originX - grid.leftMargin, grid.originX + grid.contentWidth + grid.rightMargin - grid.width)
        function clamp(x: real): real { return Math.max(grid.originX - grid.leftMargin, Math.min(grid.last, x)) }
        // A screenful, but for the one that is cut.
        function page(way: int): void {
            grid.still = false
            const step = Math.max(1, Math.floor((grid.width - 2 * root.edge) / root.cellWidth)) * root.cellWidth
            slide.stop()
            slide.to = grid.clamp((slide.running ? slide.to : grid.contentX) + way * step)
            slide.start()
        }
        onCurrentIndexChanged: {
            if (!root.activeFocus || root.spread) return
            grid.still = false
            const x = Math.floor(grid.currentIndex / root.deep) * root.cellWidth
            slide.stop()
            slide.to = grid.clamp(Math.max(x + root.cellWidth + root.edge - grid.width, Math.min(grid.contentX, x - root.edge)))
            slide.start()
        }
        onMovementStarted: { slide.stop(); grid.still = false }
        NumberAnimation { id: slide; target: grid; property: "contentX"; duration: IrisStyle.duration(420); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve }
        model: ScriptModel { objectProp: "key"; values: root.built ? root.items : [] }
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: root.cellWidth
            height: root.cellHeight
            Loader {
                width: parent.width - root.gap
                height: parent.height
                sourceComponent: root.rows ? line : root.icons ? app : card
            }
            Component {
                id: card
                AlbumCard { entry: cell.modelData; pictureHeight: root.cardHeight; current: root.activeFocus && grid.currentIndex === cell.index; onTaken: cell.modelData.act?.() }
            }
            Component {
                id: app
                AlbumAppTile { entry: cell.modelData; current: root.activeFocus && grid.currentIndex === cell.index; onTaken: cell.modelData.act?.() }
            }
            Component {
                id: line
                AlbumRow { entry: cell.modelData; ruled: cell.index % root.deep > 0; current: root.activeFocus && grid.currentIndex === cell.index; onTaken: cell.modelData.act?.() }
            }
        }
        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: IrisStyle.duration(220) } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: IrisStyle.duration(160) } }
        displaced: Transition { NumberAnimation { properties: "x,y"; duration: IrisStyle.duration(300); easing.type: Easing.OutCubic } }
    }
}
