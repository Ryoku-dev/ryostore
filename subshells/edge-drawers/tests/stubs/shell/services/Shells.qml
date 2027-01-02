pragma Singleton
import QtQuick
QtObject {
    // the folder of the version in use; a test changes it as an update does
    readonly property string here: Qt.resolvedUrl("../../../..").toString().replace(/\/*$/, "/")
    property string folder: here
    function contributions(kind) { return kind === "desktopWidgets" ? [{ itemId: "edge-drawers", widgetUrl: folder + "qml/components/desktopWidgets/edge-drawers/Widget.qml" }] : []; }
}
