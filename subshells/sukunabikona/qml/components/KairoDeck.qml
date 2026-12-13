pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons

PanelWindow {
    id: deck
    required property var controller
    required property bool active
    readonly property bool compact: controller.presentedCompact
    readonly property int screenWidth: controller.modelData ? controller.modelData.width : 1920
    readonly property bool dense: compact || screenWidth < 1200
    readonly property bool mediaEnabled: controller.showMedia && screenWidth >= 680
    readonly property bool statsEnabled: controller.showTelemetry && screenWidth >= 900
    readonly property bool playing: !!controller.mediaPlayer
    readonly property int timeWidth: dense ? 78 : 112
    readonly property int workspaceWidth: dense ? 146 : 166
    readonly property int mediaWidth: !mediaEnabled ? 0 : screenWidth < 900 ? 194 : dense ? (playing ? 272 : 152) : (playing ? 350 : 170)
    readonly property int statsWidth: statsEnabled ? (dense ? 132 : 194) : 0
    readonly property int commandWidth: dense ? 124 : 228
    readonly property int volumeWidth: dense ? 62 : 82
    readonly property int groups: 4 + Number(mediaEnabled) + Number(statsEnabled)
    readonly property string mono: Qt.fontFamilies().includes("JetBrains Mono") ? "JetBrains Mono" : "monospace"
    readonly property color ink: controller.ivory
    readonly property color mutedInk: controller.soft
    readonly property color signalColor: controller.accent
    readonly property var workspaceRows: (Wm.workspaces || []).filter(w => !w.special && (!w.output || w.output === controller.outputName)).slice().sort((a,b) => Number(a.index || 0)-Number(b.index || 0)).slice(0,5)

    function workspaceAt(index) {
        return workspaceRows[index] || null
    }
    function matchesWorkspace(window, workspace) {
        return !!workspace && (String(window.workspace || "") === String(workspace.id) || String(window.workspace || "") === String(workspace.name)) && (!window.output || window.output === controller.outputName)
    }
    screen: controller.modelData
    anchors { bottom: true }
    margins.bottom: compact ? 8 : 16
    implicitWidth: timeWidth + workspaceWidth + mediaWidth + statsWidth + commandWidth + volumeWidth + 12*(groups-1) + 24
    implicitHeight: compact ? 44 : 96
    color: "transparent"
    visible: active && !controller.hasFullscreen
    exclusionMode: compact ? ExclusionMode.Normal : ExclusionMode.Ignore
    exclusiveZone: visible && compact ? 52 : 0
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "sukunabikona-kairo"

    component Readout: Text {
        font.family: deck.mono
        font.pixelSize: 12
        font.hintingPreference: Font.PreferFullHinting
        color: deck.ink
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }
    component Key: Rectangle {
        id: key
        property string label: ""
        property string symbol: ""
        property bool selected: false
        property bool framed: false
        property bool command: false
        property bool workspaceKey: false
        property bool available: true
        signal pressed()
        signal alternate()
        signal scroll(real delta)
        implicitWidth: 30
        implicitHeight: 28
        radius: 1
        color: selected && !workspaceKey ? deck.signalColor : mouse.containsMouse ? deck.controller.tint10 : "transparent"
        border.width: framed || mouse.containsMouse ? 1 : 0
        border.color: mouse.containsMouse ? deck.signalColor : deck.controller.lineSoft
        opacity: available ? 1 : .35
        Readout {
            anchors.centerIn: parent
            text: key.workspaceKey && key.selected ? "[" + key.label + "]" : key.label
            visible: key.symbol === ""
            color: key.selected ? (key.workspaceKey ? deck.signalColor : deck.controller.onAccent) : key.command && mouse.containsMouse ? deck.signalColor : deck.ink
            font.pixelSize: 11
            font.weight: key.selected ? Font.DemiBold : Font.Normal
        }
        Shape {
            anchors.centerIn: parent
            width:18; height:18
            visible: key.symbol !== ""
            antialiasing:true
            ShapePath {
                strokeWidth:-1
                fillColor: key.selected ? deck.controller.onAccent : deck.ink
                PathSvg {
                    path: {
                        switch(key.symbol) {
                        case "previous": return "M4 3H6V15H4Z M14 3L6.5 9L14 15Z"
                        case "next": return "M12 3H14V15H12Z M4 3L11.5 9L4 15Z"
                        case "pause": return "M4 3H7.5V15H4Z M10.5 3H14V15H10.5Z"
                        case "play": return "M5 2.5L15 9L5 15.5Z"
                        default: return ""
                        }
                    }
                }
            }
        }
        MouseArea {
            id: mouse
            anchors.fill:parent
            enabled:key.available
            hoverEnabled:true
            cursorShape:Qt.PointingHandCursor
            acceptedButtons:Qt.LeftButton | Qt.RightButton
            onClicked: event => event.button===Qt.RightButton ? key.alternate() : key.pressed()
            onWheel: event => key.scroll(event.angleDelta.y)
        }
        Behavior on color { ColorAnimation { duration: Math.min(140,deck.controller.motionDuration) } }
    }
    component Transport: Row {
        spacing:2
        Key { width:24; height:26; symbol:"previous"; available:deck.playing&&deck.controller.mediaPlayer.canGoPrevious; onPressed:deck.controller.mediaPlayer.previous() }
        Key { width:28; height:26; symbol:deck.playing&&deck.controller.mediaPlayer.isPlaying?"pause":"play"; selected:true; available:deck.playing&&deck.controller.mediaPlayer.canTogglePlaying; onPressed:deck.controller.mediaPlayer.togglePlaying() }
        Key { width:24; height:26; symbol:"next"; available:deck.playing&&deck.controller.mediaPlayer.canGoNext; onPressed:deck.controller.mediaPlayer.next() }
    }

    Rectangle {
        anchors.fill:parent
        radius:4
        enabled: !deck.controller.transitioning
        opacity: deck.controller.transitionAlpha
        transform: Scale {
            origin.x: deck.width / 2
            origin.y: deck.height
            xScale: .65 + .35 * deck.controller.transitionAlpha
            yScale: .16 + .84 * deck.controller.transitionAlpha
        }
        color:Qt.rgba(deck.controller.bg.r,deck.controller.bg.g,deck.controller.bg.b,.72)
        border.width:1
        border.color:deck.controller.hairline
        Rectangle {
            x:1; y:1; width:2; height:parent.height-2
            color:deck.signalColor
        }
        Row {
            anchors.fill:parent
            anchors.leftMargin:12; anchors.rightMargin:12
            spacing:12

            Item {
                width:deck.timeWidth; height:parent.height
                Column {
                    anchors.verticalCenter:parent.verticalCenter
                    width:parent.width
                    spacing:deck.compact?1:4
                    Readout { text:Qt.formatTime(deck.controller.now,"HH:mm"); font.pixelSize:deck.compact?19:32; font.weight:Font.DemiBold; color:deck.signalColor }
                    Readout { text:Qt.formatDate(deck.controller.now,deck.compact?"ddd d MMM":"ddd, d MMM"); font.pixelSize:10; color:deck.mutedInk }
                    Readout { visible:!deck.compact; text:"up "+deck.controller.uptimeText.toLowerCase(); font.pixelSize:10; color:deck.mutedInk }
                }
                MouseArea { anchors.fill:parent; acceptedButtons:Qt.LeftButton|Qt.RightButton; cursorShape:Qt.PointingHandCursor; onClicked:event=>event.button===Qt.RightButton?deck.controller.togglePicker():deck.controller.toggleRail() }
            }
            Item {
                width:deck.workspaceWidth; height:parent.height
                Rectangle { x:-6; anchors.verticalCenter:parent.verticalCenter; width:1; height:parent.height-20; color:deck.controller.lineSoft }
                Column {
                    anchors.centerIn:parent
                    spacing:5
                    Row {
                        spacing:2
                        Repeater {
                            model:5
                            Key {
                                required property int index
                                width:27; height:deck.compact?28:32
                                label:String(index+1).padStart(2,"0")
                                workspaceKey:true
                                readonly property var workspace: deck.workspaceAt(index)
                                selected: !!workspace && (String(workspace.id) === deck.controller.workspaceKey || String(workspace.name) === deck.controller.workspaceKey)
                                available: !!workspace
                                onPressed: if (workspace) Wm.focusWorkspace(String(workspace.id || workspace.name))
                                Rectangle {
                                    anchors.bottom:parent.bottom; anchors.horizontalCenter:parent.horizontalCenter
                                    anchors.bottomMargin:3
                                    width:10; height:2
                                    visible: {
                                        return (Wm.windows||[]).some(w=>deck.matchesWorkspace(w,parent.workspace))
                                    }
                                    color:deck.signalColor
                                }
                            }
                        }
                    }
                    Readout { visible:!deck.compact; anchors.horizontalCenter:parent.horizontalCenter; text:deck.controller.tiledCount+" tiled  "+deck.controller.floatingCount+" float"; font.pixelSize:10; color:deck.mutedInk }
                }
            }
            Item {
                visible:deck.mediaEnabled
                width:deck.mediaWidth; height:parent.height
                Rectangle { x:-6; anchors.verticalCenter:parent.verticalCenter; width:1; height:parent.height-20; color:deck.controller.lineSoft }
                RowLayout {
                    anchors.fill:parent
                    spacing:8
                    Rectangle {
                        Layout.preferredWidth:deck.compact?30:58
                        Layout.preferredHeight:width
                        Layout.alignment:Qt.AlignVCenter
                        visible:deck.playing && deck.screenWidth>=900
                        radius:1; color:deck.controller.raised; clip:true
                        Image { id:art; anchors.fill:parent; source:deck.playing?deck.controller.mediaPlayer.trackArtUrl:""; asynchronous:true; fillMode:Image.PreserveAspectCrop }
                        Readout { anchors.centerIn:parent; text:"♪"; visible:art.status!==Image.Ready; color:deck.signalColor }
                    }
                    ColumnLayout {
                        Layout.fillWidth:true; Layout.minimumWidth:0
                        spacing:deck.compact?1:4
                        Readout { Layout.fillWidth:true; text:deck.playing?deck.controller.trim(deck.controller.mediaPlayer.trackTitle,"Media"):"No active player"; font.pixelSize:13; font.weight:Font.Medium }
                        Readout { Layout.fillWidth:true; text:deck.playing?deck.controller.trim(deck.controller.mediaPlayer.trackArtist,"Unknown artist"):""; visible:deck.playing; font.pixelSize:11; color:deck.mutedInk }
                        RowLayout {
                            visible:!deck.compact && deck.playing
                            Layout.fillWidth:true; spacing:8
                            Transport {}
                            Row {
                                Layout.fillWidth:true; spacing:2
                                visible:deck.screenWidth>=1000
                                Repeater {
                                    model:12
                                    Rectangle { required property int index; width:3; height:Math.max(2,Math.min(16,Number(deck.controller.cavaValues[index*2]||0)*.16)); anchors.verticalCenter:parent.verticalCenter; color:deck.signalColor; opacity:.8 }
                                }
                            }
                        }
                    }
                    Transport { visible:deck.compact&&deck.playing; Layout.alignment:Qt.AlignVCenter }
                }
            }
            Item {
                visible:deck.statsEnabled
                width:deck.statsWidth; height:parent.height
                Rectangle { x:-6; anchors.verticalCenter:parent.verticalCenter; width:1; height:parent.height-20; color:deck.controller.lineSoft }
                GridLayout {
                    anchors.centerIn:parent
                    width:parent.width
                    columns:2
                    columnSpacing:10; rowSpacing:deck.compact?2:9
                    Repeater {
                        model:[{key:"CPU",value:deck.controller.cpuPercent},{key:"RAM",value:deck.controller.memoryPercent},{key:"GPU",value:deck.controller.gpuPercent},{key:"DSK",value:deck.controller.diskPercent}]
                        ColumnLayout {
                            id: metric
                            required property var modelData
                            Layout.fillWidth:true
                            spacing:4
                            RowLayout {
                                Layout.fillWidth:true; spacing:2
                                Readout { text:modelData.key; font.pixelSize:10; color:deck.mutedInk; Layout.fillWidth:true }
                                Readout { text:String(modelData.value).padStart(2,"0")+"%"; font.pixelSize:deck.compact?10:12; color:deck.ink }
                            }
                            Rectangle {
                                visible:!deck.compact
                                Layout.fillWidth:true; Layout.preferredHeight:6
                                color:"transparent"
                                Row {
                                    id: meterSegments
                                    anchors.fill:parent
                                    spacing:2
                                    Repeater {
                                        model:10
                                        Rectangle {
                                            required property int index
                                            width:Math.max(1,Math.floor((meterSegments.width-18)/10))
                                            height:6
                                            color:index < Math.ceil(metric.modelData.value/10) ? deck.signalColor : deck.controller.lineSoft
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Item {
                width:deck.commandWidth; height:parent.height
                Rectangle { x:-6; anchors.verticalCenter:parent.verticalCenter; width:1; height:parent.height-20; color:deck.controller.lineSoft }
                RowLayout {
                    anchors.centerIn:parent
                    width:parent.width
                    spacing:6
                    GridLayout {
                        Layout.fillWidth:true
                        columns:deck.dense?2:3
                        columnSpacing:3; rowSpacing:2
                        Repeater {
                            model:[
                                {label:"Apps",cmd:["ryoku-shell","launcher"]},
                                {label:"Cfg",cmd:["ryoku-shell","quicksettings"]},
                                {label:"Term",cmd:["ryoku-app","terminal"]},
                                {label:"Files",cmd:["ryoku-app","files"]},
                                {label:"Web",cmd:["ryoku-app","browser"]},
                                {label:"Lock",cmd:["ryoku-shell","lock"]}
                            ]
                            Key {
                                required property int index
                                required property var modelData
                                visible:!deck.dense||index<2
                                Layout.fillWidth:true; Layout.preferredHeight:deck.compact?26:28
                                label:modelData.label.toLowerCase()
                                command:true
                                onPressed:deck.controller.execCommand(modelData.cmd)
                            }
                        }
                    }
                    Key {
                        Layout.preferredWidth:48
                        Layout.preferredHeight:deck.compact?26:28
                        label:"Styles"
                        framed:true
                        onPressed:deck.controller.togglePicker()
                    }
                }
            }
            Item {
                width:deck.volumeWidth; height:parent.height
                Rectangle { x:-6; anchors.verticalCenter:parent.verticalCenter; width:1; height:parent.height-20; color:deck.controller.lineSoft }
                Column {
                    anchors.centerIn:parent
                    width:parent.width
                    spacing:4
                    Readout { width:parent.width; text:deck.controller.networkName.toLowerCase(); color:deck.mutedInk; font.pixelSize:10 }
                    Readout { text:deck.controller.muted?"mute":"vol "+deck.controller.volumePercent+"%"; font.pixelSize:11; color:deck.signalColor }
                    Rectangle { width:parent.width; height:2; color:deck.controller.lineSoft; Rectangle { width:parent.width*Math.max(0,Math.min(1,deck.controller.volumePercent/100));height:2;color:deck.signalColor } }
                }
                MouseArea { anchors.fill:parent; acceptedButtons:Qt.LeftButton|Qt.RightButton; cursorShape:Qt.PointingHandCursor; onClicked:event=>event.button===Qt.RightButton?deck.controller.togglePicker():deck.controller.toggleMute();onWheel:event=>deck.controller.adjustVolume(event.angleDelta.y>0?.05:-.05) }
            }
        }
    }
}
