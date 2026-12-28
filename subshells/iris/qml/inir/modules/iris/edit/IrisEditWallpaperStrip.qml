import inir.modules.shared.background.edit
import inir.modules.iris.style

EditWallpaperStrip {
    density: IrisStyle.density
    thumbCorner: IrisStyle.radiusChip
    feedbackEasing: IrisStyle.feedbackEasing
    durationFor: value => IrisStyle.duration(value)
    pressScaleFor: value => IrisStyle.pressScale(value)
    palette: ({
        accent: IrisStyle.accent,
        inkOnAccent: IrisStyle.inkOnAccent,
        onMedia: IrisStyle.onMedia,
        onMediaFill: IrisStyle.onMediaFill,
        onMediaTertiary: IrisStyle.onMediaTertiary,
        veil: IrisStyle.veil,
        veilStrong: IrisStyle.veilStrong
    })
}
