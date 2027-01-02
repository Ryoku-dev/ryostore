import QtQuick
import "look.js" as Look
import "keys.js" as Keymap

// What every drawer's content is made of: its own page, its settings and its
// keys. This moves between them, and passes on what the drawer's window
// (Drawer.qml) needs to know.
//
// `view` is the drawer's own page: an Item with `busy` (don't close on leave),
// `focusInput()`, and its heights without a set one: `implicitHeight` (now),
// `restHeight` (without what comes and goes) and `maxHeight`. With one it fills what it
// is given, down to `minHeight`. Its `keys` are data, see keys.js, and so are
// `settings`, see SettingsView.qml.
FocusScope {
    id: body

    required property var ctl
    property bool live: false        // the drawer is showing
    required property Item view
    property var settings: []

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
        if (body.ctl.page === "main") body.view.focusInput();
        else pages.item.focusInput();
    }
    function show(page) { body.ctl.page = body.ctl.page === page ? "main" : page; }
    Connections {
        target: body.ctl
        function onPageChanged() { focusPage.restart(); }
    }
    // not Qt.callLater, which would still call it when the drawer is gone
    Timer { id: focusPage; interval: 0; onTriggered: body.focusInput() }

    readonly property var keys: [["Drawer", [
        { also: "Click elsewhere", does: "close it" },
        // as the pin does
        { keys: "Ctrl+P", also: "the pin", does: "keep it open, or not", run: () => body.ctl.mode = body.ctl.mode === "pinned" ? "used" : "pinned" },
        { keys: "F1, Ctrl+/", does: "these keys", run: () => body.show("help") },
        { keys: "Ctrl+,", does: "settings", run: () => body.show("settings") },
        { keys: "Escape", does: "go back, then close", when: () => body.ctl.page !== "main", run: () => body.ctl.page = "main" }
    ]]]
    Keys.onPressed: event => Keymap.handle(event, body.keys)

    Item {
        anchors.fill: parent
        visible: body.ctl.page === "main"
        data: [body.view]
    }
    // Only while one of them is shown: in five drawers, kept, they took more memory than all the rest.
    // Help lists the keys of settings too, so they come together.
    Loader {
        id: pages
        anchors.fill: parent
        active: body.ctl.page !== "main"
        sourceComponent: Item {
            function focusInput() { (body.ctl.page === "settings" ? settingsView : helpView).forceActiveFocus(); }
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
                sections: body.view.keys.concat(body.keys, settingsView.keys, helpView.keys)
            }
        }
    }
}
