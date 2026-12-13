pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import Lithic as L
import shell.services as Platform

PanelWindow {
    id: sheet
    required property var controller
    required property bool active
    readonly property bool compact: controller.presentedCompact
    readonly property var roles: {
        const fallback = L.Lithic.rolesFor("lithic")
        const palette = Platform.Scheme.roles
        const result = Object.assign({}, fallback)
        const mapping = {
            ground:"surface", stone1:"surfaceContainerLow", stone2:"surface",
            stone3:"surfaceContainer", stone4:"surfaceContainerHigh",
            slab:"surfaceContainerLow", field:"surfaceContainerHighest",
            vein:"outlineVariant", edge:"outline", fg:"onSurface",
            fg2:"onSurfaceVariant", fg3:"onSurfaceVariant",
            sel:"primary", onSel:"onPrimary", gold:"tertiary",
            goldInk:"tertiary", onGold:"onTertiary",
            container:"secondaryContainer", onContainer:"onSecondaryContainer"
        }
        for (const role in mapping) {
            const value = palette[mapping[role]]
            if (value) result[role] = Qt.color(value)
        }
        result.dark = palette.surface ? Qt.color(palette.surface).hslLightness < .5 : fallback.dark
        return result
    }
    readonly property var player: controller.mediaPlayer
    readonly property int screenWidth: controller.modelData ? controller.modelData.width : 1920
    readonly property bool mediaEnabled: controller.showMedia && (compact ? centerRoom >= (player ? 236 : 170) : screenWidth >= 700)
    readonly property var spaces: (Wm.workspaces || []).filter(w => !w.special && (!w.output || w.output === controller.outputName)).slice().sort((a,b) => Number(a.index || 0)-Number(b.index || 0)).slice(0,5)
    readonly property int motion: controller.motionDuration === 0 ? 0 : 1
    readonly property var currentSpace: spaces.find(w => String(w.id) === controller.workspaceKey || String(w.name) === controller.workspaceKey)
    readonly property string folio: currentSpace ? String(Number(currentSpace.index) > 0 ? currentSpace.index : spaces.indexOf(currentSpace)+1).padStart(2,"0") : ""
    readonly property bool narrow: screenWidth < 950
    readonly property int spaceWidth: Math.max(34, spaces.length * (compact ? 26 : 30) + 8)
    readonly property int leftWidth: 132 + spaceWidth
    readonly property int rightWidth: 194
    readonly property int centerRoom: Math.max(0, screenWidth - 24 - 2 * (Math.max(leftWidth, rightWidth) + 14))
    readonly property int centerWidth: Math.min(player ? 370 : 190, centerRoom)
    readonly property int panelWidth: compact ? screenWidth - 24 : mediaEnabled ? (narrow ? 700 : 920) : 420
    property real folioReveal: 1
    onFolioChanged: {
        if (duration(480) === 0 || !visible) folioReveal = 1
        else folioRoll.restart()
    }
    NumberAnimation {
        id: folioRoll
        target: sheet
        property: "folioReveal"
        from: 0
        to: 1
        duration: sheet.duration(480)
        easing.type: Easing.OutCubic
    }
    screen: controller.modelData
    anchors { top: true }
    margins.top: compact ? 8 : 12
    implicitWidth: Math.min(screenWidth-24, panelWidth)
    implicitHeight: compact ? 42 : mediaEnabled ? (narrow ? 202 : 236) : 184
    visible: active && !controller.hasFullscreen
    color: "transparent"
    exclusionMode: compact ? ExclusionMode.Normal : ExclusionMode.Ignore
    exclusiveZone: visible && compact ? 50 : 0
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "sukunabikona-kintsugi"

    readonly property var compactBounds: compact ? [
        { x:leftModule.x, width:leftModule.width, visible:leftModule.visible },
        { x:centerModule.x, width:centerModule.width, visible:centerModule.visible },
        { x:rightModule.x, width:rightModule.width, visible:rightModule.visible }
    ] : []
    mask: Region {
        Region { item: !sheet.compact ? hero : null }
        Region { item: sheet.compact ? leftModule : null }
        Region { item: sheet.compact && sheet.mediaEnabled ? centerModule : null }
        Region { item: sheet.compact ? rightModule : null }
    }

    function duration(ms) { return motion ? L.Lithic.duration(ms) : 0 }
    function wash(c,a) { return Qt.rgba(c.r,c.g,c.b,a) }

    component Ink: Text {
        font.family: L.Lithic.font.sans
        font.pixelSize: 13
        color: sheet.roles.fg
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
    component Mono: Ink {
        font.family: L.Lithic.font.mono
        font.pixelSize: 10
        color: sheet.roles.fg2
    }
    component Cut: L.CutRect {
        design: "lithic"
        fill: sheet.roles.ground
        strokeWidth: 1
        strokeColor: sheet.roles.vein
        cut: 7
    }
    component Plaque: Item {
        id: plaque
        property string label: ""
        property string symbol: ""
        property bool selected: false
        property bool available: true
        property bool line: false
        signal tapped()
        signal scroll(real delta)
        implicitWidth: sheet.compact ? 26 : 30
        implicitHeight: sheet.compact ? 26 : 30
        opacity: available ? 1 : .5
        Cut {
            anchors.fill: parent
            cut: 6 + (hit.pressed ? 4 : 0)
            fill: plaque.selected ? sheet.roles.container : hit.containsMouse ? sheet.roles.field : "transparent"
            strokeWidth: plaque.line ? 1 : 0
            strokeColor: sheet.roles.goldInk
            Behavior on cut { NumberAnimation { duration: sheet.duration(90); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.2,0,0,1,1,1] } }
            Behavior on fill { ColorAnimation { duration: sheet.duration(hit.containsMouse ? 160 : 100); easing.type: Easing.BezierSpline; easing.bezierCurve: [0.2,0,0,1,1,1] } }
        }
        Item {
            anchors.fill: parent
            transform: Translate {
                y: hit.pressed ? 1 : 0
                Behavior on y { NumberAnimation { duration: sheet.duration(90); easing.type: Easing.OutCubic } }
            }
            Ink {
                anchors.centerIn: parent
                text: plaque.label
                visible: plaque.symbol === ""
                color: plaque.selected ? sheet.roles.onContainer : plaque.line ? sheet.roles.goldInk : sheet.roles.fg2
                font.family: plaque.selected || /^[0-9]+$/.test(plaque.label) ? L.Lithic.font.mono : L.Lithic.font.sans
                font.pixelSize: 12
            }
            Shape {
                anchors.centerIn: parent
                width: 18; height: 18
                scale: sheet.compact ? .83 : 1
                visible: plaque.symbol !== ""
                antialiasing: true
                ShapePath {
                    strokeWidth: -1
                    fillColor: sheet.roles.fg
                    PathSvg {
                        path: {
                            switch(plaque.symbol) {
                            case "prev": return "M4 3H6V15H4Z M14 3L7 9L14 15Z"
                            case "next": return "M12 3H14V15H12Z M4 3L11 9L4 15Z"
                            case "pause": return "M5 3H8V15H5Z M10 3H13V15H10Z"
                            case "play": return "M5 2L15 9L5 16Z"
                            case "volume": return "M2 6H5L10 2V16L5 12H2Z M12 5Q17 9 12 13L11 11Q14 9 11 7Z"
                            case "mute": return "M2 6H5L10 2V16L5 12H2Z M12 6L17 11L16 12L11 7Z M16 6L17 7L12 12L11 11Z"
                            default: return ""
                            }
                        }
                    }
                }
            }
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            enabled: plaque.available
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: plaque.tapped()
            onWheel: event => plaque.scroll(event.angleDelta.y)
        }
    }
    component Ruler: Item {
        id: ruler
        implicitHeight: 8
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: sheet.roles.vein }
        Rectangle { anchors.bottom: parent.bottom; width: 21; height: 2; color: sheet.roles.sel }
        Repeater {
            model: Math.floor(ruler.width/8)
            Rectangle {
                required property int index
                x: index*8
                anchors.bottom: parent.bottom
                width: 1
                height: index%5===0 ? Math.min(7,ruler.height) : Math.min(3,ruler.height)
                color: index%5===0 ? sheet.roles.edge : sheet.roles.vein
            }
        }
    }
    component Index: Row {
        spacing: 0
        Repeater {
            model: sheet.spaces
            Plaque {
                id: key
                required property int index
                required property var modelData
                width: sheet.compact ? 26 : 30
                height: sheet.compact ? 26 : 30
                label: String(Number(modelData.index)>0?modelData.index:index+1).padStart(2,"0")
                selected: String(modelData.id)===sheet.controller.workspaceKey || String(modelData.name)===sheet.controller.workspaceKey
                onTapped: Wm.focusWorkspace(String(modelData.id || modelData.name))
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: key.selected ? (sheet.compact ? 14 : 18) : 4
                    height: 2
                    color: key.selected ? sheet.roles.sel : sheet.roles.edge
                    visible: key.selected || (Wm.windows||[]).some(w => (!w.output || w.output===sheet.controller.outputName) && (String(w.workspace)===String(key.modelData.id)||String(w.workspace)===String(key.modelData.name)))
                    Behavior on width { NumberAnimation { duration: sheet.duration(120); easing.type: Easing.OutCubic } }
                }
            }
        }
    }
    component Transport: Row {
        spacing: 0
        Plaque { symbol:"prev"; available:!!sheet.player&&sheet.player.canGoPrevious; onTapped:sheet.player.previous() }
        Plaque { symbol:sheet.player&&sheet.player.isPlaying?"pause":"play"; available:!!sheet.player&&sheet.player.canTogglePlaying; onTapped:sheet.player.togglePlaying() }
        Plaque { symbol:"next"; available:!!sheet.player&&sheet.player.canGoNext; onTapped:sheet.player.next() }
    }
    component Artwork: Item {
        id: plate
        implicitWidth: 70
        implicitHeight: 70
        Rectangle { anchors.fill: parent; anchors.margins: 3; color:sheet.roles.field }
        Image {
            id: image
            anchors.fill: parent; anchors.margins:4
            source: sheet.player ? sheet.player.trackArtUrl : ""
            asynchronous:true
            fillMode:Image.PreserveAspectCrop
        }
        Ink { anchors.centerIn:parent; text:"♪"; visible:image.status!==Image.Ready; color:sheet.roles.fg3; font.pixelSize:24 }
        Repeater {
            model:4
            Item {
                required property int index
                x:index%2===0?0:plate.width-width
                y:index<2?0:plate.height-height
                width:10;height:10
                Rectangle { anchors.top:parent.index<2?parent.top:undefined; anchors.bottom:parent.index>=2?parent.bottom:undefined; width:10;height:1;color:sheet.roles.edge }
                Rectangle { anchors.left:parent.index%2===0?parent.left:undefined; anchors.right:parent.index%2===1?parent.right:undefined; width:1;height:10;color:sheet.roles.edge }
            }
        }
    }
    component Volume: RowLayout {
        spacing:4
        Plaque { symbol:sheet.controller.muted?"mute":"volume"; width:28; onTapped:sheet.controller.toggleMute(); onScroll:delta=>sheet.controller.adjustVolume(delta>0?.05:-.05) }
        Mono { text:sheet.controller.volumePercent+"%"; color:sheet.roles.fg; Layout.preferredWidth:36 }
        Item {
            Layout.preferredWidth:32; Layout.preferredHeight:8
            Rectangle { anchors.centerIn:parent; width:parent.width; height:4; color:sheet.roles.field }
            Shape {
                anchors.fill:parent
                ShapePath {
                    strokeWidth:-1; fillColor:sheet.roles.sel
                    PathSvg {
                        path: {
                            const w=32*Math.max(0,Math.min(1,sheet.controller.volumePercent/100))
                            return w>0?"M0 2 H"+Math.max(0,w-3)+" L"+w+" 6 H0 Z":""
                        }
                    }
                }
            }
            MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onWheel:event=>sheet.controller.adjustVolume(event.angleDelta.y>0?.05:-.05); onClicked:event=>sheet.controller.adjustVolume(event.x/width-sheet.controller.volumePercent/100) }
        }
    }

    Cut {
        id: hero
        anchors.fill: parent
        visible: !sheet.compact
        enabled: !sheet.controller.transitioning
        opacity: sheet.controller.transitionAlpha
        transform: Scale {
            origin.x: sheet.width / 2
            origin.y: 0
            xScale: .82 + .18 * sheet.controller.transitionAlpha
            yScale: .23 + .77 * sheet.controller.transitionAlpha
        }
        cutTopLeft: sheet.compact ? 7 : 16
        cutTopRight: sheet.compact ? 7 : 16
        cutBottomLeft:7
        cutBottomRight:7
        Repeater {
            model: Math.floor((sheet.width-24)/24)*Math.floor((sheet.height-16)/24)
            Rectangle {
                required property int index
                readonly property int cols: Math.max(1,Math.floor((sheet.width-24)/24))
                x:12+(index%cols)*24
                y:12+Math.floor(index/cols)*24
                width:1;height:1
                color:sheet.wash(sheet.roles.fg,sheet.roles.dark ? .07 : .10)
            }
        }
        Repeater {
            model: 4
            Item {
                required property int index
                x: index % 2 === 0 ? (sheet.compact?5:8) : sheet.width-width-(sheet.compact?5:8)
                y: index < 2 ? (sheet.compact?5:8) : sheet.height-height-(sheet.compact?5:8)
                width:sheet.compact?7:13; height:width
                Rectangle { anchors.centerIn:parent; width:parent.width; height:1; color:sheet.wash(sheet.roles.fg,.24) }
                Rectangle { anchors.centerIn:parent; width:1; height:parent.height; color:sheet.wash(sheet.roles.fg,.24) }
            }
        }
        Loader {
            anchors.fill:parent
            anchors.margins:sheet.compact?10:24
            active: !sheet.compact
            sourceComponent:expandedContent
        }
    }

    Component {
        id: expandedContent
        ColumnLayout {
            spacing:10
            RowLayout {
                Layout.fillWidth:true
                Layout.fillHeight:true
                spacing:21
                Item {
                    id: monument
                    Layout.preferredWidth:sheet.mediaEnabled?(sheet.narrow?248:330):parent.width
                    Layout.fillWidth:!sheet.mediaEnabled
                    Layout.fillHeight:true
                    clip:true
                    Mono {
                        anchors.right:parent.right
                        anchors.bottom:parent.bottom
                        anchors.bottomMargin:-Math.round(height*.24 + (1-sheet.folioReveal)*32)
                        text:sheet.folio
                        font.pixelSize:sheet.narrow?130:168
                        font.weight:Font.Light
                        font.letterSpacing:-6
                        color:sheet.wash(sheet.roles.fg,.065)
                        opacity:sheet.folioReveal
                    }
                    Column {
                        anchors.left:parent.left
                        anchors.verticalCenter:parent.verticalCenter
                        width:parent.width
                        spacing:4
                        Mono {
                            width:parent.width
                            text:Qt.formatDate(sheet.controller.now,"dddd, d MMMM")
                            font.pixelSize:12
                        }
                        Ink {
                            width:parent.width
                            text:Qt.formatTime(sheet.controller.now,"HH:mm")
                            font.pixelSize:sheet.narrow?54:76
                            font.weight:Font.Bold
                            font.letterSpacing:-3
                        }
                    }
                    MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:sheet.controller.toggleRail() }
                }
                Rectangle {
                    visible:sheet.mediaEnabled
                    Layout.preferredWidth:1
                    Layout.fillHeight:true
                    color:sheet.wash(sheet.roles.edge,.52)
                }
                RowLayout {
                    visible:sheet.mediaEnabled
                    Layout.fillWidth:true
                    Layout.fillHeight:true
                    Layout.minimumWidth:0
                    spacing:16
                    Artwork {
                        Layout.preferredWidth:sheet.narrow?108:148
                        Layout.preferredHeight:sheet.narrow?108:148
                        Layout.alignment:Qt.AlignVCenter
                    }
                    ColumnLayout {
                        Layout.fillWidth:true
                        Layout.minimumWidth:0
                        spacing:5
                        Ink {
                            Layout.fillWidth:true
                            text:sheet.player?sheet.controller.trim(sheet.player.trackTitle,"Unknown track"):"Nothing playing"
                            font.pixelSize:sheet.narrow?21:28
                            font.weight:Font.Medium
                            wrapMode:Text.Wrap
                            maximumLineCount:2
                        }
                        Ink {
                            Layout.fillWidth:true
                            visible:!!sheet.player
                            text:sheet.player?sheet.controller.trim(sheet.player.trackArtist,"Unknown artist"):""
                            color:sheet.roles.fg2
                            font.pixelSize:14
                        }
                        Transport { Layout.topMargin:7 }
                    }
                }
            }
            Ruler { Layout.fillWidth:true; Layout.preferredHeight:8 }
            RowLayout {
                Layout.fillWidth:true
                Layout.preferredHeight:30
                spacing:10
                Index { Layout.alignment:Qt.AlignVCenter }
                Item { Layout.fillWidth:true; Layout.minimumWidth:0 }
                Volume {}
                Rectangle { Layout.preferredWidth:1; Layout.preferredHeight:18; color:sheet.roles.vein }
                Plaque { label:"Styles"; Layout.preferredWidth:62; onTapped:sheet.controller.togglePicker() }
            }
        }
    }
    component MiniSheet: Cut {
        id: module
        cut: 6
        height: sheet.height
        visible: sheet.compact
        property alias contents: body.data
        property real delay: 0
        property int travel: 0
        readonly property real reveal: Math.max(0, Math.min(1, (sheet.controller.transitionAlpha - delay) / (1 - delay)))
        enabled: !sheet.controller.transitioning
        opacity: reveal
        transform: [
            Scale {
                origin.x: module.width / 2
                origin.y: 0
                xScale: .7 + .3 * module.reveal
                yScale: .4 + .6 * module.reveal
            },
            Translate { x: module.travel * (1 - module.reveal) }
        ]
        Repeater {
            model: 2
            Item {
                required property int index
                x: index === 0 ? 6 : module.width-11
                y: 5
                width: 5; height: 5
                Rectangle { anchors.centerIn:parent; width:5; height:1; color:sheet.wash(sheet.roles.fg,.24) }
                Rectangle { anchors.centerIn:parent; width:1; height:5; color:sheet.wash(sheet.roles.fg,.24) }
            }
        }
        Item {
            id: body
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.topMargin: 4
            anchors.bottomMargin: 7
        }
        Ruler {
            anchors.left:parent.left; anchors.right:parent.right; anchors.bottom:parent.bottom
            anchors.leftMargin:10; anchors.rightMargin:10; anchors.bottomMargin:3
            height:3
        }
    }

    MiniSheet {
        id:leftModule
        delay: .12
        travel: 22
        anchors.left:parent.left
        width:Math.min(sheet.leftWidth,Math.max(0,sheet.width-sheet.rightWidth-12))
        contents: [ RowLayout {
            anchors.fill:parent
            spacing:8
            Item {
                Layout.preferredWidth:92
                Layout.fillHeight:true
                clip:true
                Mono {
                    anchors.right:parent.right
                    anchors.verticalCenter:parent.verticalCenter
                    text:sheet.folio
                    font.pixelSize:32
                    font.weight:Font.Light
                    font.letterSpacing:-2
                    color:sheet.wash(sheet.roles.fg,.075)
                    opacity:sheet.folioReveal
                }
                Column {
                    anchors.left:parent.left
                    anchors.verticalCenter:parent.verticalCenter
                    spacing:0
                    Ink { text:Qt.formatTime(sheet.controller.now,"HH:mm"); font.pixelSize:19; font.weight:Font.Bold; font.letterSpacing:-.8 }
                    Mono { text:Qt.formatDate(sheet.controller.now,"ddd, d MMM"); font.pixelSize:9 }
                }
                MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:sheet.controller.toggleRail() }
            }
            Rectangle { Layout.preferredWidth:1; Layout.preferredHeight:24; color:sheet.roles.vein }
            Index { Layout.fillWidth:true; Layout.alignment:Qt.AlignVCenter }
        } ]
    }
    MiniSheet {
        id:centerModule
        anchors.horizontalCenter:parent.horizontalCenter
        width:sheet.centerWidth
        visible:sheet.compact && sheet.mediaEnabled
        contents: [ RowLayout {
            anchors.fill:parent
            spacing:8
            Artwork { Layout.preferredWidth:30; Layout.preferredHeight:30 }
            ColumnLayout {
                Layout.fillWidth:true; Layout.minimumWidth:0
                spacing:0
                Ink { Layout.fillWidth:true; text:sheet.player?sheet.controller.trim(sheet.player.trackTitle,"Unknown track"):"Nothing playing"; font.pixelSize:13; font.weight:Font.Medium }
                Ink { Layout.fillWidth:true; visible:!!sheet.player; text:sheet.player?sheet.controller.trim(sheet.player.trackArtist,"Unknown artist"):""; font.pixelSize:10; color:sheet.roles.fg2 }
            }
            Transport { visible:!!sheet.player }
        } ]
    }
    MiniSheet {
        id:rightModule
        delay: .23
        travel: -22
        anchors.right:parent.right
        width:sheet.rightWidth
        contents: [ RowLayout {
            anchors.fill:parent
            spacing:8
            Volume {}
            Rectangle { Layout.preferredWidth:1; Layout.preferredHeight:24; color:sheet.roles.vein }
            Plaque { label:"Styles"; Layout.fillWidth:true; onTapped:sheet.controller.togglePicker() }
        } ]
    }
}
