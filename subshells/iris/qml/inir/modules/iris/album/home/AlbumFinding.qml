import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// One thing Home found: what it is, its name with the letters that matched in full ink, and a word about it.
Item {
    id: root

    required property var entry
    required property var search
    property bool chosen: false
    property bool lead: false
    readonly property real d: IrisStyle.density
    readonly property bool clip: root.search.clipboardMode
    readonly property bool clipImage: root.clip && Cliphist.entryIsImage(String(root.entry?.rawValue ?? ""))
    readonly property bool sum: root.entry?.type === Translation.tr("Math")
    readonly property bool switches: typeof root.entry?.isOn === "function"
    signal taken()
    signal dropped()

    Accessible.role: Accessible.Button
    Accessible.name: root.entry?.name ?? ""
    Accessible.onPressAction: root.taken()

    Item {
        id: art
        x: Math.round(14 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round((root.lead ? 48 : 38) * root.d)
        height: width
        readonly property bool app: root.entry?.iconType === LauncherSearchResult.IconType.System
        readonly property bool letter: root.entry?.iconType === LauncherSearchResult.IconType.Text
        Loader {
            anchors.fill: parent
            active: !root.clip && art.app
            sourceComponent: AlbumAppIcon { icon: root.entry?.iconName ?? ""; name: root.entry?.name ?? ""; size: art.width }
        }
        IrisText {
            anchors.centerIn: parent
            visible: !root.clip && art.letter
            text: root.entry?.iconName ?? ""
            font.pixelSize: Math.round(art.width * 0.74)
        }
        Rectangle {
            anchors.fill: parent
            visible: !root.clipImage && (root.clip || !art.app && !art.letter)
            radius: Math.round(width * 0.24)
            color: root.chosen ? IrisTone.veilHover : IrisTone.veil
            MaterialSymbol {
                anchors.centerIn: parent
                text: root.clip ? root.search.clipMark(String(root.entry?.name ?? "")).glyph : root.entry?.iconName || "search"
                fill: 1
                iconSize: Math.round(art.width * 0.54)
                color: IrisTone.ink
            }
        }
        Loader {
            anchors.centerIn: parent
            active: root.clipImage
            sourceComponent: CliphistImage {
                entry: String(root.entry?.rawValue ?? "")
                maxWidth: art.width
                maxHeight: art.height
                color: "transparent"
                radius: IrisStyle.radiusChip
            }
        }
    }
    Column {
        x: art.x + art.width + Math.round(14 * root.d)
        width: root.width - x - side.width - Math.round(24 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(2 * root.d)
        IrisText {
            width: parent.width
            readonly property bool code: root.entry?.fontType === LauncherSearchResult.FontType.Monospace
            readonly property bool marked: !root.clip && !root.sum && !code
            textFormat: marked ? Text.StyledText : Text.PlainText
            text: root.clipImage ? Translation.tr("Image") : marked ? root.search.emphasised(String(root.entry?.name ?? ""), IrisTone.ink2) : String(root.entry?.name ?? "")
            elide: Text.ElideRight
            maximumLineCount: 1
            color: IrisTone.ink
            font.family: code ? Appearance.font.family.monospace : root.sum ? IrisStyle.fontNumbers : IrisStyle.fontRead
            font.pixelSize: root.sum ? IrisStyle.typeTitleL : root.lead ? IrisStyle.typeTitle : IrisStyle.typeHeadline
            font.weight: IrisStyle.weight(root.lead ? Font.DemiBold : Font.Medium)
        }
        IrisText {
            width: parent.width
            visible: text.length > 0 && !root.clip
            text: root.sum ? root.search.settled : String(root.entry?.comment || root.entry?.genericName || "")
            elide: Text.ElideRight
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
    }
    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // A row that slid under a still pointer is not a choice.
        onPositionChanged: event => { if (root.search.armPointerSelection(hand, event)) root.search.selectedIndex = root.entry.resultIndex }
        onClicked: root.taken()
    }
    Row {
        id: side
        anchors.right: parent.right
        anchors.rightMargin: Math.round(14 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(8 * root.d)
        AlbumMark {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.clip && root.chosen
            glyph: "delete"
            label: Translation.tr("Delete from history")
            size: Math.round(18 * root.d)
            ink: IrisTone.ink
            activeFocusOnTab: false
            onClicked: root.dropped()
        }
        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            visible: Boolean(root.entry?.pick) && root.switches && root.entry.isOn()
            text: "check"
            iconSize: Math.round(20 * root.d)
            color: IrisTone.ink
        }
        IrisSwitch {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.switches && !root.entry?.pick
            on: visible && root.entry.isOn()
            name: String(root.entry?.name ?? "")
            onToggled: root.taken()
        }
        IrisText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.chosen && !root.switches && text.length > 0
            text: String(root.entry?.verb ?? "")
            color: IrisTone.ink2
            font.pixelSize: IrisStyle.typeMeta
        }
        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.chosen && !root.switches
            text: "keyboard_return"
            iconSize: Math.round(18 * root.d)
            color: IrisTone.ink2
        }
    }
}
