import QtQuick
import QtQuick.Layouts
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.services

// One connection to pick: a press connects it, leaves it, or gives up while it is still connecting.
DialogListItem {
    id: root

    required property var entry
    readonly property bool busy: root.entry.state === "busy"

    active: root.entry.state === "on"
    pointingHandCursor: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.entry.name
    Accessible.description: root.entry.note
    Accessible.checked: root.active
    onClicked: Vpn.choose(root.entry.id)

    contentItem: RowLayout {
        anchors {
            fill: parent
            topMargin: root.verticalPadding
            bottomMargin: root.verticalPadding
            leftMargin: root.horizontalPadding
            rightMargin: root.horizontalPadding
        }
        spacing: 10

        MaterialSymbol {
            text: root.entry.id === "tailscale" ? "hub" : "vpn_key"
            fill: root.active ? 1 : 0
            iconSize: Appearance.font.pixelSize.larger
            color: root.markInk
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                color: root.ink
                elide: Text.ElideRight
                text: root.entry.name
            }
            StyledText {
                Layout.fillWidth: true
                visible: text.length > 0
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: root.entry.state === "failed" ? Appearance.colors.colError
                    : root.quietInk
                elide: Text.ElideRight
                text: root.entry.note
            }
        }
        MaterialSymbol {
            visible: root.active || root.busy
            text: root.busy ? "close" : "check"
            iconSize: Appearance.font.pixelSize.larger
            color: root.markInk
        }
    }
}
