pragma ComponentBehavior: Bound

import QtQuick

// Both hosts mount this single view. The bar gets Glyph.qml at "glyph"; the
// desktop tile gets Card.qml at "compact". Both share pluginApi.mainInstance.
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

    implicitWidth: view ? view.implicitWidth : 20 * root.s
    implicitHeight: view ? view.implicitHeight : 20 * root.s

    Loader {
        id: glyphLoader
        anchors.fill: parent
        active: root.isGlyph
        sourceComponent: Glyph {
            pluginApi: root.pluginApi
            active: root.active
            open: root.open
            onRequestClose: root.requestClose()
            density: root.density
            s: root.s
            widthBudget: root.widthBudget
        }
    }

    Loader {
        id: cardLoader
        anchors.fill: parent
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
