pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import inir.modules.waffle.looks

ComboBox {
    id: combo
    textRole: "displayName"
    valueRole: "value"
    indicator: null
    padding: 0
    readonly property real measureWidth: {
        let widest = 0
        for (const option of Array.from(combo.model ?? []))
            widest = Math.max(widest, optionMetrics.advanceWidth(String(option?.displayName ?? "")))
        return Math.ceil(widest) + Lattice.s(88)
    }
    readonly property real roomWidth: Math.max(Lattice.s(140), (combo.Window.window?.width ?? 720) - Lattice.space5 * 2)
    FontMetrics { id: optionMetrics; font: comboLabel.font }

    implicitWidth: Math.min(Lattice.s(320), Math.max(Lattice.s(144), measureWidth))
    implicitHeight: Math.max(Lattice.s(36), comboLabel.implicitHeight + Lattice.space4)
    WFocusVisual { shown: combo.visualFocus; radius: Lattice.radiusControl }

    background: Rectangle {
        radius: Lattice.radiusControl
        color: combo.down ? Lattice.fillPressed : combo.hovered ? Lattice.fillHover : Lattice.input
        border.width: 1
        border.color: Lattice.strokeControl
    }

    contentItem: RowLayout {
        spacing: Lattice.space3
        LText {
            id: comboLabel
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.leftMargin: Lattice.space4
            text: combo.displayText
            wrapMode: Text.Wrap
            elide: Text.ElideNone
        }
        LIcon {
            Layout.rightMargin: Lattice.space3
            name: "chevron-down"
            size: Lattice.s(12)
            color: Lattice.textSecondary
        }
    }

    popup: Popup {
        id: choices
        x: Math.min(0, combo.width - width)
        y: combo.height + Lattice.space2
        width: Math.min(combo.roomWidth, Math.max(combo.width, combo.measureWidth))
        margins: Lattice.space3
        padding: Lattice.space2
        implicitHeight: Math.min(comboList.contentHeight + topPadding + bottomPadding,
            Lattice.s(384), Math.max(Lattice.s(80), (combo.Window.window?.height ?? 600) - Lattice.space5 * 2))
        background: LSurface {
            radius: Lattice.radiusCard
            blurred: false
            color: Lattice.neutral(Lattice.dark ? 0.19 : 0.985, 1)
        }
        contentItem: ListView {
            id: comboList
            clip: true
            implicitHeight: contentHeight
            model: choices.visible ? combo.delegateModel : null
            currentIndex: combo.highlightedIndex
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: WScrollBar { id: scroll }
            function showChoice(): void {
                positionViewAtIndex(Math.max(0, combo.currentIndex), ListView.Contain)
            }
            onModelChanged: if (model) Qt.callLater(showChoice)
        }
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Lattice.brisk; easing.type: Easing.OutCubic }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Lattice.quick }
        }
    }

    delegate: ItemDelegate {
        id: choice
        required property int index
        required property var modelData
        width: ListView.view ? Math.max(0, ListView.view.width - (scroll.visible ? scroll.width + Lattice.space2 : 0)) : 0
        implicitHeight: Math.max(Lattice.s(36), choiceText.implicitHeight + Lattice.space4)
        padding: Lattice.space3
        highlighted: combo.highlightedIndex === index
        background: Rectangle {
            radius: Math.min(Lattice.radiusControl, height / 2)
            color: choice.down ? Lattice.subtlePressed
                : choice.index === combo.currentIndex ? Lattice.accentQuiet
                : choice.highlighted ? Lattice.subtleHover : "transparent"
        }
        contentItem: RowLayout {
            spacing: Lattice.space3
            Item {
                Layout.preferredWidth: Lattice.s(18)
                Layout.preferredHeight: Lattice.s(18)
                LIcon {
                    anchors.centerIn: parent
                    visible: choice.index === combo.currentIndex
                    name: "checkmark"
                    color: Lattice.accent
                    size: Lattice.s(14)
                }
            }
            LText {
                id: choiceText
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: String(choice.modelData.displayName ?? "")
                strong: choice.index === combo.currentIndex
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
        }
    }
}
