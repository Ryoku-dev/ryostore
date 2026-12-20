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

    readonly property string _home: Quickshell.env("HOME") || ""
    readonly property string _stateHome: Quickshell.env("XDG_STATE_HOME") || (_home + "/.local/state")

    anchors.fill: parent
    focus: true

    RyokuAdapter {}

    FileView {
        path: root._stateHome + "/ryoku-wallpaper"
        blockLoading: true
        printErrors: false
        onLoaded: {
            var wp = text().trim().split("\n")[0].replace(/^file:\/\//, "").trim();
            if (!wp || wp.length === 0) return;
            if (WallpaperService.hostWallpaperInput.length === 0) {
                WallpaperService.hostWallpaperInput = wp;
            }
            if (WallpaperService.resolvedWallpaper.length === 0 &&
                /\.(png|jpe?g|webp|avif|bmp)$/i.test(wp)) {
                WallpaperService.resolvedWallpaper = wp;
            }
            WallpaperService.resolveBackdropWallpaper();
        }
    }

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
                    ? String(root.lock.message) : "Wrong password";
                root._errorNonce += 1;
            } else if (st === "ok") {
                root._authError = "";
                root._unlocked = true;
            } else if (st === "busy") {
                root._authError = "";
            }
        }

        function onMessageChanged() {
            if (!root.lock) return;
            if (String(root.lock.state || "") === "failed" && root.lock.message) {
                root._authError = String(root.lock.message);
            }
        }
    }

    property bool _alive: true
    Component.onDestruction: _alive = false

    onActiveFocusChanged: {
        if (activeFocus) Qt.callLater(() => {
            if (root._alive && typeof content !== "undefined" && content) content.focusInput();
        });
    }
    Component.onCompleted: Qt.callLater(() => {
        if (root._alive && typeof content !== "undefined" && content) content.focusInput();
    })

    LockScreenContent {
        id: content
        anchors.fill: parent
        focus: true
        live: true
        targetScreen: root.screen
        userName: root.lock && root.lock.user ? String(root.lock.user) : Settings.userName
        avatarSource: root._avatarSource.length > 0 ? root._avatarSource : Settings.userAvatar
        fingerprintAvailable: !!(root.lock && root.lock.fingerprintAvailable)
        authenticating: !!(root.lock && (String(root.lock.state || "") === "busy"
            || root.lock.unlockInProgress || root.lock.busy))
        unlocked: root._unlocked
        errorText: root._authError.length > 0
            ? root._authError
            : (root.lock && root.lock.error ? String(root.lock.error) : "")
        errorNonce: root._errorNonce

        onSubmitPassword: (pwd) => {
            if (!root.lock || !pwd || pwd.length === 0) return;
            root._authError = "";
            if (typeof root.lock.authenticate === "function") {
                root.lock.authenticate(pwd);
            } else if (typeof root.lock.tryUnlock === "function") {
                if ("currentText" in root.lock) root.lock.currentText = pwd;
                root.lock.tryUnlock(pwd);
            } else if (typeof root.lock.submit === "function") {
                root.lock.submit(pwd);
            }
        }
    }
}
