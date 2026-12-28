pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.fx
import inir.modules.iris.prism.controls

// The drawing belongs to the heading. It shares the column's scroll and fades before the
// first control. A long title or a narrow column leaves a smaller mark on the right.
Item {
    id: root
    property string title: ""
    property string line: ""
    // Where the page lives: its caption in the sidebar.
    property string eyebrow: ""
    property string glyph: ""
    property int turn: 0
    property color tone: PrismTheme.accent
    // The machine's own fact: { say, label }, or null.
    property var fact: null
    // Home: the person stands before their name.
    property bool person: false
    // A search: words alone, no art.
    property bool plain: false
    // The page opens on a picture of its own thing: the name stands close over it and no light is drawn behind.
    property bool pictured: false
    readonly property bool lit: !root.plain && !root.pictured
    // [{ id, glyph, text }]: the page's own keys, white.
    property var actions: []
    property bool restorable: false
    // Keep the restore action legible on the page ground.
    readonly property string wayBack: PrismTheme.light || root.pictured ? "accent" : "dark"
    signal action(string id)
    signal restore()
    signal pictureAsked()

    // Tall enough for the light to be read, no taller: the page's first setting stays in the first half.
    readonly property real artHeight: root.plain ? 0
        : root.pictured ? words.implicitHeight + PrismTheme.dp(36) : Math.max(PrismTheme.dp(184), words.implicitHeight + PrismTheme.dp(64))
    readonly property bool told: root.fact !== null && String(root.fact?.say ?? "").length > 0
    // The page's keys stand under what the page is for, on the calm left: at the right they sat on the light's body
    // (Restore defaults over the art of every page), and the light moves out to the right when nothing stands there.
    readonly property bool keysUnder: root.restorable || root.actions.length > 0
    implicitHeight: root.plain ? plainWords.implicitHeight : root.artHeight

    Loader {
        id: art
        active: root.lit
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        // Leave the text and the optional right-aligned fact outside the pointer effect.
        readonly property bool compact: root.width < PrismTheme.dp(760) || name.implicitWidth > root.width * 0.46
        width: Math.max(0, Math.round(root.width * (compact ? 0.39 : 0.56)) - side.width)
        anchors.rightMargin: side.width
        height: root.height - (art.compact ? PrismTheme.dp(32) : 0)
        sourceComponent: PrismLight {
            glyph: root.person || root.glyph.length === 0 ? "circle" : root.glyph
            bare: true
            tint: root.person ? PrismTheme.accent : root.tone
            seed: 0.13 + (root.turn * 0.618034) % 1
            reach: art.compact ? 0.94 : root.person ? 1.48 : 1.02
            centre: Qt.point(art.compact ? 0.52 : 0.44, root.person ? 0.78 : 0.47)
            turn: root.person ? 2.2 : [-0.12, 0.08, -0.05, 0.13][root.turn % 4]
            way: root.person ? -42 : [-28, -12, -36, 8][root.turn % 4]
            calmLeft: 0.32
            calmFoot: root.person ? 0.38 : 0.25
        }
    }
    PrismText {
        visible: !root.plain && root.eyebrow.length > 0 && root.eyebrow !== root.title
        width: words.width
        anchors.bottom: words.top
        anchors.bottomMargin: PrismTheme.dp(6)
        text: root.eyebrow
        elide: Text.ElideRight
        color: PrismTheme.ink2
        font.pixelSize: PrismTheme.body
        font.weight: Font.DemiBold
    }
    // On the art's calm floor: the name, large, and what the page is for under it.
    Column {
        id: words
        visible: !root.plain
        anchors.bottom: root.bottom
        anchors.bottomMargin: PrismTheme.dp(8)
        width: Math.min(root.width * (!root.lit ? 1 : art.compact ? 0.67 : 0.54), root.width - (side.width > 0 ? side.width + PrismTheme.dp(24) : 0))
        spacing: PrismTheme.dp(4)
        Row {
            width: parent.width
            spacing: PrismTheme.dp(14)
            PrismAvatar {
                id: avatar
                visible: root.person
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: PrismTheme.dp(56)
                // Pointed, the picture offers a new one.
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: PrismTheme.spotScrim
                    opacity: avatarArea.containsMouse ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                    PrismGlyph {
                        anchors.centerIn: parent
                        text: "photo_camera"
                        iconSize: PrismTheme.dp(20)
                        color: PrismTheme.paper
                    }
                }
                MouseArea {
                    id: avatarArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: Translation.tr("Profile picture")
                    onClicked: root.pictureAsked()
                }
            }
            PrismText {
                id: name
                width: parent.width - (avatar.visible ? avatar.width + parent.spacing : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                font.pixelSize: PrismTheme.poster
                font.weight: Font.Bold
                font.letterSpacing: -PrismTheme.poster * 0.028
                // A narrow window or a long translation gets another line, preserving the page's type hierarchy.
                wrapMode: Text.Wrap
                maximumLineCount: undefined
                elide: Text.ElideNone
            }
        }
        PrismText {
            visible: root.line.length > 0
            width: parent.width
            text: root.line
            prose: true
        }
        Item { visible: root.keysUnder; width: 1; height: PrismTheme.dp(8) }
        Loader {
            active: root.keysUnder
            visible: active
            width: parent.width
            sourceComponent: keysRow
        }
    }
    // The machine's own fact at the right.
    Column {
        id: side
        visible: !root.plain && root.told
        anchors.right: root.right
        anchors.bottom: root.bottom
        anchors.bottomMargin: PrismTheme.dp(8)
        // The fact's words measured apart from the lines that show them: those take this column's width, so their own
        // implicit width looped back into it.
        width: visible ? Math.min(root.width * 0.4, Math.ceil(Math.max(factSayMetrics.advanceWidth, factLabelMetrics.advanceWidth)) + 1) : 0
        TextMetrics { id: factLabelMetrics; font: factLabel.font; text: factLabel.text }
        TextMetrics { id: factSayMetrics; font: factSay.font; text: factSay.text }
        spacing: PrismTheme.dp(12)
        Column {
            visible: root.told
            width: parent.width
            spacing: PrismTheme.dp(2)
            PrismText {
                id: factLabel
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: String(root.fact?.label ?? "")
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.small
            }
            PrismText {
                id: factSay
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: String(root.fact?.say ?? "")
                figures: true
                font.pixelSize: PrismTheme.dp(26)
                font.weight: Font.Bold
            }
        }
    }
    Component {
        id: keysRow
        Flow {
            spacing: PrismTheme.dp(8)
            PrismPill {
                visible: root.restorable
                tone: root.wayBack
                glyph: "restart_alt"
                text: Translation.tr("Restore defaults")
                onClicked: root.restore()
            }
            Repeater {
                model: root.actions
                delegate: PrismPill {
                    required property var modelData
                    tone: "art"
                    glyph: String(modelData.glyph ?? "")
                    text: Translation.tr(String(modelData.text ?? ""))
                    onClicked: root.action(String(modelData.id))
                }
            }
        }
    }

    // A search: what was asked, and what answers it.
    Column {
        id: plainWords
        visible: root.plain
        width: root.width
        spacing: PrismTheme.dp(4)
        PrismText {
            width: parent.width
            text: root.title
            font.pixelSize: PrismTheme.title
            font.weight: Font.Bold
            font.letterSpacing: -PrismTheme.title * 0.025
            wrapMode: Text.WordWrap
            maximumLineCount: 2
        }
        PrismText {
            width: parent.width
            visible: root.line.length > 0
            text: root.line
            prose: true
        }
    }
}
