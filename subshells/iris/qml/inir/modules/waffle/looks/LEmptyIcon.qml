pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.common

Loader {
    id: root

    property string icon: ""
    readonly property bool illustrated: Config.options?.waffles?.tweaks?.illustratedEmptyStates ?? false
    active: root.visible && root.icon.length > 0
    sourceComponent: root.illustrated ? artwork : plain

    Component {
        id: plain
        Item {
            LIcon {
                anchors.centerIn: parent
                name: root.icon
                size: Math.min(parent.width, parent.height, Lattice.s(32))
                color: Lattice.textSecondary
            }
        }
    }
    Component {
        id: artwork
        LLight { icon: root.icon }
    }
}
