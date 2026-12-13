pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Item {
    id: rail
    required property var controller
    required property var windowData
    required property bool compact
    readonly property real density: controller.railDensity
    readonly property int pad: Math.round(22*density)
    x:0; y:0
    width: Math.round(348*density)
    height: Math.round(1404*density)
    opacity: compact ? 0 : 1
    visible: opacity > 0

    function px(value) { return Math.max(1,Math.round(value*density)) }
    function tint(c, alpha) { return Qt.rgba(c.r,c.g,c.b,alpha) }

    Rectangle {
        anchors.fill: parent
        radius: rail.px(18)
        color: rail.tint(rail.controller.bg,.54)
        border.color: rail.tint(rail.controller.ivory,.24)
        border.width: 1
    }
    Rectangle {
        x: rail.pad; y: 1
        width: parent.width-2*rail.pad; height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position:0; color:"transparent" }
            GradientStop { position:.5; color:rail.tint(rail.controller.accent,.55) }
            GradientStop { position:1; color:"transparent" }
        }
    }
    component Label: Text {
        font.family: rail.controller.cleanFont
        font.pixelSize: Math.max(11,rail.px(14))
        color: rail.controller.ivory
        renderType: Text.QtRendering
        elide: Text.ElideRight
    }
    component Section: Label {
        font.pixelSize: rail.px(13)
        font.weight: Font.Medium
        color: rail.controller.soft
    }
    component Card: Rectangle {
        radius: rail.px(12)
        color: rail.tint(rail.controller.ivory,.055)
        border.color: rail.tint(rail.controller.ivory,.09)
        border.width:1
    }
    component Button: Rectangle {
        id: button
        required property string label
        property bool selected: false
        signal clicked()
        implicitHeight: rail.px(38)
        implicitWidth: rail.px(38)
        radius: rail.px(9)
        color: selected ? rail.controller.accent : hit.containsMouse ? rail.tint(rail.controller.ivory,.14) : rail.tint(rail.controller.ivory,.05)
        Label {
            anchors.centerIn: parent
            text:button.label
            color:button.selected?rail.controller.onAccent:rail.controller.ivory
            font.pixelSize:rail.px(13)
            font.weight:Font.Medium
        }
        MouseArea {
            id:hit
            anchors.fill:parent
            hoverEnabled:true
            cursorShape:Qt.PointingHandCursor
            onClicked:button.clicked()
        }
        Behavior on color { ColorAnimation { duration:rail.controller.motionDuration } }
    }
    ColumnLayout {
        anchors.fill:parent
        anchors.margins:rail.pad
        spacing:rail.px(13)
        RowLayout {
            Layout.fillWidth:true
            spacing:rail.px(8)
            Label { text:"力"; font.family:rail.controller.fontJp; font.pixelSize:rail.px(24); color:rail.controller.accent; font.weight:Font.Bold }
            Label { text:"Ryoku"; font.weight:Font.DemiBold; font.pixelSize:rail.px(17); Layout.fillWidth:true }
            Button { label:"Styles"; Layout.preferredWidth:rail.px(64); onClicked:rail.controller.togglePicker() }
            Button { label:"↗"; onClicked:rail.controller.toggleRail() }
        }
        Item {
            Layout.fillWidth:true
            Layout.preferredHeight:rail.px(150)
            Layout.fillHeight:true
            Column {
                anchors.centerIn:parent
                spacing:rail.px(4)
                Label {
                    anchors.horizontalCenter:parent.horizontalCenter
                    text:Qt.formatTime(rail.controller.now,"HH:mm")
                    font.family:rail.controller.displayFont
                    font.pixelSize:rail.px(74)
                    font.weight:Font.Light
                    font.letterSpacing:-rail.px(2)
                }
                Label {
                    anchors.horizontalCenter:parent.horizontalCenter
                    text:Qt.formatDate(rail.controller.now,"dddd, d MMMM")
                    color:rail.controller.soft
                    font.pixelSize:rail.px(14)
                }
            }
        }
        Section { text:"Workspaces" }
        RowLayout {
            Layout.fillWidth:true; spacing:rail.px(5)
            Repeater {
                model:5
                Button {
                    required property int index
                    Layout.fillWidth:true
                    label:String(index+1)
                    selected:rail.controller.workspaceActive(index)
                    onClicked:rail.controller.focusWorkspace(index)
                }
            }
        }
        Card {
            Layout.fillWidth:true
            Layout.preferredHeight:rail.px(208)
            visible:rail.controller.showMedia
            ColumnLayout {
                anchors.fill:parent; anchors.margins:rail.px(14); spacing:rail.px(10)
                Section { text:"Now playing" }
                RowLayout {
                    Layout.fillWidth:true; spacing:rail.px(12)
                    Rectangle {
                        Layout.preferredWidth:rail.px(78); Layout.preferredHeight:rail.px(78)
                        radius:rail.px(7); color:rail.controller.raised
                        Image { anchors.fill:parent; source:rail.controller.mediaPlayer?rail.controller.mediaPlayer.trackArtUrl:""; fillMode:Image.PreserveAspectCrop; asynchronous:true }
                        Label { anchors.centerIn:parent; text:"♪"; visible:!rail.controller.mediaPlayer; font.pixelSize:rail.px(28); color:rail.controller.soft }
                    }
                    ColumnLayout {
                        Layout.fillWidth:true; spacing:rail.px(4)
                        Label { Layout.fillWidth:true; text:rail.controller.mediaPlayer?rail.controller.trim(rail.controller.mediaPlayer.trackTitle,"Unknown track"):"Nothing playing"; font.weight:Font.DemiBold; font.pixelSize:rail.px(15) }
                        Label { Layout.fillWidth:true; text:rail.controller.mediaPlayer?rail.controller.trim(rail.controller.mediaPlayer.trackArtist,"Unknown artist"):""; color:rail.controller.soft; font.pixelSize:rail.px(12) }
                        RowLayout {
                            spacing:rail.px(4)
                            Button { label:"‹"; onClicked:{const p=rail.controller.mediaPlayer;if(p&&p.canGoPrevious)p.previous()} }
                            Button { label:rail.controller.mediaPlayer&&rail.controller.mediaPlayer.isPlaying?"Ⅱ":"▶"; selected:true; onClicked:{const p=rail.controller.mediaPlayer;if(p&&p.canTogglePlaying)p.togglePlaying()} }
                            Button { label:"›"; onClicked:{const p=rail.controller.mediaPlayer;if(p&&p.canGoNext)p.next()} }
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth:true; Layout.preferredHeight:rail.px(27); spacing:rail.px(3)
                    Repeater {
                        model:24
                        Rectangle {
                            required property int index
                            Layout.fillWidth:true
                            Layout.alignment:Qt.AlignVCenter
                            Layout.preferredHeight:rail.px(Math.max(2,Math.min(27,Number(rail.controller.cavaValues[index]||0)*.27)))
                            radius:width/2; color:rail.controller.accentQuiet
                            Behavior on implicitHeight { NumberAnimation { duration:Math.min(70,rail.controller.motionDuration) } }
                        }
                    }
                }
            }
        }
        Section { text:"System"; visible:rail.controller.showTelemetry }
        Card {
            Layout.fillWidth:true
            Layout.preferredHeight:rail.px(154)
            visible:rail.controller.showTelemetry
            GridLayout {
                anchors.fill:parent; anchors.margins:rail.px(14)
                columns:2; columnSpacing:rail.px(16); rowSpacing:rail.px(10)
                Repeater {
                    model:[{name:"CPU",value:rail.controller.cpuPercent},{name:"Memory",value:rail.controller.memoryPercent},{name:"GPU",value:rail.controller.gpuPercent},{name:"Disk",value:rail.controller.diskPercent}]
                    ColumnLayout {
                        required property var modelData
                        Layout.fillWidth:true; spacing:rail.px(5)
                        RowLayout {
                            Layout.fillWidth:true
                            Label { text:modelData.name; Layout.fillWidth:true; color:rail.controller.soft; font.pixelSize:rail.px(12) }
                            Label { text:modelData.value+"%"; font.weight:Font.Medium }
                        }
                        Rectangle {
                            Layout.fillWidth:true; Layout.preferredHeight:rail.px(4)
                            radius:height/2;color:rail.tint(rail.controller.ivory,.12)
                            Rectangle { width:parent.width*Math.max(0,Math.min(1,modelData.value/100));height:parent.height;radius:height/2;color:rail.controller.accent;Behavior on width { NumberAnimation { duration:rail.controller.motionDuration } } }
                        }
                    }
                }
            }
        }
        Card {
            Layout.fillWidth:true; Layout.preferredHeight:rail.px(111)
            visible:rail.controller.showTelemetry
            ColumnLayout {
                anchors.fill:parent;anchors.margins:rail.px(13);spacing:rail.px(5)
                Label { Layout.fillWidth:true;text:rail.controller.cpuName; font.pixelSize:rail.px(12);font.weight:Font.Medium }
                Label { Layout.fillWidth:true;text:rail.controller.gpuName; font.pixelSize:rail.px(12);color:rail.controller.soft }
                Label { Layout.fillWidth:true;text:rail.controller.osName+" · "+Math.round(rail.controller.ramTotalGiB)+" GB RAM"; font.pixelSize:rail.px(11);color:rail.controller.soft }
            }
        }
        Section { text:"Quick controls" }
        GridLayout {
            Layout.fillWidth:true; columns:2; rowSpacing:rail.px(6);columnSpacing:rail.px(6)
            Repeater {
                model:[{name:"Network",cmd:["ryoku-shell","hub","open","connections"]},{name:"Displays",cmd:["ryoku-shell","hub","open","displays"]},{name:"Power",cmd:["ryoku-shell","hub","open","gpu"]},{name:"Appearance",cmd:["ryoku-shell","hub","open","appearance"]}]
                Button {
                    required property var modelData
                    Layout.fillWidth:true; Layout.preferredHeight:rail.px(51)
                    label:modelData.name;onClicked:rail.controller.execCommand(modelData.cmd)
                }
            }
        }
        RowLayout {
            Layout.fillWidth:true
            Label { Layout.fillWidth:true; text:rail.controller.networkName === "ETHERNET" ? "Ethernet" : rail.controller.networkName === "OFFLINE" ? "Offline" : rail.controller.networkName;color:rail.controller.soft }
            Button { label:rail.controller.muted?"Muted":rail.controller.volumePercent+"%";Layout.preferredWidth:rail.px(74);onClicked:rail.controller.toggleMute() }
        }
        Section { text:"Launch" }
        GridLayout {
            Layout.fillWidth:true;columns:2;rowSpacing:rail.px(6);columnSpacing:rail.px(6)
            Repeater {
                model:[{name:"Apps",cmd:["ryoku-shell","launcher"]},{name:"Terminal",cmd:["ryoku-app","terminal"]},{name:"Files",cmd:["ryoku-app","files"]},{name:"Browser",cmd:["ryoku-app","browser"]}]
                Button { required property var modelData;Layout.fillWidth:true;Layout.preferredHeight:rail.px(49);label:modelData.name;onClicked:rail.controller.execCommand(modelData.cmd) }
            }
        }
        Item { Layout.preferredHeight:rail.px(4) }
        Rectangle { Layout.fillWidth:true;Layout.preferredHeight:1;color:rail.tint(rail.controller.ivory,.14) }
        RowLayout {
            Layout.fillWidth:true
            Button { Layout.fillWidth:true;label:"Lock";onClicked:rail.controller.execCommand(["ryoku-shell","lock"]) }
            Button { Layout.fillWidth:true;label:"Session";onClicked:rail.controller.execCommand(["ryoku-shell","quicksettings"]) }
        }
        Label { Layout.fillWidth:true;horizontalAlignment:Text.AlignHCenter;text:"Morph";color:rail.controller.soft;font.pixelSize:rail.px(11) }
    }
}
