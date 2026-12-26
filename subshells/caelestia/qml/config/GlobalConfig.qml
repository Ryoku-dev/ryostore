// Generated from caelestia-dots/shell plugin/src/Caelestia/Config. Do not edit.
pragma Singleton

import QtCore
import QtQuick

ConfigStore {
    id: root

    file: "shell.json"

    property bool enabled: root._v(["enabled"], true)
    onEnabledChanged: root._w(this, ["enabled"])
    readonly property QtObject appearance: QtObject {
        property real deformScale: root._v(["appearance", "deformScale"], 1)
        onDeformScaleChanged: root._w(this, ["appearance", "deformScale"])
        readonly property QtObject rounding: QtObject {
            property real scale: root._v(["appearance", "rounding", "scale"], 1)
            onScaleChanged: root._w(this, ["appearance", "rounding", "scale"])
            readonly property int extraSmall: Math.trunc(TokenConfig.appearance.rounding.extraSmall * scale)
            readonly property int small: Math.trunc(TokenConfig.appearance.rounding.small * scale)
            readonly property int medium: Math.trunc(TokenConfig.appearance.rounding.medium * scale)
            readonly property int large: Math.trunc(TokenConfig.appearance.rounding.large * scale)
            readonly property int largeIncreased: Math.trunc(TokenConfig.appearance.rounding.largeIncreased * scale)
            readonly property int extraLarge: Math.trunc(TokenConfig.appearance.rounding.extraLarge * scale)
            readonly property int extraLargeIncreased: Math.trunc(TokenConfig.appearance.rounding.extraLargeIncreased * scale)
            readonly property int extraExtraLarge: Math.trunc(TokenConfig.appearance.rounding.extraExtraLarge * scale)
            readonly property int full: TokenConfig.appearance.rounding.full
        }
        readonly property QtObject spacing: QtObject {
            property real scale: root._v(["appearance", "spacing", "scale"], 1)
            onScaleChanged: root._w(this, ["appearance", "spacing", "scale"])
            readonly property int extraSmall: Math.trunc(TokenConfig.appearance.spacing.extraSmall * scale)
            readonly property int small: Math.trunc(TokenConfig.appearance.spacing.small * scale)
            readonly property int medium: Math.trunc(TokenConfig.appearance.spacing.medium * scale)
            readonly property int large: Math.trunc(TokenConfig.appearance.spacing.large * scale)
            readonly property int largeIncreased: Math.trunc(TokenConfig.appearance.spacing.largeIncreased * scale)
            readonly property int extraLarge: Math.trunc(TokenConfig.appearance.spacing.extraLarge * scale)
            readonly property int extraLargeIncreased: Math.trunc(TokenConfig.appearance.spacing.extraLargeIncreased * scale)
            readonly property int extraExtraLarge: Math.trunc(TokenConfig.appearance.spacing.extraExtraLarge * scale)
        }
        readonly property QtObject padding: QtObject {
            property real scale: root._v(["appearance", "padding", "scale"], 1)
            onScaleChanged: root._w(this, ["appearance", "padding", "scale"])
            readonly property int extraSmall: Math.trunc(TokenConfig.appearance.padding.extraSmall * scale)
            readonly property int small: Math.trunc(TokenConfig.appearance.padding.small * scale)
            readonly property int medium: Math.trunc(TokenConfig.appearance.padding.medium * scale)
            readonly property int large: Math.trunc(TokenConfig.appearance.padding.large * scale)
            readonly property int largeIncreased: Math.trunc(TokenConfig.appearance.padding.largeIncreased * scale)
            readonly property int extraLarge: Math.trunc(TokenConfig.appearance.padding.extraLarge * scale)
            readonly property int extraLargeIncreased: Math.trunc(TokenConfig.appearance.padding.extraLargeIncreased * scale)
            readonly property int extraExtraLarge: Math.trunc(TokenConfig.appearance.padding.extraExtraLarge * scale)
        }
        readonly property QtObject font: QtObject {
            property real scale: root._v(["appearance", "font", "scale"], 1)
            onScaleChanged: root._w(this, ["appearance", "font", "scale"])
            readonly property QtObject headline: QtObject {
                property string family: root._v(["appearance", "font", "headline", "family"], "GoogleSansFlex")
                onFamilyChanged: root._w(this, ["appearance", "font", "headline", "family"])
                readonly property QtObject large: QtObject {
                    property string family: root._v(["appearance", "font", "headline", "large", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "headline", "large", "family"])
                    property int size: root._v(["appearance", "font", "headline", "large", "size"], 32)
                    onSizeChanged: root._w(this, ["appearance", "font", "headline", "large", "size"])
                    property int weight: root._v(["appearance", "font", "headline", "large", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "headline", "large", "weight"])
                    property bool italic: root._v(["appearance", "font", "headline", "large", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "headline", "large", "italic"])
                    property var vaxes: root._v(["appearance", "font", "headline", "large", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "headline", "large", "vaxes"])
                }
                readonly property QtObject medium: QtObject {
                    property string family: root._v(["appearance", "font", "headline", "medium", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "headline", "medium", "family"])
                    property int size: root._v(["appearance", "font", "headline", "medium", "size"], 28)
                    onSizeChanged: root._w(this, ["appearance", "font", "headline", "medium", "size"])
                    property int weight: root._v(["appearance", "font", "headline", "medium", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "headline", "medium", "weight"])
                    property bool italic: root._v(["appearance", "font", "headline", "medium", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "headline", "medium", "italic"])
                    property var vaxes: root._v(["appearance", "font", "headline", "medium", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "headline", "medium", "vaxes"])
                }
                readonly property QtObject small: QtObject {
                    property string family: root._v(["appearance", "font", "headline", "small", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "headline", "small", "family"])
                    property int size: root._v(["appearance", "font", "headline", "small", "size"], 24)
                    onSizeChanged: root._w(this, ["appearance", "font", "headline", "small", "size"])
                    property int weight: root._v(["appearance", "font", "headline", "small", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "headline", "small", "weight"])
                    property bool italic: root._v(["appearance", "font", "headline", "small", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "headline", "small", "italic"])
                    property var vaxes: root._v(["appearance", "font", "headline", "small", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "headline", "small", "vaxes"])
                }
            }
            readonly property QtObject title: QtObject {
                property string family: root._v(["appearance", "font", "title", "family"], "GoogleSansFlex")
                onFamilyChanged: root._w(this, ["appearance", "font", "title", "family"])
                readonly property QtObject large: QtObject {
                    property string family: root._v(["appearance", "font", "title", "large", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "title", "large", "family"])
                    property int size: root._v(["appearance", "font", "title", "large", "size"], 22)
                    onSizeChanged: root._w(this, ["appearance", "font", "title", "large", "size"])
                    property int weight: root._v(["appearance", "font", "title", "large", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "title", "large", "weight"])
                    property bool italic: root._v(["appearance", "font", "title", "large", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "title", "large", "italic"])
                    property var vaxes: root._v(["appearance", "font", "title", "large", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "title", "large", "vaxes"])
                }
                readonly property QtObject medium: QtObject {
                    property string family: root._v(["appearance", "font", "title", "medium", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "title", "medium", "family"])
                    property int size: root._v(["appearance", "font", "title", "medium", "size"], 16)
                    onSizeChanged: root._w(this, ["appearance", "font", "title", "medium", "size"])
                    property int weight: root._v(["appearance", "font", "title", "medium", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "title", "medium", "weight"])
                    property bool italic: root._v(["appearance", "font", "title", "medium", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "title", "medium", "italic"])
                    property var vaxes: root._v(["appearance", "font", "title", "medium", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "title", "medium", "vaxes"])
                }
                readonly property QtObject small: QtObject {
                    property string family: root._v(["appearance", "font", "title", "small", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "title", "small", "family"])
                    property int size: root._v(["appearance", "font", "title", "small", "size"], 14)
                    onSizeChanged: root._w(this, ["appearance", "font", "title", "small", "size"])
                    property int weight: root._v(["appearance", "font", "title", "small", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "title", "small", "weight"])
                    property bool italic: root._v(["appearance", "font", "title", "small", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "title", "small", "italic"])
                    property var vaxes: root._v(["appearance", "font", "title", "small", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "title", "small", "vaxes"])
                }
            }
            readonly property QtObject body: QtObject {
                property string family: root._v(["appearance", "font", "body", "family"], "GoogleSansFlex")
                onFamilyChanged: root._w(this, ["appearance", "font", "body", "family"])
                readonly property QtObject large: QtObject {
                    property string family: root._v(["appearance", "font", "body", "large", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "body", "large", "family"])
                    property int size: root._v(["appearance", "font", "body", "large", "size"], 16)
                    onSizeChanged: root._w(this, ["appearance", "font", "body", "large", "size"])
                    property int weight: root._v(["appearance", "font", "body", "large", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "body", "large", "weight"])
                    property bool italic: root._v(["appearance", "font", "body", "large", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "body", "large", "italic"])
                    property var vaxes: root._v(["appearance", "font", "body", "large", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "body", "large", "vaxes"])
                }
                readonly property QtObject medium: QtObject {
                    property string family: root._v(["appearance", "font", "body", "medium", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "body", "medium", "family"])
                    property int size: root._v(["appearance", "font", "body", "medium", "size"], 14)
                    onSizeChanged: root._w(this, ["appearance", "font", "body", "medium", "size"])
                    property int weight: root._v(["appearance", "font", "body", "medium", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "body", "medium", "weight"])
                    property bool italic: root._v(["appearance", "font", "body", "medium", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "body", "medium", "italic"])
                    property var vaxes: root._v(["appearance", "font", "body", "medium", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "body", "medium", "vaxes"])
                }
                readonly property QtObject small: QtObject {
                    property string family: root._v(["appearance", "font", "body", "small", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "body", "small", "family"])
                    property int size: root._v(["appearance", "font", "body", "small", "size"], 12)
                    onSizeChanged: root._w(this, ["appearance", "font", "body", "small", "size"])
                    property int weight: root._v(["appearance", "font", "body", "small", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "body", "small", "weight"])
                    property bool italic: root._v(["appearance", "font", "body", "small", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "body", "small", "italic"])
                    property var vaxes: root._v(["appearance", "font", "body", "small", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "body", "small", "vaxes"])
                }
            }
            readonly property QtObject label: QtObject {
                property string family: root._v(["appearance", "font", "label", "family"], "GoogleSansFlex")
                onFamilyChanged: root._w(this, ["appearance", "font", "label", "family"])
                readonly property QtObject large: QtObject {
                    property string family: root._v(["appearance", "font", "label", "large", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "label", "large", "family"])
                    property int size: root._v(["appearance", "font", "label", "large", "size"], 14)
                    onSizeChanged: root._w(this, ["appearance", "font", "label", "large", "size"])
                    property int weight: root._v(["appearance", "font", "label", "large", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "label", "large", "weight"])
                    property bool italic: root._v(["appearance", "font", "label", "large", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "label", "large", "italic"])
                    property var vaxes: root._v(["appearance", "font", "label", "large", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "label", "large", "vaxes"])
                }
                readonly property QtObject medium: QtObject {
                    property string family: root._v(["appearance", "font", "label", "medium", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "label", "medium", "family"])
                    property int size: root._v(["appearance", "font", "label", "medium", "size"], 12)
                    onSizeChanged: root._w(this, ["appearance", "font", "label", "medium", "size"])
                    property int weight: root._v(["appearance", "font", "label", "medium", "weight"], 500)
                    onWeightChanged: root._w(this, ["appearance", "font", "label", "medium", "weight"])
                    property bool italic: root._v(["appearance", "font", "label", "medium", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "label", "medium", "italic"])
                    property var vaxes: root._v(["appearance", "font", "label", "medium", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "label", "medium", "vaxes"])
                }
                readonly property QtObject small: QtObject {
                    property string family: root._v(["appearance", "font", "label", "small", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "label", "small", "family"])
                    property int size: root._v(["appearance", "font", "label", "small", "size"], 11)
                    onSizeChanged: root._w(this, ["appearance", "font", "label", "small", "size"])
                    property int weight: root._v(["appearance", "font", "label", "small", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "label", "small", "weight"])
                    property bool italic: root._v(["appearance", "font", "label", "small", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "label", "small", "italic"])
                    property var vaxes: root._v(["appearance", "font", "label", "small", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "label", "small", "vaxes"])
                }
            }
            readonly property QtObject mono: QtObject {
                property string family: root._v(["appearance", "font", "mono", "family"], "CaskaydiaCove NF")
                onFamilyChanged: root._w(this, ["appearance", "font", "mono", "family"])
                readonly property QtObject large: QtObject {
                    property string family: root._v(["appearance", "font", "mono", "large", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "mono", "large", "family"])
                    property int size: root._v(["appearance", "font", "mono", "large", "size"], 16)
                    onSizeChanged: root._w(this, ["appearance", "font", "mono", "large", "size"])
                    property int weight: root._v(["appearance", "font", "mono", "large", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "mono", "large", "weight"])
                    property bool italic: root._v(["appearance", "font", "mono", "large", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "mono", "large", "italic"])
                    property var vaxes: root._v(["appearance", "font", "mono", "large", "vaxes"], {})
                    onVaxesChanged: root._w(this, ["appearance", "font", "mono", "large", "vaxes"])
                }
                readonly property QtObject medium: QtObject {
                    property string family: root._v(["appearance", "font", "mono", "medium", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "mono", "medium", "family"])
                    property int size: root._v(["appearance", "font", "mono", "medium", "size"], 14)
                    onSizeChanged: root._w(this, ["appearance", "font", "mono", "medium", "size"])
                    property int weight: root._v(["appearance", "font", "mono", "medium", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "mono", "medium", "weight"])
                    property bool italic: root._v(["appearance", "font", "mono", "medium", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "mono", "medium", "italic"])
                    property var vaxes: root._v(["appearance", "font", "mono", "medium", "vaxes"], {})
                    onVaxesChanged: root._w(this, ["appearance", "font", "mono", "medium", "vaxes"])
                }
                readonly property QtObject small: QtObject {
                    property string family: root._v(["appearance", "font", "mono", "small", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "mono", "small", "family"])
                    property int size: root._v(["appearance", "font", "mono", "small", "size"], 12)
                    onSizeChanged: root._w(this, ["appearance", "font", "mono", "small", "size"])
                    property int weight: root._v(["appearance", "font", "mono", "small", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "mono", "small", "weight"])
                    property bool italic: root._v(["appearance", "font", "mono", "small", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "mono", "small", "italic"])
                    property var vaxes: root._v(["appearance", "font", "mono", "small", "vaxes"], {})
                    onVaxesChanged: root._w(this, ["appearance", "font", "mono", "small", "vaxes"])
                }
            }
            readonly property QtObject icon: QtObject {
                property string family: root._v(["appearance", "font", "icon", "family"], "Material Symbols Rounded")
                onFamilyChanged: root._w(this, ["appearance", "font", "icon", "family"])
                readonly property QtObject extraLarge: QtObject {
                    property string family: root._v(["appearance", "font", "icon", "extraLarge", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "icon", "extraLarge", "family"])
                    property int size: root._v(["appearance", "font", "icon", "extraLarge", "size"], 36)
                    onSizeChanged: root._w(this, ["appearance", "font", "icon", "extraLarge", "size"])
                    property int weight: root._v(["appearance", "font", "icon", "extraLarge", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "icon", "extraLarge", "weight"])
                    property bool italic: root._v(["appearance", "font", "icon", "extraLarge", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "icon", "extraLarge", "italic"])
                    property var vaxes: root._v(["appearance", "font", "icon", "extraLarge", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "icon", "extraLarge", "vaxes"])
                }
                readonly property QtObject large: QtObject {
                    property string family: root._v(["appearance", "font", "icon", "large", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "icon", "large", "family"])
                    property int size: root._v(["appearance", "font", "icon", "large", "size"], 24)
                    onSizeChanged: root._w(this, ["appearance", "font", "icon", "large", "size"])
                    property int weight: root._v(["appearance", "font", "icon", "large", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "icon", "large", "weight"])
                    property bool italic: root._v(["appearance", "font", "icon", "large", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "icon", "large", "italic"])
                    property var vaxes: root._v(["appearance", "font", "icon", "large", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "icon", "large", "vaxes"])
                }
                readonly property QtObject medium: QtObject {
                    property string family: root._v(["appearance", "font", "icon", "medium", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "icon", "medium", "family"])
                    property int size: root._v(["appearance", "font", "icon", "medium", "size"], 18)
                    onSizeChanged: root._w(this, ["appearance", "font", "icon", "medium", "size"])
                    property int weight: root._v(["appearance", "font", "icon", "medium", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "icon", "medium", "weight"])
                    property bool italic: root._v(["appearance", "font", "icon", "medium", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "icon", "medium", "italic"])
                    property var vaxes: root._v(["appearance", "font", "icon", "medium", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "icon", "medium", "vaxes"])
                }
                readonly property QtObject small: QtObject {
                    property string family: root._v(["appearance", "font", "icon", "small", "family"], "")
                    onFamilyChanged: root._w(this, ["appearance", "font", "icon", "small", "family"])
                    property int size: root._v(["appearance", "font", "icon", "small", "size"], 15)
                    onSizeChanged: root._w(this, ["appearance", "font", "icon", "small", "size"])
                    property int weight: root._v(["appearance", "font", "icon", "small", "weight"], 400)
                    onWeightChanged: root._w(this, ["appearance", "font", "icon", "small", "weight"])
                    property bool italic: root._v(["appearance", "font", "icon", "small", "italic"], false)
                    onItalicChanged: root._w(this, ["appearance", "font", "icon", "small", "italic"])
                    property var vaxes: root._v(["appearance", "font", "icon", "small", "vaxes"], {"ROND": 25})
                    onVaxesChanged: root._w(this, ["appearance", "font", "icon", "small", "vaxes"])
                }
            }
            property string clock: root._v(["appearance", "font", "clock"], "Rubik")
            onClockChanged: root._w(this, ["appearance", "font", "clock"])
            property string workspaces: root._v(["appearance", "font", "workspaces"], "Rubik")
            onWorkspacesChanged: root._w(this, ["appearance", "font", "workspaces"])
        }
        readonly property QtObject anim: QtObject {
            readonly property QtObject durations: QtObject {
                property real scale: root._v(["appearance", "anim", "durations", "scale"], 1)
                onScaleChanged: root._w(this, ["appearance", "anim", "durations", "scale"])
                readonly property int small: Math.trunc(TokenConfig.appearance.animDurations.small * scale)
                readonly property int normal: Math.trunc(TokenConfig.appearance.animDurations.normal * scale)
                readonly property int large: Math.trunc(TokenConfig.appearance.animDurations.large * scale)
                readonly property int extraLarge: Math.trunc(TokenConfig.appearance.animDurations.extraLarge * scale)
                readonly property int expressiveFastSpatial: Math.trunc(TokenConfig.appearance.animDurations.expressiveFastSpatial * scale)
                readonly property int expressiveDefaultSpatial: Math.trunc(TokenConfig.appearance.animDurations.expressiveDefaultSpatial * scale)
                readonly property int expressiveSlowSpatial: Math.trunc(TokenConfig.appearance.animDurations.expressiveSlowSpatial * scale)
                readonly property int expressiveFastEffects: Math.trunc(TokenConfig.appearance.animDurations.expressiveFastEffects * scale)
                readonly property int expressiveDefaultEffects: Math.trunc(TokenConfig.appearance.animDurations.expressiveDefaultEffects * scale)
                readonly property int expressiveSlowEffects: Math.trunc(TokenConfig.appearance.animDurations.expressiveSlowEffects * scale)
            }
        }
        readonly property QtObject transparency: QtObject {
            property bool enabled: root._v(["appearance", "transparency", "enabled"], false)
            onEnabledChanged: root._w(this, ["appearance", "transparency", "enabled"])
            property real base: root._v(["appearance", "transparency", "base"], 0.85)
            onBaseChanged: root._w(this, ["appearance", "transparency", "base"])
            property real layers: root._v(["appearance", "transparency", "layers"], 0.4)
            onLayersChanged: root._w(this, ["appearance", "transparency", "layers"])
        }
    }
    readonly property QtObject general: QtObject {
        property string logo: root._v(["general", "logo"], "")
        onLogoChanged: root._w(this, ["general", "logo"])
        property string language: root._v(["general", "language"], "")
        onLanguageChanged: root._w(this, ["general", "language"])
        property bool showOverFullscreen: root._v(["general", "showOverFullscreen"], false)
        onShowOverFullscreenChanged: root._w(this, ["general", "showOverFullscreen"])
        property real mediaGifSpeedAdjustment: root._v(["general", "mediaGifSpeedAdjustment"], 300)
        onMediaGifSpeedAdjustmentChanged: root._w(this, ["general", "mediaGifSpeedAdjustment"])
        property real sessionGifSpeed: root._v(["general", "sessionGifSpeed"], 0.7)
        onSessionGifSpeedChanged: root._w(this, ["general", "sessionGifSpeed"])
        readonly property QtObject apps: QtObject {
            property var terminal: root._v(["general", "apps", "terminal"], ["foot"])
            onTerminalChanged: root._w(this, ["general", "apps", "terminal"])
            property var audio: root._v(["general", "apps", "audio"], ["pwvucontrol"])
            onAudioChanged: root._w(this, ["general", "apps", "audio"])
            property var playback: root._v(["general", "apps", "playback"], ["mpv"])
            onPlaybackChanged: root._w(this, ["general", "apps", "playback"])
            property var explorer: root._v(["general", "apps", "explorer"], ["thunar"])
            onExplorerChanged: root._w(this, ["general", "apps", "explorer"])
        }
        readonly property QtObject idle: QtObject {
            property bool lockBeforeSleep: root._v(["general", "idle", "lockBeforeSleep"], true)
            onLockBeforeSleepChanged: root._w(this, ["general", "idle", "lockBeforeSleep"])
            property bool inhibitWhenAudio: root._v(["general", "idle", "inhibitWhenAudio"], true)
            onInhibitWhenAudioChanged: root._w(this, ["general", "idle", "inhibitWhenAudio"])
            property bool inhibitWhenCharging: root._v(["general", "idle", "inhibitWhenCharging"], false)
            onInhibitWhenChargingChanged: root._w(this, ["general", "idle", "inhibitWhenCharging"])
            readonly property ConfigList timeouts: ConfigList { store: root; path: ["general", "idle", "timeouts"]; fields: ({"enabled": true, "timeout": 300, "idleAction": null, "returnAction": null, "inhibitWhenAudio": false, "inhibitWhenCharging": false, "respectInhibitors": true}); defaults: [{"timeout": 180, "idleAction": "lock"}, {"timeout": 300, "idleAction": "dpms off", "returnAction": "dpms on"}, {"timeout": 600, "idleAction": ["suspendThenHibernate"]}] }
        }
        readonly property QtObject battery: QtObject {
            readonly property ConfigList warnLevels: ConfigList { store: root; path: ["general", "battery", "warnLevels"]; fields: ({"level": -1, "title": "", "message": "", "icon": "", "critical": false}); defaults: [{"level": 20, "title": "Low battery", "message": "You might want to plug in a charger", "icon": "battery_android_frame_2"}, {"level": 10, "title": "Did you see the previous message?", "message": "You should probably plug in a charger <b>now</b>", "icon": "battery_android_frame_1"}, {"level": 5, "title": "Critical battery level", "message": "PLUG THE CHARGER RIGHT NOW!!", "icon": "battery_android_alert", "critical": true}] }
            property int criticalLevel: root._v(["general", "battery", "criticalLevel"], 3)
            onCriticalLevelChanged: root._w(this, ["general", "battery", "criticalLevel"])
        }
    }
    readonly property QtObject background: QtObject {
        property bool enabled: root._v(["background", "enabled"], true)
        onEnabledChanged: root._w(this, ["background", "enabled"])
        property bool wallpaperEnabled: root._v(["background", "wallpaperEnabled"], true)
        onWallpaperEnabledChanged: root._w(this, ["background", "wallpaperEnabled"])
        property int wallpaperTransition: root._e(["background", "wallpaperTransition"], ["ChromaticBloom", "ColourDistance", "Crossfade", "Crosshatch", "Crosswarp", "Directional", "DirectionalWipe", "FadeColour", "Glitch", "GlitchDisplace", "HeatMelt", "InkSplash", "InkwellDrop", "Iris", "Morph", "ParametricGlitch", "Perlin", "Pixelate", "PixelfadeWave", "PlasmaFlow", "PolkaDotsCurtain", "PuzzleRight", "RandomSquares", "Smoke", "SoftWarpFade", "VoronoiShatter", "ZoomBlurPull"], 2)
        onWallpaperTransitionChanged: root._w(this, ["background", "wallpaperTransition"], ["ChromaticBloom", "ColourDistance", "Crossfade", "Crosshatch", "Crosswarp", "Directional", "DirectionalWipe", "FadeColour", "Glitch", "GlitchDisplace", "HeatMelt", "InkSplash", "InkwellDrop", "Iris", "Morph", "ParametricGlitch", "Perlin", "Pixelate", "PixelfadeWave", "PlasmaFlow", "PolkaDotsCurtain", "PuzzleRight", "RandomSquares", "Smoke", "SoftWarpFade", "VoronoiShatter", "ZoomBlurPull"])
        readonly property QtObject desktopClock: QtObject {
            property bool enabled: root._v(["background", "desktopClock", "enabled"], false)
            onEnabledChanged: root._w(this, ["background", "desktopClock", "enabled"])
            property real scale: root._v(["background", "desktopClock", "scale"], 1)
            onScaleChanged: root._w(this, ["background", "desktopClock", "scale"])
            property string position: root._v(["background", "desktopClock", "position"], "bottom-right")
            onPositionChanged: root._w(this, ["background", "desktopClock", "position"])
            property bool invertColors: root._v(["background", "desktopClock", "invertColors"], false)
            onInvertColorsChanged: root._w(this, ["background", "desktopClock", "invertColors"])
            readonly property QtObject background: QtObject {
                property bool enabled: root._v(["background", "desktopClock", "background", "enabled"], false)
                onEnabledChanged: root._w(this, ["background", "desktopClock", "background", "enabled"])
                property real opacity: root._v(["background", "desktopClock", "background", "opacity"], 0.7)
                onOpacityChanged: root._w(this, ["background", "desktopClock", "background", "opacity"])
                property bool blur: root._v(["background", "desktopClock", "background", "blur"], true)
                onBlurChanged: root._w(this, ["background", "desktopClock", "background", "blur"])
            }
            readonly property QtObject shadow: QtObject {
                property bool enabled: root._v(["background", "desktopClock", "shadow", "enabled"], true)
                onEnabledChanged: root._w(this, ["background", "desktopClock", "shadow", "enabled"])
                property real opacity: root._v(["background", "desktopClock", "shadow", "opacity"], 0.7)
                onOpacityChanged: root._w(this, ["background", "desktopClock", "shadow", "opacity"])
                property real blur: root._v(["background", "desktopClock", "shadow", "blur"], 0.4)
                onBlurChanged: root._w(this, ["background", "desktopClock", "shadow", "blur"])
            }
        }
        readonly property QtObject visualiser: QtObject {
            property bool enabled: root._v(["background", "visualiser", "enabled"], false)
            onEnabledChanged: root._w(this, ["background", "visualiser", "enabled"])
            property bool autoHide: root._v(["background", "visualiser", "autoHide"], true)
            onAutoHideChanged: root._w(this, ["background", "visualiser", "autoHide"])
            property bool blur: root._v(["background", "visualiser", "blur"], false)
            onBlurChanged: root._w(this, ["background", "visualiser", "blur"])
            property real rounding: root._v(["background", "visualiser", "rounding"], 1)
            onRoundingChanged: root._w(this, ["background", "visualiser", "rounding"])
            property real spacing: root._v(["background", "visualiser", "spacing"], 1)
            onSpacingChanged: root._w(this, ["background", "visualiser", "spacing"])
            property real centerGap: root._v(["background", "visualiser", "centerGap"], 0.2)
            onCenterGapChanged: root._w(this, ["background", "visualiser", "centerGap"])
        }
    }
    readonly property QtObject bar: QtObject {
        property bool persistent: root._v(["bar", "persistent"], true)
        onPersistentChanged: root._w(this, ["bar", "persistent"])
        property bool showOnHover: root._v(["bar", "showOnHover"], true)
        onShowOnHoverChanged: root._w(this, ["bar", "showOnHover"])
        property int dragThreshold: root._v(["bar", "dragThreshold"], 20)
        onDragThresholdChanged: root._w(this, ["bar", "dragThreshold"])
        readonly property QtObject scrollActions: QtObject {
            property bool workspaces: root._v(["bar", "scrollActions", "workspaces"], true)
            onWorkspacesChanged: root._w(this, ["bar", "scrollActions", "workspaces"])
            property bool volume: root._v(["bar", "scrollActions", "volume"], true)
            onVolumeChanged: root._w(this, ["bar", "scrollActions", "volume"])
            property bool brightness: root._v(["bar", "scrollActions", "brightness"], true)
            onBrightnessChanged: root._w(this, ["bar", "scrollActions", "brightness"])
        }
        readonly property QtObject popouts: QtObject {
            property bool activeWindow: root._v(["bar", "popouts", "activeWindow"], true)
            onActiveWindowChanged: root._w(this, ["bar", "popouts", "activeWindow"])
            property bool tray: root._v(["bar", "popouts", "tray"], true)
            onTrayChanged: root._w(this, ["bar", "popouts", "tray"])
            property bool statusIcons: root._v(["bar", "popouts", "statusIcons"], true)
            onStatusIconsChanged: root._w(this, ["bar", "popouts", "statusIcons"])
        }
        readonly property QtObject workspaces: QtObject {
            property int shown: root._v(["bar", "workspaces", "shown"], 5)
            onShownChanged: root._w(this, ["bar", "workspaces", "shown"])
            property bool activeIndicator: root._v(["bar", "workspaces", "activeIndicator"], true)
            onActiveIndicatorChanged: root._w(this, ["bar", "workspaces", "activeIndicator"])
            property bool occupiedBg: root._v(["bar", "workspaces", "occupiedBg"], false)
            onOccupiedBgChanged: root._w(this, ["bar", "workspaces", "occupiedBg"])
            property bool showUnoccupied: root._v(["bar", "workspaces", "showUnoccupied"], true)
            onShowUnoccupiedChanged: root._w(this, ["bar", "workspaces", "showUnoccupied"])
            property bool perMonitor: root._v(["bar", "workspaces", "perMonitor"], true)
            onPerMonitorChanged: root._w(this, ["bar", "workspaces", "perMonitor"])
            property bool showWindows: root._v(["bar", "workspaces", "showWindows"], true)
            onShowWindowsChanged: root._w(this, ["bar", "workspaces", "showWindows"])
            property bool showWindowsOnSpecialWorkspaces: root._v(["bar", "workspaces", "showWindowsOnSpecialWorkspaces"], true)
            onShowWindowsOnSpecialWorkspacesChanged: root._w(this, ["bar", "workspaces", "showWindowsOnSpecialWorkspaces"])
            property int maxWindowIcons: root._v(["bar", "workspaces", "maxWindowIcons"], 5)
            onMaxWindowIconsChanged: root._w(this, ["bar", "workspaces", "maxWindowIcons"])
            property bool activeTrail: root._v(["bar", "workspaces", "activeTrail"], true)
            onActiveTrailChanged: root._w(this, ["bar", "workspaces", "activeTrail"])
            property int displayType: root._e(["bar", "workspaces", "displayType"], ["Shapes", "Text", "Icons"], 0)
            onDisplayTypeChanged: root._w(this, ["bar", "workspaces", "displayType"], ["Shapes", "Text", "Icons"])
            property int specialDisplayType: root._e(["bar", "workspaces", "specialDisplayType"], ["Shapes", "Text", "Icons"], 2)
            onSpecialDisplayTypeChanged: root._w(this, ["bar", "workspaces", "specialDisplayType"], ["Shapes", "Text", "Icons"])
            property string label: root._v(["bar", "workspaces", "label"], "  ")
            onLabelChanged: root._w(this, ["bar", "workspaces", "label"])
            property string occupiedLabel: root._v(["bar", "workspaces", "occupiedLabel"], "󰮯")
            onOccupiedLabelChanged: root._w(this, ["bar", "workspaces", "occupiedLabel"])
            property string activeLabel: root._v(["bar", "workspaces", "activeLabel"], "󰮯")
            onActiveLabelChanged: root._w(this, ["bar", "workspaces", "activeLabel"])
            property int capitalisation: root._e(["bar", "workspaces", "capitalisation"], ["Preserve", "Upper", "Lower"], 0)
            onCapitalisationChanged: root._w(this, ["bar", "workspaces", "capitalisation"], ["Preserve", "Upper", "Lower"])
            readonly property ConfigList workspaceIcons: ConfigList { store: root; path: ["bar", "workspaces", "workspaceIcons"]; fields: ({"name": "", "regex": "", "flags": "", "icon": ""}); defaults: [] }
            readonly property ConfigList specialWorkspaceIcons: ConfigList { store: root; path: ["bar", "workspaces", "specialWorkspaceIcons"]; fields: ({"name": "", "regex": "", "flags": "", "icon": ""}); defaults: [{"name": "special", "icon": "star"}, {"name": "communication", "icon": "forum"}, {"name": "music", "icon": "music_cast"}, {"name": "todo", "icon": "checklist"}, {"name": "sysmon", "icon": "monitor_heart"}] }
            property var ignoredTags: root._v(["bar", "workspaces", "ignoredTags"], ["hide_in_bar", "xwl_popup"])
            onIgnoredTagsChanged: root._w(this, ["bar", "workspaces", "ignoredTags"])
            readonly property ConfigList windowIcons: ConfigList { store: root; path: ["bar", "workspaces", "windowIcons"]; fields: ({"name": "", "regex": "", "flags": "", "icon": ""}); defaults: [{"regex": "steam(_app_(default|[0-9]+))?", "icon": "sports_esports"}] }
        }
        readonly property QtObject activeWindow: QtObject {
            property bool compact: root._v(["bar", "activeWindow", "compact"], false)
            onCompactChanged: root._w(this, ["bar", "activeWindow", "compact"])
            property bool inverted: root._v(["bar", "activeWindow", "inverted"], false)
            onInvertedChanged: root._w(this, ["bar", "activeWindow", "inverted"])
            property bool showOnHover: root._v(["bar", "activeWindow", "showOnHover"], true)
            onShowOnHoverChanged: root._w(this, ["bar", "activeWindow", "showOnHover"])
        }
        readonly property QtObject tray: QtObject {
            property bool background: root._v(["bar", "tray", "background"], false)
            onBackgroundChanged: root._w(this, ["bar", "tray", "background"])
            property bool recolour: root._v(["bar", "tray", "recolour"], false)
            onRecolourChanged: root._w(this, ["bar", "tray", "recolour"])
            property bool compact: root._v(["bar", "tray", "compact"], false)
            onCompactChanged: root._w(this, ["bar", "tray", "compact"])
            readonly property ConfigList iconSubs: ConfigList { store: root; path: ["bar", "tray", "iconSubs"]; fields: ({"id": "", "icon": "", "image": ""}); defaults: [] }
            property var hiddenIcons: root._v(["bar", "tray", "hiddenIcons"], [])
            onHiddenIconsChanged: root._w(this, ["bar", "tray", "hiddenIcons"])
        }
        readonly property QtObject clock: QtObject {
            property bool background: root._v(["bar", "clock", "background"], false)
            onBackgroundChanged: root._w(this, ["bar", "clock", "background"])
            property bool showDate: root._v(["bar", "clock", "showDate"], false)
            onShowDateChanged: root._w(this, ["bar", "clock", "showDate"])
            property bool showIcon: root._v(["bar", "clock", "showIcon"], true)
            onShowIconChanged: root._w(this, ["bar", "clock", "showIcon"])
            property bool showSeconds: root._v(["bar", "clock", "showSeconds"], false)
            onShowSecondsChanged: root._w(this, ["bar", "clock", "showSeconds"])
        }
        readonly property ConfigList statusIcons: ConfigList { store: root; path: ["bar", "statusIcons"]; fields: ({"id": "", "enabled": true}); defaults: [{"id": "lockStatus", "enabled": true}, {"id": "audio", "enabled": false}, {"id": "microphone", "enabled": false}, {"id": "kbLayout", "enabled": false}, {"id": "network", "enabled": true}, {"id": "bluetooth", "enabled": true}, {"id": "battery", "enabled": true}] }
        readonly property ConfigList entries: ConfigList { store: root; path: ["bar", "entries"]; fields: ({"id": "", "enabled": true}); defaults: [{"id": "logo", "enabled": true}, {"id": "workspaces", "enabled": true}, {"id": "spacer", "enabled": true}, {"id": "activeWindow", "enabled": true}, {"id": "spacer", "enabled": true}, {"id": "tray", "enabled": true}, {"id": "clock", "enabled": true}, {"id": "statusIcons", "enabled": true}, {"id": "power", "enabled": true}] }
        property var excludedScreens: root._v(["bar", "excludedScreens"], [])
        onExcludedScreensChanged: root._w(this, ["bar", "excludedScreens"])
    }
    readonly property QtObject border: QtObject {
        property int thickness: root._v(["border", "thickness"], 10)
        onThicknessChanged: root._w(this, ["border", "thickness"])
        property int rounding: root._v(["border", "rounding"], 25)
        onRoundingChanged: root._w(this, ["border", "rounding"])
        property int smoothing: root._v(["border", "smoothing"], 20)
        onSmoothingChanged: root._w(this, ["border", "smoothing"])
        property int screenRounding: root._v(["border", "screenRounding"], 0)
        onScreenRoundingChanged: root._w(this, ["border", "screenRounding"])
        readonly property int minThickness: 2
        readonly property int clampedThickness: Math.max(minThickness, thickness)
    }
    readonly property QtObject dashboard: QtObject {
        property bool enabled: root._v(["dashboard", "enabled"], true)
        onEnabledChanged: root._w(this, ["dashboard", "enabled"])
        property bool showOnHover: root._v(["dashboard", "showOnHover"], true)
        onShowOnHoverChanged: root._w(this, ["dashboard", "showOnHover"])
        property bool showDashboard: root._v(["dashboard", "showDashboard"], true)
        onShowDashboardChanged: root._w(this, ["dashboard", "showDashboard"])
        property bool showMedia: root._v(["dashboard", "showMedia"], true)
        onShowMediaChanged: root._w(this, ["dashboard", "showMedia"])
        property bool showPerformance: root._v(["dashboard", "showPerformance"], true)
        onShowPerformanceChanged: root._w(this, ["dashboard", "showPerformance"])
        property bool showWeather: root._v(["dashboard", "showWeather"], true)
        onShowWeatherChanged: root._w(this, ["dashboard", "showWeather"])
        property bool showClockSeconds: root._v(["dashboard", "showClockSeconds"], false)
        onShowClockSecondsChanged: root._w(this, ["dashboard", "showClockSeconds"])
        property int mediaUpdateInterval: root._v(["dashboard", "mediaUpdateInterval"], 500)
        onMediaUpdateIntervalChanged: root._w(this, ["dashboard", "mediaUpdateInterval"])
        property int resourceUpdateInterval: root._v(["dashboard", "resourceUpdateInterval"], 1000)
        onResourceUpdateIntervalChanged: root._w(this, ["dashboard", "resourceUpdateInterval"])
        property int dragThreshold: root._v(["dashboard", "dragThreshold"], 50)
        onDragThresholdChanged: root._w(this, ["dashboard", "dragThreshold"])
        readonly property QtObject performance: QtObject {
            property bool showBattery: root._v(["dashboard", "performance", "showBattery"], true)
            onShowBatteryChanged: root._w(this, ["dashboard", "performance", "showBattery"])
            property bool showGpu: root._v(["dashboard", "performance", "showGpu"], true)
            onShowGpuChanged: root._w(this, ["dashboard", "performance", "showGpu"])
            property bool showCpu: root._v(["dashboard", "performance", "showCpu"], true)
            onShowCpuChanged: root._w(this, ["dashboard", "performance", "showCpu"])
            property bool showMemory: root._v(["dashboard", "performance", "showMemory"], true)
            onShowMemoryChanged: root._w(this, ["dashboard", "performance", "showMemory"])
            property bool showStorage: root._v(["dashboard", "performance", "showStorage"], true)
            onShowStorageChanged: root._w(this, ["dashboard", "performance", "showStorage"])
            property bool showNetwork: root._v(["dashboard", "performance", "showNetwork"], true)
            onShowNetworkChanged: root._w(this, ["dashboard", "performance", "showNetwork"])
        }
    }
    readonly property QtObject launcher: QtObject {
        property bool enabled: root._v(["launcher", "enabled"], true)
        onEnabledChanged: root._w(this, ["launcher", "enabled"])
        property bool showOnHover: root._v(["launcher", "showOnHover"], false)
        onShowOnHoverChanged: root._w(this, ["launcher", "showOnHover"])
        property int maxShown: root._v(["launcher", "maxShown"], 7)
        onMaxShownChanged: root._w(this, ["launcher", "maxShown"])
        property int maxWallpapers: root._v(["launcher", "maxWallpapers"], 9)
        onMaxWallpapersChanged: root._w(this, ["launcher", "maxWallpapers"])
        property string specialPrefix: root._v(["launcher", "specialPrefix"], "@")
        onSpecialPrefixChanged: root._w(this, ["launcher", "specialPrefix"])
        property string actionPrefix: root._v(["launcher", "actionPrefix"], ">")
        onActionPrefixChanged: root._w(this, ["launcher", "actionPrefix"])
        property bool enableDangerousActions: root._v(["launcher", "enableDangerousActions"], false)
        onEnableDangerousActionsChanged: root._w(this, ["launcher", "enableDangerousActions"])
        property int dragThreshold: root._v(["launcher", "dragThreshold"], 50)
        onDragThresholdChanged: root._w(this, ["launcher", "dragThreshold"])
        property bool vimKeybinds: root._v(["launcher", "vimKeybinds"], false)
        onVimKeybindsChanged: root._w(this, ["launcher", "vimKeybinds"])
        property var favouriteApps: root._v(["launcher", "favouriteApps"], [])
        onFavouriteAppsChanged: root._w(this, ["launcher", "favouriteApps"])
        property var hiddenApps: root._v(["launcher", "hiddenApps"], [])
        onHiddenAppsChanged: root._w(this, ["launcher", "hiddenApps"])
        readonly property QtObject useFuzzy: QtObject {
            property bool apps: root._v(["launcher", "useFuzzy", "apps"], false)
            onAppsChanged: root._w(this, ["launcher", "useFuzzy", "apps"])
            property bool actions: root._v(["launcher", "useFuzzy", "actions"], false)
            onActionsChanged: root._w(this, ["launcher", "useFuzzy", "actions"])
            property bool schemes: root._v(["launcher", "useFuzzy", "schemes"], false)
            onSchemesChanged: root._w(this, ["launcher", "useFuzzy", "schemes"])
            property bool variants: root._v(["launcher", "useFuzzy", "variants"], false)
            onVariantsChanged: root._w(this, ["launcher", "useFuzzy", "variants"])
            property bool wallpapers: root._v(["launcher", "useFuzzy", "wallpapers"], false)
            onWallpapersChanged: root._w(this, ["launcher", "useFuzzy", "wallpapers"])
        }
        readonly property ConfigList actions: ConfigList { store: root; path: ["launcher", "actions"]; fields: ({"enabled": true, "name": "", "icon": "", "description": "", "command": [], "dangerous": false}); defaults: [{"name": "Calculator", "icon": "calculate", "description": "Do simple maths equations (powered by Qalc)", "command": ["autocomplete", "calc"]}, {"name": "Scheme", "icon": "palette", "description": "Change the current colour scheme", "command": ["autocomplete", "scheme"]}, {"name": "Wallpaper", "icon": "image", "description": "Change the current wallpaper", "command": ["autocomplete", "wallpaper"]}, {"name": "Variant", "icon": "colors", "description": "Change the current scheme variant", "command": ["autocomplete", "variant"]}, {"name": "Random", "icon": "casino", "description": "Switch to a random wallpaper", "command": ["ryogami", "wallpaper", "random"]}, {"name": "Light", "icon": "light_mode", "description": "Change the scheme to light mode", "command": ["setMode", "light"]}, {"name": "Dark", "icon": "dark_mode", "description": "Change the scheme to dark mode", "command": ["setMode", "dark"]}, {"name": "Shutdown", "icon": "power_settings_new", "description": "Shutdown the system", "command": ["poweroff"], "dangerous": true}, {"name": "Reboot", "icon": "cached", "description": "Reboot the system", "command": ["reboot"], "dangerous": true}, {"name": "Logout", "icon": "exit_to_app", "description": "Log out of the current session", "command": ["logout"], "dangerous": true}, {"name": "Lock", "icon": "lock", "description": "Lock the current session", "command": ["ryoku-shell", "lock"]}, {"name": "Sleep", "icon": "bedtime", "description": "Suspend then hibernate", "command": ["suspendThenHibernate"]}, {"name": "Settings", "icon": "settings", "description": "Configure the shell", "command": ["qs", "ipc", "call", "shell", "openSurface", "", "settings"]}] }
    }
    readonly property QtObject lock: QtObject {
        property bool enabled: root._v(["lock", "enabled"], true)
        onEnabledChanged: root._w(this, ["lock", "enabled"])
        property bool hidden: root._v(["lock", "hidden"], false)
        onHiddenChanged: root._w(this, ["lock", "hidden"])
        property bool useWallpaper: root._v(["lock", "useWallpaper"], false)
        onUseWallpaperChanged: root._w(this, ["lock", "useWallpaper"])
        property bool recolourLogo: root._v(["lock", "recolourLogo"], true)
        onRecolourLogoChanged: root._w(this, ["lock", "recolourLogo"])
        property bool enableFprint: root._v(["lock", "enableFprint"], true)
        onEnableFprintChanged: root._w(this, ["lock", "enableFprint"])
        property int maxFprintTries: root._v(["lock", "maxFprintTries"], 3)
        onMaxFprintTriesChanged: root._w(this, ["lock", "maxFprintTries"])
        property bool enableFaceAuth: root._v(["lock", "enableFaceAuth"], true)
        onEnableFaceAuthChanged: root._w(this, ["lock", "enableFaceAuth"])
        property int faceAuthProvider: root._e(["lock", "faceAuthProvider"], ["Howdy", "Visage"], 0)
        onFaceAuthProviderChanged: root._w(this, ["lock", "faceAuthProvider"], ["Howdy", "Visage"])
        property int maxFaceAuthTries: root._v(["lock", "maxFaceAuthTries"], 3)
        onMaxFaceAuthTriesChanged: root._w(this, ["lock", "maxFaceAuthTries"])
        property bool triggerFaceAuthOnWake: root._v(["lock", "triggerFaceAuthOnWake"], true)
        onTriggerFaceAuthOnWakeChanged: root._w(this, ["lock", "triggerFaceAuthOnWake"])
        property bool hideNotifs: root._v(["lock", "hideNotifs"], false)
        onHideNotifsChanged: root._w(this, ["lock", "hideNotifs"])
        property bool enableSessionControls: root._v(["lock", "enableSessionControls"], false)
        onEnableSessionControlsChanged: root._w(this, ["lock", "enableSessionControls"])
    }
    readonly property QtObject nexus: QtObject {
        property int wallpapersPerRow: root._v(["nexus", "wallpapersPerRow"], 4)
        onWallpapersPerRowChanged: root._w(this, ["nexus", "wallpapersPerRow"])
        property int maxNetworksShown: root._v(["nexus", "maxNetworksShown"], 5)
        onMaxNetworksShownChanged: root._w(this, ["nexus", "maxNetworksShown"])
        property int networkRescanInterval: root._v(["nexus", "networkRescanInterval"], 15000)
        onNetworkRescanIntervalChanged: root._w(this, ["nexus", "networkRescanInterval"])
    }
    readonly property QtObject notifs: QtObject {
        property bool expire: root._v(["notifs", "expire"], true)
        onExpireChanged: root._w(this, ["notifs", "expire"])
        property int fullscreen: root._e(["notifs", "fullscreen"], ["On", "Off"], 0)
        onFullscreenChanged: root._w(this, ["notifs", "fullscreen"], ["On", "Off"])
        property int defaultExpireTimeout: root._v(["notifs", "defaultExpireTimeout"], 5000)
        onDefaultExpireTimeoutChanged: root._w(this, ["notifs", "defaultExpireTimeout"])
        property int fullscreenExpireTimeout: root._v(["notifs", "fullscreenExpireTimeout"], 2000)
        onFullscreenExpireTimeoutChanged: root._w(this, ["notifs", "fullscreenExpireTimeout"])
        property real clearThreshold: root._v(["notifs", "clearThreshold"], 0.3)
        onClearThresholdChanged: root._w(this, ["notifs", "clearThreshold"])
        property int expandThreshold: root._v(["notifs", "expandThreshold"], 20)
        onExpandThresholdChanged: root._w(this, ["notifs", "expandThreshold"])
        property bool actionOnClick: root._v(["notifs", "actionOnClick"], false)
        onActionOnClickChanged: root._w(this, ["notifs", "actionOnClick"])
        property int groupPreviewNum: root._v(["notifs", "groupPreviewNum"], 3)
        onGroupPreviewNumChanged: root._w(this, ["notifs", "groupPreviewNum"])
        property bool openExpanded: root._v(["notifs", "openExpanded"], false)
        onOpenExpandedChanged: root._w(this, ["notifs", "openExpanded"])
    }
    readonly property QtObject osd: QtObject {
        property bool enabled: root._v(["osd", "enabled"], true)
        onEnabledChanged: root._w(this, ["osd", "enabled"])
        property int hideDelay: root._v(["osd", "hideDelay"], 2000)
        onHideDelayChanged: root._w(this, ["osd", "hideDelay"])
        property bool enableBrightness: root._v(["osd", "enableBrightness"], true)
        onEnableBrightnessChanged: root._w(this, ["osd", "enableBrightness"])
        property bool enableMicrophone: root._v(["osd", "enableMicrophone"], false)
        onEnableMicrophoneChanged: root._w(this, ["osd", "enableMicrophone"])
        property bool showOnHover: root._v(["osd", "showOnHover"], true)
        onShowOnHoverChanged: root._w(this, ["osd", "showOnHover"])
    }
    readonly property QtObject services: QtObject {
        property string weatherLocation: root._v(["services", "weatherLocation"], "")
        onWeatherLocationChanged: root._w(this, ["services", "weatherLocation"])
        property int weatherUnits: root._e(["services", "weatherUnits"], ["Auto", "Celsius", "Fahrenheit", "Kelvin"], 0)
        onWeatherUnitsChanged: root._w(this, ["services", "weatherUnits"], ["Auto", "Celsius", "Fahrenheit", "Kelvin"])
        property int sensorUnits: root._e(["services", "sensorUnits"], ["Auto", "Celsius", "Fahrenheit", "Kelvin"], 1)
        onSensorUnitsChanged: root._w(this, ["services", "sensorUnits"], ["Auto", "Celsius", "Fahrenheit", "Kelvin"])
        property int dataUnits: root._e(["services", "dataUnits"], ["Binary", "Decimal"], 0)
        onDataUnitsChanged: root._w(this, ["services", "dataUnits"], ["Binary", "Decimal"])
        property int clockFormat: root._e(["services", "clockFormat"], ["Auto", "TwelveHour", "TwentyFourHour"], 0)
        onClockFormatChanged: root._w(this, ["services", "clockFormat"], ["Auto", "TwelveHour", "TwentyFourHour"])
        property int gpuType: root._e(["services", "gpuType"], ["Auto", "Nvidia", "Generic", "None"], 0)
        onGpuTypeChanged: root._w(this, ["services", "gpuType"], ["Auto", "Nvidia", "Generic", "None"])
        property int visualiserBars: root._v(["services", "visualiserBars"], 60)
        onVisualiserBarsChanged: root._w(this, ["services", "visualiserBars"])
        property real audioIncrement: root._v(["services", "audioIncrement"], 0.1)
        onAudioIncrementChanged: root._w(this, ["services", "audioIncrement"])
        property real brightnessIncrement: root._v(["services", "brightnessIncrement"], 0.1)
        onBrightnessIncrementChanged: root._w(this, ["services", "brightnessIncrement"])
        property real maxVolume: root._v(["services", "maxVolume"], 1)
        onMaxVolumeChanged: root._w(this, ["services", "maxVolume"])
        property bool smartScheme: root._v(["services", "smartScheme"], true)
        onSmartSchemeChanged: root._w(this, ["services", "smartScheme"])
        property string defaultPlayer: root._v(["services", "defaultPlayer"], "Spotify")
        onDefaultPlayerChanged: root._w(this, ["services", "defaultPlayer"])
        readonly property ConfigList playerAliases: ConfigList { store: root; path: ["services", "playerAliases"]; fields: ({"from": "", "to": ""}); defaults: [{"from": "com.github.th_ch.youtube_music", "to": "YT Music"}] }
        property int lyricsBackend: root._e(["services", "lyricsBackend"], ["Auto", "Local", "LRCLIB", "NetEase"], 0)
        onLyricsBackendChanged: root._w(this, ["services", "lyricsBackend"], ["Auto", "Local", "LRCLIB", "NetEase"])
    }
    readonly property QtObject session: QtObject {
        property bool enabled: root._v(["session", "enabled"], true)
        onEnabledChanged: root._w(this, ["session", "enabled"])
        property int dragThreshold: root._v(["session", "dragThreshold"], 30)
        onDragThresholdChanged: root._w(this, ["session", "dragThreshold"])
        property bool vimKeybinds: root._v(["session", "vimKeybinds"], false)
        onVimKeybindsChanged: root._w(this, ["session", "vimKeybinds"])
        readonly property QtObject icons: QtObject {
            property string logout: root._v(["session", "icons", "logout"], "logout")
            onLogoutChanged: root._w(this, ["session", "icons", "logout"])
            property string shutdown: root._v(["session", "icons", "shutdown"], "power_settings_new")
            onShutdownChanged: root._w(this, ["session", "icons", "shutdown"])
            property string hibernate: root._v(["session", "icons", "hibernate"], "downloading")
            onHibernateChanged: root._w(this, ["session", "icons", "hibernate"])
            property string reboot: root._v(["session", "icons", "reboot"], "cached")
            onRebootChanged: root._w(this, ["session", "icons", "reboot"])
        }
        readonly property QtObject commands: QtObject {
            property var logout: root._v(["session", "commands", "logout"], ["logout"])
            onLogoutChanged: root._w(this, ["session", "commands", "logout"])
            property var shutdown: root._v(["session", "commands", "shutdown"], ["poweroff"])
            onShutdownChanged: root._w(this, ["session", "commands", "shutdown"])
            property var hibernate: root._v(["session", "commands", "hibernate"], ["hibernate"])
            onHibernateChanged: root._w(this, ["session", "commands", "hibernate"])
            property var reboot: root._v(["session", "commands", "reboot"], ["reboot"])
            onRebootChanged: root._w(this, ["session", "commands", "reboot"])
        }
        property bool showOnHover: root._v(["session", "showOnHover"], false)
        onShowOnHoverChanged: root._w(this, ["session", "showOnHover"])
    }
    readonly property QtObject sidebar: QtObject {
        property bool enabled: root._v(["sidebar", "enabled"], true)
        onEnabledChanged: root._w(this, ["sidebar", "enabled"])
        property bool showOnHover: root._v(["sidebar", "showOnHover"], false)
        onShowOnHoverChanged: root._w(this, ["sidebar", "showOnHover"])
        property int minHoverThreshold: root._v(["sidebar", "minHoverThreshold"], 200)
        onMinHoverThresholdChanged: root._w(this, ["sidebar", "minHoverThreshold"])
        property int dragThreshold: root._v(["sidebar", "dragThreshold"], 80)
        onDragThresholdChanged: root._w(this, ["sidebar", "dragThreshold"])
    }
    readonly property QtObject utilities: QtObject {
        property bool enabled: root._v(["utilities", "enabled"], true)
        onEnabledChanged: root._w(this, ["utilities", "enabled"])
        property int maxToasts: root._v(["utilities", "maxToasts"], 4)
        onMaxToastsChanged: root._w(this, ["utilities", "maxToasts"])
        property bool showOnHover: root._v(["utilities", "showOnHover"], true)
        onShowOnHoverChanged: root._w(this, ["utilities", "showOnHover"])
        readonly property QtObject cards: QtObject {
            property bool keepAwake: root._v(["utilities", "cards", "keepAwake"], true)
            onKeepAwakeChanged: root._w(this, ["utilities", "cards", "keepAwake"])
            property bool recorder: root._v(["utilities", "cards", "recorder"], true)
            onRecorderChanged: root._w(this, ["utilities", "cards", "recorder"])
            property bool quickToggles: root._v(["utilities", "cards", "quickToggles"], true)
            onQuickTogglesChanged: root._w(this, ["utilities", "cards", "quickToggles"])
        }
        readonly property QtObject toasts: QtObject {
            property string fullscreen: root._v(["utilities", "toasts", "fullscreen"], "off")
            onFullscreenChanged: root._w(this, ["utilities", "toasts", "fullscreen"])
            property bool configLoaded: root._v(["utilities", "toasts", "configLoaded"], true)
            onConfigLoadedChanged: root._w(this, ["utilities", "toasts", "configLoaded"])
            property bool chargingChanged: root._v(["utilities", "toasts", "chargingChanged"], true)
            onChargingChangedChanged: root._w(this, ["utilities", "toasts", "chargingChanged"])
            property bool gameModeChanged: root._v(["utilities", "toasts", "gameModeChanged"], true)
            onGameModeChangedChanged: root._w(this, ["utilities", "toasts", "gameModeChanged"])
            property bool dndChanged: root._v(["utilities", "toasts", "dndChanged"], true)
            onDndChangedChanged: root._w(this, ["utilities", "toasts", "dndChanged"])
            property bool audioOutputChanged: root._v(["utilities", "toasts", "audioOutputChanged"], true)
            onAudioOutputChangedChanged: root._w(this, ["utilities", "toasts", "audioOutputChanged"])
            property bool audioInputChanged: root._v(["utilities", "toasts", "audioInputChanged"], true)
            onAudioInputChangedChanged: root._w(this, ["utilities", "toasts", "audioInputChanged"])
            property bool capsLockChanged: root._v(["utilities", "toasts", "capsLockChanged"], true)
            onCapsLockChangedChanged: root._w(this, ["utilities", "toasts", "capsLockChanged"])
            property bool numLockChanged: root._v(["utilities", "toasts", "numLockChanged"], true)
            onNumLockChangedChanged: root._w(this, ["utilities", "toasts", "numLockChanged"])
            property bool kbLayoutChanged: root._v(["utilities", "toasts", "kbLayoutChanged"], true)
            onKbLayoutChangedChanged: root._w(this, ["utilities", "toasts", "kbLayoutChanged"])
            property bool kbLimit: root._v(["utilities", "toasts", "kbLimit"], true)
            onKbLimitChanged: root._w(this, ["utilities", "toasts", "kbLimit"])
            property bool vpnChanged: root._v(["utilities", "toasts", "vpnChanged"], true)
            onVpnChangedChanged: root._w(this, ["utilities", "toasts", "vpnChanged"])
            property bool nowPlaying: root._v(["utilities", "toasts", "nowPlaying"], false)
            onNowPlayingChanged: root._w(this, ["utilities", "toasts", "nowPlaying"])
        }
        readonly property QtObject vpn: QtObject {
            property bool enabled: root._v(["utilities", "vpn", "enabled"], false)
            onEnabledChanged: root._w(this, ["utilities", "vpn", "enabled"])
            readonly property ConfigList provider: ConfigList { store: root; path: ["utilities", "vpn", "provider"]; fields: ({"id": "", "name": "", "displayName": "", "interface": "", "connectCmd": [], "disconnectCmd": []}); defaults: [] }
            property string selectedProvider: root._v(["utilities", "vpn", "selectedProvider"], "")
            onSelectedProviderChanged: root._w(this, ["utilities", "vpn", "selectedProvider"])
        }
        readonly property QtObject gameMode: QtObject {
            property var options: root._v(["utilities", "gameMode", "options"], {"animations:enabled": 0, "decoration:shadow:enabled": 0, "decoration:blur:enabled": 0, "general:gaps_in": 0, "general:gaps_out": 0, "general:border_size": 1, "decoration:rounding": 0, "general:allow_tearing": 1})
            onOptionsChanged: root._w(this, ["utilities", "gameMode", "options"])
        }
        readonly property ConfigList quickToggles: ConfigList { store: root; path: ["utilities", "quickToggles"]; fields: ({"id": "", "enabled": true}); defaults: [{"id": "wifi", "enabled": true}, {"id": "bluetooth", "enabled": true}, {"id": "mic", "enabled": true}, {"id": "settings", "enabled": true}, {"id": "gameMode", "enabled": true}, {"id": "wallpaperPlaying", "enabled": true}, {"id": "dnd", "enabled": true}, {"id": "vpn", "enabled": false}] }
    }
    readonly property QtObject paths: QtObject {
        property string wallpaperDir: root._v(["paths", "wallpaperDir"], root._std(StandardPaths.PicturesLocation) + "/Wallpapers")
        onWallpaperDirChanged: root._w(this, ["paths", "wallpaperDir"])
        property string lyricsDir: root._v(["paths", "lyricsDir"], root._std(StandardPaths.MusicLocation) + "/Lyrics/")
        onLyricsDirChanged: root._w(this, ["paths", "lyricsDir"])
        property string sessionGif: root._v(["paths", "sessionGif"], "root:/assets/kurukuru.gif")
        onSessionGifChanged: root._w(this, ["paths", "sessionGif"])
        property string mediaGif: root._v(["paths", "mediaGif"], "root:/assets/bongocat.gif")
        onMediaGifChanged: root._w(this, ["paths", "mediaGif"])
        property string noNotifsPic: root._v(["paths", "noNotifsPic"], "root:/assets/dino.png")
        onNoNotifsPicChanged: root._w(this, ["paths", "noNotifsPic"])
        property string lockNoNotifsPic: root._v(["paths", "lockNoNotifsPic"], "root:/assets/dino.png")
        onLockNoNotifsPicChanged: root._w(this, ["paths", "lockNoNotifsPic"])
    }
}
