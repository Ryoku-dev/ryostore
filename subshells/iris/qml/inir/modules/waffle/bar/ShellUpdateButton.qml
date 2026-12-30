import QtQuick
import inir
import inir.services
import inir.modules.common.widgets
import inir.modules.waffle.looks

// iNiR's own update, while one waits or runs: its mark fills as the update advances.
BarButton {
    id: root

    visible: ShellUpdates.showUpdate || ShellUpdates.isUpdating
    squeeze: true
    checked: ShellUpdates.overlayOpen
    tip: ShellUpdates.headline + "\n" + (ShellUpdates.isUpdating && ShellUpdates.updateStage.length > 0 ? ShellUpdates.updateStage + " " + ShellUpdates.progressText : ShellUpdates.standing)
    onClicked: ShellUpdates.openOverlay()
    onContextRequested: menu.popupFrom(root)

    UpdateMark {
        anchors.centerIn: parent
        size: Lattice.iconSize
        ink: Lattice.text
        accent: Lattice.accent
        track: Lattice.track
        progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
    }

    LContextMenu {
        id: menu
        rows: (ShellUpdates.canUpdate ? [{ label: ShellUpdates.actionLabel, icon: "sync", run: () => ShellUpdates.performUpdate() }] : [])
            .concat(ShellUpdates.isUpdating ? [] : [{ label: Translation.tr("Not now"), icon: "dismiss", run: () => ShellUpdates.dismiss() }, { line: true }])
            .concat([{ label: Translation.tr("Settings"), icon: "settings", run: () => GlobalStates.toggleSettings() }])
    }
}
