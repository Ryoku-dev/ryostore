# Shima's settings on Ryoku

Generated from `settings-map.json` by `tests/test_settings_map.py --write-doc`; do not edit.

## Shared: one value, changed from either side (70 rows)

| Option | What it does | Ryoku setting | Page |
| --- | --- | --- | --- |
| `ansi.dock.edge` | Edge | `dock.edge` | dock |
| `ansi.notifications.pictures` | Pictures | `notifications.show_images` | notifications |
| `appearance.iconTheme` | Icons | `hub:icon-theme` | fonts-icons |
| `appearance.typography.mainFont` | Main font | `fontFamily` | fonts-icons |
| `appearance.typography.monospaceFont` | Monospace font | `terminalFontFamily` | fonts-icons |
| `apps.pinned` | IDs of pinned entries | `state:dock.pinned` | dock |
| `battery.critical` | Critical battery | `batteryAlerts.criticalPercent` | power |
| `battery.low` | Low battery | `batteryAlerts.warningPercent` | power |
| `idle.lockTimeout` | Lock after | `hub:idle.ac.lockSec` | power |
| `idle.onBattery.lockTimeout` | On battery, lock after | `hub:idle.battery.lockSec` | power |
| `idle.onBattery.screenOffTimeout` | On battery, screen off after | `hub:idle.battery.screenOffSec` | power |
| `idle.onBattery.suspendTimeout` | On battery, suspend after | `hub:idle.battery.suspendSec` | power |
| `idle.screenOffTimeout` | Turn the screen off after | `hub:idle.ac.screenOffSec` | power |
| `idle.suspendTimeout` | Suspend after | `hub:idle.ac.suspendSec` | power |
| `iris.dock.autoHide` | Automatically hide | `dock.autohide` | dock |
| `iris.dock.badges` | Notification badges | `dock.shima.badges` | dock |
| `iris.dock.iconSize` | Icon size | `dock.size` | dock |
| `iris.dock.launcher` | Applications button | `dock.shima.launcher` | dock |
| `iris.dock.magnification` | Magnify on hover | `dock.magnify` | dock |
| `iris.dock.magnifySize` | Magnification | `dock.shima.magnifySize` | dock |
| `iris.dock.material` | Material | `dock.shima.material` | dock |
| `iris.dock.notch` | Dock notch | `dock.shima.notch` | dock |
| `iris.dock.position` | Screen edge | `dock.edge` | dock |
| `iris.dock.reserveSpace` | Reserve space for windows | `dock.shima.reserveSpace` | dock |
| `iris.dock.revealOnEmpty` | Stay visible on empty workspaces | `dock.shima.revealOnEmpty` | dock |
| `iris.dock.shape` | Dock shape | `dock.shima.shape` | dock |
| `language.ui` | Language | `language` | time-language |
| `light.night.automatic` | On a schedule | `daemon:nightlight.schedule` | displays |
| `light.night.colorTemperature` | Warmth | `daemon:nightlight.temperature` | displays |
| `light.night.enabled` | Night Light now | `daemon:nightlight.on` | displays |
| `light.night.from` | From | `daemon:nightlight.startAt` | displays |
| `light.night.to` | Until | `daemon:nightlight.stopAt` | displays |
| `material.dock.iconSize` | Icon size | `dock.size` | dock |
| `material.dock.pinnedOnStartup` | Pinned on startup | `dock.autohide` | dock |
| `material.dock.position` | Dock position | `dock.edge` | dock |
| `material.sidebar.widgets.worldClock_settings.use24Hour` | Use24 hour | `general.clock_format_24_h` | time-language |
| `nihil.dock.iconSize` | Icon size | `dock.size` | dock |
| `nihil.dock.position` | Position | `dock.edge` | dock |
| `notifications.screenList` | Notification popups | `notifications.screen` | notifications |
| `notifications.silent` | Do Not Disturb | `state:flags.dnd` | notifications |
| `performance.compositorBlur` | Compositor blur | `theme.effects.glass` | window-style |
| `performance.reduceAnimations` | Reduce motion | `theme.motion.reduce` | animations |
| `regionSelector.savePath` | Save screenshots to | `file:ryoshot.saveDir` | screen-capture |
| `screenRecord.accelerationMode` | Acceleration | `daemon:record.encoder` | screen-capture |
| `screenRecord.audioBitrateKbps` | Audio bitrate | `daemon:record.audioBitrate` | screen-capture |
| `screenRecord.audioCodec` | Audio codec | `daemon:record.audioCodec` | screen-capture |
| `screenRecord.bitrateMode` | Bitrate mode | `daemon:record.bitrateMode` | screen-capture |
| `screenRecord.fps` | Frame rate | `daemon:record.fps` | screen-capture |
| `screenRecord.frameRateMode` | Frame rate mode | `daemon:record.framerateMode` | screen-capture |
| `screenRecord.savePath` | Save to | `daemon:record.directory` | screen-capture |
| `screenRecord.videoBitrateKbps` | Video bitrate | `daemon:record.bitrate` | screen-capture |
| `screenRecord.videoCodec` | Video codec | `daemon:record.codec` | screen-capture |
| `screenRecord.videoQuality` | Quality | `daemon:record.quality` | screen-capture |
| `sounds.battery` | Warning sounds | `sounds.events.battery-low.enabled` | sounds |
| `sounds.events.batteryFull` | Battery full | `sounds.events.battery-full.file` | sounds |
| `sounds.events.batteryLow` | Battery low | `sounds.events.battery-low.file` | sounds |
| `sounds.events.deviceAdded` | Device added | `sounds.events.device-added.file` | sounds |
| `sounds.events.deviceRemoved` | Device removed | `sounds.events.device-removed.file` | sounds |
| `sounds.events.notification` | Notification | `sounds.events.notification.file` | sounds |
| `sounds.events.notificationCritical` | Notification critical | `sounds.events.notification-critical.file` | sounds |
| `sounds.events.powerPlug` | Power plug | `sounds.events.power-plug.file` | sounds |
| `sounds.events.powerUnplug` | Power unplug | `sounds.events.power-unplug.file` | sounds |
| `sounds.events.screenshot` | Screenshot | `sounds.events.shutter.file` | sounds |
| `sounds.events.volume` | Volume | `sounds.events.volume-change.file` | sounds |
| `sounds.notifications` | Play a sound | `sounds.events.notification.enabled` | sounds |
| `sounds.volume` | Alert volume | `sounds.volume` | sounds |
| `time.format` | Clock | `general.clock_format_24_h` | time-language |
| `wallpapers.directory` | Wallpapers folder | `file:ryogami.library` | wallpaper-colours |
| `weather.city` | Place | `weatherLocation` | time-language |
| `weather.useUSCS` | Fahrenheit | `weatherUnit` | time-language |

## Ryoku's: Shima's Settings opens the page (220 rows)

| Option | What it does | Ryoku setting | Page |
| --- | --- | --- | --- |
| `ansi.lock.**` | Ryoku keeps the lock screen; ANSi's lock is not ported |  | lock-screen |
| `appearance.customTheme.darkmode` | Darkmode. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3background` | M3background. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3error` | M3error. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3errorContainer` | M3error container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3inverseOnSurface` | M3inverse on surface. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3inversePrimary` | M3inverse primary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3inverseSurface` | M3inverse surface. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onBackground` | M3on background. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onError` | M3on error. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onErrorContainer` | M3on error container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onPrimary` | M3on primary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onPrimaryContainer` | M3on primary container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onPrimaryFixed` | M3on primary fixed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onPrimaryFixedVariant` | M3on primary fixed variant. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSecondary` | M3on secondary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSecondaryContainer` | M3on secondary container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSecondaryFixed` | M3on secondary fixed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSecondaryFixedVariant` | M3on secondary fixed variant. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSuccess` | M3on success. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSuccessContainer` | M3on success container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSurface` | M3on surface. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onSurfaceVariant` | M3on surface variant. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onTertiary` | M3on tertiary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onTertiaryContainer` | M3on tertiary container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onTertiaryFixed` | M3on tertiary fixed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3onTertiaryFixedVariant` | M3on tertiary fixed variant. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3outline` | M3outline. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3outlineVariant` | M3outline variant. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3primary` | M3primary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3primaryContainer` | M3primary container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3primaryFixed` | M3primary fixed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3primaryFixedDim` | M3primary fixed dim. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3scrim` | M3scrim. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3secondary` | M3secondary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3secondaryContainer` | M3secondary container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3secondaryFixed` | M3secondary fixed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3secondaryFixedDim` | M3secondary fixed dim. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3shadow` | M3shadow. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3success` | M3success. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3successContainer` | M3success container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surface` | M3surface. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceBright` | M3surface bright. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceContainer` | M3surface container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceContainerHigh` | M3surface container high. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceContainerHighest` | M3surface container highest. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceContainerLow` | M3surface container low. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceContainerLowest` | M3surface container lowest. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceDim` | M3surface dim. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceTint` | M3surface tint. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3surfaceVariant` | M3surface variant. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3tertiary` | M3tertiary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3tertiaryContainer` | M3tertiary container. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3tertiaryFixed` | M3tertiary fixed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.customTheme.m3tertiaryFixedDim` | M3tertiary fixed dim. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.palette.accentColor` | Seed color hex for scheme variant (e.g. "#ab1234"), empty = use theme primary. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.palette.type` | Palette type. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.autoDarkLightMode` | Light or dark from the wallpaper. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.colorStrength` | Color strength. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.colorsOnlyMode` | Colors only mode. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableAppsAndShell` | GTK and KDE apps. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableCava` | Cava. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableChrome` | Chrome and Chromium. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableClaudeCode` | Claude Code. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableFirefox` | Firefox. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableLimusic` | LiMusic. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableNeovim` | Neovim. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableOpenCode` | OpenCode. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enablePearDesktop` | YouTube Music (Pear Desktop). Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableQtApps` | Qt apps. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableSpicetify` | Spotify (Spicetify). Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableSteam` | Steam. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableTerminal` | Terminals. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableVSCode` | VS Code. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableVesktop` | Discord (Vesktop). Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.enableZed` | Zed. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.previewSourcePath` | Preview source path. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.spicetifyTheme` | Spotify theme. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalColorAdjustments.backgroundBrightness` | Terminal background. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalColorAdjustments.brightness` | Terminal brightness. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalColorAdjustments.harmony` | Lean toward the accent. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalColorAdjustments.saturation` | Terminal colour. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalGenerationProps.forceDarkMode` | Terminals always dark. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalGenerationProps.harmonizeThreshold` | Hues that lean. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalGenerationProps.harmony` | Harmony. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminalGenerationProps.termFgBoost` | Brighter terminal text. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.alacritty` | Alacritty. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.btop` | Btop. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.foot` | Foot. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.ghostty` | Ghostty. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.kitty` | Kitty. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.konsole` | Konsole. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.lazygit` | Lazygit. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.omp` | Omp. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.starship` | Starship. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.wezterm` | Wezterm. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.terminals.yazi` | Yazi. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.useBackdropForColors` | Use backdrop for colors. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.aide` | Aide. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.antigravity` | Antigravity. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.code` | Official VSCode. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.codeInsiders` | Code - Insiders. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.codeOss` | Code - OSS. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.codium` | VSCodium (FOSS). Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.cursor` | Cursor AI. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.melty` | Melty. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.pearai` | PearAI. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.positron` | Positron. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.qoder` | Qoder. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.voidEditor` | Void. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.windsurf` | Windsurf AI. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `appearance.wallpaperTheming.vscodeEditors.windsurfNext` | Windsurf - Next. Ryoku makes the palette and themes the apps |  | wallpaper-colours |
| `apps.bluetooth` | Bluetooth. Ryoku has the Bluetooth page |  | bluetooth |
| `apps.browser` | Used by launcher-backed browser shortcuts. Ryoku's default apps |  | default-apps |
| `apps.manageUser` | User account management. Ryoku has the Users page |  | users |
| `apps.network` | Network. Ryoku has the network page |  | wifi |
| `apps.networkEthernet` | Network ethernet. Ryoku has the Ethernet page |  | ethernet |
| `apps.terminal` | Terminal. Ryoku's default apps | `file:desktop.terminal` | default-apps |
| `apps.update` | Update command. Ryoku runs updates |  | updates |
| `background.backdrop.auroraOverlayOpacity` | Aurora overlay opacity. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.blurRadius` | Blur. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.contrast` | Contrast. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.dim` | Dim. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.enable` | Wallpaper behind the overview. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.enableAnimatedBlur` | Enable blur for animated wallpapers (video/gif) - has performance impact. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.enableAnimation` | Animate in the overview. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.fillMode` | legacy persisted key; backdrop rendering always covers the output. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.hideWallpaper` | Only the backdrop on the desktop. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.saturation` | Saturation. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.thumbnailPath` | Thumbnail for animated wallpapers (video/gif). Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.useAuroraStyle` | Use aurora style. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.useMainWallpaper` | Same wallpaper as the desktop. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.vignetteEnabled` | Backdrop vignette. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.vignetteIntensity` | Vignette intensity. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.vignetteRadius` | Vignette radius. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backdrop.wallpaperPath` | Wallpaper path. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backend.awww.simpleStep` | Dissolve step. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backend.awww.spatialStep` | Sweep step. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backend.awww.transitionFps` | Frames per second. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backend.provider` | Renderer. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backend.web.interactive` | Takes clicks and keys. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.backend.web.source` | Web page. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.effects.blurRadius` | Blur. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.effects.dim` | Always dim. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.effects.dynamicDim` | Dim with windows open. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.effects.enableAnimatedBlur` | Blur live wallpapers too. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.effects.enableBlur` | Blur the wallpaper. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.effects.thumbnailBlurStrength` | Thumbnail blur strength. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.enableAnimation` | Animate on the desktop. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.fillMode` | Scaling. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.hideUpscaleNotification` | Small wallpaper notice. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.hideWhenFullscreen` | Hide when fullscreen. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.multiMonitor.enable` | A wallpaper per screen. Ryogami draws the wallpaper | `file:ryogami.perScreen` | wallpaper-colours |
| `background.pan.x` | Focal point offset X (-1.0 to 1.0, stored as fraction; -1 = full left, +1 = full right). Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.pan.y` | Focal point offset Y (-1.0 to 1.0; -1 = top, +1 = bottom). Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.pan.zoom` | Extra zoom on top of fill-crop (1.0 = standard fill, 2.0 = 2× zoom, max 3.0). Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.autoVertical` | Auto vertical. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.axis` | Axis. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.enable` | Parallax. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.enableSidebar` | Enable sidebar. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.enableWorkspace` | Enable workspace. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.panelShift` | Panel shift. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.pauseDuringTransitions` | Pause during transitions. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.transitionSettleMs` | Transition settle ms. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.vertical` | Vertical. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.widgetDepth` | Widget depth. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.widgetsFactor` | Widgets factor. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.workspaceShift` | Workspace shift. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.workspaceZoom` | Relative to wallpaper size, with headroom applied internally. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.parallax.zoom` | Zoom. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.pauseAnimationOnBattery` | Pause on battery. When live wallpapers pause is Ryoku's setting |  | performance |
| `background.thumbnailPath` | Thumbnail path. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.transition.bezier` | Bezier. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.transition.direction` | From. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.transition.duration` | Duration. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.transition.enable` | Animate the change. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.transition.factoryLook` | Factory look. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.transition.type` | Style. Ryogami draws the wallpaper |  | wallpaper-colours |
| `background.videoPause` | Pause. When live wallpapers pause is Ryoku's setting |  | performance |
| `background.wallpaperPath` | Wallpaper path. Ryogami draws the wallpaper | `state:session.wallpaper` | wallpaper-colours |
| `background.wallpapersByMonitor` | Wallpapers by monitor. Ryogami draws the wallpaper | `file:ryogami.screens` | wallpaper-colours |
| `battery.chargeLimit.enable` | Limit charging. The charge limit needs Ryoku's privileged helper |  | power |
| `battery.chargeLimit.threshold` | Stop at. The charge limit needs Ryoku's privileged helper |  | power |
| `compositor.autoExpandSingleTilingWindow` | Auto expand single tiling window. Window behaviour is Ryoku's |  | window-behaviour |
| `display.limitedRange` | Limited range. Displays are Ryoku's |  | displays |
| `display.primaryMonitor` | Main screen. Displays are Ryoku's |  | displays |
| `hotspot.band` | Band. The hotspot is set on Ryoku's Wi-Fi page | `nm:hotspot.band` | wifi |
| `hotspot.password` | Password. The hotspot is set on Ryoku's Wi-Fi page | `nm:hotspot.password` | wifi |
| `hotspot.ssid` | Network name. The hotspot is set on Ryoku's Wi-Fi page | `nm:hotspot.ssid` | wifi |
| `idle.lockBeforeSleep` | Lock before sleeping. Ryoku's idle policy and lock decide this |  | power |
| `iris.lock.**` | Ryoku keeps the lock screen; iRiS's lock is not ported |  | lock-screen |
| `iris.looks.lock` | Lock screen. Ryoku keeps the lock screen |  | lock-screen |
| `iris.modules.lock` | Lock. Ryoku keeps the lock screen |  | lock-screen |
| `lock.enableAnimation` | Play live wallpapers. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.loginDesigns` | explicitly applied greeter layouts. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.loginDrafts` | private preview drafts, not exported. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.loginPresets` | named login layouts. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.loginScreen` | Login screen. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.loginStyle` | Login style. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.security.requirePasswordToPower` | Require password to power. Ryoku keeps the lock and login screens |  | lock-screen |
| `lock.security.unlockKeyring` | Unlock the keyring. The keyring is set in Sign-in & security |  | sign-in |
| `material.lock.**` | Ryoku keeps the lock screen; Material's lock is not ported |  | lock-screen |
| `modules.lock` | Lock. Ryoku keeps the lock screen |  | lock-screen |
| `nihil.lock.**` | Ryoku keeps the lock screen; NiHiL's lock is not ported |  | lock-screen |
| `performance.lowPower` | Low power. Low power mode covers the compositor too | `state:perf.lowPower` | performance |
| `powerProfiles.preferredProfile` | "power-saver" \| "balanced" \| "performance". Ryoku keeps the power profile across restarts |  | power |
| `powerProfiles.restoreOnStart` | Keep the power profile after a restart. Ryoku keeps the power profile across restarts |  | power |
| `shellUpdates.checkIntervalMinutes` | Check every. Ryoku checks for and runs updates |  | updates |
| `shellUpdates.openTerminalOnUpdate` | Update in a terminal. Ryoku checks for and runs updates |  | updates |
| `updates.checkInterval` | Look for packages every. Ryoku's automatic update checks |  | updates |
| `waffles.background.backdrop.hideWallpaper` | Hide wallpaper. Ryogami draws the wallpaper |  | wallpaper-colours |
| `waffles.background.backdrop.useMainWallpaper` | Use main wallpaper. Ryogami draws the wallpaper |  | wallpaper-colours |
| `waffles.background.backdrop.wallpaperPath` | Wallpaper path. Ryogami draws the wallpaper |  | wallpaper-colours |
| `waffles.background.useMainWallpaper` | Use main wallpaper. Ryogami draws the wallpaper |  | wallpaper-colours |
| `waffles.background.wallpaperPath` | Empty = use main wallpaper. Ryogami draws the wallpaper |  | wallpaper-colours |
| `waffles.lock.**` | Ryoku keeps the lock screen; Waffle's lock is not ported |  | lock-screen |
| `weather.enableGPS` | Use GPS when there is one. Ryoku's location setting is a place name or the network address |  | time-language |
| `weather.fetchInterval` | Check every. Ryoku's weather service decides how often it fetches |  | time-language |
| `weather.manualLat` | Latitude. Ryoku's location setting is a place name or the network address |  | time-language |
| `weather.manualLon` | Longitude. Ryoku's location setting is a place name or the network address |  | time-language |

## No meaning here (50 rows)

| Option | What it does | Ryoku setting | Page |
| --- | --- | --- | --- |
| `appearance.colorInvert` | Rotate all m3 colors 180° (complementary palette). Shell-only, does not affect external apps.. No reader; the palette is Ryoku's |  |  |
| `appearance.dockIconTheme` | Dock icon theme (overrides system for dock only). No reader: Ryoku has one icon theme |  |  |
| `appearance.palette.harmony` | accent = secondary and tertiary stay beside the accent's hue; scheme = as generated. Ryoku makes the palette; nothing reads it here |  |  |
| `appearance.palette.swapAccents` | Swap accent colours. Ryoku keeps its roles as they are, so upstream's accent trade is off |  |  |
| `appearance.shellScale` | Legacy compatibility key. Launcher keeps QT_SCALE_FACTOR=1; use appearance.typography.sizeScale.. Upstream's legacy key; Ryoku scales the shell |  |  |
| `appearance.typography.syncWithSystem` | The shell's font. Ryoku's font settings already are the system's |  |  |
| `battery.notifyFull` | Notify full. No reader |  |  |
| `conflictKiller.autoKillNotificationDaemons` | Auto kill notification daemons. Upstream's conflict killer does not run here |  |  |
| `conflictKiller.autoKillTrays` | Auto kill trays. Upstream's conflict killer does not run here |  |  |
| `gameMode.disableNiriAnimations` | Stop window animations. Shima writes no compositor file |  |  |
| `gameMode.disableReloadToasts` | Hide reload notices. Shima shows no reload notices here |  |  |
| `gameMode.suppressNotifications` | Hold notifications. Ryoku's game mode always holds notifications |  |  |
| `hub.social.share` | Share. Votes and reactions are never published |  |  |
| `hub.sources` | Sources. The sources are RyoStore's |  |  |
| `idle.onBattery.enable` | Shorter times on battery. Ryoku always keeps separate battery and plugged-in times |  |  |
| `lock.launchOnStartup` | Lock when the session starts. Ryoku runs the one lock process |  |  |
| `lock.useHyprlock` | Lock with Hyprlock. Ryoku runs the one lock process |  |  |
| `mascot.**` | The mascot does not ship in Shima |  |  |
| `modules.reloadPopup` | Reload popup. The shell is Ryoku's; Shima never reloads it |  |  |
| `notifications.ignoreAppTimeout` | Ignore how long apps ask. Ryoku's notification service times the banners and has one banner time |  |  |
| `notifications.maxPopupLifetime` | Longest a banner stays. Ryoku's notification service times the banners and has one banner time |  |  |
| `notifications.timeoutCritical` | Urgent banners stay. Ryoku's notification service times the banners and has one banner time |  |  |
| `notifications.timeoutLow` | Quiet banners stay. Ryoku's notification service times the banners and has one banner time |  |  |
| `notifications.timeoutNormal` | Banners stay. Ryoku's notification service times the banners and has one banner time |  |  |
| `reloadToasts.enable` | Show reload toasts. Ryoku reloads niri on every colour change, so the notice stays off; a failed load always shows |  |  |
| `screenRecord.audioSource` | Legacy single-source override; retained for existing configs. Ryoku's recorder picks the devices |  |  |
| `screenRecord.discordCompress.audioBitrateKbps` | Copy sound. Ryoku's recorder has no such setting |  |  |
| `screenRecord.discordCompress.enabled` | A copy for Discord. Ryoku's recorder has no such setting |  |  |
| `screenRecord.discordCompress.maxDimension` | Largest side. Ryoku's recorder has no such setting |  |  |
| `screenRecord.discordCompress.onlyIfNeeded` | Only when it is too big. Ryoku's recorder has no such setting |  |  |
| `screenRecord.discordCompress.preset` | Copy encoding. Ryoku's recorder has no such setting |  |  |
| `screenRecord.discordCompress.safetyMarginMb` | Safety margin mb. Ryoku's recorder has no such setting |  |  |
| `screenRecord.discordCompress.targetSizeMb` | Keep it under. Ryoku's recorder has no such setting |  |  |
| `screenRecord.enableFallback` | Retry in software. Ryoku's recorder has no such setting |  |  |
| `screenRecord.microphoneSource` | Microphone. Ryoku's recorder picks the devices |  |  |
| `screenRecord.pixelFormat` | Pixel format. Ryoku's recorder has no such setting |  |  |
| `screenRecord.qualityPreset` | Quality. Ryoku's recorder has no such setting |  |  |
| `screenRecord.recorderBackendVersion` | Recorder backend version. Ryoku's recorder has no such setting |  |  |
| `screenRecord.recordingNameFormat` | File name. Ryoku's recorder has no such setting |  |  |
| `screenRecord.showNotifications` | Tell me when it is saved. Ryoku's recorder has no such setting |  |  |
| `screenRecord.systemAudioSource` | System sound from. Ryoku's recorder picks the devices |  |  |
| `shellUpdates.lastNotifiedAt` | Last notified at. State of upstream's own updater |  |  |
| `shellUpdates.lastNotifiedCommit` | Last notified commit. State of upstream's own updater |  |  |
| `shellUpdates.lastNotifiedHub` | Last notified hub. State of upstream's own updater |  |  |
| `shellUpdates.lastNotifiedHubAt` | Last notified hub at. State of upstream's own updater |  |  |
| `shellUpdates.remindDays` | Say it again after. State of upstream's own updater |  |  |
| `welcomeWizard.performancePreset` | Performance preset. Upstream's setup wizard; no reader |  |  |
| `welcomeWizard.stylePreset` | Style preset. Upstream's setup wizard; no reader |  |  |
| `windows.centerTitle` | Center title. No reader: Shima's windows are drawn by Ryoku's compositor |  |  |
| `windows.showTitlebar` | Client-side decoration for shell apps. No reader: Shima's windows are drawn by Ryoku's compositor |  |  |

## Shima's own (460 rows)

| Option | What it does | Ryoku setting | Page |
| --- | --- | --- | --- |
| `ai.extraModels` | Extra models |  |  |
| `ai.systemPrompt` | System prompt |  |  |
| `ai.tool` | search, functions, or none |  |  |
| `altSwitcher.animationDurationMs` | Animation duration ms |  |  |
| `altSwitcher.autoHideDelayMs` | Auto hide delay ms |  |  |
| `altSwitcher.backgroundOpacity` | Background opacity |  |  |
| `altSwitcher.blurAmount` | Blur amount |  |  |
| `altSwitcher.compactStyle` | Compact horizontal icon-only style |  |  |
| `altSwitcher.enableAnimation` | Enable animation |  |  |
| `altSwitcher.enableBlurGlass` | Enable blur glass |  |  |
| `altSwitcher.monochromeIcons` | Monochrome icons |  |  |
| `altSwitcher.noVisualUi` | No visual ui |  |  |
| `altSwitcher.panelAlignment` | right \| center |  |  |
| `altSwitcher.preset` | Preset |  |  |
| `altSwitcher.scrimDim` | Scrim dim |  |  |
| `altSwitcher.showOverviewWhileSwitching` | Show overview while switching |  |  |
| `altSwitcher.useM3Layout` | Use m3 layout |  |  |
| `altSwitcher.useMostRecentFirst` | Use most recent first |  |  |
| `animeSchedule.enable` | Enable |  |  |
| `animeSchedule.showNsfw` | Show nsfw |  |  |
| `animeSchedule.watchSite` | Watch site |  |  |
| `ansi.**` | ANSi's own look and behaviour |  |  |
| `ansi.bar.bottom.**` | Edge of the family's own bar; Ryoku has no edge setting for it |  |  |
| `ansi.dock.enable` | Enable |  |  |
| `ansi.look.clock` | Clock |  |  |
| `ansi.look.clockSeconds` | Clock seconds |  |  |
| `ansi.look.font` | Font |  |  |
| `ansi.look.fontSize` | Font size |  |  |
| `ansi.look.scheme` | Scheme |  |  |
| `ansi.look.wallpaper` | Wallpaper |  |  |
| `ansi.notifications.position` | Position |  |  |
| `appearance.cava.background` | empty = palette surface; hex = override |  |  |
| `appearance.cava.barSpacing` | Bar spacing |  |  |
| `appearance.cava.barWidth` | Bar width |  |  |
| `appearance.cava.bars` | Cava bars |  |  |
| `appearance.cava.blockedApps` | Blocked apps |  |  |
| `appearance.cava.colorSource` | Their colours |  |  |
| `appearance.cava.foreground` | empty = gradient; hex = solid foreground |  |  |
| `appearance.cava.framerate` | Frame rate |  |  |
| `appearance.cava.gradientCount` | Cava gradient |  |  |
| `appearance.cava.sensitivity` | Sensitivity |  |  |
| `appearance.cava.stereo` | Stereo |  |  |
| `appearance.cava.waveOpacity` | 5-100, fill alpha for WaveVisualizer (0.05–1.0) |  |  |
| `appearance.fakeScreenRounding` | 0: None \| 1: Always \| 2: When not fullscreen |  |  |
| `appearance.favoriteThemes` | User's favorite themes |  |  |
| `appearance.glyph.**` | Shima's glyph surfaces |  |  |
| `appearance.imageDust` | Glyphs under the pointer |  |  |
| `appearance.liquid.**` | Shima's liquid glass |  |  |
| `appearance.recentThemes` | Last 4 used themes |  |  |
| `appearance.softenColors` | Soften colors |  |  |
| `appearance.theme` | Palette |  |  |
| `appearance.themeSchedule.dayStart` | Day starts |  |  |
| `appearance.themeSchedule.dayTheme` | Day theme |  |  |
| `appearance.themeSchedule.enabled` | On a schedule |  |  |
| `appearance.themeSchedule.nightStart` | Night starts |  |  |
| `appearance.themeSchedule.nightTheme` | Night theme |  |  |
| `appearance.typography.sizeScale` | Size scale |  |  |
| `appearance.typography.titleFont` | Title font |  |  |
| `appearance.typography.variableAxes.grad` | Grad |  |  |
| `appearance.typography.variableAxes.wdth` | Wdth |  |  |
| `appearance.typography.variableAxes.wght` | Wght |  |  |
| `apps.discord` | Shell command to launch Discord client |  |  |
| `apps.ignoredRegexes` | Ignored regexes |  |  |
| `apps.taskManager` | Task manager |  |  |
| `apps.volumeMixer` | Volume mixer |  |  |
| `audio.protection.enable` | Ear protection |  |  |
| `audio.protection.maxAllowed` | Volume limit |  |  |
| `audio.protection.maxAllowedIncrease` | Largest jump |  |  |
| `background.autoWallpaper.**` | Shima rotates wallpapers through ryogami |  |  |
| `background.edgeWidgets.**` | Shima's edge visualizers |  |  |
| `background.effects.glyphs.**` | Shima's glyph picture over the wallpaper |  |  |
| `background.effects.ripple.**` | Shima's ripple |  |  |
| `background.widgets.**` | Shima's desktop widgets |  |  |
| `battery.automaticSuspend` | Suspend when almost empty |  |  |
| `battery.full` | Charged notice |  |  |
| `battery.suspend` | At |  |  |
| `booru.allowNsfw` | Allow nsfw |  |  |
| `booru.defaultProvider` | Default provider |  |  |
| `booru.downloadPath.nsfw` | Nsfw |  |  |
| `booru.downloadPath.sfw` | Sfw |  |  |
| `booru.gelbooru.apiKey` | Api key |  |  |
| `booru.gelbooru.userId` | User id |  |  |
| `booru.limit` | Limit |  |  |
| `booru.zerochan.username` | Username |  |  |
| `bootGreeting.autoDismissDelay` | Auto dismiss delay |  |  |
| `bootGreeting.enable` | Welcome at startup |  |  |
| `bootGreeting.showDate` | Date |  |  |
| `bootGreeting.showWeather` | Weather |  |  |
| `calendar.externalSync.enable` | Bring in other calendars |  |  |
| `calendar.externalSync.refreshMinutes` | Refresh every |  |  |
| `calendar.externalSync.sources` | Sources |  |  |
| `calendar.showUpcoming` | Show upcoming |  |  |
| `calendar.upcomingDays` | Upcoming days |  |  |
| `clipboard.pinned` | Pinned |  |  |
| `closeConfirm.enabled` | Confirm before closing windows |  |  |
| `cornerOpen.bottom` | Bottom |  |  |
| `cornerOpen.clickless` | Clickless |  |  |
| `cornerOpen.clicklessCornerEnd` | Clickless corner end |  |  |
| `cornerOpen.clicklessCornerVerticalOffset` | Clickless corner vertical offset |  |  |
| `cornerOpen.cornerRegionHeight` | Corner region height |  |  |
| `cornerOpen.cornerRegionWidth` | Corner region width |  |  |
| `cornerOpen.enable` | Enable |  |  |
| `cornerOpen.valueScroll` | Value scroll |  |  |
| `cornerOpen.visualize` | Visualize |  |  |
| `crosshair.code` | Code |  |  |
| `enabledPanels` | empty: seeded from the family in use (ShimaShell._settlePanels) |  |  |
| `factoryPanels` | The last step of ConfigMigrations' factoryPanelSteps this file took |  |  |
| `familyCycle` | Switch shortcut goes through |  |  |
| `familyTransitionAnimation` | Animated switch |  |  |
| `gameMode.autoDetect` | Turn on for fullscreen apps |  |  |
| `gameMode.disableAnimations` | Stop shell animations |  |  |
| `gameMode.disableDiscoverOverlay` | Close the Discord overlay |  |  |
| `gameMode.disableEffects` | Stop glass and blur |  |  |
| `gameMode.disableVisualizers` | Stop audio visualizers |  |  |
| `gameMode.minimalMode` | Make panels transparent/minimal during GameMode |  |  |
| `gameMode.niriWindowListUpdateIntervalMs` | Niri window list update interval ms |  |  |
| `gameMode.niriWindowListUpdateIntervalMsGameMode` | 2 FPS during gaming - minimal overhead |  |  |
| `hacks.arbitraryRaceConditionDelay` | milliseconds |  |  |
| `hub.social.items` | Items |  |  |
| `hub.sort` | Sort |  |  |
| `hub.view` | View |  |  |
| `idle.restMedia` | Show media on the rest screen |  |  |
| `idle.restTimeout` | Rest screen after |  |  |
| `interactions.deadPixelWorkaround.enable` | Enable |  |  |
| `interactions.scrolling.fasterTouchpadScroll` | Enable faster scrolling with touchpad |  |  |
| `interactions.scrolling.invertWorkspaces` | Invert scroll direction |  |  |
| `interactions.scrolling.mouseScrollDeltaThreshold` | delta >= this then it gets detected as mouse scroll rather than touchpad |  |  |
| `interactions.scrolling.mouseScrollFactor` | Mouse scroll factor |  |  |
| `interactions.scrolling.touchpadScrollFactor` | Touchpad scroll factor |  |  |
| `iris.**` | iRiS's own look and behaviour |  |  |
| `iris.appearance.fontFamily` | Text |  |  |
| `iris.appearance.numbersFontFamily` | Figures |  |  |
| `iris.appearance.scheme` | Scheme |  |  |
| `iris.appearance.titleFontFamily` | Titles |  |  |
| `iris.bar.clockStyle` | Clock |  |  |
| `iris.bar.position` | Screen edge |  |  |
| `iris.dock.enable` | Show dock |  |  |
| `iris.modules.notificationPopup` | Notification banners |  |  |
| `iris.modules.osd` | On-screen feedback |  |  |
| `iris.notifications.duration` | Banner duration |  |  |
| `iris.notifications.position` | Position |  |  |
| `keyboardIndicators.panel.caps` | Caps |  |  |
| `keyboardIndicators.panel.layout` | Layout |  |  |
| `keyboardIndicators.panel.num` | Num |  |  |
| `keyboardIndicators.popup.caps` | Caps Lock popup |  |  |
| `keyboardIndicators.popup.layout` | Layout popup |  |  |
| `keyboardIndicators.popup.num` | Num Lock popup |  |  |
| `keyboardIndicators.showPanel` | Show panel |  |  |
| `keyboardIndicators.showPopup` | Show popup |  |  |
| `knownPanels` | Tracks panels the user has seen; used to distinguish "user disabled" from "new in update" |  |  |
| `language.translator.engine` | Run `trans -list-engines` for available engines. auto should use google |  |  |
| `language.translator.sourceLanguage` | Spanish |  |  |
| `language.translator.targetLanguage` | American English |  |  |
| `light.antiFlashbang.enable` | Soften bright flashes |  |  |
| `material.**` | Material's own look and behaviour |  |  |
| `material.bar.bottom` | Bar position |  |  |
| `material.bar.pill.clockSeconds` | Clock seconds |  |  |
| `material.bar.vertical` | Vertical |  |  |
| `material.dock.enable` | Enable |  |  |
| `material.notifications.position` | Position |  |  |
| `media.filterDuplicatePlayers` | Hide repeated players |  |  |
| `media.popupMode` | Popup mode |  |  |
| `media.screenList` | Media controls |  |  |
| `modules.altSwitcher` | Alt switcher |  |  |
| `modules.background` | Background |  |  |
| `modules.bar` | Bar |  |  |
| `modules.cheatsheet` | Cheatsheet |  |  |
| `modules.clipboard` | Clipboard |  |  |
| `modules.crosshair` | Crosshair |  |  |
| `modules.dock` | Dock |  |  |
| `modules.mediaControls` | Media controls |  |  |
| `modules.notificationPopup` | Notification popup |  |  |
| `modules.onScreenDisplay` | On screen display |  |  |
| `modules.onScreenKeyboard` | On screen keyboard |  |  |
| `modules.overlay` | Overlay |  |  |
| `modules.overview` | Overview |  |  |
| `modules.polkit` | Polkit |  |  |
| `modules.regionSelector` | Region selector |  |  |
| `modules.screenCorners` | Screen corners |  |  |
| `modules.sessionScreen` | Session screen |  |  |
| `modules.sidebarLeft` | Sidebar left |  |  |
| `modules.sidebarRight` | Sidebar right |  |  |
| `modules.verticalBar` | Vertical bar |  |  |
| `modules.wallpaperSelector` | Wallpaper selector |  |  |
| `musicRecognition.interval` | Ask every |  |  |
| `musicRecognition.timeout` | Listen for up to |  |  |
| `networking.userAgent` | Browser identity |  |  |
| `news.enable` | Enable |  |  |
| `news.mode` | "local" \| "top" \| "topic" |  |  |
| `news.topic` | Topic |  |  |
| `nihil.**` | NiHiL's own look and behaviour |  |  |
| `nihil.look.font` | Font |  |  |
| `nihil.look.scheme` | Scheme |  |  |
| `nihil.look.titleFont` | Title font |  |  |
| `nihil.notifications.position` | Position |  |  |
| `notifications.blockedApps` | Blocked apps |  |  |
| `notifications.quietHours.enable` | Quiet hours |  |  |
| `notifications.quietHours.end` | Until |  |  |
| `notifications.quietHours.start` | From |  |  |
| `notifications.silentApps` | Silent apps |  |  |
| `notifications.useLegacyCounter` | Use legacy counter |  |  |
| `orbit.**` | Shima's Orbit overview |  |  |
| `osd.connections.audio` | Sound output |  |  |
| `osd.connections.bluetooth` | Bluetooth devices |  |  |
| `osd.connections.displays` | Displays |  |  |
| `osd.connections.drives` | Drives and memory cards |  |  |
| `osd.connections.enable` | Connection notices |  |  |
| `osd.connections.internet` | Internet |  |  |
| `osd.connections.network` | Network |  |  |
| `osd.connections.power` | Charger |  |  |
| `osd.connections.usb` | USB devices |  |  |
| `osd.mediaEnabled` | Media enabled |  |  |
| `osd.screenList` | OSD indicators |  |  |
| `osd.timeout` | Timeout |  |  |
| `osk.keepOnTop` | Keep on top |  |  |
| `osk.layout` | Layout |  |  |
| `osk.pinnedOnStartup` | Keep the on-screen keyboard open |  |  |
| `overlay.animationDurationMs` | Animation duration ms |  |  |
| `overlay.backgroundOpacity` | Tool background |  |  |
| `overlay.clickthroughOpacity` | Pinned tools that let clicks through |  |  |
| `overlay.clock.date` | Date |  |  |
| `overlay.clock.face` | Face |  |  |
| `overlay.clock.seconds` | Seconds |  |  |
| `overlay.darkenScreen` | Dim the screen behind |  |  |
| `overlay.floatingImage.imageSource` | Image source |  |  |
| `overlay.gamePerformance.backgroundOpacity` | Background opacity |  |  |
| `overlay.gamePerformance.transparentBackground` | Transparent background |  |  |
| `overlay.network.target` | Measure against |  |  |
| `overlay.openingZoomAnimation` | Zoom in on open |  |  |
| `overlay.scrimAnimationDurationMs` | Scrim animation duration ms |  |  |
| `overlay.scrimDim` | Dim |  |  |
| `overview.activeScreenOnly` | Show only on active screen (multi-monitor) |  |  |
| `overview.allAppsGrid` | Show an all-apps grid instead of the workspace overview |  |  |
| `overview.allAppsGridMode` | "minimal" (alphabetical) or "folder" (by category) |  |  |
| `overview.appList` | A plain launcher: the field over every app, the most used first |  |  |
| `overview.backgroundBlurEnable` | Background blur enable |  |  |
| `overview.backgroundBlurRadius` | Background blur radius |  |  |
| `overview.backgroundDim` | Background dim |  |  |
| `overview.bottomMargin` | Bottom margin |  |  |
| `overview.centerIcons` | Center icons |  |  |
| `overview.closeAfterWindowMove` | Close after window move |  |  |
| `overview.columns` | Columns |  |  |
| `overview.dashboard.enable` | Enable |  |  |
| `overview.dashboard.showMedia` | Show media |  |  |
| `overview.dashboard.showSystem` | Show system |  |  |
| `overview.dashboard.showToggles` | Show toggles |  |  |
| `overview.dashboard.showVolume` | Show volume |  |  |
| `overview.dashboard.showWeather` | Show weather |  |  |
| `overview.enable` | Enable |  |  |
| `overview.focusAnimationDurationMs` | Focus animation duration ms |  |  |
| `overview.focusAnimationEnable` | Focus animation enable |  |  |
| `overview.iconMaxSize` | Icon max size |  |  |
| `overview.iconMinSize` | Icon min size |  |  |
| `overview.keepOverviewOpenOnWindowClick` | Keep overview open on window click |  |  |
| `overview.maxPanelWidthRatio` | Max panel width ratio |  |  |
| `overview.respectBar` | Respect bar |  |  |
| `overview.rows` | Rows |  |  |
| `overview.scale` | Relative to screen size |  |  |
| `overview.scrimDim` | Scrim dim |  |  |
| `overview.scrollWorkspaceSteps` | Scroll workspace steps |  |  |
| `overview.showPreviews` | Show window thumbnails in overview |  |  |
| `overview.showWorkspaceNumbers` | Show workspace numbers |  |  |
| `overview.switchToWorkspaceOnOpen` | Switch to workspace on open |  |  |
| `overview.switchWorkspaceIndex` | Switch workspace index |  |  |
| `overview.topMargin` | Top margin |  |  |
| `overview.windowTileMargin` | Window tile margin |  |  |
| `overview.workspaceSpacing` | Workspace spacing |  |  |
| `ownDesktop` | Shima's own desktop |  |  |
| `panelFamily` | Family |  |  |
| `performance.blurAreas.bar` | Bar |  |  |
| `performance.blurAreas.dock` | Dock |  |  |
| `performance.blurAreas.islands` | Islands |  |  |
| `performance.blurAreas.panels` | Panels |  |  |
| `performance.blurAreas.widgets` | Widgets |  |  |
| `performance.blurBackend` | auto \| wallpaper \| compositor \| off |  |  |
| `performance.jsgcThreshold` | Jsgc threshold |  |  |
| `performance.memoryMonitoring` | Memory monitoring |  |  |
| `performance.memoryWarningNotification` | Notify when a restart would free memory |  |  |
| `policies.ai` | 0: No \| 1: Yes \| 2: Local |  |  |
| `policies.weeb` | 0: No \| 1: Open \| 2: Closet |  |  |
| `regionSelector.annotation.useNativeEditor` | Use native editor |  |  |
| `regionSelector.annotation.useSatty` | Annotate in Satty |  |  |
| `regionSelector.borderSize` | Border size |  |  |
| `regionSelector.circle.padding` | Circle padding |  |  |
| `regionSelector.circle.strokeWidth` | Circle stroke |  |  |
| `regionSelector.japaneseLookup.anki.backField` | Back field |  |  |
| `regionSelector.japaneseLookup.anki.deck` | Deck |  |  |
| `regionSelector.japaneseLookup.anki.enabled` | Send words to Anki |  |  |
| `regionSelector.japaneseLookup.anki.endpoint` | AnkiConnect address |  |  |
| `regionSelector.japaneseLookup.anki.frontField` | Front field |  |  |
| `regionSelector.japaneseLookup.anki.model` | Note type |  |  |
| `regionSelector.japaneseLookup.enabled` | Look up Japanese |  |  |
| `regionSelector.japaneseLookup.translationTarget` | Translate to |  |  |
| `regionSelector.lastAction` | SnipAction ordinal: 0 Shot, 1 Edit, 2 Search, 3 OCR (Record never persists) |  |  |
| `regionSelector.lastMode` | SelectionMode ordinal: 0 rectangle, 1 circle |  |  |
| `regionSelector.numSize` | Num size |  |  |
| `regionSelector.ocrLanguage` | Read text in |  |  |
| `regionSelector.rect.showAimLines` | Crosshair |  |  |
| `regionSelector.rememberSnipChoice` | Remember the last mode |  |  |
| `regionSelector.saveToDisk` | Save screenshots as files |  |  |
| `regionSelector.screenshotNameFormat` | File name |  |  |
| `regionSelector.targetRegions.content` | Snap to content |  |  |
| `regionSelector.targetRegions.contentRegionOpacity` | Content region opacity |  |  |
| `regionSelector.targetRegions.layers` | Snap to panels |  |  |
| `regionSelector.targetRegions.opacity` | Opacity |  |  |
| `regionSelector.targetRegions.selectionPadding` | Selection padding |  |  |
| `regionSelector.targetRegions.showLabel` | Show label |  |  |
| `regionSelector.targetRegions.windows` | Snap to windows |  |  |
| `resources.cpuWarningThreshold` | Cpu warning threshold |  |  |
| `resources.gpuWarningThreshold` | Gpu warning threshold |  |  |
| `resources.memoryWarningThreshold` | Memory warning threshold |  |  |
| `resources.monitorGpu` | Read the GPU |  |  |
| `resources.swapWarningThreshold` | Swap warning threshold |  |  |
| `resources.tempCautionThreshold` | Temp caution threshold |  |  |
| `resources.tempWarningThreshold` | Temp warning threshold |  |  |
| `resources.updateInterval` | Read every |  |  |
| `screenRecord.audioMode` | Sound |  |  |
| `screenRecord.recordingOsd.autoHide` | Hide the controls while it records |  |  |
| `screenRecord.showOsd` | Show osd |  |  |
| `screenTime.enable` | Screen time |  |  |
| `screenTime.pollIntervalSeconds` | Poll interval seconds |  |  |
| `screenTime.retentionDays` | Keep screen time for |  |  |
| `search.engineBaseUrl` | Search the web with |  |  |
| `search.excludedSites` | Excluded sites |  |  |
| `search.globalActions.enableAppearance` | Enable appearance |  |  |
| `search.globalActions.enableCustom` | Enable custom |  |  |
| `search.globalActions.enableMedia` | Enable media |  |  |
| `search.globalActions.enablePackages` | Enable packages |  |  |
| `search.globalActions.enableSettings` | Enable settings |  |  |
| `search.globalActions.enableSetup` | Enable setup |  |  |
| `search.globalActions.enableSystem` | Enable system |  |  |
| `search.globalActions.enableTools` | Enable tools |  |  |
| `search.imageSearch.fileUploadApiEndpoint` | File upload api endpoint |  |  |
| `search.imageSearch.fileUploadApiFallback` | File upload api fallback |  |  |
| `search.imageSearch.fileUploadApiFallback2` | File upload api fallback2 |  |  |
| `search.imageSearch.imageSearchEngineBaseUrl` | Image search engine base url |  |  |
| `search.imageSearch.useCircleSelection` | Circle to search |  |  |
| `search.nonAppResultDelay` | This prevents lagging when typing |  |  |
| `search.prefix.action` | Actions |  |  |
| `search.prefix.app` | Apps only |  |  |
| `search.prefix.clipboard` | Clipboard |  |  |
| `search.prefix.emojis` | Emoji |  |  |
| `search.prefix.math` | Calculator |  |  |
| `search.prefix.shellCommand` | Command |  |  |
| `search.prefix.showDefaultActionsWithoutPrefix` | Show default actions without prefix |  |  |
| `search.prefix.webSearch` | Web |  |  |
| `search.sloppy` | Forgive typos |  |  |
| `search.style` | "default" \| "island" (Ricelin gradient card surface) |  |  |
| `shelf.clearOnLogout` | Clear on logout |  |  |
| `shelf.enable` | Shelf |  |  |
| `shelf.images` | Copied pictures |  |  |
| `shelf.length` | Items kept |  |  |
| `shellUpdates.dismissedAt` | Dismissed at |  |  |
| `shellUpdates.dismissedCommit` | Dismissed commit |  |  |
| `shellUpdates.enabled` | Watch for new Shima versions |  |  |
| `sounds.events.batteryCritical` | Battery critical |  |  |
| `sounds.events.boot` | Boot |  |  |
| `sounds.events.close` | Close |  |  |
| `sounds.events.error` | Error |  |  |
| `sounds.events.lock` | Lock |  |  |
| `sounds.events.login` | Login |  |  |
| `sounds.events.navigate` | Navigate |  |  |
| `sounds.events.open` | Open |  |  |
| `sounds.events.pomodoroDone` | Pomodoro done |  |  |
| `sounds.events.select` | Select |  |  |
| `sounds.events.timerDone` | Timer done |  |  |
| `sounds.events.toggleOff` | Toggle off |  |  |
| `sounds.events.toggleOn` | Toggle on |  |  |
| `sounds.pack` | Sound pack |  |  |
| `sounds.pomodoro` | Focus sessions |  |  |
| `sounds.session` | Startup and lock |  |  |
| `sounds.steps` | The last step of ConfigMigrations' sound steps this file took |  |  |
| `sounds.timer` | Timers |  |  |
| `sounds.ui` | Interface sounds |  |  |
| `sounds.uiVolume` | Interface volume |  |  |
| `time.dateFormat` | Date |  |  |
| `time.pomodoro.breakTime` | Break |  |  |
| `time.pomodoro.cyclesBeforeLongBreak` | Cycles before long break |  |  |
| `time.pomodoro.focus` | Focus timer |  |  |
| `time.pomodoro.longBreak` | Long break |  |  |
| `time.secondPrecision` | Exact seconds |  |  |
| `time.shortDateFormat` | Short date format |  |  |
| `translator.delay` | Delay before sending request. Reduces (potential) rate limits and lag. |  |  |
| `translator.enable` | Enable |  |  |
| `tray.filterPassive` | Filter passive |  |  |
| `tray.invertPinnedItems` | Invert pinned items |  |  |
| `tray.monochromeIcons` | Monochrome icons |  |  |
| `tray.pinnedItems` | Pinned items |  |  |
| `tray.showItemId` | Show item id |  |  |
| `updates.adviseUpdateThreshold` | Advise update threshold |  |  |
| `updates.stronglyAdviseUpdateThreshold` | Strongly advise update threshold |  |  |
| `voiceSearch.duration` | Duration |  |  |
| `voiceSearch.geminiModel` | Gemini model |  |  |
| `voiceSearch.groqModel` | Groq model |  |  |
| `voiceSearch.language` | Language |  |  |
| `voiceSearch.localModelPath` | Local model path |  |  |
| `voiceSearch.openaiModel` | Openai model |  |  |
| `voiceSearch.provider` | auto \| local \| groq \| gemini \| openai |  |  |
| `vpn.details` | Connection details |  |  |
| `vpn.quickToggle` | Quick toggle |  |  |
| `waffles.**` | Waffle's own look and behaviour |  |  |
| `waffles.background.widgets.clock.timeFormat` | Time format |  |  |
| `waffles.bar.bottom` | Taskbar |  |  |
| `waffles.notifications.position` | Position |  |  |
| `waffles.theming.accent` | Accent |  |  |
| `waffles.theming.customAccent` | Custom accent |  |  |
| `waffles.theming.font.family` | Family |  |  |
| `waffles.theming.font.scale` | Font size multiplier (0.8 - 1.5) |  |  |
| `wallhaven.apiKey` | Api key |  |  |
| `wallhaven.enable` | Enable |  |  |
| `wallhaven.fitMode` | "auto" \| "native" \| "aspect" \| "any" |  |  |
| `wallhaven.limit` | Limit |  |  |
| `wallhaven.sources` | Sources |  |  |
| `wallpaperSelector.coverflowView` | "gallery" \| "skew" |  |  |
| `wallpaperSelector.pinnedFolders` | Pinned folders |  |  |
| `wallpaperSelector.selectionTarget` | Selection target |  |  |
| `wallpaperSelector.style` | "grid" \| "coverflow" \| "launcher" |  |  |
| `wallpaperSelector.targetMonitor` | Target monitor |  |  |
| `wallpaperSelector.useSystemFileDialog` | Use system file dialog |  |  |
| `weather.enable` | Weather |  |  |
| `weather.hideLocation` | Show my city |  |  |
| `welcomeWizard.completed` | Completed |  |  |
| `welcomeWizard.profile` | Profile |  |  |
| `welcomeWizard.skipped` | Skipped |  |  |
| `windows.appIdentityRules` | App identity rules |  |  |
| `workSafety.enable.clipboard` | Clipboard |  |  |
| `workSafety.enable.wallpaper` | Wallpaper |  |  |
| `workSafety.triggerCondition.fileKeywords` | File keywords |  |  |
| `workSafety.triggerCondition.linkKeywords` | Link keywords |  |  |
| `workSafety.triggerCondition.networkNameKeywords` | Network name keywords |  |  |
| `workspaceStrip.closeDelay` | Close delay |  |  |
| `workspaceStrip.openDelay` | Open delay |  |  |
| `workspaceStrip.panelWidth` | Panel width |  |  |
| `workspaceStrip.perMonitor` | Per monitor |  |  |
| `workspaceStrip.previewSize` | Preview size |  |  |
| `workspaceStrip.scrollNavigation` | Scroll navigation |  |  |
| `workspaceStrip.scrollNavigationDebounceMs` | Scroll navigation debounce ms |  |  |
| `workspaceStrip.scrollNavigationSwitchWorkspace` | Scroll navigation switch workspace |  |  |
| `workspaceStrip.showAppIcons` | Show app icons |  |  |
| `workspaceStrip.showMediaPlayer` | Show media player |  |  |
| `workspaceStrip.showMetadata` | Show metadata |  |  |
| `workspaceStrip.showPreviews` | Show previews |  |  |
| `workspaceStrip.side` | Side |  |  |
| `workspaceStrip.style` | Style |  |  |
| `workspaceStrip.triggerWidth` | Trigger width |  |  |
| `ytmusic.audioQuality` | Audio quality |  |  |
| `ytmusic.autoConnect` | Auto connect |  |  |
| `ytmusic.browser` | Browser |  |  |
| `ytmusic.connected` | Connected |  |  |
| `ytmusic.cookiesPath` | Cookies path |  |  |
| `ytmusic.enable` | Enable |  |  |
| `ytmusic.hideSyncBanner` | Hide sync banner |  |  |
| `ytmusic.normalizeVolume` | EBU R128 loudness normalization (YouTube-style, ~-14 LUFS) |  |  |
| `ytmusic.repeatMode` | Repeat mode |  |  |
| `ytmusic.shuffleMode` | Shuffle mode |  |  |
| `ytmusic.suppressUpNextInFullscreen` | Suppress up next in fullscreen |  |  |
| `ytmusic.upNextNotifications` | Up next notifications |  |  |
| `ytmusic.useManualCookies` | Use manual cookies |  |  |
| `ytmusic.verbose` | Verbose |  |  |
| `ytmusic.volume` | Volume |  |  |
