pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.shared.lock
import inir.modules.iris.preview.parts

// The Settings miniature, lock-style editor and greeter draw the very same
// scene. Lay it out in desktop pixels before scaling into the Settings slot.
PreviewScene {
    id: login
    readonly property real naturalWidth: Math.round(560 * login.d)
    readonly property real naturalHeight: Math.round(315 * login.d)
    narrowest: Math.round(320 * login.d)
    lowest: Math.round(170 * login.d)
    readonly property string chosen: String(login.opt("lock.loginScreen","auto"))
    readonly property string screen: chosen === "auto" ? "iris" : chosen
    readonly property string style: String(login.opt("lock.loginStyle","lens"))

    LoginStage {
        anchors.centerIn: parent
        width: 1440
        height: Math.round(width * login.height / Math.max(1,login.width))
        scale: login.width / width
        look: login.screen
        style: login.style
        miniature: true
        draft: {
            const designs = login.opt("lock.loginDesigns",{}) ?? ({})
            if (look !== "iris") return designs[look] ?? ({})
            const scoped = ["cover","frame","lens"].some(id => designs["iris:"+id] !== undefined)
            return scoped ? designs["iris:"+style] ?? ({}) : designs.iris ?? ({})
        }
    }

    Caption {
        glyph: login.screen === "ansi" ? "terminal" : login.screen === "nihil" ? "schedule" : login.screen === "classic" ? "lock_clock" : login.screen === "waffle" ? "grid_view"
            : login.style === "cover" ? "wallpaper" : login.style === "frame" ? "frame_inspect" : "blur_on"
        text: login.screen === "ansi" ? "ANSi" : login.screen === "nihil" ? "NiHiL" : login.screen === "classic" ? Translation.tr("Classic: the clock, then your password")
            : login.screen === "waffle" ? Translation.tr("Waffle: the clock, then your face and password")
            : login.style === "cover" ? Translation.tr("Cover: your picture, sharp")
            : login.style === "frame" ? Translation.tr("Frame: your picture, hung in a mat")
            : Translation.tr("Lens: the time cut out of your picture")
    }
}
