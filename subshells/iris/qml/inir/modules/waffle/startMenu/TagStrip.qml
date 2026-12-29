pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import inir.services
import inir.services.deferred
import inir.modules.waffle.looks

RowLayout {
    id: root
    property StartMenuContext context
    spacing: Lattice.space2

    LButton {
        kind: "subtle"
        icon: "arrow-left"
        tip: Translation.tr("Back")
        onClicked: LauncherSearch.query = ""
    }
    ListView {
        id: tags
        Layout.fillWidth: true
        implicitHeight: Lattice.controlHeight + Lattice.space1 * 2
        orientation: Qt.Horizontal
        spacing: Lattice.space2
        leftMargin: Lattice.space1
        rightMargin: Lattice.space1
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentWidth + leftMargin + rightMargin > width
        model: root.context?.categories ?? []
        layer.enabled: tags.interactive
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: tagFade
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
        function scrollTo(x: real): void {
            tags.contentX = Math.max(tags.originX - tags.leftMargin, Math.min(tags.originX + tags.contentWidth + tags.rightMargin - tags.width, x))
        }
        WheelHandler {
            enabled: tags.interactive
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => tags.scrollTo(tags.contentX - (event.angleDelta.x !== 0 ? event.angleDelta.x : event.angleDelta.y))
        }
        delegate: LButton {
            id: tag
            required property var modelData
            y: Lattice.space1
            implicitWidth: Math.ceil(measure.advanceWidth) + Lattice.space4 * 2
            text: tag.modelData.name
            checkable: true
            checked: tag.modelData.prefix !== ""
                ? LauncherSearch.query.startsWith(tag.modelData.prefix)
                : !tags.model.some(other => other.prefix !== "" && LauncherSearch.query.startsWith(other.prefix))
            onClicked: LauncherSearch.ensurePrefix(tag.modelData.prefix)
            onActiveFocusChanged: {
                if (!activeFocus) return
                const reach = Lattice.space9
                tags.scrollTo(Math.min(tag.x - reach, Math.max(tags.contentX, tag.x + tag.width + reach - tags.width)))
            }
            TextMetrics { id: measure; text: tag.text; font.family: Lattice.font; font.pixelSize: Lattice.body }
        }
    }
    Rectangle {
        id: tagFade
        readonly property real fade: Lattice.space9 / Math.max(1, width)
        visible: false
        layer.enabled: tags.interactive
        width: tags.width
        height: tags.height
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: tags.atXBeginning ? "white" : "transparent" }
            GradientStop { position: tagFade.fade; color: "white" }
            GradientStop { position: 1 - tagFade.fade; color: "white" }
            GradientStop { position: 1; color: tags.atXEnd ? "white" : "transparent" }
        }
    }
}
