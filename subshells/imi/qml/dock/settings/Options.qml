import QtQuick

Loader {
    id: root
    property string page: ""
    signal pageRequested(string page)
    source: page === "iiWidgets" ? "Widgets.qml" : "Appearance.qml"
    Connections {
        target: root.item
        ignoreUnknownSignals: true
        function onPageRequested(page) { root.pageRequested(page); }
    }
}
