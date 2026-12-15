/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Column {
    id: root

    property string text: ""
    property int pixelSize: Type.headlineLargeSize
    property color color: ValenPalette.text
    property string fontFamily: Type.displayFamily
    property bool underline: false
    property real trackingEm: -0.025
    property bool animate: true
    property bool singleLine: false
    property bool wrapWords: false
    property real maxUnderlineWidth: 280

    spacing: 2

    readonly property var _words: text.length > 0 ? text.split(" ") : []

    Item {
        id: singleClip
        visible: root.singleLine
        width: parent.width > 0 ? parent.width : singleLbl.implicitWidth
        height: singleLbl.implicitHeight
        clip: true

        property real _prog: (!root.animate || Motion.reducedMotion) ? 1.0 : 0.0
        Component.onCompleted: if (root.singleLine && root.animate && !Motion.reducedMotion) singleRise.restart()

        NumberAnimation {
            id: singleRise
            target: singleClip
            property: "_prog"
            from: 0.0
            to: 1.0
            duration: Motion.kineticMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveKinetic
        }

        Text {
            id: singleLbl
            width: singleClip.width
            text: root.text
            color: root.color
            font.family: root.fontFamily
            font.weight: Font.DemiBold
            font.pixelSize: root.pixelSize
            font.letterSpacing: Type.tracking(root.pixelSize, root.trackingEm)
            elide: Text.ElideRight
            y: (1.0 - singleClip._prog) * (height * 0.9)
            opacity: Math.min(1.0, singleClip._prog * 1.35)
        }
    }

    Row {
        id: wordRow
        visible: !root.singleLine && !root.wrapWords
        spacing: Math.max(5, Math.round(root.pixelSize * 0.24))

        Repeater {
            model: (!root.singleLine && !root.wrapWords) ? root._words : []

            Item {
                id: rowWordCell
                required property string modelData
                required property int index

                implicitWidth: rowWordLbl.implicitWidth
                implicitHeight: rowWordLbl.implicitHeight
                clip: true

                property real _prog: (!root.animate || Motion.reducedMotion) ? 1.0 : 0.0

                Component.onCompleted: {
                    if (root.animate && !Motion.reducedMotion) rowWordSeq.restart();
                }

                SequentialAnimation {
                    id: rowWordSeq
                    PauseAnimation { duration: Math.min(rowWordCell.index, 12) * 55 }
                    NumberAnimation {
                        target: rowWordCell
                        property: "_prog"
                        from: 0.0
                        to: 1.0
                        duration: Motion.kineticMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Motion.curveKinetic
                    }
                }

                Text {
                    id: rowWordLbl
                    text: rowWordCell.modelData
                    color: root.color
                    font.family: root.fontFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: root.pixelSize
                    font.letterSpacing: Type.tracking(root.pixelSize, root.trackingEm)
                    y: (1.0 - rowWordCell._prog) * (height * 0.92)
                    opacity: Math.min(1.0, rowWordCell._prog * 1.4)
                }
            }
        }
    }

    Flow {
        id: wordFlow
        visible: !root.singleLine && root.wrapWords
        width: parent.width > 0 ? parent.width : implicitWidth
        spacing: Math.max(5, Math.round(root.pixelSize * 0.24))

        Repeater {
            model: (!root.singleLine && root.wrapWords) ? root._words : []

            Item {
                id: wordCell
                required property string modelData
                required property int index

                implicitWidth: wordLbl.implicitWidth
                implicitHeight: wordLbl.implicitHeight
                clip: true

                property real _prog: (!root.animate || Motion.reducedMotion) ? 1.0 : 0.0

                Component.onCompleted: {
                    if (root.animate && !Motion.reducedMotion) wordSeq.restart();
                }

                SequentialAnimation {
                    id: wordSeq
                    PauseAnimation { duration: Math.min(wordCell.index, 12) * 55 }
                    NumberAnimation {
                        target: wordCell
                        property: "_prog"
                        from: 0.0
                        to: 1.0
                        duration: Motion.kineticMs
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Motion.curveKinetic
                    }
                }

                Text {
                    id: wordLbl
                    text: wordCell.modelData
                    color: root.color
                    font.family: root.fontFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: root.pixelSize
                    font.letterSpacing: Type.tracking(root.pixelSize, root.trackingEm)
                    y: (1.0 - wordCell._prog) * (height * 0.92)
                    opacity: Math.min(1.0, wordCell._prog * 1.4)
                }
            }
        }
    }

    MarkerLine {
        visible: root.underline && root.text.length > 0
        width: {
            var baseW = root.singleLine
                ? Math.min(singleLbl.implicitWidth, singleClip.width)
                : (root.wrapWords ? Math.min(wordFlow.implicitWidth, wordFlow.width) : wordRow.implicitWidth);
            return Math.max(48, Math.min(baseW * 0.88, root.maxUnderlineWidth));
        }
        height: 15
        animate: root.animate
    }
}
