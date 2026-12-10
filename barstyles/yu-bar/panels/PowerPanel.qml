import QtQuick
import "../parts"
import "../lib/format.js" as Format

// Lock and suspend at a click; log out, restart and shut down are held, with the
// pointer or with Enter.
PanelBody {
    id: root

    objectName: "panel-power"
    title: root.look.tr("Power")
    width: 424
    spacing: 12
    topics: ["uptime"]

    // the three small tiles, then the two big ones
    property int current: 0
    property bool done: false
    // staggered entrance, 0 to 1
    property real entrance: root.look.enterMs > 0 ? 0 : 1
    NumberAnimation on entrance {
        running: root.look.enterMs > 0
        from: 0; to: 1
        duration: root.look.enterMs + 250
        easing.type: root.look.brutal ? Easing.Linear : Easing.OutCubic
    }
    function entered(i) { return Math.max(0, Math.min(1, root.entrance * 2 - i * 0.2)); }
    // Brutalismo cuts each tile in, in turn; the others let them rise
    function shownAt(i) { return root.look.brutal ? (root.entered(i) >= 0.5 ? 1 : 0) : root.entered(i); }
    function riseAt(i) { return root.look.brutal ? 0 : Math.round(10 * (1 - root.entered(i))); }

    function tiles() {
        const out = [];
        for (const row of [small, big])
            for (let i = 0; i < row.count; i++)
                out.push(row.itemAt(i));
        return out;
    }
    function run(id) {
        const backend = root.backend;
        root.desk.controller.close();
        backend.session(id);
    }
    // one action at a time
    function claim(index) {
        const all = root.tiles();
        all.forEach((t, i) => { if (i !== index) t.cancel(); });
        root.current = index;
    }
    function select(index) {
        const next = (index + 5) % 5;
        if (next !== root.current)
            root.tiles().forEach(t => t.cancel());
        root.current = next;
    }
    function halt() { root.tiles().forEach(t => t.halt()); }
    function cancel() {
        return root.tiles().filter(t => t.cancel()).length > 0;
    }
    function isEnter(event) { return event.key === Qt.Key_Return || event.key === Qt.Key_Enter; }
    function handleKey(event) {
        if (root.isEnter(event)) {
            if (!event.isAutoRepeat)
                root.tiles()[root.current].press();
            return true;
        }
        switch (event.key) {
        case Qt.Key_Left: root.select(root.current - 1); return true;
        case Qt.Key_Right:
        case Qt.Key_Tab: root.select(root.current + 1); return true;
        case Qt.Key_Backtab: root.select(root.current - 1); return true;
        case Qt.Key_Down: root.select(root.current < 3 ? (root.current < 2 ? 3 : 4) : root.current); return true;
        case Qt.Key_Up: root.select(root.current >= 3 ? (root.current === 3 ? 0 : 2) : root.current); return true;
        }
        return false;
    }
    function handleRelease(event) {
        if (!root.isEnter(event) || event.isAutoRepeat)
            return false;
        root.tiles()[root.current].release();
        return true;
    }

    // ── who and for how long ────────────────────────────────────────────
    Item {
        width: parent.width
        height: 64
        Item {
            id: avatar
            width: 64
            height: 64
            Rectangle {
                visible: root.look.brutal
                anchors.fill: parent
                radius: 4
                color: root.look.alpha(root.look.accent, 0.16)
                border.width: 2
                border.color: root.look.accent
            }
            Plate {
                visible: root.look.galdr
                anchors.fill: parent
                chamfer: 16
                fill: root.look.accent
            }
            Mark {
                visible: root.look.ink
                d: "M32 3A29 29 0 1 1 8 15"
                stroke: root.look.text
                line: 4
            }
            Text {
                anchors.centerIn: parent
                text: root.look.galdr ? "ᛈ" : "熊"
                color: root.look.galdr ? root.look.surface : root.look.brutal ? root.look.accentText : root.look.text
                font.family: root.look.galdr ? root.look.runes : root.look.serif
                font.pixelSize: root.look.galdr ? 34 : 30
                font.weight: Font.Bold
            }
        }
        Column {
            anchors { left: avatar.right; leftMargin: 18; right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 4
            Title {
                readonly property string name: root.backend.user.charAt(0).toUpperCase() + root.backend.user.slice(1)
                width: parent.width
                elide: Text.ElideRight
                look: root.look
                text: root.look.brutal ? name : root.look.caps(name)
                font.pixelSize: root.look.galdr ? 28 : root.look.ink ? 20 : 22
                font.letterSpacing: root.look.ink ? 3 : 0
            }
            Meta {
                readonly property var up: Format.uptime(root.backend.uptime)
                look: root.look
                label: root.backend.uptime > 0 ? root.look.tr(up.text, up.args) : ""
            }
        }
    }

    Row {
        spacing: 12
        Repeater {
            id: small
            model: [
                { id: "lock", label: root.look.tr("Lock"), icon: "lock", hold: 0 },
                { id: "suspend", label: root.look.tr("Suspend"), icon: "moon", hold: 0 },
                { id: "logout", label: root.look.tr("Log out"), icon: "logout", hold: 900 }
            ]
            delegate: HoldTile {
                required property var modelData
                required property int index
                objectName: "power-" + modelData.id
                width: (root.width - 24) / 3
                height: 96
                opacity: root.shownAt(index)
                transform: Translate { y: root.riseAt(index) }
                look: root.look
                actionId: modelData.id
                label: modelData.label
                farewell: root.look.tr("See you")
                icon: modelData.icon
                holdMs: modelData.hold
                chosen: root.current === index
                onEntered: if (!root.cancelWouldStop()) root.current = index
                onPressed: root.claim(index)
                onActivated: root.run(modelData.id)
            }
        }
    }
    // the pointer moving over another tile must not stop a hold made with keys
    function cancelWouldStop() { return root.tiles().some(t => t.progress > 0); }

    Row {
        spacing: 12
        Repeater {
            id: big
            model: [
                { id: "reboot", label: root.look.tr("Restart"), bye: root.look.tr("Be right back"),
                  icon: "restart", kanji: root.look.ink ? "巡" : "再", mark: "ᚱ", runes: "ᚱᛁᛊᛖᛏᛉᛒᛗ" },
                { id: "shutdown", label: root.look.tr("Shut down"), bye: root.look.tr("See you tomorrow"),
                  icon: "power", kanji: root.look.ink ? "休" : "終", mark: "ᛟ", runes: "ᚠᚢᚦᚨᚱᚲᚷᚹ" }
            ]
            delegate: HoldTile {
                required property var modelData
                required property int index
                objectName: "power-" + modelData.id
                width: (root.width - 12) / 2
                height: 230
                opacity: root.shownAt(index + 3)
                transform: Translate { y: root.riseAt(index + 3) }
                look: root.look
                big: true
                actionId: modelData.id
                label: modelData.label
                farewell: modelData.bye
                icon: modelData.icon
                kanji: modelData.kanji
                watermark: modelData.mark
                runes: modelData.runes
                hot: modelData.id === "shutdown"
                holdMs: 1400
                chosen: root.current === index + 3
                onEntered: if (!root.cancelWouldStop()) root.current = index + 3
                onPressed: root.claim(index + 3)
                onActivated: root.run(modelData.id)
            }
        }
    }
    Divider { look: root.look; width: parent.width }
    Meta {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        look: root.look
        label: root.look.tr("Hold to confirm · let go to cancel")
    }
}
