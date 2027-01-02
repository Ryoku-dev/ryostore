pragma Singleton
import QtQuick
import shell.services as Ryoku

// The colours and fonts of the drawers, and the only place that knows where they
// come from: the shell's theme, or in the "ryoku" style the library that draws
// Ryoku itself (RyokuLook.qml), with whichever of its styles the desktop is in.
QtObject {
    id: theme

    property string style: "cyber"      // the one in force; Main.qml sets it
    // by file name, so that a Ryoku without the library only loses this style
    property QtObject ryoku: null
    Component.onCompleted: {
        const look = Qt.createComponent("RyokuLook.qml");
        if (look.status === Component.Ready) theme.ryoku = look.createObject(theme);
    }
    readonly property bool follows: theme.style === "ryoku" && theme.ryoku !== null

    readonly property QtObject plain: Trim {}
    readonly property QtObject trim: theme.follows ? theme.ryoku : theme.plain

    function veil(a) { const c = Ryoku.Theme.onSurface; return Qt.rgba(c.r, c.g, c.b, a); }

    readonly property color accent: theme.follows ? theme.ryoku.accent : Ryoku.Theme.primary
    readonly property color accentInk: theme.follows ? theme.ryoku.accentInk : Ryoku.Theme.surface
    readonly property color danger: theme.follows ? theme.ryoku.danger : Ryoku.Theme.error
    readonly property color bright: theme.follows ? theme.ryoku.bright : Ryoku.Theme.onSurface
    readonly property color dim: theme.follows ? theme.ryoku.dim : Ryoku.Theme.onSurfaceVariant
    readonly property color faint: theme.follows ? theme.ryoku.faint : Ryoku.Theme.onSurfaceVariant
    readonly property color cardTop: theme.follows ? theme.ryoku.cardTop : Ryoku.Theme.surface
    readonly property color hair: theme.follows ? theme.ryoku.hair : theme.veil(0.12)
    readonly property color sheen: theme.follows ? theme.ryoku.sheen : theme.veil(0.06)
    readonly property color tileBg: theme.follows ? theme.ryoku.tileBg : Ryoku.Theme.surfaceContainer
    readonly property string font: theme.follows ? theme.ryoku.font : Ryoku.Theme.fontPrimary
    readonly property string icons: theme.follows ? theme.ryoku.icons : "Material Symbols Rounded"
    readonly property int strong: theme.follows ? theme.ryoku.strong : Font.DemiBold
}
