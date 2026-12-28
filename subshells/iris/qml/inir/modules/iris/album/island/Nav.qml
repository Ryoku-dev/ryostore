pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.album.kit

// Album's page buttons: glyphs in a line, and the one you are on says its name in full ink over a line of it, as the
// words of a page of Settings do.
Item {
    id: root
    property var island: null
    readonly property real d: IrisStyle.density
    readonly property real key: Math.round(28 * root.d)
    readonly property var entries: (root.island?.navEntries ?? []).filter(entry => entry.kind !== "|")
    // Now Playing is in the song's colours, its row too.
    readonly property bool sung: root.island?.effectivePage === "media" && IrisTone.song !== null && (Config.options?.iris?.player?.artworkBackground ?? true)
    readonly property color ink: root.sung ? IrisTone.song.ink : IrisStyle.text
    readonly property color quiet: root.sung ? IrisTone.song.ink2 : IrisTone.ink2 // it lies on the page's picture
    implicitHeight: root.key + Math.round(4 * root.d)

    Row {
        id: row
        // The first glyph starts and the last one ends where the page's text does.
        readonly property real air: Math.round((root.key - 16 * root.d) / 2)
        x: -row.air
        width: parent.width + 2 * row.air
        // What the names leave is shared between the glyphs, so the row fills the page whatever it holds.
        readonly property real named: children.reduce((sum, child) => sum + (child.said ?? 0), 0)
        // A long name in a full row takes its room from the glyphs, never past the page's edge.
        readonly property int rest: Math.max(1, root.entries.length - (named > 0 ? 1 : 0))
        readonly property real cell: Math.min(root.key, Math.floor((width - named) / rest))
        spacing: Math.max(0, Math.floor((width - named - cell * rest) / Math.max(1, root.entries.length - 1)))
        Repeater {
            model: root.entries
            MouseArea {
                id: tab
                required property var modelData
                readonly property bool on: (tab.modelData.page ?? "").length > 0 && tab.modelData.page === root.island?.effectivePage
                readonly property real said: tab.on ? root.key + name.implicitWidth + Math.round(12 * root.d) : 0
                width: tab.on ? tab.said : row.cell
                height: root.key
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.PageTab
                Accessible.name: Translation.tr(tab.modelData.label ?? "")
                onContainsMouseChanged: root.island?.hoverNav(tab.modelData.kind, tab.modelData.page ?? "", tab.containsMouse)
                onClicked: root.island?.activateNav(tab.modelData.kind)
                Behavior on width { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: IrisStyle.duration(300); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
                clip: true
                Rectangle {
                    x: row.air
                    y: parent.height - height
                    width: Math.max(0, tab.width - x - Math.round(12 * root.d))
                    height: Math.max(1, Math.round(2 * root.d))
                    color: root.ink
                    opacity: tab.on ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
                }
                MaterialSymbol {
                    x: Math.round(((tab.on ? root.key : row.cell) - width) / 2)
                    anchors.verticalCenter: parent.verticalCenter
                    text: tab.modelData.glyph ?? ""
                    fill: tab.on ? 1 : 0
                    iconSize: Math.round(16 * root.d)
                    color: tab.on || tab.containsMouse ? root.ink : root.quiet
                }
                AlbumWords {
                    id: name
                    x: root.key
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr(tab.modelData.label ?? "")
                    color: root.ink
                    font.pixelSize: IrisStyle.typeMeta
                    opacity: tab.on ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(220); easing.type: Easing.InOutQuad } }
                }
            }
        }
    }
}
