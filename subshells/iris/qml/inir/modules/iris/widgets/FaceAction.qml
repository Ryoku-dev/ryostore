pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style

Rectangle {
    id: root

    required property var face
    property string glyph: ""
    property string name: ""
    property color tint: root.face.ink
    property bool danger: false
    // What it stands on, when that is not the face's own fill (a picture, a lit key). Set this, never `color`: that is the
    // key's state, and a key given one had no hover left.
    property var plate: null
    // Its name beside the glyph whenever the key is wide enough to hold both.
    property bool worded: false
    // How wide the key is with its name, so a row can give each key its own word's room.
    readonly property real wordedWidth: keyGlyph.implicitWidth + keyRow.spacing + keyName.implicitWidth + root.face.dp(20)
    readonly property bool namesItself: root.worded && root.name.length > 0 && root.wordedWidth <= root.width + 0.5
    // Album's keys are their glyph and word; the plate comes with the pointer or the focus.
    readonly property bool bare: (root.face.album ?? false) && !root.face.designed
    signal activated()

    implicitWidth: root.face.dp(32)
    implicitHeight: implicitWidth
    radius: IrisStyle.capsule(height)
    color: root.plate !== null ? Qt.tint(root.plate, Qt.alpha(root.tint, tap.pressed ? 0.26 : hover.hovered || root.activeFocus ? 0.14 : 0)) // iris-literal: a wash of its own glyph
        : tap.pressed ? root.face.fillActive : hover.hovered || root.activeFocus ? (root.danger ? IrisStyle.tintFill(root.face.danger) : root.face.fillHover) : root.bare ? Qt.alpha(root.face.fill, 0) : root.face.fill
    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }

    Row {
        id: keyRow
        anchors.centerIn: parent
        spacing: root.face.dp(6)
        MaterialSymbol {
            id: keyGlyph
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            fill: 1
            iconSize: root.face.px(17)
            color: hover.hovered && root.danger ? root.face.danger : root.tint
        }
        FaceText {
            id: keyName
            face: root.face
            visible: root.namesItself
            anchors.verticalCenter: parent.verticalCenter
            text: root.name
            color: hover.hovered && root.danger ? root.face.danger : root.tint
            size: 12.5
            weight: Font.DemiBold
        }
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { id: tap; gesturePolicy: TapHandler.WithinBounds; onTapped: root.activated() }
    Accessible.role: Accessible.Button
    Accessible.name: root.name
    activeFocusOnTab: enabled
    Keys.onSpacePressed: root.activated()
    Keys.onReturnPressed: root.activated()
    Accessible.onPressAction: root.activated()
}
