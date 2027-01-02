pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "tray.js" as Tray
import "keys.js" as Keymap

// The tray drawer's page: the apps, or in their place one app's menu, a level
// at a time. There is no field: letters select by name.
FocusScope {
    id: root

    required property var ctl
    required property var tray
    property bool missing: false
    property bool live: false

    readonly property var cfg: root.ctl.cfg
    readonly property real fs: root.cfg.fontSize
    readonly property real rowH: Math.round(root.fs * 2.5)
    readonly property bool busy: false
    function focusInput() { root.forceActiveFocus(); }
    onLiveChanged: {
        if (root.live) { if (root.tray) root.tray.refresh(); return; }
        root.openKey = ""; root.selectedKey = ""; root.showHidden = false; root.typed = "";
    }

    // ── rows ──
    // an app, or an entry of the open menu under a row that leads back
    property bool showHidden: false
    readonly property var shown: root.tray ? root.tray.shown : []
    readonly property int hiddenCount: root.tray ? root.tray.entries.length - root.shown.length : 0
    onHiddenCountChanged: if (root.hiddenCount === 0) root.showHidden = false
    readonly property var apps: (root.showHidden && root.tray ? root.tray.entries : root.shown)
        .map(e => Object.assign({ more: e.hasMenu, faint: e.hidden }, e))
    readonly property var rows: root.inMenu
        ? [{ name: menu.title || root.openName, back: true }].concat(menu.rows.map(r => Object.assign({ faint: r.off }, r, { icon: Tray.sources(r.icon, {}) })))
        : root.apps

    // ── selection ──
    // an app by its key, so it stays on it when others come and go
    property string selectedKey: ""
    property int menuIndex: -1
    property bool menuFirst: false       // the first entry there is, once there is one
    readonly property int index: !root.inMenu ? root.apps.findIndex(e => e.key === root.selectedKey)
        : root.menuFirst ? Tray.step(root.rows, 0, 1) : root.menuIndex
    readonly property var current: root.rows[root.index] || null
    function select(i) {
        if (root.inMenu) { root.menuFirst = false; root.menuIndex = i; }
        else root.selectedKey = root.apps[i] ? root.apps[i].key : "";
        listView.show(i);
    }
    property string typed: ""
    Timer { id: typing; interval: 1000; onTriggered: root.typed = "" }

    // ── menus ──
    property string openKey: ""
    property string openName: ""
    readonly property bool inMenu: root.openKey !== "" && menu.depth > 0
    TrayMenu {
        id: menu
        handle: root.tray && root.openKey !== "" ? root.tray.menuOf(root.openKey) : null
        // the app quit, or took its menu away
        onHandleChanged: if (!menu.handle) Qt.callLater(root.checkMenu)
    }
    function checkMenu() { if (!menu.handle) root.openKey = ""; }
    function openMenu(row, byKey) {
        if (!row || !row.hasMenu) return;
        root.selectedKey = row.key;
        root.openName = row.name;
        root.openKey = row.key;
        root.atTop(byKey);
    }
    function atTop(byKey) { root.menuIndex = -1; root.menuFirst = byKey; root.typed = ""; listView.positionViewAtBeginning(); }
    function back(byKey) { if (menu.back()) root.atTop(byKey); else root.openKey = ""; }

    // ── doing ──
    // the app needs the keyboard, which a drawer opened by a key holds
    function done() { if (root.ctl.mode !== "pinned") root.ctl.close(); }
    function use(i, byKey) {
        const row = root.rows[i];
        if (!row || row.off) return;
        if (row.back) root.back(byKey);
        else if (root.inMenu) { if (menu.pick(i - 1)) { root.openKey = ""; root.done(); } else root.atTop(byKey); }
        else if (row.menuOnly) root.openMenu(row, byKey);
        else { root.tray.use(row.key); root.done(); }
    }
    function useSecond(row) { if (row && !root.inMenu) { root.tray.useSecond(row.key); root.done(); } }
    function hide(row) {
        const at = root.index;
        if (!row || root.inMenu || !root.tray.setHidden(row.key, !row.hidden)) return;
        if (root.index < 0 && at >= 0) root.select(Math.min(at, root.apps.length - 1));
    }
    function free() { return !root.inMenu; }
    readonly property var keys: [
        ["Apps", [
            { keys: "Up / Down, Ctrl+K / Ctrl+J", does: "select an app", run: at => root.select(at ? Tray.step(root.rows, root.index, 1) : root.index < 0 ? -1 : Tray.step(root.rows, root.index, -1)) },
            { also: "Letters", does: "select an app by its name" },
            { keys: "Enter", also: "click", does: "open it", when: root.free, run: () => root.use(root.index, true) },
            { keys: "Right, Ctrl+L, Ctrl+M", also: "right click", does: "show its menu", when: root.free, run: () => root.openMenu(root.current, true) },
            { keys: "Shift+Enter", also: "middle click", does: "its second action, if it has one", run: () => root.useSecond(root.current) },
            { keys: "Page Up / Page Down", also: "wheel over the icon", does: "scroll on it, such as for a volume", when: () => root.free() && !!root.current, run: at => root.tray.scroll(root.current.key, at ? -1 : 1) },
            { keys: "Ctrl+D", does: "bring it back, if it is hidden", when: () => root.free() && !!root.current && root.current.hidden, run: () => root.hide(root.current) },
            { keys: "Ctrl+D", does: "hide it", twice: () => root.free() && root.current ? root.current.key : "", run: () => root.hide(root.current) },
            { keys: "Ctrl+I", does: "list the hidden ones too", run: () => root.showHidden = !root.showHidden && root.hiddenCount > 0 }
        ]],
        ["Menus", [
            { keys: "Enter", does: "choose", when: () => root.inMenu, run: () => root.use(root.index, true) },
            { keys: "Right / Left, Ctrl+L / Ctrl+H", does: "into a submenu, and back", when: () => root.inMenu, run: at => { if (at) root.back(true); else if (root.current && root.current.more) root.use(root.index, true); } },
            { keys: "Backspace, Escape", does: "back", when: () => root.inMenu, run: () => root.back(true) },
            { keys: "Ctrl+M", does: "back to the apps", when: () => root.inMenu, run: () => root.openKey = "" }
        ]]
    ]
    Keys.onPressed: event => {
        if (Keymap.handle(event, root.keys, hint.sure)) return;
        const text = event.text.trim();
        if (text === "" || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier) || [Qt.Key_Escape, Qt.Key_Backspace, Qt.Key_Delete].indexOf(event.key) >= 0) return;
        root.typed += event.text; typing.restart();
        root.select(Tray.find(root.rows, root.typed, root.index));
        event.accepted = true;
    }

    // ── height ──
    // the apps decide it at rest; a menu may be taller, up to the rows allowed
    function heightOf(row) { return row.separator ? Math.round(root.rowH / 3) : root.rowH; }
    function fit(px) { return Math.max(root.rowH, Math.min(px, root.cfg.maxRows * root.rowH)); }
    readonly property real around: header.height + 8 + 6 + footer.height
    readonly property real noticeH: notice.visible ? notice.height + 8 : 0
    readonly property real restHeight: root.around + root.noticeH + root.fit(root.shown.length * root.rowH)
    implicitHeight: Math.max(root.restHeight, root.around + root.noticeH + root.fit(root.rows.reduce((sum, r) => sum + root.heightOf(r), 0)))
    readonly property real maxHeight: root.around + root.cfg.maxRows * root.rowH
    readonly property real minHeight: root.around + 2 * root.rowH

    Column {
        anchors.fill: parent
        spacing: 8

        DrawerHeader {
            id: header
            ctl: root.ctl
            title: "Tray"
            icon: "apps"
            PlainLabel {
                anchors.verticalCenter: parent.verticalCenter
                text: root.shown.length + (root.shown.length === 1 ? " app" : " apps")
                figure: true
                color: Theme.dim
                fs: root.fs - 1
            }
        }

        Notice {
            id: notice
            fs: root.fs
            text: root.tray ? root.tray.notice : ""
            onDismissed: root.tray.dismissNotice()
        }

        Card {
            width: parent.width
            height: Math.max(root.rowH, root.height - root.around - root.noticeH)
            ItemList {
                id: listView
                fs: root.fs
                objectName: "rows"
                anchors.fill: parent
                model: root.rows
                empty: root.missing ? "This Quickshell has no system tray" : root.hiddenCount > 0 ? "All hidden" : "No apps in the tray"
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool usable: !row.modelData.off
                    objectName: "row-" + row.index
                    width: listView.width
                    height: root.heightOf(row.modelData)

                    HoverHandler { id: hover }

                    Rectangle {
                        visible: row.modelData.separator === true
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 1
                        color: Theme.hair
                    }
                    RowPlate { id: back; visible: row.usable; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.index === root.index }
                    MouseArea {
                        anchors.fill: parent
                        enabled: row.usable
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: event => {
                            if (event.button === Qt.LeftButton) root.use(row.index, false);
                            else if (root.inMenu) return;
                            else if (event.button === Qt.RightButton) root.openMenu(row.modelData, false);
                            else root.useSecond(row.modelData);
                        }
                    }

                    TrayIcon {
                        id: icon
                        // an entry with neither icon nor mark starts where the others do
                        visible: !row.modelData.separator
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        size: root.fs + 5
                        sources: row.modelData.icon || []
                        symbol: row.modelData.back ? "chevron_left" : root.inMenu ? row.modelData.mark || "" : "apps"
                        ink: back.on(row.modelData.marked ? Theme.accent : Theme.dim)
                        opacity: row.modelData.faint ? 0.5 : 1
                        WheelHandler {
                            enabled: !root.inMenu
                            onWheel: event => root.tray.scroll(row.modelData.key, event.angleDelta.y / 120)
                        }
                    }
                    PlainLabel {
                        id: label
                        fs: root.fs
                        anchors.left: icon.right
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        // the name matters more than the note
                        width: Math.min(implicitWidth, end.x - x - 8)
                        text: row.modelData.name || ""
                        strong: row.modelData.back === true
                        color: row.modelData.faint ? back.softOn(Theme.faint) : back.on(row.modelData.attention ? Theme.accent : Theme.bright)
                    }
                    PlainLabel {
                        anchors.left: label.right
                        anchors.leftMargin: 8
                        anchors.right: end.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        visible: width > root.fs * 2
                        text: row.modelData.note || ""
                        color: back.softOn(Theme.faint)
                        fs: root.fs - 2
                    }
                    Row {
                        id: end
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        IconButton {
                            objectName: "hide-" + row.index
                            visible: !root.inMenu && hover.hovered
                            dark: back.lit
                            fs: root.fs - 2
                            text: row.modelData.hidden ? "visibility" : "visibility_off"
                            onClicked: root.hide(row.modelData)
                        }
                        IconButton {
                            objectName: "more-" + row.index
                            visible: row.modelData.more === true
                            dark: back.lit
                            fs: root.fs - 2
                            text: "chevron_right"
                            onClicked: if (root.inMenu) root.use(row.index, false); else root.openMenu(row.modelData, false)
                        }
                    }
                }
            }
        }

        Item {
            id: footer
            width: parent.width
            height: root.fs * 1.6
            Hint {
                id: hint
                anchors.left: parent.left
                anchors.right: hiddenLabel.visible ? hiddenLabel.left : parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                fs: root.fs - 2
                again: "Press again to hide it"
                usual: root.inMenu ? "Enter to choose, Left to go back"
                    : root.current ? "Enter open, Ctrl+M menu, Ctrl+D hide"
                    : "Type a name to select, F1 for keys"
            }
            Press {
                id: hiddenLabel
                objectName: "hidden"
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: root.hiddenCount > 0 && !root.inMenu
                fs: root.fs - 2
                text: "Hidden (" + root.hiddenCount + ")"
                on: root.showHidden
                onClicked: root.showHidden = !root.showHidden
            }
        }
    }
}
