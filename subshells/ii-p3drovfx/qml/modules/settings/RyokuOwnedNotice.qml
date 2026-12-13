import QtQuick
import QtQuick.Layouts
import "../common"
import "../common/widgets"
import "../../services"

// Ryoku: heads a block of ii's settings whose system-wide owner is Ryoku
// (monitors, keybinds, compositor options, startup apps, network, power, the
// palette, fonts...). The block stays on the page as upstream drew it; this row
// names the owner and opens the Ryoku Settings page that changes it.
//
// With `block` set, the block's controls wrote the system on upstream (hyprctl,
// ~/.config/hypr, nmcli, systemctl...) and have no Ryoku writer: they keep
// showing their state, scrolling still reaches the page, and a click anywhere on
// the block opens the Ryoku page instead of the control. Without it, the block
// changes ii's own surfaces and stays live; the row only points at Ryoku's
// desktop-wide counterpart.
NoticeBox {
    id: root

    // `ryoku-shell hub open` page id (RyokuSettingsRoute.hubPages)
    property string hubPage: ""
    // what Ryoku runs, as the sentence names it ("your monitors")
    property string what: ""
    // the block it heads, when that block only shows Ryoku's state
    property Item block: null
    // more blocks of the same kind under the one row
    property list<Item> blocks
    // replaces the generated sentence
    property string note: ""

    property var _shields: []
    readonly property bool routes: root.block !== null || root.blocks.length > 0

    Layout.fillWidth: true
    materialIcon: "settings_suggest"
    text: root.note !== "" ? root.note
        : root.routes
            ? Translation.tr("Ryoku runs %1 for the whole desktop. Change it in %2.")
                .arg(root.what).arg(RyokuSettingsRoute.hubTitle(root.hubPage))
            : Translation.tr("These change ii's own surfaces. Ryoku sets %1 for the whole desktop in %2.")
                .arg(root.what).arg(RyokuSettingsRoute.hubTitle(root.hubPage))

    function clearShields() {
        for (const shield of root._shields) {
            if (shield)
                shield.destroy();
        }
        root._shields = [];
    }
    function placeShields() {
        root.clearShields();
        const targets = (root.block ? [root.block] : []).concat(Array.from(root.blocks));
        root._shields = targets.filter(target => target).map(target => shieldComponent.createObject(target));
    }
    onBlockChanged: root.placeShields()
    onBlocksChanged: root.placeShields()
    Component.onCompleted: root.placeShields()
    Component.onDestruction: root.clearShields()

    RippleButton {
        buttonText: Translation.tr("Open")
        colBackground: Appearance.colors.colPrimary
        colBackgroundHover: Appearance.colors.colPrimaryHover
        onClicked: RyokuSettingsRoute.openHub(root.hubPage)
    }

    // A zero-size anchor (a layout gives it no room) whose area spreads back over
    // the whole block it sits in.
    Component {
        id: shieldComponent

        Item {
            id: anchor
            width: 0
            height: 0
            z: 1000
            Layout.preferredWidth: 0
            Layout.preferredHeight: 0
            Layout.maximumWidth: 0
            Layout.maximumHeight: 0

            MouseArea {
                id: shield
                x: -anchor.x
                y: -anchor.y
                width: anchor.parent ? anchor.parent.width : 0
                height: anchor.parent ? anchor.parent.height : 0
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: RyokuSettingsRoute.openHub(root.hubPage)
                onWheel: wheel => wheel.accepted = false

                Rectangle {
                    anchors.fill: parent
                    radius: Appearance.rounding.normal
                    color: "transparent"
                    border.width: 2
                    border.color: Appearance.colors.colPrimary
                    opacity: shield.containsMouse ? 0.55 : 0
                    Behavior on opacity {
                        NumberAnimation {
                            duration: Appearance.animation.elementMoveFast.duration
                        }
                    }
                }
            }
        }
    }
}
