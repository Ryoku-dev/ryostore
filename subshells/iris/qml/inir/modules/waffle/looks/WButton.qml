import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks

// Generic button with background
Button {
    id: root
    // WinUI's keyboard focus visual; Cookie's morphing face draws its own ring.
    WFocusVisual {
        parent: backgroundRect
        shown: root.visualFocus && !Looks.cookieEverywhere
        radius: backgroundRect.radius
    }

    property color colBackground: ColorUtils.transparentize(Looks.colors.bg1)
    property color colBackgroundHover: Looks.colors.interactiveSurfaceHover
    property color colBackgroundActive: Looks.colors.interactiveSurfaceActive
    property color colBackgroundToggled: Looks.colors.accent
    property color colBackgroundToggledHover: Looks.colors.accentHover
    property color colBackgroundToggledActive: Looks.colors.accentActive
    property color colForeground: Looks.colors.fg
    property color colForegroundToggled: Looks.colors.accentFg
    property color colForegroundDisabled: ColorUtils.transparentize(Looks.colors.subfg, 0.4)
    property bool cookieMorphing: false
    property bool animateStateChanges: true
    property alias backgroundOpacity: backgroundRect.opacity
    property color color: {
        if (!root.enabled) return colBackground;
        if (root.checked) {
            if (root.down) {
                return root.colBackgroundToggledActive;
            } else if (root.hovered) {
                return root.colBackgroundToggledHover;
            } else {
                return root.colBackgroundToggled;
            }
        }
        if (root.down) {
            return root.colBackgroundActive;
        } else if (root.hovered) {
            return root.colBackgroundHover;
        } else {
            return root.colBackground;
        }
    }
    property color fgColor: {
        if (root.checked) return root.colForegroundToggled
        if (root.enabled) return root.colForeground
        return root.colForegroundDisabled
    }
    property alias horizontalAlignment: buttonText.horizontalAlignment
    font {
        family: Looks.font.family.ui
        pixelSize: Looks.font.pixelSize.large
        weight: Looks.font.weight.regular
    }

    // Hover stuff
    signal hoverTimedOut
    property bool shouldShowTooltip: false
    ToolTip.delay: 200
    property Timer hoverTimer: Timer {
        id: hoverTimer
        running: root.hovered
        interval: root.ToolTip.delay
        onTriggered: {
            root.hoverTimedOut();
        }
    }
    onHoverTimedOut: {
        root.shouldShowTooltip = true;
    }
    onHoveredChanged: {
        if (!root.hovered) {
            root.shouldShowTooltip = false;
            root.hoverTimer.stop();
        }
    }

    property alias monochromeIcon: buttonIcon.monochrome
    property alias buttonSpacing: contentLayout.spacing
    property bool forceShowIcon: false

    property var altAction: () => {}
    property var middleClickAction: () => {}

    property real inset: 0
    topInset: inset
    bottomInset: inset
    leftInset: inset
    rightInset: inset
    property alias radius: backgroundRect.radius
    property alias topLeftRadius: backgroundRect.topLeftRadius
    property alias topRightRadius: backgroundRect.topRightRadius
    property alias bottomLeftRadius: backgroundRect.bottomLeftRadius
    property alias bottomRightRadius: backgroundRect.bottomRightRadius
    property alias border: backgroundRect.border
    horizontalPadding: 10
    verticalPadding: 6
    implicitHeight: contentItem.implicitHeight + verticalPadding * 2 + topInset + bottomInset
    implicitWidth: contentItem.implicitWidth + horizontalPadding * 2 + leftInset + rightInset

    background: Rectangle {
        id: backgroundRect
        color: Looks.cookieEverywhere && root.cookieMorphing ? "transparent" : root.color
        radius: Looks.cookieEverywhere ? height / 2 : Looks.radius.medium
        border.width: Looks.cookieEverywhere
            ? (root.visualFocus && !root.cookieMorphing ? 2 : 0)
            : (Looks.glassActive && (root.hovered || root.checked || root.down) ? 1 : 0)
        border.color: Looks.cookieEverywhere ? Looks.colors.accent : Looks.colors.tooltipBorder

        Loader {
            anchors.fill: parent
            active: Looks.cookieEverywhere && root.cookieMorphing
            // Ring, not a plate underneath — see RippleButton. And visualFocus,
            // so a click does not leave the control ringed.
            sourceComponent: CookieFace {
                role: "control"
                selected: root.checked
                color: root.color
                strokeColor: root.visualFocus ? Looks.colors.accent : "transparent"
                strokeWidth: root.visualFocus ? 2 : 0
            }
        }
        
        LDepth {
            fill: root.colBackgroundToggled
            visible: root.checked && root.enabled && root.color.a > 0.9 && !(Looks.cookieEverywhere && root.cookieMorphing)
        }

        // The pressed state changes the fill, not the bounds of the focus or pointer target.
        Behavior on color {
            enabled: root.animateStateChanges
            animation: ColorAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.ultraFast : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
        }

    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            if (event.button === Qt.LeftButton)
                root.clicked();
            if (event.button === Qt.RightButton)
                root.altAction();
            if (event.button === Qt.MiddleButton)
                root.middleClickAction();
        }
    }

    contentItem: Item {
        anchors {
            fill: parent
            margins: root.inset
        }
        implicitWidth: contentLayout.implicitWidth
        implicitHeight: contentLayout.implicitHeight
        RowLayout {
            id: contentLayout
            anchors {
                fill: parent
                leftMargin: root.horizontalPadding
                rightMargin: root.horizontalPadding
            }
            spacing: 12
            Item {
                Layout.leftMargin: root.iconLeftMargin
                Layout.fillWidth: false
                Layout.alignment: Qt.AlignVCenter
                visible: root.icon.name !== ""
                implicitWidth: 18
                implicitHeight: implicitWidth

                FluentIcon {
                    id: buttonIcon
                    anchors.centerIn: parent
                    monochrome: true
                    implicitSize: 18
                    icon: root.icon.name
                    color: root.fgColor
                }
            }
            WText {
                id: buttonText
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                text: root.text
                horizontalAlignment: Text.AlignLeft
                font: root.font
                color: root.fgColor
            }
        }
    }
}
