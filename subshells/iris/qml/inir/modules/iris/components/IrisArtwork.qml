pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.iris.style

Item {
    id: root
    property string source: ""
    // With no cover: the icon of the app an empty player offers to open, instead of a generic note.
    property string appIcon: ""
    property bool circular: false
    property bool paper: IrisStyle.light
    property real radius: circular ? width / 2 : Math.min(IrisStyle.tileRadius(width), IrisStyle.radiusTile)
    property real decodeSize: 0
    /// Comes apart into glyphs under the pointer; one the size of an icon never does.
    property bool breaks: Math.min(root.width, root.height) >= 44
    property Item tracker: root.parent
    /// Blend toward `way` (0 right, 90 down, 45 by both sides of that corner) for a cover that leads a card.
    /// Glyph may fragment that edge; the chosen blend remains when Glyph is off. 0 whole, 1 fully blended.
    property real melt: 0
    property real way: 0
    property real start: 0.56
    property real end: 1.02
    readonly property bool melting: root.melt > 0 && !root.circular && cover.painted
    implicitWidth: 64 * IrisStyle.density
    implicitHeight: implicitWidth
    IrisImage {
        id: cover
        anchors.fill: parent
        source: root.source
        decodeWidth: root.decodeSize > 0 ? root.decodeSize : root.width
        decodeHeight: root.decodeSize > 0 ? root.decodeSize : root.height
        visible: false
        // An effect samples this texture without mipmaps; a mipmapped one makes Qt rebuild its filtering.
        mipmap: false
    }
    // One sampler rounds and blends the image. It also handles covers arriving after a hidden source was created,
    // without a second mask texture whose late activation can leave MultiEffect empty.
    Loader {
        id: leaving
        anchors.fill: parent
        active: cover.painted
        sourceComponent: GlyphDissolve {
            surface: "artwork"
            source: cover
            radius: root.radius
            way: root.melting ? root.way : 0
            corner: root.melting && root.way === 45
            start: root.melting ? 1 + (root.start - 1) * root.melt : 1
            end: root.melting ? 1.4 + (root.end - 1.4) * root.melt : 1.4
            grain: root.melting ? 0.5 : 0
            points: root.melting ? 1 : 0
            pitch: Math.max(3.5, Math.min(5, root.height / 26)) // iris-literal: points stay points on a small cover
            ragged: root.melting ? 0.2 : 0
        }
    }
    GlyphField {
        surface: "artwork"
        anchors.fill: parent
        source: root.melting ? leaving.item : cover
        radius: root.radius
        tracker: root.tracker
        active: root.breaks && cover.painted && IrisStyle.motionEnabled
        paper: root.paper
        tint: IrisStyle.accent
        warmth: IrisStyle.secondaryAccent
    }
    // No cover on screen shows the stand-in: a first cover loading (or never arriving) left an empty disc (11-02). A cover
    // being replaced keeps the old one until the new one is decoded.
    readonly property bool bare: !cover.painted
    // The decoded source can be sampled by a same-family material without opening a second decoder.
    readonly property alias texture: cover
    IconImage {
        anchors.centerIn: parent
        visible: root.bare && root.appIcon.length > 0
        implicitSize: Math.round(root.width * 0.62)
        source: root.appIcon.length > 0 ? Quickshell.iconPath(root.appIcon, "audio-x-generic") : ""
    }
    readonly property bool missing: root.bare && root.appIcon.length === 0
    readonly property bool fullMark: Math.min(width, height) >= 64 * IrisStyle.density
    Loader {
        anchors.fill: parent
        active: root.visible && root.missing && root.fullMark
        sourceComponent: IrisLight {
            surface: "artwork"
            glyph: "music_note"
            paper: root.paper
        }
    }
    MaterialSymbol {
        anchors.centerIn: parent
        visible: root.missing && !root.fullMark
        text: "music_note"
        iconSize: root.width * 0.55
        color: IrisStyle.subtext
    }
}
