pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../../../shared" as S
import "../../../bar/arcane/Cards.js" as C

Column {
    id: root
    property string widget: ""
    property var config: null
    readonly property bool openFirst: true
    readonly property int preferredWidth: 390
    readonly property var settings: read()
    readonly property string selected: C.cards.some(c=>c.id===settings.tarot) ? settings.tarot : "star"
    width: parent ? parent.width : 0
    spacing: 9

    function read() {
        if (!config || !widget) return {}
        const raw=config.get(widget+"Opts",config.writeMonitor)
        if (raw && typeof raw==="object") return Object.assign({},raw)
        try { return JSON.parse(String(raw || "{}")) || {} }
        catch (_) { return {} }
    }
    function choose(id) {
        if (!config || !widget || !C.cards.some(c=>c.id===id)) return
        const next=read()
        next.tarot=id
        config.set(widget+"Opts",JSON.stringify(next))
    }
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
        readonly property bool ryoSection: true
        readonly property string label: "Tarot"
        readonly property string gloss: ""
        width: root.width
        height: 0
    }
    GridLayout {
        width: root.width
        columns: 3
        columnSpacing: 5
        rowSpacing: 6
        Repeater {
            model: C.cards
            delegate: Button {
                id: tile
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 132
                padding: 5
                Accessible.name: modelData.name
                onClicked: root.choose(modelData.id)
                background: Rectangle {
                    radius: 3
                    color: tile.modelData.id===root.selected ? scheme.shadow : scheme.paper
                    border.color: tile.modelData.id===root.selected ? scheme.red : scheme.rule
                    border.width: tile.modelData.id===root.selected ? 2 : 1
                }
                contentItem: ColumnLayout {
                    spacing: 4
                    Image {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 53
                        Layout.preferredHeight: 86
                        source: Qt.resolvedUrl("../../../bar/arcane/art/"+tile.modelData.id+(scheme.night ? "-night.png" : ".png"))
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        Layout.fillWidth: true
                        text: tile.modelData.name
                        color: scheme.ink
                        font.family: scheme.serif
                        font.pixelSize: 10
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
