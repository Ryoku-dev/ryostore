/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Zero-flicker double-buffered nearest-neighbor sprite player (gated on visibility & reducedMotion)
Item {
    id: sprite

    property string folderUrl: ""
    property int frameCount: 1
    property int frameIntervalMs: 180
    property bool running: true
    property int currentFrame: 0
    property int fillMode: Image.PreserveAspectFit

    property bool _useA: true
    readonly property string _targetSource: sprite.folderUrl.length > 0
        ? (sprite.folderUrl + "/" + sprite.currentFrame + ".png") : ""
    readonly property bool _animActive: visible && running && frameCount > 1 && !Motion.reducedMotion

    function _loadNext(url) {
        if (!url || url.length === 0) return;
        var front = _useA ? imgA : imgB;
        var back = _useA ? imgB : imgA;
        if (String(front.source) === url && front.status === Image.Ready) return;
        back.source = url;
        if (back.status === Image.Ready) {
            _useA = !_useA;
        }
    }

    onFolderUrlChanged: currentFrame = 0
    onFrameCountChanged: if (currentFrame >= frameCount) currentFrame = 0
    on_TargetSourceChanged: _loadNext(_targetSource)
    Component.onCompleted: _loadNext(_targetSource)

    Timer {
        interval: Math.max(60, sprite.frameIntervalMs)
        repeat: true
        running: sprite._animActive
        onTriggered: sprite.currentFrame = (sprite.currentFrame + 1) % Math.max(1, sprite.frameCount)
    }

    Image {
        id: imgA
        anchors.fill: parent
        visible: sprite._useA
        smooth: false
        mipmap: false
        asynchronous: true
        cache: true
        fillMode: sprite.fillMode
        onStatusChanged: {
            if (!sprite._useA && status === Image.Ready && String(source) === sprite._targetSource) {
                sprite._useA = true;
            }
        }
    }

    Image {
        id: imgB
        anchors.fill: parent
        visible: !sprite._useA
        smooth: false
        mipmap: false
        asynchronous: true
        cache: true
        fillMode: sprite.fillMode
        onStatusChanged: {
            if (sprite._useA && status === Image.Ready && String(source) === sprite._targetSource) {
                sprite._useA = false;
            }
        }
    }
}
