import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../"
import "../"
import "glassNesting.js" as Nesting

Item {
    id: root

    property real radius: ThemeBackend.borderRadius
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius
    property real blurStrength: 1.0
    property real tint: 0.0
    property real rim: 0.45
    property Item maskItem: null
    property Item field: null
    property real bezelSize: Math.max(5, Math.min(26, Math.min(width, height) * 0.36))
    property bool standalone: false
    property bool surfaceEnabled: true
    property bool alwaysOn: false
    property var screenOverride: null
    property bool useSnapshot: false

    readonly property bool liquid: ThemeBackend.liquidGlass
    readonly property real blurPad: liquid ? 0 : 64 * Math.max(1, blurStrength)
    readonly property bool isGlassBackdrop: true
    property int consumers: 0
    property int nestLevel: 0
    readonly property real nest: Math.min(1, nestLevel * 0.5)
    property int frame: 0

    readonly property var hostWindow: QsWindow.window
    readonly property var hostScreen: screenOverride ? screenOverride : (hostWindow ? hostWindow.screen : null)
    readonly property var effectiveScreenOverride: screenOverride
    readonly property bool parentVisible: parent ? parent.visible : true
    readonly property string wallpaperPath: Ryoku.Session.wallIsVideo
        ? Ryoku.Session.livePoster : Ryoku.Session.wallpaper
    readonly property string wallpaperUrl: wallpaperPath !== ""
        ? "file://" + wallpaperPath + "?rev=" + revision : ""
    readonly property bool active: surfaceEnabled && parentVisible
        && (alwaysOn || (ThemeBackend.blurBackground && ThemeBackend.elementOpacity < 0.999))
        && width > 0 && height > 0 && hostScreen !== null
        && wallpaperPath !== "" && (hostWindow ? hostWindow.visible : true)

    property real imageX: 0
    property real imageY: 0
    property real imageScale: 1
    property real imageRotation: 0
    property rect validRect: Qt.rect(0, 0, 1, 1)
    property int revision: 0

    readonly property real screenWidth: hostScreen ? hostScreen.width : 1
    readonly property real screenHeight: hostScreen ? hostScreen.height : 1
    readonly property size textureSize: Qt.size(
        Math.max(1, Math.round(screenWidth / (liquid ? 2 : 4))),
        Math.max(1, Math.round(screenHeight / (liquid ? 2 : 4))))

    visible: active
    clip: false

    Component.onCompleted: {
        nestLevel = standalone ? 0 : Nesting.nestLevel(root, null, true);
        refreshGeometry();
    }

    function refreshTexture() {
        root.frame++;
        if (root.consumers > 0) glassTexture.scheduleUpdate();
    }

    property var geoSig: [NaN, 0, 0, 0, 0, 0, 0, 0]

    function refreshGeometry() {
        if (root.useSharedBlur && root.parentBlur) {
            const sp = root.parentBlur.mapFromItem(root, 0, 0);
            const rw = root.width;
            const rh = root.height;
            const cr = root.sharedCropRect;
            if (sp.x === cr.x && sp.y === cr.y && rw === cr.width && rh === cr.height) return false;
            root.sharedCropRect = Qt.rect(sp.x, sp.y, rw, rh);
            root.refreshTexture();
            return true;
        }
        const scr = root.hostScreen;
        if (!scr) return false;
        const w = root.hostWindow;
        let wx = 0;
        let wy = 0;
        if (w && !root.effectiveScreenOverride) {
            const o = SurfaceRegistry.windowOrigin(w, scr);
            wx = o.x;
            wy = o.y;
        }
        let space = root.inheritedSpace;
        let ox = wx;
        let oy = wy;
        if (!space && root.coordOwner && root.coordOwner.glassCoordSpace) {
            space = root.coordOwner.glassCoordSpace;
            const co = root.coordOwner.glassCoordOffset;
            if (co) {
                ox += co.x;
                oy += co.y;
            }
        }
        const p0 = root.mapFromItem(space, -ox, -oy);
        const px = root.mapFromItem(space, 1 - ox, -oy);
        const gs = root.geoSig;
        if (p0.x === gs[0] && p0.y === gs[1] && px.x === gs[2] && px.y === gs[3] && scr.width === gs[4] && scr.height === gs[5] && root.width === gs[6] && root.height === gs[7]) return false;
        gs[0] = p0.x; gs[1] = p0.y; gs[2] = px.x; gs[3] = px.y; gs[4] = scr.width; gs[5] = scr.height; gs[6] = root.width; gs[7] = root.height;
        const dx = px.x - p0.x;
        const dy = px.y - p0.y;
        const len = Math.sqrt(dx * dx + dy * dy);
        if (!isFinite(len) || len <= 0) return false;
        root.imageX = p0.x;
        root.imageY = p0.y;
        root.imageScale = len;
        root.imageRotation = Math.atan2(dy, dx) * 180 / Math.PI;
        const p1 = root.mapFromItem(space, scr.width - ox, scr.height - oy);
        const iw = Math.max(1, root.width);
        const ih = Math.max(1, root.height);
        const x0 = Math.max(0, Math.min(1, Math.min(p0.x, p1.x) / iw));
        const y0 = Math.max(0, Math.min(1, Math.min(p0.y, p1.y) / ih));
        const x1 = Math.max(x0, Math.min(1, Math.max(p0.x, p1.x) / iw));
        const y1 = Math.max(y0, Math.min(1, Math.max(p0.y, p1.y) / ih));
        if (x0 !== root.validRect.x || y0 !== root.validRect.y || x1 - x0 !== root.validRect.width || y1 - y0 !== root.validRect.height)
            root.validRect = Qt.rect(x0, y0, x1 - x0, y1 - y0);
        root.refreshTexture();
        return true;
    }

    property bool trackingGeometry: false

    function pokeTrack() {
        if (!root.active) {
            root.trackingGeometry = false;
            trackSettle.stop();
            return;
        }
        root.trackingGeometry = true;
        trackSettle.restart();
    }

    Timer {
        id: trackSettle
        interval: 350
        repeat: false
        onTriggered: root.trackingGeometry = false
    }

    onXChanged: refreshGeometry()
    onYChanged: refreshGeometry()
    onWidthChanged: refreshGeometry()
    onHeightChanged: refreshGeometry()
    onHostScreenChanged: refreshGeometry()
    onWallpaperUrlChanged: refreshTexture()
    onConsumersChanged: refreshTexture()
    onLiquidChanged: refreshTexture()
    onTintChanged: refreshTexture()
    onBlurStrengthChanged: refreshTexture()
    onActiveChanged: if (active) refreshGeometry()

    FileView {
        path: root.active ? root.wallpaperPath : ""
        watchChanges: true
        printErrors: false
        onFileChanged: root.revision++
    }

    Item {
        id: content
        anchors.fill: parent
        anchors.margins: -root.blurPad
        visible: false
        layer.enabled: true
        layer.mipmap: root.liquid
        layer.smooth: true

        Image {
            x: root.imageX + root.blurPad
            y: root.imageY + root.blurPad
            width: root.screenWidth
            height: root.screenHeight
            scale: root.imageScale
            transformOrigin: Item.TopLeft
            rotation: root.imageRotation
            source: root.wallpaperUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
            sourceSize: root.textureSize
            onStatusChanged: root.refreshTexture()
        }

        Rectangle {
            anchors.fill: parent
            visible: root.tint > 0
            color: Qt.alpha(ThemeBackend.base, root.tint)
        }
    }

    Item {
        id: rendered
        anchors.fill: parent

        Loader {
            anchors.fill: parent
            active: !root.liquid
            sourceComponent: Component {
                Item {
                    anchors.fill: parent

                    MultiEffect {
                        id: blurred
                        x: -root.blurPad
                        y: -root.blurPad
                        width: root.width + 2 * root.blurPad
                        height: root.height + 2 * root.blurPad
                        visible: false
                        source: content
                        autoPaddingEnabled: false
                        blurEnabled: true
                        blurMax: 64
                        blur: Math.min(1.0, root.blurStrength)
                        blurMultiplier: Math.max(0, root.blurStrength - 1.0)
                    }

                    // The blur runs over a padded copy so its edges sample real wallpaper, then is cropped back.
                    ShaderEffectSource {
                        id: blurCrop
                        anchors.fill: parent
                        visible: false
                        sourceItem: blurred
                        sourceRect: Qt.rect(root.blurPad, root.blurPad, root.width, root.height)
                        smooth: true
                    }

                    Loader {
                        id: sharedBlurLoader
                        anchors.fill: parent
                        active: !root.liquid && root.useSharedBlur
                        sourceComponent: Component {
                            Item {
                                anchors.fill: parent

                                ShaderEffectSource {
                                    id: sharedCrop
                                    anchors.fill: parent
                                    visible: false
                                    sourceItem: root.parentBlur ? root.parentBlur.blurTexture : null
                                    sourceRect: root.sharedCropRect
                                    live: root.transitioning || root.trackingGeometry || (root.parentBlur !== null && (root.parentBlur.transitioning || root.parentBlur.trackingGeometry))
                                    smooth: true
                                    onSourceItemChanged: if (sourceItem) scheduleUpdate()
                                    onSourceRectChanged: scheduleUpdate()
                                    Component.onCompleted: scheduleUpdate()
                                }

                                Connections {
                                    target: root
                                    function onBlurUpdateNeeded() {
                                        sharedCrop.scheduleUpdate();
                                    }
                                }

                                ShaderEffect {
                                    anchors.fill: parent
                                    property variant src: sharedCrop
                                    property vector2d itemSize: Qt.vector2d(width, height)
                                    property vector4d radii: Qt.vector4d(root.topLeftRadius, root.topRightRadius, root.bottomRightRadius, root.bottomLeftRadius)
                                    property real fillAlpha: Math.min(0.98, ThemeBackend.elementOpacity)
                                    fragmentShader: "file://" + Caching.serpantinumDir + "/assets/shaders/ui/rounded_mask.frag.qsb"
                                }
                            }
                        }
                    }

                    Loader {
                        id: standardBlurLoader
                        anchors.fill: parent
                        sourceComponent: root.field !== null ? fieldMaskComp : (root.maskItem !== null ? itemMaskComp : roundedMaskComp)
                    }

                    Component {
                        id: itemMaskComp
                        MultiEffect {
                            anchors.fill: parent
                            source: blurCrop
                            maskEnabled: true
                            maskSource: root.maskItem
                        }
                    }

                    Component {
                        id: roundedMaskComp
                        ShaderEffect {
                            anchors.fill: parent
                            property variant src: blurCrop
                            property vector2d itemSize: Qt.vector2d(width, height)
                            property vector4d radii: Qt.vector4d(root.topLeftRadius, root.topRightRadius, root.bottomRightRadius, root.bottomLeftRadius)
                            property real fillAlpha: Math.min(0.98, ThemeBackend.elementOpacity)
                            fragmentShader: "file://" + Caching.assetsPath + "/shaders/ui/rounded_mask.frag.qsb"
                        }
                    }

                    Component {
                        id: fieldMaskComp
                        ShaderEffect {
                            anchors.fill: parent
                            property variant src: blurCrop
                            property vector2d itemSize: Qt.vector2d(width, height)
                            property real fillAlpha: Math.min(0.98, ThemeBackend.elementOpacity)
                            property vector2d origin: root.field ? root.field.origin : Qt.vector2d(0, 0)
                            property real smoothing: root.field ? root.field.smoothing : 0
                            property real dpr: root.field ? root.field.dpr : 0
                            property vector4d s0: root.field ? root.field.s0 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d s1: root.field ? root.field.s1 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d s2: root.field ? root.field.s2 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d s3: root.field ? root.field.s3 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d s4: root.field ? root.field.s4 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d s5: root.field ? root.field.s5 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d r0: root.field ? root.field.r0 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d r1: root.field ? root.field.r1 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d r2: root.field ? root.field.r2 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d r3: root.field ? root.field.r3 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d r4: root.field ? root.field.r4 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d r5: root.field ? root.field.r5 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d k0: root.field ? root.field.k0 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d k1: root.field ? root.field.k1 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d o0: root.field ? root.field.o0 : Qt.vector4d(0, 0, 0, 0)
                            property vector4d o1: root.field ? root.field.o1 : Qt.vector4d(0, 0, 0, 0)
                            fragmentShader: "file://" + Caching.assetsPath + "/shaders/ui/surface_field_tex.frag.qsb"
                        }
                    }
                }
            }
        }

        Loader {
            anchors.fill: parent
            active: root.liquid
            onLoaded: root.refreshTexture()
            sourceComponent: Component {
                LiquidGlass {
                    anchors.fill: parent
                    src: content
                    topLeftRadius: root.topLeftRadius
                    topRightRadius: root.topRightRadius
                    bottomLeftRadius: root.bottomLeftRadius
                    bottomRightRadius: root.bottomRightRadius
                    tintColor: ThemeBackend.base
                    tintAmount: Math.max(root.tint, 0.12) * (1 - 0.5 * root.nest)
                    frost: Math.max(0.5, root.blurStrength * 2.5) * 1.08 * (1 - 0.5 * root.nest)
                    rim: root.rim * (1 - 0.35 * root.nest)
                    nest: root.nest
                    bezel: root.bezelSize
                    field: root.field
                    validRect: root.validRect
                    unpremul: 1
                    clear: root.nestLevel >= 1 ? 1 : 0
                    cursorPos: Qt.point(root.cursorX, root.cursorY)
                    hover: root.hoverAmount
                }
            }
        }
    }

    ShaderEffectSource {
        id: glassTexture
        anchors.fill: parent
        sourceItem: root.liquid ? rendered : null
        live: false
        mipmap: true
        visible: false
        smooth: true
        format: ShaderEffectSource.RGBA8
        onSourceItemChanged: if (sourceItem) scheduleUpdate()
    }

    HoverHandler {
        id: pointer
        enabled: root.liquid && root.active
    }

    property real hoverAmount: pointer.hovered ? 1.0 : 0.0
    Behavior on hoverAmount { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

    property real cursorX: width / 2
    property real cursorY: height / 2
    Behavior on cursorX { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Behavior on cursorY { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    Connections {
        target: pointer
        function onPointChanged() {
            if (pointer.hovered) {
                root.cursorX = pointer.point.position.x;
                root.cursorY = pointer.point.position.y;
            }
        }
    }
}
