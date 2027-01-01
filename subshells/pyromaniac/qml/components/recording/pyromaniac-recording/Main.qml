/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import shell.services as Ryoku
import "../../../ryoku"
import "../../../modules/recording"

// Ryoku modular recording indicator (`pyromaniac-recording`).
Item {
    id: root
    required property var screen
    width: 0; height: 0

    RyokuAdapter {}

    PyroRecording {
        targetScreen: root.screen
        recorder: Ryoku.Recorder
    }
}
