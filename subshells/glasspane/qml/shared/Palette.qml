import QtQuick
import shell.services as R
QtObject {
    property string appearance: "light"
    property string accentChoice: "blue"
    property bool translucent: true
    property bool frosted: true
    property real tintStrength: 0.65
    readonly property bool dark: appearance === "dark" || (appearance === "system" && R.Theme.dark)
    readonly property real tint: frosted ? Math.max(0,Math.min(1,tintStrength)) : 0
    readonly property color panel: dark ? "#262626" : "#f3f3f3"
    readonly property color bar: dark ? Qt.rgba(0.125-tint*0.009,0.125+tint*0.012,0.125+tint*0.027,translucent ? 0.96 : 1) : Qt.rgba(0.945-tint*0.025,0.945-tint*0.009,0.945+tint*0.019,translucent ? 0.96 : 1)
    readonly property color footer: dark ? "#202020" : "#eaeaea"
    readonly property color ink: dark ? "#f5f5f5" : "#1b1b1b"
    readonly property color muted: dark ? "#b5b5b5" : "#616161"
    readonly property color border: dark ? "#3b3b3b" : "#dedede"
    readonly property color hover: dark ? "#373737" : "#e7e7e7"
    readonly property color selected: dark ? "#393939" : "#e1e1e1"
    readonly property color field: dark ? "#2d2d2d" : "#fbfbfb"
    readonly property color sliderTrack: dark ? "#696969" : "#b5b5b5"
    readonly property color accent: accentChoice === "system" ? R.Theme.primary : dark ? "#60cdff" : "#0067c0"
    readonly property color accentText: dark ? "#102030" : "#ffffff"
    readonly property string font: "Noto Sans"
}
