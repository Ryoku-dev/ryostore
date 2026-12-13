import QtQuick
import "../Singletons"

AppPage {
    pageId: "appearance"
    function reset() {
        Flags.showGlyphs = true; Flags.musicViz = true; Flags.uiFont = "";
        Flags.topGap = 1; Flags.appGap = 1; Flags.pillOpacity = 1;
        Flags.uiScale = 1; Flags.reduceMotion = false;
    }
    AppGroup {
        title: "Pill"
        AppRow { label: "Kanji glyphs"; sub: "Small glyphs beside surface titles"; key: "appearance.glyphs"
            AppToggle { checked: Flags.showGlyphs; onToggled: v => Flags.showGlyphs = v }
        }
        AppRow { label: "Music visualizer"; key: "appearance.visualizer"
            AppToggle { checked: Flags.musicViz; onToggled: v => Flags.musicViz = v }
        }
        AppRow { label: "Font"; sub: "Installed font family; empty uses Inter"; key: "appearance.font"
            AppField { text: Flags.uiFont; placeholder: "Inter"; onAccepted: v => Flags.uiFont = v }
        }
        AppRow { label: "Pill gap"; sub: "Space above the pill"; key: "appearance.topgap"
            AppSlider { from: 0; to: 2; step: 0.1; value: Flags.topGap; onCommitted: v => Flags.topGap = v }
        }
        AppRow { label: "App gap"; sub: "Space below the pill"; key: "appearance.appgap"
            AppSlider { from: 0; to: 2; step: 0.1; value: Flags.appGap; onCommitted: v => Flags.appGap = v }
        }
        AppRow { label: "Pill opacity"; key: "appearance.opacity"
            AppSlider { from: 0.55; to: 1; step: 0.05; value: Flags.pillOpacity; onCommitted: v => Flags.pillOpacity = v }
        }
    }
    AppGroup {
        title: "Size and motion"
        AppRow { label: "Pill size"; key: "appearance.size"
            AppSeg { options: [{label:"90%",value:0.9},{label:"100%",value:1},{label:"110%",value:1.1},{label:"125%",value:1.25}]; value: Flags.uiScale; onPicked: v => Flags.uiScale = v }
        }
        AppRow { label: "Reduce motion"; key: "appearance.motion"
            AppToggle { checked: Flags.reduceMotion; onToggled: v => Flags.reduceMotion = v }
        }
    }
}
