pragma ComponentBehavior: Bound
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import inir.modules.shared.overlay.crosshair
import inir.modules.shared.overlay.volumeMixer
import inir.modules.shared.overlay.floatingImage
import inir.modules.shared.overlay.fpsLimiter
import inir.modules.shared.overlay.recorder
import inir.modules.shared.overlay.resources
import inir.modules.shared.overlay.gamePerformance
import inir.modules.shared.overlay.notes
import inir.modules.shared.overlay.discord
import inir.modules.shared.overlay.notifications
import inir.modules.shared.overlay.clock
import inir.modules.shared.overlay.timer
import inir.modules.shared.overlay.network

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
