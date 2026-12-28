import QtQuick
import inir.modules.nihil.style

// A level on one line: its key, the ruler and the figure. The key is the mute where there is one (`keyed`).
Item {
    id: root

    property string glyph: ""
    property string name: ""
    property real value: 0
    property bool off: false
    property bool keyed: false
    property real stepSize: 0.02
    property real figureSize: NihilStyle.s(20)
    signal moved(real value)
    signal tapped()

    readonly property alias ruler: ruler

    implicitWidth: NihilStyle.s(280)
    implicitHeight: NihilStyle.s(36)

    NButton {
        id: key
        visible: root.keyed
        anchors.verticalCenter: parent.verticalCenter
        width: NihilStyle.s(32)
        height: width
        tone: root.off ? NihilStyle.fillHover : "transparent"
        icon: root.glyph
        iconSize: NihilStyle.s(18)
        ink: root.off ? NihilStyle.danger : NihilStyle.text
        enabled: root.enabled
        Accessible.name: root.name
        onClicked: root.tapped()
    }
    NIcon {
        visible: !root.keyed
        x: NihilStyle.s(2)
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        size: NihilStyle.s(18)
        color: root.off ? NihilStyle.danger : NihilStyle.text
    }
    NRuler {
        id: ruler
        x: root.keyed ? key.width + NihilStyle.s(8) : NihilStyle.s(32)
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - figure.width - NihilStyle.s(10)
        height: NihilStyle.s(22)
        name: root.name
        value: root.off ? 0 : root.value
        stepSize: root.stepSize
        enabled: root.enabled
        onMoved: value => root.moved(value)
    }
    NText {
        id: figure
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Math.ceil(root.figureSize * 1.9)
        horizontalAlignment: Text.AlignRight
        text: Math.round((root.off ? 0 : root.value) * 100)
        figures: true
        font.family: NihilStyle.titleFontFamily
        font.pixelSize: root.figureSize
        font.weight: Font.Light
        color: root.off ? NihilStyle.textTertiary : NihilStyle.text
    }
}
