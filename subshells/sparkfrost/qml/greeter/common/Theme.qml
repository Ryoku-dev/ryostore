pragma Singleton

import QtQuick

// The part of common/Theme.qml that the lock screen's face asks for, with the
// colours written down when the theme was made (Look.qml).
QtObject {
    id: root

    property bool night: true
    readonly property bool light: false
    readonly property bool ryoku: Look.edition === "ryoku"
    readonly property var c: Look.colours
    readonly property color accent: root.c.accent
    readonly property color rawAccent: root.c.raw
    readonly property color deepest: root.c.deepest
    readonly property color gold: root.c.gold
    readonly property color select: root.c.select
    readonly property color khaki: root.c.khaki
    readonly property color text1: root.c.text1
    readonly property color text2: root.c.text2
    readonly property color text3: root.c.text3
    readonly property color warning: "#fbb315"
    readonly property color critical: "#E83848"
    readonly property vector4d shift: Qt.vector4d(Look.shift[0], Look.shift[1], Look.shift[2], Look.shift[3])
    readonly property real zoom: Look.zoom

    readonly property bool live: true
    readonly property int t100: 100
    readonly property int t200: 200
    readonly property int t300: 300
    readonly property int t500: 500

    readonly property var fonts: Qt.fontFamilies()
    readonly property bool cjk: root.fonts.some(f => /CJK|Noto S(ans|erif) JP|Source Han|IPA|Takao|VL ?Gothic|Sawarabi|M ?PLUS|WenQuanYi|Droid Sans (Japanese|Fallback)/i.test(f))
    readonly property string sans: [Look.font, root.ryoku && Look.lang !== "ja" ? "Geologica" : "", "Noto Sans", "Inter"].find(f => f !== "" && root.fonts.includes(f)) ?? ""
    readonly property string mono: root.sans
    readonly property bool evenFigures: true
    readonly property int fsSmall: 12
    readonly property int fsBody: 14

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
}
