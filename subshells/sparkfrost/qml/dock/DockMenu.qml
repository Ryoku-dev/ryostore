pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// What can be done with a program in the dock: its windows, its own actions,
// a new window, the pin, closing.
FocusScope {
    id: root

    property string key: ""
    signal done

    readonly property var item: Docked.itemOf(root.key)
    readonly property var wins: Docked.open[root.key] ?? []
    property int at: -1
    readonly property var steps: {
        const out = [], it = root.item, n = root.wins.length;
        const add = (text, icon, run, rule) => out.push({
                text: text,
                icon: icon,
                run: run,
                rule: rule === true
            });
        for (const [i, w] of root.wins.slice(0, 6).entries())
            add(Privacy.titles ? it.title + (n > 1 ? " " + (i + 1) : "") : w.title || it.title, "monitor", () => w.activate());
        const game = it.kind === "game" ? it.game : null;
        if (it.kind === "app" && it.entry) {
            // Many programs bring a "New window" of their own.
            const own = Array.from(it.entry.actions ?? []), has = n > 0 && own.some(a => /^new-?window$/i.test(String(a.id)));
            if (!has)
                add(I18n.t(n > 0 ? "dkAgain" : "lnOpen"), n > 0 ? "plus" : "arrowUpRight", () => Docked.again(root.key), n > 0);
            for (const a of own.slice(0, 5))
                add(a.name, "chevronRight", () => Apps.open(it, a));
            add(I18n.t(Docked.pinned(root.key) ? "dkUnpin" : "dkPin"), "star", () => Docked.pin(root.key), true);
        } else if (game && n === 0 && Hikari.stateOf(game.key) === "") {
            add(I18n.t("lnPlay"), "play", () => Apps.open(it, null));
        }
        const played = root.key.startsWith("game:") ? Hikari.stateOf(root.key.slice(5)) : "";
        if (game?.hikari && played !== "")
            add(I18n.t("hkStop"), "power", () => Hikari.stop(game), true);
        else if (n > 0)
            add(I18n.t(n > 1 ? "dkCloseAll" : "lnClose"), "x", () => Docked.closeAll(root.key));
        return out;
    }
    // Its last window is gone: nothing left to choose.
    onStepsChanged: if (root.steps.length === 0)
        Qt.callLater(root.done)
    implicitWidth: 248
    implicitHeight: list.y + list.height
    width: implicitWidth
    height: implicitHeight
    focus: true

    function run(i) {
        const s = root.steps[i];
        if (!s)
            return;
        root.done();
        s.run();
    }
    Keys.onPressed: e => {
        const n = root.steps.length;
        if (n === 0)
            return;
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab)
            root.at = (root.at + 1) % n;
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab)
            root.at = (root.at - 1 + n) % n;
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            root.run(Math.max(0, root.at));
        else
            return;
        e.accepted = true;
    }

    Txt {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, root.width)
        text: root.item.title
        font.pixelSize: 15
        weight: Font.DemiBold
        color: Theme.select
    }
    Column {
        id: list
        y: title.height + 10
        width: root.width
        spacing: 3

        Repeater {
            model: root.steps

            delegate: Item {
                id: step
                required property var modelData
                required property int index
                readonly property bool on: root.at === step.index
                width: list.width
                height: 32 + (step.modelData.rule && step.index > 0 ? 7 : 0)
                Accessible.role: Accessible.MenuItem
                Accessible.name: step.modelData.text

                Item {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 32

                    Rectangle {
                        anchors.fill: parent
                        color: step.on ? Theme.alpha(Theme.lift, 0.95) : Theme.alpha(Theme.raised, 0.5)
                        border.width: 1
                        border.color: step.on ? Theme.khaki : Theme.hairline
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
                        x: 11
                        anchors.verticalCenter: parent.verticalCenter
                        name: step.modelData.icon
                        size: 14
                        color: step.on ? Theme.select : Theme.gold
                    }
                    Txt {
                        x: 36
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 46
                        text: step.modelData.text
                        font.pixelSize: 13
                        color: step.on ? Theme.select : Theme.text1
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.at = step.index
                        onClicked: root.run(step.index)
                    }
                }
            }
        }
    }
}
