pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import inir.services
import inir.modules.iris.settings
import inir.modules.iris.edit
import inir.modules.iris.prism.core

// Every look drawn as the desktop it gives, two lines of them at rest and all of them a press away. Pointing one tries it
// on in the page's own stage (PrismStudio); a press wears it.
Column {
    id: root
    readonly property real gap: PrismTheme.dp(12)
    readonly property int across: Math.max(2, Math.min(5, Math.floor((root.width + root.gap) / (PrismTheme.dp(196) + root.gap))))
    readonly property real cardWidth: Math.floor((root.width - root.gap * (root.across - 1)) / root.across)
    readonly property int few: root.across * 2
    property bool open: false
    // A look is tried once the pointer moves over it, not when the grid grows under a pointer at rest.
    property bool pointed: false
    property point restedAt
    onOpenChanged: {
        root.restedAt = pointer.point.scenePosition
        root.pointed = false
    }
    HoverHandler {
        id: pointer
        onPointChanged: {
            const at = pointer.point.scenePosition
            if (!root.pointed && Math.abs(at.x - root.restedAt.x) + Math.abs(at.y - root.restedAt.y) > 3) root.pointed = true
        }
    }
    readonly property var shown: {
        const all = IrisThemes.all
        if (root.open || all.length <= root.few) return all
        // The worn one is always in sight.
        const first = all.slice(0, root.few)
        return !IrisThemes.active || first.includes(IrisThemes.active) ? first : first.slice(0, -1).concat([IrisThemes.active])
    }
    spacing: PrismTheme.dp(14)
    Component.onDestruction: PrismState.triedLook = null

    Grid {
        columns: root.across
        spacing: root.gap
        Repeater {
            id: cards
            model: ScriptModel { objectProp: "id"; values: root.shown }
            delegate: IrisThemeCard {
                id: card
                required property var modelData
                required property int index
                width: root.cardWidth
                height: Math.round(root.cardWidth * 0.82)
                theme: card.modelData
                settingsHistory: true
                readonly property bool tried: (root.pointed && card.containsMouse) || card.activeFocus
                onTriedChanged: {
                    if (card.tried) PrismState.triedLook = card.modelData
                    else if (PrismState.triedLook === card.modelData) PrismState.triedLook = null
                }
                onShareRequested: Quickshell.clipboardText = IrisThemes.exportText(card.modelData)
                Keys.onLeftPressed: cards.itemAt(card.index - 1)?.forceActiveFocus()
                Keys.onRightPressed: cards.itemAt(card.index + 1)?.forceActiveFocus()
                Keys.onUpPressed: event => {
                    const up = cards.itemAt(card.index - root.across)
                    if (up) up.forceActiveFocus()
                    else event.accepted = false
                }
                Keys.onDownPressed: event => {
                    const down = cards.itemAt(card.index + root.across)
                    if (down) down.forceActiveFocus()
                    else event.accepted = false
                }
            }
        }
    }
    PrismPill {
        visible: IrisThemes.all.length > root.few
        tone: PrismTheme.tones ? "bare" : "quiet"
        glyph: root.open ? "expand_less" : "expand_more"
        text: root.open ? Translation.tr("Show fewer") : Translation.tr("All %1 looks").arg(IrisThemes.all.length)
        onClicked: root.open = !root.open
    }
}
