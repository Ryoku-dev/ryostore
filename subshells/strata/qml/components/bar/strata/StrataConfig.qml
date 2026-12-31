import QtQuick
import Quickshell
import Quickshell.Io

// Lean Strata 3.2 preferences persisted to ~/.config/ryoku/strata.json.
Item {
    id: cfg
    visible: false

    // Logo configuration
    property string logoPreset: "strata"
    property string customLogoPath: ""
    property string customLogoSymbol: "λ"
    property bool customLogoCircular: false
    property int logoSize: 22
    property string logoLeftAction: "launcher"
    property string logoRightAction: "settings"

    // Appearance & Palettes ("live" = Ryoku Live wallpaper sync)
    property string colorPalette: "live"
    property string surfaceStyle: "auto"
    property bool floating: true
    property real glassOpacity: 0.78

    // Rail Position & Modules
    property string barEdge: "left" // "left" | "right" | "top" | "bottom"
    property bool autoHide: false
    property bool autoRetract: true
    property string workspaceStyle: "padded" // "padded" | "plain" | "kanji" | "roman" | "dots"
    property string quickControlStyle: "disc" // "disc" | "cards"
    property bool showSeconds: false
    property bool showWindowTab: true
    property bool showMediaTab: true
    property bool showMediaPeek: true
    property bool showStageClock: false
    property string stageClockCorner: "bottom-right" // "bottom-right" | "top-right" | "bottom-left" | "top-left"

    readonly property string configPath: Quickshell.env("HOME") + "/.config/ryoku/strata.json"

    FileView {
        id: store
        path: cfg.configPath
        blockLoading: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const raw = text();
                if (!raw || !raw.trim()) return;
                const d = JSON.parse(raw);
                if (typeof d.logoPreset === "string" && ["strata", "ryoku", "arch", "cachyos", "nixos", "void", "custom_image", "custom_symbol"].indexOf(d.logoPreset) >= 0)
                    cfg.logoPreset = d.logoPreset;
                if (typeof d.customLogoPath === "string") cfg.customLogoPath = d.customLogoPath;
                if (typeof d.customLogoSymbol === "string" && d.customLogoSymbol.length > 0) cfg.customLogoSymbol = d.customLogoSymbol;
                if (typeof d.customLogoCircular === "boolean") cfg.customLogoCircular = d.customLogoCircular;
                if (typeof d.logoSize === "number") cfg.logoSize = Math.max(16, Math.min(28, Math.round(d.logoSize)));
                if (typeof d.logoLeftAction === "string" && ["launcher", "overview", "settings"].indexOf(d.logoLeftAction) >= 0)
                    cfg.logoLeftAction = d.logoLeftAction;
                if (typeof d.logoRightAction === "string" && ["launcher", "overview", "settings"].indexOf(d.logoRightAction) >= 0)
                    cfg.logoRightAction = d.logoRightAction;
                if (typeof d.colorPalette === "string" && ["live", "glacier", "obsidian", "botanical", "amber", "sakura", "alabaster"].indexOf(d.colorPalette) >= 0)
                    cfg.colorPalette = d.colorPalette;
                if (typeof d.surfaceStyle === "string" && ["auto", "glass", "lithic", "material", "adwaita", "fluent"].indexOf(d.surfaceStyle) >= 0)
                    cfg.surfaceStyle = d.surfaceStyle;
                if (typeof d.floating === "boolean") cfg.floating = d.floating;
                if (typeof d.glassOpacity === "number") cfg.glassOpacity = Math.max(0.45, Math.min(0.98, d.glassOpacity));
                if (typeof d.barEdge === "string" && ["left", "right", "top", "bottom"].indexOf(d.barEdge) >= 0)
                    cfg.barEdge = d.barEdge;
                if (typeof d.autoHide === "boolean") cfg.autoHide = d.autoHide;
                if (typeof d.autoRetract === "boolean") cfg.autoRetract = d.autoRetract;
                if (typeof d.workspaceStyle === "string" && ["padded", "plain", "kanji", "roman", "dots"].indexOf(d.workspaceStyle) >= 0)
                    cfg.workspaceStyle = d.workspaceStyle;
                if (typeof d.quickControlStyle === "string" && ["disc", "cards"].indexOf(d.quickControlStyle) >= 0)
                    cfg.quickControlStyle = d.quickControlStyle;
                if (typeof d.showSeconds === "boolean") cfg.showSeconds = d.showSeconds;
                if (typeof d.showWindowTab === "boolean") cfg.showWindowTab = d.showWindowTab;
                if (typeof d.showMediaTab === "boolean") cfg.showMediaTab = d.showMediaTab;
                if (typeof d.showMediaPeek === "boolean") cfg.showMediaPeek = d.showMediaPeek;
                if (typeof d.showStageClock === "boolean") cfg.showStageClock = d.showStageClock;
                if (typeof d.stageClockCorner === "string" && ["bottom-right", "top-right", "bottom-left", "top-left"].indexOf(d.stageClockCorner) >= 0)
                    cfg.stageClockCorner = d.stageClockCorner;
            } catch (e) {}
        }
    }

    function resetDefaults() {
        logoPreset = "strata";
        customLogoPath = "";
        customLogoSymbol = "λ";
        customLogoCircular = false;
        logoSize = 22;
        logoLeftAction = "launcher";
        logoRightAction = "settings";
        colorPalette = "live";
        surfaceStyle = "auto";
        floating = true;
        glassOpacity = 0.78;
        barEdge = "left";
        autoHide = false;
        autoRetract = true;
        workspaceStyle = "padded";
        quickControlStyle = "disc";
        showSeconds = false;
        showWindowTab = true;
        showMediaTab = true;
        showMediaPeek = true;
        showStageClock = false;
        stageClockCorner = "bottom-right";
        save();
    }

    function save() {
        const payload = JSON.stringify({
            logoPreset: cfg.logoPreset,
            customLogoPath: cfg.customLogoPath,
            customLogoSymbol: cfg.customLogoSymbol,
            customLogoCircular: cfg.customLogoCircular,
            logoSize: cfg.logoSize,
            logoLeftAction: cfg.logoLeftAction,
            logoRightAction: cfg.logoRightAction,
            colorPalette: cfg.colorPalette,
            surfaceStyle: cfg.surfaceStyle,
            floating: cfg.floating,
            glassOpacity: Number(cfg.glassOpacity.toFixed(2)),
            barEdge: cfg.barEdge,
            autoHide: cfg.autoHide,
            autoRetract: cfg.autoRetract,
            workspaceStyle: cfg.workspaceStyle,
            quickControlStyle: cfg.quickControlStyle,
            showSeconds: cfg.showSeconds,
            showWindowTab: cfg.showWindowTab,
            showMediaTab: cfg.showMediaTab,
            showMediaPeek: cfg.showMediaPeek,
            showStageClock: cfg.showStageClock,
            stageClockCorner: cfg.stageClockCorner
        }, null, 2) + "\n";
        store.setText(payload);
    }
}
