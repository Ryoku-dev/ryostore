pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.welcome
import inir.modules.waffle.looks

// The wizard in Waffle: a Fluent window. A caption bar with its close key, a title at the left, the command band at the
// foot with the pips and two keys of one width.
Item {
    id: shell
    readonly property var wizard: WelcomeHost.wizard
    readonly property var step: shell.wizard.steps[shell.wizard.currentStep]
    readonly property alias stage: stage
    readonly property int side: Lattice.space9

    LSurface {
        anchors.fill: parent
        level: "canvas"
        radius: Lattice.radiusPanel
    }
    GlyphField {
        anchors.fill: parent
        radius: Lattice.radiusPanel
        tint: Lattice.accent
        ground: 0.36
    }

    Item {
        id: caption
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: Lattice.s(44)
        Row {
            anchors { left: parent.left; leftMargin: Lattice.space5; verticalCenter: parent.verticalCenter }
            spacing: Lattice.space4
            LEmblem { anchors.verticalCenter: parent.verticalCenter; size: Lattice.s(16); lit: true }
            LText { anchors.verticalCenter: parent.verticalCenter; kind: "caption"; text: "Shima" }
        }
        LButton {
            anchors { right: parent.right; top: parent.top; margins: Lattice.space2 }
            visible: !shell.wizard.lastStep
            kind: "subtle"
            icon: "dismiss"
            tip: Translation.tr("Skip setup")
            implicitWidth: Lattice.s(44)
            implicitHeight: Lattice.s(34)
            onClicked: shell.wizard.skipRest()
        }
    }
    Column {
        id: words
        anchors { left: parent.left; right: parent.right; top: caption.bottom; leftMargin: shell.side; rightMargin: shell.side; topMargin: Lattice.space2 }
        spacing: Lattice.space2
        LText {
            width: parent.width
            kind: "title"
            font.pixelSize: Lattice.s(shell.wizard.compact ? 30 : 34)
            text: shell.step.headline
            elide: Text.ElideRight
        }
        LText {
            width: parent.width
            visible: !shell.wizard.veryCompact
            text: shell.step.subtitle
            color: Lattice.textSecondary
            elide: Text.ElideRight
        }
    }
    Item {
        id: stage
        anchors { left: parent.left; right: parent.right; top: words.bottom; bottom: band.top; leftMargin: shell.side; rightMargin: shell.side; topMargin: Lattice.space3; bottomMargin: Lattice.space5 }
    }

    Rectangle {
        id: band
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
        height: Lattice.s(72)
        bottomLeftRadius: Lattice.radiusPanel - 1
        bottomRightRadius: Lattice.radiusPanel - 1
        color: Lattice.dark ? Qt.rgba(0, 0, 0, 0.2) : Qt.rgba(0, 0, 0, 0.035)
        Rectangle { width: parent.width; height: 1; color: Lattice.divider }

        Row {
            id: pips
            anchors { left: parent.left; leftMargin: shell.side - Lattice.space3; verticalCenter: parent.verticalCenter }
            Repeater {
                model: shell.wizard.totalSteps
                Item {
                    id: pip
                    required property int index
                    readonly property bool here: index === shell.wizard.currentStep
                    width: Lattice.s(16)
                    height: width
                    Rectangle {
                        anchors.centerIn: parent
                        width: Lattice.s(pip.here || pipHover.hovered ? 7 : 5)
                        height: width
                        radius: width / 2
                        color: pip.here ? Lattice.accent : Lattice.strong
                        Behavior on width { enabled: Lattice.motion; NumberAnimation { duration: Lattice.brisk } }
                    }
                    HoverHandler { id: pipHover; enabled: pip.index < shell.wizard.currentStep }
                    TapHandler { onTapped: shell.wizard.go(pip.index) }
                }
            }
        }
        LText {
            anchors { left: pips.right; leftMargin: Lattice.space4; verticalCenter: parent.verticalCenter }
            kind: "caption"
            color: Lattice.textSecondary
            text: shell.step.title
        }
        Row {
            anchors { right: parent.right; rightMargin: shell.side; verticalCenter: parent.verticalCenter }
            spacing: Lattice.space3
            LButton {
                visible: shell.wizard.currentStep > 0
                width: Lattice.s(132)
                text: Translation.tr("Back")
                onClicked: shell.wizard.back()
            }
            LButton {
                width: Lattice.s(132)
                kind: "accent"
                text: shell.wizard.lastStep ? Translation.tr("Get Started") : Translation.tr("Continue")
                onClicked: shell.wizard.next()
            }
        }
    }
}
