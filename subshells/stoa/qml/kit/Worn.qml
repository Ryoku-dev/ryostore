import QtQuick

// One big word stretched to fill its box, with the ink worn off.
Item {
    id: root
    property string text: ""
    property color color: Look.paper
    property real amount: Prefs.wear
    property real tear: 0
    property real shown: 1
    property bool outline: false
    property string voice: "gothic"
    readonly property real aspect: word.ink.width / Math.max(1, word.cap)     // its own width over its height
    Accessible.role: Accessible.StaticText; Accessible.name: text
    Item {
        id: plate
        anchors.fill: parent; visible: false
        Text {
            id: word
            text: root.text.toUpperCase()
            color: root.outline ? "transparent" : root.color
            style: root.outline ? Text.Outline : Text.Normal; styleColor: root.color
            font.family: root.voice === "wide" ? Look.f1.name : Look.f0.name
            font.variableAxes: root.voice === "wide" ? ({ "wdth": 125, "wght": 850 }) : ({ "wdth": 100 })
            font.pixelSize: 200
            renderType: Text.CurveRendering
            // the capitals alone fill the box: what the font keeps above and below them hangs outside
            readonly property rect ink: { const r = fm.tightBoundingRect(text); return r.width > 0 ? r : Qt.rect(0, 0, Math.max(1, contentWidth), 1) }      // without the empty edges of the first and last letter
            readonly property real cap: fm.tightBoundingRect("H").height
            transform: Scale { xScale: root.width / word.ink.width; yScale: root.height / Math.max(1, word.cap) }
            x: -ink.x * root.width / ink.width
            y: -(baselineOffset - cap) * root.height / Math.max(1, cap)
        }
        FontMetrics { id: fm; font: word.font }
    }
    ShaderEffectSource { id: shot; sourceItem: plate; hideSource: false; visible: false; live: true; textureSize: Qt.size(Math.max(1, root.width * 2), Math.max(1, root.height * 2)) }
    ShaderEffect {
        anchors.fill: parent
        property var source: shot
        property var wear: Image { source: Look.art("wear"); visible: false }
        property real amount: root.amount
        property real tear: Look.still ? 0 : root.tear
        property real seed: tear > 0 ? 1 + Look.beat % 64 : 1
        property real shown: root.shown
        property size size: Qt.size(width, height)
        fragmentShader: "worn.frag.qsb"
    }
}
