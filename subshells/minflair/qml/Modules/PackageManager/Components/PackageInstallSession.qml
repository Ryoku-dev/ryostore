import QtQuick
import Quickshell.Io
import "../../../Core/Services"

// Ryoku adapter: upstream ran pacman in its own console through a polkit and pty script. Installs, removals and
// updates go through the desktop's own helpers in Ryoku's terminal, where the person types the sudo password; the
// list refreshes when the terminal closes.
Item {
    id: session

    readonly property alias running: installer.running
    property bool showConsole: false
    property string output: ""
    property int cursorPosition: 0
    property int droppedRows: 0
    property string action: "install"
    property string status: ""
    property string result: ""
    property int changedCount: -1
    property var viewedResult: null
    property bool windowOpen: false
    readonly property string operationTitle: action === "update" ? "System update" : action === "remove" ? "Package removal" : "Package installation"
    readonly property string resultTitle: ""
    // Package names arrive as arguments, never as part of a script. Repository packages go to ryoku-pkg-add,
    // the rest to the AUR helper's.
    readonly property var packageName: /^[A-Za-z0-9@_+][A-Za-z0-9@._+-]*$/
    readonly property var scripts: ({
        "install": 'repo=(); aur=(); for p; do if ryoku-host pkg available "$p" >/dev/null 2>&1; then repo+=("$p"); else aur+=("$p"); fi; done; ((${#repo[@]} == 0)) || ryoku-pkg-add "${repo[@]}"; ((${#aur[@]} == 0)) || ryoku-pkg-aur-add "${aur[@]}"',
        "remove": 'ryoku-pkg-remove "$@"',
        "update": "ryoku update"
    })

    signal finished(var outcome)

    function start(action, packages) {
        const names = action === "update" ? [] : Array.from(packages);
        if (running || !scripts[action] || (action !== "update" && (names.length === 0 || !names.every(n => packageName.test(n)))))
            return;

        session.action = action;
        UpdateService.packageOperationRunning = true;
        // setsid: switching subshells must not stop an install halfway.
        installer.command = ["sh", "-c", 'setsid ryoku-app terminal -- bash -c "$0" bash "$@" & wait $!',
            scripts[action] + '; printf "\\nPress Enter to close..."; read -r _'].concat(names);
        installer.running = true;
    }

    function sendInput(text) {
    }

    function interrupt() {
    }

    Process {
        id: installer

        onExited: code => {
            UpdateService.packageOperationRunning = false;
            session.finished({
                "title": session.operationTitle,
                "status": "",
                "output": "",
                "result": code === 0 ? "success" : "error"
            });
        }
    }
}
