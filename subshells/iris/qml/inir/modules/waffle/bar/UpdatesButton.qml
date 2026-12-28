import QtQuick
import inir
import inir.services
import inir.services.deferred
import inir.modules.waffle.looks

BarButton {
    id: root

    visible: Updates.updateAdvised || Updates.updateStronglyAdvised
    squeeze: true
    tip: Translation.tr("Updates available: %1 packages").arg(Updates.count)
    onClicked: PackageSearch.runConfiguredUpdate()
    onContextRequested: menu.popupFrom(root)

    LIcon {
        id: glyph
        anchors.centerIn: parent
        name: "arrow-sync"

        LBadge {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: -Lattice.space1
            dot: true
            tone: Updates.updateStronglyAdvised ? Lattice.caution : Lattice.accent
        }
    }

    LContextMenu {
        id: menu
        rows: [
            { label: Translation.tr("Update now"), icon: "sync", run: () => PackageSearch.runConfiguredUpdate() },
            { label: Translation.tr("Check for updates"), icon: "refresh", run: () => Updates.refresh() },
            { line: true },
            { label: Translation.tr("Settings"), icon: "settings", run: () => GlobalStates.toggleSettings() }
        ]
    }
}
