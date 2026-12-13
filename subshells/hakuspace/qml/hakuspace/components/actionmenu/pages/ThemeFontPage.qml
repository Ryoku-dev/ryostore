import QtQuick
import "../../../services"
import ".." as ActionMenu

// Ryoku seam for upstream's font page: HakuSpace's font family and size are the
// item's own settings (Hub › the item's settings, Font), so the page opens them
// and closes instead of listing fc-list's fonts.
ActionMenu.ActionMenuPage {
    id: root
    title: "Font"
    geometryProfile: "option"
    canGoBack: true
    Component.onCompleted: {
        RyokuSession.openHub("subshell-settings")
        Qt.callLater(root.requestClose)
    }
}
