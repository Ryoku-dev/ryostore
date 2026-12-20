import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services
import shell.barkit as Style
import "finder.js" as Finder

// One pill to search in. It stays a pill until you type, then the matches unfold
// below the field: apps first, then documents, other files and folders. Arrow down
// lists every app. A sum shows its result.
Item {
    id: root

    property bool open: false
    readonly property bool shown: root.open
    property string monitor: ""
    property string query: ""
    property bool browsing: false
    property int selected: 0
    // where the pointer rests; a list that opens or scrolls under it selects nothing
    property point rest: Qt.point(-1, -1)

    readonly property real fieldHeight: 56
    readonly property real rowHeight: 48
    readonly property real inset: 8
    readonly property int maxRows: 6

    readonly property var apps: DesktopEntries.applications.values.filter(app => !app.noDisplay && app.name)
    readonly property var sum: Finder.evaluate(root.query)
    readonly property bool unfolded: root.query.trim().length > 0 || root.browsing
    readonly property var rows: {
        if (!root.open || !root.unfolded)
            return [];
        const hits = Finder.search(root.apps, root.query).map(app => ({ app: app, file: null, sum: null }))
            .concat(Finder.files(root.found, root.query, 20).map(file => ({ app: null, file: file, sum: null })));
        return root.sum === null ? hits : [{ app: null, file: null, sum: root.sum }].concat(hits);
    }
    onQueryChanged: {
        root.selected = 0;
        pause.restart();
    }

    // Files come from fd, which skips hidden folders. The last answer stays and is
    // narrowed while you type, so the list does not flicker.
    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string needle: root.open ? Finder.needle(root.query) : ""
    readonly property bool searching: pause.running || fd.running
    property var found: []
    function look() {
        if (fd.running || root.needle === fd.asked)
            return;
        fd.asked = root.needle;
        if (fd.asked === "" || root.home === "") {
            root.found = [];
            return;
        }
        fd.command = ["fd", "--fixed-strings", "--ignore-case", "--type", "f", "--type", "d", "--max-results", "400",
            "--exclude", "node_modules", "--exclude", "Trash", "--", fd.asked, root.home];
        fd.running = true;
    }
    Timer { id: pause; interval: 120; onTriggered: root.look() }
    Process {
        id: fd
        property string asked: ""
        stdout: StdioCollector { id: lines }
        onRunningChanged: {
            if (fd.running)
                return;
            root.found = lines.text.split("\n").filter(line => line.length > 0);
            // the text went on while fd was busy
            if (!pause.running)
                root.look();
        }
    }

    function show(mon) {
        root.monitor = mon || Quickshell.screens[0]?.name || "";
        root.query = "";
        root.browsing = false;
        root.selected = 0;
        root.rest = Qt.point(-1, -1);
        // files may have changed since the last time
        root.found = [];
        fd.asked = "";
        root.open = true;
    }
    function hide() { root.open = false; }
    function toggle(mon) { if (root.open) root.hide(); else root.show(mon); }
    function stateDump() {
        return { open: root.open, monitor: root.monitor, query: root.query, resultCount: root.rows.length, selectedIndex: root.selected };
    }
    function step(by) {
        if (!root.unfolded) {
            root.browsing = by > 0;
            return;
        }
        const n = root.rows.length;
        if (n > 0)
            root.selected = (root.selected + by + n) % n;
    }
    function run(index, folder) {
        const row = root.rows[index];
        if (!row)
            return;
        if (row.app)
            AppLaunch.run(row.app, null);
        else if (row.file)
            Spawn.runApp(["xdg-open", folder ? row.file.parent : row.file.path], { label: "file" });
        else
            Quickshell.clipboardText = String(row.sum);
        root.hide();
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            readonly property bool here: root.open && root.monitor === win.modelData.name
            property real reveal: win.here ? 1 : 0
            Behavior on reveal { NumberAnimation { duration: Tokens.snap; easing.type: Tokens.ease } }

            screen: win.modelData
            visible: win.here || win.reveal > 0.001
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "pill-launcher"
            WlrLayershell.keyboardFocus: win.here ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            onHereChanged: if (win.here) { field.text = ""; Qt.callLater(() => field.forceActiveFocus()); }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: root.hide()
            }

            Style.StyleRect {
                id: plate
                readonly property int lines: root.unfolded ? Math.max(1, Math.min(root.maxRows, root.rows.length)) : 0

                width: Math.min(560, win.width - 32)
                height: root.fieldHeight + (plate.lines > 0 ? plate.lines * root.rowHeight + root.inset : 0)
                Behavior on height { NumberAnimation { duration: Tokens.snap; easing.type: Tokens.ease } }
                x: Math.round((win.width - plate.width) / 2)
                // the field keeps its place while the list grows below it
                y: Math.round(win.height * 0.28)
                radius: Theme.designRadius(root.fieldHeight / 2, Theme.cuts.small)
                color: Qt.rgba(Theme.surfaceContainerLow.r, Theme.surfaceContainerLow.g, Theme.surfaceContainerLow.b, 0.65)
                border.width: 1
                border.color: Qt.rgba(Theme.outlineVariant.r, Theme.outlineVariant.g, Theme.outlineVariant.b, 0.55)
                opacity: win.reveal
                scale: 0.96 + 0.04 * win.reveal
                transformOrigin: Item.Top

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }

                Text {
                    id: glass
                    x: 20
                    height: root.fieldHeight
                    verticalAlignment: Text.AlignVCenter
                    text: "search"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 22
                    color: Theme.primary
                }

                TextInput {
                    id: field
                    anchors { left: glass.right; leftMargin: 12; right: arrow.left; rightMargin: 8 }
                    height: root.fieldHeight
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    focus: true
                    color: Theme.onSurface
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.onPrimary
                    selectByMouse: true
                    font.family: Tokens.ui
                    font.pixelSize: 17
                    Accessible.role: Accessible.EditableText
                    Accessible.name: placeholder.text
                    onTextChanged: if (win.here) root.query = field.text
                    Keys.onPressed: event => {
                        const k = event.key;
                        if (k === Qt.Key_Escape) root.hide();
                        else if (k === Qt.Key_Return || k === Qt.Key_Enter) root.run(root.selected, (event.modifiers & Qt.ControlModifier) !== 0);
                        else if (k === Qt.Key_Down || k === Qt.Key_Tab) root.step(1);
                        else if (k === Qt.Key_Up || k === Qt.Key_Backtab) root.step(-1);
                        else return;
                        event.accepted = true;
                    }

                    Text {
                        id: placeholder
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        visible: field.text.length === 0
                        text: I18n.tr("Search")
                        color: Theme.onSurfaceVariant
                        font: field.font
                    }
                }

                // lists every app, for the mouse
                Rectangle {
                    id: arrow
                    width: 36
                    height: 36
                    x: plate.width - width - 10
                    y: (root.fieldHeight - height) / 2
                    radius: Theme.designRadius(height / 2, Theme.cuts.small)
                    color: Qt.rgba(Theme.onSurface.r, Theme.onSurface.g, Theme.onSurface.b, arrowArea.containsMouse ? 0.12 : 0)
                    Text {
                        anchors.centerIn: parent
                        text: "expand_more"
                        rotation: root.unfolded ? 180 : 0
                        Behavior on rotation { NumberAnimation { duration: Tokens.snap; easing.type: Tokens.ease } }
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 22
                        color: Theme.onSurfaceVariant
                    }
                    MouseArea {
                        id: arrowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.browsing = !root.unfolded;
                            field.text = "";
                        }
                    }
                }

                Item {
                    anchors { left: parent.left; right: parent.right; top: parent.top; bottom: parent.bottom
                        topMargin: root.fieldHeight; leftMargin: root.inset; rightMargin: root.inset; bottomMargin: root.inset }
                    clip: true

                    Text {
                        visible: root.unfolded && root.rows.length === 0 && !root.searching
                        x: 14
                        height: root.rowHeight
                        verticalAlignment: Text.AlignVCenter
                        text: I18n.tr("No matches")
                        color: Theme.onSurfaceVariant
                        font.family: Tokens.ui
                        font.pixelSize: 15
                    }

                    ListView {
                        id: list
                        anchors.fill: parent
                        model: root.rows
                        currentIndex: root.selected
                        boundsBehavior: Flickable.StopAtBounds
                        highlightMoveDuration: 0
                        onCurrentIndexChanged: list.positionViewAtIndex(list.currentIndex, ListView.Contain)

                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool current: row.index === root.selected
                            width: list.width
                            height: root.rowHeight
                            radius: Theme.designRadius(root.fieldHeight / 2 - root.inset, Theme.cuts.small)
                            color: row.current ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.16) : "transparent"

                            IconImage {
                                id: icon
                                visible: row.modelData.app !== null
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                implicitSize: 30
                                source: {
                                    const name = row.modelData.app ? String(row.modelData.app.icon || "") : "";
                                    return Icons.path(name, true) || Quickshell.iconPath(name || "application-x-executable", "application-x-executable");
                                }
                            }
                            Text {
                                visible: row.modelData.app === null
                                anchors.centerIn: icon
                                text: row.modelData.file ? row.modelData.file.icon : "="
                                color: Theme.primary
                                font.family: row.modelData.file ? "Material Symbols Rounded" : Tokens.ui
                                font.pixelSize: 24
                            }
                            Column {
                                anchors { left: icon.right; leftMargin: 14; right: hint.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                                Text {
                                    width: parent.width
                                    // keeps the ending of a long file name
                                    elide: row.modelData.file ? Text.ElideMiddle : Text.ElideRight
                                    textFormat: Text.PlainText
                                    text: row.modelData.app ? row.modelData.app.name : row.modelData.file ? row.modelData.file.name : String(row.modelData.sum)
                                    color: Theme.onSurface
                                    font.family: Tokens.ui
                                    font.pixelSize: 15
                                    font.weight: row.current ? Font.DemiBold : Font.Normal
                                }
                                Text {
                                    visible: row.modelData.file !== null
                                    width: parent.width
                                    elide: Text.ElideMiddle
                                    textFormat: Text.PlainText
                                    text: row.modelData.file ? row.modelData.file.parent.replace(root.home, "~") : ""
                                    color: Theme.onSurfaceVariant
                                    font.family: Tokens.ui
                                    font.pixelSize: 11
                                }
                            }
                            Text {
                                id: hint
                                visible: row.current
                                anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                                text: row.modelData.app || row.modelData.file ? "keyboard_return" : "content_copy"
                                color: Theme.onSurfaceVariant
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 18
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onPositionChanged: event => {
                                    const at = mapToItem(null, event.x, event.y);
                                    const moved = root.rest.x >= 0 && (Math.abs(at.x - root.rest.x) > 1 || Math.abs(at.y - root.rest.y) > 1);
                                    if (moved || root.rest.x < 0)
                                        root.rest = at;
                                    if (moved)
                                        root.selected = row.index;
                                }
                                onClicked: event => root.run(row.index, (event.modifiers & Qt.ControlModifier) !== 0)
                            }
                        }
                    }
                }
            }
        }
    }
}
