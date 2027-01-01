pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The AI programs: what they ask of you, how much of each limit is spent,
// and each of them with its shortcuts. A press opens one or brings it up.
Column {
    id: root

    spacing: 18

    Watching {
        panel: "ai"
        onLooking: on => Ai.watch(on)
    }

    PanelHeader {
        width: parent.width
        title: "AI"
        IconBtn {
            anchors.verticalCenter: parent.verticalCenter
            icon: "gear"
            iconSize: 16
            label: I18n.t("settings")
            onClicked: ShellState.openSettings("ai", "")
        }
    }

    // A question that comes up under a click was not meant by it.
    property double moved: 0
    Connections {
        target: Ai
        function onAsksChanged() {
            root.moved = Date.now();
        }
    }
    function press(what) {
        if (Date.now() - root.moved > 700)
            what();
    }

    // ── It waits for you
    Column {
        visible: Ai.asks.length > 0
        width: parent.width
        spacing: 10
        Repeater {
            model: Ai.asks
            delegate: Item {
                id: ask
                required property var modelData
                readonly property var ai: Ai.list.find(a => a.link === ask.modelData.from) ?? null
                width: root.width
                height: words.implicitHeight + 28

                Rectangle {
                    anchors.fill: parent
                    color: Theme.alpha(Theme.lift, 0.55)
                    border.width: 1
                    border.color: Theme.alpha(Theme.gold, 0.55)
                }
                Column {
                    id: words
                    x: 14
                    y: 14
                    width: parent.width - 28
                    spacing: 8

                    Row {
                        spacing: 10
                        AiMark {
                            anchors.verticalCenter: parent.verticalCenter
                            size: 20
                            mark: ask.ai?.mark ?? ""
                            icon: ask.ai?.icon ?? ""
                            name: ask.modelData.name
                            color: Theme.gold
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            width: words.width - 30
                            text: Ai.title(ask.modelData)
                            weight: Font.DemiBold
                        }
                    }
                    Txt {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: ask.modelData.name + ", " + I18n.t("aiIn").replace("%1", ask.modelData.place)
                        font.pixelSize: 13
                        color: Theme.text2
                    }
                    Rectangle {
                        visible: ask.modelData.what !== ""
                        width: parent.width
                        height: what.implicitHeight + 16
                        color: Theme.alpha(Theme.deepest, 0.6)
                        Txt {
                            id: what
                            x: 10
                            y: 8
                            width: parent.width - 20
                            text: Privacy.on ? I18n.t("contentHidden") : ask.modelData.what
                            font.family: Theme.mono
                            font.pixelSize: 13
                            wrapMode: Text.WrapAnywhere
                            maximumLineCount: 12
                        }
                    }
                    Row {
                        visible: reason.text !== ""
                        spacing: 8
                        Icon {
                            name: "warning"
                            size: 14
                            color: Theme.warning
                        }
                        Txt {
                            id: reason
                            width: words.width - 22
                            text: Ai.reason(ask.modelData)
                            font.pixelSize: 13
                            color: Theme.warning
                            wrapMode: Text.Wrap
                        }
                    }
                    Txt {
                        visible: ask.modelData.kind === "talk"
                        width: parent.width
                        text: I18n.t("aiTalkThere")
                        font.pixelSize: 13
                        color: Theme.text2
                        wrapMode: Text.Wrap
                    }
                    Flow {
                        visible: ask.modelData.kind !== "talk"
                        width: parent.width
                        spacing: 8
                        Btn {
                            ends: false
                            primary: true
                            icon: "check"
                            text: I18n.t("aiAllow")
                            visible: !Privacy.on
                            onClicked: root.press(() => Ai.answer(ask.modelData.id, "allow"))
                        }
                        Btn {
                            ends: false
                            text: I18n.t("aiFree")
                            visible: !Privacy.on
                            onClicked: root.press(() => Ai.free(ask.modelData.id))
                        }
                        Btn {
                            ends: false
                            icon: "x"
                            text: I18n.t("aiDeny")
                            onClicked: root.press(() => Ai.answer(ask.modelData.id, "deny"))
                        }
                    }
                }
            }
        }
    }

    // ── Limits
    Repeater {
        model: Ai.spent
        delegate: Reveal {
            id: limit
            required property var modelData
            required property int index
            readonly property var near: Ai.near(limit.modelData)
            readonly property var week: Ai.week(limit.modelData)
            width: root.width
            order: 1 + limit.index

            Item {
                width: parent.width
                height: Math.max(ring.visible ? ring.height : 30, side.implicitHeight)

                AiRing {
                    id: ring
                    visible: limit.modelData.list.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    size: 88
                    ai: limit.modelData.ai
                    near: limit.near?.pct ?? -1
                    week: limit.week?.pct ?? -1
                    dim: limit.modelData.old
                }
                AiMark {
                    visible: !ring.visible
                    x: 30
                    anchors.verticalCenter: parent.verticalCenter
                    size: 28
                    mark: limit.modelData.ai?.mark ?? ""
                    icon: limit.modelData.ai?.icon ?? ""
                    name: limit.modelData.ai?.name ?? ""
                }
                Column {
                    id: side
                    x: 108
                    width: parent.width - x
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    Item {
                        width: parent.width
                        height: 20
                        Txt {
                            anchors.left: parent.left
                            anchors.right: plan.left
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: limit.modelData.ai?.name ?? ""
                            font.pixelSize: 15
                            weight: Font.DemiBold
                        }
                        Txt {
                            id: plan
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: limit.modelData.plan
                            font.pixelSize: 12
                            color: Theme.text3
                        }
                    }
                    Repeater {
                        model: limit.modelData.list
                        delegate: Item {
                            id: win
                            required property var modelData
                            width: side.width
                            height: 19
                            Txt {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 92
                                text: I18n.cap(Ai.span(win.modelData.mins))
                                font.pixelSize: 13
                                color: Theme.text2
                            }
                            Txt {
                                x: 94
                                anchors.verticalCenter: parent.verticalCenter
                                text: win.modelData.pct + "%"
                                font.pixelSize: 15
                                weight: Font.DemiBold
                                color: win.modelData.pct >= 95 ? Theme.critical : win.modelData.pct >= 80 ? Theme.warning : Theme.text1
                            }
                            Txt {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                visible: win.modelData.reset > 0
                                text: I18n.t("aiRenewsShort").replace("%1", Ai.when(win.modelData.reset))
                                font.pixelSize: 13
                                color: Theme.text3
                            }
                        }
                    }
                    Txt {
                        readonly property var fast: limit.modelData.list.find(w => Ai.spentAt(w) > 0) ?? null
                        visible: text !== ""
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: limit.modelData.old ? I18n.t("aiOld").replace("%1", Ai.when(Ai.readAt[limit.modelData.id] ?? 0)) : limit.modelData.full ? I18n.t("aiFull") : fast ? I18n.t("aiPace").replace("%1", Ai.when(Ai.spentAt(fast))) : ""
                        font.pixelSize: 13
                        color: limit.modelData.old ? Theme.text3 : Theme.warning
                    }
                    Txt {
                        visible: limit.modelData.today > 0
                        width: parent.width
                        text: I18n.t("aiToday").replace("%1", Ai.tokens(limit.modelData.today))
                        font.pixelSize: 13
                        color: Theme.text3
                    }
                }
            }
        }
    }

    // ── Each of them
    Column {
        width: parent.width
        spacing: 2
        Txt {
            visible: Ai.looked && Ai.list.length === 0
            width: parent.width
            bottomPadding: 10
            text: I18n.t("aiNone")
            color: Theme.text2
            wrapMode: Text.Wrap
        }
        Repeater {
            model: Ai.list
            delegate: ListRow {
                id: row
                required property var modelData
                readonly property bool on: Ai.running.some(a => a.id === row.modelData.id)
                // What the button under the pointer does.
                property string told: ""
                width: root.width
                implicitHeight: 50
                onClicked: {
                    ShellState.close();
                    Ai.open(row.modelData, null);
                }

                AiMark {
                    id: mark
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    size: 24
                    mark: row.modelData.mark
                    icon: row.modelData.icon
                    name: row.modelData.name
                    color: row.hovered ? Theme.select : row.on ? Theme.text1 : Theme.text2
                }
                Column {
                    anchors.left: mark.right
                    anchors.leftMargin: 14
                    anchors.right: doors.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Txt {
                        width: parent.width
                        text: row.modelData.name
                        weight: Font.Medium
                    }
                    Txt {
                        width: parent.width
                        text: row.told !== "" ? row.told : row.on ? I18n.t("aiOn") : I18n.t(row.modelData.kind === "cli" || row.modelData.kind === "localcli" ? "aiTerminal" : row.modelData.kind === "local" ? "aiLocal" : "aiApp")
                        font.pixelSize: 12
                        color: row.told !== "" ? Theme.text1 : row.on ? Theme.gold : Theme.text3
                    }
                }
                Row {
                    id: doors
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Repeater {
                        model: row.modelData.doors
                        delegate: IconBtn {
                            id: door
                            required property var modelData
                            icon: door.modelData.icon
                            iconSize: 16
                            label: door.modelData.label
                            HoverHandler {
                                onHoveredChanged: row.told = hovered ? door.modelData.label : row.told === door.modelData.label ? "" : row.told
                            }
                            onClicked: {
                                ShellState.close();
                                Ai.open(row.modelData, door.modelData);
                            }
                        }
                    }
                }
            }
        }
    }

    // ── How far they may go unasked
    Column {
        visible: Ai.tied
        width: parent.width
        spacing: 8
        Txt {
            text: I18n.t("aiAuto")
            font.pixelSize: 15
            weight: Font.DemiBold
        }
        Seg {
            width: parent.width
            fill: true
            label: I18n.t("aiAuto")
            options: ["ask", "look", "most"].map(k => ({
                        label: I18n.t("aiAuto_" + k),
                        value: k
                    }))
            current: Settings.o.aiAuto
            onPicked: v => Settings.o.aiAuto = v
        }
        Txt {
            width: parent.width
            wrapMode: Text.Wrap
            text: I18n.t("aiAutoDesc_" + Settings.o.aiAuto) + (Ai.passed > 0 ? " " + I18n.many("aiPassed", Ai.passed) : "")
            font.pixelSize: 13
            color: Theme.text3
        }
    }
    Btn {
        visible: !Ai.tied && Ai.list.some(a => a.link !== "" && Ai.ties[a.link] === "off")
        width: parent.width
        size: 40
        ends: false
        icon: "bell"
        text: I18n.t("aiTieAsk")
        onClicked: ShellState.openSettings("ai", "secAiAsk")
    }
}
