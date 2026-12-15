import QtQml

// What upstream's delegates read and write as LazyListView.<name>. QML cannot declare
// attached properties, so each delegate holds one of these as `lazy`.
QtObject {
    property real preferredHeight: -1
    property real visibleHeight: -1
    property real layoutY: 0
    property bool ready: false
    property bool adding: false
    property bool removing: false
    property bool trackViewport: false
}
