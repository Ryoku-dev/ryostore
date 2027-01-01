import QtQuick
import "../common"
import "../services"
import "../bar"

// The clock on the desktop, made of the marks of the bar's own clock, in one of
// three shapes (Settings → On screen): "day", the hour over the whole day on a
// line; "dial", a round window; "plate", the dock's sister with the week. In
// the SparkFrost edition the aurora lives in it, in the colours of the theme or
// the wallpaper; in Ryoku's the sun behind an engraved sea. The hour, the
// season and the weather outside are seen in all of them (deskclock.glsl).
Item {
    id: root

    // For a picture of one sky (Settings), as in SkyClock.
    property alias mode: scene.mode
    property alias wanted: scene.wanted
    property alias code: scene.code
    property alias picture: scene.picture
    property alias want: scene.want
    property string shape: Settings.o.wgClockShape
    // Another shape comes once the one that stands has drawn back.
    property string stands: ""
    Component.onCompleted: root.stands = root.shape
    readonly property int kind: Math.max(0, ["day", "dial", "plate"].indexOf(root.stands || root.shape))
    onShapeChanged: if (root.stands !== "" && (!scene.moves || scene.roll <= 0))
        root.stands = root.shape
    // Turned off, it draws back too.
    property bool leaving: false
    // A part of its coming, as in the shader.
    function part(a, b) {
        const x = Math.max(0, Math.min(1, (scene.roll - a) / (b - a)));
        return x * x * (3 - 2 * x);
    }
    // Pixels of the screen in one of its own.
    property alias fine: scene.fine
    // It stood there already: it does not come again.
    property alias laid: scene.laid

    implicitWidth: [580, 400, 536][root.kind]
    implicitHeight: [322, 400, 266][root.kind]
    readonly property real head: root.implicitHeight
    readonly property bool ink: Theme.ryoku

    Accessible.role: Accessible.StaticText
    Accessible.name: I18n.time(scene.date) + ", " + I18n.longDate(scene.date)

    readonly property SkyClock sky: scene.sky
    SkyScene {
        id: scene
        anchors.fill: parent
        away: root.leaving || root.stands !== "" && root.stands !== root.shape
        onWithdrawn: if (!root.leaving)
            root.stands = root.shape
        place: root.kind === 0 ? Qt.resolvedUrl("../shaders/deskday.frag.qsb") : root.kind === 1 ? Qt.resolvedUrl("../shaders/deskdial.frag.qsb") : Qt.resolvedUrl("../shaders/deskplate.frag.qsb")
    }

    // ── What is written
    readonly property color bright: root.ink ? "#F6EDE1" : "#F4FAFC"
    readonly property color second: Theme.colours === "theme" ? (root.ink ? "#DCC49C" : "#DECB9E") : Qt.tint(Theme.worn.metal, "#66FFFFFF")
    readonly property var digits: {
        const all = I18n.time(scene.date).split(" ");
        return ({
                hour: all.find(p => p.includes(":")) ?? "0:00",
                tail: all.find(p => !p.includes(":")) ?? ""
            });
    }
    function clock(h) {
        const d = new Date();
        d.setHours(Math.floor(h), Math.floor((h % 1) * 60), 0, 0);
        return I18n.time(d);
    }
    readonly property bool byDay: root.sky.sunUp > 0.5
    readonly property bool told: Weather.ready || root.picture
    readonly property string degrees: Math.round(root.picture ? (Settings.o.units === "f" ? 27 : -3) : Weather.temp) + Weather.unit
    readonly property string sayAir: I18n.t(Weather.conditionKey(root.picture ? Math.max(0, root.code) : Weather.code))
    readonly property string sayIcon: root.picture ? Weather.iconFor(Math.max(0, root.code), root.byDay) : Weather.icon

    component Word: Txt {
        color: root.bright
        opacity: root.part(0.55, 0.85)
        elide: Text.ElideNone
        horizontalAlignment: Text.AlignHCenter
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 10
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.55)
    }
    // The hour, its own line's middle on `mid`; "PM" small beside it.
    component Hour: Row {
        id: hour_
        property real mid: 0
        property int big: 90
        anchors.horizontalCenter: parent.horizontalCenter
        y: hour_.mid - height / 2
        spacing: 6
        HourFigures {
            id: figures
            text: root.digits.hour
            color: root.bright
            big: Math.round(root.digits.tail !== "" ? hour_.big * 0.84 : hour_.big)
            fine: root.fine
            turns: scene.moves
            shown: scene.roll > 0.30 && !scene.away || !scene.moves
        }
        Txt {
            visible: root.digits.tail !== ""
            y: figures.height * 0.62
            opacity: root.part(0.6, 0.9)
            text: root.digits.tail
            elide: Text.ElideNone
            color: root.second
            font.pixelSize: 16
        }
    }
    component Outside: Row {
        visible: root.told
        spacing: 7
        property real most: 160
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.sayIcon
            size: 17
            color: root.bright
            opacity: root.part(0.55, 0.85)
        }
        Word {
            text: root.degrees
            font.pixelSize: 15
            weight: Font.Medium
        }
        Word {
            text: root.sayAir
            width: Math.min(implicitWidth, parent.most)
            font.pixelSize: 15
        }
    }

    Loader {
        anchors.fill: parent
        sourceComponent: [dayWords, dialWords, plateWords][root.kind]
    }
    Component {
        id: dayWords
        Item {
            Hour {
                mid: 112
                big: 106
            }
            Repeater {
                model: 5
                Word {
                    required property int index
                    readonly property bool twelve: !Settings.o.clock24
                    x: 28 + index * 131 - width / 2
                    y: 230
                    width: 56
                    opacity: root.part(0.04 + index * 0.11, 0.20 + index * 0.11)
                    text: twelve ? (index % 2 ? "6" : "12") + (index === 1 || index === 0 || index === 4 ? " AM" : " PM") : index * 6
                    font.pixelSize: 12
                    weight: Font.Medium
                }
            }
            Word {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 253
                width: 460
                text: I18n.dayMonth(scene.date)
                font.pixelSize: 19
                color: root.second
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 283
                spacing: 26
                Outside {}
                Row {
                    spacing: 7
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: root.byDay ? "sunset" : "sun"
                        size: 17
                        color: root.bright
                        opacity: root.part(0.60, 0.90)
                    }
                    Word {
                        text: root.clock(root.byDay ? root.sky.set : root.sky.rise)
                        font.pixelSize: 15
                    }
                }
            }
        }
    }
    Component {
        id: dialWords
        Item {
            Hour {
                mid: 170
                big: root.ink ? 80 : 90
            }
            Word {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 217
                width: 236
                text: I18n.dayMonth(scene.date)
                font.pixelSize: 18
                color: root.second
            }
            Outside {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 245
                most: 130
            }
        }
    }
    Component {
        id: plateWords
        Item {
            Hour {
                mid: 128
                big: 86
            }
            // The day on one side, the weather on the other.
            component Beside: Item {
                id: beside
                property string figure
                property string word
                property color hue: root.bright
                y: 88
                width: 112
                height: 60
                Word {
                    width: parent.width
                    text: beside.figure
                    font.pixelSize: 29
                    weight: Font.Light
                    color: beside.hue
                }
                Word {
                    y: 37
                    width: parent.width
                    text: beside.word
                    font.pixelSize: 14
                    color: beside.hue
                }
            }
            Beside {
                x: 42
                figure: scene.date.getDate()
                word: scene.date.toLocaleDateString(I18n.locale, "MMMM")
                hue: root.second
            }
            Beside {
                visible: root.told
                x: parent.width - 42 - width
                figure: root.degrees
                word: root.sayAir
            }
            Repeater {
                model: I18n.weekdays()
                Word {
                    required property string modelData
                    required property int index
                    x: 268 + (index - 3) * 38 - width / 2
                    y: 208
                    width: 36
                    opacity: root.part(0.32 + index * 0.05, 0.52 + index * 0.05)
                    text: modelData
                    font.pixelSize: 13
                    weight: Font.Medium
                    color: index === scene.day ? root.second : root.bright
                }
            }
        }
    }
}
