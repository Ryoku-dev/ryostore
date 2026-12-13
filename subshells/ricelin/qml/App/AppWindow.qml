import QtQuick
import QtQuick.Controls as QQC
import Quickshell
import "../Singletons"
import "pages.js" as Pages
import "app.js" as App

FloatingWindow {
    id: win
    title: "Ricelin Settings"
    color: Theme.cardBot
    implicitWidth: 1000
    implicitHeight: 660
    minimumSize: Qt.size(720, 460)
    signal dismissed()
    readonly property real s: Flags.uiScale
    property string current: Pages.home
    property bool ready: false
    property string pendingKey: ""
    property var history: [Pages.home]
    property int historyIndex: 0

    Component.onCompleted: { App.shell = win; ready = true; }
    Component.onDestruction: if (App.shell === win) App.shell = null
    onClosed: dismissed()

    function openPage(id, key, tab) {
        if (!Pages.pages[id]) return;
        if (Pages.pages[id].handoff) {
            Quickshell.execDetached(["ryoku-shell", "hub", "open", Pages.pages[id].handoff]);
            return;
        }
        if (current === id && page.item) {
            if (key) page.item.reveal(key);
        } else {
            history = history.slice(0, historyIndex + 1).concat([id]);
            historyIndex = history.length - 1;
            pendingKey = key || "";
            current = id;
        }
    }
    function moveHistory(delta) {
        const next = historyIndex + delta;
        if (next < 0 || next >= history.length) return;
        historyIndex = next;
        pendingKey = "";
        current = history[next];
        scroller.contentY = 0;
    }
    function scrollToItem(item, flash) {
        const y = item.mapToItem(scroller.contentItem, 0, 0).y;
        scroller.contentY = Math.max(0, Math.min(scroller.contentHeight - scroller.height, y - 24 * s));
        if (flash && typeof item.flash === "function") item.flash();
    }
    function toast(message, kind) { toastItem.show(message, kind); }
    function focusHome() { sidebar.forceActiveFocus(); }

    Rectangle {
        id: topbar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 54 * win.s
        color: Theme.cardTop
        z: 3
        Text {
            x: 22 * win.s
            anchors.verticalCenter: parent.verticalCenter
            text: "設  Settings"
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 13 * win.s
            font.weight: Font.DemiBold
        }
        Row {
            x: 220 * win.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4 * win.s
            Repeater {
                model: [{glyph: "‹", delta: -1}, {glyph: "›", delta: 1}]
                Rectangle {
                    required property var modelData
                    width: 28 * win.s
                    height: width
                    radius: 8 * win.s
                    enabled: modelData.delta < 0 ? win.historyIndex > 0 : win.historyIndex < win.history.length - 1
                    color: navMouse.containsMouse && enabled ? Theme.frameBg : "transparent"
                    opacity: enabled ? 1 : 0.3
                    Text { anchors.centerIn: parent; text: parent.modelData.glyph; color: Theme.cream; font.pixelSize: 22 * win.s }
                    MouseArea { id: navMouse; anchors.fill: parent; hoverEnabled: true; onClicked: win.moveHistory(parent.modelData.delta) }
                }
            }
        }
        AppSearch {
            id: search
            anchors.right: parent.right
            anchors.rightMargin: 18 * win.s
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(320 * win.s, Math.max(0, parent.width - 330 * win.s))
            height: 34 * win.s
            s: win.s
            onChosen: entry => win.openPage(entry.page, entry.key, entry.tab)
            onLeave: win.focusHome()
        }
        Shortcut { sequence: "Ctrl+F"; onActivated: search.focusField() }
        Shortcut { sequence: "Alt+Left"; onActivated: win.moveHistory(-1) }
        Shortcut { sequence: "Alt+Right"; onActivated: win.moveHistory(1) }
    }
    AppSidebar {
        id: sidebar
        anchors.top: topbar.bottom
        anchors.bottom: parent.bottom
        width: 210 * win.s
        s: win.s
        current: win.current
        onPicked: id => { win.openPage(id, "", ""); scroller.contentY = 0; }
    }
    Flickable {
        id: scroller
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: topbar.bottom
        anchors.bottom: parent.bottom
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: page.height + 40 * win.s
        QQC.ScrollBar.vertical: AppScrollBar { s: win.s }
        Loader {
            id: page
            x: 24 * win.s
            width: Math.max(0, scroller.width - 48 * win.s)
            height: item ? item.implicitHeight : 0
            source: win.ready ? Pages.pages[win.current].file : ""
            onLoaded: if (win.pendingKey.length > 0) {
                const key = win.pendingKey;
                win.pendingKey = "";
                Qt.callLater(() => { if (page.item) page.item.reveal(key); });
            }
        }
    }
    AppToast {
        id: toastItem
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20 * win.s
        z: 2
    }
}
