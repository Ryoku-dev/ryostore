import QtQuick
import inir.modules.ansi.style

// What every module is: a room of cells that knows whether the keys are on it and whether anyone is looking.
Item {
    id: root
    property string moduleId: ""
    property bool active: false     // the keys are here
    property bool live: true        // on show
    property bool desk: false       // on the desktop, with no keys
    property bool beside: false     // other panes stand beside it, and Tab goes to them
    // The desktop widget it stands in, whose own options it follows.
    property var widget: null
    function pick(key: string, fallback: var): var { return root.widget ? root.widget._readConfigKey(key) ?? fallback : fallback }
    // The surface it stands in, for a pane that works for that surface alone.
    property var within: null
    property string help: ""        // about the row in hand, where there is a line to say it
    property string title: ""       // instead of the module's own
    property string status: ""
    property bool rawStatus: false  // the status is not the shell's own words
    property string hints: ""
    property bool pressable: false  // it answers a press on its hints itself; the others get the key
    function hinted(words: string): void {}
    // Rows it needs when it stands alone beside the bar; 0 is what Modules.js says.
    property int wants: 0
    readonly property int cols: Tui.cols(root.width)
    readonly property int rows: Tui.rows(root.height)
    signal letGo()                  // a field gives the keys back
    signal done()                   // whatever holds it can close
    function key(event: var): bool { return false }

    // Said in the middle when there is nothing to show.
    property string empty: ""
    property string drawing: ""     // of Sprites.js, over it
    // What puts it right, as a button under those words (Enter does it too).
    property string cure: ""
    readonly property bool ailing: root.empty.length > 0 && root.cure.length > 0 && !root.desk
    signal cured()
    // The rows it is given beside the bar.
    readonly property int asks: root.empty.length > 0 && root.drawing.length > 0 ? 10 + (root.ailing ? 2 : 0) : root.wants
    TEmpty {
        anchors.centerIn: parent
        visible: root.empty.length > 0
        cols: root.cols
        rows: root.rows
        say: root.empty
        drawing: root.drawing
        cure: root.ailing ? root.cure : ""
        on: root.active
        onCured: root.cured()
    }
}
