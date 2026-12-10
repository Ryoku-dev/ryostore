import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services
import shell.modules.stage.frame
import stage
import "lib/strings.js" as Strings
// Not in the repo folder: dev/dock-local.sh copies the repo's styles/ here when
// it packs the dock, so the styles keep one source.
import "styles"
import "styles/i18n.js" as Translate

// Yu Dock: one plank on a screen edge, flush with it or floating off it, that
// wears the active yu-panda style (Oriental Brutalismo, Galdr or Shizuka) and
// changes with it, live. While something plays and the setting is on, a music
// pill stands beside the plank and opens a card on hover.
Item {
    id: root

    // ── the dock host's contract ────────────────────────────────────────
    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false

    // ── the settings every dock shares (Edit desktop -> Dock) ───────────
    readonly property string edge: Dock.resolvedEdge()
    readonly property bool horizontal: root.edge === "top" || root.edge === "bottom"
    readonly property real wantedSize: Number(Dock.cfg("size", 44))
    readonly property bool autohide: Dock.cfg("autohide", true)
    readonly property bool magnify: Dock.cfg("magnify", true)
    readonly property var pins: Dock.pinnedOrStarter()
    // Pinned apps, then running ones. The list changes only when its content
    // does, so tiles survive focus changes.
    readonly property string appKey: Dock.resolve(root.pins).join("\n")
    readonly property var apps: root.appKey === "" ? [] : root.appKey.split("\n")

    readonly property string screenName: root.screen ? root.screen.name : ""
    readonly property real screenWidth: root.screen?.width ?? 1920
    readonly property real screenHeight: root.screen?.height ?? 1080

    // ── the dock's own setting (~/.config/yu-panda/dock.json) ───────────
    Prefs { id: prefs }

    // the now-playing pill: switched on, and something playing
    readonly property bool musicOn: prefs.media && MediaSource.present
    Track { id: song }

    Look {
        id: skinLook
        style: YuStyle.current
        game: Calm.game
        edge: root.edge
        floating: prefs.floating
        sideDecor: prefs.decor
        hasMedia: root.musicOn
        launcherButton: prefs.launcherButton
        tallest: root.screenHeight
        wantedSize: root.wantedSize
        // leave the ends of the edge free, more of it on a side edge for bars
        room: root.horizontal ? root.screenWidth * 0.96 : root.screenHeight * 0.88
        appCount: root.apps.length
    }

    // The plank's thickness, its gap from the edge, and the two together.
    readonly property real depth: skinLook.depth
    readonly property real edgeGap: skinLook.edgeGap
    readonly property real extent: skinLook.extent
    // Click-through room beyond the plank for magnified icons and the name tag,
    // and, with the music setting on, for the music card. It follows the setting,
    // not the music, so the window does not resize when a song starts.
    readonly property real headroom: Math.max(root.horizontal
        ? Math.round(skinLook.iconSize * 0.3) + skinLook.px(56) : 248,
        !prefs.media ? 0 : skinLook.cardGap + 8
            + (root.horizontal ? skinLook.cardHeight : skinLook.cardWidth))
    // What a hidden plank leaves on the edge, and how far in the edge strip
    // listens. It spans a floating plank's gap, so the pointer can cross it.
    readonly property real sliver: 3
    readonly property real reach: Math.max(6, root.edgeGap)

    readonly property bool fullscreen: Wm.outputHasFullscreen(root.screenName)
    readonly property bool menuHere: Dock.menuOpen && Dock.menuScreen === root.screenName
    // The user's chosen launcher on this monitor: the same flag the shell's own
    // launcher shortcut flips (ShellState), so it opens whichever is selected.
    function openLauncher() {
        if (root.stageEditing)
            return;
        const state = ShellState.forScreen(root.screen);
        if (state)
            state.launcherOpen = !state.launcherOpen;
    }

    // ── the pointer ─────────────────────────────────────────────────────
    // On any part of the dock: plank, pill, card or the strips between.
    readonly property bool pointerOn: plank.hovered || peekHover.hovered || pill.hovered
        || pillPeekHover.hovered || card.hovered || bridgeHover.hovered || card.dragging
    // The same, held a moment while music is on, so the pointer can cross the gap
    // between plank and pill without a hidden dock leaving.
    property bool held: false
    onPointerOnChanged: {
        if (root.pointerOn) {
            linger.stop();
            root.held = true;
        } else if (root.musicOn) {
            linger.restart();
        } else {
            root.held = false;
        }
    }
    Timer {
        id: linger
        interval: 320
        onTriggered: root.held = false
    }

    // ── the music card: opens on the pill, stays while the pointer is on
    // pill, card or the bridge between them, and closes shortly after ────
    readonly property bool cardAllowed: root.musicOn && root.surfaceVisible && !root.stageEditing
    readonly property bool cardAsked: root.cardAllowed
        && (pill.hovered || card.hovered || bridgeHover.hovered || card.dragging)
    property bool cardOpen: false
    onCardAskedChanged: {
        if (root.cardAsked) {
            cardClose.stop();
            if (!root.cardOpen)
                cardWait.restart();
        } else {
            cardWait.stop();
            if (root.cardOpen)
                cardClose.restart();
        }
    }
    onCardAllowedChanged: {
        if (!root.cardAllowed) {
            cardWait.stop();
            cardClose.stop();
            root.cardOpen = false;
        }
    }
    Timer {
        id: cardWait
        interval: 140
        onTriggered: root.cardOpen = root.cardAsked
    }
    Timer {
        id: cardClose
        interval: 280
        onTriggered: root.cardOpen = false
    }

    readonly property bool revealed: {
        if (root.stageEditing)
            return true;
        // Stand aside for a full-screen window unless the pointer is on the dock.
        if (root.fullscreen)
            return root.held || root.cardOpen;
        return !root.autohide || !Dock.anyFocused || root.held || root.cardOpen || root.menuHere;
    }
    // Out of sight altogether, not just tucked into its sliver.
    readonly property bool gone: root.fullscreen && !root.revealed

    function playReveal() {
        plank.playReveal();
        pill.playReveal();
    }
    onRevealedChanged: if (root.revealed && !root.stageEditing) root.playReveal()
    readonly property string styleId: YuStyle.currentId
    onStyleIdChanged: Qt.callLater(root.playReveal)

    width: 0
    height: 0

    // The edge this dock holds while the Stage Editor frames its monitor, so
    // the editor's desktop icons keep clear of it.
    function publishInset() {
        GlobalStates.setDockInset(root.screenName, root.stageEditing ? root.edge : "", root.extent);
    }
    onStageEditingChanged: root.publishInset()
    onEdgeChanged: root.publishInset()
    onExtentChanged: root.publishInset()
    Component.onCompleted: {
        root.publishInset();
        Qt.callLater(plank.playReveal);
    }
    Component.onDestruction: GlobalStates.setDockInset(root.screenName, "", 0)

    PanelWindow {
        id: window

        screen: root.screen
        visible: root.surfaceVisible
        color: "transparent"
        WlrLayershell.namespace: "ryoku-dock-yu"
        // Above the lifted desktop while the Stage Editor shows it.
        WlrLayershell.layer: root.stageEditing ? WlrLayer.Overlay : WlrLayer.Top
        exclusionMode: ExclusionMode.Normal
        // A dock that stays put keeps windows clear of it; one that hides floats.
        exclusiveZone: root.autohide ? 0 : root.extent
        anchors {
            left: root.horizontal || root.edge === "left"
            right: root.horizontal || root.edge === "right"
            top: !root.horizontal || root.edge === "top"
            bottom: !root.horizontal || root.edge === "bottom"
        }
        implicitHeight: root.horizontal ? frame.extent : 0
        implicitWidth: root.horizontal ? 0 : frame.extent

        // Only the plank, the pill, an open card with the bridge to it and, when
        // the dock hides automatically, the strips at the edge take input;
        // everything else, the gap between plank and pill included, stays
        // click-through. The strips stay while the dock slides in, so the pointer
        // is never dropped midway.
        function maskFor(item, on) {
            return on ? frame.maskRect(item.x, item.y, item.width, item.height) : Qt.rect(0, 0, 0, 0);
        }
        readonly property rect plankRect: window.maskFor(plank, !root.gone)
        readonly property rect peekRect: window.maskFor(peek, !root.gone && root.autohide)
        readonly property rect pillRect: window.maskFor(pill, !root.gone && root.musicOn)
        readonly property rect pillPeekRect: window.maskFor(pillPeek, !root.gone && root.autohide && root.musicOn)
        readonly property rect cardRect: window.maskFor(card, root.cardOpen)
        readonly property rect bridgeRect: window.maskFor(bridge, root.cardOpen)
        component Hit: Region {
            required property rect area
            x: Math.round(area.x)
            y: Math.round(area.y)
            width: Math.round(area.width)
            height: Math.round(area.height)
        }
        mask: Region {
            Hit { area: window.plankRect }
            Hit { area: window.peekRect }
            Hit { area: window.pillRect }
            Hit { area: window.pillPeekRect }
            Hit { area: window.cardRect }
            Hit { area: window.bridgeRect }
        }

        // Draws the dock with the desktop when the Stage Editor shrinks this
        // monitor into its card.
        StageFramedLayer {
            id: frame
            screenName: root.screenName
            edge: root.edge
            restThickness: root.extent + root.headroom
            screenWidth: root.screenWidth
            screenHeight: root.screenHeight
            originX: window.anchors.left ? 0 : screenWidth - window.width
            originY: window.anchors.top ? 0 : screenHeight - window.height

            // Where plank and pill stand along the edge. The plank is centred and
            // the pill sits after it: to the right, or below on a side edge. Short
            // of room, the pill's words narrow first, then the plank moves back by
            // what is still missing.
            QtObject {
                id: place
                readonly property real along: root.horizontal ? frame.rest.width : frame.rest.height
                readonly property real margin: 8
                // half the edge, less the margin
                readonly property real half: place.along / 2 - place.margin
                readonly property real plankHalf: plank.length / 2
                readonly property real text: Math.round(Math.max(skinLook.pillTextMin,
                    Math.min(skinLook.pillTextMax,
                        place.half - place.plankHalf - skinLook.pillGap - skinLook.pillFixed)))
                readonly property real missing: place.along <= 0 ? 0 : Math.max(0, Math.ceil(Math.min(
                    place.half - place.plankHalf,
                    place.plankHalf + skinLook.pillGap + skinLook.pillFixed + place.text - place.half)))
                // 0 without the pill, 1 beside it: the plank glides between
                property real beside: root.musicOn ? 1 : 0
                Behavior on beside {
                    NumberAnimation { duration: skinLook.slideMs * 2; easing.type: Easing.OutCubic }
                }
                readonly property real shift: Math.round(place.missing * place.beside)
            }

            Plank {
                id: plank

                look: skinLook
                edge: root.edge
                apps: root.apps
                pins: root.pins
                screenName: root.screenName
                magnify: root.magnify
                buttonName: Translate.tr(Strings.CATALOG, I18n.lang, "Applications")
                onLauncherAsked: root.openLauncher()

                // At rest it is flush with the edge, or the gap off it. Hidden,
                // it slides off and leaves its sliver on the edge; for a
                // full-screen window it leaves nothing.
                readonly property real away: root.revealed ? 0
                    : root.gone ? root.extent + 2 : root.extent - root.sliver
                // Distance moved off the edge, animated on its own so a change
                // of edge or length never glides across the screen.
                property real offset: away
                Behavior on offset {
                    NumberAnimation { duration: skinLook.slideMs; easing.type: skinLook.appearCurve }
                }
                // distance of the plank from its edge, negative once off it
                readonly property real inset: root.edgeGap - offset
                x: root.horizontal ? Math.round((parent.width - width) / 2) - place.shift
                    : root.edge === "left" ? inset : parent.width - width - inset
                y: !root.horizontal ? Math.round((parent.height - height) / 2) - place.shift
                    : root.edge === "top" ? inset : parent.height - height - inset
            }

            // The music pill: its own surface after the plank, as far off the edge.
            NowPlaying {
                id: pill

                look: skinLook
                edge: root.edge
                track: song
                textLength: place.text
                on: root.musicOn
                live: root.revealed && root.surfaceVisible && !root.stageEditing
                x: root.horizontal ? plank.x + plank.width + skinLook.pillGap : plank.x
                y: !root.horizontal ? plank.y + plank.height + skinLook.pillGap : plank.y
            }

            NameTag {
                id: nameTag

                look: skinLook
                edge: root.edge
                name: root.revealed ? plank.hoverName : ""

                // clear of a magnified icon
                readonly property real off: skinLook.px(8)
                    + (root.magnify ? Math.max(0, Math.round(skinLook.iconSize * skinLook.magnifyBy) - skinLook.pad) : 0)
                function within(v, size, limit) { return Math.round(Math.max(4, Math.min(limit - size - 4, v))); }
                x: root.horizontal ? within(plank.x + plank.hoverAlong - width / 2, width, parent.width)
                    : root.edge === "left" ? plank.x + plank.width + off : plank.x - width - off
                y: !root.horizontal ? within(plank.y + plank.hoverAlong - height / 2, height, parent.height)
                    : root.edge === "top" ? plank.y + plank.height + off : plank.y - height - off
            }

            // The card stands off the pill, centred on it and kept on screen.
            MusicCard {
                id: card

                look: skinLook
                edge: root.edge
                track: song
                open: root.cardOpen

                readonly property real off: skinLook.cardGap
                function within(v, size, limit) { return Math.round(Math.max(8, Math.min(limit - size - 8, v))); }
                x: root.horizontal ? within(pill.x + pill.width / 2 - width / 2, width, parent.width)
                    : root.edge === "left" ? pill.x + pill.width + off : pill.x - width - off
                y: !root.horizontal ? within(pill.y + pill.height / 2 - height / 2, height, parent.height)
                    : root.edge === "top" ? pill.y + pill.height + off : pill.y - height - off
            }

            // The way from the pill to the card, across the space between them.
            Item {
                id: bridge
                readonly property real from: root.horizontal ? Math.max(pill.x, card.x) : Math.max(pill.y, card.y)
                readonly property real span: Math.max(0, (root.horizontal
                    ? Math.min(pill.x + pill.width, card.x + card.width)
                    : Math.min(pill.y + pill.height, card.y + card.height)) - bridge.from)
                visible: root.cardOpen
                x: root.horizontal ? bridge.from : root.edge === "left" ? pill.x + pill.width : card.x + card.width
                y: !root.horizontal ? bridge.from : root.edge === "top" ? pill.y + pill.height : card.y + card.height
                width: root.horizontal ? bridge.span : skinLook.cardGap
                height: root.horizontal ? skinLook.cardGap : bridge.span
                HoverHandler { id: bridgeHover }
            }

            // The strips at the very edge that bring a hidden dock back, one under
            // the plank and one under the pill.
            Item {
                id: peek
                x: root.horizontal ? plank.x : root.edge === "left" ? 0 : parent.width - root.reach
                y: !root.horizontal ? plank.y : root.edge === "top" ? 0 : parent.height - root.reach
                width: root.horizontal ? plank.width : root.reach
                height: root.horizontal ? root.reach : plank.height
                HoverHandler { id: peekHover }
            }
            Item {
                id: pillPeek
                visible: root.musicOn
                x: root.horizontal ? pill.x : peek.x
                y: !root.horizontal ? pill.y : peek.y
                width: root.horizontal ? pill.width : root.reach
                height: root.horizontal ? root.reach : pill.height
                HoverHandler { id: pillPeekHover }
            }
        }
    }
}
