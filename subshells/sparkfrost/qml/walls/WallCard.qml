import QtQuick
import "../common"

// One wallpaper: a slab of ice, or a hanging scroll (wallcard.frag). The item
// is the card itself; what hangs over its edges is drawn round it.
Item {
    id: root

    property string thumb: ""
    property string sharp: ""
    // The same picture drawn in ink.
    property string ink: ""
    property real front: 0
    property real open: 1
    property real strike: 0
    property real far: 0
    property real seed: 0
    property real t: 0
    // On the desktop now.
    property bool worn: false
    property bool loved: false
    property bool chosen: false
    // Its film, while it is the one that plays, and how much of it shows.
    property Item film: null
    property bool plays: false
    property real live: root.plays && root.film ? 1 : 0
    Behavior on live {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300 * 1.5
        }
    }
    // How far beside the middle; the picture lies a little deeper than its frame.
    property real slide: 0
    property real sway: 0
    // The largest it gets, for the pictures' size.
    property real span: 860
    property real rise: 480
    readonly property real dots: Math.max(1, Screen.devicePixelRatio) * Theme.zoom
    // The colours take their own time, after it has come.
    property real wet: root.chosen ? 1 : 0
    Behavior on wet {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Math.max(1, Math.round((root.chosen ? 900 : 480) * Theme.k))
            easing.type: root.chosen ? Easing.OutQuad : Easing.OutCubic
        }
    }
    transform: Rotation {
        origin.x: root.width / 2
        origin.y: -30
        angle: root.sway
    }
    signal pressed
    signal entered

    Image {
        id: small
        visible: false
        source: root.thumb
        asynchronous: true
        smooth: true
        property real have: small.status === Image.Ready ? 1 : 0
        Behavior on have {
            enabled: small.status === Image.Ready
            NumberAnimation {
                duration: Theme.t300
            }
        }
    }
    Image {
        id: large
        visible: false
        source: root.sharp
        asynchronous: true
        cache: false
        mipmap: true
        // Never larger than it is shown.
        sourceSize.width: Math.min(1920, Math.ceil(root.span * root.dots))
        fillMode: Image.PreserveAspectFit
        property real have: large.status === Image.Ready ? 1 : 0
        Behavior on have {
            enabled: large.status === Image.Ready
            NumberAnimation {
                duration: Theme.t300
            }
        }
    }
    Image {
        id: drawing
        visible: false
        source: root.ink
        asynchronous: true
        cache: false
        mipmap: true
        sourceSize.width: Math.min(1280, Math.ceil(root.rise * root.dots * 1.7778))
        fillMode: Image.PreserveAspectFit
        property real have: drawing.status === Image.Ready ? 1 : 0
        Behavior on have {
            enabled: drawing.status === Image.Ready
            NumberAnimation {
                duration: Theme.t300
            }
        }
    }
    ShaderEffect {
        readonly property int side: 24
        readonly property int above: 40
        x: -side
        y: -above
        width: root.width + 2 * side
        height: root.height + above + 84
        readonly property vector2d full: Qt.vector2d(width, height)
        readonly property vector2d at: Qt.vector2d(side, above)
        readonly property vector2d size: Qt.vector2d(root.width, root.height)
        readonly property real kind: Theme.ryoku ? 1 : 0
        readonly property real front: root.front
        readonly property real wet: root.wet
        readonly property real slide: root.slide
        readonly property real drawn: drawing.have
        readonly property real open: root.open
        readonly property real strike: root.strike
        readonly property real have: small.have
        readonly property real crisp: large.have
        readonly property real ratio: small.implicitWidth > 0 ? small.implicitWidth / small.implicitHeight : 1.7778
        readonly property real ratio2: large.implicitWidth > 0 && large.implicitHeight > 0 ? large.implicitWidth / large.implicitHeight : ratio
        readonly property real seed: root.seed
        readonly property real t: root.t
        readonly property real far: Theme.light ? 0 : root.far
        readonly property color accent: Theme.accent
        // Lacquer, cloth and ink stay dark by day; the paper stays paper.
        readonly property color bone: Theme.light ? "#E6DED4" : Theme.text1
        readonly property color deep: Theme.light ? "#0A0909" : Theme.deepest
        readonly property vector4d shift: Theme.shift
        readonly property Item source: small
        readonly property Item sharp: large.have > 0 ? large : small
        readonly property real live: root.film ? root.live : 0
        readonly property Item film: root.film ?? small
        readonly property Item ink: drawing.have > 0 ? drawing : small
        fragmentShader: Qt.resolvedUrl("../shaders/wallcard.frag.qsb")
    }

    // The one on the desktop: a red seal pressed on the paper, or a star
    // frozen into the ice.
    Item {
        id: mark
        visible: root.worn && root.open > 0.95
        readonly property real s: 22 + 12 * root.front
        x: Theme.ryoku ? root.width - width - 10 - 12 * root.front : (root.width - width) / 2
        y: Theme.ryoku ? root.height - height - 28 - 12 * root.front : 12 + 6 * root.front
        width: mark.s
        height: mark.s
        property real press: 1
        scale: 1 + 0.9 * (1 - mark.press)
        opacity: mark.press
        onVisibleChanged: if (mark.visible && Theme.k > 0)
            stamp.restart()
        NumberAnimation {
            id: stamp
            target: mark
            property: "press"
            from: 0
            to: 1
            duration: Theme.t300
            easing.type: Easing.InCubic
        }
        Rectangle {
            visible: Theme.ryoku
            anchors.fill: parent
            radius: 3
            rotation: -3
            antialiasing: true
            color: Theme.accent
            Rectangle {
                anchors.fill: parent
                anchors.margins: 2.5
                radius: 2
                color: "transparent"
                antialiasing: true
                border.width: 1
                border.color: Theme.alpha("#FFF6EA", 0.8)
            }
            // "Hung", as a scroll is.
            Txt {
                anchors.centerIn: parent
                visible: Theme.cjk
                text: "掛"
                font.pixelSize: mark.s * 0.6
                weight: Font.Bold
                color: "#FFF6EA"
            }
            Icon {
                anchors.centerIn: parent
                visible: !Theme.cjk
                name: "check"
                size: mark.s * 0.6
                color: "#FFF6EA"
            }
        }
        Star {
            visible: !Theme.ryoku
            anchors.centerIn: parent
            size: mark.s
            stretchY: 1.35
            color: Theme.select
            glow: 0.8
        }
    }
    Icon {
        visible: root.loved && root.open > 0.95
        x: 14 + 14 * root.front
        y: Theme.ryoku ? 9 + 4 * root.front : root.height - height - 14 - 6 * root.front
        name: "star"
        size: 15
        color: Theme.warmGold
    }
    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        onTapped: root.pressed()
        onDoubleTapped: root.entered()
    }
}
