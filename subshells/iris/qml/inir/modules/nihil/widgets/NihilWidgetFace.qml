pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.nihil.style

// A desktop widget on NiHiL's glass: the plate the widget's material asks for, the content inside it, and the page turn
// of a stack. Faces only lay out what they say.
Item {
    id: root

    required property var widget
    property real padding: Math.min(root.dp(root.small ? 14 : root.medium ? 16 : 20), Math.floor(Math.min(root.width, root.height) / 6))
    default property alias content: body.data
    // A face drawn in a shape of its own: `cut` is an item whose alpha is the shape the plate is cut to, and a face with
    // `plateless` stands on the wallpaper whatever the material says.
    property Item cut: null
    property bool plateless: false

    readonly property string size: root.widget.sizeClass
    readonly property bool small: root.size === "small"
    readonly property bool medium: root.size === "medium"
    readonly property bool large: root.size === "large"
    readonly property real radius: root.cut ? 0 : Math.max(0, Math.min(root.width / 2, root.height / 2, root.widget.cornerRadiusOverride >= 0
        ? root.widget.cornerRadiusOverride : Math.round(root.widget.widgetCardRadius * root.widget.scaleFactor)))
    readonly property real contentWidth: Math.max(0, root.width - root.padding * 2)
    readonly property real contentHeight: Math.max(0, root.height - root.padding * 2)

    // Seen: the desktop under the face is showing. Anything that ticks follows this.
    readonly property bool moving: root.widget.powerActive && root.widget.visible && root.widget.motionActive

    // The widget's material from NiHiL's look (`nihil.widgets`): glass, tinted glass, solid, or clear (no plate).
    readonly property var look: root.widget.look
    readonly property string material: typeof root.look?.material === "function"
        ? root.look.material(root.widget) : (root.widget.showBackground === false ? "clear" : "glass")
    readonly property bool clear: root.plateless || root.material === "clear"
    readonly property bool solid: root.material === "solid"
    readonly property bool tinted: root.material === "tinted"
    readonly property string tone: root.look?.tone ?? "default"
    readonly property bool lightGlass: root.tone === "default" ? !NihilStyle.dark : root.tone === "light"
    readonly property int texture: root.look?.texture ?? NihilStyle.materialIndex
    readonly property bool sharedMaterial: root.texture >= 4
    readonly property real frost: root.clear || root.solid ? 0 : (root.look?.blur ?? 1)
    readonly property color tint: root.clear ? "transparent"
        : NihilStyle.paneTint(root.tone, root.solid ? 1 : (root.look?.glassOpacity ?? NihilStyle.glassOpacity), root.tinted ? 0.18 : 0)

    // On the glass the foreground follows its tone. Bare on the wallpaper it reads the picture under it instead.
    readonly property bool darkText: root.clear ? root.widget.inkOnLight : root.lightGlass
    readonly property color foreground: NihilStyle.panelInk(root.clear ? (root.darkText ? "light" : "dark") : root.tone)
    readonly property color foregroundSecondary: Qt.alpha(root.foreground, root.clear ? 0.76 : root.darkText ? 0.68 : 0.66)
    readonly property color foregroundTertiary: Qt.alpha(root.foreground, root.clear ? 0.72 : 0.58)
    readonly property color accent: root.clear
        ? (NihilStyle.monochrome ? root.foreground
            : Lume.mark(NihilStyle.accent, Math.max(0, root.widget.regionBrightness), root.widget.regionBrightnessSpread, root.darkText, 4.5))
        : root.tone === "default" && !root.tinted ? NihilStyle.accent
        : NihilStyle.panelAccent(root.lightGlass ? "light" : "dark", root.tint)
    readonly property color accentForeground: NihilStyle.inkFor(root.accent)
    readonly property color danger: NihilStyle.dangerOn(root.darkText)
    // A place for a control on this face, in its own ink: the scheme's fill reads wrong on glass of the other tone.
    readonly property color fill: Qt.alpha(root.foreground, root.darkText ? 0.05 : 0.06)
    readonly property color fillHover: Qt.alpha(root.foreground, root.darkText ? 0.09 : 0.11)

    readonly property bool stacked: root.widget.stacked
    readonly property real slide: root.widget.stackPos
    readonly property bool plated: !root.stacked || root.widget.stackShown
    readonly property bool rimmed: root.widget.showBorder && root.widget.borderWidth > 0 && root.widget.borderOpacity > 0
    readonly property bool outlined: root.rimmed && root.cut === null
    opacity: root.widget.widgetOpacity * root.widget.dimOpacity

    function figureSize(text: var, width: real, maximum: real): real {
        return Math.max(1, Math.floor(Math.min(maximum, width / Math.max(1, String(text).length * 0.59))))
    }

    readonly property size nominalFootprint: DesktopWidgetRegistry.footprint(root.size)
    readonly property real contentScale: {
        const requested = NihilStyle.scale * root.widget.scaleFactor
        if (root.width <= 0 || root.height <= 0) return requested
        return Math.max(0.1, Math.min(requested, root.width / nominalFootprint.width, root.height / nominalFootprint.height))
    }

    function dp(value: real): real {
        return Math.round(value * root.contentScale)
    }

    // Glass blurs what lies under it, as the bar's does. A widget sits on the desktop's own surface, where the
    // compositor has nothing under it to blur, so the face blurs the desktop's wallpaper layer itself. The layer is copied
    // again only when it or the widget moved, or on its own paced beat (`wallpaperLayerFrame`), never every frame.
    Item {
        anchors.fill: parent
        layer.enabled: root.cut !== null && !root.clear
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            maskEnabled: true
            maskSource: root.cut
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        Loader {
            anchors.fill: parent
            active: NihilStyle.blur && !root.sharedMaterial && root.frost > 0 && root.plated && root.visible
            sourceComponent: ClippingRectangle {
                id: frost
                readonly property var host: root.QsWindow?.window ?? null
                readonly property Item desktopLayer: frost.host?.wallpaperLayer ?? null
                readonly property int layerRevision: frost.host?.wallpaperLayerRevision ?? 0
                readonly property int layerFrame: frost.host?.wallpaperLayerFrame ?? 0
                readonly property bool moving: settling.running || GlobalStates.widgetEditMode
                    || Boolean(frost.host?.wallpaperLayerAnimating)
                readonly property point at: {
                    void (root.widget.x + root.widget.y + (root.widget.parent?.x ?? 0) + (root.widget.parent?.y ?? 0))
                    return frost.desktopLayer ? root.mapToItem(frost.desktopLayer, 0, 0) : Qt.point(root.widget.x, root.widget.y)
                }
                readonly property real blurMax: Math.max(1, Math.round(32 * root.frost))
                // The picture is blurred at a quarter of its size, so the blur reaches as far as the compositor's under the bar.
                readonly property int down: 4
                // Wide enough for the blur to find picture all round, so the rim does not darken.
                readonly property real margin: Math.ceil(frost.blurMax * frost.down) + NihilStyle.s(8)
                // Parallax and a fading wallpaper run on for about a second after the bump that announced them.
                Timer { id: settling; interval: 1500 }
                onLayerRevisionChanged: settling.restart()
                onLayerFrameChanged: if (!frost.moving) crop.scheduleUpdate()
                onAtChanged: crop.scheduleUpdate()
                onWidthChanged: crop.scheduleUpdate()
                onHeightChanged: crop.scheduleUpdate()
                radius: root.radius
                color: "transparent"
                visible: frost.desktopLayer !== null || wallpaper.status === Image.Ready

                Image {
                    id: wallpaper
                    visible: false
                    width: root.widget.screenWidth
                    height: root.widget.screenHeight
                    source: frost.desktopLayer ? "" : WallpaperListener.wallpaperUrlForScreen(root.QsWindow?.window?.screen ?? null)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: Math.round(root.widget.screenWidth / 2)
                    sourceSize.height: Math.round(root.widget.screenHeight / 2)
                    onStatusChanged: crop.scheduleUpdate()
                }
                ShaderEffectSource {
                    id: crop
                    x: -frost.margin
                    y: -frost.margin
                    width: root.width + frost.margin * 2
                    height: root.height + frost.margin * 2
                    sourceItem: frost.desktopLayer ?? wallpaper
                    live: frost.moving
                    sourceRect: Qt.rect(frost.at.x - frost.margin, frost.at.y - frost.margin, crop.width, crop.height)
                    textureSize: Qt.size(Math.max(1, Math.round(crop.width / frost.down)), Math.max(1, Math.round(crop.height / frost.down)))
                    smooth: true
                    layer.enabled: true
                    layer.textureSize: crop.textureSize
                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: 1
                        blurMax: frost.blurMax
                        saturation: 0.2
                    }
                }
            }
        }

        NGlass {
            anchors.fill: parent
            visible: root.plated && !root.clear
            radius: root.radius
            frosted: !root.sharedMaterial && root.frost > 0
            blurred: root.sharedMaterial && root.frost > 0 && !root.solid
            blurArea: "widgets"
            material: root.texture
            frostAmount: (root.texture === 4 ? NihilStyle.wallpaperFrost : 1) * root.frost
            lensAmount: root.frost
            edgeLight: root.outlined ? NihilStyle.glassEdgeLight : 0
            edgeGlow: root.outlined ? NihilStyle.glassEdgeGlow : 0
            tint: root.tint
            activeGlow: root.widget.stackDropHint ? 1 : 0
            Rectangle {
                anchors.fill: parent
                radius: root.radius
                color: "transparent"
                visible: root.outlined
                border.width: Math.min(root.widget.borderWidth, Math.min(width, height) / 2)
                border.color: Qt.alpha(root.foreground, Math.min(1, root.widget.borderOpacity * 0.65))
            }
        }
    }

    Item {
        id: page
        width: root.width
        height: root.height
        clip: root.stacked && root.slide !== 0
        y: Math.round(root.slide * root.height * 0.5)
        opacity: 1 - Math.pow(Math.min(1, Math.abs(root.slide)), 1.5)

        // With no plate under it, the words carry their own shadow over the wallpaper.
        layer.enabled: root.clear
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowBlur: 0.7
            shadowColor: root.darkText ? "#FFFFFF" : "#000000"
            shadowOpacity: root.darkText ? 0.4 : 0.75
            shadowVerticalOffset: 1
            shadowHorizontalOffset: 0
            autoPaddingEnabled: true
        }

        Item {
            id: body
            anchors.fill: parent
            anchors.margins: root.padding
        }
    }

    // The wheel over a stack turns one page per gesture, and the page that arrives waits for the wheel to go quiet.
    property real wheelTravel: 0
    readonly property bool pageUp: root.stacked && root.widget.stackShown
    onPageUpChanged: {
        root.wheelTravel = 0
        if (root.pageUp)
            wheelHold.restart()
    }

    Timer {
        id: wheelHold
        interval: 360
    }
    Timer {
        id: wheelReset
        interval: 260
        onTriggered: root.wheelTravel = 0
    }

    WheelHandler {
        enabled: root.pageUp
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            if (wheelHold.running) {
                wheelHold.restart()
                return
            }
            root.wheelTravel += event.angleDelta.y
            wheelReset.restart()
            if (Math.abs(root.wheelTravel) < 120)
                return
            const forward = root.wheelTravel < 0
            root.wheelTravel = 0
            wheelHold.restart()
            DesktopWidgetStacks.step(root.widget.outputName, root.widget.stack.id, forward ? 1 : -1)
        }
    }

    HoverHandler {
        id: stackHover
        enabled: root.stacked
    }
    readonly property bool holding: root.stacked && root.widget.stackShown && (stackHover.hovered || root.widget.containsPress)
    onHoldingChanged: if (root.stacked) DesktopWidgetStacks.setHovered(root.widget.stack.id, root.holding)
}
