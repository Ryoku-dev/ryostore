pragma ComponentBehavior: Bound

import QtQuick

// Both hosts mount this one view. It dispatches on density: the bar glyph at
// "glyph" and the desktop stats tile otherwise. All state comes from the same
// service (pluginApi.mainInstance); a click on the bar only toggles the panel.
Item {
    id: root

    // Host-set; read only, never assign.
    property var pluginApi
    property var screen
    property bool active: false
    property string density: "glyph"
    property real s: 1
    property real widthBudget: 220
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property bool isGlyph: density === "glyph"
    readonly property var view: isGlyph ? glyphLoader.item : cardLoader.item

    implicitWidth: view ? view.implicitWidth : 22 * root.s
    implicitHeight: view ? view.implicitHeight : 24 * root.s

    Loader {
        id: glyphLoader
        active: root.isGlyph
        sourceComponent: Glyph {
            pluginApi: root.pluginApi
            active: root.active
            open: root.open
            density: root.density
            s: root.s
            widthBudget: root.widthBudget
        }
    }

    Loader {
        id: cardLoader
        active: !root.isGlyph
        sourceComponent: Card {
            pluginApi: root.pluginApi
            active: root.active
            density: root.density
            s: root.s
            widthBudget: root.widthBudget
        }
    }
}
