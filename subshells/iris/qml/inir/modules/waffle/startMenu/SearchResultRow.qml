import QtQuick
import QtQuick.Layouts
import inir
import inir.modules.common
import inir.modules.waffle.looks

LButton {
    id: root

    property var entry
    readonly property int iconSize: Config.options?.waffles?.bar?.searchIconSize ?? 24
    readonly property int glyphSize: Lattice.s(Math.round(root.iconSize * 4 / 3))

    kind: "subtle"
    square: false
    readonly property string subtitle: {
        const detail = root.entry?.comment || root.entry?.genericName || ""
        return detail === root.entry?.name ? "" : detail
    }
    implicitHeight: Math.max(Lattice.s(root.subtitle ? 56 : 48), Math.max(root.glyphSize, words.implicitHeight) + Lattice.space3)
    Accessible.role: Accessible.ListItem
    Accessible.description: root.subtitle
    Accessible.name: root.entry?.name ?? ""
    onClicked: root.execute()

    function execute(): void {
        GlobalStates.searchOpen = false
        root.entry?.execute?.()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Lattice.space4
        anchors.rightMargin: Lattice.space4
        spacing: Lattice.space4

        SearchEntryIcon {
            entry: root.entry
            iconSize: root.glyphSize
        }

        ColumnLayout {
            id: words
            Layout.fillWidth: true
            spacing: 0

            LText {
                Layout.fillWidth: true
                text: root.entry?.name ?? ""
                kind: "body"
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            LText {
                Layout.fillWidth: true
                visible: root.subtitle.length > 0
                text: root.subtitle
                kind: "caption"
                color: Lattice.textSecondary
            }
        }
    }
}
