import QtQuick
import "../common"
import "../panels"
import "../services"

// The Terminal's profile, live, as you edit it.
Item {
    id: root

    implicitHeight: 250

    // The very first tags come in once the page is on the screen (Tags.drawn).
    property real tags: Tags.drawn ? 1 : 0
    Behavior on tags {
        NumberAnimation {
            duration: Theme.t300
        }
    }
    Timer {
        interval: 700
        running: ShellState.settingsOpen && !Tags.drawn
        onTriggered: Tags.drawn = true
    }

    ProfileArch {
        id: arch
        x: 14
        y: 12
        scale: 0.86
        play: ShellState.settingsOpen
        transformOrigin: Item.TopLeft
    }
    Ribbon {
        x: arch.x + (arch.width * 0.86 - width) / 2
        y: 206
        text: Profile.ribbon
        design: Tags.ribbon
        opacity: root.tags
    }
    Column {
        x: arch.x + arch.width * 0.86 + 34
        y: 18
        width: root.width - x - 12
        spacing: 10

        Flow {
            id: tagRow
            width: parent.width
            spacing: 8
            opacity: root.tags
            TitleTag {
                room: tagRow.width
                text: Profile.titleTag
                design: Tags.current
            }
            Repeater {
                model: Tags.extras
                TitleTag {
                    room: tagRow.width
                    required property var modelData
                    text: Profile.titleTag
                    design: modelData
                }
            }
        }
        Txt {
            width: parent.width
            text: Profile.name
            font.pixelSize: 24
            weight: Font.DemiBold
        }
        Row {
            spacing: 8
            Txt {
                text: I18n.t("idLabel")
                font.pixelSize: 12
                color: Theme.gold
            }
            Txt {
                text: Profile.id
                mono: true
                font.pixelSize: 12
            }
        }
        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            text: Profile.bio !== "" ? Profile.bio : I18n.t("noBio")
            font.pixelSize: 13
            color: Profile.bio !== "" ? Theme.text1 : Theme.text3
        }
    }
}
