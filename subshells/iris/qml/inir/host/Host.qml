pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common.functions

// Upstream is a whole Quickshell process: its payload is Quickshell.shellDir and it restarts itself to
// compile parts that arrived at runtime. Here Shima is an item inside Ryoku's shell, whose root folder is
// Ryoku's and whose process is not ours to restart, so every such call from the merged tree ends here.
Singleton {
    id: root

    // <item>/qml/inir, from this file's place in it (qml/inir/host/). Upstream's root layout is carried
    // under this folder as it is, so a path below it needs no translation but the entry file.
    readonly property string shellDir: FileUtils.trimFileProtocol(Qt.resolvedUrl("../")).replace(/\/+$/, "")

    // The one upstream file the port renames: shell.qml is merged to ShimaShell.qml. iRiS reads that path
    // (IrisGate) to tell a shell that loads families by manifest from one that names its panels, so the
    // name upstream uses has to answer here.
    readonly property var moved: ({ "shell.qml": "ShimaShell.qml" })

    // Quickshell.shellPath(): the plain path of a file of the payload, for Process argv, FileView.path and
    // Qt.resolvedUrl alike. "" gives the root, as upstream's does.
    function shellPath(relative) {
        const rel = String(relative ?? "").replace(/^\/+/, "");
        if (rel.length === 0)
            return root.shellDir;
        if (rel.split("/").includes("..")) {
            console.warn(`Shima: refused ${rel}: a plugin manifest may not name outside the payload`);
            return "";
        }
        return `${root.shellDir}/${root.moved[rel] ?? rel}`;
    }

    // Quickshell.reload(): a Store update of this item already restarts Ryoku's shell through
    // `ryoku-shell shells commit`, and no item may restart the shell it lives in, so parts installed since
    // the shell started load then. DevNavigation and Plugins ask; both keep working without it.
    function reload(hard: bool): void {
        console.info(`Shima: not reloading the shell (hard=${hard}): it is Ryoku's process. Parts that `
            + "arrived since it started load when Ryoku commits a shell restart.");
    }

    // Upstream's Settings and welcome are processes of their own that end with Qt.quit(), which here would end
    // Ryoku's shell. They ask instead, and FullPanels unloads the window.
    signal closeSettings
    signal closeWelcome
    // Upstream's windows switch the file watcher off; it is the whole shell's, so theirs is a flag of no effect.
    property bool watchFiles: false
}
