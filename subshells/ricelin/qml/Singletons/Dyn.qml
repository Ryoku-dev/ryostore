pragma Singleton
import QtQuick
import Quickshell
import shell.services as Platform

Singleton {
    readonly property string surface: Platform.Theme.surface.toString()
    readonly property string surfaceContainer: Platform.Theme.surfaceContainer.toString()
    readonly property string surfaceContainerLow: Platform.Theme.surfaceContainerLow.toString()
    readonly property string surfaceContainerHigh: Platform.Theme.surfaceContainerHigh.toString()
    readonly property string surfaceContainerHighest: Platform.Theme.surfaceContainerHighest.toString()
    readonly property string primary: Platform.Theme.primary.toString()
    readonly property string onPrimary: Platform.Theme.onPrimary.toString()
    readonly property string primaryContainer: Platform.Theme.primaryContainer.toString()
    readonly property string onPrimaryContainer: Platform.Theme.onPrimaryContainer.toString()
    readonly property string outline: Platform.Theme.outline.toString()
    readonly property string outlineVariant: Platform.Theme.outlineVariant.toString()
    readonly property string cream: Platform.Theme.onSurface.toString()
    readonly property string bright: Platform.Theme.onSurface.toString()
    readonly property string subtle: Platform.Theme.onSurfaceVariant.toString()
    readonly property string dim: Platform.Theme.onSurfaceVariant.toString()
    readonly property string faint: Platform.Theme.onSurfaceVariant.toString()
    readonly property string iconDim: Platform.Theme.onSurfaceVariant.toString()
    readonly property string tickRest: Platform.Theme.onSurfaceVariant.toString()
}
