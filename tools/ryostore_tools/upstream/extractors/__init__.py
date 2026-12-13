"""Static extractors behind `derive`: each reads upstream source, never runs it."""
from . import (
    ambxst_colour_schemes, ambxst_config_settings, ambxst_preset_dirs, caelestia_schemes, components, end4pc_widgets,
    hakuspace_accents, ii_named_schemes, ii_themes, ii_widgets, inir_themes, inir_widgets, iris_looks, macshell_accents,
    macshell_widgets, minflair_theme, omarchy_themes, palettes, presets, scheme_presets, serpantinum,
)

EXTRACTORS = {
    "ii-widgets-registry": ii_widgets,
    "serpantinum-widget-registry": serpantinum,
    "inir-widgets-list": inir_widgets,
    "macshell-widgets": macshell_widgets,
    "macshell-accents": macshell_accents,
    "omarchy-themes": omarchy_themes,
    "json-palettes": palettes,
    "json-presets": presets,
    "component-folders": components,
    "minflair-theme": minflair_theme,
    "ii-m3-themes": ii_themes,
    "end4pc-widgets-loader": end4pc_widgets,
    "ii-named-schemes": ii_named_schemes,
    "ambxst-colour-schemes": ambxst_colour_schemes,
    "ambxst-preset-dirs": ambxst_preset_dirs,
    "ambxst-config-settings": ambxst_config_settings,
    "inir-theme-presets": inir_themes,
    "hakuspace-accents": hakuspace_accents,
    "caelestia-schemes": caelestia_schemes,
    "scheme-presets": scheme_presets,
    "iris-looks": iris_looks,
}
