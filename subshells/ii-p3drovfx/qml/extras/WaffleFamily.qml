import QtQuick
import Quickshell
import "../ryoku"

// The Waffle (Windows-style) family's own surfaces that are not Ryoku parts, as
// upstream's panelFamilies/WaffleFamily.qml loads them while panelFamily is
// "waffle". Its other surfaces are Ryoku parts the ii-p3drovfx-waffle preset
// selects: the taskbar is the item's bar, the Start menu the launcher, Task View
// the overview, the session screen the power menu, the lock screen, the polkit
// prompt, the OSD and the notification toasts. The wallpaper is Ryogami's.
Scope {
    id: root

    // The taskbar's System and Time buttons open these at the bar's edge, as upstream's
    // windows do; held here, PanelHost leaves the sidebar flags to them.
    PanelClaim {
        name: "wActionCenter"
        path: "modules/waffle/actionCenter/WaffleActionCenter.qml"
    }
    PanelClaim {
        name: "wNotificationCenter"
        path: "modules/waffle/notificationCenter/WaffleNotificationCenter.qml"
    }
    // Snipping: region screenshot, OCR, search and region recording (`region` IPC)
    PanelClaim {
        name: "wScreenSnip"
        path: "modules/waffle/screenSnip/WScreenSnip.qml"
    }
}
