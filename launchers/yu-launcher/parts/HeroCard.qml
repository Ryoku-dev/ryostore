import QtQuick
import Quickshell
import Quickshell.Widgets
import shell.services

// The user's image with greeting, clock and weather over a veil.
ClippingRectangle {
    id: root

    property var look
    property url image

    color: root.look.raised

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property date now: clock.date
    readonly property string greeting: now.getHours() >= 5 && now.getHours() < 12 ? root.look.t("Good morning")
        : now.getHours() >= 12 && now.getHours() < 18 ? root.look.t("Good afternoon") : root.look.t("Good evening")
    readonly property var weekdays: [root.look.t("SUN"), root.look.t("MON"), root.look.t("TUE"),
        root.look.t("WED"), root.look.t("THU"), root.look.t("FRI"), root.look.t("SAT")]

    // the shell's condition words are English
    readonly property var conditions: ({ "Clear": root.look.t("Clear"), "Cloudy": root.look.t("Cloudy"),
        "Fog": root.look.t("Fog"), "Thunder": root.look.t("Thunder"), "Snow": root.look.t("Snow"),
        "Rain": root.look.t("Rain"), "Drizzle": root.look.t("Drizzle"), "Showers": root.look.t("Showers") })

    // stands in while there is no image, or it fails to load
    Text {
        anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter; verticalCenterOffset: -40 }
        visible: photo.status !== Image.Ready
        text: root.look.galdr ? root.look.glyphs.charAt(0) : root.look.ink ? root.look.glyphs.charAt(1) : root.look.glyphs.charAt(0)
        color: root.look.alpha(root.look.text, 0.1)
        font.family: root.look.galdr ? root.look.runes : root.look.serif
        font.pixelSize: Math.min(root.width, root.height) * 0.6
    }

    Image {
        id: photo
        anchors.fill: parent
        source: root.image
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 960
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: Math.min(parent.height, 220)
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.look.alpha(root.look.surface, 0) }
            GradientStop { position: 0.75; color: root.look.alpha(root.look.surface, 0.86) }
            GradientStop { position: 1.0; color: root.look.alpha(root.look.surface, 0.97) }
        }
    }

    Column {
        anchors { left: parent.left; leftMargin: 24; bottom: parent.bottom; bottomMargin: 20 }
        spacing: 0
        Meta {
            look: root.look
            text: root.look.caps(root.greeting)
            font.pixelSize: root.look.ink ? 11 : 12
            color: root.look.galdr ? root.look.accentText : root.look.ink ? root.look.muted : root.look.text
        }
        Title {
            look: root.look
            text: Qt.formatTime(root.now, "HH:mm")
            font.pixelSize: root.look.galdr ? 58 : root.look.ink ? 52 : 46
        }
        Meta {
            look: root.look
            text: root.weekdays[root.now.getDay()] + " " + Qt.formatDate(root.now, root.look.t("MM.dd"))
            font.pixelSize: 10
        }
    }

    Column {
        anchors { right: parent.right; rightMargin: 24; bottom: parent.bottom; bottomMargin: 20 }
        visible: Weather.available
        spacing: 2
        Title {
            anchors.right: parent.right
            look: root.look
            text: Weather.temp
            font.pixelSize: root.look.galdr ? 46 : root.look.ink ? 42 : 34
        }
        Meta {
            anchors.right: parent.right
            look: root.look
            width: Math.min(implicitWidth, root.width * 0.55)
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignRight
            text: root.look.caps([root.conditions[Weather.condition] || Weather.condition, Weather.city].filter(s => s.length > 0).join(" · "))
            font.pixelSize: 10
        }
    }
}
