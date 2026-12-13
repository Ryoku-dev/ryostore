import QtQuick
import "../Singletons"

AppPage {
    pageId: "recorder"
    function reset() { Flags.recordCountdown = 5; Flags.recordDesktop = true; Flags.recordMic = true; }
    AppGroup {
        title: "Recording"
        AppRow { label: "Countdown"; key: "recorder.countdown"
            AppSeg { options: [{label:"Off",value:0},{label:"3 s",value:3},{label:"5 s",value:5},{label:"10 s",value:10}]; value: Flags.recordCountdown; onPicked: v => Flags.recordCountdown = v }
        }
        AppRow { label: "Desktop audio"; key: "recorder.desktop"
            AppToggle { checked: Flags.recordDesktop; onToggled: v => Flags.recordDesktop = v }
        }
        AppRow { label: "Microphone"; key: "recorder.microphone"
            AppToggle { checked: Flags.recordMic; onToggled: v => Flags.recordMic = v }
        }
    }
}
