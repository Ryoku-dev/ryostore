import QtQuick

// One dark tray; the chosen tab is a volt slab a little taller than the tray.
Item {
    id: root
    property var model: []           // strings or {label, icon}
    property int index: 0
    property real size: 16
    signal chosen(int index)
    activeFocusOnTab: true
    Accessible.role: Accessible.PageTabList
    Keys.onLeftPressed: if (index > 0) chosen(index - 1)
    Keys.onRightPressed: if (index < model.length - 1) chosen(index + 1)
    implicitHeight: Look.px(44)
    implicitWidth: Look.px(120) * model.length
    readonly property real cell: width / Math.max(1, model.length)
    Capsule { anchors.fill: parent; anchors.topMargin: Look.px(3); anchors.bottomMargin: Look.px(3); rim: Look.px(3); rimColor: root.activeFocus ? Look.volt : Look.rim; fill: Look.void_ }
    Item {
        id: slab
        x: root.index * root.cell; width: root.cell; height: root.height
        Behavior on x { NumberAnimation { duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
        readonly property bool first: root.index === 0
        readonly property bool last: root.index === root.model.length - 1
        // a round outer end, leaning inner ends
        Rectangle { visible: slab.first !== slab.last; width: parent.width * 0.7; height: parent.height; radius: height / 2; color: Look.voltA; x: slab.first ? 0 : parent.width - width }
        Rectangle { visible: slab.first && slab.last; anchors.fill: parent; radius: height / 2; color: Look.voltA }
        Slab { visible: !(slab.first && slab.last); color: Look.voltA; lean: 0.3; radius: Look.px(9); height: parent.height; width: parent.width - x - (slab.last ? parent.height * 0.6 : 0); x: slab.first ? parent.height * 0.6 : 0 }
    }
    Row {
        Repeater {
            model: root.model
            Item {
                id: tab
                required property var modelData
                required property int index
                width: root.cell; height: root.height
                readonly property bool on: index === root.index
                Accessible.role: Accessible.PageTab
                Accessible.name: typeof modelData === "string" ? modelData : modelData.label || ""
                Row {
                    anchors.centerIn: parent; spacing: Look.px(6)
                    Icon { visible: !!tab.modelData.icon; name: tab.modelData.icon || ""; size: root.size + 4; color: tab.on ? Look.onVolt : Look.paper; anchors.verticalCenter: parent.verticalCenter }
                    Say { visible: text !== ""; voice: "act"; size: root.size; text: typeof tab.modelData === "string" ? tab.modelData : tab.modelData.label || ""; color: tab.on ? Look.onVolt : hov.containsMouse ? Look.paper : Look.steel; anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea { id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.chosen(tab.index) }
            }
        }
    }
}
