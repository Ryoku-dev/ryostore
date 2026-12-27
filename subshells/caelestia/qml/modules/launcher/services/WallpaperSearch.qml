pragma Singleton

import QtQuick
import "../../../config"
import "../../../port/core/Scheme"
import "../../../utils"

Searcher {
    id: searcher

    list: Wallpapers.model.entries
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })
}
