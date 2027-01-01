pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Settings → AI: the button, which programs are in its list, and what Claude
// Code and Codex may ask and do through the shell.
SettingsPage {
    id: root

    property real rowDelay: 0
    pageKey: "ai"
    title: "AI"
    desc: I18n.t("aiPageDesc")
    kana: "智"

    Component.onCompleted: Ai.watch(true)
    Component.onDestruction: Ai.watch(false)

    SettingsSection {
        key: "secAiHave"

        // Each one found: a press takes it out of the list or puts it back.
        Flow {
            id: found
            x: 20
            width: parent.width - 40
            topPadding: 14
            bottomPadding: 14
            spacing: 8
            readonly property real tile: (found.width - 2 * found.spacing) / 3
            Repeater {
                model: Ai.all
                delegate: Item {
                    id: tile
                    required property var modelData
                    readonly property bool kept: !Array.from(Settings.o.aiHidden).includes(tile.modelData.id)
                    width: found.tile
                    height: 52
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: tile.modelData.name
                    Accessible.checked: tile.kept
                    Keys.onSpacePressed: tile.flip()
                    Keys.onReturnPressed: tile.flip()
                    function flip() {
                        Ai.hide(tile.modelData.id, tile.kept);
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: tile.kept ? Theme.alpha(Theme.lift, 0.7) : "transparent"
                        border.width: 1
                        border.color: over.containsMouse || tile.activeFocus ? Theme.hoverEdge : tile.kept ? Theme.khaki : Theme.hairline
                    }
                    AiMark {
                        id: mark
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        size: 24
                        opacity: tile.kept ? 1 : 0.5
                        mark: tile.modelData.mark
                        icon: tile.modelData.icon
                        name: tile.modelData.name
                    }
                    Column {
                        anchors.left: mark.right
                        anchors.leftMargin: 12
                        anchors.right: tick.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        Txt {
                            width: parent.width
                            text: tile.modelData.name
                            weight: Font.Medium
                            color: tile.kept ? Theme.text1 : Theme.text3
                        }
                        Txt {
                            width: parent.width
                            text: I18n.t(tile.modelData.own ? "aiOwn" : tile.modelData.kind === "cli" || tile.modelData.kind === "localcli" ? "aiTerminal" : tile.modelData.kind === "local" ? "aiLocal" : "aiApp")
                            font.pixelSize: 12
                            color: Theme.text3
                        }
                    }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: tile.flip()
                    }
                    Icon {
                        id: tick
                        visible: !tile.modelData.own
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        name: tile.kept ? "check" : "plus"
                        size: 15
                        color: tile.kept ? Theme.gold : Theme.text3
                    }
                    IconBtn {
                        visible: tile.modelData.own
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "trash"
                        iconSize: 15
                        label: I18n.t("remove")
                        onClicked: Ai.forget(tile.modelData.id)
                    }
                }
            }
            Txt {
                visible: Ai.looked && Ai.all.length === 0
                width: found.width
                text: I18n.t("aiNone")
                color: Theme.text2
                wrapMode: Text.Wrap
            }
        }
        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "aiAdd"
            desc: I18n.t("aiAddDesc")
            Column {
                id: adding
                spacing: 8
                property var fits: {
                    const t = word.text.trim().toLowerCase();
                    if (t === "")
                        return Ai.guesses;
                    const have = Ai.all.map(a => a.entry?.id ?? "");
                    return Ai.entries.filter(e => !have.includes(e.id) && e.name.toLowerCase().includes(t)).slice(0, 6);
                }
                Row {
                    anchors.right: parent.right
                    spacing: 8
                    Field {
                        id: word
                        width: 270
                        placeholderText: I18n.t("aiAddHint")
                    }
                    Btn {
                        ends: false
                        enabledState: word.text.trim() !== ""
                        icon: "terminal"
                        text: I18n.t("aiAddCmd")
                        onClicked: {
                            const cmd = word.text.trim();
                            Ai.add({
                                cmd: cmd,
                                name: I18n.cap(cmd.split(" ")[0].split("/").pop())
                            });
                            word.text = "";
                        }
                    }
                }
                Flow {
                    visible: adding.fits.length > 0
                    width: 420
                    layoutDirection: Qt.RightToLeft
                    spacing: 8
                    Repeater {
                        model: adding.fits
                        delegate: Btn {
                            required property var modelData
                            ends: false
                            icon: "plus"
                            text: modelData.name
                            most: 200
                            onClicked: {
                                Ai.add({
                                    app: modelData.id,
                                    name: modelData.name
                                });
                                word.text = "";
                            }
                        }
                    }
                }
            }
        }
        SettingRow {
            index: 1
            baseDelay: root.rowDelay
            key: "barAi"
            desc: I18n.t("barAiDesc")
            OnOff {
                current: Settings.o.barAi
                onPicked: v => Settings.o.barAi = v
            }
        }
        SettingRow {
            off: !Settings.o.barAi
            index: 2
            baseDelay: root.rowDelay
            last: true
            key: "barAiPct"
            desc: I18n.t("barAiPctDesc")
            OnOff {
                current: Settings.o.barAiPct
                onPicked: v => Settings.o.barAiPct = v
            }
        }
    }

    SettingsSection {
        key: "secAiAsk"

        SettingRow {
            index: 0
            baseDelay: root.rowDelay
            key: "aiTie"
            desc: I18n.t("aiTieDesc")
            Column {
                spacing: 8
                Repeater {
                    model: [
                        {
                            who: "claude",
                            name: "Claude Code"
                        },
                        {
                            who: "codex",
                            name: "Codex"
                        }
                    ]
                    delegate: Row {
                        id: tie
                        required property var modelData
                        readonly property string now: Ai.ties[tie.modelData.who] ?? "none"
                        anchors.right: parent.right
                        spacing: 12
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: tie.modelData.name
                            color: tie.now === "none" ? Theme.text3 : Theme.text1
                        }
                        OnOff {
                            visible: tie.now === "on" || tie.now === "off"
                            label: tie.modelData.name
                            current: tie.now === "on"
                            onPicked: v => Ai.tie(tie.modelData.who, v)
                        }
                        Txt {
                            visible: tie.now === "none" || tie.now === "broken"
                            height: 32
                            text: I18n.t(tie.now === "none" ? "aiTieNone" : "aiTieBroken")
                            color: tie.now === "none" ? Theme.text3 : Theme.critical
                        }
                    }
                }
            }
        }
        SettingRow {
            off: !Ai.tied
            index: 1
            baseDelay: root.rowDelay
            key: "aiAuto"
            desc: I18n.t("aiAutoDesc_" + Settings.o.aiAuto)
            Seg {
                label: I18n.t("aiAuto")
                options: ["ask", "look", "most"].map(k => ({
                            label: I18n.t("aiAuto_" + k),
                            value: k
                        }))
                current: Settings.o.aiAuto
                onPicked: v => Settings.o.aiAuto = v
            }
        }
        SettingRow {
            index: 2
            baseDelay: root.rowDelay
            last: true
            key: "aiTell"
            desc: I18n.t("aiTellDesc")
            Column {
                spacing: 8
                Repeater {
                    model: ["ask", "done", "near", "new"]
                    delegate: Row {
                        id: tell
                        required property string modelData
                        anchors.right: parent.right
                        spacing: 12
                        enabled: Ai.tied || !["ask", "done"].includes(tell.modelData)
                        opacity: enabled ? 1 : 0.45
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("aiTell_" + tell.modelData)
                            color: Theme.text2
                        }
                        Seg {
                            label: I18n.t("aiTell_" + tell.modelData)
                            options: ["ntNo", "ntCard", "ntLoud"].map((k, i) => ({
                                        label: I18n.t(k),
                                        value: i
                                    }))
                            current: Alerts.mode("ai:" + tell.modelData)
                            onPicked: v => Alerts.set("ai:" + tell.modelData, v)
                        }
                    }
                }
            }
        }
    }
}
