import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.m3
import inir.modules.common.widgets
import inir.modules.ii.barM3
import inir.modules.ii.bar as BarKit

// iNiR's own update, in the bar only while one waits or runs: its mark fills as the update advances.
MouseArea {
    id: root

    property bool vertical: BarEdge.vertical
    readonly property bool isMaterial: Config.options.material.bar.m3.cornerStyle === 3
    readonly property color ink: root.isMaterial ? M3Palette.pillInk("shellUpdate") : Appearance.colors.colOnLayer1

    implicitWidth: root.vertical ? 32 : face.implicitWidth + 12
    implicitHeight: root.vertical ? face.implicitHeight + 12 : Appearance.sizes.barHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    Accessible.role: Accessible.Button
    Accessible.name: ShellUpdates.headline + ", " + ShellUpdates.standing
    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton) ShellUpdates.openOverlay()
        else if (!ShellUpdates.isUpdating) ShellUpdates.dismiss()
    }

    GridLayout {
        id: face
        anchors.centerIn: parent
        columns: root.vertical ? 1 : -1
        columnSpacing: 6
        rowSpacing: 4
        UpdateMark {
            Layout.alignment: Qt.AlignCenter
            size: 16
            ink: root.ink
            accent: root.isMaterial ? M3Palette.pillAccent("shellUpdate", M3Palette.primary) : Appearance.colors.colPrimary
            track: Qt.alpha(root.ink, 0.24)
            progress: ShellUpdates.isUpdating ? ShellUpdates.updateProgress : 1
        }
        StyledText {
            Layout.alignment: Qt.AlignCenter
            visible: text.length > 0
            text: ShellUpdates.isUpdating ? ShellUpdates.progressText : ""
            font.pixelSize: root.vertical ? Appearance.font.pixelSize.smallest : Appearance.font.pixelSize.small
            color: root.ink
        }
    }

    StyledPopup {
        hoverTarget: root
        BarKit.ShellUpdateSummary {}
    }
}
