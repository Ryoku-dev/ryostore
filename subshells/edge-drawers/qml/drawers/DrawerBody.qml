import QtQuick
import "look.js" as Look

// What every drawer's content is made of: its own page, its settings and its
// keys. This moves between them, and passes on what the drawer's window
// (Drawer.qml), or the quick view (content/Widget.qml), needs to know.
//
// `view` is the drawer's own page: an Item with `busy` (don't close on leave),
// `focusInput()`, and its heights without a set one: `implicitHeight` (now),
// `restHeight` (without what comes and goes) and `maxHeight`. With one it fills what it
// is given, down to `minHeight`. `settings` and `help` are data; see SettingsView.qml and
// HelpView.qml.
FocusScope {
    id: body

    required property var ctl
    property bool live: false        // the drawer is showing
    required property Item view
    property var settings: []
    property var help: []

    // the help of drawers with categories (CategoryRow.qml)
    readonly property var categoryHelp: ["Categories", [
        ["Ctrl+M, right click", "its menu: move it to a category, and more"],
        ["Ctrl+Shift+L / Ctrl+Shift+H, Ctrl+Tab", "the next category, or the one before"],
        ["Ctrl+1 to 9", "a category by its place; 1 is all"],
        ["Ctrl+Shift+N", "a new category"],
        ["Ctrl+Shift+M, right click its tab", "rename, move or delete the one shown, or add another"],
        ["Ctrl+Shift+D", "delete the one shown, with or without what is in it"],
        ["Double click, drag", "rename one, or change the order"]
    ]]

    readonly property bool busy: body.view.busy
    // settings and help are as tall as the page they replace, but at least as
    // tall as a todo list of five, and scroll inside that
    readonly property real pageHeight: Math.round(body.ctl.cfg.fontSize * 19) + 22
    // the height the user set, or 0 to go by the content
    readonly property real setHeight: body.ctl.cfg.height > 0 ? Math.max(body.view.minHeight, body.ctl.cfg.height - 2 * Look.PAD) : 0
    readonly property real mainHeight: body.setHeight || body.view.implicitHeight
    implicitHeight: body.ctl.page === "main" ? body.mainHeight : Math.max(body.mainHeight, body.pageHeight)
    readonly property real restHeight: body.setHeight || body.view.restHeight
    readonly property real maxHeight: Math.max(body.setHeight || body.view.maxHeight, body.pageHeight)

    function focusInput() {
        if (body.ctl.page === "settings") settingsView.forceActiveFocus();
        else if (body.ctl.page === "help") helpView.forceActiveFocus();
        else body.view.focusInput();
    }
    function show(page) { body.ctl.page = body.ctl.page === page ? "main" : page; }
    Connections {
        target: body.ctl
        function onPageChanged() { focusPage.restart(); }
    }
    Timer { id: focusPage; interval: 0; onTriggered: body.focusInput() }

    // keys every drawer has; Escape on settings or help goes back
    Keys.onPressed: event => {
        const ctrl = (event.modifiers & Qt.ControlModifier) && !(event.modifiers & (Qt.AltModifier | Qt.ShiftModifier));
        if (event.key === Qt.Key_F1 || (ctrl && event.key === Qt.Key_Slash)) body.show("help");
        else if (ctrl && event.key === Qt.Key_Comma) body.show("settings");
        else if (ctrl && event.key === Qt.Key_P) body.ctl.mode = body.ctl.mode === "pinned" ? "used" : "pinned";     // as the pin does
        else if (event.key === Qt.Key_Escape && body.ctl.page !== "main") body.ctl.page = "main";
        else return;
        event.accepted = true;
    }

    Item {
        anchors.fill: parent
        visible: body.ctl.page === "main"
        data: [body.view]
    }
    SettingsView {
        id: settingsView
        anchors.fill: parent
        visible: body.ctl.page === "settings"
        ctl: body.ctl
        own: body.settings
        minHeight: body.view.minHeight + 2 * Look.PAD
        autoHeight: body.view.restHeight + 2 * Look.PAD
    }
    HelpView {
        id: helpView
        anchors.fill: parent
        visible: body.ctl.page === "help"
        ctl: body.ctl
        own: body.help
    }
}
