pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../../../../config"
import "../../../../port/core"
import "../../../../port/i18n"

// Upstream's model over Ryoku's window service: every layout but the active one.
Item {
    id: root

    property alias visibleModel: visibleModel
    property string activeLabel
    property int activeIndex: -1
    property var names: ({})
    property bool notified: false

    function start(): void {
        refresh();
    }

    // The service gives layout codes or names, and the active layout by name.
    function refresh(): void {
        const layouts = [...new Set(Wm.keyboardLayouts)];
        const labels = layouts.map(l => names[l] ? Tr.trCtx("%1 - %2", "keyboard layout code and name").arg(l.toUpperCase()).arg(names[l]) : l);
        activeIndex = layouts.findIndex(l => l === Wm.keyboardLayout || names[l] === Wm.keyboardLayout);
        if (activeIndex < 0 && layouts.length === 1)
            activeIndex = 0;
        activeLabel = labels[activeIndex] ?? Wm.keyboardLayout;

        visibleModel.clear();
        layouts.forEach((token, layoutIndex) => {
            if (layoutIndex !== activeIndex)
                visibleModel.append({
                    layoutIndex,
                    token,
                    label: labels[layoutIndex]
                });
        });

        if (layouts.length > 4 && !notified && GlobalConfig.utilities.toasts.kbLimit) {
            notified = true;
            Toaster.toast(Tr.tr("Keyboard layout limit"), Tr.tr("XKB supports only 4 layouts at a time"), "warning");
        }
    }

    function switchTo(index: int): void {
        const count = new Set(Wm.keyboardLayouts).size;
        for (let i = (index - Math.max(0, activeIndex) + count) % count; i > 0; i--)
            Wm.cycleKeyboardLayout();
    }

    visible: false

    ListModel {
        id: visibleModel
    }

    Connections {
        function onKeyboardLayoutChanged(): void {
            root.refresh();
        }

        function onKeyboardLayoutsChanged(): void {
            root.refresh();
        }

        target: Wm
    }

    FileView {
        path: "/usr/share/X11/xkb/rules/base.lst"
        printErrors: false
        onLoaded: {
            const layouts = text().match(/! layout\n([\s\S]*?)\n\n/)?.[1] ?? "";
            root.names = layouts.split("\n").reduce((names, l) => {
                const [, code, name] = l.trim().match(/^(\S+)\s+(.+)$/) ?? [];
                if (code)
                    names[code] = name;
                return names;
            }, {});
            root.refresh();
        }
    }
}
