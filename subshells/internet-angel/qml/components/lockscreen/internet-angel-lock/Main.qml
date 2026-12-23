/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Io
import "../../../ryoku"
import "../../../modules/lockscreen"
import "../../../services"

FocusScope {
    id: root

    property var screen: null
    property var lock: null
    readonly property bool lockReady: true

    property string _authError: ""
    property int _errorNonce: 0
    property bool _unlocked: false
    property string _avatarSource: ""
    property bool _alive: true

    readonly property string _home: Quickshell.env("HOME") || ""

    anchors.fill: parent
    focus: true

    RyokuAdapter {}

    FileView {
        path: root._home + "/.face"
        blockLoading: true
        printErrors: false
        onLoaded: root._avatarSource = "file://" + root._home + "/.face"
    }

    Connections {
        target: root.lock
        ignoreUnknownSignals: true
        function onStateChanged() {
            if (!root.lock) return;
            var st = String(root.lock.state || "");
            if (st === "failed") {
                root._authError = root.lock.message && String(root.lock.message).length > 0
                    ? String(root.lock.message) : "Wrong password!";
                root._errorNonce += 1;
            } else if (st === "ok") {
                root._authError = "";
                root._unlocked = true;
            } else if (st === "busy") {
                root._authError = "";
            }
        }
    }

    Component.onDestruction: _alive = false
    onActiveFocusChanged: {
        if (activeFocus) Qt.callLater(function() { if (root._alive) content.focusInput(); });
    }
    Component.onCompleted: Qt.callLater(function() { if (root._alive) content.focusInput(); })

    LockScreenContent {
        id: content
        anchors.fill: parent
        focus: true
        live: true
        targetScreen: root.screen
        userName: root.lock && root.lock.user ? String(root.lock.user) : Settings.userName
        avatarSource: root._avatarSource
        fingerprintAvailable: !!(root.lock && root.lock.fingerprintAvailable)
        authenticating: !!(root.lock && String(root.lock.state || "") === "busy")
        unlocked: root._unlocked
        errorText: root._authError
        errorNonce: root._errorNonce

        onSubmitPassword: function(pwd) {
            if (!root.lock || !pwd || pwd.length === 0) return;
            root._authError = "";
            if (typeof root.lock.authenticate === "function") {
                root.lock.authenticate(pwd);
            } else if (typeof root.lock.tryUnlock === "function") {
                root.lock.tryUnlock(pwd);
            }
        }
    }
}
