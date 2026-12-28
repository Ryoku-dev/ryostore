import QtQuick
import inir
import inir.services
import inir.services.deferred
import inir.modules.waffle.looks

BarButton {
    id: root

    checked: GlobalStates.searchOpen && LauncherSearch.query !== ""
    squeeze: true
    tip: Translation.tr("Search")
    onClicked: GlobalStates.searchOpen = !GlobalStates.searchOpen

    LIcon {
        anchors.centerIn: parent
        name: "search"
        filled: root.checked
        size: Lattice.s(20)
    }
}
