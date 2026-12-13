import QtQuick
import QtTest
import "../qml/shared" as S

Item {
    id: root
    width: 420
    height: 160
    property real saved: 0
    S.FluentSlider {
        id: slider
        x: 10; y: 10; width: 180
        from: 0; to: 1; stepSize: 0.05
        colors: ({border:"#333333",field:"#eeeeee",sliderTrack:"#777777",accent:"#0078d4"})
        value: root.saved
        onMoved: if(!pressed) root.saved=value
        onPressedChanged: if(!pressed) root.saved=value
    }
    TestCase {
        name: "GlasspaneSlider"
        when: windowShown
        function test_click_drag_keyboard_data() {
            return [
                {tag:"tint",min:0,max:1,step:0.05},
                {tag:"height",min:40,max:64,step:2},
                {tag:"icon",min:20,max:32,step:2}
            ]
        }
        function test_click_drag_keyboard(row) {
            slider.from=row.min
            slider.to=row.max
            slider.stepSize=row.step
            root.saved=row.min
            wait(30)
            verify(slider.height>=32)
            mouseClick(slider,140,16)
            verify(root.saved>row.min+(row.max-row.min)*0.6,"Click: "+root.saved)
            mousePress(slider,140,16)
            mouseMove(slider,40,16,100)
            mouseRelease(slider,40,16)
            verify(root.saved<row.min+(row.max-row.min)*0.35,"Drag: "+root.saved)
            slider.forceActiveFocus()
            const prior=root.saved
            keyClick(Qt.Key_Right)
            verify(root.saved>prior,"Keyboard: "+root.saved)
        }
    }
}
