import QtQuick
import "Glyphs.js" as Glyphs

Column {
    id: root

    property date now: new Date()
    property bool showDate: true
    property bool showSeconds: false
    property real s: 1
    property color ink: "white"
    property string family: ""

    readonly property string day: Qt.locale().toString(root.now, "dddd, d. MMMM")

    spacing: Math.round(12 * root.s)

    PixelText {
        anchors.horizontalCenter: parent.horizontalCenter
        pixel: Math.max(1, Math.round(10 * root.s))
        text: Qt.formatTime(root.now, root.showSeconds ? "HH:mm:ss" : "HH:mm")
        ink: root.ink
        family: root.family
    }
    PixelText {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.showDate
        pixel: Math.max(1, Math.round(3 * root.s))
        // languages the widget has no letters for get the date in numbers
        text: root.family !== "" ? root.day : Glyphs.writable(root.day) || Qt.formatDate(root.now, "yyyy-MM-dd")
        ink: Qt.darker(root.ink, 1.12)
        family: root.family
    }
}
