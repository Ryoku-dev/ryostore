pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// The Designs iRiS can wear as pictures of themselves, each drawn by its own Preview: a press wears it. iRiS's two faces
// say in a line what they are; the worn one carries the solid key's check.
Item {
    id: root
    property var choices: []
    property var current
    signal picked(var value)

    readonly property real gap: PrismTheme.dp(14)
    readonly property int columns: Math.max(1, Math.min(root.choices.length, root.width >= PrismTheme.dp(640) ? 4 : 2))
    readonly property real cardWidth: Math.floor((root.width - (root.columns - 1) * root.gap) / root.columns)
    readonly property real cardHeight: Math.round(root.cardWidth * 0.6)
    // Album says a Design's name; its line comes when the picture is asked.
    readonly property bool plain: PrismTheme.tones !== null && PrismTheme.tones !== undefined
    readonly property real wordsHeight: PrismTheme.dp(12) + Math.ceil(nameMetrics.height + (root.plain ? 0 : 2 * detailMetrics.height))
    FontMetrics { id: nameMetrics; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.body }
    FontMetrics { id: detailMetrics; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.caption }
    readonly property real cardsHeight: Math.max(0, Math.ceil(root.choices.length / root.columns) * (root.cardHeight + root.wordsHeight + root.gap))
    implicitHeight: root.cardsHeight + more.height
    function step(from: int, by: int): void {
        const to = from + by
        if (to >= 0 && to < root.choices.length) cards.itemAt(to)?.forceActiveFocus()
    }

    Repeater {
        id: cards
        model: root.choices
        delegate: Item {
            id: card
            required property var modelData
            required property int index
            readonly property bool chosen: PrismModel.same(card.modelData.value, root.current)
            readonly property bool awake: press.containsMouse || card.activeFocus
            x: (card.index % root.columns) * (root.cardWidth + root.gap)
            y: Math.floor(card.index / root.columns) * (root.cardHeight + root.wordsHeight + root.gap)
            width: root.cardWidth
            height: root.cardHeight + root.wordsHeight
            function pick(): void { if (!card.chosen) root.picked(card.modelData.value) }
            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton
            Accessible.name: card.modelData.label
            Accessible.description: Translation.tr(String(card.modelData.detail ?? ""))
            Accessible.checked: card.chosen
            Accessible.onPressAction: card.pick()
            Keys.onReturnPressed: card.pick()
            Keys.onSpacePressed: card.pick()
            Keys.onLeftPressed: root.step(card.index, -1)
            Keys.onRightPressed: root.step(card.index, 1)
            Keys.onUpPressed: root.step(card.index, -root.columns)
            Keys.onDownPressed: root.step(card.index, root.columns)

            ClippingRectangle {
                id: picture
                width: parent.width
                height: root.cardHeight
                radius: PrismTheme.dp(14)
                color: PrismTheme.fillHover
                Loader {
                    id: view
                    // The picture grows a little under the pointer, inside its own edge.
                    anchors.fill: parent
                    source: String(card.modelData.preview ?? "")
                    asynchronous: true
                    scale: card.awake && !card.chosen ? 1.035 : 1 // iris-literal: a breath, not a zoom
                    Behavior on scale { NumberAnimation { duration: PrismTheme.ms(320); easing.type: Easing.OutCubic } }
                    Component.onDestruction: view.active = false
                }
                Rectangle {
                    anchors.fill: parent
                    radius: picture.radius
                    color: "transparent"
                    border.width: card.activeFocus ? 2 : 0
                    border.color: PrismTheme.ink
                }
                Rectangle {
                    anchors { right: parent.right; top: parent.top; margins: PrismTheme.dp(10) }
                    width: PrismTheme.dp(26); height: width; radius: width / 2
                    color: PrismTheme.solid
                    scale: card.chosen && !root.plain ? 1 : 0
                    visible: scale > 0
                    Behavior on scale { NumberAnimation { duration: PrismTheme.ms(260); easing.type: Easing.OutCubic } }
                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: "check"
                        iconSize: PrismTheme.dp(18)
                        color: PrismTheme.inkSolid
                    }
                }
            }
            Rectangle {
                visible: root.plain && card.chosen
                anchors.fill: picture
                anchors.margins: -PrismTheme.dp(4)
                radius: picture.radius + PrismTheme.dp(4)
                color: "transparent"
                border.width: PrismTheme.dp(2)
                border.color: PrismTheme.accent
            }
            PrismHint { say: root.plain ? Translation.tr(String(card.modelData.detail ?? "")) : ""; extraVisibleCondition: press.containsMouse }
            Column {
                y: root.cardHeight + PrismTheme.dp(8)
                width: parent.width
                PrismText {
                    width: parent.width
                    text: card.modelData.label
                    font.pixelSize: PrismTheme.body
                    horizontalAlignment: root.plain ? Text.AlignHCenter : Text.AlignLeft
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                PrismText {
                    width: parent.width
                    text: Translation.tr(String(card.modelData.detail ?? ""))
                    visible: text.length > 0 && !root.plain
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.caption
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                id: press
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.pick()
            }
        }
    }

    PrismPill {
        id: more
        y: root.cardsHeight
        tone: PrismTheme.tones ? "bare" : "quiet"
        glyph: "add"
        text: Translation.tr("More in the Hub")
        onClicked: {
            Hub.requestedKind = "design"
            GlobalStates.openSettingsAt("hub", "")
        }
    }
}
