import QtQuick

// Words that run through a band when they are too long for it.
Item {
    id: root
    property string text: ""
    property string voice: "gothic"
    property real size: 18
    property color color: Look.paper
    property real spread: 0
    property bool run: true
    clip: true
    readonly property bool long_: a.implicitWidth > width
    property real at: 0
    Timer { interval: 40; repeat: true; running: root.run && root.long_ && root.visible && !Look.calm; onTriggered: root.at = (root.at + 1.1) % (a.implicitWidth + Look.px(50)) }
    onTextChanged: at = 0
    Say { id: a; voice: root.voice; size: root.size; text: root.text; color: root.color; font.letterSpacing: root.spread; elide: Text.ElideNone; x: root.long_ ? -root.at : (root.width - implicitWidth) / 2; anchors.verticalCenter: parent.verticalCenter }
    Say { visible: root.long_; voice: root.voice; size: root.size; text: root.text; color: root.color; font.letterSpacing: root.spread; elide: Text.ElideNone; x: a.x + a.implicitWidth + Look.px(50); anchors.verticalCenter: parent.verticalCenter }
}
