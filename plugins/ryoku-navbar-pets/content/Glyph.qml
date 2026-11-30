pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Ryoku.PluginKit.Singletons

// Bar host view: a tiny pixel pet that follows the chosen species and mood.
// Clicking toggles the scene panel; right-clicking sends a quick head pat.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "glyph"
    property real s: 1
    property real widthBudget: 220
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property string petId: service && service.pets.length
        ? service.pets[0].id : (service ? service.pet : "cat")
    readonly property string mood: service && service.pets.length ? service.pets[0].mood : "calm"

    onActiveChanged: if (root.service) root.service.setHostActive("bar", root.active)
    Component.onCompleted: if (root.service) root.service.setHostActive("bar", root.active)

    implicitWidth: Math.max(22 * root.s, sprite.implicitWidth + 10 * root.s)
    implicitHeight: Math.max(20 * root.s, sprite.implicitHeight)

    PetSprite {
        id: sprite
        anchors.verticalCenter: parent.verticalCenter
        pet: root.petId === "mixed" ? "cat" : root.petId
        phase: 0
        mood: root.mood
        pixelScale: 1 * root.s
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        width: 5 * root.s
        height: 5 * root.s
        radius: 2.5 * root.s
        color: root.mood === "happy" ? "#ff8fa3" : Theme.accent
        visible: !!service
    }

    MouseArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function (mouse) {
            if (mouse.button === Qt.RightButton) {
                if (root.service) root.service.petAll();
                return;
            }
            if (!root.pluginApi) return;
            if (root.open) root.requestClose();
            else if (root.pluginApi.togglePanel) root.pluginApi.togglePanel();
        }
        ToolTip.visible: hit.containsMouse
        ToolTip.text: "Navbar Pets  ·  click for the scene, right-click to pet"
        ToolTip.delay: 450
        ToolTip.timeout: 3000
    }
}
