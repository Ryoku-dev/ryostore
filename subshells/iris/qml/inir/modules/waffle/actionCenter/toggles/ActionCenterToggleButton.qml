// SPDX-FileCopyrightText: 2026 Brando Giuffrida
// SPDX-License-Identifier: GPL-3.0-or-later

// Adapted for Waffle from upstream shell/qml/QuickSettingsTile.qml (c010b92).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.models.quickToggles
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter

Item {
    id: tile

    required property QuickToggleModel toggleModel
    property string name: toggleModel?.name ?? ""
    property string statusText: (toggleModel?.hasStatusText) ? (toggleModel?.statusText || (toggled ? Translation.tr("Active") : Translation.tr("Inactive"))) : ""
    property string tooltipText: toggleModel?.tooltipText ?? ""
    required property string icon
    property bool available: toggleModel?.available ?? true
    property bool toggled: toggleModel?.toggled ?? false
    property var mainAction: toggleModel?.mainAction ?? null
    property var altAction: toggleModel?.hasMenu ? (() => tile.openMenu()) : (toggleModel?.altAction ?? null)
    property bool hasMenu: toggleModel?.hasMenu ?? false
    property Component menu

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitWidth: Lattice.s(104)
    implicitHeight: Lattice.s(82)
    opacity: available ? 1 : 0.45

    function openMenu(): void {
        if (tile.menu) ActionCenterContext.push(tile.menu)
    }

    component TileButton: T.AbstractButton {
        id: half
        property bool on
        // The tile's corners (style.tileRadius), passed by the tile.
        property int corner
        property bool roundLeft: true
        property bool roundRight: true
        property bool lit: false
        property bool litDown: false
        height: parent.height
        z: visualFocus ? 1 : 0 // the ring above the other half
        hoverEnabled: true
        focusPolicy: Qt.TabFocus
        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
        // What a screen reader hears is Qt's own check state: Qt's button writes
        // its checkable and checked over the attached Accessible ones whenever
        // accessibility turns on. So a half that toggles is a checkable button
        // following the tile (`on`) that never toggles itself: Qt's toggle,
        // before `clicked`, is put back to the tile's state, which the tile's
        // owner then changes, or not (a refused Wi-Fi switch). Role Button: a
        // checkable button is a toggle button to assistive technology.
        checked: checkable && on
        onToggled: checked = Qt.binding(() => half.checkable && half.on)
        Accessible.role: Accessible.Button
        readonly property bool shownDown: down || litDown
        readonly property bool shownHovered: hovered || lit
        background: Rectangle {
            Behavior on color { ColorAnimation { duration: Lattice.quick } }
            topLeftRadius: half.roundLeft ? half.corner : 0
            bottomLeftRadius: half.roundLeft ? half.corner : 0
            topRightRadius: half.roundRight ? half.corner : 0
            bottomRightRadius: half.roundRight ? half.corner : 0
            color: half.on ? (half.shownDown ? Lattice.accentPressed
                              : half.shownHovered ? Lattice.accentHover : Lattice.accent)
                 : (half.shownDown ? Lattice.fillPressed : half.shownHovered ? Lattice.fillHover : Lattice.fill)
            LDepth { visible: half.on && half.roundLeft }
            LFocusRing { shown: half.visualFocus }
        }
    }

    Item {
        id: face
        width: parent.width
        height: Lattice.s(48)
        readonly property real detailsWidth: Lattice.s(36)

        TileButton {
            id: mainButton
            objectName: "mainButton"
            width: tile.hasMenu ? parent.width - face.detailsWidth : parent.width
            on: tile.toggled
            corner: Lattice.radiusControl
            checkable: true
            roundRight: !tile.hasMenu
            lit: detailsButton.hovered
            litDown: detailsButton.down
            enabled: tile.available
            Accessible.name: tile.name
            Accessible.description: tile.statusText
            onClicked: {
                Audio.playEvent(tile.toggled ? "toggleOff" : "toggleOn")
                if (tile.mainAction) tile.mainAction()
            }
            WToolTip {
                text: [tile.tooltipText || tile.name, tile.statusText].filter((value, index, all) =>
                    value && all.indexOf(value) === index).join(" · ")
            }
        }
        TileButton {
            id: detailsButton
            objectName: "detailsButton"
            visible: tile.hasMenu
            x: parent.width - face.detailsWidth
            width: face.detailsWidth
            on: tile.toggled
            corner: Lattice.radiusControl
            roundLeft: false
            enabled: tile.available
            Accessible.name: tile.name + " · " + Translation.tr("Settings")
            onClicked: tile.openMenu()
        }
        // Fade the thin border as the tile turns on.
        Rectangle {
            anchors.fill: parent
            radius: Lattice.radiusControl
            color: "transparent"
            border.width: 1
            border.color: tile.toggled ? Qt.rgba(Lattice.strokeSurface.r, Lattice.strokeSurface.g, Lattice.strokeSurface.b, 0) : Lattice.strokeSurface
            Behavior on border.color { ColorAnimation { duration: Lattice.quick } }
        }
        Rectangle {
            visible: tile.hasMenu
            x: parent.width - face.detailsWidth
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: parent.height - Lattice.space6
            color: tile.toggled ? Qt.alpha(Lattice.accentInk, 0.35) : Lattice.strokeSurface
        }
        FluentIcon {
            anchors.centerIn: mainButton
            icon: tile.icon
            implicitSize: Lattice.s(18)
            monochrome: true
            color: tile.toggled ? Lattice.accentInk : Lattice.text
        }
        LIcon {
            visible: tile.hasMenu
            anchors.centerIn: detailsButton
            name: "chevron-right"
            size: Lattice.s(12)
            color: tile.toggled ? Lattice.accentInk : Lattice.text
        }
        TapHandler {
            acceptedButtons: Qt.RightButton
            enabled: tile.available && !!tile.altAction
            onTapped: tile.altAction()
        }
    }
    LText {
        anchors.top: face.bottom
        anchors.topMargin: Lattice.s(6)
        width: parent.width
        text: tile.name
        kind: "caption"
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
    }
}
