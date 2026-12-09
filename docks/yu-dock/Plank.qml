import QtQuick
import QtQuick.Shapes
import shell.services
import "lib/shapes.js" as Shapes

// The plank: the styled body, the optional launcher button and one tile per app
// between its two decorated ends, and the entrance of the style (cut wipe, facet reveal, slow settle).
Item {
    id: plank

    required property var look
    required property string edge
    required property var apps
    required property var pins
    required property string screenName
    property bool magnify: true
    // what the launcher button's name tag says
    property string buttonName: ""
    signal launcherAsked()

    readonly property bool horizontal: plank.look.horizontal
    // where the first app starts
    readonly property real appsAt: plank.look.lead + plank.look.buttonSpace
    readonly property real length: plank.appsAt + plank.apps.length * plank.look.slot + plank.look.tail
    readonly property bool hovered: pointer.hovered
    // The app under the pointer, -1 for none: it magnifies and shows its tag.
    property int hoverIndex: -1
    // The pointer is on the launcher button, which is no app: nothing magnifies.
    readonly property bool buttonHovered: button.item !== null && button.item.hovered
    readonly property string hoverName: {
        if (plank.buttonHovered)
            return plank.buttonName;
        if (plank.hoverIndex < 0 || plank.hoverIndex >= plank.apps.length)
            return "";
        const id = plank.apps[plank.hoverIndex];
        const entry = Dock.entryFor(id);
        return entry && entry.name ? entry.name : id;
    }
    // Centre of the hovered tile or button, measured along the plank.
    readonly property real hoverAlong: plank.buttonHovered ? plank.look.lead + 0.5 * plank.look.slot
        : plank.appsAt + (Math.max(0, plank.hoverIndex) + 0.5) * plank.look.slot

    width: plank.horizontal ? plank.length : plank.look.depth
    height: plank.horizontal ? plank.look.depth : plank.length

    // ── entrance ────────────────────────────────────────────────────────
    property real reveal: 1
    property real sweep: 1

    function playReveal() {
        entrance.stop();
        light.stop();
        plank.sweep = 1;
        if (plank.look.appearMs <= 0) {
            plank.reveal = 1;
            return;
        }
        plank.reveal = 0;
        entrance.start();
        if (plank.look.facet)
            light.start();
    }

    NumberAnimation {
        id: entrance
        target: plank
        property: "reveal"
        from: 0
        to: 1
        duration: plank.look.appearMs
        easing.type: plank.look.appearCurve
    }
    SequentialAnimation {
        id: light
        PauseAnimation { duration: Math.round(plank.look.appearMs * 0.6) }
        NumberAnimation {
            target: plank
            property: "sweep"
            from: 0
            to: 1
            duration: Math.max(1, plank.look.sweepMs)
            easing.type: Easing.InOutCubic
        }
    }

    HoverHandler {
        id: pointer
        onHoveredChanged: if (!pointer.hovered) plank.hoverIndex = -1
    }

    // "cut": a straight edge uncovers the plank from its lead end. The window
    // only clips while the wipe runs, so magnified icons are never cut off.
    Item {
        id: wipe
        readonly property bool running: plank.look.cut && plank.reveal < 1
        clip: wipe.running
        width: wipe.running && plank.horizontal ? plank.width * plank.reveal : plank.width
        height: wipe.running && !plank.horizontal ? plank.height * plank.reveal : plank.height

        Item {
            id: body
            width: plank.width
            height: plank.height

            // "settle": rises 14 px from the edge while it fades in
            readonly property real sink: plank.look.settle ? (1 - plank.reveal) * plank.look.px(14) : 0
            opacity: plank.look.settle ? plank.reveal : 1
            transform: Translate {
                x: plank.edge === "left" ? -body.sink : plank.edge === "right" ? body.sink : 0
                y: plank.edge === "top" ? -body.sink : plank.edge === "bottom" ? body.sink : 0
            }

            PlankSkin {
                anchors.fill: parent
                look: plank.look
                edge: plank.edge
                reveal: plank.look.facet ? plank.reveal : 1
                seed: Shapes.seedFrom(plank.screenName)
            }

            Loader {
                id: button
                active: plank.look.launcherButton
                x: plank.horizontal ? plank.look.lead : 0
                y: plank.horizontal ? 0 : plank.look.lead
                // facet: shows once the 45-degree front has passed it, as a tile does
                opacity: !plank.look.facet || plank.reveal >= 1 ? 1
                    : plank.reveal * (plank.length + plank.look.depth) >= plank.look.lead + plank.look.slot ? 1 : 0
                sourceComponent: LauncherButton {
                    look: plank.look
                    edge: plank.edge
                    onActivated: plank.launcherAsked()
                }
            }

            Repeater {
                model: plank.apps

                delegate: Tile {
                    id: app
                    required property string modelData
                    required property int index

                    readonly property real along: plank.appsAt + app.index * plank.look.slot
                    x: plank.horizontal ? app.along : 0
                    y: plank.horizontal ? 0 : app.along
                    z: app.distance === 0 ? 2 : app.distance === 1 ? 1 : 0

                    look: plank.look
                    edge: plank.edge
                    appId: app.modelData
                    pinned: plank.pins.includes(app.modelData)
                    magnify: plank.magnify
                    distance: plank.hoverIndex < 0 ? 99 : Math.abs(app.index - plank.hoverIndex)
                    // facet: a tile shows once the 45-degree front has passed it
                    opacity: !plank.look.facet || plank.reveal >= 1 ? 1
                        : plank.reveal * (plank.length + plank.look.depth) >= app.along + plank.look.slot ? 1 : 0

                    onHoveredChanged: {
                        if (app.hovered)
                            plank.hoverIndex = app.index;
                        else if (plank.hoverIndex === app.index)
                            plank.hoverIndex = -1;
                    }
                    onMenuAsked: (globalX, globalY, windows, isPinned) => Dock.openMenu(app.appId,
                        isPinned, windows, globalX, globalY, plank.screenName, plank.edge, plank.look.extent)
                }
            }

            // "facet": one light bar crosses the crystal after the reveal
            Shape {
                visible: plank.look.facet && plank.sweep > 0 && plank.sweep < 1
                anchors.fill: parent
                z: 3
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: plank.look.alpha(plank.look.accent, 0.22)
                    strokeColor: "transparent"
                    PathSvg {
                        path: {
                            if (!plank.look.facet || plank.sweep <= 0 || plank.sweep >= 1)
                                return "M 0 0";
                            const w = body.width, h = body.height, bandW = plank.look.px(22);
                            const head = plank.sweep * (w + h + bandW);
                            return Shapes.path(Shapes.band(Shapes.chamfer(w, h, plank.look.chamfer,
                                plank.look.diagonal), plank.horizontal, w, h, head - bandW, head));
                        }
                    }
                }
            }
        }
    }
}
