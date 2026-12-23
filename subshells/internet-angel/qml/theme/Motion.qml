/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

QtObject {
    property bool reducedMotion: false

    readonly property int snap: 0
    readonly property int fast: reducedMotion ? 0 : 75
    readonly property int medium: reducedMotion ? 0 : 135
    readonly property int slow: reducedMotion ? 0 : 210
}
