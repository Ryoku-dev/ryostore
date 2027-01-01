import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// One thing the player does and the keys for it. Inside Ryoku a press on the
// box waits for the keys and hands them to Ryoku; elsewhere it shows the
// command, to be put in your compositor's file. While it waits, the compositor
// leaves its own shortcuts alone, so a taken one is seen and said to be taken.
Item {
    id: root

    property string what: ""
    readonly property string keys: String(Settings.o.mpKeys?.[root.what] ?? "")
    readonly property bool waiting: box.activeFocus && root.asked
    property bool asked: false
    // Why the last press was no good, and what is held down so far.
    property string wrong: ""
    property string held: ""
    readonly property string said: root.wrong !== "" ? root.wrong : MiniPlayer.said.what === root.what ? MiniPlayer.said.text : ""
    onWaitingChanged: {
        root.held = "";
        if (root.waiting)
            root.wrong = "";
    }
    ShortcutInhibitor {
        window: root.QsWindow.window
        enabled: root.waiting
    }
    // The keyboard is never kept for long.
    Timer {
        running: root.waiting
        interval: 15000
        onTriggered: root.asked = false
    }

    implicitWidth: 410
    implicitHeight: 32 + (root.said !== "" ? 20 : 0)

    // Names as Ryoku's own shortcuts have them.
    readonly property var named: {
        const m = {}, put = (list, names) => list.forEach((k, i) => m[k] = names[i]);
        put([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter, Qt.Key_Tab, Qt.Key_Backtab, Qt.Key_Backspace], ["SPACE", "Return", "KP_Enter", "Tab", "Tab", "BackSpace"]);
        put([Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down, Qt.Key_PageUp, Qt.Key_PageDown, Qt.Key_Home, Qt.Key_End, Qt.Key_Insert, Qt.Key_Delete], ["Left", "Right", "Up", "Down", "Prior", "Next", "Home", "End", "Insert", "Delete"]);
        put([Qt.Key_Print, Qt.Key_Pause, Qt.Key_ScrollLock, Qt.Key_Menu], ["Print", "Pause", "Scroll_Lock", "Menu"]);
        put([Qt.Key_MediaPlay, Qt.Key_MediaTogglePlayPause, Qt.Key_MediaPause, Qt.Key_MediaNext, Qt.Key_MediaPrevious, Qt.Key_MediaStop, Qt.Key_VolumeUp, Qt.Key_VolumeDown, Qt.Key_VolumeMute], ["XF86AudioPlay", "XF86AudioPlay", "XF86AudioPause", "XF86AudioNext", "XF86AudioPrev", "XF86AudioStop", "XF86AudioRaiseVolume", "XF86AudioLowerVolume", "XF86AudioMute"]);
        return m;
    }
    // By their place on the keyboard: with Shift held these say another sign.
    readonly property var placed: ({
            20: "minus",
            21: "equal",
            34: "bracketleft",
            35: "bracketright",
            47: "semicolon",
            48: "apostrophe",
            49: "grave",
            51: "backslash",
            59: "comma",
            60: "period",
            61: "slash"
        })
    // The letters', for a keyboard that writes with others (Greek, Cyrillic).
    readonly property var lettered: {
        const m = {};
        [[24, "QWERTYUIOP"], [38, "ASDFGHJKL"], [52, "ZXCVBNM"]].forEach(r => Array.from(r[1]).forEach((c, i) => m[r[0] + i] = c));
        return m;
    }
    // The pad's keys with its lock off: they have other names then.
    readonly property var unlocked: ({
            [Qt.Key_Home]: "KP_Home",
            [Qt.Key_End]: "KP_End",
            [Qt.Key_Up]: "KP_Up",
            [Qt.Key_Down]: "KP_Down",
            [Qt.Key_Left]: "KP_Left",
            [Qt.Key_Right]: "KP_Right",
            [Qt.Key_PageUp]: "KP_Prior",
            [Qt.Key_PageDown]: "KP_Next",
            [Qt.Key_Insert]: "KP_Insert",
            [Qt.Key_Delete]: "KP_Delete",
            [Qt.Key_Clear]: "KP_Begin"
        })
    // And with it on.
    readonly property var pad: ({
            90: "KP_0",
            87: "KP_1",
            88: "KP_2",
            89: "KP_3",
            83: "KP_4",
            84: "KP_5",
            85: "KP_6",
            79: "KP_7",
            80: "KP_8",
            81: "KP_9",
            91: "KP_Decimal",
            86: "KP_Add",
            82: "KP_Subtract",
            63: "KP_Multiply",
            106: "KP_Divide"
        })
    function nameOf(e) {
        const at = e.nativeScanCode;
        if (e.modifiers & Qt.KeypadModifier && (root.unlocked[e.key] || root.pad[at]))
            return root.unlocked[e.key] ?? root.pad[at];
        if (root.named[e.key])
            return root.named[e.key];
        if (e.key >= Qt.Key_F1 && e.key <= Qt.Key_F24)
            return "F" + (e.key - Qt.Key_F1 + 1);
        if (e.key >= Qt.Key_A && e.key <= Qt.Key_Z || e.key >= Qt.Key_0 && e.key <= Qt.Key_9)
            return String.fromCharCode(e.key);
        if (at >= 10 && at <= 19)
            return String((at - 9) % 10);
        return root.placed[at] ?? root.lettered[at] ?? "";
    }
    readonly property var mods: ({
            [Qt.Key_Meta]: "SUPER",
            [Qt.Key_Super_L]: "SUPER",
            [Qt.Key_Super_R]: "SUPER",
            [Qt.Key_Control]: "CTRL",
            [Qt.Key_Alt]: "ALT",
            [Qt.Key_Shift]: "SHIFT"
        })
    function modsOf(e, down) {
        const own = root.mods[e.key] ?? "";
        return [["SUPER", Qt.MetaModifier], ["CTRL", Qt.ControlModifier], ["ALT", Qt.AltModifier], ["SHIFT", Qt.ShiftModifier]].filter(m => m[0] === own ? down : e.modifiers & m[1]).map(m => m[0]);
    }
    function take(e) {
        const mods = root.modsOf(e, true);
        if (root.mods[e.key]) {
            root.held = mods.join(" + ");
            root.wrong = "";
            return;
        }
        const key = root.nameOf(e);
        if (key === "") {
            root.wrong = I18n.t("mpOdd");
            return;
        }
        // Alone, or with Shift, what one writes with would be lost to every
        // program; keys nobody writes with may stand alone.
        const writes = !/^(F\d+|XF86.*|Insert|Print|Pause|Scroll_Lock|Menu|Prior|Next)$/.test(key);
        if (writes && mods.filter(m => m !== "SHIFT").length === 0) {
            root.wrong = I18n.t("mpAlone").replace("%1", key);
            return;
        }
        root.wrong = "";
        root.asked = false;
        MiniPlayer.bind(root.what, mods.concat([key]).join(" + "));
    }

    Txt {
        id: label
        anchors.right: box.left
        anchors.rightMargin: 12
        height: 32
        width: root.width - box.width - 12 - (MiniPlayer.binds ? 38 : 0)
        horizontalAlignment: Text.AlignRight
        text: I18n.t("mp_" + root.what)
        color: Theme.text2
    }
    Rectangle {
        id: box
        anchors.right: parent.right
        // Room for the cross, whether it is there or not.
        anchors.rightMargin: MiniPlayer.binds ? 38 : 0
        width: MiniPlayer.binds ? 190 : 230
        height: 32
        radius: 2
        color: Theme.well
        border.width: root.waiting ? 2 : 1
        border.color: root.waiting ? Theme.accent : mouse.containsMouse ? Theme.hoverEdge : Theme.hairline
        activeFocusOnTab: MiniPlayer.binds
        Accessible.role: Accessible.Button
        Accessible.name: label.text + " " + root.keys
        onActiveFocusChanged: if (!box.activeFocus)
            root.asked = false
        Keys.onPressed: e => {
            // Held down, the key that opened it is no answer.
            if (e.isAutoRepeat) {
                e.accepted = root.waiting;
                return;
            }
            if (!root.waiting) {
                if ((e.key === Qt.Key_Return || e.key === Qt.Key_Space) && !(e.modifiers & ~Qt.KeypadModifier)) {
                    root.asked = MiniPlayer.binds;
                    e.accepted = true;
                }
                return;
            }
            e.accepted = true;
            if (e.key === Qt.Key_Escape)
                root.asked = false;
            else
                root.take(e);
        }
        Keys.onReleased: e => {
            if (root.waiting && root.mods[e.key])
                root.held = root.modsOf(e, false).join(" + ");
        }
        Txt {
            anchors.fill: parent
            anchors.margins: 6
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideLeft
            text: !MiniPlayer.binds ? MiniPlayer.command(root.what) : root.waiting ? (root.held !== "" ? root.held + " + …" : I18n.t("mpPress")) : root.keys !== "" ? root.keys : I18n.t("mpNoKey")
            mono: !MiniPlayer.binds
            font.pixelSize: 13
            color: root.waiting ? Theme.accent : root.keys !== "" || !MiniPlayer.binds ? Theme.text1 : Theme.text3
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            enabled: MiniPlayer.binds
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                box.forceActiveFocus();
                root.asked = true;
            }
        }
    }
    IconBtn {
        id: clear
        visible: MiniPlayer.binds && root.keys !== ""
        anchors.right: parent.right
        icon: "x"
        iconSize: 15
        label: I18n.t("remove")
        onClicked: MiniPlayer.bind(root.what, "")
    }
    Txt {
        visible: root.said !== ""
        anchors.right: parent.right
        y: 32
        width: root.width
        horizontalAlignment: Text.AlignRight
        text: root.said
        font.pixelSize: 12
        color: Theme.warning
    }
}
