/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property url source: ""
    property string seedKey: ""
    property real reach: Dimens.radiusCard
    property bool taped: true
    property bool interactive: true
    property bool paused: false
    property bool back: false
    property string fallbackIcon: "music_note"
    property int maxSourceDim: 384
    property bool cacheImage: true

    readonly property int _decodeDim: Math.min(maxSourceDim, Math.max(128, Math.round(Math.max(width, height) * 2)))

    implicitWidth: 180
    implicitHeight: 180

    function _hash(str) {
        var s = String(str || "valen");
        var h = 2166136261;
        for (var i = 0; i < s.length; ++i) {
            h ^= s.charCodeAt(i);
            h = Math.imul(h, 16777619);
        }
        return h >>> 0;
    }

    function _hashAngle(str) {
        var norm = (_hash(str) % 1000) / 1000.0;
        return (norm * 2.0 - 1.0) * Motion.pasteDegrees;
    }

    readonly property real baseTilt: _hashAngle(seedKey.length > 0 ? seedKey : String(source))
    readonly property bool isHovered: interactive && hoverHandler.hovered

    readonly property real ptrNx: isHovered && width > 1
        ? Math.max(-1, Math.min(1, (hoverHandler.point.position.x / width) * 2.0 - 1.0)) : 0.0
    readonly property real ptrNy: isHovered && height > 1
        ? Math.max(-1, Math.min(1, (hoverHandler.point.position.y / height) * 2.0 - 1.0)) : 0.0

    ValenSpring {
        id: rotSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: root.isHovered ? 0.0 : root.baseTilt
        Component.onCompleted: snapTo(root.baseTilt)
    }

    ValenSpring {
        id: leanXSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: root.isHovered ? (-root.ptrNy * Motion.leanDegrees) : 0.0
    }

    ValenSpring {
        id: leanYSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: root.isHovered ? (root.ptrNx * Motion.leanDegrees) : 0.0
    }

    ValenSpring {
        id: scaleSpring
        stiffness: Motion.springLean.stiffness
        dampingRatio: Motion.springLean.dampingRatio
        target: root.paused ? Motion.pausedScale : (root.isHovered ? Motion.hoverScale : 1.0)
        Component.onCompleted: snapTo(1.0)
    }

    property url _activeSource: source
    property url _tearingSource: ""
    property bool _tearing: false
    property bool _tearLeft: false
    property real _tearRot: 0
    property real _tearY: 0
    property real _tearOpacity: 0

    property real _slapScale: 1.0
    property real _slapRot: 0.0
    property real _tapeOpacity: 1.0

    onSourceChanged: {
        if (source === _activeSource) return;
        if (Motion.reducedMotion || !_activeSource || String(_activeSource) === "") {
            _activeSource = source;
            return;
        }
        _tearingSource = _activeSource;
        _tearLeft = (_hash(String(_activeSource)) & 2) === 0;
        _tearing = true;
        _activeSource = source;
        if (back) {
            liftAnim.restart();
            _slapScale = 1.0;
            _slapRot = 0.0;
            _tapeOpacity = 1.0;
        } else {
            tearAnim.restart();
            slapDelay.restart();
        }
    }

    ParallelAnimation {
        id: tearAnim
        SequentialAnimation {
            NumberAnimation {
                target: root; property: "_tearRot"
                from: root.baseTilt
                to: root._tearLeft ? Motion.tearDegrees : -Motion.tearDegrees
                duration: Math.round(Motion.tearMs * 0.48)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveKinetic
            }
            NumberAnimation {
                target: root; property: "_tearRot"
                to: root._tearLeft ? (Motion.tearDegrees * 1.4) : (-Motion.tearDegrees * 1.4)
                duration: Math.round(Motion.tearMs * 0.52)
                easing.type: Easing.InQuad
            }
        }
        NumberAnimation { target: root; property: "_tearY"; from: 0; to: root.height * 0.95; duration: Motion.tearMs; easing.type: Easing.InCubic }
        NumberAnimation { target: root; property: "_tearOpacity"; from: 1.0; to: 0.0; duration: Motion.tearMs; easing.type: Easing.InQuad }
        onStopped: root._tearing = false
    }

    ParallelAnimation {
        id: liftAnim
        NumberAnimation { target: root; property: "_tearRot"; from: root.baseTilt; to: root._tearLeft ? -14 : 14; duration: 300; easing.type: Easing.InQuad }
        NumberAnimation { target: root; property: "_tearY"; from: 0; to: -root.height * 0.65; duration: 300; easing.type: Easing.InCubic }
        NumberAnimation { target: root; property: "_tearOpacity"; from: 1.0; to: 0.0; duration: 300; easing.type: Easing.InQuad }
        onStopped: root._tearing = false
    }

    SequentialAnimation {
        id: slapDelay
        PropertyAction { target: root; property: "_tapeOpacity"; value: 0.0 }
        PropertyAction { target: root; property: "_slapScale"; value: Motion.posterSlapScale }
        PropertyAction { target: root; property: "_slapRot"; value: root.baseTilt >= 0 ? Motion.posterSlapDegrees : -Motion.posterSlapDegrees }
        PauseAnimation { duration: Motion.tearLeadMs }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "_slapScale"
                to: 1.0
                duration: Motion.slapMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveKinetic
            }
            NumberAnimation {
                target: root
                property: "_slapRot"
                to: 0.0
                duration: Motion.slapMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveKinetic
            }
        }
        NumberAnimation {
            target: root
            property: "_tapeOpacity"
            from: 0.0
            to: 1.0
            duration: Motion.enterMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    Item {
        id: posterBody
        anchors.fill: parent
        scale: scaleSpring.value * root._slapScale
        rotation: rotSpring.value + root._slapRot

        transform: [
            Rotation {
                origin.x: posterBody.width * 0.5
                origin.y: posterBody.height * 0.5
                axis { x: 1; y: 0; z: 0 }
                angle: leanXSpring.value
            },
            Rotation {
                origin.x: posterBody.width * 0.5
                origin.y: posterBody.height * 0.5
                axis { x: 0; y: 1; z: 0 }
                angle: leanYSpring.value
            }
        ]

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 6
            anchors.bottomMargin: -6
            anchors.leftMargin: 3
            anchors.rightMargin: -3
            radius: Math.min(root.reach, Math.min(width, height) * 0.5)
            color: "#55000000"
        }

        Squircle {
            anchors.fill: parent
            reach: root.reach
            fillColor: ValenPalette.surface2

            Image {
                id: img
                anchors.fill: parent
                source: root._activeSource
                sourceSize: Qt.size(root._decodeDim, root._decodeDim)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: root.cacheImage
                smooth: true
                mipmap: true
                visible: status === Image.Ready
            }

            MaterialIcon {
                anchors.centerIn: parent
                visible: img.status !== Image.Ready
                icon: root.fallbackIcon
                size: Math.min(48, Math.max(24, Math.round(root.width * 0.28)))
                color: ValenPalette.text3
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "#14FFFFFF" }
                    GradientStop { position: 0.35; color: "#00FFFFFF" }
                    GradientStop { position: 1.0; color: "#1C000000" }
                }
            }
        }

        Rectangle {
            visible: root.taped
            opacity: root._tapeOpacity
            width: Math.max(30, root.width * 0.28)
            height: Math.max(11, root.width * 0.09)
            x: -width * 0.20
            y: height * 0.08
            rotation: -36
            color: ValenPalette.tape
            border.width: 0.5
            border.color: "#38FFF8EB"
            radius: 1
        }

        Rectangle {
            visible: root.taped
            opacity: root._tapeOpacity
            width: Math.max(30, root.width * 0.28)
            height: Math.max(11, root.width * 0.09)
            x: root.width - width * 0.80
            y: height * 0.08
            rotation: 36
            color: ValenPalette.tape
            border.width: 0.5
            border.color: "#38FFF8EB"
            radius: 1
        }
    }

    Squircle {
        anchors.fill: parent
        z: root.back ? 5 : -1
        visible: root._tearing
        opacity: root._tearOpacity
        reach: root.reach
        fillColor: ValenPalette.surface2
        y: root._tearY
        transformOrigin: root._tearLeft ? Item.TopLeft : Item.TopRight
        rotation: root._tearRot

        Image {
            anchors.fill: parent
            source: root._tearingSource
            sourceSize: Qt.size(root._decodeDim, root._decodeDim)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: root.cacheImage
            smooth: true
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: root.interactive
    }
}
