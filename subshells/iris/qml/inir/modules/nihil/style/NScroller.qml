import QtQuick
import QtQuick.Effects
import inir.modules.shared.background.edit

// A column that scrolls. A thin pill shows where it stands while it moves and for a moment after, or while the pointer
// rests at its edge; at rest it is gone. `reveal` brings a row into view.
Item {
    id: root

    default property alias content: holder.data
    property real spacing: 0
    property real topPad: 0
    property real bottomPad: 0
    property real sidePad: 0
    readonly property alias contentY: flick.contentY
    readonly property real innerWidth: holder.width
    // Less than a screen left under what shows.
    readonly property bool nearEnd: flick.contentY + flick.height * 2 > flick.contentHeight

    function toTop(): void { jump.stop(); root.resumeAt = -1; flick.contentY = 0 }
    // Takes the column to `y` once its rows are laid out: a page built a moment ago has no height yet.
    function scrollTo(y: real): void {
        jump.stop()
        root.resumeAt = Math.max(0, y)
        root.resume()
    }
    property real resumeAt: -1
    function resume(): void {
        if (root.resumeAt < 0) return
        const most = Math.max(0, flick.contentHeight - flick.height)
        flick.contentY = Math.min(root.resumeAt, most)
        if (most >= root.resumeAt) root.resumeAt = -1
    }
    function reveal(item: Item): void {
        if (!item) return
        root.resumeAt = -1
        const y = item.mapToItem(holder, 0, 0).y + root.topPad - NihilStyle.s(24)
        jump.to = NihilStyle.clamp(y, 0, Math.max(0, flick.contentHeight - flick.height))
        jump.restart()
    }
    // Keys that move the focus past the fold bring the page with them.
    readonly property Item focused: root.visible ? root.Window.activeFocusItem : null
    onFocusedChanged: {
        for (let up = root.focused; up; up = up.parent) if (up === holder) return root.keep(root.focused)
    }
    // Scrolls the least that shows the item whole: for keys walking a list.
    function keep(item: Item): void {
        if (!item) return
        root.resumeAt = -1
        const top = item.mapToItem(holder, 0, 0).y + root.topPad
        const pad = NihilStyle.s(8)
        const view = jump.running ? jump.to : flick.contentY
        const y = top - pad < view || item.height + pad * 2 > flick.height ? top - pad
            : top + item.height + pad > view + flick.height ? top + item.height + pad - flick.height : view
        if (y === view) return
        jump.to = NihilStyle.clamp(y, 0, Math.max(0, flick.contentHeight - flick.height))
        jump.restart()
    }

    Flickable {
        id: flick
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: holder.implicitHeight + root.topPad + root.bottomPad
        boundsBehavior: Flickable.StopAtBounds
        onContentHeightChanged: root.resume()
        onHeightChanged: root.resume()
        onMovementStarted: root.resumeAt = -1
        // Rows cut by an edge leave into the glass there: no band can cover them, the sheet under them shows through.
        layer.enabled: root.visible && edge.active
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: edge.mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
            autoPaddingEnabled: false
        }
        NumberAnimation { id: jump; target: flick; property: "contentY"; duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic }
        Column {
            id: holder
            x: root.sidePad
            y: root.topPad
            width: flick.width - root.sidePad * 2
            spacing: root.spacing
        }
    }

    ScrollEdgeFade {
        id: edge
        anchors.fill: flick
        flick: flick
        reach: NihilStyle.s(26)
        blurs: false
    }

    // Any movement, by wheel, keys, a drag or `reveal`, wakes the pill.
    property bool stirred: false
    Connections {
        target: flick
        function onContentYChanged(): void {
            root.stirred = true
            rest.restart()
        }
    }
    Timer { id: rest; interval: 900; onTriggered: root.stirred = false }
    Item {
        anchors.right: parent.right
        width: NihilStyle.s(14)
        height: parent.height
        HoverHandler { id: pointer }
    }

    Rectangle {
        visible: flick.contentHeight > flick.height && opacity > 0
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(3)
        y: flick.visibleArea.yPosition * flick.height
        width: NihilStyle.s(3)
        height: Math.max(NihilStyle.s(28), flick.visibleArea.heightRatio * flick.height)
        radius: width / 2
        color: NihilStyle.textSecondary
        opacity: root.stirred || flick.moving || pointer.hovered ? 0.6 : 0
        Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium } }
    }
}
