pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Your name as the edition's own logo, for a moment after you come in: frozen
// letters on a plate of black ice under a compass and its star (nameice.frag);
// or a board of lacquer, cut and joined with gold, before the sun and a
// crossed sword and sheath (nameink.frag). Plates and crests are painted
// (assets/lock, made by tools/art/logo.py); the light on them is not.
Item {
    id: root

    property real k: 1
    // Seconds since it came, and when it is to be gone.
    property real at: 0
    property real until: 2.8
    readonly property string name: (Settings.o.profileName !== "" ? Settings.o.profileName : Quickshell.env("USER") ?? "").slice(0, 24)
    readonly property real gone: {
        const x = Math.max(0, Math.min(1, (root.at - root.until + 0.8) / 0.8));
        return x * x * (3 - 2 * x);
    }
    // A long name is made smaller, not cut.
    readonly property real fit: Math.min(1, 1150 / Math.max(1, words.width), (root.width / root.k - 570) / Math.max(1, words.width))

    height: 560 * root.k
    readonly property bool painted: board.status !== Image.Loading && boardmask.status !== Image.Loading && crown.status !== Image.Loading && crownmask.status !== Image.Loading

    component Painted: Image {
        property string file: ""
        // How wide it is on the screen at scale 1.
        property real wide: 1760
        visible: false
        asynchronous: true
        cache: false
        sourceSize.width: Math.max(16, Math.min(3200, Math.ceil(wide * root.k * Screen.devicePixelRatio)))
        source: root.visible && root.k > 0 ? Qt.resolvedUrl("../assets/lock/" + (Theme.ryoku ? "ryoku-" : "frost-") + file + ".jpg") : ""
    }
    Painted {
        id: board
        file: "plate"
    }
    Painted {
        id: boardmask
        file: "platemask"
    }
    Painted {
        id: crown
        wide: Theme.ryoku ? 721 : 471
        file: "crest"
    }
    Painted {
        id: crownmask
        wide: Theme.ryoku ? 721 : 471
        file: "crestmask"
    }

    // The words as they are; the shaders make the rest of them.
    Item {
        id: words
        visible: false
        width: said.implicitWidth + (Theme.ryoku ? 96 : 24)
        height: 150
        Txt {
            id: said
            x: Theme.ryoku ? 0 : 12 + said.font.letterSpacing / 2
            anchors.verticalCenter: parent.verticalCenter
            text: Theme.ryoku ? root.name : root.name.toUpperCase()
            font.pixelSize: Theme.ryoku ? 108 : 104
            font.letterSpacing: Theme.ryoku ? 3 : 13
            weight: Theme.ryoku ? Font.Black : Font.Bold
            color: "#ff0000"
        }
        Txt {
            visible: Theme.ryoku
            x: parent.width - 48 - width / 2
            anchors.verticalCenter: parent.verticalCenter
            text: Theme.cjk ? "印" : "✦"
            font.pixelSize: 74
            weight: Font.Bold
            color: "#00ff00"
        }
    }
    ShaderEffectSource {
        id: kept
        width: words.width
        height: words.height
        visible: false
        smooth: true
        mipmap: true
        // Drawn while it comes, then left as it is.
        live: root.at < 0.2
        textureSize: Qt.size(Math.ceil(words.width * 2), Math.ceil(words.height * 2))
        sourceItem: words
    }
    ShaderEffect {
        anchors.fill: parent
        blending: true
        readonly property vector2d size: Qt.vector2d(root.width / root.k, root.height / root.k)
        readonly property vector2d word: Qt.vector2d(words.width * root.fit, words.height * root.fit)
        readonly property real px: 1 / (root.k * Screen.devicePixelRatio)
        readonly property real at: root.at
        readonly property real gone: root.gone
        readonly property real fit: root.fit
        readonly property real gap: line.implicitWidth / 2 + 14
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        readonly property color gold: Theme.gold
        readonly property color deep: Theme.deepest
        readonly property var words: kept
        readonly property var plate: board
        readonly property var platemask: boardmask
        readonly property var crest: crown
        readonly property var crestmask: crownmask
        fragmentShader: Qt.resolvedUrl(Theme.ryoku ? "../shaders/nameink.frag.qsb" : "../shaders/nameice.frag.qsb")
    }
    Txt {
        id: line
        readonly property real come: Math.max(0, Math.min(1, (root.at - 0.75) / 0.7))
        anchors.centerIn: parent
        anchors.verticalCenterOffset: (Theme.ryoku ? 101 : 122) * root.k
        text: Theme.ryoku && Theme.cjk ? "おかえりなさい" : I18n.t("welcomeBack")
        font.pixelSize: 18
        font.letterSpacing: 5 + 7 * Math.pow(1 - line.come, 3)
        scale: root.k
        weight: Font.Medium
        color: Theme.light ? "#FBF3DC" : Theme.ryoku ? Theme.select : Qt.lighter(Theme.gold, 1.15)
        style: Text.Outline
        styleColor: Theme.alpha("#000000", 0.45)
        opacity: line.come * (1 - root.gone)
    }
}
