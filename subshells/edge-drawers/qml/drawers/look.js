.pragma library
// What each style is, for everything a drawer draws. A style says how things
// look, never where they are or what they do, and colours are always Ryoku's.
// The shapes are in Plate.qml and, for the strip, Strip.qml.
//
//   mono    text is in the code font
//   caps    titles are in capitals; the user's own words never are
//   shout   the names of groups of rows are in capitals
//   radius  the corners of a panel or a field, and of what is in one
// There are two, and Ryoku's own switch for a widget chooses (Main.qml): "ryoku" is
// drawn by Ryoku's library (kit/), in the style the desktop is in, and its numbers
// here are for the few small shapes that are no part of Ryoku's. "cyber" is ours,
// which the switch calls Original.
var STYLES = {
    ryoku: { mono: false, caps: false, shout: false, radius: 8, inner: 4 },
    cyber: { mono: true, caps: true, shout: true, radius: 0, inner: 0 }
};
function of(style) { return STYLES[style] || STYLES.cyber; }

// between a drawer's edge and its content
var PAD = 14;

// the font to use, given Ryoku's
function font(style, normal) { return of(style).mono ? "JetBrainsMono Nerd Font" : normal; }
