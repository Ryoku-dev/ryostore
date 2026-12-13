import QtQuick

// Keeps the upstream focus-grab declarations loading. Ryoku does not hand
// shells a compositor focus grab, so this never grabs and never clears:
// surfaces close through their own click-away handling instead.
QtObject {
    property bool active: false
    property var windows: []

    signal cleared()
}
