pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Cards.js" as C

Item {
    id: root
    required property var colors
    required property string output
    property bool motion: true
    property string depth: "balanced"
    property bool active: true
    property bool preview: false
    property int index: 0
    property real reveal: 0
    property bool reversed: false
    property bool quickOnly: false
    readonly property string mode: reversed ? "task" : "deck"
    readonly property string selection: C.cards[index].id
    readonly property var chosen: C.cards[index]
    readonly property real cardHeight: Math.max(0, Math.min(480, height-116, (width-92)*1.18))
    readonly property real cardWidth: cardHeight/1.59
    readonly property real spread: Math.min(depth === "shallow" ? 70 : depth === "deep" ? 135 : 105, Math.max(0,(width-cardWidth-132)/5.3))
    readonly property var selectedSlot: cardRepeater.itemAt(index)
    readonly property real controlsViewportHeight: selectedSlot ? selectedSlot.controlsViewportHeight : 0
    readonly property real controlsContentHeight: selectedSlot ? selectedSlot.controlsContentHeight : 0
    signal closeRequested()
    signal grimoireRequested()
    signal settingsRequested()

    function currentFaceReady() { const item = cardRepeater.itemAt(index); return item ? item.faceReady : false }
    function choose(id) {
        const i = C.cards.findIndex(c => c.id === id)
        reversed = false
        if (i >= 0) index = i
    }
    function cycle(delta) {
        if (reversed) return
        index = C.wrapIndex(index+delta,C.cards.length)
        deckFocus.forceActiveFocus()
    }
    function activate() {
        if (reversed) return
        if (chosen.id === "magician") { grimoireRequested(); return }
        reversed = true
        deckFocus.forceActiveFocus()
    }
    function back() {
        if (quickOnly) { closeRequested(); return; }
        if (reversed) { reversed = false; deckFocus.forceActiveFocus() }
        else closeRequested()
    }
    function enter() {
        reveal = 0
        reveal = 1
        deckFocus.forceActiveFocus()
    }
    onVisibleChanged: if (visible) enter()
    Component.onCompleted: if (visible) enter()
    Behavior on reveal { enabled: root.motion; NumberAnimation { duration: 540; easing.type: Easing.OutCubic } }

    FocusScope {
        id: deckFocus
        anchors.fill: parent
        focus: true
        Keys.onLeftPressed: if (!root.reversed) root.cycle(-1)
        Keys.onRightPressed: if (!root.reversed) root.cycle(1)
        Keys.onEscapePressed: root.back()
        Keys.onReturnPressed: if (!root.reversed) root.activate()
        Keys.onSpacePressed: if (!root.reversed) root.activate()

        MouseArea {
            anchors.fill: parent
            onClicked: root.back()
        }
        Item {
            id: pile
            anchors.fill: parent
            opacity: root.reveal
            WheelHandler {
                target: null
                enabled: !root.reversed
                property real accumulated: 0
                onWheel: event => {
                    accumulated += event.angleDelta.y || event.angleDelta.x
                    if (Math.abs(accumulated) >= 120) {
                        root.cycle(accumulated > 0 ? -1 : 1)
                        accumulated = 0
                    }
                    event.accepted = true
                }
            }
            Repeater {
                id: cardRepeater
                model: C.cards
                delegate: Item {
                    id: slot
                    required property var modelData
                    required property int index
                    readonly property int offset: C.relativeIndex(index,root.index,C.cards.length)
                    readonly property bool selected: offset === 0
                    readonly property bool turned: selected && root.reversed
                    readonly property bool faceReady: face.faceReady
                    readonly property real controlsViewportHeight: details.item ? details.item.height : 0
                    readonly property real controlsContentHeight: details.item ? details.item.contentHeight : 0
                    property real angle: turned ? 180 : 0
                    width: root.cardWidth
                    height: root.cardHeight
                    visible: (root.quickOnly ? selected : Math.abs(offset)<=2) && opacity>0.001
                    x: (pile.width-width)/2 + offset*root.spread*root.reveal
                    y: (pile.height-height)/2-34 + Math.abs(offset)*19 + (1-root.reveal)*70 - (selected && !turned && hover.hovered ? 10 : 0)
                    rotation: offset*(root.depth === "shallow" ? 8 : root.depth === "deep" ? 16 : 12)*root.reveal
                    scale: (selected ? (!turned && hover.hovered ? 1.025 : 1) : 0.90-Math.abs(offset)*0.055)*(0.82+0.18*root.reveal)
                    opacity: selected ? 1 : root.reversed ? 0.16 : Math.abs(offset) === 1 ? 0.96 : 0.78
                    z: 10-Math.abs(offset)
                    Behavior on x { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                    Behavior on y { enabled: root.motion; NumberAnimation { duration: 440; easing.type: Easing.OutCubic } }
                    Behavior on rotation { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                    Behavior on scale { enabled: root.motion; NumberAnimation { duration: 440; easing.type: Easing.OutBack } }
                    Behavior on opacity { enabled: root.motion; NumberAnimation { duration: 300 } }
                    Behavior on angle { enabled: root.motion; NumberAnimation { duration: 580; easing.type: Easing.InOutCubic } }

                    Flipable {
                        anchors.fill: parent
                        front: TarotFace {
                            id: face
                            width: slot.width
                            height: slot.height
                            card: slot.modelData
                            colors: root.colors
                            selected: slot.selected
                            hovered: hover.hovered
                            motion: root.motion
                            faceDown: false
                            HoverHandler { id: hover; enabled: !root.reversed }
                            TapHandler {
                                enabled: !root.reversed
                                onTapped: slot.selected ? root.activate() : root.cycle(slot.offset)
                            }
                            Accessible.role: Accessible.Button
                            Accessible.name: slot.modelData.name + ", " + slot.modelData.role
                            Accessible.onPressAction: if (!root.reversed) { if (slot.selected) root.activate(); else root.cycle(slot.offset) }
                        }
                        back: Item {
                            width: slot.width
                            height: slot.height
                            enabled: slot.turned && slot.angle > 90
                            Repeater {
                                model: 6
                                delegate: Rectangle {
                                    required property int index
                                    x: -index*2
                                    y: 8+index*2
                                    width: parent.width+index*4
                                    height: parent.height+index*2
                                    color: "#15000000"
                                    radius: 5+index*3
                                }
                            }
                            ReverseFrame {
                                anchors.fill: parent
                                card: slot.modelData
                                anchors.rightMargin: 3
                                anchors.bottomMargin: 4
                                colors: root.colors
                                MouseArea { anchors.fill: parent }
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: Math.min(22,parent.width*0.09)
                                    anchors.rightMargin: Math.min(22,parent.width*0.09)
                                    anchors.topMargin: Math.min(116,parent.height*0.27)
                                    anchors.bottomMargin: Math.min(46,parent.height*0.11)
                                    spacing: 10
                                    Loader {
                                        id: details
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.minimumHeight: 0
                                        active: root.active && slot.selected && (slot.turned || slot.angle > 90)
                                        sourceComponent: CardControls {
                                            colors: root.colors
                                            cardId: slot.modelData.id
                                            output: root.output
                                            motion: root.motion
                                            preview: root.preview
                                            onCloseRequested: root.closeRequested()
                                        }
                                    }

                                }
                            }
                        }
                        transform: Rotation {
                            origin.x: slot.width/2
                            origin.y: slot.height/2
                            axis { x: 0; y: 1; z: 0 }
                            angle: slot.angle
                        }
                    }
                }
            }
        }
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: (root.height+root.cardHeight)/2-18
            width: parent.width
            spacing: 5
            opacity: root.reveal
            Text {
                width: parent.width
                text: root.chosen.name
                font.family: root.colors.serif
                font.pixelSize: 30
                color: "#f3e5c5"
                style: Text.Outline
                styleColor: "#aa171310"
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                width: parent.width
                text: root.chosen.number + "  ·  " + root.chosen.role.toUpperCase()
                font.family: root.colors.serif
                font.pixelSize: 12
                color: "#dfcbaa"
                style: Text.Outline
                styleColor: "#aa171310"
                horizontalAlignment: Text.AlignHCenter
            }
            TapHandler { enabled: root.reversed; onTapped: root.back() }
        }
        InkButton {
            colors: root.colors
            ornamental: true
            width: 36; height: 38
            x: Math.min(root.width-width-4,(root.width+root.cardWidth)/2+16)
            y: Math.max(4,(root.height-root.cardHeight)/2-56)
            text: "⚙"
            Accessible.name: "Arcane settings"
            onClicked: root.settingsRequested()
        }
        Repeater {
            model: [-1,1]
            delegate: InkButton {
                ornamental: true
                required property int modelData
                visible: !root.reversed && !root.quickOnly
                enabled: visible
                colors: root.colors
                animate: root.motion
                text: modelData < 0 ? "‹" : "›"
                Accessible.name: modelData < 0 ? "Previous card" : "Next card"
                width: 42
                height: 48
                x: Math.max(2,Math.min(root.width-width-2,(root.width-width)/2+modelData*(root.cardWidth/2+root.spread*2+65)))
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -34
                onClicked: root.cycle(modelData)
            }
        }
    }
}
