pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// A page to write on, one per tab. Kept as it is typed.
Pane {
    id: root
    readonly property bool writing: page.activeFocus
    rawStatus: true
    status: (root.writing ? "-- " + Tui.say(Translation.tr("Writing")) + " --  " : "") + page.lineCount + "L " + page.length + "C"
    hints: "i " + Translation.tr("Write") + "  ←→ " + Translation.tr("Next note") + "  n " + Translation.tr("New")
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_I: case Qt.Key_Return: case Qt.Key_Enter: page.forceActiveFocus(); return true
        case Qt.Key_Right: case Qt.Key_L: Notepad.switchTab((Notepad.currentTab + 1) % Notepad.tabs.length); return true
        case Qt.Key_Left: case Qt.Key_H: Notepad.switchTab((Notepad.currentTab + Notepad.tabs.length - 1) % Notepad.tabs.length); return true
        case Qt.Key_N: Notepad.addTab(""); page.forceActiveFocus(); return true
        case Qt.Key_Down: case Qt.Key_J: scroll.contentY = Math.min(Math.max(0, scroll.contentHeight - scroll.height), scroll.contentY + Tui.ch); return true
        case Qt.Key_Up: case Qt.Key_K: scroll.contentY = Math.max(0, scroll.contentY - Tui.ch); return true
        }
        return false
    }
    Row {
        id: tabs
        visible: !root.desk || Notepad.tabs.length > 1
        Repeater {
            model: Notepad.tabs.length
            TButton {
                required property int index
                plain: true
                raw: true
                focusable: false
                label: Tui.pad(String(Notepad.tabs[index]?.title || index + 1), Math.min(12, String(Notepad.tabs[index]?.title || index + 1).length))
                on: index === Notepad.currentTab
                onClicked: Notepad.switchTab(index)
            }
        }
        TButton { visible: !root.desk; plain: true; raw: true; focusable: false; label: "+"; name: Translation.tr("New note"); onClicked: Notepad.addTab("") }
    }
    Flickable {
        id: scroll
        y: tabs.visible ? Tui.ch * 2 : 0
        width: parent.width
        height: parent.height - y
        clip: true
        contentHeight: page.height
        boundsBehavior: Flickable.StopAtBounds
        TextEdit {
            id: page
            width: scroll.width
            height: Math.max(implicitHeight, scroll.height)
            topPadding: Tui.lead
            wrapMode: TextEdit.Wrap
            color: Tui.fg
            selectionColor: Tui.accent
            selectedTextColor: Tui.inkOnAccent
            selectByMouse: true
            readOnly: root.desk
            font.family: Tui.fontFamily
            font.pixelSize: Tui.fontSize
            font.letterSpacing: Tui.tracking
            renderType: TextEdit.NativeRendering
            Accessible.name: Translation.tr("Notes")
            cursorDelegate: TCursor { running: page.activeFocus; visible: page.activeFocus }
            onCursorRectangleChanged: if (activeFocus) {
                if (cursorRectangle.y < scroll.contentY) scroll.contentY = Math.max(0, cursorRectangle.y)
                else if (cursorRectangle.y + cursorRectangle.height > scroll.contentY + scroll.height) scroll.contentY = cursorRectangle.y + cursorRectangle.height - scroll.height
            }
            property bool _loading: false
            function load(): void { if (text !== Notepad.text) { _loading = true; text = Notepad.text; _loading = false } }
            onTextChanged: if (!_loading && activeFocus) Notepad.setTextValue(text)
            Keys.onEscapePressed: root.letGo()
            Component.onCompleted: load()
            Connections {
                target: Notepad
                function onTextChanged(): void { page.load() }
            }
        }
    }
    TEmpty { anchors.centerIn: scroll; visible: page.text.length === 0 && !page.activeFocus; cols: root.cols; rows: Tui.rows(scroll.height); say: Translation.tr("Empty page"); drawing: "pencil" }
}
