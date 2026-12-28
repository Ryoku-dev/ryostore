import inir.modules.shared.background.edit
import inir.modules.iris.style

EditWallpaperStrip {
    density: IrisStyle.density
    thumbCorner: IrisStyle.radiusTile
    feedbackEasing: IrisStyle.feedbackEasing
    durationFor: value => IrisStyle.duration(value)
    pressScaleFor: value => IrisStyle.pressScale(value)
    palette: ({
        accent: IrisTone.solid,
        inkOnAccent: IrisTone.solidInk,
        // Its keys stand on the page beside the pictures, so they are the page's.
        onMedia: IrisTone.ink,
        onMediaFill: IrisTone.line,
        onMediaTertiary: IrisTone.ink3,
        veil: IrisTone.key,
        veilStrong: IrisTone.hover
    })
}
