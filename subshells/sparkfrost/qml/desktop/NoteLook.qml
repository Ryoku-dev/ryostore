pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// How a note looks: its colour (the shell's, one of eight, or any), its paper
// and its letters, each shown as it is.
Column {
    id: root

    property var note: ({})
    signal picked(var what)

    spacing: 9
    readonly property string tone: root.note.tone ?? "auto"

    component Ring: Rectangle {
        property bool on: false
        property bool hot: false
        color: "transparent"
        border.width: on ? 2 : 1
        border.color: on ? Theme.select : hot ? Theme.hoverEdge : Theme.hairline
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        Repeater {
            model: ["auto"].concat(Tags.toneNames)
            delegate: Item {
                id: dot
                required property string modelData
                width: 26
                height: 26
                Accessible.role: Accessible.RadioButton
                Accessible.name: I18n.t("tone_" + dot.modelData)
                Ring {
                    anchors.fill: parent
                    radius: 13
                    on: root.tone === dot.modelData
                    hot: tap.containsMouse
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    radius: 9
                    color: dot.modelData === "auto" ? Theme.accent : Tags.tones[dot.modelData][0]
                    Txt {
                        visible: dot.modelData === "auto"
                        anchors.centerIn: parent
                        text: "A"
                        font.pixelSize: 12
                        weight: Font.DemiBold
                        color: Theme.textOnAccent
                    }
                }
                MouseArea {
                    id: tap
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked({
                        tone: dot.modelData
                    })
                }
            }
        }
        // Any other.
        Item {
            id: strip
            width: 150
            height: 26
            readonly property real at: root.tone.charAt(0) === "h" ? Number(root.tone.slice(1)) : -1
            Accessible.role: Accessible.Slider
            Accessible.name: I18n.t("tone_custom")
            Rectangle {
                y: 8
                width: parent.width
                height: 10
                radius: Theme.ryoku ? 0 : 5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.hsla(0, 0.7, 0.62, 1) }
                    GradientStop { position: 0.167; color: Qt.hsla(0.167, 0.7, 0.62, 1) }
                    GradientStop { position: 0.333; color: Qt.hsla(0.333, 0.7, 0.62, 1) }
                    GradientStop { position: 0.5; color: Qt.hsla(0.5, 0.7, 0.62, 1) }
                    GradientStop { position: 0.667; color: Qt.hsla(0.667, 0.7, 0.62, 1) }
                    GradientStop { position: 0.833; color: Qt.hsla(0.833, 0.7, 0.62, 1) }
                    GradientStop { position: 1; color: Qt.hsla(0.999, 0.7, 0.62, 1) }
                }
            }
            CardBead {
                visible: strip.at >= 0
                x: strip.at * strip.width - width / 2
                anchors.verticalCenter: parent.verticalCenter
                lit: true
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                preventStealing: true
                function put(m) {
                    root.picked({
                        tone: "h" + Math.max(0, Math.min(0.999, m.x / width)).toFixed(3)
                    });
                }
                onPressed: m => put(m)
                onPositionChanged: m => put(m)
            }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        Repeater {
            model: Notes.papers
            delegate: Item {
                id: leaf
                required property string modelData
                width: 58
                height: 46
                Accessible.role: Accessible.RadioButton
                Accessible.name: I18n.t("paper_" + leaf.modelData)
                NoteSheet {
                    anchors.fill: parent
                    anchors.margins: 2
                    pitch: 9
                    first: 12
                    note: Object.assign({}, root.note, {
                        paper: leaf.modelData
                    })
                }
                Ring {
                    anchors.fill: parent
                    on: root.note.paper === leaf.modelData
                    hot: pick.containsMouse
                }
                MouseArea {
                    id: pick
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked({
                        paper: leaf.modelData
                    })
                }
            }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 7
        Repeater {
            model: [""].concat(TagFonts.ours.map(f => f.id))
            delegate: Item {
                id: letter
                required property string modelData
                width: 45
                height: 36
                Component.onCompleted: TagFonts.need(letter.modelData)
                Accessible.role: Accessible.RadioButton
                Accessible.name: letter.modelData === "" ? "SparkFrost" : TagFonts.label(letter.modelData)
                Ring {
                    anchors.fill: parent
                    on: (root.note.font ?? "") === letter.modelData
                    hot: take.containsMouse
                }
                Text {
                    anchors.centerIn: parent
                    text: "Aa"
                    font.family: TagFonts.family(letter.modelData)
                    font.pixelSize: Math.round(17 * TagFonts.fit(letter.modelData))
                    color: take.containsMouse ? Theme.select : Theme.text1
                }
                MouseArea {
                    id: take
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked({
                        font: letter.modelData
                    })
                }
            }
        }
    }
}
