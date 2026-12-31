import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../kit"

// One poster of the series, drawn for a width of 496 and scaled to its place. Every number on it is this computer's.
Item {
    id: root
    property var p: Posters.all[0]
    property int number: 1
    property date now: new Date()
    property bool live: true                 // false for a quiet copy in a preview
    signal asked(string what)

    // ---- changing the sheet: the old one tears away slice by slice, the new one prints in
    property var shownP: p
    property int shownN: number
    property real printed: 1
    property real tear: 0
    onPChanged: if (live && !Look.still) change.restart(); else shownP = p
    onNumberChanged: if (!change.running) shownN = number
    SequentialAnimation {
        id: change
        onRunningChanged: Look.boil(root, running)
        ParallelAnimation { NumberAnimation { target: root; property: "printed"; to: 0; duration: 150; easing.type: Easing.InQuad } NumberAnimation { target: root; property: "tear"; to: 1; duration: 150 } }
        ScriptAction { script: { root.shownP = root.p; root.shownN = root.number } }
        ParallelAnimation { NumberAnimation { target: root; property: "printed"; from: 0; to: 1; duration: 420; easing.type: Easing.OutQuad } NumberAnimation { target: root; property: "tear"; from: 1; to: 0; duration: 620; easing.type: Easing.OutCubic } }
    }
    // every so often the picture slips for a moment
    function slip() { if (!Look.calm && !change.running) jolt.restart() }
    SequentialAnimation {
        id: jolt
        onRunningChanged: Look.boil(root, running)
        NumberAnimation { target: root; property: "tear"; to: 0.55; duration: 70 }
        PauseAnimation { duration: 190 }
        NumberAnimation { target: root; property: "tear"; to: 0; duration: 160 }
    }
    Component.onDestruction: Look.boil(root, false)
    Timer { interval: 23000 + Math.random() * 14000; repeat: true; running: root.live && !Look.calm && root.visible; onTriggered: root.slip() }

    // ---- depth: the layers answer the pointer by a few pixels
    HoverHandler { id: over; enabled: root.live }
    readonly property real mx: over.hovered && !Look.calm ? over.point.position.x / Math.max(1, width) - 0.5 : 0
    readonly property real my: over.hovered && !Look.calm ? over.point.position.y / Math.max(1, height) - 0.5 : 0
    property real dx: mx
    property real dy: my
    Behavior on dx { SmoothedAnimation { velocity: 1.6; duration: 420 } }
    Behavior on dy { SmoothedAnimation { velocity: 1.6; duration: 420 } }

    readonly property bool music: Ryoku.Media.present
    readonly property string track: music ? (Ryoku.Media.player.trackTitle || "") + (Ryoku.Media.player.trackArtist ? "   " + Ryoku.Media.player.trackArtist : "") : ""
    readonly property var q: shownP
    readonly property bool red: q.red === true
    readonly property color ink: red ? Look.red : Look.paper
    readonly property color stone: red ? "#E0302F" : Look.stone
    readonly property bool side: q.plan === "side"
    readonly property bool foot: q.plan === "foot"

    property real turn: 0.02
    Timer { interval: 50; repeat: true; running: root.live && (root.q.ring === true || root.q.halo === true) && root.visible && !Look.calm && (Ryoku.Media.playing || over.hovered); onTriggered: root.turn = (root.turn + 0.0018) % 1 }

    Rectangle { anchors.fill: parent; color: Look.ground }

    Item {
        id: sheet
        width: Look.px(496); height: root.height / scale
        scale: root.width / width; transformOrigin: Item.TopLeft
        readonly property real m: Look.px(24)
        readonly property real u: width / 496
        readonly property real fx: figure.x + figure.width / 2

        Marks { x: Look.px(10); y: Look.px(10); width: parent.width - 2 * x; height: parent.height - 2 * y; arm: Look.px(18); thick: Look.px(1.6); ink: Look.dim; open: root.tear * Look.px(6) }

        // ---- the line across the top
        Item {
            id: top
            x: sheet.m; y: Look.px(24); width: parent.width - 2 * x; height: Look.px(20)
            Say { voice: "micro"; size: 9.5; text: Ryoku.Session.user + "@" + Ryoku.Session.host; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { height: 1; color: Look.line; anchors.verticalCenter: parent.verticalCenter; x: Look.px(118); width: star.x - x - Look.px(12) }
            Spark { id: star; width: Look.px(15); anchors.centerIn: parent; ink: root.ink }
            Rectangle { height: 1; color: Look.line; anchors.verticalCenter: parent.verticalCenter; x: star.x + star.width + Look.px(12); width: no.x - x - Look.px(12) }
            Say { id: no; voice: "micro"; size: 9.5; text: I18n.tr("Workspace %1").arg(root.shownN); anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
        }

        // ---- behind the figure
        Rectangle {
            visible: root.q.block === true
            color: Look.blend(Look.ground, Look.paper, 0.16); x: sheet.width * 0.22; width: sheet.width * 0.78; y: sheet.height * 0.27; height: sheet.height * 0.34 * root.printed
            Hatch { anchors { left: parent.left; bottom: parent.bottom } width: Look.px(120); height: Look.px(11); ink: Look.dim }
        }
        Tunnel { visible: root.q.tunnel === true; x: sheet.width * 0.30; y: Look.px(62); width: sheet.width * 0.70 - sheet.m; height: sheet.height * 0.56; go: (root.tear + root.turn * 0) % 1; vy: 0.45 }
        Rectangle {
            visible: root.foot; width: sheet.width * 0.74; height: width; radius: width / 2; antialiasing: true
            anchors.horizontalCenter: parent.horizontalCenter; y: sheet.height * 0.10; color: Look.panel; border.width: 1; border.color: Look.line
        }

        Worn {
            id: head
            text: root.q.word; color: root.ink; tear: root.tear; shown: root.printed
            x: (root.side ? sheet.m + Look.px(2) : sheet.m) - root.dx * Look.px(7); y: (root.side ? sheet.height * 0.62 : root.foot ? sheet.height * 0.655 : Look.px(58)) - root.dy * Look.px(5)
            width: root.side ? sheet.height * 0.62 - Look.px(58) : sheet.width - 2 * sheet.m
            height: root.side ? sheet.width * 0.235 : root.foot ? sheet.height * 0.12 : sheet.height * 0.165
            transformOrigin: Item.TopLeft; rotation: root.side ? -90 : 0
            z: root.foot ? 3 : 0
        }
        Worn {
            visible: !root.side
            text: root.now.toLocaleDateString(Qt.locale(), "dddd"); voice: "wide"; color: Look.dim; tear: root.tear * 0.7; shown: root.printed; amount: Prefs.wear * 0.7
            x: sheet.m - root.dx * Look.px(4); width: head.width; height: sheet.height * 0.030; z: root.foot ? 3 : 0
            y: head.y + head.height + Look.px(9)
        }
        Orbit { id: far; visible: root.q.ring === true || root.q.halo === true; near: false; words: root.q.ring ? root.track || root.q.word : ""; phase: root.turn; x: near_.x; y: near_.y; width: near_.width; height: near_.height; rotation: near_.rotation }

        // ---- the figure
        Etching {
            id: figure
            source: Look.art(root.q.art); mode: root.q.mode; whole: true
            tear: Math.max(root.tear, 0) ; smear: root.q.smear || 0; shown: root.printed; light: root.stone; dark: Look.shade
            height: sheet.height * root.q.tall; width: Math.min(sheet.width * 1.25, height * aspect)
            x: sheet.width * root.q.x - width / 2 + root.dx * Look.px(12); y: sheet.height * root.q.y + root.dy * Look.px(8)
        }
        Orbit {
            id: near_
            visible: far.visible; near: true; words: far.words; phase: root.turn
            width: sheet.width * (root.q.ring ? 0.80 : 0.88); height: width * (root.q.ring ? 0.20 : 0.26); rotation: root.q.ring ? -7 : -14
            x: figure.x + figure.width / 2 - width / 2; y: figure.y + figure.height * (root.q.ring ? 0.21 : 0.42) - height / 2
        }
        // the foot of every sheet falls into the ground so the type on it stays readable
        Rectangle {
            y: sheet.height * 0.50; width: parent.width; height: sheet.height * 0.50
            gradient: Gradient { GradientStop { position: 0; color: Look.alpha(Look.ground, 0) } GradientStop { position: 0.42; color: Look.alpha(Look.ground, 0.72) } GradientStop { position: 0.62; color: Look.ground } }
        }

        // ---- a strip of type across the eyes: what plays, or the word of the day
        Item {
            visible: root.q.band === true || root.q.bar === true
            width: root.q.bar ? sheet.width * 0.52 : figure.width * 0.80; height: Look.px(root.q.bar ? 38 : 34)
            x: figure.x + figure.width / 2 - width / 2 + root.tear * Look.px(30); y: figure.y + figure.height * root.q.eye - height / 2
            Rectangle { anchors.fill: parent; color: root.q.bar ? Look.paper : Look.ground }
            Ticker { anchors.fill: parent; anchors.margins: Look.px(2); voice: root.q.bar ? "serif" : "wide"; size: root.q.bar ? 29 : 15; text: root.track || root.q.word; color: root.q.bar ? Look.ground : Look.paper; spread: root.q.bar ? Look.px(5) : Look.px(2); run: root.live && Ryoku.Media.playing }
        }

        // ---- small print under the figure
        Row {
            id: small
            anchors { left: parent.left; leftMargin: sheet.m; bottom: scope.top; bottomMargin: Look.px(12) } spacing: Look.px(12)
            visible: !root.foot
            Column {
                width: Look.px(104); spacing: Look.px(6)
                Globe { width: Look.px(30); ink: Look.ash; rate: root.live ? Math.min(20, Math.sqrt((Ryoku.Network.downBps + Ryoku.Network.upBps) / 20000)) : 0 }
                Say { voice: "micro"; size: 8.5; width: parent.width; text: Ryoku.Network.activeSsid || (Ryoku.Network.kind ? I18n.tr("Wired") : I18n.tr("Offline")) }
            }
            Rectangle { width: 1; height: parent.height; color: Look.line }
            Column {
                width: Look.px(232); spacing: Look.px(5); visible: Prefs.quotes; anchors.bottom: parent.bottom
                Say { width: parent.width; size: 10.2; weight: 520; color: Look.ash; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignJustify; lineHeight: 1.1; text: root.q.quote; elide: Text.ElideNone }
                Say { width: parent.width; voice: "micro"; size: 8.5; color: Look.dim; text: root.q.by + ", " + root.q.at; elide: Text.ElideNone }
            }
        }

        // ---- the date in stacked digits, right
        Column {
            anchors { right: parent.right; rightMargin: sheet.m } y: sheet.height * (root.foot ? 0.15 : 0.565); spacing: Look.px(1)
            Repeater {
                model: [String(root.now.getDate()).padStart(2, "0"), String(root.now.getMonth() + 1).padStart(2, "0"), String(root.now.getFullYear()).slice(2)]
                Say { required property string modelData; voice: "gothic"; size: 47; height: Look.px(44); verticalAlignment: Text.AlignVCenter; text: modelData; color: root.ink; anchors.right: parent.right }
            }
            Item { width: 1; height: Look.px(8) }
            Say { voice: "kanji"; size: 23; text: root.q.kanji.split("").join("\n"); anchors.right: parent.right; horizontalAlignment: Text.AlignHCenter; lineHeight: 0.95; textFormat: Text.PlainText }
        }

        // ---- the foot: the sound, the time, the printer's lines
        Item {
            id: scope
            anchors { left: parent.left; right: parent.right; margins: sheet.m; bottom: time.top; bottomMargin: Look.px(13) }
            height: Look.px(38)
            Marks { anchors.fill: parent; arm: Look.px(7); thick: 1; ink: Look.dim }
            Wave { anchors.fill: parent; anchors.margins: Look.px(8); anchors.leftMargin: Look.px(14); anchors.rightMargin: Look.px(14); ink: root.ink; on: root.live && visible && Ryoku.Media.playing }
        }
        Worn {
            id: time
            text: Prefs.hhmm(root.now); color: root.ink; amount: Prefs.wear * 0.6; tear: root.tear * 0.6
            x: sheet.m; anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(28); height: sheet.height * 0.098; width: Look.px(222)
        }
        Column {
            anchors { left: time.right; leftMargin: Look.px(16); right: parent.right; rightMargin: sheet.m; top: time.top }
            spacing: Look.px(6)
            Say { width: parent.width; wrapMode: Text.WordWrap; size: 8.6; color: Look.dim; lineHeight: 1.1; maximumLineCount: 3; text: root.q.what }
        }
        Barcode {
            id: code
            anchors { right: parent.right; rightMargin: sheet.m; bottom: time.bottom; left: time.right; leftMargin: Look.px(16) }
            height: Look.px(30); ink: root.ink; text: Qt.formatDateTime(root.now, "yyMMddHHmm")
        }

        Dust { anchors.fill: parent }

        MouseArea { x: figure.x; y: figure.y; width: figure.width; height: figure.height * 0.6; onClicked: root.slip() }
        MouseArea { anchors.fill: scope; cursorShape: Qt.PointingHandCursor; onClicked: Ryoku.Media.toggle() }
        MouseArea { anchors.fill: time; cursorShape: Qt.PointingHandCursor; onClicked: root.asked("calendar") }
    }
    onNowChanged: if (live) star.wink()
}
