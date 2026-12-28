pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir.modules.common
import inir.modules.waffle.looks

// Base page component for Windows 11 style settings
Flickable {
    id: root
    
    property string pageTitle: ""
    property string pageIcon: ""
    property string pageDescription: ""
    default property alias content: contentColumn.data
    signal navigateRequested(int pageIndex)
    
    // Settings search context
    // the Settings frame draws the title as a breadcrumb and sets these
    property bool showHeader: true
    property int sidePadding: 28
    property int settingsPageIndex: -1
    property string settingsPageName: pageTitle
    
    clip: true
    contentHeight: contentColumn.implicitHeight + Lattice.space9
    boundsBehavior: Flickable.StopAtBounds
    pressDelay: 50
    
    ScrollBar.vertical: WScrollBar {}

    readonly property Item focused: root.Window.activeFocusItem
    onFocusedChanged: {
        let owner = root.focused
        while (owner && owner !== contentColumn) owner = owner.parent
        if (!owner || root.focused.height > root.height) return
        const top = root.focused.mapToItem(root.contentItem, 0, 0).y - Lattice.space5
        const bottom = top + root.focused.height + 2 * Lattice.space5
        if (top < root.contentY) root.contentY = Math.max(0, top)
        else if (bottom > root.contentY + root.height) root.contentY = Math.min(root.contentHeight, bottom) - root.height
    }
    
    ColumnLayout {
        id: contentColumn
        // Windows' Settings keeps a page to 1000 px, left-aligned under its title
        x: root.sidePadding
        y: root.showHeader ? 24 : 4
        width: Math.max(0, Math.min(root.width - root.sidePadding * 2, Lattice.s(1000)))
        spacing: Lattice.space2

        opacity: 0
        transform: Translate { id: contentTranslate; y: Looks.transition.enabled ? 22 : 0 }

        Component.onCompleted: {
            if (Looks.transition.enabled) {
                contentEntrance.start()
            } else {
                contentColumn.opacity = 1
                contentTranslate.y = 0
            }
        }

        ParallelAnimation {
            id: contentEntrance
            NumberAnimation {
                target: contentColumn
                property: "opacity"
                from: 0; to: 1
                duration: Looks.transition.duration.page
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive
            }
            NumberAnimation {
                target: contentTranslate
                property: "y"
                from: 22; to: 0
                duration: Looks.transition.duration.page
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Looks.transition.easing.bezierCurve.arrive
            }
        }

        // Page header
        ColumnLayout {
            visible: root.showHeader
            Layout.fillWidth: true
            Layout.bottomMargin: 6
            spacing: 4

            WText {
                text: root.pageTitle
                font.pixelSize: Looks.font.pixelSize.xlarger * 1.5
                font.weight: Looks.font.weight.stronger
            }
            
            WText {
                visible: root.pageDescription !== ""
                Layout.fillWidth: true
                text: root.pageDescription
                font.pixelSize: Looks.font.pixelSize.small
                color: Looks.colors.subfg
                wrapMode: Text.WordWrap
                lineHeight: 1.3
            }
        }
    }
}
