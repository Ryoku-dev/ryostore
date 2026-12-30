import QtQuick

// The full-width dialog band with lettering crawling behind the words.
Item {
    id: root
    property string word: "ERIDU"
    property bool on: false
    default property alias content: tube.content
    readonly property alias tube: tube
    signal closed()
    implicitHeight: Look.px(440)
    Tube {
        id: tube
        anchors.fill: parent
        on: root.on
        onClosed: root.closed()
        Rectangle { anchors.fill: parent; color: Look.void_ }
        Backdrop { anchors.fill: parent; word: root.word; running: root.on; tilt: 0; size: 330 }
        Rectangle { width: parent.width; height: Look.px(5); color: Look.rim }
        Rectangle { width: parent.width; height: Look.px(5); color: Look.rim; anchors.bottom: parent.bottom }
    }
}
