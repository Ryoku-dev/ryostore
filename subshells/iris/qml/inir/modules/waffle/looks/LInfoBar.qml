import QtQuick
import QtQuick.Layouts

// A note the surface puts above its content: its tone enters from the left and leaves before the text ends.
LWash {
    id: root

    property string severity: "info"
    property string title: ""
    property string text: ""
    property string actionText: ""
    property bool closable: false
    signal action()
    signal closed()

    readonly property color voice: root.severity === "success" ? Lattice.success
        : root.severity === "caution" ? Lattice.caution
        : root.severity === "critical" ? Lattice.critical : Lattice.accent

    implicitWidth: Lattice.s(400)
    implicitHeight: lines.implicitHeight + Lattice.space4 * 2
    radius: Lattice.radiusControl
    tone: Lattice.veil(root.voice, 0.16)
    far: 0.2

    RowLayout {
        id: lines
        anchors.fill: parent
        anchors.leftMargin: Lattice.space5
        anchors.rightMargin: Lattice.space3
        spacing: Lattice.space4

        LIcon {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: Lattice.space4 + 1
            name: root.severity === "success" ? "checkmark-circle" : root.severity === "info" ? "info" : "important"
            filled: true
            color: root.voice
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Lattice.space4
            Layout.bottomMargin: Lattice.space4
            spacing: Lattice.space1
            LText {
                Layout.fillWidth: true
                visible: root.title.length > 0
                text: root.title
                kind: "bodyStrong"
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
            LText {
                Layout.fillWidth: true
                visible: root.text.length > 0
                text: root.text
                color: Lattice.textSecondary
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
        }
        LButton {
            Layout.alignment: Qt.AlignVCenter
            visible: root.actionText.length > 0
            text: root.actionText
            onClicked: root.action()
        }
        LButton {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: Lattice.space3
            visible: root.closable
            kind: "subtle"
            icon: "dismiss"
            onClicked: root.closed()
        }
    }
}
