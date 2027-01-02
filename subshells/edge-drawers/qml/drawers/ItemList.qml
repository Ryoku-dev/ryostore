import QtQuick
import QtQuick.Controls
import "kit"

// A list in a drawer. The one chosen is known by its `id`, so that it stays chosen when
// the list changes elsewhere. A list that keeps its own count of that only uses show().
ListView {
    id: list
    required property real fs
    property string empty: ""            // said when there is nothing in it
    property string chosen: ""
    readonly property int at: list.chosen === "" ? -1 : list.model.findIndex(e => e.id === list.chosen)
    function show(index) { if (index >= 0) list.positionViewAtIndex(index, ListView.Contain); }
    function choose(index) {
        list.chosen = index >= 0 && index < list.model.length ? list.model[index].id : "";
        list.show(list.at);
    }
    // the row of the one chosen, or null; it has none while it is scrolled away
    function row() { list.show(list.at); return list.at >= 0 ? list.itemAtIndex(list.at) : null; }
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: Bar {}
    PlainLabel {
        objectName: "empty"
        anchors.centerIn: parent
        visible: list.model.length === 0
        fs: list.fs
        text: list.empty
        color: Theme.faint
    }
}
