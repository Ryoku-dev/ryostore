pragma Singleton

import QtQuick
import Quickshell

// Ryoku: the sound theme and the player live in the shell, so the apps only ask it
// to preview. Loading the shell's service here would replay its login sound.
Singleton {
    function preview(theme: string, event: string): void {
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "soundPreview", "event", theme, event]);
    }

    function previewFile(path: string): void {
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "soundPreview", "file", path]);
    }
}
