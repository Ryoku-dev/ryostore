import QtQuick
import Lithic
import shell.services as Ryoku
import shell.barkit as Style
import shell.modules.desktop.Singletons as Desktop
import "../../../set"

// The tile. Ryoku makes one on every monitor that has it on, and it tells the set
// of drawers so. It is hidden unless the user turns it on: then it is a picture or
// an icon in a shape. While the desktop is edited a hidden one shows what it is, so
// that it can be found, moved and set up.
Item {
    id: tile

    // set by Ryoku
    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property bool slotHidden: !tile.look.shown
    readonly property string monitor: tile.screen ? String(tile.screen.name || "") : ""
    property var set: DrawerSet
    readonly property var look: tile.set.cfg.tile
    Component.onCompleted: { tile.set.join(tile); tile.carry(); }
    // The shape is one of Ryoku's presets for a widget. It was a setting of ours up to 1.1.0:
    // who had chosen one keeps it, as long as no preset is chosen here
    readonly property string had: tile.look.shape
    onHadChanged: tile.carry()
    onMonitorChanged: tile.carry()
    onPrefixChanged: tile.carry()
    function carry() {
        if (tile.had !== "" && tile.monitor !== "" && tile.prefix !== "" && !Desktop.Config.get(tile.prefix + "Size", tile.monitor))
            Desktop.Config.setFor(tile.monitor, tile.prefix + "Size", tile.had);
    }
    Component.onDestruction: tile.set.leave(tile)

    // Ryoku hands clicks over; while the desktop is edited they are its own
    function tapped(x, y) { if (tile.look.shown) tile.set.tileClicked(tile.monitor); }

    readonly property real s: tile.scaleCfg > 0 ? tile.scaleCfg : 1
    implicitWidth: (tile.look.shown ? 128 : card.width) * tile.s
    implicitHeight: (tile.look.shown ? 128 : card.height) * tile.s

    Loader {
        id: face
        objectName: "face"
        anchors.fill: parent
        function show() { if (tile.look.shown) face.setSource("TileFace.qml", { image: Qt.binding(() => tile.look.image), shape: Qt.binding(() => tile.sizeCfg || "Card"), original: Qt.binding(() => !tile.ryokuStyle), corner: Qt.binding(() => tile.radiusCfg) }); else face.source = ""; }
        readonly property bool on: tile.look.shown
        onOnChanged: face.show()
        Component.onCompleted: face.show()
    }

    Style.StyleRect {
        id: card
        visible: !tile.look.shown
        width: 240
        height: column.implicitHeight + LithicTokens.space.s4 * 2
        scale: tile.s
        transformOrigin: Item.TopLeft
        color: tile.ryokuStyle ? "transparent" : Ryoku.Theme.surface
        radius: tile.radiusCfg >= 0 ? tile.radiusCfg : Ryoku.Theme.designRadius(16, Ryoku.Theme.cuts.small)
        Column {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: LithicTokens.space.s4 }
            spacing: LithicTokens.space.s2
            Label { text: "Edge drawers" }
            Label {
                objectName: "why"
                width: parent.width
                wrapMode: Text.Wrap
                typeRole: "detail"
                text: tile.set.pluginOn ? "Waiting: the old Edge drawers plugin is on. Open this tile's settings to switch over."
                    : "Hidden. Open this tile's settings to turn drawers on or off."
            }
        }
    }
}
