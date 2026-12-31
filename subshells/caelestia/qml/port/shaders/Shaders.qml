pragma Singleton

import QtQuick
import Quickshell
import "../../config"

// Upstream's Caelestia.Shaders: the wallpaper transitions and their timing (shaders.hpp).
Singleton {
    readonly property url passthrough: ""
    readonly property var chromaticBloom: ({
            url: Qt.resolvedUrl("chromatic-bloom.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var colourDistance: ({
            url: Qt.resolvedUrl("colour-distance.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: Tokens.anim.expressiveSlowEffects
        })
    readonly property var crossfade: ({
            url: Qt.resolvedUrl("crossfade.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: Tokens.anim.expressiveSlowEffects
        })
    readonly property var crosshatch: ({
            url: Qt.resolvedUrl("crosshatch.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var crosswarp: ({
            url: Qt.resolvedUrl("crosswarp.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var directional: ({
            url: Qt.resolvedUrl("directional.frag.qsb"),
            duration: Tokens.anim.durations.expressiveSlowEffects,
            easing: Tokens.anim.expressiveSlowEffects
        })
    readonly property var directionalWipe: ({
            url: Qt.resolvedUrl("directional-wipe.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var fadeColour: ({
            url: Qt.resolvedUrl("fade-colour.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var glitch: ({
            url: Qt.resolvedUrl("glitch.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var glitchDisplace: ({
            url: Qt.resolvedUrl("glitch-displace.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var heatMelt: ({
            url: Qt.resolvedUrl("heat-melt.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var inkSplash: ({
            url: Qt.resolvedUrl("ink-splash.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var inkwellDrop: ({
            url: Qt.resolvedUrl("inkwell-drop.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var iris: ({
            url: Qt.resolvedUrl("iris.frag.qsb"),
            duration: Tokens.anim.durations.normal,
            easing: Tokens.anim.emphasizedAccel
        })
    readonly property var morph: ({
            url: Qt.resolvedUrl("morph.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: Tokens.anim.expressiveSlowEffects
        })
    readonly property var parametricGlitch: ({
            url: Qt.resolvedUrl("parametric-glitch.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var perlin: ({
            url: Qt.resolvedUrl("perlin.frag.qsb"),
            duration: Tokens.anim.durations.normal,
            easing: ({ type: Easing.Linear })
        })
    readonly property var pixelate: ({
            url: Qt.resolvedUrl("pixelate.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var pixelfadeWave: ({
            url: Qt.resolvedUrl("pixelfade-wave.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var plasmaFlow: ({
            url: Qt.resolvedUrl("plasma-flow.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var polkaDotsCurtain: ({
            url: Qt.resolvedUrl("polka-dots-curtain.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var puzzleRight: ({
            url: Qt.resolvedUrl("puzzle-right.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var randomSquares: ({
            url: Qt.resolvedUrl("random-squares.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var smoke: ({
            url: Qt.resolvedUrl("smoke.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var softWarpFade: ({
            url: Qt.resolvedUrl("soft-warp-fade.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var voronoiShatter: ({
            url: Qt.resolvedUrl("voronoi-shatter.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
    readonly property var zoomBlurPull: ({
            url: Qt.resolvedUrl("zoom-blur-pull.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: ({ type: Easing.Linear })
        })
}
