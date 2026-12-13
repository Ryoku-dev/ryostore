pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.Blobs
import shell.services as R
import "../../bar/arcane/Cards.js" as C

Item {
    id: root
    required property var colors
    property var options: ({})
    readonly property string cardId: C.cards.some(c=>c.id===options.tarot) ? options.tarot : "star"
    readonly property string sinkName: R.Audio.sink ? String(R.Audio.sink.name || "") : ""
    readonly property bool wanted: visible && sinkName.length>0
    readonly property bool shared: sinkName.length>0 && R.Audio.musicSink===sinkName
    readonly property bool sharedWanted: wanted && shared
    readonly property var levels: shared ? R.AudioBars.levels : outputFeed.levels
    readonly property real peak: Math.max(0,...levels)
    readonly property real energy: shared ? R.AudioBars.energy : outputFeed.energy
    onSharedWantedChanged: R.AudioBars.setActive(root,sharedWanted)
    Component.onCompleted: R.AudioBars.setActive(root,sharedWanted)
    Component.onDestruction: R.AudioBars.setActive(root,false)

    CavaFeed {
        id: outputFeed
        active: root.wanted && !root.shared && !R.Perf.pillFrozen
        bars: 40
        framerate: 30
        method: "pipewire"
        source: root.sinkName ? root.sinkName+".monitor" : "auto"
        autosens: true
        sensitivity: 150
        noiseReduction: 25
        peakFollow: true
        staleMs: 120
    }

    Repeater {
        model: 2
        delegate: Item {
            id: wing
            required property int index
            width: (root.width-card.width)/2-10
            height: card.height
            x: index===0 ? card.x-width : card.x+card.width
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 12
                delegate: Item {
                    id: band
                    required property int index
                    readonly property int frequency: Math.round(index*39/11)
                    readonly property real value: Math.max(0,Math.min(1,root.levels[frequency] || 0))
                    readonly property real reach: 0.42+0.58*Math.sin((index+1)*Math.PI/13)
                    width: wing.width
                    height: wing.height/12
                    y: index*height
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: wing.index===0 ? parent.width-width : 0
                        width: Math.max(2,band.width*band.reach*(0.10+0.90*Math.pow(band.value,0.65)))
                        height: Math.max(2,band.height*0.34)
                        color: band.index%4===0 ? root.colors.red : root.colors.rule
                        opacity: 0.62+band.value*0.38
                    }
                }
            }
        }
    }
    Image {
        id: card
        anchors.centerIn: parent
        height: 239
        width: 150
        source: Qt.resolvedUrl("../../bar/arcane/art/"+root.cardId+(root.colors.night ? "-night.png" : ".png"))
        fillMode: Image.PreserveAspectFit
    }
}
