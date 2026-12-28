import QtQuick
import inir.services
import inir.modules.ansi.style

// A window in pixels large enough to count, and as it is while it is the one chosen; its app's icon until there is a
// picture of it. Never dots or letters: over the flat grounds windows are made of, those say nothing.
Item {
    id: root
    property var win: null
    property bool chosen: false
    property bool plain: false      // as it is, instead of written in cells
    TPicture {
        id: shot
        anchors.fill: parent
        source: root.win ? WindowPreviewService.getPreviewUrl(root.win.id) : ""
        visible: shot.ready
        kind: root.plain ? "picture" : "halves"
        pixel: Math.max(3, Math.round(root.width / 150))
        clear: root.chosen
        answers: false
        opacity: root.chosen ? 1 : 0.72
        Behavior on opacity { NumberAnimation { duration: Tui.ms(160) } }
    }
    TPicture {
        anchors.centerIn: parent
        visible: !shot.ready
        height: Math.min(6, Math.max(1, Tui.rows(root.height) - 2)) * Tui.ch
        width: Math.round(height / Tui.cw) * Tui.cw
        source: visible && root.win ? AppSearch.getIconSource(root.win.appId, "application-x-executable") : ""
        grain: 0.5
        see: true
        answers: false
        clear: root.chosen
    }
}
