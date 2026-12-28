import QtQuick
import inir.modules.common.widgets
import "Glyphs.js" as Glyphs

Item {
    id: root

    property string text: ""
    property real size: Lattice.iconSize
    property color color: Lattice.text
    property bool filled: false
    readonly property string fluent: Glyphs.resolve(root.text) || (Lattice.hasFilled(root.text) ? root.text : "")

    implicitWidth: root.size
    implicitHeight: root.size

    LIcon {
        anchors.centerIn: parent
        visible: root.fluent.length > 0
        name: root.fluent
        filled: root.filled
        size: root.size
        color: root.color
    }
    Loader {
        anchors.centerIn: parent
        active: root.fluent.length === 0 && root.text.length > 0
        sourceComponent: MaterialSymbol {
            nativeFamilyGlyph: false
            text: root.text
            iconSize: root.size
            color: root.color
        }
    }
}
