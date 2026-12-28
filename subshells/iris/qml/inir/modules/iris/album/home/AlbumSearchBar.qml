import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// Where Home listens: one line that always has the keys, so opening it and typing is the whole of launching something.
FocusScope {
    id: root

    required property var search
    readonly property real d: IrisStyle.density
    readonly property alias input: input
    // The arrows with nothing typed walk the page instead.
    signal walked()

    height: Math.round(44 * root.d)
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: hand.containsMouse || LauncherSearch.query.length > 0 ? IrisTone.ink : IrisTone.ink3
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
    }

    readonly property var modes: {
        const prefix = Config.options?.search?.prefix ?? ({})
        return [
            { key: prefix.clipboard ?? ";", label: Translation.tr("Clipboard"), glyph: "content_paste" },
            { key: prefix.math ?? "=", label: Translation.tr("Calculator"), glyph: "calculate" },
            { key: prefix.action ?? "/", label: Translation.tr("Actions"), glyph: "bolt" },
            { key: prefix.emojis ?? ":", label: Translation.tr("Emoji"), glyph: "mood" },
            { key: prefix.webSearch ?? "?", label: Translation.tr("Web"), glyph: "travel_explore" },
            { key: prefix.shellCommand ?? "$", label: Translation.tr("Command"), glyph: "terminal" }
        ]
    }
    readonly property var mode: root.modes.find(m => String(m.key).length > 0 && LauncherSearch.query.startsWith(m.key)) ?? null

    MouseArea { id: hand; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.IBeamCursor; onClicked: input.forceActiveFocus() }
    MaterialSymbol {
        id: glass
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.mode?.glyph ?? "search"
        fill: root.mode ? 1 : 0
        iconSize: Math.round(20 * root.d)
        color: root.mode ? IrisTone.ink : IrisTone.ink2
    }
    TextInput {
        id: input
        anchors.left: glass.right
        anchors.leftMargin: Math.round(12 * root.d)
        anchors.right: side.left
        anchors.rightMargin: Math.round(8 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        cursorDelegate: TextCursor { accent: IrisTone.spark }
        text: LauncherSearch.query
        color: IrisTone.ink
        selectionColor: IrisTone.voice
        selectedTextColor: IrisTone.voiceInk
        font.family: IrisStyle.fontRead
        font.pixelSize: IrisStyle.typeHeadline
        font.weight: IrisStyle.weight(Font.Medium)
        clip: true
        focus: true
        Accessible.name: Translation.tr("Search")
        onTextChanged: if (LauncherSearch.query !== text) LauncherSearch.query = text
        Keys.onPressed: event => {
            if (input.text.length > 0) { root.search.handleKey(event); return }
            if ([Qt.Key_Down, Qt.Key_Tab].includes(event.key)) { root.walked(); event.accepted = true }
        }
        IrisText {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text.length === 0 && !input.inputMethodComposing
            width: parent.width
            elide: Text.ElideRight
            text: Translation.tr("Apps, settings, actions…")
            color: IrisTone.ink3
            font.family: input.font.family
            font.pixelSize: input.font.pixelSize
            font.weight: input.font.weight
        }
    }
    Row {
        id: side
        anchors.right: parent.right
        anchors.rightMargin: 0
        anchors.verticalCenter: parent.verticalCenter
        AlbumWords {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.mode !== null
            rightPadding: Math.round(8 * root.d)
            text: root.mode?.label ?? ""
            color: IrisTone.ink
        }
        AlbumMark {
            visible: input.text.length > 0
            glyph: "close"
            label: Translation.tr("Clear")
            size: Math.round(19 * root.d)
            ink: IrisTone.ink2
            activeFocusOnTab: false
            onClicked: { LauncherSearch.query = ""; input.forceActiveFocus() }
        }
    }
}
