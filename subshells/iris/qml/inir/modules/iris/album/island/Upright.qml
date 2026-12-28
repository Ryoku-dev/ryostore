import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.bar.island
import inir.modules.iris.album.kit

// Album's plate standing on a side edge: the picture of what is on, the one figure it has to say, and the time under it.
Column {
    id: stack

    property var island: null
    property var subject: ({})
    property string mode: "idle"
    property real tile: 32
    readonly property real d: IrisStyle.density
    readonly property bool resting: stack.mode === "idle" || stack.mode === "clock"
    readonly property bool bare: stack.resting && (stack.island?.clockStyle ?? "") === "time"
    // The few letters its width has room for.
    readonly property string brief: ({ timer: stack.subject?.name, record: stack.subject?.detail, task: stack.subject?.detail, mic: stack.subject?.detail })[stack.mode]
        ?? (stack.resting ? String(stack.subject?.brief ?? "") : "")
    readonly property Item cover: picture

    spacing: Math.round(8 * stack.d)

    AlbumPlate {
        id: picture
        visible: !stack.bare
        anchors.horizontalCenter: parent.horizontalCenter
        width: stack.tile
        height: stack.tile
        share: 0.5
        source: String(stack.subject?.art ?? "")
        glyph: String(stack.subject?.glyph ?? "")
        live: stack.subject?.live ?? false
        tint: stack.subject?.tint ?? "transparent"
        opacity: stack.subject?.song && stack.island?.coverFlightItem?.hides(picture) ? 0 : 1
        scale: stack.subject?.song && !(stack.island?.playing ?? false) ? 0.84 : 1
        Behavior on scale { NumberAnimation { duration: IrisStyle.duration(420); easing.type: Easing.OutBack } }
    }
    AlbumMusic {
        visible: stack.mode === "media"
        anchors.horizontalCenter: parent.horizontalCenter
        playing: stack.island?.playing ?? false
    }
    AlbumWords {
        visible: !stack.bare && text.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, Math.round(stack.tile + 10 * stack.d))
        horizontalAlignment: Text.AlignHCenter
        voice: "small"
        text: stack.brief
        font.features: ({ "tnum": 1 })
    }
    IslandStackedClock {
        anchors.horizontalCenter: parent.horizontalCenter
        pixelSize: Math.round(IrisStyle.typeHeadline * Math.max(0.8, Math.min(1.4, stack.island?.clockScale ?? 1)))
    }
}
