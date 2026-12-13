import QtQuick
import shell.services as Ryoku

// The `shell` a CHROMA desktop widget reads (upstream handed the widgets
// shell.qml itself). Under Ryoku each widget sits in a Ryoku widget slot, which
// has a look switch and a pinned ink colour, so the roles the four widgets and
// their frame read are forwarded from the widget's ChromaShell here:
// - original style (CHROMA's look): every role is CHROMA's own;
// - Ryoku style: the slot's backing replaces CHROMA's plate (WidgetFrame draws
//   none) and the inks and accents are Ryoku's palette roles;
// - a pinned ink (the slot's custom colour, `inkColorA`) paints the text and
//   accents in that colour in either style.
QtObject {
    id: look

    required property var shell
    property bool ryokuStyle: false
    property string inkColorA: ""
    property real radiusCfg: -1

    readonly property bool fixed: look.inkColorA.length > 0
    readonly property color fixedInk: look.fixed ? look.inkColorA : "transparent"

    function veil(alpha) {
        return Qt.rgba(look.textStrong.r, look.textStrong.g, look.textStrong.b, alpha)
    }

    readonly property color textStrong: look.fixed ? look.fixedInk
        : look.ryokuStyle ? Ryoku.Theme.onSurface : look.shell.textStrong
    readonly property color text: look.fixed ? look.fixedInk
        : look.ryokuStyle ? Ryoku.Theme.onSurface : look.shell.text
    readonly property color muted: look.fixed ? Qt.rgba(look.fixedInk.r, look.fixedInk.g, look.fixedInk.b, 0.78)
        : look.ryokuStyle ? Ryoku.Theme.onSurfaceVariant : look.shell.muted
    readonly property color dim: look.fixed ? Qt.rgba(look.fixedInk.r, look.fixedInk.g, look.fixedInk.b, 0.58)
        : look.ryokuStyle ? Ryoku.Theme.outline : look.shell.dim
    readonly property var uiPalette: look.fixed
        ? [look.fixedInk, look.fixedInk, look.fixedInk, look.fixedInk, look.fixedInk, look.fixedInk, look.fixedInk]
        : look.ryokuStyle
            ? [Ryoku.Theme.error, Ryoku.Theme.tertiary, Ryoku.Theme.secondary, look.shell.tone(1.12),
               Ryoku.Theme.primary, look.shell.tone(0.82), Ryoku.Theme.primaryContainer]
            : look.shell.uiPalette
    readonly property var visualizerPalette: look.fixed
        ? [look.fixedInk]
        : look.ryokuStyle
            ? [look.shell.tone(1.22), look.shell.tone(1.12), Ryoku.Theme.primary, look.shell.tone(0.92),
               look.shell.tone(0.82), Ryoku.Theme.secondary, Ryoku.Theme.tertiary]
            : look.shell.visualizerPalette
    readonly property color ink: look.fixed || look.ryokuStyle
        ? Ryoku.Theme.ink(look.uiPalette[4], 4.5) : look.shell.ink
    // Tracks and button fills sit on Ryoku's backing in Ryoku style, so they
    // are tints of the ink rather than CHROMA's plate colours.
    readonly property color background: look.ryokuStyle ? look.veil(0.12) : look.shell.background
    readonly property color backgroundAlt: look.ryokuStyle ? look.veil(0.07) : look.shell.backgroundAlt
    readonly property color surface: look.shell.surface
    readonly property color border: look.ryokuStyle ? look.veil(0.18) : look.shell.border
    readonly property color error: look.ryokuStyle ? Ryoku.Theme.error : look.shell.error

    readonly property int borderWidth: look.shell.borderWidth
    readonly property int controlRadius: look.shell.controlRadius
    readonly property int microRadius: look.shell.microRadius
    // The slot's corner setting (Ryoku inspector) wins over CHROMA's panel radius.
    readonly property int panelRadius: look.radiusCfg >= 0 ? Math.round(look.radiusCfg) : look.shell.panelRadius
    readonly property int panelPadding: look.shell.panelPadding
    readonly property real fontScale: look.shell.fontScale
    readonly property string fontFamily: look.shell.fontFamily

    readonly property var spectrumValues: look.shell.spectrumValues
    readonly property bool spectrumAvailable: look.shell.spectrumAvailable
    readonly property date now: look.shell.now
    readonly property string clockFormat: look.shell.clockFormat
    readonly property var player: look.shell.player
    readonly property bool hasMedia: look.shell.hasMedia
    readonly property bool mediaPlaying: look.shell.mediaPlaying
    readonly property string contextTitle: look.shell.contextTitle
    readonly property string contextSubtitle: look.shell.contextSubtitle
    readonly property real mediaProgress: look.shell.mediaProgress
    readonly property var systemStats: look.shell.systemStats

    function formatSeconds(seconds) {
        return look.shell.formatSeconds(seconds)
    }
}
