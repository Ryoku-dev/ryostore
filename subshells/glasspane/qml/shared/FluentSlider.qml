import QtQuick
import QtQuick.Controls
Slider {
    id: slider
    required property var colors
    implicitWidth: 128
    implicitHeight: 32
    padding: 10
    leftPadding: 10
    rightPadding: 10
    topPadding: 0
    bottomPadding: 0
    live: true
    background: Item {
        x: slider.leftPadding; y: 0
        width: slider.availableWidth; height: slider.height
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width; height: 4; radius: 2; color: slider.colors.sliderTrack
            Rectangle { width: slider.visualPosition*parent.width; height: parent.height; radius: 2; color: slider.colors.accent }
        }
    }
    handle: Rectangle {
        x: slider.leftPadding+slider.visualPosition*(slider.availableWidth-width)
        y: (slider.height-height)/2
        implicitWidth: 20; implicitHeight: 20
        width: 20; height: 20; radius: 10
        color: slider.colors.field; border.color: slider.colors.border
        Rectangle { anchors.centerIn: parent; width: slider.pressed ? 10 : 12; height: width; radius: width/2; color: slider.colors.accent }
    }
}
