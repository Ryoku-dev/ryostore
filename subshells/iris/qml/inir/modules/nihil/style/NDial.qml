import QtQuick

// A level as a dial: ticks round three quarters of a circle, its value in the middle, its glyph in the open quarter.
// Drag round it, scroll on it or turn it with the arrows; the glyph is a key of its own, and Space or Enter with it.
Item {
    id: root

    property real value: 0
    property string word: ""
    property string glyph: ""
    property bool keyed: false
    // A dial that only shows its level (a battery): no hand on it, and no key.
    property bool handled: true
    property real stepSize: 0.02
    property color fillColor: NihilStyle.accent
    signal moved(real value)
    signal tapped()

    readonly property real level: NihilStyle.clamp(root.value, 0, 1)

    implicitWidth: NihilStyle.s(208)
    implicitHeight: implicitWidth
    readonly property bool small: root.width < NihilStyle.s(140)
    activeFocusOnTab: activeFocus || root.handled
    Accessible.role: root.handled ? Accessible.Dial : Accessible.ProgressBar
    Accessible.name: root.word

    function nudge(by: real): void {
        if (!root.handled) return
        root.moved(NihilStyle.clamp(Math.round((root.level + by) / root.stepSize) * root.stepSize, 0, 1))
    }
    Keys.onLeftPressed: root.nudge(-root.stepSize)
    Keys.onDownPressed: root.nudge(-root.stepSize)
    Keys.onRightPressed: root.nudge(root.stepSize)
    Keys.onUpPressed: root.nudge(root.stepSize)
    Keys.onSpacePressed: if (root.keyed) root.tapped()
    Keys.onReturnPressed: if (root.keyed) root.tapped()

    ShaderEffect {
        anchors.fill: parent
        readonly property size box: Qt.size(width, height)
        readonly property real level: root.level
        readonly property real ticks: root.small ? 40 : 50
        readonly property color tickColor: Qt.alpha(NihilStyle.text, 0.2)
        readonly property color fillColor: root.fillColor
        readonly property color trackColor: NihilStyle.fill
        fragmentShader: Qt.resolvedUrl("dial.frag.qsb")
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.handled
        cursorShape: Qt.PointingHandCursor
        function follow(x: real, y: real): void {
            const dx = x - width / 2
            const dy = y - height / 2
            const gap = Math.PI / 4
            let theta = -Math.atan2(dx, dy)
            if (theta < 0) theta += Math.PI * 2
            if (theta < gap || theta > Math.PI * 2 - gap) return
            root.moved(NihilStyle.clamp((theta - gap) / (Math.PI * 2 - gap * 2), 0, 1))
        }
        onPressed: event => follow(event.x, event.y)
        onPositionChanged: event => { if (pressed) follow(event.x, event.y) }
        onWheel: event => root.nudge(event.angleDelta.y > 0 ? 0.05 : -0.05)
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.small ? -NihilStyle.s(1) : -NihilStyle.s(6)
        NText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(root.level * 100)
            figures: true
            font.family: NihilStyle.titleFontFamily
            font.pixelSize: Math.round(root.width * (root.small ? 0.27 : 0.25))
            font.weight: root.small ? Font.Light : Font.ExtraLight
        }
        NText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !root.small && root.word.length > 0
            width: Math.min(implicitWidth, root.width * 0.5)
            text: root.word
            font.pixelSize: NihilStyle.textSmall
            color: NihilStyle.textSecondary
        }
    }

    NButton {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.small ? -NihilStyle.s(2) : 0
        width: NihilStyle.s(root.small ? 28 : 40)
        height: width
        radius: width / 2
        tone: "transparent"
        icon: root.glyph
        iconSize: NihilStyle.s(root.small ? 16 : 20)
        enabled: root.keyed
        // The dial holds the keys: Space or Enter is this key.
        activeFocusOnTab: false
        Accessible.name: root.word
        onClicked: root.tapped()
    }
    NFocusRing { round: width / 2 }
}
