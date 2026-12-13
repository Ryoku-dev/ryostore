pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import shell.services as R
import "../../../shared" as S

Item {
    id: root
    property string faceId: ""
    property string kind: "canvas"
    property string prefix: ""
    property var screen
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})
    readonly property real factor: Math.max(0.2,scaleCfg)
    readonly property real faceWidth: faceId==="quickdeck" ? (sizeCfg==="horizontal" ? 500 : 56) : faceId.startsWith("decor-") ? 150 : faceId==="visualiser" ? 320 : faceId==="weather" ? 310 : faceId==="astrarium" ? 240 : faceId==="muse" ? 340 : 300
    readonly property real faceHeight: faceId==="quickdeck" ? (sizeCfg==="horizontal" ? 52 : 472) : faceId.startsWith("decor-") ? 239 : faceId==="visualiser" ? 320 : faceId==="weather" ? 342 : faceId==="astrarium" ? 240 : faceId==="muse" ? 152 : 174
    implicitWidth: faceWidth*factor
    implicitHeight: faceHeight*factor
    width: implicitWidth
    height: implicitHeight
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/arcane/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter { id: prefs; property bool darkPaper: false }
    }
    S.ArcanePalette { id: scheme; night: prefs.darkPaper }
    Item {
        width: root.faceWidth
        height: root.faceHeight
        scale: root.factor
        transformOrigin: Item.TopLeft
        Loader {
            anchors.fill: parent
            active: root.faceId !== ""
            sourceComponent: root.faceId==="astrarium" ? astrarium : root.faceId==="muse" ? muse : root.faceId==="wheel" ? wheel : instruments
        }
    }
    Component {
        id: instruments
        Instruments { colors: scheme; faceId: root.faceId; screen: root.screen; sizeCfg: root.sizeCfg; optionOverrides: root.optionOverrides }
    }
    Component {
        id: astrarium
        Item {
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: width/2
                color: scheme.paper
                border.color: scheme.rule
                border.width: 2
            }
            Repeater {
                model: [12,20,42]
                delegate: Rectangle {
                    required property int modelData
                    anchors.fill: parent
                    anchors.margins: modelData
                    radius: width/2
                    color: "transparent"
                    border.color: scheme.rule
                    opacity: modelData===20 ? 0.4 : 0.8
                }
            }
            Repeater {
                model: 60
                delegate: Item {
                    required property int index
                    anchors.fill: parent
                    rotation: index*6
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 19
                        width: index%5===0 ? 2 : 1
                        height: index%5===0 ? 9 : 4
                        color: scheme.rule
                    }
                }
            }
            Repeater {
                model: ["XII","III","VI","IX"]
                delegate: Item {
                    required property int index
                    required property string modelData
                    anchors.fill: parent
                    Text {
                        x: (parent.width-width)/2+Math.sin(index*Math.PI/2)*82
                        y: (parent.height-height)/2-Math.cos(index*Math.PI/2)*82
                        text: modelData
                        color: scheme.ink
                        font.family: scheme.serif
                        font.pixelSize: 13
                    }
                }
            }
            Item {
                anchors.fill: parent
                rotation: (clock.date.getHours()%12+clock.date.getMinutes()/60)*30
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height/2-48; width: 4; height: 54; radius: 2; color: scheme.red }
            }
            Item {
                anchors.fill: parent
                rotation: clock.date.getMinutes()*6
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height/2-67; width: 2; height: 74; color: scheme.ink }
            }
            Rectangle { anchors.centerIn: parent; width: 9; height: 9; radius: 5; color: scheme.rule }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 150
                text: Qt.formatDate(clock.date,"dd MMM").toUpperCase()
                color: scheme.muted
                font.family: scheme.serif
                font.pixelSize: 12
                font.letterSpacing: 2
            }
        }
    }
    Component {
        id: muse
        S.Paper {
            colors: scheme
            ornament: false
            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 14
                Rectangle {
                    Layout.preferredWidth: 108
                    Layout.preferredHeight: 108
                    radius: 3
                    clip: true
                    color: "#211e19"
                    border.color: scheme.rule
                    Image {
                        anchors.fill: parent
                        anchors.margins: 5
                        source: R.Music.coverFor(R.Media.player)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }

                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 7
                    Text { text: "XVIII  ·  THE MUSE"; font.family: scheme.serif; color: scheme.muted; font.pixelSize: 10; font.letterSpacing: 1 }
                    Text { Layout.fillWidth: true; text: R.Media.present ? R.Music.title : "No music playing"; color: scheme.ink; font.family: scheme.serif; font.pixelSize: 16; elide: Text.ElideRight }
                    Text { Layout.fillWidth: true; text: R.Media.present ? R.Music.artist : ""; color: scheme.muted; font.family: scheme.serif; font.pixelSize: 12; elide: Text.ElideRight }
                    RowLayout {
                        Layout.fillWidth: true
                        S.InkButton { colors: scheme; pill: true; text: "◀"; enabled: !!R.Media.player; onClicked: R.Media.player.previous() }
                        S.InkButton { colors: scheme; pill: true; text: R.Media.playing ? "Ⅱ" : "▶"; enabled: !!R.Media.player; onClicked: R.Media.toggle() }
                        S.InkButton { colors: scheme; pill: true; text: "▶|"; enabled: !!R.Media.player; onClicked: R.Media.player.next() }
                    }
                }
            }
        }
    }
    Component {
        id: wheel
        S.Paper {
            id: instrument
            colors: scheme
            ornament: false
            Component.onCompleted: R.Sysinfo.setActive(instrument,true)
            Component.onDestruction: R.Sysinfo.setActive(instrument,false)
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 5
                Text { Layout.alignment: Qt.AlignHCenter; text: "X  ·  WHEEL OF FORTUNE"; color: scheme.muted; font.family: scheme.serif; font.pixelSize: 11; font.letterSpacing: 1 }
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 12
                    Repeater {
                        model: [{name:"CPU",value:R.Sysinfo.cpu},{name:"MEMORY",value:R.Sysinfo.mem}]
                        delegate: Item {
                            id: dial
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            readonly property real value: Math.max(0,Math.min(1,Number(modelData.value)||0))
                            Rectangle { anchors.centerIn: parent; width: 100; height: 100; radius: 50; color: "transparent"; border.color: scheme.rule }
                            Rectangle { anchors.centerIn: parent; width: 73; height: 73; radius: 37; color: "transparent"; border.color: scheme.rule; opacity: 0.4 }
                            Repeater {
                                model: 24
                                delegate: Item {
                                    required property int index
                                    width: 100; height: 100
                                    anchors.centerIn: parent
                                    rotation: index*15
                                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 4; width: 3; height: 8; color: index/24<dial.value ? scheme.red : scheme.shadow }
                                }
                            }
                            Column {
                                anchors.centerIn: parent
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(dial.value*100)+"%"; font.family: scheme.serif; font.pixelSize: 23; color: scheme.ink }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: dial.modelData.name; font.family: scheme.serif; font.pixelSize: 10; color: scheme.muted }
                            }
                        }
                    }
                }
            }
        }
    }
}
