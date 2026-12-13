pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../modules/common"
import "../ryoku"

/**
 * Ryoku adapter: ii's palette bridge. Upstream reads matugen's colors.json and
 * runs switchwall.sh; here Appearance.m3colors follows Ryoku's Theme, so ii
 * wears the palette chosen in Settings (Ryoku colours or the wallpaper, light
 * or dark, contrast and tint) and recolours live with the rest of the desktop.
 * In the lock process, which has no shell.services, it reads the palette file
 * Ryoku's theme daemon writes instead. The public members stay upstream's.
 */
Singleton {
    id: root

    readonly property var theme: RyokuHost.theme
    property string filePath: RyokuHost.paletteFile
    readonly property bool lockThemeActive: false
    property var activeColorAnimations: []
    property int paletteSerial: 0

    // Ryoku role name -> ii m3colors key.
    readonly property var roleMap: ({
        surface: "m3surface",
        surfaceVariant: "m3surfaceVariant",
        surfaceContainerLowest: "m3surfaceContainerLowest",
        surfaceContainerLow: "m3surfaceContainerLow",
        surfaceContainer: "m3surfaceContainer",
        surfaceContainerHigh: "m3surfaceContainerHigh",
        surfaceContainerHighest: "m3surfaceContainerHighest",
        surfaceTint: "m3surfaceTint",
        inverseSurface: "m3inverseSurface",
        inverseOnSurface: "m3inverseOnSurface",
        primary: "m3primary",
        primaryContainer: "m3primaryContainer",
        secondary: "m3secondary",
        secondaryContainer: "m3secondaryContainer",
        tertiary: "m3tertiary",
        tertiaryContainer: "m3tertiaryContainer",
        error: "m3error",
        errorContainer: "m3errorContainer",
        outline: "m3outline",
        outlineVariant: "m3outlineVariant",
        shadow: "m3shadow",
        scrim: "m3scrim",
        onSurface: "m3onSurface",
        onSurfaceVariant: "m3onSurfaceVariant",
        onPrimary: "m3onPrimary",
        onPrimaryContainer: "m3onPrimaryContainer",
        onSecondary: "m3onSecondary",
        onSecondaryContainer: "m3onSecondaryContainer",
        onTertiary: "m3onTertiary",
        onTertiaryContainer: "m3onTertiaryContainer",
        onError: "m3onError",
        onErrorContainer: "m3onErrorContainer"
    })

    // Every role the live Theme carries, read so the binding follows each change.
    readonly property var themeRoles: {
        const t = root.theme;
        if (!t)
            return null;
        const out = { dark: t.dark };
        for (const role in root.roleMap)
            out[role] = t[role];
        return out;
    }
    onThemeRolesChanged: root.applyCurrentPalette(true)

    function reapplyTheme() {
        if (root.theme)
            root.applyCurrentPalette(false);
        else
            paletteFile.reload();
    }

    function stopColorAnimations() {
        for (const animation of activeColorAnimations) {
            animation.stop();
            animation.destroy();
        }
        activeColorAnimations = [];
    }

    function applyCurrentPalette(animated) {
        if (root.themeRoles)
            root.applyRoles(root.themeRoles, animated);
        else
            root.applyColors(paletteFile.text(), animated);
    }

    // `json`: the theme daemon's camelCase roles (colors.json), as the lock process reads them.
    function applyColors(fileContent, animated = false) {
        try {
            if (!fileContent || fileContent.trim() === "")
                return;
            const json = JSON.parse(fileContent);
            const roles = {};
            for (const role in root.roleMap)
                if (json[role] !== undefined)
                    roles[role] = json[role];
            const background = json.background ?? json.surface;
            roles.dark = background ? Qt.color(background).hslLightness < 0.5 : true;
            root.applyRoles(roles, animated);
        } catch (e) {
            console.warn("[MaterialThemeLoader] Error parsing Ryoku's palette:", e);
        }
    }

    function applyRoles(roles, animated) {
        const m3 = Appearance.m3colors;
        root.stopColorAnimations();
        const animate = animated && !Appearance.reducedMotion;
        const animations = [];
        const set = (key, value) => {
            if (value === undefined || value === null || m3[key] === undefined)
                return;
            if (animate && m3[key] != value) {
                animations.push(Appearance.animation.elementMoveFast.colorAnimation.createObject(root, {
                    target: m3, property: key, from: m3[key], to: value
                }));
            } else {
                m3[key] = value;
            }
        };
        for (const role in root.roleMap)
            set(root.roleMap[role], roles[role]);
        // Roles ii draws with that Ryoku's palette has no name for.
        set("m3background", roles.surface);
        set("m3onBackground", roles.onSurface);
        set("m3surfaceDim", roles.surfaceContainerLowest);
        set("m3surfaceBright", roles.surfaceContainerHighest);
        set("m3inversePrimary", roles.primaryContainer);
        set("m3primaryFixed", roles.primaryContainer);
        set("m3primaryFixedDim", roles.primary);
        set("m3onPrimaryFixed", roles.onPrimaryContainer);
        set("m3onPrimaryFixedVariant", roles.onPrimaryContainer);
        set("m3secondaryFixed", roles.secondaryContainer);
        set("m3secondaryFixedDim", roles.secondary);
        set("m3onSecondaryFixed", roles.onSecondaryContainer);
        set("m3onSecondaryFixedVariant", roles.onSecondaryContainer);
        set("m3tertiaryFixed", roles.tertiaryContainer);
        set("m3tertiaryFixedDim", roles.tertiary);
        set("m3onTertiaryFixed", roles.onTertiaryContainer);
        set("m3onTertiaryFixedVariant", roles.onTertiaryContainer);
        activeColorAnimations = animations;
        for (const animation of animations)
            animation.start();
        if (typeof roles.dark === "boolean")
            m3.darkmode = roles.dark;
        root.paletteSerial++;
    }

    function updateDarkMode(json) {
        if (typeof json.darkmode === "boolean")
            Appearance.m3colors.darkmode = json.darkmode;
    }

    function resetFilePathNextTime() {
    }

    // Light and dark belong to the user's Settings, not to the subshell.
    function toggleLightDark() {
        RyokuHost.route(["hub", "open", "style"]);
    }

    FileView {
        id: paletteFile
        path: root.theme ? "" : root.filePath
        watchChanges: !root.theme
        onFileChanged: this.reload()
        onLoaded: root.applyCurrentPalette(false)
    }

    Component.onCompleted: root.applyCurrentPalette(false)
}
