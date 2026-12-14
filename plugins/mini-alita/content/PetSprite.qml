import QtQuick

Item {
    id: pet

    implicitWidth: 64
    implicitHeight: 130

    property bool playing: visible
    property bool reduceMotion: false

    readonly property list<int> idleDurations: [280, 110, 110, 140, 140, 320]
    readonly property list<int> waveDurations: [140, 140, 140, 280]
    property bool waving: false
    property int frameIndex: 0
    property real sparkProgress: 1

    function wave(): void {
        if (!playing || reduceMotion)
            return;
        frameIndex = 0;
        waving = true;
        animation.restart();
        sparks.restart();
    }

    onReduceMotionChanged: {
        if (reduceMotion) {
            sparks.stop();
            sparkProgress = 1;
            frameIndex = 0;
            waving = false;
        }
    }

    Timer {
        id: animation

        running: pet.playing && !pet.reduceMotion
        repeat: true
        interval: (pet.waving ? pet.waveDurations : pet.idleDurations)[pet.frameIndex] ?? 140

        onTriggered: {
            const count = (pet.waving ? pet.waveDurations : pet.idleDurations).length;
            if (pet.frameIndex + 1 < count) {
                pet.frameIndex++;
            } else {
                pet.frameIndex = 0;
                pet.waving = false;
            }
        }
    }

    Repeater {
        model: pet.idleDurations.length + pet.waveDurations.length

        delegate: Image {
            required property int index

            anchors.fill: parent
            source: index < pet.idleDurations.length
                ? "frames/idle-" + index + ".png"
                : "frames/wave-" + (index - pet.idleDurations.length) + ".png"
            visible: index === (pet.waving ? pet.idleDurations.length : 0) + pet.frameIndex
            fillMode: Image.PreserveAspectFit
            smooth: false
        }
    }

    NumberAnimation {
        id: sparks

        target: pet
        property: "sparkProgress"
        from: 0
        to: 1
        duration: 720
    }

    Repeater {
        model: [
            { x: 0.79, y: 0.26, dx: 0.09, dy: -0.07, size: 3, color: "#ff524d" },
            { x: 0.85, y: 0.29, dx: 0.12, dy: -0.035, size: 2, color: "#ff9480" },
            { x: 0.78, y: 0.21, dx: 0.04, dy: -0.065, size: 2, color: "#ffe2c9" }
        ]
        delegate: Rectangle {
            required property var modelData

            x: (modelData.x + modelData.dx * pet.sparkProgress) * pet.width
            y: (modelData.y + modelData.dy * pet.sparkProgress) * pet.height
            width: modelData.size
            height: width
            color: modelData.color
            opacity: Math.sin(Math.PI * pet.sparkProgress) * 0.9
            visible: opacity > 0.01
        }
    }
}
