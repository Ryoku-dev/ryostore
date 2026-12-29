import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "../common"
import "../services"

// The portrait arch of the game's profile: a tall arch holding the banner
// (or, without one, a living night sky with a beam of light), two thin
// concentric frame lines, and the avatar in a gold-ringed circle over its foot.
// The banner and the avatar can be GIFs or animated WebPs; they move, and
// they sit as arranged in Settings (a point at the middle and a zoom).
// A frame from the frame workshop (Frames.qml) takes the place of the lines
// and the ring; without one (the classic) nothing here differs from before.
Item {
    id: root

    property string bannerUrl: Profile.bannerUrl
    property string avatarUrl: Profile.avatarUrl
    property var bannerFrame: Profile.bannerFrame
    property var avatarFrame: Profile.avatarFrame
    property string name: Profile.name
    // A GIF or an animated WebP banner or avatar moves while this is true
    // (the menu or the settings showing it is open).
    property bool play: true
    // The frame; null is the classic.
    property var design: Frames.current
    readonly property bool classic: !root.design

    implicitWidth: 164
    implicitHeight: 214

    function archPath(x, y, w, h, foot) {
        const r = w / 2;
        return `M ${x} ${y + r} A ${r} ${r} 0 0 1 ${x + w} ${y + r} L ${x + w} ${y + h - foot} Q ${x + w} ${y + h} ${x + w - foot} ${y + h} L ${x + foot} ${y + h} Q ${x} ${y + h} ${x} ${y + h - foot} Z`;
    }

    // Outer frame lines
    Shape {
        visible: root.classic
        anchors.fill: parent
        anchors.margins: -10
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.gold, 0.42)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: root.archPath(4, 4, root.width + 12, root.height + 12, 14)
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.gold, 0.18)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: root.archPath(0, 0, root.width + 20, root.height + 20, 18)
            }
        }
    }

    // The arch shape, used as a mask.
    Shape {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: "white"
            PathSvg {
                path: root.archPath(0, 0, root.width, root.height, 12)
            }
        }
    }

    FrameShape {
        id: ownMask
        anchors.fill: parent
        visible: false
        layer.enabled: !root.classic
        design: root.design
    }

    // Drawn through the arch as a layer, so a moving banner keeps moving.
    Item {
        id: art
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: root.classic ? mask : ownMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Theme.tone("#0E2C3A", "surfaceContainerHigh", "#1a1815")
                }
                GradientStop {
                    position: 0.65
                    color: Theme.tone("#0A1A24", "surfaceContainerLow", "#0c0b0a")
                }
                GradientStop {
                    position: 1
                    color: Theme.deepest
                }
            }
        }
        // The picture; as an engraving when that is the banner's effect, with
        // a box that wanders over it (or follows the pointer) and shows its
        // true colours.
        Item {
            id: picture
            anchors.fill: parent
            readonly property bool engraved: Settings.o.bannerFx === "engrave" && GraphicsInfo.api !== GraphicsInfo.Software
            layer.enabled: picture.engraved
            layer.mipmap: true
            layer.smooth: true
            layer.effect: ShaderEffect {
                // The layer's picture; named here, so it is known before the
                // shader is read when the page loads in the background.
                property var source
                readonly property vector2d size: Qt.vector2d(root.width, root.height)
                readonly property vector4d lens: Qt.vector4d(glass.x, glass.y, glass.width, glass.height)
                readonly property real amount: Settings.o.bannerFxAmount / 100
                readonly property real t: drift.t
                readonly property real cut: glass.cut
                readonly property real leg: Math.floor(glass.leg)
                readonly property color ink: "#CDC4BA"
                readonly property color accent: Theme.accent
                fragmentShader: Qt.resolvedUrl("../shaders/engraving.frag.qsb")
            }

            Loader {
                anchors.fill: parent
                active: root.bannerUrl === "" && picture.engraved
                sourceComponent: PrintScene {
                    running: root.play
                }
            }
            Scene {
                visible: root.bannerUrl === "" && !picture.engraved
                anchors.fill: parent
                cut: 0
                seed: 0.41
                running: root.play
            }
            // A beam of light down the middle of the sky.
            Rectangle {
                visible: root.bannerUrl === "" && !picture.engraved
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: 10 * Math.sin(ray.t * 0.35)
                width: 30 + 6 * Math.sin(ray.t * 0.9)
                height: parent.height
                opacity: 0.8 + 0.2 * Math.sin(ray.t * 1.3)
                Pulse {
                    id: ray
                    anchors.fill: parent
                    want: root.play
                }
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0
                        color: "transparent"
                    }
                    GradientStop {
                        position: 0.5
                        color: Theme.asMain(Qt.rgba(0.78, 0.95, 1, 0.22))
                    }
                    GradientStop {
                        position: 1
                        color: "transparent"
                    }
                }
            }
            FramedArt {
                anchors.fill: parent
                visible: root.bannerUrl !== ""
                source: root.bannerUrl
                frame: root.bannerFrame
                play: root.play && root.visible
            }
        }
        // Beside what it moves: hidden inside the veil it would stand still.
        Pulse {
            id: drift
            anchors.fill: parent
            want: root.play && Settings.o.bannerFx !== "none"
        }
        Item {
            id: glass
            // A new place every five seconds, reached in one; worked out from
            // the clock, so nothing animates in between.
            readonly property real leg: drift.t / 5
            readonly property real k: {
                const u = Math.min(1, (glass.leg % 1) * 5);
                return u * u * (3 - 2 * u);
            }
            function spot(n, a) {
                const v = Math.sin((n + 1) * a) * 43758.5453;
                return v - Math.floor(v);
            }
            function between(a) {
                const n = Math.floor(glass.leg);
                return glass.spot(n - 1, a) + (glass.spot(n, a) - glass.spot(n - 1, a)) * glass.k;
            }
            readonly property bool held: look.hovered
            // The plate is cut anew every time it comes into view; then the
            // box opens.
            property real cut: 1
            readonly property bool seen: picture.engraved && root.play && root.visible
            readonly property real wide: Math.max(0, Math.min(1, (glass.cut - 0.8) * 5))
            onSeenChanged: {
                if (!glass.seen || Theme.k <= 0)
                    return;
                glass.cut = 0;
                cutting.restart();
            }
            NumberAnimation {
                id: cutting
                target: glass
                property: "cut"
                to: 1
                duration: Math.max(1, 1900 * Theme.k)
                easing.type: Easing.InOutSine
            }
            // What the box reads out: who, and how the machine is.
            readonly property var notes: [[root.name, "ID " + Profile.id], [I18n.t("uptime"), Sys.formatUptime(Sys.uptime)], [I18n.t("cpu"), Math.round(Sys.cpu * 100) + "%"], [I18n.t("ram"), Sys.formatBytes(Sys.memUsed, true)]]
            readonly property var note: glass.notes[Math.abs(Math.floor(glass.leg)) % glass.notes.length]
            width: Math.round((46 + 26 * glass.between(3.17)) * glass.wide)
            height: Math.round((40 + 30 * glass.between(7.71)) * glass.wide)
            x: Math.round(Math.max(4, Math.min(root.width - width - 4, glass.held ? look.point.position.x - width / 2 : 8 + (root.width - width - 16) * glass.between(12.9898))))
            y: Math.round(Math.max(16, Math.min(root.height - height - 4, glass.held ? look.point.position.y - height / 2 : 14 + (root.height * 0.60 - height) * glass.between(78.233))))

            // Its tag above and the reading under it, as on Ryoku's pages.
            Rectangle {
                visible: picture.engraved && glass.wide > 0.98
                y: -height
                width: Math.min(tag.implicitWidth + 6, root.width - glass.x - 4)
                height: 11
                color: "#CDC4BA"
                Txt {
                    id: tag
                    x: 3
                    width: parent.width - 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: glass.note[0]
                    mono: true
                    font.pixelSize: 8
                    weight: Font.DemiBold
                    color: "#050505"
                    elide: Text.ElideRight
                }
            }
            Rectangle {
                visible: picture.engraved && glass.wide > 0.98
                y: glass.height
                width: Math.min(reading.implicitWidth + 6, root.width - glass.x - 4)
                height: 11
                color: "#000000"
                Txt {
                    id: reading
                    x: 3
                    width: parent.width - 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: glass.note[1]
                    mono: true
                    font.pixelSize: 8
                    color: "#CDC4BA"
                    elide: Text.ElideRight
                }
            }
        }
        HoverHandler {
            id: look
            enabled: picture.engraved
        }
        // What falls or drifts over the banner, and its shaded edges.
        ShaderEffect {
            anchors.fill: parent
            visible: kind > 0 || shade > 0
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real kind: picture.engraved ? 0 : Math.max(0, Profile.veils.indexOf(Settings.o.bannerFx))
            readonly property real amount: Settings.o.bannerFxAmount / 100
            readonly property real shade: Settings.o.bannerShade / 100
            readonly property real t: drift.t
            readonly property color tint: Theme.rawAccent
            readonly property vector4d shift: Theme.shift
            fragmentShader: Qt.resolvedUrl("../shaders/veil.frag.qsb")
        }
    }
    Shape {
        visible: root.classic
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.text1, 0.55)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: root.archPath(0.5, 0.5, root.width - 1, root.height - 1, 12)
            }
        }
    }

    // Without a graphics card there are no masks: a plain round stands for
    // the portrait.
    Rectangle {
        visible: GraphicsInfo.api === GraphicsInfo.Software
        anchors.centerIn: avatar
        width: avatar.width
        height: width
        radius: width / 2
        color: Theme.deepest
        border.width: 2
        border.color: Theme.khaki
        Txt {
            anchors.centerIn: parent
            text: Profile.name.slice(0, 1).toUpperCase()
            font.pixelSize: Math.round(avatar.width * 0.435)
            weight: Font.DemiBold
        }
    }

    // Avatar
    Item {
        id: avatar
        width: Settings.o.avatarSize
        height: Settings.o.avatarSize
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - height + 22

        Rectangle {
            id: circle
            anchors.fill: parent
            radius: width / 2
            visible: false
            layer.enabled: true
            color: "white"
        }
        FrameShape {
            id: ownFace
            anchors.fill: parent
            visible: false
            layer.enabled: !root.classic
            design: root.design
            face: true
        }
        Item {
            id: face
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: root.classic ? circle : ownFace
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Theme.tone("#2B5566", "surfaceContainerHighest", "#2b2723")
                    }
                    GradientStop {
                        position: 1
                        color: Theme.card
                    }
                }
            }
            Txt {
                anchors.centerIn: parent
                visible: root.avatarUrl === ""
                text: (root.name || "?").charAt(0).toUpperCase()
                font.pixelSize: Math.round(avatar.width * 0.435)
                weight: Font.DemiBold
                color: Theme.text1
            }
            FramedArt {
                anchors.fill: parent
                visible: root.avatarUrl !== ""
                source: root.avatarUrl
                frame: root.avatarFrame
                play: root.play && root.visible
            }
        }
        Sigil {
            visible: root.classic
            anchors.centerIn: parent
            bare: true
            radius: avatar.width / 2 + 3
            lit: true
        }
    }

    // ── The frame of your own
    Loader {
        active: !root.classic
        sourceComponent: ShaderEffect {
            id: own
            readonly property var d: root.design ?? Frames.templates[0]
            readonly property var tones: Tags.colorsOf(own.d)
            readonly property real reach: 8 + 18 * (own.d.size ?? 55) / 100
            readonly property real room: own.reach + 14

            x: -own.room
            y: -own.room
            width: root.width + 2 * own.room
            height: root.height + 2 * own.room + 22

            readonly property vector2d size: Qt.vector2d(own.width, own.height)
            readonly property vector4d box: Qt.vector4d(own.room, own.room, root.width, root.height)
            readonly property vector3d face: Qt.vector3d(own.room + root.width / 2, own.room + avatar.y + avatar.height / 2, avatar.width / 2)
            readonly property real cutBox: Math.max(0, Frames.bannerShapes.indexOf(own.d.banner))
            readonly property real cutFace: Math.max(0, Frames.avatarShapes.indexOf(own.d.avatar))
            readonly property real style: Math.max(0, Frames.styles.indexOf(own.d.style))
            readonly property real t: turn.t * (own.d.speed ?? 100) / 100
            readonly property real wide: (own.d.width ?? 45) / 100
            readonly property real glow: (own.d.glow ?? 45) / 100
            readonly property real gems: (own.d.gems ?? 100) / 100
            readonly property bool hears: turn.on && (own.d.music ?? true)
            readonly property real act: own.hears ? Sound.act : 0
            readonly property real bass: own.hears ? Sound.bass : 0
            readonly property real beat: own.hears ? Sound.beat : -1
            readonly property real seed: 0.37
            readonly property vector4d l0: Sound.l0
            readonly property vector4d l1: Sound.l1
            readonly property vector4d l2: Sound.l2
            readonly property vector4d l3: Sound.l3
            readonly property color deep: own.tones[0]
            readonly property color light: own.tones[1]
            fragmentShader: Qt.resolvedUrl("../shaders/frame.frag.qsb")

            onHearsChanged: Sound.hold(own, own.hears, true)
            Component.onCompleted: Sound.hold(own, own.hears, true)
            Component.onDestruction: Sound.hold(own, false, true)
            Pulse {
                id: turn
                anchors.fill: parent
                want: root.play
            }
        }
    }
}
