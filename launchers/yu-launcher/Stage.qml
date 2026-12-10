import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import "parts"
import "styles"

// One screen's worth of launcher: backdrop and the chosen layout, fitted to the
// space, with the style's way of coming and going. It draws; Main.qml owns the
// window.
//   cut     straight wipe from the left and a short slide, no fade
//   facet   45-degree wipe in place, then one light bar crosses
//   settle  blur to sharp while it drifts down into place
Item {
    id: root

    property var look
    property var prefs
    property var session
    property bool open: true
    property bool live: false

    signal dismiss()

    readonly property bool full: root.prefs.value.mode === "fullscreen"
    readonly property var layout: loader.item

    // 0 gone, 1 in place; `sweep` is the facet light bar's crossing
    property real reveal: 0
    property real sweep: 1
    property bool ready: false

    function playPause() { MediaSource.toggle(); }

    function play() {
        move.stop();
        light.stop();
        root.sweep = 1;
        const to = root.open ? 1 : 0;
        const ms = root.open ? root.look.enterMs : root.look.exitMs;
        if (ms <= 0) {
            root.reveal = to;
            return;
        }
        move.from = root.reveal;
        move.to = to;
        move.duration = ms;
        move.easing.type = !root.open ? Easing.InCubic : root.look.ink ? Easing.BezierSpline
            : root.look.galdr ? Easing.InOutSine : Easing.OutExpo;
        move.start();
        if (root.open && root.look.galdr && root.look.sweepMs > 0)
            light.start();
    }

    onOpenChanged: {
        if (!root.ready)
            return;
        if (root.open && loader.item)
            loader.item.focusInput();
        root.play();
    }

    // Building a screen and painting its first frame can take longer than the
    // whole animation. So the sheet is drawn once while still hidden (reveal 0),
    // and the clock starts only after the window has put that frame up.
    function begin() {
        if (root.ready)
            return;
        root.ready = true;
        root.play();
    }
    property bool painted: false
    Connections {
        target: root.ready ? null : root.Window.window
        function onFrameSwapped() { root.painted = true; }
    }
    Timer {
        interval: 40
        running: root.painted && !root.ready
        onTriggered: root.begin()
    }
    // in case no frame is ever reported
    Timer {
        interval: 700
        running: !root.ready
        onTriggered: root.begin()
    }

    NumberAnimation {
        id: move
        target: root
        property: "reveal"
        easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1]
    }
    SequentialAnimation {
        id: light
        PauseAnimation { duration: Math.round(root.look.enterMs * 0.35) }
        NumberAnimation { target: root; property: "sweep"; from: 0; to: 1; duration: Math.max(1, root.look.sweepMs); easing.type: Easing.InOutCubic }
    }

    // the dim behind the centred panel only fades
    Rectangle {
        anchors.fill: parent
        visible: !root.full
        color: root.look.backdrop
        opacity: Math.min(1, root.reveal * 2)
    }
    MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

    WheelHandler {
        acceptedModifiers: Qt.ControlModifier
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.prefs.resizeIcons(event.angleDelta.y > 0 ? 1 : -1)
    }

    Item {
        id: frame
        // room for the shadow and the brackets that stand off the panel
        readonly property real room: 32
        anchors.centerIn: parent
        width: root.full || !loader.item ? root.width : loader.item.implicitWidth * loader.scale + 2 * room
        height: root.full || !loader.item ? root.height : loader.item.implicitHeight * loader.scale + 2 * room
        visible: root.reveal > 0 || !root.ready
        // The ink fade sits here, not on the layer effect: a layer gives its
        // effect this item's opacity when it starts, which showed the blurred
        // sheet at full strength for the frames before the animation. Never
        // quite zero, so the hidden first frame is still painted.
        opacity: root.look.ink ? Math.max(0.004, Math.min(1, root.reveal * 1.4)) : 1

        transform: Translate {
            x: root.look.brutal ? -(1 - root.reveal) * 24 : 0
            y: root.look.ink ? -(1 - root.reveal) * 14 : 0
        }

        // a layer only while moving: at rest the text is drawn directly
        layer.enabled: root.reveal < 1
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            maskEnabled: !root.look.ink
            maskSource: wipe
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
            blurEnabled: root.look.ink
            blurMax: 40
            blur: 1 - root.reveal
        }

        Rectangle {
            anchors.fill: parent
            visible: root.full
            color: root.look.surface
        }

        Loader {
            id: loader
            anchors.centerIn: parent
            // never larger than drawn; smaller screens scale the whole sheet
            scale: item ? Math.min(root.full ? Infinity : 1,
                (root.width - (root.full ? 0 : 48)) / Math.max(1, item.implicitWidth),
                (root.height - (root.full ? 0 : 48)) / Math.max(1, item.implicitHeight)) : 1
            sourceComponent: root.full ? fullscreen : centered
            onLoaded: item.focusInput()
        }
    }

    // only the alpha of this shape matters
    Item {
        id: wipe
        width: frame.width
        height: frame.height
        visible: false
        layer.enabled: frame.layer.enabled && !root.look.ink
        readonly property real slant: root.look.galdr ? height : 0
        readonly property real edge: root.reveal * (width + slant)
        Shape {
            anchors.fill: parent
            ShapePath {
                fillColor: "white"
                strokeColor: "transparent"
                // the far side stays off the sheet, so the outline never
                // crosses itself while the slanted edge is still entering
                startX: -wipe.slant; startY: 0
                PathLine { x: wipe.edge; y: 0 }
                PathLine { x: wipe.edge - wipe.slant; y: wipe.height }
                PathLine { x: -wipe.slant; y: wipe.height }
                PathLine { x: -wipe.slant; y: 0 }
            }
        }
    }

    // the facet light: a wide 45-degree glow that fades out on both sides
    Item {
        id: light45
        anchors.centerIn: parent
        width: root.full ? root.width : frame.width - 2 * frame.room
        height: root.full ? root.height : frame.height - 2 * frame.room
        visible: root.look.galdr && root.sweep > 0 && root.sweep < 1
        clip: true

        // measured along x + y, where the band's edges are straight lines
        readonly property real band: Math.max(320, width * 0.42)
        readonly property real head: root.sweep * (width + height + band)

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"
                strokeWidth: -1
                fillGradient: LinearGradient {
                    // across the band, at right angles to its edges
                    x1: (light45.head - light45.band) / 2; y1: x1
                    x2: light45.head / 2; y2: x2
                    GradientStop { position: 0.0; color: root.look.alpha(root.look.accent, 0) }
                    GradientStop { position: 0.2; color: root.look.alpha(root.look.accent, 0.04) }
                    GradientStop { position: 0.35; color: root.look.alpha(root.look.accent, 0.12) }
                    GradientStop { position: 0.5; color: root.look.alpha(root.look.accent, 0.2) }
                    GradientStop { position: 0.65; color: root.look.alpha(root.look.accent, 0.12) }
                    GradientStop { position: 0.8; color: root.look.alpha(root.look.accent, 0.04) }
                    GradientStop { position: 1.0; color: root.look.alpha(root.look.accent, 0) }
                }
                startX: light45.head - light45.band; startY: 0
                PathLine { x: light45.head; y: 0 }
                PathLine { x: light45.head - light45.height; y: light45.height }
                PathLine { x: light45.head - light45.band - light45.height; y: light45.height }
                PathLine { x: light45.head - light45.band; y: 0 }
            }
        }
    }

    Component {
        id: centered
        Centered {
            look: root.look
            prefs: root.prefs
            session: root.session
            live: root.live
            onDismiss: root.dismiss()
            onPlayPause: root.playPause()
            Binding { target: root.session; property: "appLimit"; value: 3 }
            Binding { target: root.session; property: "fileLimit"; value: 2 }
            Binding { target: root.session; property: "columns"; value: 1 }
        }
    }
    Component {
        id: fullscreen
        Fullscreen {
            id: sheet
            ratio: root.height / Math.max(1, root.width)
            look: root.look
            prefs: root.prefs
            session: root.session
            live: root.live
            onDismiss: root.dismiss()
            onPlayPause: root.playPause()
            Binding { target: root.session; property: "appLimit"; value: sheet.geo.cols }
            Binding { target: root.session; property: "fileLimit"; value: 3 }
            Binding { target: root.session; property: "columns"; value: sheet.geo.cols }
        }
    }
}
