pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import "../common"
import "../services"

// The Terminal: the game's ESC menu as a desktop menu. On the left the
// portrait arch over a banner and the ribbon; beside it the title tag, the
// name, an ID line and a bio box; then the profile rows, a grid of bare-icon
// shortcuts and the power row (two steps, like the game's confirm).
Column {
    id: root

    property string armed: ""
    Timer {
        interval: 5000
        running: root.armed !== ""
        onTriggered: root.armed = ""
    }
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            root.armed = "";
        }
    }

    spacing: root.low ? 9 : 14

    readonly property bool low: (ShellState.panelScreen?.height ?? 1080) < 860
    function run(action) {
        switch (action) {
        case "settings":
            ShellState.close();
            ShellState.openSettings("");
            return;
        case "cc":
        case "media":
        case "calendar":
        case "network":
        case "thermals":
        case "storage":
        case "gpu":
        case "tray":
        case "battery":
        case "ai":
            ShellState.toggle(action, ShellState.panelScreen, -1);
            return;
        case "terminal":
            ShellState.close();
            Quickshell.execDetached(Session.clean(Session.inTerminal([])));
            return;
        case "power":
            ShellState.close();
            ShellState.powerAsked("");
            return;
        case "lock":
            ShellState.close();
            Session.run("lock");
            return;
        default:
            ShellState.close();
            Quickshell.execDetached(Session.clean(["sh", "-c", action]));
        }
    }

    function labelFor(item) {
        if (item.label)
            return item.label;
        const run = String(item.run ?? "");
        if (run === "settings")
            return I18n.t("settings");
        if (run === "media")
            return I18n.t("music");
        if (run === "calendar")
            return I18n.t("calendar");
        if (run === "lock")
            return I18n.t("lock");
        if (run === "cc")
            return I18n.t("controlCenter");
        if (run === "network")
            return I18n.t("network");
        if (run.startsWith("xdg-open"))
            return I18n.t("files");
        return run.split(" ")[0];
    }

    // ── Header
    PanelTitle {
        width: root.width
        title: I18n.t("terminal")
    }

    // ── Profile
    Reveal {
        width: root.width
        order: 1

        Item {
            id: who
            width: root.width
            // Your portrait, or Ryoku's card of you.
            readonly property bool ryokuCard: RyokuCard.on
            // Room for what a sculpted frame wears on its top.
            readonly property real crown: !who.ryokuCard && Frames.current && Frames.current.style !== "burin" && (Frames.current.gems ?? 0) > 0 ? (root.low ? 10 : 18) : 0
            readonly property bool close: held.item?.close ?? false
            readonly property real side: who.ryokuCard ? 12 + 196 + 28 : arch.x + arch.width + 30
            height: who.ryokuCard ? thread.y + thread.height : Math.max(ribbon.y + ribbon.height, info.y + info.implicitHeight)
            // Where the words beside the picture end: level with its foot.
            readonly property real cardFoot: held.y + (root.low ? 132 : 196) * 880 / 630
            readonly property real foot: who.ryokuCard ? who.cardFoot : ribbon.y + ribbon.height

            // Beside the card when it is close: back to its place.
            MouseArea {
                anchors.fill: parent
                enabled: who.close
                onClicked: held.item.close = false
            }
            Loader {
                id: held
                active: who.ryokuCard
                x: who.close ? (who.width - width) / 2 : 12
                y: 14
                sourceComponent: RyokuCardView {
                    restWidth: root.low ? 132 : 196
                    closeWidth: root.low ? 250 : 340
                }
                Behavior on x {
                    NumberAnimation {
                        duration: Theme.t500
                        easing.type: Easing.OutCubic
                    }
                }
            }
            ProfileArch {
                id: arch
                visible: !who.ryokuCard
                x: 12
                y: 12 + who.crown
                play: ShellState.panelOpen && !who.ryokuCard
            }
            // From one to the other.
            GlyphBtn {
                z: 2
                visible: RyokuCard.offered && !Privacy.on
                anchors.right: parent.right
                y: info.y + nameTxt.y + (nameTxt.height - height) / 2
                opacity: info.opacity
                icon: who.ryokuCard ? "user" : "image"
                iconSize: 15
                label: I18n.t(who.ryokuCard ? "cardOurs" : "cardTheirs")
                onClicked: Settings.o.ryokuCard = !Settings.o.ryokuCard
            }
            Ribbon {
                id: ribbon
                visible: !who.ryokuCard
                anchors.horizontalCenter: arch.horizontalCenter
                y: arch.y + arch.height + 30
                text: Profile.ribbon
                design: Tags.ribbon
            }

            Column {
                id: info
                x: who.side
                y: 14 + who.crown
                width: root.width - x
                spacing: 10
                visible: opacity > 0
                opacity: who.close ? 0 : 1
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.t200
                    }
                }

                // The tag, as wide as the column.
                Item {
                    id: tagBox
                    width: parent.width
                    height: mainTag.height * mainTag.scale

                    TitleTag {
                        id: mainTag
                        x: (tagBox.width - width * scale) / 2
                        transformOrigin: Item.TopLeft
                        // A scene stands taller by itself.
                        readonly property real grown: (scene > 0 ? 1.70 : 1.75) * (root.low ? 0.85 : 1)
                        scale: grown * Math.max(0.6, Math.min(1, (Tags.current.size ?? 100) / 100))
                        // Its side pieces stay inside the panel.
                        readonly property real across: tagBox.width / grown - 2 * Math.max(0, over - 6)
                        room: across
                        atLeast: Math.floor(across)
                        text: Profile.titleTag
                        design: Object.assign({}, Tags.current, {
                            size: 100
                        })
                    }
                    // To its workshop.
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.Button
                        Accessible.name: I18n.t("secTags")
                        onClicked: ShellState.openSettings("identity", "secTags")
                    }
                }
                Flow {
                    id: tagRow
                    width: parent.width
                    visible: Tags.extras.length > 0
                    spacing: 8
                    Repeater {
                        model: Tags.extras
                        TitleTag {
                            room: tagRow.width
                            required property var modelData
                            text: Profile.titleTag
                            design: modelData
                        }
                    }
                }
                Txt {
                    id: nameTxt
                    width: parent.width - (RyokuCard.offered ? 38 : 0)
                    elide: Text.ElideRight
                    text: Profile.name
                    font.pixelSize: 24
                    weight: Font.DemiBold
                }
                Row {
                    id: idRow
                    spacing: 8

                    Txt {
                        text: I18n.t("idLabel")
                        font.pixelSize: 12
                        color: Theme.gold
                    }
                    Txt {
                        text: Profile.id
                        mono: true
                        font.pixelSize: 12
                        color: Theme.text1
                    }
                }
                Rectangle {
                    id: bioBox
                    // On a low screen an empty one gives its room away.
                    visible: !root.low || Profile.bio !== ""
                    width: parent.width
                    // Takes what room is left, so the last row ends level
                    // with the picture.
                    readonly property real spare: who.foot - info.y - tagBox.height - (tagRow.visible ? tagRow.height + 10 : 0) - nameTxt.height - idRow.height - rowsCol.height - 40
                    height: Math.max(48, bio.implicitHeight + 24, Math.min(120, spare))
                    radius: 14
                    color: Theme.alpha(Theme.raised, 0.9)
                    border.width: 1
                    border.color: Theme.hairline

                    Txt {
                        id: bio
                        anchors.fill: parent
                        anchors.margins: 12
                        wrapMode: Text.WordWrap
                        text: Profile.bio !== "" ? Profile.bio : I18n.t("noBio")
                        font.pixelSize: 13
                        color: Profile.bio !== "" ? Theme.text1 : Theme.text3
                    }
                }
                Column {
                    id: rowsCol
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: Profile.rows

                        // By id: a rebuilt row can be without a parent a moment.
                        delegate: Item {
                            id: row
                            required property var modelData
                            width: rowsCol.width
                            height: 26

                            Txt {
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.label
                                font.pixelSize: 13
                                color: Theme.gold
                            }
                            Txt {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, parent.width * 0.62)
                                horizontalAlignment: Text.AlignRight
                                text: row.modelData.value
                                font.pixelSize: 13
                                weight: Font.Medium
                                color: Theme.text1
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: 1
                                color: Theme.alpha(Theme.hairline, 0.7)
                            }
                        }
                    }
                }
            }
            // One thread under both the card and the words.
            CardThread {
                id: thread
                y: (who.close ? held.y + held.height : Math.max(held.y + held.height, info.y + info.implicitHeight)) + 12
                width: parent.width
                visible: who.ryokuCard
            }
        }
    }

    // ── Shortcuts
    SectionLabel {
        width: root.width
        text: I18n.t("shortcuts")
    }
    // The shortcuts are the stars of a constellation: metal nodes strung on
    // orbits that sway, with a light that travels from one to the next.
    Reveal {
        width: root.width
        order: 2

        Item {
            id: sky
            // Three abreast when that fills the rows, four otherwise.
            readonly property int columns: [3, 5, 6, 9].includes(sky.count) ? 3 : 4
            readonly property real cellW: width / columns
            // A little closer together on a low screen (1280 by 800).
            readonly property real cellH: root.low ? 75 : 92
            readonly property int count: (Settings.o.shortcuts ?? []).length
            readonly property int rows: Math.ceil(sky.count / sky.columns)
            width: root.width
            height: sky.rows * sky.cellH + 8

            // The thread's height over a row at x, px from the row's middle.
            function sway(x, row) {
                return (root.low ? 3 : 9) * Math.sin(x / sky.width * Math.PI * 1.5 + row * 2.2 + 0.5);
            }
            function at(row, x) {
                return 34 + row * sky.cellH + sky.sway(x, row);
            }

            Repeater {
                model: sky.rows
                Item {
                    id: thread
                    required property int index
                    anchors.fill: parent

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: Theme.alpha(Theme.text2, 0.55)
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathPolyline {
                                path: thread.strand(0, 0)
                            }
                        }
                        ShapePath {
                            strokeColor: Theme.alpha(Theme.text2, 0.20)
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathPolyline {
                                path: thread.strand(7, 1.1)
                            }
                        }
                        ShapePath {
                            strokeColor: Theme.alpha(Theme.text2, 0.20)
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathPolyline {
                                path: thread.strand(-7, 2.3)
                            }
                        }
                        ShapePath {
                            strokeColor: Theme.alpha(Theme.gold, 0.18)
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathPolyline {
                                path: thread.strand(13, 0.4)
                            }
                        }
                    }
                    // A strand beside the main one, crossing it at the nodes.
                    function strand(off, phase) {
                        const out = [];
                        for (let i = 0; i <= 48; i++) {
                            const x = sky.width * i / 48;
                            out.push(Qt.point(x, sky.at(thread.index, x) + off * Math.cos(x / sky.cellW * Math.PI + phase * 0.35)));
                        }
                        return out;
                    }
                    Star {
                        readonly property real u: (skyPulse.t * 0.09 + thread.index * 0.5) % 1
                        readonly property real px: sky.width * u
                        x: px - width / 2
                        y: sky.at(thread.index, px) - height / 2
                        size: 13
                        color: Theme.select
                        glow: 1
                        opacity: Math.sin(u * Math.PI)
                    }
                }
            }
            Pulse {
                id: skyPulse
                anchors.fill: parent
            }

            Repeater {
                model: Settings.o.shortcuts

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property int row: Math.floor(cell.index / sky.columns)
                    // A row that is not full stands in the middle.
                    readonly property int abreast: Math.min(sky.columns, sky.count - cell.row * sky.columns)
                    x: (cell.index % sky.columns + (sky.columns - cell.abreast) / 2) * sky.cellW
                    y: cell.row * sky.cellH + sky.sway(cell.x + sky.cellW / 2, cell.row)
                    width: sky.cellW
                    height: sky.cellH - 6
                    scale: mouse.pressed ? 0.95 : 1
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.t100
                        }
                    }

                    // The stars come out one after another.
                    Component.onCompleted: if (Theme.k > 0) {
                        cell.opacity = 0;
                        rise.start();
                    }
                    SequentialAnimation {
                        id: rise
                        PauseAnimation {
                            duration: Math.round((260 + cell.index * 70) * Theme.k)
                        }
                        ParallelAnimation {
                            NumberAnimation {
                                target: cell
                                property: "opacity"
                                to: 1
                                duration: Theme.t300
                            }
                            NumberAnimation {
                                target: node
                                property: "scale"
                                from: 0.3
                                to: 1
                                duration: Math.max(1, Theme.t500)
                                easing.type: Easing.OutBack
                            }
                        }
                    }

                    Sigil {
                        id: node
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 34 - radius
                        radius: 19
                        star: true
                        icon: cell.modelData.icon ?? "star"
                        iconSize: 19
                        hot: mouse.containsMouse
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: root.low ? 60 : 64
                        width: Math.min(implicitWidth, parent.width - 8)
                        horizontalAlignment: Text.AlignHCenter
                        text: root.labelFor(cell.modelData)
                        font.pixelSize: 12
                        weight: Font.Medium
                        color: mouse.containsMouse ? Theme.select : Theme.text1
                    }
                    Ripple {
                        id: cellRipple
                        size: 76
                        color: Theme.khaki
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: m => {
                            cellRipple.burst(m.x, m.y);
                            root.run(String(cell.modelData.run ?? ""));
                        }
                    }
                }
            }
        }
    }

    // ── Power: first click arms, second runs.
    Divider {
        width: root.width
    }
    Reveal {
        width: root.width
        order: 3

        Row {
            spacing: 8

            Repeater {
                model: [
                    {
                        key: "shutdown",
                        icon: "power"
                    },
                    {
                        key: "reboot",
                        icon: "reboot"
                    },
                    {
                        key: "logout",
                        icon: "logout"
                    }
                ]

                delegate: QuickToggle {
                    required property var modelData
                    width: (root.width - 16) / 3
                    implicitHeight: 78
                    icon: modelData.icon
                    text: root.armed === modelData.key ? I18n.t("confirm") : I18n.t(modelData.key)
                    on: root.armed === modelData.key
                    onClicked: {
                        if (root.armed === modelData.key)
                            Session.run(modelData.key);
                        else
                            root.armed = modelData.key;
                    }
                }
            }
        }
    }
}
