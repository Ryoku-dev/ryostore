import QtQuick
import org.kde.kirigami as Kirigami

Kirigami.Icon {
    id: root

    property string name: ""
    property bool filled: false
    property bool tinted: true
    property real size: Lattice.iconSize

    implicitWidth: root.size
    implicitHeight: root.size
    source: Lattice.iconUrl(root.name, root.filled)
    isMask: root.tinted
    color: Lattice.text
    roundToIconSize: false
    smooth: true
}
