pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.settings

MouseArea {
    id: card

    required property var theme
    property var screen: GlobalStates.focusedScreen
    property bool settingsHistory: false
    property var wearer: null
    property bool shareable: true
    /// Values drawn over the theme's own (IrisThemes.swatch): the welcome draws every theme on the arrangement chosen.
    property var over: null
    signal shareRequested()

    readonly property real d: IrisStyle.density
    readonly property var look: IrisThemes.swatch(card.theme, card.over)
    readonly property bool current: IrisThemes.activeId === card.theme.id
    readonly property bool mine: Boolean(card.theme.user)
    readonly property real s: Math.max(0.35, Math.min(1.45, card.look.shape))
    // The miniature wears the proposed look. Its caption stays on the current material.
    readonly property color ink: IrisStyle.text
    readonly property color ground: IrisStyle.light
        ? ColorUtils.mix(IrisStyle.frost, IrisStyle.surfaceOpaque, 0.7) : IrisStyle.surfaceHighOpaque
    readonly property color mark: ColorUtils.ensureReadable(IrisStyle.accent, card.ground, 3)
    readonly property bool wide: card.width > card.height * 2.4
    readonly property real inset: Math.round(7 * card.d)
    readonly property real words: card.width - 2 * card.pad - (card.wide ? stage.width + card.inset : 0)
    readonly property real pad: Math.round(Math.max(13 * card.d, Math.min(20, card.height * 0.1)))

    implicitHeight: Math.round(Math.max(150 * card.d, width * 0.8))
    hoverEnabled: true
    activeFocusOnTab: true
    cursorShape: Qt.PointingHandCursor
    Accessible.role: Accessible.Button
    Accessible.name: card.theme.name
    onClicked: card.wear()
    Keys.onReturnPressed: card.wear()
    Keys.onSpacePressed: card.wear()

    function wear(): void {
        if (card.wearer) card.wearer(card.theme)
        else if (card.settingsHistory) IrisOptions.wearTheme(card.theme)
        else IrisEditHistory.applyTheme(card.theme)
    }

    ClippingRectangle {
        id: plate
        anchors.fill: parent
        radius: Math.round(18 * card.d)
        color: ColorUtils.mix(card.current ? card.mark : card.ink, card.ground,
            card.pressed ? 0.15 : card.containsMouse ? 0.10 : card.current ? 0.06 : 0)
        Behavior on color { enabled: !Recolour.moving && (IrisStyle.motionEnabled); ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }

        IrisThemeStage {
            id: stage
            anchors { right: parent.right; bottom: parent.bottom; margins: card.inset }
            width: card.wide ? Math.round(Math.min(height * 1.78, plate.width * 0.62)) : parent.width - 2 * card.inset
            height: card.wide ? parent.height - 2 * card.inset : Math.max(0, parent.height - card.inset - (facts.y + facts.height + Math.round(8 * card.d)))
            look: card.look
            screen: card.screen
            radius: Math.max(4, plate.radius - card.inset)
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: plate.radius + 3
        color: "transparent"
        border.width: 2
        border.color: IrisStyle.accent
        visible: card.activeFocus
    }

    Text {
        id: name
        x: card.pad
        y: card.pad - Math.round(2 * card.d)
        width: card.words - (card.wide ? 0 : tools.visible ? tools.width : 24 * card.d)
        text: card.theme.name
        color: card.ink
        font.family: card.look.titleFont
        font.pixelSize: Math.round(card.wide ? Math.min(32, card.height * 0.16) : Math.max(16 * card.d, Math.min(23, card.height * 0.115)))
        font.weight: Font.DemiBold
        elide: Text.ElideRight
    }
    Text {
        id: facts
        anchors.left: name.left
        anchors.top: name.bottom
        anchors.topMargin: Math.round(2 * card.d)
        width: card.words
        text: [card.look.glass ? Translation.tr("Glass") : Translation.tr("Solid"),
            card.s < 0.75 ? Translation.tr("Sharp") : card.s > 1.15 ? Translation.tr("Round") : Translation.tr("Soft"),
            String(card.look.titleFont).split(",")[0].replace(/ (Nerd Font( Mono| Propo)?|NF|NFM|NFP)$/, "")].join(" · ")
            + (card.mine && card.theme.author ? " · " + Translation.tr("by %1").arg(card.theme.author) : "")
        color: IrisStyle.textSecondary
        font.family: IrisStyle.fontMain
        font.pixelSize: IrisStyle.typeFootnote
        elide: Text.ElideRight
    }

    Row {
        visible: card.wide
        x: card.pad
        anchors.bottom: parent.bottom
        anchors.bottomMargin: card.pad
        spacing: Math.round(4 * card.d)
        Repeater {
            model: [card.look.accent, card.look.highlight, Qt.alpha(card.ink, 0.42)]
            Rectangle {
                required property color modelData
                width: Math.round(16 * card.d)
                height: width
                radius: Math.min(width / 2, Math.round(6 * card.d * card.s))
                color: modelData
            }
        }
    }

    MaterialSymbol {
        x: card.wide ? card.pad + card.words - width : parent.width - width - card.pad
        anchors.verticalCenter: name.verticalCenter
        visible: card.current && !tools.visible
        text: "check"
        iconSize: Math.round(18 * card.d)
        color: card.mark
    }
    Row {
        id: tools
        x: card.wide ? card.pad + card.words - width : parent.width - width - Math.round(6 * card.d)
        y: card.wide ? parent.height - height - card.pad + Math.round(6 * card.d) : Math.round(name.y + (name.height - height) / 2)
        spacing: Math.round(2 * card.d)
        visible: card.shareable && card.containsMouse
        IrisIconButton { materialIcon: "ios_share"; Accessible.name: Translation.tr("Copy to share"); onClicked: card.shareRequested() }
        IrisIconButton { visible: card.mine; materialIcon: "delete"; Accessible.name: Translation.tr("Delete"); onClicked: card.settingsHistory ? IrisOptions.dropTheme(card.theme) : IrisThemes.remove(card.theme.id) }
    }
}
