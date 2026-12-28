import QtQuick
import inir.modules.waffle.looks
import Quickshell
import Quickshell.Widgets
import inir.services

// An app's own icon, found from its id or icon name. A name the theme lacks takes the theme's program icon; a theme
// without that either shows the app's initial on a quiet tile, never the theme's broken-picture mark.
Item {
    id: root

    property string appId: ""
    property string label: root.appId
    property real size: Looks.dp(32)
    property alias mipmap: picture.mipmap

    readonly property string _name: root.appId.length > 0 ? AppSearch.guessIcon(root.appId) : ""
    // A path or a URL is drawn as given; a name only when the theme has it.
    readonly property bool _given: root._name.startsWith("/") || root._name.includes("://")
    readonly property string _source: root._given ? Quickshell.iconPath(root._name, "application-x-executable")
        : (root._name.length > 0 ? Quickshell.iconPath(root._name, true) : "") || Quickshell.iconPath("application-x-executable", true)
    readonly property string _initial: {
        const word = root.label.replace(/\.desktop$/, "").split(/[./]/).filter(part => part.length > 0).pop() ?? ""
        return word.charAt(0).toUpperCase()
    }

    implicitWidth: root.size
    implicitHeight: root.size

    IconImage {
        id: picture
        anchors.fill: parent
        implicitSize: root.size
        asynchronous: true
        visible: root._source.length > 0
        source: root._source
    }
    Rectangle {
        anchors.fill: parent
        visible: root._source.length === 0
        radius: width * 0.3
        color: Looks.colors.bg1
        border.width: 1
        border.color: Looks.settings.cardStroke
        FaceText {
            anchors.centerIn: parent
            text: root._initial
            font.pixelSize: Math.round(parent.height * 0.44)
            font.weight: Font.Medium
            color: Qt.alpha(Looks.colors.fg, 0.72)
        }
        FaceIcon {
            anchors.centerIn: parent
            visible: root._initial.length === 0
            text: "apps"
            size: parent.height * 0.5
            color: Qt.alpha(Looks.colors.fg, 0.72)
        }
    }
}
