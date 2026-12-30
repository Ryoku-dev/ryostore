import QtQuick

// Giant tilted lettering that crawls along its own tilt. at can be driven from outside to save frames.
Item {
    id: root
    property string word: "NEW ERIDU"
    property real tilt: -13
    property real size: 220
    property color tone: Look.blend(Look.void_, Look.paper, 0.07)
    property bool running: true
    property real at: 0
    property int rows: 1
    clip: true
    Column {
        anchors.centerIn: parent
        rotation: root.tilt
        spacing: -Look.px(root.size * 0.28)
        Repeater {
            model: root.rows
            Text {
                required property int index
                text: (root.word + "  ").repeat(4)
                font.family: "Anton"; font.pixelSize: Look.px(root.size)
                color: index % 2 ? "transparent" : root.tone
                style: index % 2 ? Text.Outline : Text.Normal; styleColor: root.tone
                textFormat: Text.PlainText
                readonly property real lap: implicitWidth / 4
                x: (root.width - implicitWidth) / 2 + (index % 2 ? 1 : -1) * ((root.at + index * 90) % lap - lap / 2)
            }
        }
    }
    NumberAnimation on at { running: root.running && !Look.calm && Prefs.crawl; from: 0; to: 100000; duration: 5000000; loops: Animation.Infinite }
}
