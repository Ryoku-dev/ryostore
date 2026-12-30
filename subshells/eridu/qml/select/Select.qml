import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../kit"

// The agent screen: the stage stays where it is, a leaning wall of tiles opens beside it.
PanelWindow {
    id: win
    required property var modelData
    readonly property string output: modelData?.name ?? ""
    screen: modelData
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-agents"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property bool open: true
    property int at: Math.max(0, Agents.roster.findIndex(a => a.id === Prefs.agent))
    readonly property var who: Agents.roster[at] ?? Agents.none
    readonly property bool isReady: Agents.isReady(who.id)
    readonly property real stage: Stagehand.stageWidth(output)
    readonly property int cols: Math.max(3, Math.floor((width - stage) * 0.62 / Look.px(178)))
    function close() { win.open = false }
    function go(d) { win.at = Math.max(0, Math.min(Agents.roster.length - 1, win.at + d)) }
    function take() {
        if (win.isReady) { Prefs.set("agent", win.who.id); Stagehand.cue("hello") }
        else Agents.fetch(win.who.id);   // does nothing for an agent who is not open yet
    }

    Item {
        id: all
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.close()
        Keys.onLeftPressed: win.go(-1)
        Keys.onRightPressed: win.go(1)
        Keys.onUpPressed: win.go(-win.cols)
        Keys.onDownPressed: win.go(win.cols)
        Keys.onReturnPressed: win.take()

        Sheet {
            id: wall
            stage: win.stage
            x: win.stage; width: parent.width - x; height: parent.height
            word: "NEW ERIDU  AGENT SELECT"
            open: win.open
            onClosed: Stagehand.selecting = false

            // ---- the tiles
            Item {
                id: frame
                anchors { left: parent.left; right: info.left; top: parent.top; bottom: parent.bottom; rightMargin: Look.px(10) }
                clip: true
                Flickable {
                    id: flick
                    anchors.fill: parent
                    contentHeight: grid.height + Look.px(260)
                    boundsBehavior: Flickable.StopAtBounds
                    Behavior on contentY { enabled: !flick.moving; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                    function show(i) {
                        const y = Math.floor(i / win.cols) * (grid.rowH + grid.spacing);
                        contentY = Math.max(0, Math.min(contentHeight - height, y - height / 2 + grid.rowH));
                    }
                    Connections { target: win; function onAtChanged() { flick.show(win.at) } }
                    Item {
                        id: grid
                        readonly property real spacing: Look.px(12)
                        readonly property real cellW: (width - spacing * (win.cols - 1)) / win.cols
                        readonly property real rowH: cellW * 1.28
                        readonly property real side: Math.min(Look.px(70), frame.width * 0.09)
                        // the leaning wall slides along its own lean, so the row in view always sits in the middle
                        x: side - (y + height / 2 - flick.contentY - flick.height / 2) * 0.105; y: Look.px(130)
                        width: frame.width - side * 2; height: Math.ceil(Agents.roster.length / win.cols) * (rowH + spacing)
                        rotation: 6; transformOrigin: Item.Center
                        Repeater {
                            model: Agents.roster
                            Tile {
                                required property var modelData
                                required property int index
                                readonly property int col: index % win.cols
                                x: col * (grid.cellW + grid.spacing)
                                y: Math.floor(index / win.cols) * (grid.rowH + grid.spacing) + (col % 2 ? grid.rowH * 0.16 : 0)
                                width: grid.cellW; height: grid.rowH
                                agent: modelData
                                chosen: index === win.at
                                current: modelData.id === Prefs.agent && Agents.isReady(modelData.id)
                                late: index
                                onClicked: { if (win.at === index) win.take(); else win.at = index }
                            }
                        }
                    }
                }
            }

            // ---- who is chosen
            Card {
                id: info
                width: Math.min(Look.px(400), wall.width * 0.34)
                anchors { right: spine.left; rightMargin: Look.px(18); verticalCenter: parent.verticalCenter }
                agent: win.who
                onTakeAsked: win.take()
                onForgetAsked: Agents.forget(win.who.id)
            }
            Rectangle {
                id: spine
                width: Look.px(58); height: parent.height; anchors.right: parent.right
                color: win.who.accent
                Behavior on color { ColorAnimation { duration: Look.quick } }
                Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.10 }
                Say { anchors.centerIn: parent; rotation: 90; voice: "anton"; size: 44; text: "SELECT"; color: Look.readable(spine.color) }
                Say { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(22) } voice: "stamp"; size: 22; text: String(win.at + 1).padStart(2, "0"); color: Look.readable(spine.color) }
            }
            // ---- the first visit also offers the rest of the look
            Act {
                id: whole
                property bool done: false
                visible: Stagehand.newcomer
                anchors { right: spine.left; rightMargin: Look.px(18); bottom: parent.bottom; bottomMargin: Look.px(30) }
                width: info.width
                icon: done ? "check" : "wallpaper"
                enabled_: !done
                text: done ? I18n.tr("Dressed") : I18n.tr("Eridu wallpaper and widgets too")
                onClicked: { done = true; Stagehand.wear(); Stagehand.furnish(true, win.modelData) }
            }
            Closer { x: Look.px(76); y: Look.px(24); onClicked: win.close() }
        }
    }
}
