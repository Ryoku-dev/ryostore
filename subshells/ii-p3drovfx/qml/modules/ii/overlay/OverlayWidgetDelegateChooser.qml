pragma ComponentBehavior: Bound
import "../../../services"
import "../../common"
import "../../common/widgets"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import "crosshair"
import "volumeMixer"
import "floatingImage"
import "fpsLimiter"
import "recorder"
import "resources"
import "notes"
import "media"
import "discordVoice"
import "perfMonitor"

DelegateChooser {
    id: root
    role: "modelData"

    DelegateChoice { roleValue: "crosshair"; Crosshair {} }
    DelegateChoice { roleValue: "floatingImage"; FloatingImage {} }
    DelegateChoice { roleValue: "fpsLimiter"; FpsLimiter {} }
    DelegateChoice { roleValue: "recorder"; Recorder {} }
    DelegateChoice { roleValue: "resources"; Resources {} }
    DelegateChoice { roleValue: "notes"; Notes {} }
    DelegateChoice { roleValue: "volumeMixer"; VolumeMixer {} }
    DelegateChoice { roleValue: "media"; MediaContent {} }
    DelegateChoice { roleValue: "discordVoice"; DiscordVoiceOverlay {} }
    DelegateChoice { roleValue: "perfMonitor"; PerfMonitor {} }
}
