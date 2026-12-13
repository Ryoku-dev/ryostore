pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import Ryoku.Ui.Singletons
import "PythonOpts.js" as PythonOpts

// Options for the Python snake: Serpantinum's "fill screen" (the face takes the
// whole output, pinned to its top-left corner at natural scale), the snake's
// length and its speed.
Column {
    id: opts

    property string widget: ""
    property var config: null
    width: parent ? parent.width : 0
    spacing: Tokens.s1

    readonly property var store: PythonOpts.read(opts.config, opts.widget)
    readonly property bool fillScreen: opts.store.fillScreen === true
    readonly property real snakeLength: Number(opts.store.snakeLength ?? 48)
    readonly property real snakeSpeed: Number(opts.store.snakeSpeed ?? 1)

    function setFill(on) {
        if (!opts.config)
            return;
        const o = PythonOpts.read(opts.config, opts.widget);
        o.fillScreen = on;
        const values = {};
        values[opts.widget + "Opts"] = JSON.stringify(o);
        if (on) {
            values[opts.widget + "Anchor"] = "free";
            values[opts.widget + "X"] = 0;
            values[opts.widget + "Y"] = 0;
            values[opts.widget + "Scale"] = 1;
        }
        opts.config.setMany(values);
    }

    MenuSection {
        label: I18n.tr("Layout")
        gloss: "配置"
    }
    MenuRow {
        label: I18n.tr("Fill the screen")
        value: opts.fillScreen ? I18n.tr("On") : I18n.tr("Off")
        on: opts.fillScreen
        closeOnTrigger: false
        onTriggered: opts.setFill(!opts.fillScreen)
    }

    MenuSection {
        label: I18n.tr("Snake")
        gloss: "大蛇"
    }
    MenuSlider {
        id: length
        label: I18n.tr("Length")
        from: 16
        to: 96
        step: 4
        decimals: 0
        value: opts.snakeLength
        valueText: Math.round(length.value).toString()
        onReleased: (v) => PythonOpts.put(opts.config, opts.widget, "snakeLength", Math.round(v))
    }
    MenuSlider {
        id: speed
        label: I18n.tr("Speed")
        from: 0.25
        to: 3
        step: 0.25
        value: opts.snakeSpeed
        valueText: Number(speed.value).toFixed(2) + "×"
        onReleased: (v) => PythonOpts.put(opts.config, opts.widget, "snakeSpeed", v)
    }
}
