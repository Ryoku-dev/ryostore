pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The devices as pills, the current one in khaki; it unfolds under the row
// that opened it, its pills arriving one after another. With defaultChoice
// a first pill lets the program follow the system's output.
Item {
    id: root

    property bool shown: false
    property var devices: []
    property var current: null
    property bool defaultChoice: false

    signal picked(var device)
    signal opened

    implicitHeight: root.shown ? flow.implicitHeight + 6 : 0
    clip: true
    visible: root.implicitHeight > 0.5

    Behavior on implicitHeight {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    onShownChanged: {
        if (root.shown)
            root.opened();
    }

    Flow {
        id: flow
        y: 4
        width: root.width
        spacing: 6

        Repeater {
            model: root.defaultChoice ? [null, ...root.devices] : root.devices

            delegate: Pill {
                id: chip
                required property var modelData
                required property int index
                readonly property bool isDefault: chip.modelData === null

                implicitHeight: 24
                pad: 10
                icon: chip.isDefault ? "star" : Mixer.kindIcon(chip.modelData)
                iconColor: chip.active ? Theme.select : Theme.gold
                value: chip.isDefault ? I18n.t("followDefault") : Mixer.shortName(chip.modelData)
                // root can be gone for a moment while the panel closes.
                active: !root ? false : (chip.isDefault ? (root.current === Mixer.sink || root.current === null) : (root.current === chip.modelData && (!root.defaultChoice || root.current !== Mixer.sink)))
                label: value
                onClicked: root.picked(chip.modelData)

                Connections {
                    target: root
                    function onOpened() {
                        arrive.restart();
                    }
                }

                SequentialAnimation {
                    id: arrive

                    PropertyAction {
                        target: chip
                        property: "opacity"
                        value: 0
                    }
                    PauseAnimation {
                        duration: chip.index * Theme.stagger
                    }
                    NumberAnimation {
                        property: "opacity"
                        target: chip
                        from: 0
                        to: 1
                        duration: Math.max(1, Theme.t300)
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
