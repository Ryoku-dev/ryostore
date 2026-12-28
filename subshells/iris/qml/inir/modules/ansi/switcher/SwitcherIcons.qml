pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// One pane with the apps in a row, the one chosen in reverse and its window's title under them.
Item {
    id: root
    required property var host
    property bool open: false
    readonly property int count: root.host.windows.length
    // Cells across an app, its picture and the air around it.
    readonly property int icon: Math.round(Tui.clamp(8 * root.host.size, 4, 16))
    readonly property int step: root.icon + 2
    readonly property int tall: Math.ceil(root.icon * Tui.cw / Tui.ch) + 1
    readonly property int across: Math.max(1, Math.min(root.count, Math.floor((Tui.cols(root.width * 0.9) - 4) / root.step)))
    readonly property int down: Math.max(1, Math.min(Math.ceil(root.count / root.across), Math.floor((Tui.rows(root.height * 0.9) - 4) / root.tall)))
    readonly property var regions: reveal.blurs ? [reveal.region] : []

    TReveal {
        id: reveal
        open: root.open
        width: (Math.max(root.across * root.step, 40) + 4) * Tui.cw
        height: (root.down * root.tall + 4) * Tui.ch
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            id: pane
            anchors.fill: parent
            ground: true
            focused: true
            raw: true
            padX: 1
            title: AppSearch.appName(root.host.here?.appId ?? "")
            status: (root.host.at + 1) + "/" + root.count
            Flickable {
                id: shelf
                width: parent.width
                height: root.down * root.tall * Tui.ch
                contentHeight: Math.ceil(root.count / root.across) * root.tall * Tui.ch
                interactive: false
                clip: true
                contentY: Math.max(0, Math.floor(root.host.at / root.across) - root.down + 1) * root.tall * Tui.ch
                Repeater {
                    model: root.host.windows
                    THand {
                        id: app
                        required property var modelData
                        required property int index
                        readonly property bool on: app.index === root.host.at
                        readonly property int line: Math.floor(app.index / root.across)
                        readonly property int inLine: Math.min(root.across, root.count - app.line * root.across)
                        x: Math.round((shelf.width - app.inLine * root.step * Tui.cw) / 2) + (app.index % root.across) * root.step * Tui.cw
                        y: app.line * root.tall * Tui.ch
                        width: root.step * Tui.cw
                        height: root.tall * Tui.ch
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onMoved: root.host.at = app.index
                        onClicked: mouse => mouse.button === Qt.MiddleButton ? root.host.shut(app.index) : root.host.take(app.index)
                        Accessible.role: Accessible.ListItem
                        Accessible.name: app.modelData.title
                        Rectangle { anchors.fill: parent; color: app.on ? Tui.accent : "transparent" }
                        TPicture {
                            anchors.centerIn: parent
                            width: root.icon * Tui.cw
                            height: width
                            see: true
                            source: AppSearch.resolveIcon(AppSearch.guessIcon(app.modelData.appId), "application-x-executable")
                            kind: root.host.plain ? "picture" : "halves"
                            pixel: Math.max(2, Math.round(width / 24))
                            answers: false
                            clear: app.on
                        }
                        // Which window of the app, when it has several.
                        TText {
                            readonly property var same: root.host.windows.filter(win => win.appId === app.modelData.appId)
                            visible: same.length > 1
                            anchors { right: parent.right; bottom: parent.bottom }
                            elide: Text.ElideNone
                            say: String(same.findIndex(win => win.id === app.modelData.id) + 1)
                            font.bold: true
                            color: app.on ? Tui.inkOnAccent : Tui.soft
                        }
                    }
                }
            }
            TText { y: (root.down * root.tall + 1) * Tui.ch; width: parent.width; horizontalAlignment: Text.AlignHCenter; say: root.host.here?.title ?? ""; font.bold: true }
        }
    }
}
