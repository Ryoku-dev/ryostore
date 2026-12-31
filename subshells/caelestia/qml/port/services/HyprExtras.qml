import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// The keyboard Ryoku's window service and lock keys describe. Upstream's raw compositor
// requests have nothing to act on here: Ryoku sets those options itself.
QtObject {
    id: root

    readonly property var options: ({})
    readonly property HyprDevices devices: HyprDevices {
        keyboards: [
            HyprKeyboard {
                id: keyboard

                name: "main"
                main: true
                layout: Wm.keyboardLayouts.join(",")
                activeKeymap: Wm.keyboardLayout
            }
        ]
    }

    readonly property Connections locks: Connections {
        function onBoardStateChanged(): void {
            Qt.callLater(root.refreshDevices);
        }

        target: Ryoku.LockKeys
    }

    function message(request: string): void {}
    function batchMessage(requests: list<string>): void {}
    function applyOptions(options: var): void {}
    function registerLayerRule(rule: var): void {}
    function refreshOptions(): void {}

    function batchRequest(requests: list<string>, callback: var): void {
        callback?.(...requests.map(() => null));
    }

    // Ryoku announces the key that was pressed; before the first press the boards hold the state.
    function refreshDevices(): void {
        const boards = Object.values(Ryoku.LockKeys.boardState);
        keyboard.capsLock = Ryoku.LockKeys.lockState?.caps ?? boards.some(b => b.caps);
        keyboard.numLock = Ryoku.LockKeys.lockState?.num ?? boards.some(b => b.num);
    }

    Component.onCompleted: refreshDevices()
}
