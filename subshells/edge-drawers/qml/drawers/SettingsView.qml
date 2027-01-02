pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "kit"
import "layout.js" as Layout
import "leader.js" as Leader
import "shared.js" as Shared

// A drawer's settings page. Every control goes through the drawer's DrawerCtl,
// which hands it to the set. Where the drawer sits is set in the Arrange view.
//
// A page is a list of rows, the ones every drawer has and then its `own`:
//   { heading, folds }          folds: a click shows or hides the rows under it,
//                               which are hidden at first
//   { key, label, type, ... }   changes the drawer's setting `key`
//     step     from, to, step, suffix; auto: where to start from when the
//              setting is 0, which means automatic and is one step below `from`
//     choice   options: [[value, label], ...]
//     toggle
//     text     placeholder; check(text) says what is wrong with it, or "";
//              apply(text, done) sets it instead, and calls done() with the same
//   { label, type: "action", run }
//   a row that is `shared` changes that setting for every drawer (shared.js)
// Any row can be `hidden` and have a `note`. Rows are kept by number, so hide
// one rather than leave it out.
FocusScope {
    id: root

    required property var ctl
    property var own: []
    property real minHeight: 0       // of the drawer, and what it is by itself
    property real autoHeight: 0
    readonly property var cfg: root.ctl.cfg
    readonly property real fs: root.cfg.fontSize

    readonly property var common: [
        { type: "action", label: "Turn drawers on or off, arrange…", run: () => root.ctl.openPane() },

        { heading: "All drawers", folds: true }
    ].concat(Shared.rows(root.cfg), [
        { type: "action", label: "Reset these for every drawer", run: () => root.ctl.resetShared() },
        { heading: "Look", folds: true },
        { type: "step", key: "gap", label: "Gap from screen edge", from: 0, to: 48, step: 2, suffix: " px" },
        { type: "step", key: "width", label: "Width", from: 260, to: 720, step: 20, suffix: " px" },
        { type: "step", key: "height", label: "Height", from: Math.ceil(root.minHeight / 20) * 20, to: 1200, step: 20, suffix: " px", auto: Math.round(root.autoHeight / 20) * 20 },
        { type: "step", key: "opacity", label: "Opacity", from: 40, to: 100, step: 5, suffix: "%" },
        { type: "step", key: "fontSize", label: "Text size", from: 10, to: 20, step: 1, suffix: " px" },

        { heading: root.cfg.strip ? "Edge strip" : "Hover zone" },
        { type: "text", key: "stripText", label: "Text on the strip", placeholder: root.ctl.name, max: Layout.TEXT_MAX, hidden: !root.cfg.strip },
        { type: "step", key: "stripLength", label: root.cfg.strip ? "Strip length" : "Hover zone length", from: Math.ceil(root.ctl.stripLeast / 20) * 20, to: 2000, step: 20, suffix: " px" },
        { type: "step", key: "hoverThickness", label: "Hover zone depth", from: 1, to: 40, step: 1, suffix: " px", hidden: root.cfg.strip }
    ])
    readonly property var rows: root.common.concat(root.own)

    // the groups that fold and are open now, by heading; the same in every drawer
    property var unfolded: Leader.state.unfolded
    function flip(heading) {
        root.unfolded = Leader.state.unfolded = Object.assign({}, root.unfolded, { [heading]: !root.unfolded[heading] });
        // a row that is gone can't stay the one the keys change
        if (root.current && !root.controls().includes(root.current)) root.current = null;
    }
    function folded(index) {
        let i = index - 1;
        while (i >= 0 && !root.rows[i].heading) i--;
        return !root.rows[index].heading && i >= 0 && !!root.rows[i].folds && !root.unfolded[root.rows[i].heading];
    }

    implicitHeight: head.height + 8 + body.implicitHeight

    // ── keyboard ──
    // Up/Down or Tab move between the visible settings, Left/Right change
    // one, Enter or Space flips a switch, steps a choice or types in a text
    property Item current: null
    function controls() {
        const out = [];
        for (let i = 0; i < list.count; i++) {
            const slot = list.itemAt(i);
            if (slot && slot.visible && slot.item.kbd === true) out.push(slot.item);
        }
        return out;
    }
    function moveBy(d) {
        const list = root.controls();
        if (list.length === 0) return;
        const at = list.indexOf(root.current);
        root.current = list[at < 0 ? (d > 0 ? 0 : list.length - 1) : Math.max(0, Math.min(list.length - 1, at + d))];
        // keep it in view
        const slot = root.current.parent.parent, y = slot.y, h = slot.height;
        if (y < flick.contentY) flick.contentY = y;
        else if (y + h > flick.contentY + flick.height) flick.contentY = y + h - flick.height;
    }
    onVisibleChanged: {
        if (root.visible) root.unfolded = Leader.state.unfolded;
        else { root.current = null; flick.contentY = 0; }
    }
    Keys.onPressed: event => {
        const ctrl = (event.modifiers & Qt.ControlModifier) && !(event.modifiers & (Qt.AltModifier | Qt.ShiftModifier));
        const k = event.key;
        if (k === Qt.Key_Down || k === Qt.Key_Tab || (ctrl && k === Qt.Key_J)) root.moveBy(1);
        else if (k === Qt.Key_Up || k === Qt.Key_Backtab || (ctrl && k === Qt.Key_K)) root.moveBy(-1);
        else if (root.current && (k === Qt.Key_Left || k === Qt.Key_Right || (ctrl && (k === Qt.Key_H || k === Qt.Key_L)))) root.current.nudge(k === Qt.Key_Right || k === Qt.Key_L ? 1 : -1);
        else if (root.current && (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space)) root.current.activate();
        else return;
        event.accepted = true;
    }
    // `label` is the row's; its controls lie beside the solid part, in their own colours
    component Mark: RowPlate {
        property Item label: null
        cfg: root.cfg
        selected: true
        split: label ? label.x + Math.min(label.width, label.implicitWidth) + 20 : 0
    }

    // ── controls ──
    // each takes its `row`; those that change a setting show its `value`
    component Heading: SectionLabel {
        required property var row
        cfg: root.cfg
        text: row.heading
        leftPadding: Theme.follows ? 6 : 0      // in line with its rows, on their card
        topPadding: 10
    }
    // a heading that shows or hides its rows: Right opens it, Left closes it
    component Fold: Item {
        id: fo
        required property var row
        readonly property bool kbd: true
        readonly property bool open: !!root.unfolded[fo.row.heading]
        function nudge(d) { if ((d > 0) !== fo.open) fo.activate(); }
        function activate() { root.flip(fo.row.heading); }
        width: parent ? parent.width : 0
        height: root.fs * 2.4
        Mark { id: fm; selected: root.current === fo; hovered: foma.containsMouse }
        Item {
            anchors.fill: parent
            anchors.rightMargin: root.fs * 2.4
            Heading {
                row: fo.row
                dark: fm.lit
                topPadding: 0
                leftPadding: 6
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: fo.open ? "expand_less" : "expand_more"
            color: fm.on(Theme.dim)
            font.family: Theme.icons
            font.pixelSize: root.fs + 5
        }
        MouseArea { id: foma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: fo.activate() }
    }
    component RowLabel: PlainLabel { cfg: root.cfg }
    component Stepper: Item {
        id: st
        required property var row
        readonly property real value: root.valueOf(st.row)
        readonly property bool kbd: true
        readonly property bool isAuto: st.row.auto !== undefined && st.value === 0
        function nudge(d) {
            const next = (st.isAuto ? st.row.auto : st.value) + d * st.row.step;
            const back = st.row.auto !== undefined && !st.isAuto && next < st.row.from;
            root.put(st.row, back ? 0 : Math.max(st.row.from, Math.min(st.row.to, next)));
        }
        function activate() { st.nudge(1); }
        width: parent ? parent.width : 0
        height: root.fs * 2.4
        Mark { id: stm; visible: root.current === st; label: stl }
        RowLabel { id: stl; color: stm.visible ? stm.on(Theme.bright) : Theme.bright; anchors.left: parent.left; anchors.leftMargin: 6; anchors.verticalCenter: parent.verticalCenter; text: st.row.label; width: parent.width - cells.width - 14 }
        Row {
            id: cells
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Repeater {
                model: ["remove", "", "add"]
                delegate: Item {
                    id: cell
                    required property string modelData
                    required property int index
                    width: cell.index === 1 ? root.fs * 5 : root.fs * 2
                    height: root.fs * 1.9
                    Plate { id: key; visible: cell.index !== 1; anchors.fill: parent; style: root.cfg.stripStyle; part: "chip"; hovered: cma.containsMouse }
                    RowLabel { visible: cell.index === 1; anchors.centerIn: parent; text: st.isAuto ? "Auto" : st.value + (st.row.suffix || "") }
                    Text {
                        visible: cell.index !== 1
                        anchors.centerIn: parent
                        text: cell.modelData
                        color: key.ink
                        font.family: Theme.icons
                        font.pixelSize: root.fs + 3
                    }
                    MouseArea {
                        id: cma
                        anchors.fill: parent
                        enabled: cell.index !== 1
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: st.nudge(cell.index === 0 ? -1 : 1)
                    }
                }
            }
        }
    }
    component Choice: Item {
        id: ch
        required property var row
        readonly property var value: root.valueOf(ch.row)
        readonly property var options: ch.row.options
        readonly property bool kbd: true
        readonly property int at: ch.options.findIndex(o => o[0] === ch.value)
        function pick(v) { root.put(ch.row, v); }
        function nudge(d) { const i = Math.max(0, Math.min(ch.options.length - 1, ch.at + d)); if (i !== ch.at) ch.pick(ch.options[i][0]); }
        function activate() { ch.pick(ch.options[(ch.at + 1) % ch.options.length][0]); }
        width: parent ? parent.width : 0
        height: root.fs * 2.4 + (wrap ? root.fs * 2.2 : 0)
        readonly property bool wrap: chips.implicitWidth > ch.width * 0.62
        Mark { id: chm; visible: root.current === ch; label: chl; head: ch.wrap ? root.fs * 2.4 - 2 : 0 }
        RowLabel { id: chl; color: chm.visible ? chm.on(Theme.bright) : Theme.bright; anchors.left: parent.left; anchors.leftMargin: 6; y: (root.fs * 2.4 - height) / 2; text: ch.row.label }
        Row {
            id: chips
            anchors.right: parent.right
            anchors.rightMargin: 4
            y: ch.wrap ? root.fs * 2.2 : (root.fs * 2.4 - height) / 2
            spacing: 4
            Repeater {
                model: ch.options
                delegate: Item {
                    id: chip
                    required property var modelData
                    readonly property bool sel: ch.value === chip.modelData[0]
                    width: chipText.implicitWidth + root.fs * 1.4
                    height: root.fs * 1.9
                    Plate { id: back; anchors.fill: parent; style: root.cfg.stripStyle; part: "chip"; chosen: chip.sel; hovered: chma.containsMouse }
                    RowLabel {
                        id: chipText
                        anchors.centerIn: parent
                        fs: root.fs - 1
                        text: chip.modelData[1]
                        color: back.ink
                    }
                    MouseArea {
                        id: chma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ch.pick(chip.modelData[0])
                    }
                }
            }
        }
    }
    // a row that does something: Enter, Space or a click
    component Action: Item {
        id: ac
        required property var row
        readonly property bool kbd: true
        function nudge(d) {}
        function activate() { ac.row.run(); }
        width: parent ? parent.width : 0
        height: root.fs * 2.4
        Mark { id: acm; visible: root.current === ac }
        RowLabel { anchors.left: parent.left; anchors.leftMargin: 6; anchors.verticalCenter: parent.verticalCenter; text: ac.row.label; color: acm.visible ? acm.on(Theme.accent) : Theme.accent }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ac.activate() }
    }

    component Toggle: Item {
        id: tg
        required property var row
        readonly property bool value: root.valueOf(tg.row) === true
        function pick(v) { root.put(tg.row, v); }
        readonly property bool kbd: true
        function nudge(d) { if ((d > 0) !== tg.value) tg.pick(d > 0); }
        function activate() { tg.pick(!tg.value); }
        width: parent ? parent.width : 0
        height: root.fs * 2.4
        Mark { id: tgm; visible: root.current === tg; label: tgl }
        RowLabel { id: tgl; color: tgm.visible ? tgm.on(Theme.bright) : Theme.bright; anchors.left: parent.left; anchors.leftMargin: 6; anchors.verticalCenter: parent.verticalCenter; text: tg.row.label; width: parent.width - sw.width - 14 }
        Item {
            id: sw
            readonly property bool own: root.cfg.stripStyle === "ryoku"
            // Ryoku's is as large as its style says, unless the row is too low for it
            readonly property real fit: picture.item ? Math.min(1, (tg.height - 2) / picture.item.height) : 1
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: picture.item ? picture.item.width * sw.fit : root.fs * 3.2
            height: picture.item ? picture.item.height * sw.fit : root.fs * 1.7
            Loader {
                id: picture
                scale: sw.fit
                transformOrigin: Item.TopLeft
                function show() { if (sw.own) picture.setSource("kit/RyokuSwitch.qml", { row: tg, hot: Qt.binding(() => flip.containsMouse) }); else picture.source = ""; }
                Component.onCompleted: picture.show()
            }
            onOwnChanged: picture.show()
            CyberSwitch { visible: !sw.own; anchors.fill: parent; on: tg.value; hot: flip.containsMouse }
            MouseArea {
                id: flip
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tg.pick(!tg.value)
            }
        }
    }

    // Enter keeps what is typed, unless the row's check refuses it; leaving the
    // field any other way brings back what was there
    component Entry: Item {
        id: en
        required property var row
        readonly property string value: root.valueOf(en.row)
        property string problem: ""
        readonly property bool kbd: true
        function nudge(d) {}
        function activate() { field.take(); field.selectAll(); }
        onValueChanged: field.text = en.value
        width: parent ? parent.width : 0
        height: root.fs * 5.1 + (wrong.visible ? wrong.height : 0)
        Mark { id: enm; visible: root.current === en; label: enl; head: root.fs * 2.4 - 2 }
        RowLabel { id: enl; color: enm.visible ? enm.on(Theme.bright) : Theme.bright; x: 6; y: (root.fs * 2.4 - height) / 2; text: en.row.label }
        Field {
            id: field
            x: 6; y: root.fs * 2.2
            width: parent.width - 12
            cfg: root.cfg
            text: en.value
            placeholder: en.row.placeholder || ""
            maximumLength: en.row.max || 32767
            onAccepted: {
                const typed = field.text.trim();
                en.problem = en.row.check ? en.row.check(typed) : "";
                if (en.problem !== "") return;
                root.forceActiveFocus();
                if (en.row.apply) en.row.apply(typed, wrong => { if (en) en.problem = wrong; });
                else root.ctl.set(en.row.key, typed);
            }
            onActiveChanged: if (!field.active) { field.text = en.value; en.problem = ""; }
            onKey: event => { if (event.key === Qt.Key_Escape) { root.forceActiveFocus(); event.accepted = true; } }
        }
        RowLabel {
            id: wrong
            x: 6; y: root.fs * 5
            visible: en.problem !== ""
            text: en.problem
            color: Theme.accent
            fs: root.fs - 2
        }
    }
    function valueOf(row) { return root.cfg[row.key]; }
    function put(row, value) { if (row.shared) root.ctl.setShared(row.key, value); else root.ctl.set(row.key, value); }

    PageHeader {
        id: head
        ctl: root.ctl
        title: "Settings"
        RowLabel {
            objectName: "reset"
            fs: root.fs - 1
            text: "Reset"
            color: resetMa.containsMouse ? Theme.accent : Theme.dim
            MouseArea { id: resetMa; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.ctl.resetSettings() }
        }
    }

    Card {
        cfg: root.cfg
        sheet: true
        pad: 4
        anchors.top: head.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        Flickable {
            id: flick
            anchors.fill: parent
            contentHeight: body.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: flick.contentHeight > flick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
    
            Column {
                id: body
                width: flick.width - 6
    
                Repeater {
                    id: list
                    model: root.rows.length
                    delegate: Column {
                        id: slot
                        required property int index
                        readonly property var row: root.rows[slot.index]
                        readonly property Item item: loader.item
                        objectName: "set-" + (slot.row.key || slot.row.label || slot.row.heading)
                        visible: !slot.row.hidden && !root.folded(slot.index)
                        width: body.width
                        Loader {
                            id: loader
                            width: parent.width
                            sourceComponent: slot.row.heading ? (slot.row.folds ? fold : heading)
                                : ({ action: action, step: step, choice: choice, toggle: toggle, text: text })[slot.row.type]
                        }
                        Component { id: heading; Heading { row: slot.row } }
                        Component { id: fold; Fold { row: slot.row } }
                        Component { id: action; Action { row: slot.row } }
                        Component { id: step; Stepper { row: slot.row } }
                        Component { id: choice; Choice { row: slot.row } }
                        Component { id: toggle; Toggle { row: slot.row } }
                        Component { id: text; Entry { row: slot.row } }
                        RowLabel {
                            leftPadding: 6
                            bottomPadding: 4
                            width: parent.width
                            visible: !!slot.row.note
                            text: slot.row.note || ""
                            wrapMode: Text.Wrap
                            color: Theme.faint
                            fs: root.fs - 2
                        }
                    }
                }
    
                Item { width: 1; height: 8 }
            }
        }
    }
}
