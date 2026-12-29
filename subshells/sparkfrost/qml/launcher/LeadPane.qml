pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The picked thing in full, in the launcher's right card: a game's art under
// its logo, or a program's icon in a turning medallion before the sun, with
// its number; what it is; and what can be done with it (Tab goes there).
Item {
    id: root

    property var item: null
    property var plate: null
    // Which one of the list it is.
    property int number: 1
    readonly property int pad: 16
    // The art gives way to the steps when there is little room.
    // The list of ways takes its place.
    property real stageHeight: root.plate?.inWays ? 0 : Math.max(96, Math.min(180, Math.round(root.height * 0.34)))
    readonly property var steps: root.plate?.steps ?? []
    Behavior on stageHeight {
        enabled: root.plate?.inWays !== undefined && Theme.k > 0
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }
    readonly property bool copied: root.item?.kind === "copy"
    readonly property bool wide: (root.item?.kind === "game" || root.copied) && String(root.item?.wide ?? "") !== ""
    readonly property string itemId: root.item?.id ?? ""

    // The words change at once; the sun comes up anew only when you stop on
    // something, not for each one passed on the way.
    property real lastPick: 0
    onItemIdChanged: {
        const now = Date.now(), passing = now - root.lastPick < 260;
        root.lastPick = now;
        if (Theme.k <= 0)
            return;
        if (!passing) {
            slide.restart();
            dawn.restart();
        } else if (!dawn.running)
            sun.rise = 1;
    }
    NumberAnimation {
        id: dawn
        target: sun
        property: "rise"
        from: 0.45
        to: 1
        duration: Theme.t500
        easing.type: Easing.OutCubic
    }
    NumberAnimation {
        id: slide
        target: body
        property: "x"
        from: 8
        to: 0
        duration: Theme.t200
        easing.type: Easing.OutCubic
    }

    Item {
        id: body
        width: root.width
        height: root.height
        visible: root.item !== null

        // ── Picture
        Item {
            id: stage
            readonly property real k: Math.min(1, stage.height / 150)
            x: root.pad
            y: root.pad - 6
            width: root.width - 2 * root.pad
            height: root.stageHeight
            clip: true
            opacity: Math.min(1, stage.height / 90)

            // Its number and how many there are, large and faint, one on
            // either side.
            Repeater {
                model: 2
                Txt {
                    required property int index
                    visible: !root.wide
                    x: (index === 0 ? 0.13 : 0.87) * stage.width - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -6
                    text: String(index === 0 ? root.number : (root.plate?.found ?? 0)).padStart(2, "0")
                    font.pixelSize: Math.round(Math.min(stage.height * 0.5, 64))
                    weight: Font.Light
                    color: Theme.alpha(Theme.text1, index === 0 ? 0.30 : 0.13)
                }
            }
            // A program's: Ryoku's sun coming up over the sea, or a star of ice
            // out of the clouds.
            ShaderEffect {
                id: sun
                anchors.fill: parent
                visible: !root.wide && GraphicsInfo.api !== GraphicsInfo.Software
                readonly property vector2d size: Qt.vector2d(width, height)
                readonly property real radius: stage.height * 0.40
                property real rise: 1
                readonly property real disc: Theme.ryoku ? 1 : 0
                readonly property real sea: root.plate?.full ? 1 : 0
                readonly property real t: pulse.t
                readonly property real bass: root.plate?.full && Settings.o.reaction !== "off" ? Math.min(1, Sound.bass * Sound.act) : 0
                readonly property color paper: Theme.deepest
                readonly property color ink: Theme.ryoku ? Theme.khaki : Theme.text2
                readonly property color fire: Theme.accent
                fragmentShader: Qt.resolvedUrl("../shaders/cardsun.frag.qsb")
            }
            Loader {
                anchors.centerIn: parent
                scale: stage.k * (Theme.ryoku ? 0.82 : 0.70)
                active: !root.wide
                sourceComponent: Item {
                    implicitWidth: 116
                    implicitHeight: 116
                    Rectangle {
                        anchors.centerIn: parent
                        width: 104
                        height: 104
                        radius: 52
                        color: Theme.alpha(Theme.deepest, 0.88)
                    }
                    Sigil {
                        anchors.centerIn: parent
                        radius: 52
                        bare: true
                        lit: true
                        icon: root.itemId
                        iconSize: 1
                    }
                    AppIcon {
                        anchors.centerIn: parent
                        item: root.item
                        size: 60
                        lit: true
                    }
                }
            }

            // A game's: its hero picture, drifting slowly, fading into the plate.
            Image {
                id: hero
                visible: root.wide
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                source: root.wide ? root.item.wide : ""
                sourceSize.height: 420
                fillMode: root.copied ? Image.PreserveAspectFit : Image.PreserveAspectCrop
                asynchronous: true
                scale: root.copied ? 1 : 1.08 + 0.03 * Math.sin(pulse.t * 0.21)
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.t300
                    }
                }
            }
            Rectangle {
                visible: root.wide
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop {
                        position: 0.35
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1
                        color: Theme.alpha(Theme.deepest, 0.85)
                    }
                }
            }
            Image {
                visible: root.wide && status === Image.Ready
                x: 14
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                width: parent.width * 0.56
                height: 64
                source: root.wide ? (root.item.logo ?? "") : ""
                sourceSize.width: 420
                fillMode: Image.PreserveAspectFit
                horizontalAlignment: Image.AlignLeft
                verticalAlignment: Image.AlignBottom
                asynchronous: true
            }
            Rectangle {
                visible: root.wide
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Theme.hairline
            }
            Pulse {
                id: pulse
                anchors.fill: parent
            }
        }

        // ── What it is
        Column {
            id: words
            x: root.pad
            y: stage.y + stage.height + 8
            width: root.width - 2 * root.pad
            spacing: 2

            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.item?.title ?? ""
                font.pixelSize: root.item?.kind === "sum" ? 28 : 19
                weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: root.height > 420 ? 2 : 1
                color: Theme.select
            }
            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.note !== "" ? root.note : (root.item?.about || root.item?.sub || "")
                visible: text !== ""
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: root.copied ? 6 : root.height > 420 || root.note !== "" ? 2 : 1
                color: root.note !== "" ? Theme.gold : Theme.text2
            }
        }

        // ── What to do with it
        ListView {
            id: acts
            x: root.pad
            y: words.y + words.height + 8
            width: root.width - 2 * root.pad
            // Whole lines only.
            height: Math.max(1, Math.floor((root.height - y - 13) / 35)) * 35 - 3
            clip: true
            spacing: 3
            boundsBehavior: Flickable.StopAtBounds
            Component.onCompleted: Theme.still(this)
            // A number, so a ticked way keeps its line and its place.
            model: root.steps.length
            readonly property int want: root.plate.inSteps ? root.plate.step : 0
            onWantChanged: acts.positionViewAtIndex(acts.want, ListView.Contain)
            onCountChanged: acts.positionViewAtIndex(Math.min(acts.want, acts.count - 1), ListView.Contain)

            delegate: Item {
                id: step
                required property int index
                readonly property var what: root.steps[step.index] ?? null
                readonly property bool on: root.plate.inSteps && root.plate.step === step.index
                readonly property bool ticks: step.what?.checked !== undefined
                width: ListView.view.width
                height: 32

                Rectangle {
                    anchors.fill: parent
                    color: step.on ? Theme.alpha(Theme.lift, 0.95) : (over.containsMouse ? Theme.hover : Theme.alpha(Theme.raised, 0.5))
                    border.width: 1
                    border.color: step.on ? Theme.khaki : (over.containsMouse ? Theme.hoverEdge : Theme.hairline)
                }
                Rectangle {
                    width: 2
                    height: step.on ? parent.height : 0
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.accent
                    Behavior on height {
                        NumberAnimation {
                            duration: Theme.t200
                            easing.type: Easing.OutCubic
                        }
                    }
                }
                Icon {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    name: step.what?.icon ?? "chevronRight"
                    size: 14
                    color: step.on ? Theme.select : Theme.gold
                }
                Txt {
                    x: 38
                    anchors.verticalCenter: parent.verticalCenter
                    width: end.x - 48
                    text: step.what?.text ?? ""
                    font.pixelSize: 13
                    color: step.on || step.what?.checked === true ? Theme.select : Theme.text1
                }
                Item {
                    id: end
                    x: parent.width - width - 10
                    width: step.ticks ? 16 : key.width
                    height: parent.height
                    Txt {
                        id: key
                        visible: !step.ticks
                        anchors.verticalCenter: parent.verticalCenter
                        text: step.index === 0 ? "Enter" : String(step.index + 1).padStart(2, "0")
                        mono: true
                        font.pixelSize: 10
                        color: step.on ? Theme.gold : Theme.text3
                    }
                    Rectangle {
                        visible: step.ticks
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        color: step.what?.checked === true ? Theme.alpha(Theme.accent, 0.9) : "transparent"
                        border.width: 1
                        border.color: step.what?.checked === true ? Theme.accent : Theme.alpha(Theme.khaki, 0.6)
                        Icon {
                            anchors.centerIn: parent
                            visible: step.what?.checked === true
                            name: "check"
                            size: 11
                            color: Theme.select
                        }
                    }
                }
                MouseArea {
                    id: over
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: step.what?.run()
                }
            }
        }
    }
    // More below than fits.
    Icon {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - 15 + 1.5 * Math.sin(pulse2.t * 2.2)
        visible: root.item !== null && !acts.atYEnd
        name: "chevronDown"
        size: 11
        color: Theme.gold
        Pulse {
            id: pulse2
            anchors.fill: parent
        }
    }
    // What the chosen way does; else the ways this program always opens.
    readonly property string note: {
        if (root.plate?.inWays)
            return root.steps[root.plate.step]?.note ?? "";
        const kept = root.item?.kind === "app" ? Apps.waysOf(root.item.id) : [];
        return kept.length > 0 ? I18n.t("lnWaysOn").replace("%1", kept.map(w => w.startsWith("ws:") ? I18n.t("lnWay_ws").replace("%1", w.slice(3)) : I18n.t("lnWay_" + w)).join(", ")) : "";
    }
}
