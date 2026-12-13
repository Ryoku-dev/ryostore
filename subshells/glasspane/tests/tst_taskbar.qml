import QtQuick
import QtTest
import "../qml/shared" as S

Item {
    id: root
    width: 400
    height: 160
    property int clicks: 0
    property int delta: 0
    property int drags: 0
    S.TaskButton {
        id: button
        x: 24; y: 24
        width: 44; height: 40
        colors: ({ink:"#ffffff",accent:"#60cdff",panel:"#242424",border:"#444444",font:"sans-serif"})
        motion: false
        tooltipEnabled: false
        hint: "Test"
        onClicked: root.clicks++
        S.PinDragHandler {
            slotPitch: 48
            onFinished: n=> { root.delta=n; root.drags++ }
        }
    }
    TestCase {
        name: "TaskbarInput"
        when: windowShown
        function test_clickAndDrag() {
            compare(button.width,44)
            compare(button.height,40)
            mouseClick(button,22,20)
            compare(root.clicks,1)
            mousePress(button,22,20)
            mouseMove(root,100,44,100)
            mouseMove(root,145,44,100)
            mouseRelease(root,145,44)
            compare(root.drags,1)
            verify(root.delta>=1,"Drag displacement: "+root.delta)
            compare(root.clicks,1)
        }
    }
}
