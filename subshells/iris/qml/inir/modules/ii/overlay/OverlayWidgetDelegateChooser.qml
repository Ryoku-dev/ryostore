pragma ComponentBehavior: Bound
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import inir.modules.ii.overlay.crosshair
import inir.modules.ii.overlay.volumeMixer
import inir.modules.ii.overlay.floatingImage
import inir.modules.ii.overlay.fpsLimiter
import inir.modules.ii.overlay.recorder
import inir.modules.ii.overlay.resources
import inir.modules.ii.overlay.gamePerformance
import inir.modules.ii.overlay.notes
import inir.modules.ii.overlay.discord
import inir.modules.ii.overlay.notifications
import inir.modules.ii.overlay.clock
import inir.modules.ii.overlay.timer
import inir.modules.ii.overlay.network

DelegateChooser {
    id: root
    role: "identifier"

    DelegateChoice { roleValue: "crosshair"; Crosshair {} }
    DelegateChoice { roleValue: "floatingImage"; FloatingImage {} }
    DelegateChoice { roleValue: "fpsLimiter"; FpsLimiter {} }
    DelegateChoice { roleValue: "recorder"; Recorder {} }
    DelegateChoice { roleValue: "resources"; Resources {} }
    DelegateChoice { roleValue: "gamePerformance"; GamePerformance {} }
    DelegateChoice { roleValue: "notes"; Notes {} }
    DelegateChoice { roleValue: "discord"; Discord {} }
    DelegateChoice { roleValue: "volumeMixer"; VolumeMixer {} }
    DelegateChoice { roleValue: "notifications"; Notifications {} }
    DelegateChoice { roleValue: "clock"; Clock {} }
    DelegateChoice { roleValue: "timer"; TimerTool {} }
    DelegateChoice { roleValue: "network"; Network {} }
}
