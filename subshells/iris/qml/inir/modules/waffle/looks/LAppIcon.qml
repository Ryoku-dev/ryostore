import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import inir.services

Item {
    id: root

    property string appId: ""
    property string iconName: ""
    property string label: root.appId
    property real size: Lattice.barIcon
    property bool monochrome: Lattice.monochromeApps

    readonly property string name: root.iconName.length > 0 ? root.iconName : root.appId.length > 0 ? AppSearch.guessIcon(root.appId) : ""
    readonly property string source: root.name.startsWith("/")
        ? Quickshell.iconPath(root.name, "application-x-executable")
        : root.name.includes("://") ? root.name : AppSearch.resolveIcon(root.name)
    readonly property string initial: {
        const word = root.label.replace(/\.desktop$/, "").split(/[./\s-]/).filter(part => part.length > 0).pop() ?? ""
        return word.charAt(0).toUpperCase()
    }

    implicitWidth: root.size
    implicitHeight: root.size

    IconImage {
        id: picture
        anchors.fill: parent
        implicitSize: root.size
        asynchronous: true
        mipmap: true
        visible: root.source.length > 0 && !root.monochrome
        source: root.source
    }
    MultiEffect {
        anchors.fill: picture
        visible: root.monochrome && picture.status === Image.Ready
        source: picture
        saturation: -1
        colorization: 0.18
        colorizationColor: Lattice.accent
        brightness: Lattice.dark ? 0.06 : -0.04
    }
    Rectangle {
        anchors.fill: parent
        visible: root.source.length === 0
        radius: Lattice.radiusCard
        color: Lattice.accentQuiet
        border.width: 1
        border.color: Lattice.strokeCard
        LText {
            anchors.centerIn: parent
            visible: root.initial.length > 0
            text: root.initial
            font.pixelSize: Math.round(parent.height * 0.46)
            strong: true
            color: Lattice.accentText
        }
        LIcon {
            anchors.centerIn: parent
            visible: root.initial.length === 0
            name: "app-generic"
            size: parent.height * 0.5
            color: Lattice.accentText
        }
    }
}
