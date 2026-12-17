/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Squircle {
    id: root

    property bool onGlass: false
    reach: Dimens.radiusRow
    fillColor: onGlass ? ValenPalette.fill : ValenPalette.surface
    implicitHeight: col.implicitHeight

    default property alias rows: col.data

    Column {
        id: col
        width: parent.width
        spacing: 0
    }
}
