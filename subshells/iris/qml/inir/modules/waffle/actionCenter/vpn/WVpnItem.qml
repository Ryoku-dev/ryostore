import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter

ExpandableChoiceButton {
    id: root
    required property var entry
    readonly property bool on: root.entry.state === "on"
    readonly property bool busy: root.entry.state === "busy"
    readonly property bool failed: root.entry.state === "failed"
    readonly property bool asks: root.failed && Vpn.needsSecrets
    // A failure opens its row: the reason and the way out are there.
    onFailedChanged: if (root.failed) root.expanded = true

    contentItem: RowLayout {
        spacing: 20

        FluentIcon {
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            Layout.alignment: Qt.AlignTop
            icon: root.entry.id === "tailscale" ? "grid-dots" : "globe-shield"
            implicitSize: 18
        }
        ColumnLayout {
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            spacing: 0

            WText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.pixelSize: Looks.font.pixelSize.large
                text: root.entry.name
            }
            WText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.pixelSize: Looks.font.pixelSize.large
                color: root.failed ? Lattice.critical : Looks.colors.subfg
                visible: text.length > 0 && (root.expanded || root.entry.state !== "off")
                wrapMode: root.failed ? Text.Wrap : Text.NoWrap
                maximumLineCount: 3
                text: root.failed && Vpn.errorText.length > 0 ? Vpn.errorText : root.entry.note
            }
            WButton {
                Layout.alignment: Qt.AlignRight
                horizontalAlignment: Text.AlignHCenter
                visible: root.expanded
                checked: !root.on && !root.busy
                colBackground: Looks.colors.bg2
                colBackgroundHover: Looks.colors.bg2Hover
                colBackgroundActive: Looks.colors.bg2Active
                implicitHeight: 30
                implicitWidth: Math.max(148, contentItem.implicitWidth + 24)
                text: root.asks ? Translation.tr("Type the password") : root.busy ? Translation.tr("Cancel")
                    : root.on ? Translation.tr("Disconnect") : Translation.tr("Connect")
                onClicked: root.asks ? Vpn.askSecrets(root.entry.id) : Vpn.choose(root.entry.id)
            }
        }
    }
}
