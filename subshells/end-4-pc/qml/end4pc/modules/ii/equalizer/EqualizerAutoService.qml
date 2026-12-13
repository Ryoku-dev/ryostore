pragma Singleton
import QtQuick
import Quickshell

// Upstream's Auto EQ follows the playing track's genre by sending its artist and
// title to Last.fm, which the port leaves out: it hands what the user listens to
// to a third party. The equalizer view still reads two things from it, kept
// here: Auto's state, which stays off (the view's Auto and Last.fm key chips are
// not shown), and the view's own mirror of the curve in force.
Singleton {
    readonly property bool autoEnabled: false
    property string currentPresetName: "Flat"
}
