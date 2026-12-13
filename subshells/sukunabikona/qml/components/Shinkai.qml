pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Platform

PanelWindow {
    id: shinkai
    required property var controller
    required property bool active
    readonly property bool compact: controller.presentedCompact
    readonly property int screenWidth: controller.modelData ? controller.modelData.width : 1920
    readonly property bool mediaEnabled: controller.showMedia && screenWidth >= 800
    readonly property int contentWidth: Math.min(screenWidth-32, mediaEnabled ? Math.max(compact?620:550,(compact?744:660)-Math.max(0,(compact?158:178)-workspaceWidth)) : (compact?474:490))
    readonly property color primary: tone("primary", Platform.Theme.primary)
    readonly property color primaryInk: tone("onPrimary", Platform.Theme.onPrimary)
    readonly property color secondary: tone("secondary", Platform.Theme.secondary)
    readonly property color secondaryInk: tone("onSecondary", Platform.Theme.onSecondary)
    readonly property color tertiary: tone("tertiary", Platform.Theme.tertiary)
    readonly property color tertiaryInk: tone("onTertiary", Platform.Theme.onTertiary)
    readonly property color surface: tone("surfaceContainer", Platform.Theme.surfaceContainer)
    readonly property color surfaceHigh: tone("surfaceContainerHighest", Platform.Theme.surfaceContainerHighest)
    readonly property color surfaceInk: tone("onSurface", Platform.Theme.onSurface)
    readonly property color muted: tone("onSurfaceVariant", Platform.Theme.onSurfaceVariant)
    readonly property color mediaTone: tone("tertiaryContainer", Platform.Theme.tertiaryContainer)
    readonly property color mediaInk: tone("onTertiaryContainer", Platform.Theme.onTertiaryContainer)
    readonly property color mediaMuted: blend(mediaInk, mediaTone, .18)
    readonly property var workspaces: (Wm.workspaces || []).filter(w=>!w.special&&(!w.output||w.output===controller.outputName)).slice().sort((a,b)=>Number(a.index||0)-Number(b.index||0)).slice(0,5)
    readonly property int workspaceCount: Math.max(1,workspaces.length)
    readonly property int workspaceWidth: workspaceCount*(compact?26:30)+16+3*(workspaceCount-1)
    function tone(role, fallback) {
        const value = Platform.Scheme.roles[role]
        return value ? value : fallback
    }
    function blend(a,b,t) {
        return Qt.rgba(a.r*(1-t)+b.r*t,a.g*(1-t)+b.g*t,a.b*(1-t)+b.b*t,1)
    }
    readonly property int motion: controller.motionDuration
    screen:controller.modelData
    anchors { top:true }
    margins.top:12
    implicitWidth:contentWidth
    implicitHeight:compact ? 48 : 148
    visible:active&&!controller.hasFullscreen
    color:"transparent"
    exclusionMode:compact?ExclusionMode.Normal:ExclusionMode.Ignore
    exclusiveZone:visible&&compact?60:0
    WlrLayershell.layer:WlrLayer.Top
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.None
    WlrLayershell.namespace:"sukunabikona-shinkai"

    function flowerPath(w,h) {
        let points=[]
        for(let i=0;i<96;i++){
            const a=i*Math.PI*2/96
            const r=.438+.048*Math.cos(a*8)
            points.push([w*(.5+r*Math.cos(a)),h*(.5+r*Math.sin(a))])
        }
        return "M"+points.map(p=>p.map(v=>v.toFixed(2)).join(" ")).join(" L")+" Z"
    }

    component Type: Text {
        font.family:shinkai.controller.cleanFont
        font.pixelSize:14
        color:shinkai.surfaceInk
        elide:Text.ElideRight
        renderType:Text.QtRendering
    }

    component Glyph: Shape {
        id:glyph
        required property string name
        property color ink:shinkai.surfaceInk
        width:24;height:24
        antialiasing:true
        ShapePath {
            strokeWidth:-1
            fillColor:glyph.ink
            PathSvg {
                path:{
                    switch(glyph.name){
                    case "play":return "M8 5 V19 L19 12 Z"
                    case "pause":return "M7 5 H10 V19 H7 Z M14 5 H17 V19 H14 Z"
                    case "previous":return "M6 6 H8 V18 H6 Z M18 6 L9 12 L18 18 Z"
                    case "next":return "M16 6 H18 V18 H16 Z M6 6 L15 12 L6 18 Z"
                    case "volume":return "M3 9 H7 L13 4 V20 L7 15 H3 Z M16 8 Q21 12 16 16 L15 14 Q18 12 15 10 Z"
                    case "mute":return "M3 9 H7 L13 4 V20 L7 15 H3 Z M16 8 L22 14 L20.5 15.5 L14.5 9.5 Z M20.5 8 L22 9.5 L16 15.5 L14.5 14 Z"
                    case "network":return "M3 5 H21 V16 H14 V19 H17 V21 H7 V19 H10 V16 H3 Z M5 7 V14 H19 V7 Z"
                    case "apps":return "M4 4 H10 V10 H4 Z M14 4 H20 V10 H14 Z M4 14 H10 V20 H4 Z M14 14 H20 V20 H14 Z"
                    case "styles":return "M12 2 L15 7 L21 8 L17 13 L18 20 L12 17 L6 20 L7 13 L3 8 L9 7 Z"
                    case "settings":return "M3 5 H21 V7 H3 Z M7 3 H11 V9 H7 Z M3 11 H21 V13 H3 Z M15 9 H19 V15 H15 Z M3 17 H21 V19 H3 Z M8 15 H12 V21 H8 Z"
                    case "music":return "M10 4 L20 2 V16 Q20 20 16 20 Q12 20 12 17 Q12 14 16 14 L17 14 V7 L13 8 V19 Q13 23 9 23 Q5 23 5 20 Q5 17 9 17 H10 Z"
                    default:return ""
                    }
                }
            }
        }
    }

    component Action: Rectangle {
        id: action
        property string icon:""
        property string label:""
        property color fill:shinkai.surfaceHigh
        property color ink:shinkai.surfaceInk
        property bool selected:false
        property bool available:true
        property int restingRadius:height/2
        property real iconScale:1
        signal tapped()
        signal alternate()
        signal wheelMoved(real delta)
        implicitWidth:48;implicitHeight:48
        radius:hit.pressed?8:selected?12:restingRadius
        color:!available?shinkai.blend(fill,shinkai.surface,.3):hit.containsMouse?shinkai.blend(fill,ink,.10):fill
        Behavior on radius { NumberAnimation { duration:shinkai.motion; easing.type:Easing.OutBack } }
        Behavior on color { ColorAnimation { duration:Math.min(130,shinkai.motion) } }
        Glyph { anchors.centerIn:parent;name:action.icon;ink:action.ink;scale:action.iconScale;opacity:action.available?1:.55;visible:action.icon!=="" }
        Type { anchors.centerIn:parent;text:action.label;color:action.ink;visible:action.icon==="";font.weight:Font.DemiBold }
        MouseArea {
            id:hit
            anchors.fill:parent;hoverEnabled:true;enabled:action.available
            acceptedButtons:Qt.LeftButton|Qt.RightButton
            cursorShape:Qt.PointingHandCursor
            onClicked:event=>event.button===Qt.RightButton?action.alternate():action.tapped()
            onWheel:event=>action.wheelMoved(event.angleDelta.y)
        }
    }

    component Workspaces: Item {
        id: spaces
        Row {
            anchors.centerIn:parent
            spacing:3
            Repeater {
                model:shinkai.workspaces
                Rectangle {
                    id:key
                    required property int index
                    required property var modelData
                    readonly property bool selected:String(modelData.id)===shinkai.controller.workspaceKey||String(modelData.name)===shinkai.controller.workspaceKey
                    readonly property bool occupied:(Wm.windows||[]).some(w=>(!w.output||w.output===shinkai.controller.outputName)&&(String(w.workspace||"")===String(modelData.id)||String(w.workspace||"")===String(modelData.name)))
                    width:(shinkai.compact?26:30)+(selected?16:0)
                    height:shinkai.compact?32:36
                    topLeftRadius:selected?height/2:index===0?height/2:8
                    bottomLeftRadius:topLeftRadius
                    topRightRadius:selected?height/2:index===shinkai.workspaces.length-1?height/2:8
                    bottomRightRadius:topRightRadius
                    color:selected?shinkai.secondary:hit.containsMouse?shinkai.blend(shinkai.surfaceHigh,shinkai.surfaceInk,.08):shinkai.surface
                    Behavior on width { NumberAnimation { duration:shinkai.motion; easing.type:Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration:shinkai.motion } }
                    Type {
                        anchors.centerIn:parent
                        text:String(Number(key.modelData.index)>0?key.modelData.index:key.index+1)
                        font.pixelSize:13
                        font.weight:key.selected?Font.Bold:Font.Medium
                        color:key.selected?shinkai.secondaryInk:shinkai.surfaceInk
                    }
                    Rectangle {
                        anchors.horizontalCenter:parent.horizontalCenter
                        anchors.bottom:parent.bottom
                        anchors.bottomMargin:3
                        width:4;height:3;radius:1.5
                        visible:key.occupied&&!key.selected
                        color:shinkai.secondary
                    }
                    MouseArea {
                        id:hit
                        anchors.fill:parent
                        hoverEnabled:true
                        cursorShape:Qt.PointingHandCursor
                        onClicked:Wm.focusWorkspace(String(key.modelData.id||key.modelData.name))
                    }
                }
            }
        }
    }

    component Transport: RowLayout {
        spacing:4
        Action {
            Layout.preferredWidth:shinkai.compact?26:30;Layout.preferredHeight:shinkai.compact?26:30
            icon:"previous";fill:shinkai.mediaTone;ink:shinkai.mediaInk;iconScale:.85
            available:!!shinkai.controller.mediaPlayer&&shinkai.controller.mediaPlayer.canGoPrevious
            onTapped:shinkai.controller.mediaPlayer.previous()
        }
        Action {
            Layout.preferredWidth:shinkai.compact?34:44;Layout.preferredHeight:shinkai.compact?34:44
            icon:shinkai.controller.mediaPlayer&&shinkai.controller.mediaPlayer.isPlaying?"pause":"play"
            fill:shinkai.primary;ink:shinkai.primaryInk;iconScale:shinkai.compact?.85:1
            selected:!!shinkai.controller.mediaPlayer&&shinkai.controller.mediaPlayer.isPlaying
            available:!!shinkai.controller.mediaPlayer&&shinkai.controller.mediaPlayer.canTogglePlaying
            onTapped:shinkai.controller.mediaPlayer.togglePlaying()
        }
        Action {
            Layout.preferredWidth:shinkai.compact?26:30;Layout.preferredHeight:shinkai.compact?26:30
            icon:"next";fill:shinkai.mediaTone;ink:shinkai.mediaInk;iconScale:.85
            available:!!shinkai.controller.mediaPlayer&&shinkai.controller.mediaPlayer.canGoNext
            onTapped:shinkai.controller.mediaPlayer.next()
        }
    }

    component MediaCard: Rectangle {
        id:media
        color:shinkai.mediaTone
        radius:shinkai.compact?24:28
        RowLayout {
            anchors.fill:parent;anchors.margins:shinkai.compact?6:10;spacing:8
            Rectangle {
                id:cover
                Layout.preferredWidth:shinkai.compact?28:64
                Layout.preferredHeight:shinkai.compact?28:64
                Layout.alignment:Qt.AlignVCenter
                radius:width/2
                color:shinkai.primary
                Rectangle {
                    id:circleMask
                    anchors.fill:parent
                    radius:width/2
                    color:"white"
                    visible:false
                    layer.enabled:true
                }
                Image {
                    id:art
                    anchors.fill:parent
                    source:shinkai.controller.mediaPlayer?shinkai.controller.mediaPlayer.trackArtUrl:""
                    fillMode:Image.PreserveAspectCrop
                    asynchronous:true
                    layer.enabled:status===Image.Ready
                    layer.effect: MultiEffect {
                        maskEnabled:true
                        maskSource:circleMask
                        maskThresholdMin:.5
                        maskSpreadAtMin:1
                    }
                }
                Glyph { anchors.centerIn:parent;name:"music";ink:shinkai.primaryInk;visible:art.status!==Image.Ready }
            }
            ColumnLayout {
                Layout.fillWidth:true;Layout.minimumWidth:0;spacing:3
                Type { Layout.fillWidth:true;text:shinkai.controller.mediaPlayer?shinkai.controller.trim(shinkai.controller.mediaPlayer.trackTitle,"Unknown track"):"Nothing playing";font.pixelSize:shinkai.compact?13:18;font.weight:Font.DemiBold;color:shinkai.mediaInk }
                Type { Layout.fillWidth:true;text:shinkai.controller.mediaPlayer?shinkai.controller.trim(shinkai.controller.mediaPlayer.trackArtist,"Unknown artist"):"";visible:!!shinkai.controller.mediaPlayer;font.pixelSize:shinkai.compact?10:12;color:shinkai.mediaMuted }
                RowLayout {
                    visible:!shinkai.compact&&!!shinkai.controller.mediaPlayer
                    Layout.fillWidth:true;Layout.preferredHeight:8;spacing:3
                    Repeater {
                        model:18
                        Rectangle {
                            required property int index
                            Layout.fillWidth:true;Layout.alignment:Qt.AlignVCenter
                            Layout.preferredHeight:Math.max(3,Math.min(8,Number(shinkai.controller.cavaValues[index]||0)*.08))
                            color:shinkai.mediaInk;radius:height/2
                            Behavior on implicitHeight { NumberAnimation {duration:Math.min(80,shinkai.motion)} }
                        }
                    }
                }
            }
            Transport {}
        }
    }

    component Volume: Rectangle {
        id:volume
        radius:height/2;color:shinkai.secondary
        readonly property real fraction:Math.max(0,Math.min(1,shinkai.controller.volumePercent/100))
        RowLayout {
            anchors.fill:parent;anchors.margins:6;spacing:4
            Action {
                Layout.preferredWidth:36;Layout.preferredHeight:36
                icon:shinkai.controller.muted?"mute":"volume"
                fill:shinkai.secondaryInk;ink:shinkai.secondary
                onTapped:shinkai.controller.toggleMute()
                onWheelMoved:delta=>shinkai.controller.adjustVolume(delta>0?.05:-.05)
            }
            Item {
                Layout.fillWidth:true;Layout.fillHeight:true
                Column {
                    anchors.verticalCenter:parent.verticalCenter;width:parent.width;spacing:3
                    Type { text:shinkai.controller.volumePercent+"%";color:shinkai.secondaryInk;font.pixelSize:12;font.weight:Font.Bold }
                    Rectangle {
                        width:parent.width-4;height:8;radius:4;color:shinkai.blend(shinkai.secondary,shinkai.secondaryInk,.27)
                        Rectangle { width:Math.max(0,parent.width*volume.fraction);height:8;radius:4;color:shinkai.secondaryInk;Behavior on width { NumberAnimation {duration:shinkai.motion} } }
                    }
                }
                MouseArea {
                    anchors.fill:parent
                    cursorShape:Qt.PointingHandCursor
                    onClicked:event=>shinkai.controller.adjustVolume(Math.max(0,Math.min(1,event.x/width))-shinkai.controller.volumePercent/100)
                    onWheel:event=>shinkai.controller.adjustVolume(event.angleDelta.y>0?.05:-.05)
                }
            }
        }
    }

    Loader {
        anchors.fill:parent
        enabled: !shinkai.controller.transitioning
        opacity: shinkai.controller.transitionAlpha
        transform: Scale {
            origin.x: shinkai.width / 2
            origin.y: shinkai.height / 2
            xScale: Math.min(1, .54 + .46 * shinkai.controller.transitionReveal)
            yScale: Math.min(1, .65 + .35 * shinkai.controller.transitionReveal) - Math.max(0, shinkai.controller.transitionReveal - 1) * .9
        }
        sourceComponent:shinkai.compact?compactContent:expandedContent
    }

    Component {
        id:expandedContent
        RowLayout {
            spacing:10
            Item {
                Layout.preferredWidth:144;Layout.fillHeight:true
                Shape {
                    anchors.fill:parent;antialiasing:true
                    ShapePath {strokeWidth:-1;fillColor:shinkai.primary;PathSvg {path:shinkai.flowerPath(144,148)}}
                }
                Column {
                    anchors.centerIn:parent;spacing:2
                    Type { anchors.horizontalCenter:parent.horizontalCenter;text:Qt.formatTime(shinkai.controller.now,"HH:mm");font.pixelSize:34;font.weight:Font.Bold;color:shinkai.primaryInk }
                    Type { anchors.horizontalCenter:parent.horizontalCenter;text:Qt.formatDate(shinkai.controller.now,"ddd, d MMM");font.pixelSize:13;font.weight:Font.Medium;color:shinkai.primaryInk }
                }
                MouseArea { anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:shinkai.controller.toggleRail() }
            }
            ColumnLayout {
                Layout.fillWidth:true;Layout.fillHeight:true;spacing:8
                MediaCard { visible:shinkai.mediaEnabled;Layout.fillWidth:true;Layout.preferredHeight:92 }
                Rectangle {
                    visible:!shinkai.mediaEnabled
                    Layout.fillWidth:true;Layout.fillHeight:true
                    radius:32;color:shinkai.tertiary
                    ColumnLayout {
                        anchors.fill:parent;anchors.margins:14;spacing:8
                        RowLayout {
                            Layout.fillWidth:true
                            Glyph { name:"network";ink:shinkai.tertiaryInk }
                            Type { Layout.fillWidth:true;text:shinkai.controller.networkName.toLowerCase();font.pixelSize:19;font.weight:Font.Bold;color:shinkai.tertiaryInk }
                            Type { text:shinkai.controller.windowCount+" windows";color:shinkai.tertiaryInk;font.pixelSize:12 }
                        }
                        Workspaces { Layout.fillWidth:true;Layout.fillHeight:true }
                    }
                }
                RowLayout {
                    Layout.fillWidth:true;Layout.preferredHeight:48;spacing:6
                    Workspaces { visible:shinkai.mediaEnabled;Layout.preferredWidth:shinkai.workspaceWidth;Layout.fillHeight:true }
                    Volume { Layout.preferredWidth:96;Layout.fillWidth:true;Layout.fillHeight:true }
                    Action { Layout.preferredWidth:44;Layout.fillHeight:true;icon:"apps";fill:shinkai.tertiary;ink:shinkai.tertiaryInk;restingRadius:18;onTapped:shinkai.controller.openLauncher() }
                    Action { Layout.preferredWidth:44;Layout.fillHeight:true;icon:"settings";fill:shinkai.surfaceHigh;restingRadius:16;onTapped:shinkai.controller.execCommand(["ryoku-shell","quicksettings"]) }
                    Action { Layout.preferredWidth:64;Layout.fillHeight:true;label:"Styles";fill:shinkai.primary;ink:shinkai.primaryInk;restingRadius:24;onTapped:shinkai.controller.togglePicker() }
                }
            }
        }
    }
    Component {
        id:compactContent
        RowLayout {
            spacing:6
            Workspaces { Layout.preferredWidth:shinkai.workspaceWidth;Layout.fillHeight:true }
            MediaCard { visible:shinkai.mediaEnabled;Layout.fillWidth:true;Layout.fillHeight:true }
            Volume { Layout.preferredWidth:96;Layout.fillHeight:true }
            Action { Layout.preferredWidth:44;Layout.fillHeight:true;icon:"settings";fill:shinkai.surfaceHigh;restingRadius:15;onTapped:shinkai.controller.execCommand(["ryoku-shell","quicksettings"]) }
            Action { Layout.preferredWidth:64;Layout.fillHeight:true;label:"Styles";fill:shinkai.tertiary;ink:shinkai.tertiaryInk;restingRadius:18;onTapped:shinkai.controller.togglePicker() }
            Rectangle {
                Layout.fillWidth:!shinkai.mediaEnabled;Layout.preferredWidth:78;Layout.fillHeight:true
                radius:18;color:shinkai.primary
                Type { anchors.centerIn:parent;text:Qt.formatTime(shinkai.controller.now,"HH:mm");font.pixelSize:18;font.weight:Font.Bold;color:shinkai.primaryInk }
                MouseArea { anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:shinkai.controller.toggleRail() }
            }
        }
    }
}
