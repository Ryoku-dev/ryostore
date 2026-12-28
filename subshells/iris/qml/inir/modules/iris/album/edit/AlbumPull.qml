import QtQuick
import inir.modules.iris.style

// What a widget of the gallery answers to, whether it is held by its row or by the sleeve: a click puts it on the
// desktop, the other button takes it off, and a pull hands it to the carrier (WidgetCarry), which reads `key`, `on`,
// `picture`, `pictured`, `pictureUrl`, `posed`, `live` and `modelData` from it. It stays alive and visible while carried.
MouseArea {
    id: root

    property var modelData: null
    property string pictureUrl: ""
    property bool on: false
    property Item picture: root
    property Item carrier: null
    property Item ghostLayer: null
    signal taken(bool byKeys)
    signal putBack()

    readonly property string key: root.modelData?.key ?? ""
    readonly property bool posed: true
    readonly property var live: null
    readonly property bool pictured: root.pictureUrl.length > 0
    readonly property bool lifted: root.carrier?.tile === root
    readonly property real d: IrisStyle.density

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: root.lifted ? Qt.ClosedHandCursor : Qt.PointingHandCursor
    preventStealing: root.lifted

    property point pressAt: Qt.point(0, 0)
    property bool pulled: false
    onPressed: mouse => { root.pressAt = Qt.point(mouse.x, mouse.y); root.pulled = false }
    onPositionChanged: mouse => {
        if (!(mouse.buttons & Qt.LeftButton)) return
        const at = root.mapToItem(root.ghostLayer, mouse.x, mouse.y)
        if (!root.pulled && root.carrier && Math.hypot(mouse.x - root.pressAt.x, mouse.y - root.pressAt.y) > 8 * root.d) {
            root.pulled = true
            root.carrier.lift(root, at)
        }
        if (root.lifted) root.carrier.carry(at)
    }
    onReleased: if (root.lifted) root.carrier.drop()
    onCanceled: if (root.lifted) root.carrier.drop()
    onClicked: mouse => {
        if (root.pulled) return
        if (mouse.button === Qt.RightButton) root.putBack()
        else root.taken(false)
    }
}
