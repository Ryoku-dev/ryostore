pragma ComponentBehavior: Bound
import QtQuick
import "../../../hakuspace/services"
import "../../../hakuspace/components/desktop" as Desktop
import "../../../hakuspace/components/desktop/widgets" as Widgets

// Every entry of the roster on Ryoku's stage: upstream's widget in upstream's
// card, at the size it takes on upstream's grid. Ryoku's slot owns place, size
// and menu; the card's own drag handle stays hidden without a grid controller.
Item {
    id: adapter

    property string faceId: ""
    property string prefix: ""
    property string kind: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property real radiusCfg: -1

    // Roster id to upstream's widget type and its columns and rows.
    readonly property var faces: ({
        audio: ["audio", 1, 1], wifi: ["wifi", 1, 1], bluetooth: ["bluetooth", 1, 1], dnd: ["dnd", 1, 1],
        powerProfile: ["power_profile", 1, 1], logo: ["logo", 1, 1], clockText: ["clock_frameless", 3, 2],
        clockAnalog: ["clock_only", 2, 2], clock: ["clock", 2, 2], calendar: ["calendar", 4, 3],
        stickyNote: ["sticky_note", 3, 2], stickyNote2: ["sticky_note_2", 3, 2], stickyNote3: ["sticky_note_3", 3, 2],
        media: ["media", 4, 2], cava: ["cava", 3, 2], cavaWave: ["cava_frameless", 7, 2],
        performance: ["performance", 3, 2], storage: ["storage", 4, 3]
    })
    readonly property var face: adapter.faces[adapter.faceId] || ["", 1, 1]
    readonly property string type: adapter.face[0].replace(/_[23]$/, "")
    readonly property bool editing: content.item?.editing ?? false
    // Upstream's grid: 100 px cells, 6 px apart.
    readonly property int baseWidth: adapter.face[1] * 106 - 6
    readonly property int baseHeight: adapter.face[2] * 106 - 6

    implicitWidth: Math.round(adapter.baseWidth * adapter.scaleCfg)
    implicitHeight: Math.round(adapter.baseHeight * adapter.scaleCfg)

    Desktop.DesktopWidgetFrame {
        id: frame
        width: adapter.baseWidth
        height: adapter.baseHeight
        scale: adapter.scaleCfg * (0.92 + 0.08 * enterProgress)
        transformOrigin: Item.TopLeft
        widgetId: adapter.face[0]
        widgetType: adapter.type
        screenName: adapter.screen ? adapter.screen.name : ""
        frameless: ["logo", "clock_frameless", "clock_only", "cava_frameless"].indexOf(adapter.type) >= 0
        compact: adapter.face[1] === 1 && adapter.face[2] === 1

        Loader {
            id: content
            anchors.fill: parent
            sourceComponent: ({
                audio: audioFace, wifi: wifiFace, bluetooth: bluetoothFace, dnd: dndFace,
                power_profile: powerFace, logo: logoFace, clock_frameless: clockTextFace,
                clock_only: clockAnalogFace, clock: clockFace, calendar: calendarFace,
                sticky_note: noteFace, media: mediaFace, cava: cavaFace,
                cava_frameless: cavaWaveFace, performance: performanceFace, storage: storageFace
            })[adapter.type] || null
        }
    }

    Component { id: audioFace; Widgets.DesktopAudioWidget {} }
    Component { id: wifiFace; Widgets.DesktopWifiWidget {} }
    Component { id: bluetoothFace; Widgets.DesktopBluetoothWidget {} }
    Component { id: dndFace; Widgets.DesktopDndWidget { chromeVisible: frame.chromeDrawn } }
    Component { id: powerFace; Widgets.DesktopPowerProfileWidget {} }
    Component { id: logoFace; Widgets.DesktopLogoWidget {} }
    Component { id: clockTextFace; Widgets.DesktopClockFramelessWidget {} }
    Component { id: clockAnalogFace; Widgets.DesktopClockOnlyWidget {} }
    Component { id: clockFace; Widgets.DesktopClockWidget {} }
    Component { id: mediaFace; Widgets.DesktopMediaWidget {} }
    Component { id: cavaFace; Widgets.DesktopCavaWidget {} }
    Component { id: cavaWaveFace; Widgets.DesktopCavaFramelessWidget {} }
    Component { id: performanceFace; Widgets.DesktopPerformanceWidget {} }
    Component { id: storageFace; Widgets.DesktopStorageWidget {} }
    Component {
        id: calendarFace
        Widgets.DesktopCalendarWidget { widgetConfig: DesktopWidgetService.configs[adapter.face[0]] || {} }
    }
    Component {
        id: noteFace
        Widgets.DesktopStickyNoteWidget {
            widgetId: adapter.face[0]
            screenName: frame.screenName
            widgetConfig: DesktopWidgetService.configs[adapter.face[0]] || {}
        }
    }
}
