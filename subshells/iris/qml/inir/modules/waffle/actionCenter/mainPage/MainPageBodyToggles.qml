pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter.toggles

Item {
    id: root

    property int columns: 3
    property int rows: 2
    property int currentPage: 0
    readonly property int itemsPerPage: columns * rows
    readonly property int pages: Math.ceil(toggles.length / itemsPerPage)
    property list<string> toggles: Config.options?.waffles?.actionCenter?.toggles ?? []

    property real padding: Looks.dp(16)
    property real reducedBottomPadding: Looks.dp(4)
    readonly property int shownRows: Math.max(1, Math.min(root.rows, Math.ceil(root.toggles.length / root.columns)))
    readonly property real rowGap: Lattice.space2
    readonly property real pageHeight: root.shownRows * Lattice.s(82) + (root.shownRows - 1) * root.rowGap
    implicitHeight: root.pageHeight + root.padding * 2 - root.reducedBottomPadding

    function togglesInPage(index) {
        var start = index * root.itemsPerPage;
        var end = start + root.itemsPerPage;
        return root.toggles.slice(start, end);
    }

    function decreasePage() {
        if (root.currentPage > 0) {
            root.currentPage -= 1;
        }
    }

    function increasePage() {
        if (root.currentPage < (root.pages - 1)) {
            root.currentPage += 1;
        }
    }

    onPagesChanged: if (currentPage >= pages) currentPage = Math.max(0, pages - 1)
    clip: true
    SwipeView {
        id: swipeView
        anchors {
            fill: parent
            topMargin: root.padding - swipeView.padding
            bottomMargin: root.padding - swipeView.padding - root.reducedBottomPadding
        }
        padding: 4
        leftPadding: root.padding
        rightPadding: root.padding
        spacing: padding

        orientation: Qt.Vertical
        clip: true
        currentIndex: root.currentPage
        onCurrentIndexChanged: if (contentItem.moving && currentIndex !== root.currentPage) root.currentPage = currentIndex
        onCountChanged: if (count === root.pages)
            Qt.callLater(() => swipeView.setCurrentIndex(Math.min(root.currentPage, Math.max(0, root.pages - 1))))

        Repeater {
            model: root.pages
            delegate: Item {
                id: page
                required property int index
                GridLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    columns: root.columns
                    rowSpacing: root.rowGap
                    columnSpacing: Lattice.space3

                    Repeater {
                        model: ScriptModel {
                            values: root.togglesInPage(page.index)
                        }
                        delegate: ActionCenterTogglesDelegateChooser {}
                    }
                }
            }
        }
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: Looks.dp(3)
        spacing: 6
        visible: root.pages > 1

        NavigationArrow {
            down: false
        }

        Repeater {
            model: root.pages
            delegate: MouseArea {
                id: pageIndicator
                required property int index
                hoverEnabled: true
                onClicked: root.currentPage = index
                x: ((parent?.width ?? width) - width) / 2
                implicitWidth: 6
                implicitHeight: 6

                Circle {
                    anchors.centerIn: parent
                    diameter: (index === root.currentPage || pageIndicator.containsMouse) && !pageIndicator.pressed ? 6 : 4
                    color: index === root.currentPage ? Lattice.accent : pageIndicator.containsMouse ? Lattice.text : Lattice.strong
                }
            }
        }

        NavigationArrow {
            down: true
        }
    }

    Item {
        z: 999
        anchors.fill: parent
        LWheelStep {
            onStep: by => by > 0 ? root.increasePage() : root.decreasePage()
        }
    }

    component NavigationArrow: FluentIcon {
        id: navArrow
        required property bool down
        anchors.horizontalCenter: parent.horizontalCenter
        implicitHeight: 12
        implicitWidth: 12 - (2 * upArea.containsPress)
        icon: down ? "caret-down" : "caret-up"
        color: upArea.containsMouse ? Lattice.text : Lattice.strong
        filled: true
        opacity: ((down && root.currentPage < root.pages - 1) || (!down && root.currentPage > 0)) ? 1 : 0
        MouseArea {
            id: upArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: navArrow.down ? root.increasePage() : root.decreasePage();
        }
    }
}
