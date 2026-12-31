pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.state

// Arranging the desktop on one output, as an album's page: the desktop is the cover, melting into a page of its picture's
// own colour (AlbumStage, IrisTone); under it are the keys, and a low row of widgets, wallpapers or saved desktops when one is
// asked for (AlbumDeck); one page of controls opens at the right (AlbumInspector). The chosen widget's ring and its
// two keys are drawn here, at true size.
PanelWindow {
    id: root

    signal gone()

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:iris-edit"
    WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen || IrisState.menusUp > 0 ? WlrKeyboardFocus.None : deck.holdsKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { left: true; right: true; top: true; bottom: true }

    readonly property string outputName: root.screen?.name ?? ""
    readonly property var card: DesktopEditStage.cardFor(root.outputName, root.width, root.height)
    readonly property bool leaving: !GlobalStates.widgetEditMode && !deck.shown
    onLeavingChanged: if (root.leaving) Qt.callLater(root.gone)

    // Only what is drawn: the desktop is worked on around it.
    mask: Region {
        item: deckHit
        Region { item: backHit }
        Region { item: handHit }
        Region { item: trackHit }
        Region { item: endHit }
        Region { item: takeHit }
        Region { item: moreHit }
        Region { item: cardHit }
    }
    component Hit: Item {
        property rect at: Qt.rect(0, 0, 0, 0)
        x: at.x
        y: at.y
        width: at.width
        height: at.height
    }
    readonly property rect nowhere: Qt.rect(0, 0, 0, 0)
    Hit { id: deckHit; at: deck.shown ? deck.body : root.nowhere }
    Hit { id: backHit; at: deck.bodies[0] ?? root.nowhere }
    Hit { id: handHit; at: deck.bodies[1] ?? root.nowhere }
    Hit { id: trackHit; at: deck.bodies[2] ?? root.nowhere }
    Hit { id: endHit; at: deck.bodies[3] ?? root.nowhere }
    Hit { id: takeHit; at: chosen.item?.takeRect ?? root.nowhere }
    Hit { id: moreHit; at: chosen.item?.moreRect ?? root.nowhere }
    Hit { id: cardHit; at: inspector.hitRect }

    // The chosen widget's ring, name and keys, and the name of the one under the pointer, over the card at true size.
    component Outfit: Loader {
        id: outfit
        property var entry: null
        readonly property Item widget: outfit.entry?.output === root.outputName ? outfit.entry.widget : null
        active: outfit.widget !== null && GlobalStates.widgetEditMode
        x: root.card.x + (outfit.widget?.x ?? 0) * root.card.s
        y: root.card.y + (outfit.widget?.y ?? 0) * root.card.s
        width: (outfit.widget?.width ?? 0) * root.card.s
        height: (outfit.widget?.height ?? 0) * root.card.s
        sourceComponent: AlbumOutfit {
            overlay: true
            widget: outfit.widget
            width: outfit.width
            height: outfit.height
            x: 0
            y: 0
            room: Qt.rect(0, 0, root.width - (inspector.shown ? inspector.body.width : 0), deck.floor)
        }
    }
    Outfit {
        entry: DesktopEditStage.pointed?.widget !== DesktopEditStage.chosen?.widget ? DesktopEditStage.pointed : null
    }
    Outfit {
        id: chosen
        entry: DesktopEditStage.chosen
    }

    // With the desktop left at full size (Settings › Widgets) nothing lays a ground under the keys and the row: they
    // bring their own, melting up into the wallpaper.
    Rectangle {
        id: ground
        readonly property real melt: 90 * IrisStyle.density
        visible: deck.shown && !DesktopEditStage.card
        width: parent.width
        height: deck.groundHeight + ground.melt
        y: parent.height - height
        opacity: Math.max(deck.warmth, deck.grow)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(IrisTone.ground, 0) }
            GradientStop { position: Math.min(1, ground.melt / Math.max(1, ground.height)); color: IrisTone.ground }
        }
    }

    // The page of controls stops over the keys, and what it stands on does not: the same ground, open on the same side,
    // goes on down to the screen's foot under them.
    Rectangle {
        visible: inspector.shown
        opacity: inspector.presence
        x: inspector.body.x
        y: inspector.body.height
        width: inspector.body.width
        height: root.height - y
        gradient: Gradient {
            orientation: Gradient.Horizontal
            // smoothstep over IrisMelt's open side.
            GradientStop { position: 0; color: Qt.alpha(IrisTone.ground, 0) }
            GradientStop { position: 0.044; color: Qt.alpha(IrisTone.ground, 0.104) }
            GradientStop { position: 0.088; color: Qt.alpha(IrisTone.ground, 0.352) }
            GradientStop { position: 0.132; color: Qt.alpha(IrisTone.ground, 0.648) }
            GradientStop { position: 0.176; color: Qt.alpha(IrisTone.ground, 0.896) }
            GradientStop { position: 0.22; color: IrisTone.ground }
        }
    }

    AlbumDeck {
        id: deck
        anchors.fill: parent
        screenData: root.screen
        ghostLayer: hand
        sideReserve: inspector.reserve
        sideWanted: inspector.wanted
        sideStepBack: () => inspector.clearSearch()
        onSideSearchAsked: inspector.focusSearch()
    }
    AlbumInspector {
        id: inspector
        anchors.fill: parent
        outputName: root.outputName
        present: deck.present
        page: deck.sidePage
        floor: deck.floor
        pictureOf: deck.pictureOf
        onClosed: {
            if (inspector.inspected) deck.closeControls()
            else deck.page = ""
        }
    }
    // What is in the hand passes over everything.
    Item { id: hand; anchors.fill: parent; z: 10 }
}
