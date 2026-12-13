pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R
import Ryoku.Ui.Singletons
import "Cards.js" as C

Item {
    id: root
    required property var colors
    required property string cardId
    required property string output
    property bool motion: true
    property bool preview: false
    signal closeRequested()
    readonly property real contentHeight: body.implicitHeight + 8
    readonly property real viewportHeight: scroll.height
    readonly property var audio: R.Audio.sink ? R.Audio.sink.audio : null
    readonly property bool monitoring: cardId === "wheel"
    readonly property bool musicOpen: cardId === "moon"
    function ownStats() { R.Sysinfo.setActive(root, monitoring && !preview); }
    function ownMusic() { R.Music.holdClock(root, musicOpen && !preview); }
    onMonitoringChanged: ownStats()
    onMusicOpenChanged: ownMusic()
    Component.onCompleted: { ownStats(); ownMusic(); }
    Component.onDestruction: { R.Sysinfo.setActive(root, false); R.Music.holdClock(root, false); }
    function route(name) { if (!preview) { R.ShellState.requestSurface(name, output); closeRequested(); } }
    function settings(page) { if (!preview) { Quickshell.execDetached(["ryoku-shell","hub","open",page]); closeRequested(); } }
    SystemClock { id: time; precision: SystemClock.Minutes }
    component Line: Text {
        color: root.colors.ink
        font.family: root.colors.serif
        font.pixelSize: 13
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        elide: Text.ElideRight
    }
    component Seal: InkButton {
        colors: root.colors
        animate: root.motion
        enabled: !root.preview
    }
    Flickable {
        id: scroll
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: root.contentHeight
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        ScrollBar.vertical: ScrollBar {
            id: scrollBar
            policy: ScrollBar.AsNeeded
            visible: scroll.contentHeight > scroll.height
            width: 9
            contentItem: Rectangle {
                implicitWidth: 5
                color: root.colors.rule
                opacity: scrollBar.pressed ? 1 : 0.7
            }
        }
        Loader {
            id: body
            width: Math.max(0, scroll.width - 14)
            y: Math.max(4,(scroll.height-implicitHeight)/2)
            sourceComponent: ({
                magician: magician, priestess: priestess, hermit: hermit,
                wheel: wheel, temperance: temperance, star: star,
                moon: moon, sun: sun, chariot: world
            })[root.cardId] || magician
            onLoaded: scroll.contentY = 0
        }
    }
    Component {
        id: magician
        Flow {
            spacing: 6
            Seal { text: "Applications"; onClicked: root.route("launcher") }
            Seal { text: "Settings"; onClicked: root.settings("desktop") }
            Seal { text: "Clipboard"; onClicked: root.route("clipboard") }
            Seal { text: "Quick settings"; onClicked: root.route("sidebar-left") }
        }
    }
    Component {
        id: priestess
        ColumnLayout {
            Line { text: R.Notifs.history.length + " notifications" }
            Flow {
                Layout.fillWidth: true; spacing: 6
                Seal { text: R.Notifs.hasUnread ? "Mark as read" : "All read"; onClicked: R.Notifs.markSeen(Date.now()) }
                Seal { text: "Open archive"; onClicked: root.route("sidebar-left") }
            }
            Repeater {
                model: R.Notifs.history.slice(0,4)
                delegate: Line {
                    required property var modelData
                    text: String(modelData.summary || modelData.appName || "Notification")
                }
            }
        }
    }
    Component {
        id: hermit
        ColumnLayout {
            spacing: 15
            Seal { Layout.fillWidth: true; implicitHeight: 44; ornamental: true; text: "Do not disturb"; marked: R.Flags.dnd; onClicked: R.Toggles.toggleDnd() }
            Seal { Layout.fillWidth: true; implicitHeight: 44; ornamental: true; text: "Keep awake"; marked: R.Flags.keepAwake; onClicked: R.Toggles.toggleCaffeine() }
            Seal { Layout.fillWidth: true; implicitHeight: 44; ornamental: true; text: "Night light"; marked: R.Toggles.nightOn; onClicked: R.Toggles.toggleNight() }
        }
    }
    Component {
        id: wheel
        ColumnLayout {
            Line { text: "Processor  ·  "+Math.round(R.Sysinfo.cpu*100)+"%" }
            Meter { Layout.fillWidth: true; value: R.Sysinfo.cpu; colors: root.colors }
            Line { text: "Memory  ·  "+Math.round(R.Sysinfo.mem*100)+"%" }
            Meter { Layout.fillWidth: true; value: R.Sysinfo.mem; colors: root.colors }
            Line { text: R.Battery.present ? "Battery  ·  "+R.Battery.pct+"%" : "Mains powered" }
            Seal { text: "Power menu"; onClicked: root.route("power") }
        }
    }
    Component {
        id: temperance
        ColumnLayout {
            spacing: 14
            Line { text: root.audio ? (root.audio.muted ? "Muted" : Math.round(root.audio.volume*100)+"%") : "No output"; font.pixelSize: 35; horizontalAlignment: Text.AlignHCenter }
            Line { text: "OUTPUT VOLUME"; color: root.colors.muted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter }
            Slider {
                id: volume
                Layout.fillWidth: true
                implicitHeight: 30
                Layout.minimumHeight: 30
                from: 0; to: root.audio ? Math.max(1, root.audio.volume, R.Config.audio.boost ? 1.5 : 1) : 1
                value: root.audio ? root.audio.volume : 0
                enabled: !!root.audio && !root.preview
                onMoved: if (root.audio) root.audio.volume = value
                background: Rectangle {
                    x: volume.leftPadding
                    y: volume.topPadding + (volume.availableHeight-height)/2
                    width: volume.availableWidth
                    height: 8
                    color: root.colors.shadow
                    border.color: root.colors.rule
                    Rectangle {
                        width: parent.width * Math.min(1,Math.max(0,volume.visualPosition))
                        height: parent.height
                        color: root.colors.red
                    }
                }
                handle: Rectangle {
                    x: volume.leftPadding + volume.visualPosition * (volume.availableWidth-width)
                    y: volume.topPadding + (volume.availableHeight-height)/2
                    width: 17; height: 21
                    color: root.colors.pale
                    border.color: root.colors.red
                }
            }
            Seal { Layout.fillWidth: true; ornamental: true; text: root.audio && root.audio.muted ? "Unmute" : "Mute"; enabled: !!root.audio && !root.preview; onClicked: root.audio.muted = !root.audio.muted }
        }
    }
    Component {
        id: star
        ColumnLayout {
            spacing: 12
            Line { text: R.Network.connection.online ? (R.Network.activeSsid || R.Network.kind) : "Offline"; font.pixelSize: 17; horizontalAlignment: Text.AlignHCenter }
            Seal { Layout.fillWidth: true; ornamental: true; text: "Wi-Fi"; marked: R.Toggles.wifiOn; onClicked: R.Toggles.toggleWifi() }
            Seal { Layout.fillWidth: true; ornamental: true; text: "Bluetooth"; marked: R.Toggles.btOn; onClicked: R.Toggles.toggleBt() }
            Seal { Layout.fillWidth: true; ornamental: true; text: "Connections"; onClicked: root.route("sidebar-left") }
        }
    }
    Component {
        id: moon
        ColumnLayout {
            spacing: 12
            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Math.min(210,root.width-24,Math.max(48,root.height*0.39))
                Layout.preferredHeight: Layout.preferredWidth
                source: R.Music.coverFor(R.Media.player)
                visible: R.Media.present && source.toString() !== ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }
            Line { text: R.Media.present ? R.Music.title : "No music playing"; font.pixelSize: 17; horizontalAlignment: Text.AlignHCenter }
            Line { visible: R.Media.present; text: R.Music.artist; color: root.colors.muted; horizontalAlignment: Text.AlignHCenter }
            Meter { visible: R.Media.present; Layout.fillWidth: true; colors: root.colors; value: R.Music.duration > 0 ? R.Music.position/R.Music.duration : 0 }
            RowLayout {
                Layout.fillWidth: true
                Seal { Layout.fillWidth: true; text: "◀"; enabled: !!R.Media.player && !root.preview; onClicked: R.Media.player.previous() }
                Seal { Layout.fillWidth: true; text: R.Media.playing ? "Ⅱ" : "▶"; enabled: !!R.Media.player && !root.preview; onClicked: R.Media.toggle() }
                Seal { Layout.fillWidth: true; text: "▶|"; enabled: !!R.Media.player && !root.preview; onClicked: R.Media.player.next() }
            }
        }
    }
    Component {
        id: sun
        ColumnLayout {
            spacing: 12
            Line { text: Qt.formatTime(time.date,"hh:mm"); font.pixelSize: 40; horizontalAlignment: Text.AlignHCenter }
            Line { text: Qt.formatDate(time.date,"dddd, d MMMM"); horizontalAlignment: Text.AlignHCenter; font.pixelSize: 15 }
            Line { text: R.Weather.available ? R.Weather.city+"  ·  "+R.Weather.temp+"  ·  "+R.Weather.condition : "Weather has not been configured." }
            Seal { text: "Quick settings"; onClicked: root.route("sidebar-left") }
        }
    }
    Component {
        id: world
        Flow {
            spacing: 6
            Repeater {
                model: C.workspaces(Wm.workspaces || [], root.output)
                delegate: Seal {
                    required property var modelData
                    required property int index
                    text: C.label(modelData,index)
                    marked: modelData.active === true
                    onClicked: Wm.focusWorkspace(C.key(modelData))
                }
            }
        }
    }
}
