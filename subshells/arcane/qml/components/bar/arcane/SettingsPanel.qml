pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Ryoku.Ui.Singletons
import Quickshell
import Quickshell.Io
import shell.services as R
import "Cards.js" as C

Item {
    id: root
    required property var colors
    required property var prefs
    property bool preview: false
    property string page: "appearance"
    property string soundStatus: ""
    property bool soundBusy: false
    readonly property var cueNames: ["notification","notification-critical"]
    function currentCue(name) { return String(R.Config.sounds?.events?.[name]?.file || "") }
    function arcaneCue(name) { return soundDir+(name==="notification" ? "/chime.wav" : "/chime-critical.wav") }
    function applyCues(restore,index,backup) {
        if (index>=cueNames.length) {
            if (restore) set("previousChimes",backup)
            soundStatus=restore ? "Previous sounds restored" : "Arcane chimes selected"
            soundBusy=false
            return
        }
        const name=cueNames[index]
        if (restore && (!(name in backup) || currentCue(name)!==arcaneCue(name))) {
            if (name in backup) delete backup[name]
            applyCues(restore,index+1,backup)
            return
        }
        Bus.call("settings.patch",{path:"sounds.events."+name+".file",value:restore ? backup[name] : arcaneCue(name)},function(ok,result,error) {
            if (!ok) {
                soundStatus="Sound change failed; retry to finish"
                if (restore) set("previousChimes",backup)
                soundBusy=false
                return
            }
            if (restore) delete backup[name]
            applyCues(restore,index+1,backup)
        })
    }
    function restoreChimes() {
        if (preview || soundBusy) return
        soundBusy=true
        applyCues(true,0,Object.assign({},prefs.previousChimes || {}))
    }
    readonly property string soundDir: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME")+"/.local/share")+"/ryoku/arcane/sounds"
    function localAsset(name) {
        return decodeURIComponent(Qt.resolvedUrl("art/"+name).toString().replace(/^file:\/\//,""))
    }
    function installChimes() {
        if (preview || soundBusy || prepareSounds.running || copySounds.running) return
        soundBusy=true
        soundStatus="Preparing Arcane chimes…"
        prepareSounds.running=true
    }
    Process {
        id: prepareSounds
        command: ["mkdir","-p",root.soundDir]
        onExited: code => {
            if(code===0) copySounds.running=true
            else { root.soundStatus="Could not create sound directory"; root.soundBusy=false }
        }
    }
    Process {
        id: copySounds
        command: ["cp","--",root.localAsset("chime.wav"),root.localAsset("chime-critical.wav"),root.soundDir]
        onExited: code => {
            if(code!==0) { root.soundStatus="Could not copy Arcane chimes"; root.soundBusy=false; return }
            const backup=Object.assign({},root.prefs.previousChimes || {})
            for (const name of root.cueNames) {
                const current=root.currentCue(name)
                if (current!==root.arcaneCue(name)) backup[name]=current
                else if (!(name in backup)) backup[name]=""
            }
            root.set("previousChimes",backup)
            root.applyCues(false,0,backup)
        }
    }
    readonly property var order: C.normalizeOrder(prefs.moduleOrder)
    readonly property int moduleRows: page === "modules" && body.item ? body.item.rowCount : 0
    readonly property real bodyHeight: scroll.height
    signal changed()
    signal closeRequested()
    signal wallpapersRequested()
    function set(key,value) { prefs[key]=value; changed() }
    function enabledModule(id) {
        if (id === "media") return prefs.showMedia
        if (id === "weather") return prefs.showWeather
        return !Array.from(prefs.hiddenModules || []).includes(id)
    }
    function toggleModule(id) {
        if (id === "media") set("showMedia",!prefs.showMedia)
        else if (id === "weather") set("showWeather",!prefs.showWeather)
        else {
            let hidden=Array.from(prefs.hiddenModules || [])
            set("hiddenModules",hidden.includes(id) ? hidden.filter(x=>x!==id) : hidden.concat(id))
        }
    }
    function place(id,position) { set("modulePositions",C.positionModule(prefs.modulePositions,id,position)) }
    function move(index,delta) { set("moduleOrder",C.moveModule(order,index,delta)) }
    function resetModules() {
        prefs.moduleOrder=C.moduleIds.slice()
        prefs.hiddenModules=[]
        prefs.modulePositions=({})
        prefs.showMedia=true
        prefs.showWeather=true
        changed()
    }

    SettingsFrame { anchors.fill: parent; colors: root.colors }
    MouseArea { anchors.fill: parent }

    component Label: Text {
        color: root.colors.ink
        font.family: root.colors.serif
        font.pixelSize: 14
        Layout.fillWidth: true
        elide: Text.ElideRight
        Layout.minimumWidth: 80
    }
    component Segment: InkButton {
        colors: root.colors
        property bool tab: false
        background: Rectangle {
            color: "transparent"
            border.color: parent.marked ? root.colors.rule : "transparent"
            radius: 3
            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: 2
                color: parent.parent.marked ? root.colors.shadow : parent.parent.hovered ? root.colors.pale : "transparent"
                border.color: parent.parent.marked ? root.colors.rule : "transparent"
                opacity: 0.9
            }
            Rectangle {
                visible: parent.parent.marked
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(26,parent.width*0.4)
                height: 2
                color: root.colors.red
            }
        }
        contentItem: Text {
            text: parent.text
            color: parent.marked ? root.colors.ink : root.colors.muted
            font.family: root.colors.serif
            font.pixelSize: 13
            font.bold: parent.marked
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        implicitHeight: 31
        Layout.fillWidth: tab
        Layout.minimumWidth: tab ? 60 : 76
        Layout.preferredWidth: tab ? 1 : Math.max(76,contentItem.implicitWidth+20)
        Layout.maximumWidth: tab ? Infinity : 110
    }
    component Toggle: Switch {
        id: control
        implicitWidth: 50
        implicitHeight: 30
        padding: 0
        indicator: Rectangle {
            x: 1; y: (control.height-height)/2
            width: 48; height: 23; radius: 12
            color: control.checked ? root.colors.red : root.colors.shadow
            border.color: root.colors.rule
            Rectangle {
                x: control.checked ? parent.width-width-3 : 3
                anchors.verticalCenter: parent.verticalCenter
                width: 17; height: 17; radius: 9
                color: control.checked ? root.colors.ink : root.colors.muted
                Behavior on x { enabled: root.prefs.motion; NumberAnimation { duration: 140 } }
            }
        }
        contentItem: Item {}
    }
    component Rule: Rectangle {
        Layout.fillWidth: true
        height: 1
        color: root.colors.rule
        opacity: 0.42
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 34
        anchors.rightMargin: 34
        anchors.topMargin: 44
        anchors.bottomMargin: 40
        spacing: 9
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text { text: "A R C A N E"; color: root.colors.rule; font.family: root.colors.serif; font.pixelSize: 10; font.letterSpacing: 2 }
                Label { text: "Settings"; font.pixelSize: 29 }
            }
            InkButton { colors: root.colors; ornamental: true; text: "×"; Accessible.name: "Close settings"; onClicked: root.closeRequested() }
        }
        RowLayout {
            Layout.fillWidth: true
            Segment { tab: true; text: "Appearance"; marked: root.page==="appearance"; onClicked: root.page="appearance" }
            Segment { tab: true; text: "Modules"; marked: root.page==="modules"; onClicked: root.page="modules" }
        }
        Rule {}
        Flickable {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            clip: true
            contentWidth: width
            contentHeight: body.item ? body.item.implicitHeight+4 : 0
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            Loader {
                id: body
                width: Math.max(0,scroll.width-10)
                sourceComponent: root.page==="modules" ? modulesPage : appearancePage
                onLoaded: scroll.contentY=0
            }
        }
        InkButton {
            visible: root.page==="modules"
            Layout.fillWidth: true
            colors: root.colors
            ornamental: true
            text: "Reset modules"
            onClicked: root.resetModules()
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Credits:"
                color: root.colors.muted
                font.family: root.colors.serif
                font.pixelSize: 11
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                textFormat: Text.RichText
                text: "Designer, Creator and Maintainer: <a style='color:"+root.colors.ink+"; text-decoration: underline' href='https://github.com/aethctl'>aethctl</a>"
                color: root.colors.muted
                font.family: root.colors.serif
                font.pixelSize: 12
                onLinkActivated: link => Qt.openUrlExternally(link)
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
        }
    }
    Component {
        id: appearancePage
        ColumnLayout {
            spacing: 9
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                Repeater {
                    model: [{name:"Reliquary",detail:"Light parchment",night:false},{name:"Nocturne",detail:"Dark vellum",night:true}]
                    delegate: Rectangle {
                        id: swatch
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 86
                        radius: 3
                        color: modelData.night ? "#26221d" : "#d9c9a7"
                        border.color: root.prefs.darkPaper===modelData.night ? root.colors.red : root.colors.rule
                        border.width: root.prefs.darkPaper===modelData.night ? 2 : 1
                        clip: true
                        Image {
                            x: 8; y: 7
                            width: 52; height: 72
                            sourceSize.width: 130
                            source: "art/star"+(swatch.modelData.night ? "-night.png" : ".png")
                            fillMode: Image.PreserveAspectFit
                        }
                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 70
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 5
                            Text { text: swatch.modelData.name; font.family: root.colors.serif; font.pixelSize: 17; color: swatch.modelData.night ? "#e9d9b8" : "#392d23" }
                            Text { text: swatch.modelData.detail; font.family: root.colors.serif; font.pixelSize: 11; color: swatch.modelData.night ? "#b6a384" : "#756044" }
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 7
                            text: "◆"
                            color: swatch.modelData.night ? "#c39c76" : "#76513c"
                            visible: root.prefs.darkPaper===swatch.modelData.night
                            font.pixelSize: 10
                        }
                        TapHandler { onTapped: root.set("darkPaper",swatch.modelData.night) }
                        Accessible.role: Accessible.Button
                        Accessible.name: swatch.modelData.name+" theme"
                        Accessible.onPressAction: root.set("darkPaper",swatch.modelData.night)
                    }
                }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Bar style" }
                Segment { text: "Framed"; marked: root.prefs.barStyle==="framed"; onClicked: root.set("barStyle","framed") }
                Segment { text: "Pills"; marked: root.prefs.barStyle==="pills"; onClicked: root.set("barStyle","pills") }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Arrangement" }
                Segment { text: "Spread"; marked: root.prefs.barLayout==="spread"; onClicked: root.set("barLayout","spread") }
                Segment { text: "Fit"; marked: root.prefs.barLayout==="fit"; onClicked: root.set("barLayout","fit") }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: root.prefs.barLayout==="fit"
                Label { text: "Alignment" }
                Repeater {
                    model: ["left","center","right"]
                    delegate: Segment {
                        required property string modelData
                        text: modelData==="center" ? "Centre" : modelData.charAt(0).toUpperCase()+modelData.slice(1)
                        marked: root.prefs.fitAlignment===modelData
                        onClicked: root.set("fitAlignment",modelData)
                    }
                }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Deck depth" }
                Repeater {
                    model: ["shallow","balanced","deep"]
                    delegate: Segment {
                        required property string modelData
                        text: modelData.charAt(0).toUpperCase()+modelData.slice(1)
                        marked: root.prefs.deckDepth===modelData
                        onClicked: root.set("deckDepth",modelData)
                    }
                }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Card animations" }
                Toggle { checked: root.prefs.motion; Accessible.name: "Card animations"; onToggled: root.set("motion",checked) }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Notification sounds" }
                Segment { text: "Arcane"; enabled: !root.preview && !root.soundBusy; onClicked: root.installChimes() }
                Segment { text: "Restore"; enabled: !root.preview && !root.soundBusy && Object.keys(root.prefs.previousChimes || {}).length>0; onClicked: root.restoreChimes() }
                Segment { text: "Preview"; enabled: !root.preview; onClicked: Quickshell.execDetached(["ryoku-shell","sound","notification"]) }
            }
            Text { Layout.fillWidth: true; visible: !!root.soundStatus; text: root.soundStatus; color: root.colors.muted; font.family: root.colors.serif; font.pixelSize: 11 }
            InkButton { Layout.fillWidth: true; colors: root.colors; ornamental: true; text: "✧    Wallpaper gallery    ›"; onClicked: root.wallpapersRequested() }
        }
    }
    Component {
        id: modulesPage
        ColumnLayout {
            spacing: 3
            readonly property int rowCount: rows.count
            Text {
                Layout.fillWidth: true
                visible: root.prefs.barLayout==="fit"
                text: "Positions are used in Spread mode. Fit uses the selected alignment."
                wrapMode: Text.WordWrap
                color: root.colors.muted
                font.family: root.colors.serif
                font.pixelSize: 11
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Module"; color: root.colors.muted; font.pixelSize: 11 }
                Text { Layout.preferredWidth: 132; horizontalAlignment: Text.AlignHCenter; text: "LEFT  ·  CENTRE  ·  RIGHT"; color: root.colors.muted; font.pixelSize: 10; font.family: root.colors.serif }
                Text { Layout.preferredWidth: 76; horizontalAlignment: Text.AlignHCenter; text: "ORDER"; color: root.colors.muted; font.pixelSize: 10 }
                Text { Layout.preferredWidth: 50; horizontalAlignment: Text.AlignHCenter; text: "ON"; color: root.colors.muted; font.pixelSize: 10 }
            }
            Repeater {
                id: rows
                model: root.order
                delegate: RowLayout {
                    id: moduleRow
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    spacing: 6
                    Label { text: C.moduleNames[modelData] }
                    Row {
                        spacing: 3
                        Repeater {
                            model: ["left","center","right"]
                            delegate: InkButton {
                                required property string modelData
                                colors: root.colors
                                pill: true
                                width: 42; height: 30
                                text: modelData === "left" ? "L" : modelData === "center" ? "C" : "R"
                                marked: C.modulePosition(moduleRow.modelData,root.prefs.modulePositions)===modelData
                                Accessible.name: "Place "+C.moduleNames[moduleRow.modelData]+" "+modelData
                                onClicked: root.place(moduleRow.modelData,modelData)
                            }
                        }
                    }
                    InkButton { colors: root.colors; text: "↑"; implicitWidth: 32; enabled: index>0; Accessible.name: "Move up"; onClicked: root.move(index,-1) }
                    InkButton { colors: root.colors; text: "↓"; implicitWidth: 32; enabled: index<rows.count-1; Accessible.name: "Move down"; onClicked: root.move(index,1) }
                    Toggle { checked: root.enabledModule(modelData); Accessible.name: C.moduleNames[modelData]; onToggled: root.toggleModule(modelData) }
                }
            }
        }
    }
}
