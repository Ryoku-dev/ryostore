import QtQuick
import "../common"

// A list of a drawer's page with its slider; `blank` when there is nothing.
Item {
    id: root

    property var rows: []
    property string blank: ""
    signal picked(var row)
    signal done(var deed)

    // Read again while it is open: it stays where it was.
    property var list: []
    onRowsChanged: Qt.callLater(root.take)
    Component.onCompleted: root.take()
    function take() {
        if (JSON.stringify(root.list) === JSON.stringify(root.rows))
            return;
        const at = view.contentY;
        root.list = root.rows;
        view.contentY = Math.max(0, Math.min(at, view.contentHeight - view.height));
        slide.settle();
    }
    function top() {
        view.contentY = 0;
        slide.settle();
    }
    Txt {
        visible: root.list.length === 0
        anchors.centerIn: parent
        width: parent.width - 60
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.blank
        color: Theme.text2
    }
    ListView {
        id: view
        width: parent.width - (slide.useful ? 24 : 0)
        height: parent.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.list
        delegate: WidgetRow {
            required property var modelData
            width: view.width
            row: modelData
            onClicked: root.picked(modelData)
            onDone: deed => root.done(deed)
        }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: w => slide.wheel(w)
        }
    }
    CardSlide {
        id: slide
        list: view
        x: parent.width - width + 5
        height: parent.height
    }
}
