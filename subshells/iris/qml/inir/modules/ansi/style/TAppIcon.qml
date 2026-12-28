import QtQuick
import inir.services

// An app's own icon in a square of whole pixels, or two letters of its name, also for one without a picture.
Item {
    id: root
    // The icon its desktop entry names (AppSearch.guessIcon for a window). Never the app's name: that search is slow.
    property string icon: ""
    property string name: ""
    property real size: Math.min(Tui.ch, Tui.cw * 2)
    property string style: Tui.oneOf(Tui.opt("appIcons", "icon"), ["icon", "letters"])
    property color letterTone: root.hue
    readonly property string picture: root.style === "icon" ? AppSearch.resolveIcon(root.icon, "application-x-executable") : ""
    readonly property color hue: Tui.hues[Array.from(root.name).reduce((sum, c) => sum + c.charCodeAt(0), 0) % 6]
    implicitWidth: root.size
    implicitHeight: root.size
    Image {
        anchors.fill: parent
        visible: root.picture.length > 0
        source: root.picture
        sourceSize: Qt.size(Math.round(root.size * 2), Math.round(root.size * 2))
        asynchronous: true
        smooth: true
    }
    TText {
        anchors.centerIn: parent
        visible: root.picture.length === 0
        width: Tui.cw * 2
        say: Tui.pad(Array.from(root.name).filter(c => Tui.isWord(c)).join("").toLowerCase(), 2)
        color: root.letterTone
        font.bold: true
        elide: Text.ElideNone
    }
}
