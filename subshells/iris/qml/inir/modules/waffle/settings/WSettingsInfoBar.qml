pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.modules.waffle.looks

// A note above the rows it speaks of: its tone enters from the left and leaves before the text ends.
LWash {
    id: root

    enum Severity { Info, Warning, Error, Success }

    property int severity: WSettingsInfoBar.Severity.Info
    property string message: ""
    property bool closable: false

    signal closed()

    Layout.fillWidth: true
    implicitHeight: visible ? barRow.implicitHeight + Looks.settings.panelPadding : 0
    visible: root.message !== ""
    readonly property color voice: root.severity === WSettingsInfoBar.Severity.Warning ? Lattice.caution
        : root.severity === WSettingsInfoBar.Severity.Error ? Lattice.critical : Lattice.accent
    tone: Lattice.veil(root.voice, 0.14)
    far: 0.15

    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
            topMargin: Looks.dp(6)
            bottomMargin: Looks.dp(6)
        }
        width: Looks.dp(3)
        radius: width / 2
        color: root.voice
    }

    RowLayout {
        id: barRow
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: Looks.dp(12)
            rightMargin: Looks.dp(12)
        }
        spacing: Looks.dp(10)

        FluentIcon {
            icon: {
                switch (root.severity) {
                    case WSettingsInfoBar.Severity.Warning: return "alert"
                    case WSettingsInfoBar.Severity.Error: return "alert"
                    case WSettingsInfoBar.Severity.Success: return "checkmark"
                    default: return "info"
                }
            }
            implicitSize: Looks.dp(16)
            color: root.voice
        }

        WText {
            Layout.fillWidth: true
            text: root.message
            font.pixelSize: Looks.settings.body
            color: Looks.colors.fg
            wrapMode: Text.WordWrap
            lineHeight: 1.3
        }

        WBorderlessButton {
            visible: root.closable
            implicitWidth: Looks.dp(24)
            implicitHeight: Looks.dp(24)

            contentItem: FluentIcon {
                anchors.centerIn: parent
                icon: "dismiss"
                implicitSize: Looks.dp(12)
                color: Looks.colors.subfg
            }

            onClicked: {
                root.visible = false
                root.closed()
            }
        }
    }
}
