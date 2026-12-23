/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

QtObject {
    // Exact 2x virtual pixel grid geometry from windowbase_active.png & Footer.png
    readonly property int px: 2
    readonly property int border: 2
    readonly property int framePad: 4
    readonly property int titleH: 26
    readonly property int sepH: 4
    readonly property int statusH: 14
    readonly property int shadowOffset: 4

    readonly property int titleBtnSize: 20
    readonly property int titleBtnGap: 4

    readonly property int taskbarH: 47
    readonly property int startBtnW: 136
    readonly property int startBtnH: 32
    readonly property int dayBtnW: 148
    readonly property int dayBtnH: 35

    readonly property int startMenuSidebarW: 20
}
