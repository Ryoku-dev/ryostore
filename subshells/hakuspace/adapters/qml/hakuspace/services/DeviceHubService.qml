pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/DeviceHubService.qml (the dashboard's audio
// mixer). Upstream lists devices through dashboard_devices_ctl.py (pactl or
// wpctl). Here the outputs, inputs and app streams are the PipeWire nodes
// Ryoku's Audio service already tracks, in upstream's record shape, and every
// change is a property write on that node. Ryoku has no way to move a playing
// stream to another output, so that one action reports it instead.
QtObject {
    id: root
    property int _subscribers: 0
    readonly property bool initialized: true
    readonly property bool loading: false
    readonly property bool actionBusy: false
    property string error: ""
    readonly property string backend: "pipewire"

    function percent(n) {
        return n && n.audio ? Math.max(0, Math.min(150, Math.round(n.audio.volume * 100))) : 0
    }
    function device(n, defaultNode) {
        return {
            id: String(n.id),
            name: String(n.name || n.id),
            description: Ryoku.Audio.nodeLabel(n),
            isDefault: !!defaultNode && n.id === defaultNode.id,
            muted: !!(n.audio && n.audio.muted),
            volumePercent: root.percent(n)
        }
    }
    function sinkOf(stream) {
        var links = Ryoku.Audio.liveLinks
        for (var i = 0; i < links.length; ++i)
            if (links[i] && links[i].source === stream && links[i].target && links[i].target.isSink && !links[i].target.isStream)
                return links[i].target
        return null
    }
    readonly property var sinks: Ryoku.Audio.outputs.map(function(n) { return root.device(n, Ryoku.Audio.sink) })
    readonly property var sources: Ryoku.Audio.inputs.map(function(n) { return root.device(n, Ryoku.Audio.source) })
    readonly property var streams: Ryoku.Audio.streams.map(function(n) {
        var props = n.properties || {}
        var sink = root.sinkOf(n)
        return {
            id: String(n.id),
            appName: Ryoku.Audio.streamName(n),
            mediaName: String(props["media.name"] || props["media.title"] || ""),
            sinkId: sink ? String(sink.id) : "",
            sinkName: sink ? Ryoku.Audio.nodeLabel(sink) : "",
            muted: !!(n.audio && n.audio.muted),
            volumePercent: root.percent(n),
            corked: false
        }
    })

    function node(list, target) {
        var key = String(target)
        for (var i = 0; i < list.length; ++i)
            if (String(list[i].id) === key || String(list[i].name) === key) return list[i]
        return null
    }
    function write(n, percent) {
        if (!n || !n.audio) { error = "This device is no longer available."; return }
        n.audio.volume = Math.max(0, Math.min(150, Math.round(percent))) / 100
        error = ""
    }
    function toggle(n) {
        if (!n || !n.audio) { error = "This device is no longer available."; return }
        n.audio.muted = !n.audio.muted
        error = ""
    }

    property int _sinkCount: 0
    // The first fill at login is not a device being plugged in.
    onSinksChanged: {
        if (_sinkCount > 0 && sinks.length !== _sinkCount)
            SoundEffects.play(sinks.length > _sinkCount ? "device.connect" : "device.disconnect")
        _sinkCount = sinks.length
    }

    function acquire() { _subscribers++ }
    function release() { _subscribers = Math.max(0, _subscribers - 1) }
    // PipeWire nodes update live; drags need no refresh hold.
    function beginDrag() {}
    function endDrag() {}
    function refresh(silent) {}

    function setDefaultSink(target) { Ryoku.Audio.setOutput(node(Ryoku.Audio.outputs, target)) }
    function setDefaultSource(target) { Ryoku.Audio.setInput(node(Ryoku.Audio.inputs, target)) }
    function setSinkVolume(target, percent) { write(node(Ryoku.Audio.outputs, target), percent) }
    function toggleSinkMute(target) { toggle(node(Ryoku.Audio.outputs, target)) }
    function setSourceVolume(target, percent) { write(node(Ryoku.Audio.inputs, target), percent) }
    function toggleSourceMute(target) { toggle(node(Ryoku.Audio.inputs, target)) }
    function setStreamVolume(streamId, percent) { write(node(Ryoku.Audio.streams, streamId), percent) }
    function toggleStreamMute(streamId) { toggle(node(Ryoku.Audio.streams, streamId)) }
    function moveStreamToSink(streamId, sinkTarget) {
        error = "Ryoku does not move a playing stream to another output; change the default output instead."
    }
}
