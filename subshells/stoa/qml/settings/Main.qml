import QtQuick
import Ryoku.Ui.Singletons
import "../kit"

// Stoa's own settings, on Super+. A table of contents in worn capitals, the page beside it.
Controller {
    id: root
    Leaf {
        id: win
        ctl: root
        name: "settings"
        veil: 0.97
        property int page: 0
        readonly property var pages: [
            { word: I18n.tr("Poster"), file: "PosterPage.qml" }, { word: I18n.tr("Board"), file: "BoardPage.qml" }, { word: I18n.tr("Bar and dock"), file: "BarPage.qml" },
            { word: I18n.tr("Motion"), file: "MotionPage.qml" }, { word: I18n.tr("About"), file: "AboutPage.qml" }]
        onOpenChanged: if (open) desk.forceActiveFocus()
        FocusScope {
            id: desk
            focus: true
            width: Math.min(parent.width - Look.px(120), Look.px(1320)); height: parent.height - Look.px(110); anchors.centerIn: parent
            Component.onCompleted: forceActiveFocus()
            Keys.onEscapePressed: root.hide()
            Keys.onUpPressed: win.page = Math.max(0, win.page - 1)
            Keys.onDownPressed: win.page = Math.min(win.pages.length - 1, win.page + 1)
            MouseArea { anchors.fill: parent }
            Column {
                id: index
                width: Math.min(Look.px(330), parent.width * 0.27); spacing: Look.px(10)
                Repeater {
                    model: win.pages
                    Item {
                        id: line
                        required property var modelData
                        required property int index
                        readonly property bool on: win.page === index
                        width: index_.width; height: Look.px(on ? 92 : 48); readonly property var index_: parent; opacity: win.step(index)
                        Behavior on height { NumberAnimation { duration: Look.swift; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
                        Worn { height: parent.height - Look.px(6); width: Math.min(parent.width, height * aspect * (line.on ? 1.05 : 1)); text: line.modelData.word; color: line.on ? Look.paper : press.containsMouse ? Look.ash : Look.dim; Behavior on color { ColorAnimation { duration: Look.quick } } }
                        Press { id: press; anchors.fill: parent; Accessible.role: Accessible.PageTab; Accessible.name: line.modelData.word; onActed: win.page = line.index }
                    }
                }
            }
            Etching { anchors.top: index.bottom; anchors.topMargin: Look.px(24); width: index.width; height: desk.height - index.height - Look.px(24); visible: height > Look.px(150); source: Look.art(["noble", "philosopher", "youth", "gallus", "hood"][win.page]); how: "grain"; whole: true; opacity: win.step(4); onSourceChanged: jolt.restart(); NumberAnimation on tear { id: jolt; from: 0.9; to: 0; duration: Look.ms(340) } }
            Rectangle { x: index.width + Look.px(40); width: 1; height: parent.height * win.step(2); color: Look.line }
            Flickable {
                id: flick
                x: index.width + Look.px(80); width: parent.width - x; height: parent.height; clip: true; boundsBehavior: Flickable.StopAtBounds
                contentHeight: body.item ? body.item.implicitHeight + Look.px(30) : 0
                readonly property var focused: desk.Window.activeFocusItem
                onFocusedChanged: { let p = focused; while (p && p !== body.item) p = p.parent; if (!p) return; const y = focused.mapToItem(contentItem, 0, 0).y; if (y < contentY) contentY = Math.max(0, y - Look.px(20)); else if (y + focused.height > contentY + height) contentY = y + focused.height - height + Look.px(20) }
                Loader {
                    id: body
                    width: flick.width - Look.px(18); source: win.pages[win.page].file
                    onLoaded: { flick.contentY = 0; item.width = Qt.binding(() => body.width); pop.restart() }
                    transform: Translate { id: shift }
                    ParallelAnimation { id: pop; NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: Look.ms(120) } NumberAnimation { target: shift; property: "y"; from: Look.px(24); to: 0; duration: Look.swift; easing.type: Easing.OutCubic } }
                }
            }
            Rectangle { visible: flick.visibleArea.heightRatio < 1; anchors.right: parent.right; width: Look.px(3); color: Look.ash; y: flick.height * flick.visibleArea.yPosition; height: flick.height * flick.visibleArea.heightRatio }
        }
    }
}
