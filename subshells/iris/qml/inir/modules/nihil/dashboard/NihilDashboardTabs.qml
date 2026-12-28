pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.nihil.style
import inir.modules.nihil.state

FocusScope {
    id: root
    property var entries: []
    property string current: ""
    signal selected(string page)
    signal step(int by)

    NRule { width: parent.width; anchors.bottom: parent.bottom }
    RowLayout {
        anchors.fill: parent
        anchors.margins: NihilStyle.s(6)
        spacing: NihilStyle.s(6)
        Flickable {
            id: tabs
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: row.implicitWidth
            contentHeight: height
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            Row {
                id: row
                height: tabs.height
                spacing: NihilStyle.s(4)
                Repeater {
                    model: root.entries
                    NButton {
                        id: tab
                        required property var modelData
                        height: row.height
                        label: modelData.name
                        icon: modelData.glyph
                        highlighted: root.current === modelData.id
                        tone: "transparent"
                        Accessible.role: Accessible.PageTab
                        Accessible.selected: highlighted
                        activeFocusOnTab: activeFocus || highlighted
                        onClicked: root.selected(modelData.id)
                        Keys.onLeftPressed: root.step(-1)
                        Keys.onRightPressed: root.step(1)
                        onHighlightedChanged: if (highlighted) {
                            reveal.restart()
                            if (root.activeFocus) tab.forceActiveFocus()
                        }
                        Component.onCompleted: if (highlighted) reveal.restart()
                        Connections {
                            target: tabs
                            function onWidthChanged() { if (tab.highlighted) reveal.restart() }
                        }
                        Timer {
                            id: reveal
                            interval: 0
                            onTriggered: tabs.contentX = Math.max(0, Math.min(tabs.contentWidth - tabs.width,
                                tab.x < tabs.contentX ? tab.x : tab.x + tab.width > tabs.contentX + tabs.width ? tab.x + tab.width - tabs.width : tabs.contentX))
                        }
                    }
                }
            }
        }
        NButton {
            objectName: "nihilDashboardSettings"
            icon: "gear"
            Accessible.name: Translation.tr("Settings")
            onClicked: { NihilState.dismiss(); GlobalStates.openSettings() }
        }
        NButton {
            icon: "lock"
            Accessible.name: Translation.tr("Lock")
            onClicked: { NihilState.dismiss(); Session.lock() }
        }
        NButton {
            objectName: "nihilDashboardPower"
            icon: "power"
            Accessible.name: Translation.tr("Power")
            onClicked: NihilState.toggle("power")
        }
    }
}
