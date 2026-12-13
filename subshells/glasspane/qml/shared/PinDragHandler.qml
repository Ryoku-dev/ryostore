import QtQuick

DragHandler {
    id: root
    required property real slotPitch
    property real displacement: 0
    signal started()
    signal finished(int delta)
    target: null
    acceptedButtons: Qt.LeftButton
    xAxis.enabled: true
    yAxis.enabled: false
    onActiveTranslationChanged: if(active) displacement=activeTranslation.x
    onActiveChanged: {
        if(active) {
            displacement=0
            started()
        } else {
            const delta=Math.round(displacement/Math.max(1,slotPitch))
            displacement=0
            finished(delta)
        }
    }
}
