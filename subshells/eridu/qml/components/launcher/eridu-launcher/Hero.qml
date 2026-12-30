import QtQuick
import QtQuick.Effects
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The chosen app: its icon huge on a film strip in its colour, the facts card below.
Item {
    id: root
    property var entry: null
    property url icon: ""
    property var group: ({ label: "", tone: "#888888" })
    property color field: "#333333"
    property bool live: true
    property string word: ""
    property string glyph: ""           // what stands on the strip when there is no app
    signal openAsked(var action)

    readonly property string appId: entry ? Ryoku.Dock.canonicalId(entry.id) : ""
    readonly property int running: appId ? Ryoku.Dock.countFor(appId) : 0
    readonly property bool pinned: appId !== "" && Ryoku.Dock.pinnedOrStarter().includes(appId)
    readonly property var actions: Array.from(entry?.actions ?? []).slice(0, height > Look.px(900) ? 4 : 2)

    onEntryChanged: { slam.restart(); wipe.restart() }

    // ---- the film strip
    Item {
        id: strip
        width: Math.min(root.width * 0.66, Look.px(470)); height: root.height * 1.35
        x: (root.width - width) / 2 - Look.px(20); y: -root.height * 0.17
        rotation: 12
        Rectangle { anchors.fill: parent; color: Look.hair }
        Rectangle {
            anchors { fill: parent; leftMargin: Look.px(5); rightMargin: Look.px(5) }
            color: Qt.darker(root.field, 1.25)
            Behavior on color { ColorAnimation { duration: Look.swift } }
        }
        Column {
            x: Look.px(46); width: parent.width - x * 2
            spacing: Look.px(18)
            property real at: 0
            y: -(at % (cellH + spacing))
            readonly property real cellH: Look.px(330)
            NumberAnimation on at { from: 0; to: 100000; duration: 6500000; loops: Animation.Infinite; running: root.live && !Look.calm }
            Repeater {
                model: Math.ceil(strip.height / Look.px(348)) + 2
                Rectangle {
                    width: parent.width; height: Look.px(330); radius: Look.px(26)
                    color: root.field
                    Behavior on color { ColorAnimation { duration: Look.swift } }
                    Pattern { anchors.fill: parent; anchors.margins: Look.px(14); kind: "hatch"; strength: 0.08 }
                }
            }
        }
        Repeater {
            model: 2
            Column {
                id: holes
                required property int index
                x: index ? strip.width - width - Look.px(16) : Look.px(16)
                spacing: Look.px(20)
                Repeater {
                    model: Math.ceil(strip.height / Look.px(48))
                    Rectangle { width: Look.px(18); height: Look.px(28); radius: Look.px(5); color: Look.hair }
                }
            }
        }
        Item {
            anchors.fill: parent; anchors.margins: Look.px(5)
            clip: true
            Backdrop {
                anchors { left: parent.left; right: parent.right }
                y: -strip.height * 0.13; height: strip.height
                word: (root.entry?.name ?? root.word).toUpperCase()
                size: 210; tilt: -25
                tone: Look.alpha("#FFFFFF", 0.09)
                running: root.live
            }
        }
    }

    // ---- the icon, huge and tilted, with a flat shadow
    Item {
        id: big
        width: Math.min(root.height * 0.34, Look.px(360), root.width * 0.55); height: width
        x: strip.x + (strip.width - width) / 2
        y: Math.max(Look.px(90), (card.y - height) / 2 + Look.px(14))
        visible: root.entry !== null
        rotation: -9
        Image {
            id: art
            anchors.fill: parent
            source: root.icon
            sourceSize: Qt.size(720, 720)
            asynchronous: true; mipmap: true; smooth: true
            visible: false
        }
        MultiEffect { source: art; anchors.fill: art; anchors.leftMargin: Look.px(18); anchors.topMargin: Look.px(22); anchors.rightMargin: -Look.px(18); anchors.bottomMargin: -Look.px(22); colorization: 1; colorizationColor: "#000000"; brightness: -1; opacity: 0.45 }
        Image { anchors.fill: parent; source: root.icon; sourceSize: art.sourceSize; asynchronous: true; mipmap: true; smooth: true }
        NumberAnimation { id: slam; target: big; property: "scale"; from: 1.28; to: 1; duration: Look.swift; easing.type: Easing.OutBack }
    }

    Rectangle {
        visible: root.entry === null && root.glyph !== ""
        width: big.width * 0.72; height: width; radius: width / 2
        x: strip.x + (strip.width - width) / 2; y: (root.height - height) / 2
        color: Look.void_; border.width: Look.px(8); border.color: Look.rim
        Icon { anchors.centerIn: parent; name: root.glyph; size: parent.width * 0.5 / Look.s; renderType: Text.NativeRendering }
    }

    // ---- the facts
    Housing {
        id: card
        x: Look.px(34); width: root.width - Look.px(58)
        anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(34)
        height: info.implicitHeight + Look.px(52)
        visible: root.entry !== null
        Column {
            id: info
            x: Look.px(22); y: Look.px(16); width: parent.width - x * 2
            spacing: Look.px(6)
            Row {
                spacing: Look.px(8)
                Say { voice: "micro"; size: 13; text: I18n.tr("App info"); anchors.verticalCenter: parent.verticalCenter }
                Slab { visible: root.running > 0; width: Look.px(72); height: Look.px(18); radius: Look.px(4); lean: 0.3; color: Look.voltA; Say { anchors.centerIn: parent; voice: "act"; size: 10; color: Look.onVolt; text: I18n.tr("RUNNING") + (root.running > 1 ? " " + root.running : "") } }
            }
            Say {
                id: title
                width: parent.width; height: Look.px(60)
                voice: "title"; size: 48; font.weight: Font.ExtraBold
                fontSizeMode: Text.HorizontalFit; minimumPixelSize: Look.px(26)
                text: root.entry?.name ?? ""
            }
            Say {
                width: parent.width; height: Look.px(20); size: 14; color: Look.steel
                text: root.entry?.comment || root.entry?.genericName || I18n.tr("No notes on this one.")
            }
            Item { width: 1; height: Look.px(2) }
            Row {
                spacing: Look.px(8)
                Capsule {
                    height: Look.px(34); width: kind.implicitWidth + Look.px(44); rim: Look.px(3)
                    Rectangle { width: Look.px(10); height: width; radius: width / 2; color: root.group.tone; x: Look.px(14); anchors.verticalCenter: parent.verticalCenter }
                    Say { id: kind; x: Look.px(30); anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 13; text: root.group.label }
                }
                Capsule {
                    visible: !!root.entry?.runInTerminal
                    height: Look.px(34); width: term.implicitWidth + Look.px(30); rim: Look.px(3)
                    Say { id: term; anchors.centerIn: parent; voice: "act"; size: 13; text: I18n.tr("Terminal") }
                }
            }
            Item { width: 1; height: Look.px(6) }
            Repeater {
                model: root.actions
                Item {
                    id: option
                    required property var modelData
                    width: info.width; height: Look.px(36)
                    Accessible.role: Accessible.Button; Accessible.name: modelData.name
                    Rectangle { anchors.fill: parent; radius: height / 2; color: pick.flash > 0.02 ? Look.volt : pick.containsMouse ? Look.shell : Look.void_; border.width: 1; border.color: Look.panel }
                    Icon { x: Look.px(12); anchors.verticalCenter: parent.verticalCenter; name: "arrow_right"; size: 20; color: pick.flash > 0.02 ? Look.onVolt : Look.steel }
                    Say { x: Look.px(36); width: parent.width - x - Look.px(14); anchors.verticalCenter: parent.verticalCenter; size: 14; text: option.modelData.name; color: pick.flash > 0.02 ? Look.onVolt : Look.paper }
                    Press { id: pick; anchors.fill: parent; onActed: root.openAsked(option.modelData) }
                }
            }
            Item { width: 1; height: Look.px(4) }
            Item {
                width: parent.width; height: Look.px(52)
                Act {
                    height: parent.height; width: parent.width - pin.width - Look.px(10)
                    icon: "play_arrow"; primary: true
                    text: root.running > 0 ? I18n.tr("Open another") : I18n.tr("Open")
                    onClicked: root.openAsked(null)
                }
                Dial {
                    id: pin
                    anchors.right: parent.right; size: 52
                    icon: "keep"; on: root.pinned
                    tip: root.pinned ? I18n.tr("Unpin from the dock") : I18n.tr("Pin to the dock")
                    onClicked: Ryoku.Dock.togglePin(root.appId)
                }
            }
        }
        NumberAnimation { id: wipe; target: info; property: "opacity"; from: 0.2; to: 1; duration: Look.quick }
    }
}
