import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.ansi.style
import "Ansi.js" as Ansi

// A command of the person's own: what it prints, in its colours, again every so many seconds while it is on show.
Pane {
    id: root
    readonly property var spec: ModuleList.find(root.moduleId)
    readonly property string command: root.spec?.command ?? ""
    property string printed: ""
    property bool failed: false
    readonly property bool wanted: root.live && root.visible && root.command.length > 0
    status: root.failed ? Translation.tr("Failed") : ""
    drawing: "prompt"
    empty: root.command.length === 0 ? Translation.tr("No command yet") : root.printed.length === 0 && !run.running ? Translation.tr("It printed nothing") : ""
    hints: "r " + Translation.tr("Run again")
    function again(): void { if (root.wanted && !run.running && root.cols > 0) run.exec(["env", "COLUMNS=" + root.cols, "LINES=" + root.rows, "TERM=xterm-256color", "CLICOLOR_FORCE=1", "sh", "-c", root.command]) }
    onWantedChanged: root.again()
    onCommandChanged: root.again()
    Component.onCompleted: root.again()
    onColsChanged: settle.restart()
    Timer { id: settle; interval: 200; onTriggered: root.again() }
    Timer { interval: (root.spec?.interval ?? 30) * 1000; repeat: true; running: root.wanted; onTriggered: root.again() }
    Process {
        id: run
        stdout: StdioCollector { onStreamFinished: root.printed = text.replace(/\s+$/, "") }
        onExited: code => root.failed = code !== 0
    }
    function key(event: var): bool {
        if (event.key === Qt.Key_R) { root.again(); return true }
        if (event.key === Qt.Key_Down || event.key === Qt.Key_J) { scroll.contentY = Math.min(Math.max(0, scroll.contentHeight - scroll.height), scroll.contentY + Tui.ch); return true }
        if (event.key === Qt.Key_Up || event.key === Qt.Key_K) { scroll.contentY = Math.max(0, scroll.contentY - Tui.ch); return true }
        return false
    }
    Flickable {
        id: scroll
        anchors.fill: parent
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: Math.max(width, screen.implicitWidth)
        contentHeight: screen.implicitHeight
        Text {
            id: screen
            text: Ansi.html(root.printed, Tui.sixteen, 400)
            textFormat: Text.RichText
            color: Tui.fg
            font.family: Tui.fontFamily
            font.pixelSize: Tui.fontSize
            font.letterSpacing: Tui.tracking
            lineHeightMode: Text.FixedHeight
            lineHeight: Tui.ch
            renderType: Text.NativeRendering
        }
    }
}
