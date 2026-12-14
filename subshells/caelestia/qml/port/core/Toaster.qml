pragma Singleton

import QtQuick
import Quickshell

// The shell's toasts, newest first.
Singleton {
    id: root

    property list<Toast> toasts

    function toast(title: string, message: string, icon = "", type = Toast.Info, timeout = 5000): void {
        const t = toastComponent.createObject(root, {
            title,
            message,
            icon,
            type,
            timeout
        });
        t.finishedClose.connect(() => {
            root.toasts = Array.from(root.toasts).filter(x => x !== t);
            t.destroy();
        });
        root.toasts = [t, ...root.toasts];
    }

    Component {
        id: toastComponent

        Toast {}
    }
}
